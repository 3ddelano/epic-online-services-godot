class_name NetworkImage
extends MarginContainer

var LOADING_TEXTURE = preload("res://scenes/UI/loading-icon.png")

@onready var texture_rect = $TR
@onready var anim_player = $Anim

enum States {
	Loading,
	Loaded,
	Failed
}

var _state = States.Loading
var _url: String


func _ready() -> void:
	texture_rect.resized.connect(_center_pivot)
	_center_pivot()
	set_state(States.Loading)


func set_state(new_state: States):
	_state = new_state

	if _state == States.Loading:
		texture_rect.texture = LOADING_TEXTURE
		anim_player.play("rotate")
		return

	anim_player.stop()
	texture_rect.rotation = 0.0
	if _state == States.Failed:
		texture_rect.texture = null


func fetch_image(url: String):
	_url = url
	if Store.network_image_cache.has(url):
		texture_rect.texture = Store.network_image_cache[url]
		set_state(States.Loaded)
		return

	set_state(States.Loading)
	var http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.request_completed.connect(_on_request_completed.bind(url, http_request))
	http_request.request(url)


func _center_pivot() -> void:
	texture_rect.pivot_offset = texture_rect.size / 2.0


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, url: String, http_request: HTTPRequest):
	http_request.queue_free()

	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		print("Network Image Error: result=%s, response_code=%s, url=%s" % [result, response_code, url])
		_fail_if_current(url)
		return

	var image = Image.new()
	var image_error = image.load_png_from_buffer(body)
	if image_error != OK:
		print("Network Image Error: image_error=%s: An error occurred while trying to display the image." % image_error)
		_fail_if_current(url)
		return

	var image_texture = ImageTexture.create_from_image(image)
	Store.network_image_cache[url] = image_texture
	if url != _url:
		return

	texture_rect.texture = image_texture
	set_state(States.Loaded)


func _fail_if_current(url: String) -> void:
	if url == _url:
		set_state(States.Failed)
