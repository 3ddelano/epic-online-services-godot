---
title: Reports
---

# Reports

GDScript: `EOS.Reports`. C#: `EOSG.Reports`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Reports and sanctions](../topics/low-level-features.md#reports-and-sanctions).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### PlayerReportsCategory

SDK: [EOS_EPlayerReportsCategory](https://dev.epicgames.com/docs/api-ref/enums/eos-e-player-reports-category)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `Cheating` | 1 |
| `Exploiting` | 2 |
| `OffensiveProfile` | 3 |
| `VerbalAbuse` | 4 |
| `Scamming` | 5 |
| `Spamming` | 6 |
| `Other` | 7 |

## Functions

### send_player_behavior_report

```gdscript
EOS.Reports.ReportsInterface.send_player_behavior_report(options: SendPlayerBehaviorReportOptions) -> EOSGRequest
```

C#: `Reports.ReportsInterface.SendPlayerBehaviorReport` returns `Request<SendPlayerBehaviorReportResult>`.

SDK: [EOS_Reports_SendPlayerBehaviorReport](https://dev.epicgames.com/docs/api-ref/functions/eos-reports-send-player-behavior-report)

Options: `SendPlayerBehaviorReportOptions` ([EOS_Reports_SendPlayerBehaviorReportOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-reports-send-player-behavior-report-options))

| Field | Type | Notes |
| --- | --- | --- |
| `reporter_user_id` | String | defaults to the local user |
| `reported_user_id` | String |  |
| `category` | [PlayerReportsCategory](#playerreportscategory) |  |
| `message` | String | optional |
| `context` | String | optional |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
