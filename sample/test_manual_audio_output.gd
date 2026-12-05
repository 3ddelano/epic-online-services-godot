extends Node


var user1_puid = ""
var user2_puid = ""


const BUCKET_ID = "test_manual_audio_output"


var _lobby: HLobby
var _connected_lobby_signals = false
var _rtc_room_name = ""

var player_voices = {}


var _audio_input: AudioStreamPlayer
var _audio_effect_capture: AudioEffectCapture
var _audio_bus_index: int
const SAMPLE_RATE = 48000
const CHUNK_DURATION_MS = 10
const FRAMES_PER_CHUNK = int(SAMPLE_RATE * CHUNK_DURATION_MS / 1000.0)

var is_recording = false


func _ready():
	if "--manual-audio-sample" in OS.get_cmdline_user_args():
		_run()


func _run():
	IEOS.rtc_audio_interface_audio_before_render.connect(_on_rtc_audio_interface_audio_before_render)
	
	await HAuth.logged_in
	while PlayerLink.is_host() and not PlayerLink.is_partner_signed_in():
		await get_tree().create_timer(0.5).timeout
	user2_puid = PlayerLink.partner_product_user_id() if PlayerLink.is_host() else HAuth.product_user_id
	
	if is_user2():
		_setup_audio_capture()
	
	print("Running the EOS manual audio output sample")
	
	HLobbies.local_rtc_options.use_manual_audio_output = true
	
	if EOSGRuntime.local_product_user_id == user2_puid:
		_run_user2()
	else:
		_run_user1()


func _run_user1():
	_log("Running as user1")
	
	_log("waiting for lobby to be created")
	await get_tree().create_timer(5).timeout
	
	_log("searching for lobbies now")
	var lobbies: Array = await HLobbies.search_by_product_user_id_async(user2_puid)
	
	_log("found lobbies count: ", len(lobbies))
	if len(lobbies) > 0:
		var most_recent: HLobby = lobbies.back()
		_lobby = await HLobbies.join_async(most_recent)
		_log("joined lobby with id ", most_recent.lobby_id)
		_on_lobby_joined()


func _run_user2():
	_log("Running as user2")
	
	var create_opts := EOS.Lobby.CreateLobbyOptions.new()
	create_opts.bucket_id = "test_manual_audio_output"
	create_opts.max_lobby_members = 4
	create_opts.presence_enabled = true
	create_opts.enable_rtc_room = true
	create_opts.permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised
	create_opts.allow_invites = true
	create_opts.local_rtc_options = {
		flags = EOS.RTC.JoinRoomFlags.EnableDataChannel,
		use_manual_audio_input = true,
		use_manual_audio_output = true,
	}
	_lobby = await HLobbies.create_lobby_async(create_opts)
	_log("created lobby with id ", _lobby.lobby_id)
	_on_lobby_joined()


func _on_lobby_joined():
	_lobby.lobby_updated.connect(_on_lobby_updated)


func _on_lobby_updated():
	if _lobby.rtc_room_name and not _connected_lobby_signals:
		_connected_lobby_signals = true
		_connect_rtc_signals()


func _connect_rtc_signals():
	_rtc_room_name = _lobby.rtc_room_name
	_log("Got rtc room name: ", _rtc_room_name)

	if not is_user2():
		_log("setting up manual audio output for user1")
		var opts = EOS.RTCAudio.AddNotifyAudioBeforeRenderOptions.new()
		opts.unmixed_audio = true
		opts.room_name = _rtc_room_name
		EOS.RTCAudio.RTCAudioInterface.add_notify_audio_before_render(opts)


func _setup_audio_capture():
	_log("Setting up capturing microphone audio")
	_audio_bus_index = AudioServer.get_bus_index("Microphone")
	_audio_effect_capture = AudioServer.get_bus_effect(_audio_bus_index, 0)
	
	_audio_input = AudioStreamPlayer.new()
	add_child(_audio_input)
	
	var microphone_stream = AudioStreamMicrophone.new()
	_audio_input.stream = microphone_stream
	_audio_input.bus = "Microphone"


