# 3. HAuth login flow

Status: Accepted

## Context

EOS has two account layers. Epic Account Services (the Auth interface, an Epic account) and Epic Game Services (the Connect interface, a product user id) are logged into separately. Crossplay games need a product user id for every player, with or without an Epic account. Epic documents the recommended sequence in [What is the correct login flow for a game that supports crossplay?](https://eoshelp.epicgames.com/s/article/What-is-the-correct-login-flow-for-a-game-that-supports-crossplay).

## Decision

`HAuth` follows that flow:

1. Log in with the Auth interface (`login_async`, dev tool, account portal, launcher, persistent auth).
   - `InvalidUser` with a continuance token means the external account has no Epic account yet. With `auto_link_account`, link it (`_continue_login_async`). Otherwise fail.
   - `Auth_MFARequired` is unsupported and fails.
2. Emit `logged_in_auth`. With `auto_connect_account`, copy the user auth token and log in with the Connect interface as `ExternalCredentialType.Epic` (`_connect_account_async`). Without it, emit `logged_in` too and stop.
3. Connect `InvalidUser` creates a product user from the continuance token (`_create_user_async`).
4. Anonymous players skip Auth and use a device id with Connect (`login_anonymous_async`).
5. On `connect_interface_auth_expiration`, refresh from the credentials of the last Connect login. Epic account logins re-copy the auth token. Device id logins re-run their stored Connect options. Any other external credential (Steam, OpenID, Apple) is a token only the game can renew, so `HAuth` emits `connect_auth_expiring` and the game calls `login_game_services_async` again with a fresh one. Logging out of Connect forgets the stored options, so a later Epic login never reuses a device id.

## Consequences

- Every logged-in player has a product user id, so lobbies, sessions, P2P and stats work the same for Epic and non-Epic players.
- Refresh reuses the connect step, so `logged_in_connect` and `logged_in` are emitted again on every refresh. `logged_in_auth` is emitted only by the Auth login in step 1, never by a refresh.
