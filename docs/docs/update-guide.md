# Update Guide

Follow these steps to update to a newer version of the plugin:

1. Disable the plugin in the Editor in `Project -> Project Setings -> Plugins`.
2. Delete the `res://addons/epic-online-services-godot` folder.
3. Now you can install the newer version using any of the methods described in [Installation](/docs/installation) section
4. After installing, enable the plugin and restart the Editor.
## Breaking changes

### Lobby native invite requests

The `lobby_interface_send_lobby_native_invite_requested_callback` Dictionary now names the native account id `target_user_native_account_id`, like the matching Sessions and Custom Invites signals and the SDK field `TargetUserNativeAccountId`. It used to be `target_native_account_id`.

### Low-level `EOS.P2P` API

The `EOS.P2P.P2PInterface` functions are now generated from the EOS SDK headers, like the other interfaces. The high-level `HP2P` API is unchanged. If you call `EOS.P2P` directly, update these calls:

| Before | After |
| --- | --- |
| `set_relay_control(relay_control)` | `set_relay_control(options)`, with an `EOS.P2P.SetRelayControlOptions` whose `relay_control` is set |
| `query_nat_type()` | Unchanged call. It now takes an optional `EOS.P2P.QueryNATTypeOptions`, and `p2p_interface_query_nat_type_callback` is emitted deferred with `client_data` |
| `get_relay_control()` returned `relay_control` as `NoRelays` on failure | `relay_control` is `null` when `result_code` is not `Success` |
| `get_nat_type()` returned `nat_type` as `Unknown` on failure | `nat_type` is `null` when `result_code` is not `Success` |
| `get_port_range()` returned `port` and `max_additional_ports_to_try`, `0` on failure | Returns `port` and `num_additional_ports_to_try`, `null` when `result_code` is not `Success` |
| `get_packet_queue_info()` returned the six queue values next to `result_code` | Returns them in a `packet_queue_info` Dictionary, `null` when `result_code` is not `Success` |

The getters also take an optional Options object, such as `EOS.P2P.GetRelayControlOptions`.
