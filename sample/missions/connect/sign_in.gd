extends Mission

const METHODS := ["Dev Auth Tool", "Account Portal", "Persistent Auth", "Device ID"]

var _method: OptionButton
var _server: LineEdit
var _credential: LineEdit
var _display_name: LineEdit
var _server_field: Field
var _credential_field: Field
var _name_field: Field
var _hint: Label
var _auto: CheckBox
var _cancel: Button
var _signing_out := false


func lead() -> String:
	return "Players sign in twice: once to Epic Account Services (Auth) for friends, presence and the overlay, and once to Game Services (Connect) for everything else. The plugin's HAuth autoload chains the two for you."


func how_it_works() -> String:
	return "[b]Auth[/b] signs a player in to their Epic account and returns an Epic account ID. [b]Connect[/b] then trades a token from Auth (or from Steam, Discord, a device ID…) for a [b]product user ID[/b], the ID every game service uses.\n\nA device ID sign-in skips Auth completely: the player gets a product user ID tied to this device but no Epic account, so friends and presence are not available.\n\nThe Dev Auth Tool hands out tokens for accounts you signed in to once, which makes testing with several players quick."


func docs() -> Array:
	return [
		["Auth interface", "https://dev.epicgames.com/docs/epic-account-services/auth/auth-interface"],
		["Connect interface", "https://dev.epicgames.com/docs/game-services/eos-connect-interface"],
		["Developer Authentication Tool", "https://dev.epicgames.com/docs/epic-account-services/developer-authentication-tool"],
	]


func build() -> void:
	var sign_in := add_step("sign_in", "Sign in", "Pick how this player signs in.")
	_method = option_input(METHODS, maxi(0, METHODS.find(Playground.setting("sign_in", "method", METHODS[0]))))
	_method.item_selected.connect(func(_i): _refresh_fields())
	sign_in.add_body(field("Method", _method))
	_server = text_input("localhost:4545", Playground.setting("sign_in", "server", "localhost:4545"))
	_server_field = field("Dev Auth Tool address", _server)
	sign_in.add_body(_server_field)
	_credential = text_input("user1", Playground.setting("sign_in", "credential", ""))
	_credential.text_submitted.connect(func(_t): _sign_in())
	_credential_field = field("Credential name", _credential)
	sign_in.add_body(_credential_field)
	_display_name = text_input("Player name", Playground.setting("sign_in", "display_name", PlayerLink.player_title()))
	_name_field = field("Display name", _display_name)
	sign_in.add_body(_name_field)
	_hint = note_label("", &"Small")
	sign_in.add_body(_hint)
	_auto = check_input("Sign in like this automatically when the sample starts", Playground.setting("sign_in", "auto", false))
	_auto.name = "AutoSignIn"
	_auto.set_meta("always_enabled", true)
	_auto.toggled.connect(func(on): Playground.set_setting("sign_in", "auto", on))
	sign_in.add_body(_auto)
	_cancel = small_button("Cancel sign-in", _cancel_sign_in)
	_cancel.set_meta("always_enabled", true)
	_cancel.hide()
	sign_in.add_body(_cancel)
	sign_in.add_action("Sign in", _sign_in, true)
	_refresh_fields()

	var connect := add_step("connect", "Get a product user ID", "Ask Auth and Connect whether this player is signed in to each.")
	connect.add_action("Check status", _check_status, true)

	var sign_out := add_step("sign_out", "Sign out", "Leave both services. You can sign in again right after.")
	sign_out.add_action("Sign out", _sign_out)

	HAuth.logged_in_auth.connect(_on_logged_in_auth)
	HAuth.logged_in.connect(_on_logged_in)
	HAuth.login_error.connect(_on_login_error)
	HAuth.logged_out.connect(_on_logged_out)


func on_start() -> void:
	if HAuth.is_logged_in():
		done("sign_in", "Already signed in as %s." % PlayerLink.display_name())
	elif Playground.signing_in != "":
		waiting("sign_in", "Signing in with %s…" % Playground.signing_in)
		_cancel.visible = Playground.signing_in == "Account Portal"


func cleanup() -> void:
	if Playground.signing_in == "Account Portal" and Playground.current_mission == info.id:
		HAuth.cancel_login_async()


func _refresh_fields() -> void:
	var method: String = METHODS[_method.selected]
	_server_field.visible = method == "Dev Auth Tool"
	_credential_field.visible = method == "Dev Auth Tool"
	_name_field.visible = method == "Device ID"
	if _auto:
		_auto.visible = method != "Account Portal"
	match method:
		"Dev Auth Tool":
			_hint.text = "Start the Dev Auth Tool, sign in to an Epic account and give it a credential name, then type that name here."
		"Account Portal":
			_hint.text = "Opens the Epic sign-in page in your browser. Cancel the sign-in if the browser doesn't open or you close it."
		"Persistent Auth":
			_hint.text = "Reuses the refresh token kept by an earlier Account Portal sign-in on this machine."
		"Device ID":
			_hint.text = "No Epic account: a product user ID tied to this device. Friends and presence need an Epic account."


