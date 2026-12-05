---
title: ProgressionSnapshot
---

# ProgressionSnapshot

GDScript: `EOS.ProgressionSnapshot`. C#: `EOSG.ProgressionSnapshot`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Progression snapshots](../topics/low-level-features.md#progression-snapshots).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Functions

### add_progression

```gdscript
EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression(options: AddProgressionOptions) -> Result
```

C#: `ProgressionSnapshot.ProgressionSnapshotInterface.AddProgression` returns `Result`.

SDK: [EOS_ProgressionSnapshot_AddProgression](https://dev.epicgames.com/docs/api-ref/functions/eos-progression-snapshot-add-progression)

Options: `AddProgressionOptions` ([EOS_ProgressionSnapshot_AddProgressionOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-progression-snapshot-add-progression-options))

| Field | Type | Notes |
| --- | --- | --- |
| `snapshot_id` | int |  |
| `key` | String |  |
| `value` | String |  |

### begin_snapshot

```gdscript
EOS.ProgressionSnapshot.ProgressionSnapshotInterface.begin_snapshot(options: BeginSnapshotOptions) -> Dictionary
```

C#: `ProgressionSnapshot.ProgressionSnapshotInterface.BeginSnapshot` returns `BeginSnapshotResult`.

SDK: [EOS_ProgressionSnapshot_BeginSnapshot](https://dev.epicgames.com/docs/api-ref/functions/eos-progression-snapshot-begin-snapshot)

Options: `BeginSnapshotOptions` ([EOS_ProgressionSnapshot_BeginSnapshotOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-progression-snapshot-begin-snapshot-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `snapshot_id` | int |

### delete_snapshot

```gdscript
EOS.ProgressionSnapshot.ProgressionSnapshotInterface.delete_snapshot(options: DeleteSnapshotOptions) -> EOSGRequest
```

C#: `ProgressionSnapshot.ProgressionSnapshotInterface.DeleteSnapshot` returns `Request<DeleteSnapshotResult>`.

SDK: [EOS_ProgressionSnapshot_DeleteSnapshot](https://dev.epicgames.com/docs/api-ref/functions/eos-progression-snapshot-delete-snapshot)

Options: `DeleteSnapshotOptions` ([EOS_ProgressionSnapshot_DeleteSnapshotOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-progression-snapshot-delete-snapshot-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### end_snapshot

```gdscript
EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot(options: EndSnapshotOptions) -> Result
```

C#: `ProgressionSnapshot.ProgressionSnapshotInterface.EndSnapshot` returns `Result`.

SDK: [EOS_ProgressionSnapshot_EndSnapshot](https://dev.epicgames.com/docs/api-ref/functions/eos-progression-snapshot-end-snapshot)

Options: `EndSnapshotOptions` ([EOS_ProgressionSnapshot_EndSnapshotOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-progression-snapshot-end-snapshot-options))

| Field | Type | Notes |
| --- | --- | --- |
| `snapshot_id` | int |  |

### submit_snapshot

```gdscript
EOS.ProgressionSnapshot.ProgressionSnapshotInterface.submit_snapshot(options: SubmitSnapshotOptions) -> EOSGRequest
```

C#: `ProgressionSnapshot.ProgressionSnapshotInterface.SubmitSnapshot` returns `Request<SubmitSnapshotResult>`.

SDK: [EOS_ProgressionSnapshot_SubmitSnapshot](https://dev.epicgames.com/docs/api-ref/functions/eos-progression-snapshot-submit-snapshot)

Options: `SubmitSnapshotOptions` ([EOS_ProgressionSnapshot_SubmitSnapshotOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-progression-snapshot-submit-snapshot-options))

| Field | Type | Notes |
| --- | --- | --- |
| `snapshot_id` | int |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `snapshot_id` | int |
