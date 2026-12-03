class_name MissionPage
extends PanelContainer

const STEP := preload("res://ui/components/StepRow.tscn")

var mission: Mission
var info: Dictionary
var _script_path := ""
var _code_step: StepRow

@onready var _title: Label = %Title
@onready var _meta: HBoxContainer = %Meta
@onready var _lead: Label = %Lead
@onready var _banners: VBoxContainer = %Banners
@onready var _steps: VBoxContainer = %Steps
@onready var _steps_card: PanelContainer = %StepsCard
@onready var _code: CodePanel = %CodePanel
@onready var _restart: Button = %Restart
@onready var _extra: VBoxContainer = %Extra


func open(mission_id: String) -> void:
	info = MissionCatalog.mission(mission_id)
	_script_path = MissionCatalog.script_path(mission_id)
	_title.text = info.title
	_build_meta()
	_restart.pressed.connect(func(): Playground.open(mission_id))
	var script: Script = load(_script_path)
	mission = script.new()
	mission.name = "Mission"
	mission.info = info
	mission.page = self
	mission.guest = not PlayerLink.is_host() and info.get("players", 1) > 1
	add_child(mission)
	_lead.text = mission.guest_lead() if mission.guest else mission.lead()
	_lead.visible = _lead.text != ""
	if mission.guest:
		mission.build_guest()
	else:
		mission.build()
	_code.set_how(mission.how_it_works(), mission.docs())
	HAuth.logged_in.connect(_on_login_changed)
	HAuth.logged_out.connect(_on_login_changed)
	PlayerLink.players_changed.connect(refresh_banners)
	refresh_banners()
	update_flow()
	if mission.can_start():
		mission.started()


func add_step(id: String, title: String, description: String, region: String) -> StepRow:
	if _steps.get_child_count() > 0:
		_steps.add_child(HSeparator.new())
	var row: StepRow = STEP.instantiate()
	_steps.add_child(row)
	row.setup(mission.steps.size(), id, title, description)
	row.region = region
	row.set_has_code(_snippet(region) != "")
	row.code_requested.connect(show_step_code)
	return row


func add_extra(control: Control) -> Control:
	_extra.add_child(control)
	_extra.visible = true
	return control


func show_step_code(row: StepRow) -> void:
	_code_step = row
	_code.show_code("Step %d · %s" % [row.index + 1, row.title()], _snippet(row.region))
	_code.select_code_tab()


func update_flow() -> void:
	if mission == null:
		return
	var can := mission.can_start()
	var active_found := false
	var done := 0
	var any_done := false
	for row in mission.steps:
		if row.is_finished():
			done += 1
			any_done = any_done or row.state == StepRow.State.DONE
			row.set_interactive(can)
			continue
		if not active_found:
			active_found = true
			if row.state == StepRow.State.TODO:
				row.set_state(StepRow.State.ACTIVE)
			row.set_interactive(can)
			if _code_step == null or _code_step.is_finished():
				_show_code_for(row)
		else:
			if row.state == StepRow.State.ACTIVE:
				row.set_state(StepRow.State.TODO)
			row.set_interactive(false)
	Playground.set_live_progress(info.id, done, mission.steps.size())
	if done == mission.steps.size() and any_done:
		Playground.mark_done(info.id)


func refresh_banners() -> void:
	for child in _banners.get_children():
		child.queue_free()
	var needs: String = info.get("needs", "")
	if needs != "" and not (needs == "epic" and HAuth.epic_account_id != ""):
		_add_banner("BannerWarn", MissionCatalog.NEEDS[needs].text)
	if mission.needs_login() and HAuth.product_user_id == "":
		_add_banner("BannerInfo", "Sign in first. Every call in this mission acts for a signed-in player.", "Go to Sign in", func(): Playground.open("sign_in"))
	elif info.get("players", 1) > 1 and not PlayerLink.is_partner_online():
		_add_banner("BannerInfo", "This mission needs a second player. Open one from the top bar: it starts another window of this sample signed in as someone else.")
	elif info.get("players", 1) > 1 and not PlayerLink.is_partner_signed_in():
		_add_banner("BannerInfo", "%s is open but not signed in yet." % PlayerLink.player_title(PlayerLink.partner_slot()))
	for extra in mission.banners():
		_add_banner(extra[0], extra[1])
	_banners.visible = _banners.get_child_count() > 0


func _add_banner(style: String, text: String, action_text := "", action := Callable()) -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = style
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	panel.add_child(hb)
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"Body"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(label)
	if action_text != "":
		var b := Button.new()
		b.text = action_text
		b.theme_type_variation = &"SmallPrimaryButton"
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(action)
		hb.add_child(b)
	_banners.add_child(panel)


func _show_code_for(row: StepRow) -> void:
	_code_step = row
	_code.show_code("Step %d · %s" % [row.index + 1, row.title()], _snippet(row.region))


func _snippet(region: String) -> String:
	if region == "":
		return ""
	if "::" in region:
		var parts := region.split("::", true, 1)
		return Snippets.extract(parts[0], parts[1])
	return Snippets.extract(_script_path, region)


func _on_login_changed() -> void:
	refresh_banners()
	update_flow()
	if mission.can_start():
		mission.started()


func _build_meta() -> void:
	for child in _meta.get_children():
		child.queue_free()
	var parts: Array = ["%s interface" % info.interfaces[0] if info.interfaces.size() == 1 else " · ".join(info.interfaces)]
	if info.get("players", 1) > 1:
		parts.append("Needs a second player")
	parts.append("About %d minutes" % info.minutes)
	for p in parts:
		var l := Label.new()
		l.text = p
		l.theme_type_variation = &"Muted"
		_meta.add_child(l)


func _exit_tree() -> void:
	if mission:
		mission.cleanup()
