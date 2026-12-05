# 30. One guard for calls before setup and before login

Status: Accepted

## Context

An `H*` call made before `HPlatform.setup_eos_async` reached the SDK with no platform: it printed an engine error (`Parameter "s_lobbyInterface" is null`) and failed with `InvalidState`. A call made without a login failed with whatever the SDK or the heos script returned: `InvalidUser` for most, `InvalidAuth` for `HStorage` and `HAuth.logout_async`, `InvalidParameters` for `HSessions.query_invites_async`, `InvalidState` for `HLobby.invite_async` and `HFriends` without an Epic account. A game could not handle "set up first" and "log in first" in one place.

## Decision

- `HUtil._check_ready(source, operation, needs)` runs first in every public heos call that talks to EOS. It finds `HPlatform` and `HAuth` at runtime, like `HUtil._report_result` (ADR 0025), so `hutil.gd` forms no script reference loop (ADR 0024).
- Before the platform exists it fails with `NotConfigured` and logs one line saying to call `HPlatform.setup_eos_async()` first. A call that needs a login fails with `InvalidUser` when nobody is logged in, and one that needs an Epic account fails with `InvalidUser` without one. The failure is reported through `_report_result` under the call's own name.
- `needs` is the least the call needs:
  - `_NEEDS_EPIC_ACCOUNT` for friends, presence, ecom, user info and the overlay's friends list.
  - `_NEEDS_LOGIN` for calls that act as the local player in every case: lobbies, invites, achievements unlocks and the player's achievements, stats, cloud saves, `HMultiplayer` on EOS.
  - `_NEEDS_PLATFORM` for calls a dedicated server makes without a login (sessions) and calls where the SDK takes the local user as optional (achievement and leaderboard definitions and records, title storage, external account lookups, P2P settings, logins). The SDK still answers for those, and it answers `InvalidUser` when the client policy needs a user. Then, when nobody is logged in, `HUtil._report_result` logs the guard's `no user is logged in` line, so the failure looks the same as from a call that needs a login.
- `HAuth` login calls check the platform the same way and emit `login_error` once for every failed login call, from the public call, so checks before the SDK, a failed device id creation and SDK failures all emit it. The stored-login attempt of `login_auto_async` emits neither `login_error` nor `login_auth_error`. A failed automatic refresh emits `login_error` too.
- A login call while a user is logged in (a product user id, or an Epic account id after an Epic account login without the Connect step) fails at once with `InvalidState`, reported and with `login_error` like any failed login, and doesn't log in again. Logging in again used to replace the ids of a player in the middle of a game and emit `logged_in` a second time, and an anonymous login after an Epic account login dropped the Epic account's product user id. `login_auto_async` is meant to run on every start, so it returns `Success` without doing anything instead. `login_game_services_async` with credentials of the same type as the current Connect login is how a game renews an external token after `connect_auth_expiring`, so it is allowed and treated as a refresh: it emits `login_refreshed`, like the refreshes `HAuth` makes itself.
- A refresh only keeps the current product user. When the SDK logs the credentials in as another product user, the refresh logs that user out of the SDK again, keeps the current ids and fails with `InvalidState`; when the credentials have no product user yet (`InvalidUser`), it fails with `InvalidState` without creating one. The same goes for the refreshes `HAuth` makes itself. Treating it as a new login (log out, then log in) was the other choice, but the credential type can't tell a token refresh from a different account before the SDK answers, so a game that only meant to keep its login alive would leave its lobbies, sessions and `HMultiplayer` game in the middle of a match. Failing like every other login while logged in keeps that explicit: the game calls `logout_async` and logs in again to switch accounts. Before, the other user was logged in next to the first, `logged_in` was emitted again without `logged_out`, and the first user stayed logged in to the SDK and in their lobbies.
- `HAuth.logout_async` leaves every session `HSessions` tracks before logging out, and `HSessions` leaves the rest when the SDK logs the user out, so a session doesn't outlive the login it was made with.

## Consequences

- A new public heos call that talks to EOS starts with `HUtil._check_ready`. The heos smoke test (ADR 0028) fails on a call made before setup that prints an engine error.
- Objects like `HLobby` check readiness before their own state, so a call on an invalid lobby before setup fails with `NotConfigured`, not `InvalidState`.
