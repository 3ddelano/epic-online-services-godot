class_name ViewManager
extends VBoxContainer


@onready var auth_btn = %AuthBtn
@onready var achievements_btn = %AchievementsBtn
@onready var custominvites_btn = %CustomInvitesBtn
@onready var stats_btn = %StatsBtn
@onready var leaderboards_btn = %LeaderboardsBtn
@onready var friends_btn = %FriendsBtn
@onready var ui_btn = %UIBtn
@onready var metrics_btn = %MetricsBtn
@onready var lobbies_btn = %LobbiesBtn
@onready var sanctions_btn = %SanctionsBtn
@onready var reports_btn = %ReportsBtn
@onready var kws_btn = %KWSBtn
@onready var progression_snapshot_btn = %ProgressionSnapshotBtn
@onready var storage_btn = %StorageBtn
@onready var sessions_btn = %SessionsBtn
@onready var needs_login_btns = %NeedsLoginBtns
@onready var logs_btn = %LogsBtn


func _ready() -> void:
	_disable_needs_login_btns()
	HAuth.logged_in.connect(_enable_needs_login_btns)
	HAuth.logged_out.connect(_disable_needs_login_btns)

	auth_btn.pressed.connect(Callable(self, "set_view").bind("Login"))
	achievements_btn.pressed.connect(Callable(self, "set_view").bind("Achievements"))
	custominvites_btn.pressed.connect(Callable(self, "set_view").bind("CustomInvites"))
	stats_btn.pressed.connect(Callable(self, "set_view").bind("Stats"))
	leaderboards_btn.pressed.connect(Callable(self, "set_view").bind("Leaderboards"))
	friends_btn.pressed.connect(Callable(self, "set_view").bind("Friends"))
	ui_btn.pressed.connect(Callable(self, "set_view").bind("UI"))
	metrics_btn.pressed.connect(Callable(self, "set_view").bind("Metrics"))
	lobbies_btn.pressed.connect(Callable(self, "set_view").bind("Lobbies"))
	sanctions_btn.pressed.connect(Callable(self, "set_view").bind("Sanctions"))
	reports_btn.pressed.connect(Callable(self, "set_view").bind("Reports"))
	kws_btn.pressed.connect(Callable(self, "set_view").bind("KWS"))
	progression_snapshot_btn.pressed.connect(Callable(self, "set_view").bind("ProgressionSnapshot"))
	storage_btn.pressed.connect(Callable(self, "set_view").bind("Storage"))
	sessions_btn.pressed.connect(Callable(self, "set_view").bind("Sessions"))
	logs_btn.pressed.connect(_toggle_logs)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_QUOTELEFT:
		_toggle_logs()


func get_view(view_name: String):
	if view_name == "Logs":
		return $VSC/LogsView

	elif view_name == "Notifications":
		return $VSC/VB/NotificationsLayer/NotificationsView

	return get_node("VSC/VB/" + view_name + "View")


func set_view(view_name: String):
	for child in $VSC/VB.get_children():
		if child is CanvasItem:
			child.visible = false

	get_view(view_name).visible = true


func _toggle_logs():
	var logs_view = get_view("Logs")
	logs_view.visible = not logs_view.visible
	logs_btn.text = "Hide Logs" if logs_view.visible else "Show Logs"


func _disable_needs_login_btns():
	for child in needs_login_btns.get_children():
		child.disabled = true


func _enable_needs_login_btns():
	for child in needs_login_btns.get_children():
		child.disabled = false