func _on_rtc_audio_interface_audio_before_render(data: Dictionary):
	var puid = data.participant_id
	if puid != user2_puid:
		return

	var buffer_data: Dictionary = data.buffer
	var frames: PackedInt32Array = buffer_data.frames
	var sample_rate: int = buffer_data.sample_rate
	var channels: int = buffer_data.channels
	if channels < 1:
		return

	var playback := _get_voice_playback(puid, sample_rate)
	var audio_data = PackedVector2Array()
	for i in range(0, frames.size() - channels + 1, channels):
		var left = frames[i] / 32768.0
		var right = frames[i + 1] / 32768.0 if channels > 1 else left
		audio_data.append(Vector2(left, right))

	playback.push_buffer(audio_data)


func _get_voice_playback(puid: String, sample_rate: int) -> AudioStreamGeneratorPlayback:
	var voice = player_voices.get(puid)
	if voice and voice.sample_rate == sample_rate:
		return voice.playback
	if voice:
		voice.audio_player.queue_free()

	_log("Playing audio of %s at %s Hz" % [puid, sample_rate])
	var stream_generator = AudioStreamGenerator.new()
	stream_generator.mix_rate = sample_rate
	stream_generator.buffer_length = CHUNK_DURATION_MS / 1000.0

	var audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	audio_player.stream = stream_generator
	audio_player.play()

	player_voices[puid] = {
		audio_player = audio_player,
		playback = audio_player.get_stream_playback(),
		sample_rate = sample_rate,
	}
	return player_voices[puid].playback


func _process(_delta: float):
	if not is_user2():
		return
	
	if not is_recording:
		return
	
	var available_frames = _audio_effect_capture.get_frames_available()
	
	if available_frames >= FRAMES_PER_CHUNK:
		var audio_data = _audio_effect_capture.get_buffer(FRAMES_PER_CHUNK)
		process_audio_chunk(audio_data)


func start_voice_recording():
	if is_recording or not _audio_input:
		return
	
	is_recording = true
	
	_audio_input.play()
	
	_audio_effect_capture.clear_buffer()
	_log("Voice recording started")


func stop_voice_recording():
	if not is_recording or not _audio_input:
		return
	
	is_recording = false
	_audio_input.stop()
	
	_log("Voice recording stopped")


func process_audio_chunk(audio_data: PackedVector2Array):
	var mono_samples = PackedFloat32Array()
	
	for sample in audio_data:
		var mono_sample = (sample.x + sample.y) / 2.0
		mono_samples.append(mono_sample)
	
	var frames_16bit = convert_to_16bit(mono_samples)
		
	var buffer := EOS.RTCAudio.AudioBuffer.new()
	buffer.frames = PackedInt32Array(frames_16bit)

	var send_opts = EOS.RTCAudio.SendAudioOptions.new()
	send_opts.room_name = _rtc_room_name
	send_opts.buffer = buffer
	
	var send_res = EOS.RTCAudio.RTCAudioInterface.send_audio(send_opts)
	if not EOS.is_success(send_res):
		_log("Failed to send audio data code=", EOS.result_str(send_res))
		return
	else:
		_log("Send audio success")


func convert_to_16bit(float_samples: PackedFloat32Array) -> Array:
	var int_samples = []
	
	for sample in float_samples:
		sample = clamp(sample, -1.0, 1.0)
		
		var int_sample = int(sample * 32767.0)
		int_samples.append(int_sample)
	
	return int_samples


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed(&"push_to_talk"):
		start_voice_recording()
	if Input.is_action_just_released(&"push_to_talk"):
		stop_voice_recording()


#region internals

func _log_only_user1(v0, v1 = null):
	_log(v0, v1, user1_puid)


func _log_only_user2(v0, v1 = null):
	_log(v0, v1, user2_puid)


func is_user2() -> bool:
	return HAuth.product_user_id == user2_puid

func _log(v0, v1 = null, only_user_with_puid = null):
	var user_num = "2" if is_user2() else "1"
	
	if only_user_with_puid and only_user_with_puid != HAuth.product_user_id:
		return
	
	if v1 == null:
		print("user:: " + str(user_num) + ":: ", v0)
	else:
		print("user:: " + str(user_num) + ":: ", v0, v1)

#endregion
