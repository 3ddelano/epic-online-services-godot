extends "../../walk.gd"

const TITLE: String = "Sign in: the Dev Auth Tool needs a credential name, refuses an unknown one, then signs the Epic account in to Auth and Connect"
const MISSION: String = "sign_in"
const PLAYERS: Dictionary = {"player": "epic"}
const COVERS: Array = ["HAuth.login_devtool_async", "HAuth.logout_async", "EOS.Auth.AuthInterface.get_login_status"]
const SIGN_IN: bool = false


func player() -> void:
	when("the player opens Sign in and picks the Dev Auth Tool")
	if not await open_mission(MISSION) or not await choose("sign_in", "Method", "Dev Auth Tool"):
		return
	then("the page asks for the tool's address and a credential name", control("sign_in", "Dev Auth Tool address").is_visible_in_tree() and control("sign_in", "Credential name").is_visible_in_tree() and not control("sign_in", "Display name").is_visible_in_tree())

	when("the player leaves the credential name empty and presses Sign in")
	if not await fill("sign_in", "Credential name", "") or not await press("sign_in", "Sign in"):
		return
	await then_step_failed("the step asks for the credential name", "sign_in", "Type the credential name", 5.0)

	when("the player types a credential name the tool does not have and presses Sign in")
	if not await fill("sign_in", "Credential name", "%s-nobody" % run_id) or not await press("sign_in", "Sign in"):
		return
	await then_step_failed("the step says the sign-in failed and names the address and the credential to check", "sign_in", "Check that the Dev Auth Tool runs at", 60.0)
	then("nobody is signed in", not HAuth.is_logged_in())

	when("the player types its credential name and presses Sign in")
	if not await fill("sign_in", "Credential name", credential) or not await press("sign_in", "Sign in"):
		return
	_begin("then", "the player is signed in")
	await sleep(1.0)
	await wait_until(func() -> bool: return HAuth.is_logged_in() or step_state("sign_in") == STEP_FAILED, SIGN_IN_LIMIT_S)
	if not check(HAuth.is_logged_in(), step_summary("sign_in")):
		return
	signed_in_through_the_page()
	await then_eventually("the step says both services are signed in", func() -> bool: return "Signed in to Epic Account Services and Game Services" in step_detail("sign_in"), 30.0)

	when("the player presses Check status")
	if not await press("connect", "Check status"):
		return
	await then_step_done("the step shows both statuses", "connect", 5.0)
	then_step_says("Auth and Connect are logged in", "connect", "Auth: LoggedIn · Connect: LoggedIn")

	when("the player presses Sign out")
	if not await press("sign_out", "Sign out"):
		return
	await then_step_done("the step says the player left both services", "sign_out")
	then("the player is signed out", not HAuth.is_logged_in())
	await then_complete()
