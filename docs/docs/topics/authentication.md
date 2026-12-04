# Authentication

## Log in without picking a method

`HAuth.login_auto_async(display_name)` logs in the way that fits the platform:

1. With the Epic login stored on the device by an earlier Epic Account Portal login (persistent auth). A failed attempt here is expected and is not reported through `HAuth.login_error` or `HPlatform.operation_failed`. A stored login the SDK rejects is deleted.
2. Without one, it follows `HAuth.auto_login_mode`:
   - `HAuth.AutoLoginMode.EPIC_ACCOUNT` (default on desktop): opens the Epic Account Portal in the browser.
   - `HAuth.AutoLoginMode.EPIC_ACCOUNT_IF_STORED` (default on mobile): logs in anonymously with the device id.
   - `HAuth.AutoLoginMode.ANONYMOUS`: skips the stored login and always logs in anonymously, for games that don't use Epic accounts.

`display_name` is only used for an anonymous login, and is `"Player"` when empty. It returns `true` once the player is logged in, also when they already were.

```gdscript
HAuth.auto_login_mode = HAuth.AutoLoginMode.EPIC_ACCOUNT_IF_STORED
if await HAuth.login_auto_async("Player 1"):
	print("Epic account: ", HAuth.has_epic_account())
```

An anonymous login has no Epic account, so Friends, Presence and user info don't work with it. The other login functions (`login_account_portal_async`, `login_persistent_auth_async`, `login_anonymous_async`, `login_devtool_async`, ...) are still there for games that pick the method themselves.
