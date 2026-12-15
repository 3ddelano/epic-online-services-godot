class_name MissionPage
extends PanelContainer

const STEP := preload("res://ui/components/StepRow.tscn")

var mission: Mission
var info: Dictionary
var _script_path := ""
var _code_step: StepRow
var _snippets := Snippets.new()

@onready var _title: Label = %Title
@onready var _meta: HBoxContainer = %Meta
@onready var _lead: Label = %Lead
@onready var _banners: VBoxContainer = %Banners
@onready var _steps: VBoxContainer = %Steps
@onready var _steps_card: PanelContainer = %StepsCard
@onready var _code: CodePanel = %CodePanel
@onready var _restart: Button = %Restart
@onready var _extra: VBoxContainer = %Extra
@onready var _margin: MarginContainer = %Margin
@onready var _complete: PanelContainer = %Complete
@onready var _complete_gap: Control = %CompleteGap
@onready var _complete_title: Label = %CompleteTitle
@onready var _complete_body: Label = %CompleteBody
@onready var _next_btn: Button = %NextBtn
@onready var _dock: PanelContainer = %Dock
@onready var _dock_button: Button = %DockButton
@onready var _dock_restart: Button = %DockRestart
@onready var _dock_spinner: Spinner = %DockSpinner

const MAX_WIDTH := 860.0

var compact := false
var _dock_action := Callable()


func open(mission_id: String) -> void:
	info = MissionCatalog.mission(mission_id)
	_script_path = MissionCatalog.script_path(mission_id)
	_title.text = info.title
	_build_meta()
	_restart.pressed.connect(func(): Playground.open(mission_id))
	_dock_restart.pressed.connect(func(): Playground.open(mission_id))
	_dock_button.pressed.connect(_on_dock_pressed)
	_next_btn.pressed.connect(func(): Playground.open(Playground.next_mission(info.id)))
	resized.connect(_fit_width)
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
	row.set_compact(compact)
	return row


func add_extra(control: Control) -> Control:
	_extra.add_child(control)
	_extra.visible = true
	return control


func show_step_code(row: StepRow) -> void:
	_code_step = row
	_code.show_code("Step %d · %s" % [row.index + 1, row.title()], _snippet(row.region), _empty_code_text())
	_code.select_code_tab()


func update_flow() -> void:
	if mission == null:
		return
	var can := mission.can_start()
	var blocked := "" if can else "Sign in first"
	var active_found := false
	var done := 0
	var any_done := false
	for row in mission.steps:
		if row.is_finished():
			done += 1
			any_done = any_done or row.state == StepRow.State.DONE
			row.set_interactive(can, blocked)
			continue
		if not active_found:
			active_found = not (row.state == StepRow.State.FAILED and row.continue_on_failure)
			if row.state == StepRow.State.TODO:
				row.set_state(StepRow.State.ACTIVE)
			row.set_interactive(can, blocked)
			if _code_step == null or _code_step.is_finished():
				_show_code_for(row)
		else:
			if row.state == StepRow.State.ACTIVE:
				row.set_state(StepRow.State.TODO)
			row.set_interactive(false, blocked if blocked != "" else "Finish the steps above first")
	Playground.set_live_progress(info.id, done, mission.steps.size())
	var complete := done == mission.steps.size() and mission.steps.size() > 0
	_complete.visible = complete and not compact
	_complete_gap.visible = _complete.visible
	if complete:
		var next_info := MissionCatalog.mission(Playground.next_mission(info.id))
		_complete.theme_type_variation = &"BannerSuccess" if any_done else &"BannerInfo"
		_complete_title.text = "Mission complete" if any_done else "Nothing ran here"
		var up_next: String = next_info.title if next_info.title.right(1) in [".", "?", "!"] else next_info.title + "."
		_complete_body.text = "All %d steps done. Up next: %s" % [mission.steps.size(), up_next] if any_done else "Every step needs setup this machine doesn't have, so they were skipped. Up next: %s" % up_next
		_next_btn.text = "Next: %s" % next_info.title
	_update_dock(can)
	if compact:
		_build_meta()
	if done == mission.steps.size() and any_done:
		Playground.mark_done(info.id)


func set_compact(on: bool) -> void:
	compact = on
	if not is_node_ready():
		return
	_title.add_theme_font_size_override("font_size", 24 if on else 30)
	_restart.visible = not on
	_code.set_collapsible(on)
	if mission:
		for row in mission.steps:
			row.set_compact(on)
		_build_meta()
		update_flow()
	_fit_width()


