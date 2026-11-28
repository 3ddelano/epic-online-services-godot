# 5. Sample project conventions

Status: Accepted

## Context

`sample/` is both the plugin's demo and its integration test. A few of its behaviors exist for reasons the code cannot show.

## Decision

- **Credentials.** `Main.gd` reads product, sandbox, deployment, client and encryption values from `sample/.env` through `Env.get_var`, so dev credentials never get committed (`.env` is gitignored). A real game passes its own values to `HCredentials` instead.
- **Lobby map attribute.** `LobbiesView.MAP_ATTRIBUTE_KEY` is `"LEVEL"` to match Epic's EOS Lobbies sample, so lobbies created by either sample can find each other.
- **Started lobbies.** When the owner starts the game, `CurrentLobby` changes the lobby to `InviteOnly` so it stops appearing in searches.
- **Ping.** Each ping RPC carries its own send time, and the pong echoes it back. The round-trip time is computed from that echo, so lost or late packets do not skew it. Clients only ping the server (peer 1) and ignore pongs from anyone else. The server pings every peer.

## Consequences

- A fresh clone needs a `sample/.env` before the sample can log in (`verify-eosg` checks for it).
- Renaming the map attribute breaks interop with Epic's sample.
