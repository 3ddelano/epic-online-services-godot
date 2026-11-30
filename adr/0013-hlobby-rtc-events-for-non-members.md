# 13. HLobby RTC events for participants that are not lobby members

Status: Accepted

## Context

`HLobby` keeps each member's RTC state on its `HLobbyMember` (`adr/0006-hlobby-rtc-member-state.md`). Lobby membership and the RTC room are reported by separate notifications with no ordering guarantee between them. When a member leaves, the lobby `Left` status usually arrives first, `_init_from_details` drops the member, and the RTC `Left` status for the same user follows a few milliseconds later. When a member joins, the RTC `Joined` status and audio updates can likewise arrive before the lobby `Joined` status creates the member.

Dropping those events loses state: a member whose RTC `Joined` came first would stay out of the RTC room in `rtc_state` until they left and rejoined.

## Decision

`HLobby._rtc_states_before_member_join` holds RTC state, by product user id, for participants in the RTC room that are not lobby members yet:

- RTC `Joined` for a non-member starts an entry, and RTC audio updates for that participant are merged into it.
- RTC `Left` for a non-member removes its entry. This is the normal end of a member leaving, so it is not an error.
- Audio updates for a participant with no entry are ignored.
- When `_init_from_details` creates a member, it applies and removes that member's entry. Leaving the lobby clears all entries.

## Consequences

- A member's `rtc_state` is correct whichever notification arrives first.
- RTC events for non-members are logged at verbose level instead of as errors.
