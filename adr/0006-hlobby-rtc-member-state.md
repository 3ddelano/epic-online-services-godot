# 6. HLobby RTC member state

Status: Accepted

## Context

EOS RTC audio sends `audio_status` for each participant in `RTCAudio` participant updates. The meaning of that status depends on who it describes. For a remote member it reflects whether we receive their audio. For the local user, `AdminDisabled` means the lobby owner hard-muted us.

## Decision

In `HLobby._on_rtc_audio_participant_updated`:

- For remote members, update `rtc_state.is_audio_output_disabled` from `audio_status`.
- For the local user, update `rtc_state.is_hard_muted` (`audio_status == AdminDisabled`), because the owner can hard-mute us at any time.
- A remote member's `is_hard_muted` is set locally by the owner who hard-muted them (`HLobbyMember.toggle_hard_mute_member_async`), not from RTC updates.
- `is_talking` is updated for every member.

## Consequences

- Only the lobby owner, who issued the hard mute, knows a remote member's hard-mute state. Other members do not see it.