func _fit_width() -> void:
	var side := 20.0 if compact else 36.0
	var extra := maxf(0.0, size.x - side * 2.0 - MAX_WIDTH) * 0.5
	_margin.add_theme_constant_override("margin_left", int(side + extra))
	_margin.add_theme_constant_override("margin_right", int(side + extra))
	_margin.add_theme_constant_override("margin_top", 18 if compact else 30)
	_margin.add_theme_constant_override("margin_bottom", 24 if compact else 36)


func _on_dock_pressed() -> void:
	if _dock_action.is_valid():
		_dock_action.call()


func _update_dock(can: bool) -> void:
	_dock.visible = compact and mission != null
	if mission:
		for row in mission.steps:
			row.set_mirrored(false)
	if not _dock.visible:
		return
	_dock_spinner.hide()
	_dock_action = Callable()
	_dock_button.disabled = true
	if not can:
		_dock_button.text = "Sign in first"
		_dock_button.disabled = false
		_dock_action = func(): Playground.open("sign_in")
		return
	var active: StepRow = null
	for row in mission.steps:
		if not row.is_finished():
			active = row
			break
	if active == null:
		_dock_button.text = "Done. Next: %s" % MissionCatalog.mission(Playground.next_mission(info.id)).title
		_dock_button.disabled = false
		_dock_action = func(): Playground.open(Playground.next_mission(info.id))
		return
	if active.state == StepRow.State.WAITING:
		_dock_button.text = "      " + active.wait_text()
		_dock_spinner.show()
		return
	var action := active.primary_action()
	if action == null:
		_dock_button.text = active.title()
		return
	active.set_mirrored(true)
	_dock_button.text = action.text
	_dock_button.disabled = action.disabled
	_dock_action = func(): action.pressed.emit()


func refresh_banners() -> void:
	for child in _banners.get_children():
		child.queue_free()
	var needs: String = info.get("needs", "")
	if needs != "" and not (needs == "epic" and HAuth.has_epic_account()):
		_add_banner("BannerWarn", MissionCatalog.NEEDS[needs].text)
	if mission.needs_login() and not HAuth.is_logged_in():
		_add_banner("BannerInfo", "Sign in first. Every call in this mission acts for a signed-in player.", "Go to Sign in", func(): Playground.open("sign_in"))
	elif info.get("players", 1) > 1 and not PlayerLink.is_partner_online():
		_add_banner("BannerInfo", "This mission needs a second player. Use Add Player 2 in the top bar to open another window, or to pair a phone or another computer with a code.")
	elif info.get("players", 1) > 1 and not PlayerLink.is_partner_signed_in():
		_add_banner("BannerInfo", "%s is open but not signed in yet." % PlayerLink.player_title(PlayerLink.partner_slot()))
	for extra in mission.banners():
		_add_banner(extra[0], extra[1])
	_banners.visible = _banners.get_child_count() > 0


func _add_banner(style: String, text: String, action_text := "", action := Callable()) -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = style
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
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
	_code.show_code("Step %d · %s" % [row.index + 1, row.title()], _snippet(row.region), _empty_code_text())


func _empty_code_text() -> String:
	return CodePanel.NO_CODE_TEXT if _snippets.available(_script_path) else CodePanel.NO_SOURCE_TEXT


func _snippet(region: String) -> String:
	if region == "":
		return ""
	if "::" in region:
		var parts := region.split("::", true, 1)
		return _snippets.extract(parts[0], parts[1])
	return _snippets.extract(_script_path, region)


func _on_login_changed() -> void:
	refresh_banners()
	update_flow()
	if mission.can_start():
		mission.started()


func _build_meta() -> void:
	for child in _meta.get_children():
		_meta.remove_child(child)
		child.queue_free()
	var parts: Array = []
	if compact and mission and mission.steps.size() > 0:
		var done := 0
		for row in mission.steps:
			if row.is_finished():
				done += 1
		parts.append("Step %d of %d" % [mini(done + 1, mission.steps.size()), mission.steps.size()] if done < mission.steps.size() else "Done")
		parts.append(info.interfaces[0])
		if info.get("players", 1) > 1:
			parts.append("2 players")
		parts.append("%d min" % info.minutes)
		var l := Label.new()
		l.text = " · ".join(parts)
		l.theme_type_variation = &"Muted"
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_meta.add_child(l)
		return
	parts.append("%s interface" % info.interfaces[0] if info.interfaces.size() == 1 else " · ".join(info.interfaces))
	if info.get("players", 1) > 1:
		parts.append("Needs a second player")
	parts.append("About %d minutes" % info.minutes)
	for p in parts:
		var l := Label.new()
		l.text = p
		l.theme_type_variation = &"Muted"
		_meta.add_child(l)


func _exit_tree() -> void:
	if mission and not Playground.shutting_down:
		mission.cleanup()
