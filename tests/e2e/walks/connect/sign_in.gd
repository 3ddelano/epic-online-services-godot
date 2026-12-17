extends "../../walk.gd"

const TITLE: String = "Sign in: a Device ID sign-in needs a name, then signs in, shows the Connect status, signs out and signs in again"
const MISSION: String = "sign_in"
const PLAYERS: Dictionary = {"player": "device"}
const COVERS: Array = ["HAuth.login_anonymous_async", "HAuth.logout_async", "EOS.Connect.ConnectInterface.get_login_status"]
const SIGN_IN: bool = false


func player() -> void:
	when("the player opens Sign in and picks Device ID")
	if not await open_mission(MISSION) or not await choose("sign_in", "Method", "Device ID"):
		return
	then("the page asks for a display name and hides the Dev Auth fields", control("sign_in", "Display name").is_visible_in_tree() and not control("sign_in", "Credential name").is_visible_in_tree())

	when("the player clears the display name and presses Sign in")
	if not await fill("sign_in", "Display name", "") or not await press("sign_in", "Sign in"):
		return
	await then_step_failed("the step asks for a display name", "sign_in", "Type a display name", 5.0)
	then("nobody is signed in", not HAuth.is_logged_in())

	when("the player types a name and presses Sign in")
	if not await fill("sign_in", "Display name", player_name()) or not await press("sign_in", "Sign in"):
		return
	if not await then_step_done("the step says the player is signed in with a device ID", "sign_in", SIGN_IN_LIMIT_S):
		return
	signed_in_through_the_page()
	then_step_says("the step says Auth was skipped", "sign_in", "Signed in with a device ID, so Auth was skipped")
	then("the banner that asks to sign in is gone on a mission that needs a player", HAuth.is_logged_in())

	when("the player presses Check status")
	if not await press("connect", "Check status"):
		return
	await then_step_done("the step shows the Connect status", "connect", 5.0)
	then_step_says("there is no Epic account and Connect is logged in", "connect", "No Epic account (device ID) · Connect: LoggedIn")

	when("the player presses Sign out")
	if not await press("sign_out", "Sign out"):
		return
	await then_step_done("the step says the player left both services", "sign_out")
	then("the player is signed out", not HAuth.is_logged_in())
	await then_complete()

	when("the player presses Sign in again")
	if not await press("sign_in", "Sign in"):
		return
	await then_eventually("the player is signed in again", func() -> bool: return HAuth.is_logged_in(), SIGN_IN_LIMIT_S)
	await then_eventually("the status and sign-out steps are open again", func() -> bool: return [step_state("sign_in"), step_state("connect"), step_state("sign_out")] == [STEP_DONE, STEP_ACTIVE, STEP_TODO], 15.0, "sign_in, connect, sign_out")
