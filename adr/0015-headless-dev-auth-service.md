# 15. Headless Dev Auth service

Status: Accepted

## Context

Live verification logs the sample in with the Developer login type, which asks a Dev Auth Tool on `localhost:4545` for an exchange code. Epic ships that tool only as a GUI app for Windows and macOS. Agents on a Linux machine could not log in without tunnelling to a Mac running it.

The tool (MIT, Electron) does little: it keeps an Epic refresh token per credential name, refreshes it with its own OAuth client, and answers `GET /<name>/exchange_code` with `{"exchange_code": ...}` from `/account/api/oauth/exchange`. Its access tokens last 8 hours and its refresh tokens 7 days from the last refresh, so a refresh slides the window. Each refresh rotates the refresh token and rejects the old one at once.

## Decision

`python3 scripts/devauth` reimplements that endpoint with the Python standard library and the tool's prod OAuth client, so the SDK cannot tell the two apart.

- Each machine holds its own Epic sessions. `import NAME --from URL` asks a running Dev Auth Tool for an exchange code and trades it for a new token pair, and `add NAME` logs in through any browser by pasting the `eossdkauth?code=` redirect. Never copy a refresh token between machines: rotation would log the other copy out.
- `serve` refreshes any access token within 30 minutes of expiry, checking every minute. That refreshes every credential about every 7.5 hours, well inside the 7 day refresh window, so while the service runs no credential needs a new login.
- Tokens live in `$XDG_STATE_HOME/eosg-devauth/credentials.json` (`~/.local/state` by default, `EOSG_DEVAUTH_STATE` overrides), mode 0600, outside any checkout. Every read and write holds an `flock` and replaces the file atomically, because a lost write after a refresh would lose the only valid refresh token.
- It listens on loopback only (`127.0.0.1` and `::1`). The GUI tool listens on all interfaces, but an exchange code is a login, so nothing off the machine may ask for one.
- A rejected refresh token marks the credential `invalid` instead of deleting it, so `list` shows what needs a new login.
- `install` copies the script out of the checkout and runs it as a systemd user service, so switching branches cannot break it.

## Consequences

- Linux agents log in with `--devuser=<name>` as on macOS, with no Mac involved after the first `import` or `add`.
- The service depends on undocumented Epic account endpoints and the tool's client id. If Epic changes them, the GUI tool's bundle (`Contents/Resources/app/.webpack/main/index.js`) shows the new ones.
- A machine idle for more than 7 days without the service running needs `import` or `add` again.