func _sign_in() -> void:
	if HAuth.is_logged_in():
		done("sign_in", "Already signed in. Sign out first to switch player.")
		return
	var method: String = METHODS[_method.selected]
	if method == "Dev Auth Tool" and _credential.text.strip_edges() == "":
		failed("sign_in", "Type the credential name you gave the account in the Dev Auth Tool.")
		return
	if method == "Device ID" and _display_name.text.strip_edges() == "":
		failed("sign_in", "Type a display name. A device ID sign-in creates a player with that name.")
		return
	_remember(method)
	Playground.begin_sign_in(method)
	waiting("sign_in", "Signing in with %s…" % method)
	_cancel.visible = method == "Account Portal"
	#region sign_in
	var signed_in := false
	match method:
		"Dev Auth Tool":
			signed_in = await HAuth.login_devtool_async(_server.text, _credential.text)
		"Account Portal":
			signed_in = await HAuth.login_account_portal_async()
		"Persistent Auth":
			signed_in = await HAuth.login_persistent_auth_async()
		"Device ID":
			signed_in = await HAuth.login_anonymous_async(_display_name.text)
	#endregion
	_cancel.hide()
	if not signed_in and step("sign_in").state == StepRow.State.WAITING:
		failed("sign_in", "Sign-in did not finish. Check the method's settings and try again.")


func _remember(method: String) -> void:
	Playground.set_setting("sign_in", "method", method)
	Playground.set_setting("sign_in", "server", _server.text.strip_edges())
	Playground.set_setting("sign_in", "credential", _credential.text.strip_edges())
	Playground.set_setting("sign_in", "display_name", _display_name.text.strip_edges())


func _on_logged_in_auth() -> void:
	Activity.record_result("Auth login", EOS.Result.Success, "Epic Account Services")
	done("sign_in", "Signed in to Epic Account Services. Connect is next.")


func _on_logged_in() -> void:
	step("sign_in").repeatable = false
	done("sign_in", "Signed in to Epic Account Services and Game Services." if HAuth.has_epic_account() else "Signed in with a device ID, so Auth was skipped.")
	for id in ["connect", "sign_out"]:
		if is_step_done(id):
			step(id).set_state(StepRow.State.TODO)
	page.update_flow()


func _cancel_sign_in() -> void:
	_cancel.disabled = true
	if not await HAuth.cancel_login_async():
		toast("Could not cancel the sign-in: %s" % EOS.result_str(HAuth.last_result))
	_cancel.disabled = false


func _on_login_error(result_code: EOS.Result) -> void:
	Activity.record_result("login", result_code)
	_cancel.hide()
	if result_code == EOS.Result.Canceled:
		failed("sign_in", "Sign-in cancelled. Pick a method and sign in again.")
		return
	failed("sign_in", "Sign-in failed: %s. %s" % [EOS.result_str(result_code), _failure_hint(result_code)])


func _failure_hint(result_code: EOS.Result) -> String:
	match METHODS[_method.selected]:
		"Dev Auth Tool":
			return "Check that the Dev Auth Tool runs at %s and has a credential named \"%s\"." % [_server.text.strip_edges(), _credential.text.strip_edges()]
		"Persistent Auth":
			if result_code in [EOS.Result.InvalidAuth, EOS.Result.NotFound]:
				return "No Account Portal sign-in is kept on this machine, or it expired. Sign in with Account Portal once, then Persistent Auth works."
	return "Check the method's settings and try again."


func _check_status() -> void:
	#region connect
	var auth_status := EOS.Auth.AuthInterface.get_login_status(HAuth.epic_account_id)
	var connect_status := EOS.Connect.ConnectInterface.get_login_status(HAuth.product_user_id)
	var has_product_user := connect_status == EOS.LoginStatus.LoggedIn
	#endregion
	Activity.note("get_login_status", "Auth: %s · Connect: %s" % [EOS.LoginStatus.find_key(auth_status), EOS.LoginStatus.find_key(connect_status)])
	if has_product_user:
		var auth_text := "Auth: %s" % EOS.LoginStatus.find_key(auth_status) if HAuth.has_epic_account() else "No Epic account (device ID)"
		done("connect", "%s · Connect: LoggedIn, product user ID ready." % auth_text)
	else:
		failed("connect", "Connect is %s. Sign in first." % EOS.LoginStatus.find_key(connect_status))


func _sign_out() -> void:
	_signing_out = true
	waiting("sign_out", "Signing out…")
	#region sign_out
	var signed_out := await HAuth.logout_async()
	#endregion
	record("logout", HAuth.last_result)
	_signing_out = false
	if signed_out:
		done("sign_out", "Signed out of both services. Use Sign in above to sign in again.")
	else:
		failed("sign_out", HAuth.last_result)


func _on_logged_out() -> void:
	step("sign_in").repeatable = true
	if _signing_out:
		return
	for id in ["sign_in", "connect", "sign_out"]:
		step(id).set_state(StepRow.State.TODO)
	page.update_flow()
