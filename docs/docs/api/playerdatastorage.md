---
title: PlayerDataStorage
---

# PlayerDataStorage

GDScript: `EOS.PlayerDataStorage`. C#: `EOSG.PlayerDataStorage`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HStorage](../heos/hstorage.md). Classes: [EOSGFileTransferRequest](./eosgfiletransferrequest.md). Guide: [Cloud saves](../topics/cloud-saves.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Functions

### copy_all_file_metadata

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_all_file_metadata(options: CopyAllFileMetadataOptions) -> Array[Dictionary]
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.CopyAllFileMetadata` returns `FileMetadata[]`.

SDK: [EOS_PlayerDataStorage_CopyFileMetadataAtIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-copy-file-metadata-at-index)

Calls `get_file_metadata_count`, then `copy_file_metadata_at_index` for each index, and returns every item, each a [Dictionary (EOS_PlayerDataStorage_FileMetadata)](#eos_playerdatastorage_filemetadata). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllFileMetadataOptions` ([EOS_PlayerDataStorage_CopyFileMetadataAtIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-copy-file-metadata-at-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### copy_file_metadata_at_index

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_file_metadata_at_index(options: CopyFileMetadataAtIndexOptions) -> Dictionary
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.CopyFileMetadataAtIndex` returns `CopyFileMetadataAtIndexResult`.

SDK: [EOS_PlayerDataStorage_CopyFileMetadataAtIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-copy-file-metadata-at-index)

Options: `CopyFileMetadataAtIndexOptions` ([EOS_PlayerDataStorage_CopyFileMetadataAtIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-copy-file-metadata-at-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `metadata` | [Dictionary (EOS_PlayerDataStorage_FileMetadata)](#eos_playerdatastorage_filemetadata) |

### copy_file_metadata_by_filename

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.copy_file_metadata_by_filename(options: CopyFileMetadataByFilenameOptions) -> Dictionary
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.CopyFileMetadataByFilename` returns `CopyFileMetadataByFilenameResult`.

SDK: [EOS_PlayerDataStorage_CopyFileMetadataByFilename](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-copy-file-metadata-by-filename)

Options: `CopyFileMetadataByFilenameOptions` ([EOS_PlayerDataStorage_CopyFileMetadataByFilenameOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-copy-file-metadata-by-filename-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `filename` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `metadata` | [Dictionary (EOS_PlayerDataStorage_FileMetadata)](#eos_playerdatastorage_filemetadata) |

### delete_cache

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_cache(options: DeleteCacheOptions) -> EOSGRequest
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.DeleteCache` returns `Request<DeleteCacheResult>`.

SDK: [EOS_PlayerDataStorage_DeleteCache](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-delete-cache)

Options: `DeleteCacheOptions` ([EOS_PlayerDataStorage_DeleteCacheOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-delete-cache-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### delete_file

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.delete_file(options: DeleteFileOptions) -> EOSGRequest
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.DeleteFile` returns `Request<DeleteFileResult>`.

SDK: [EOS_PlayerDataStorage_DeleteFile](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-delete-file)

Options: `DeleteFileOptions` ([EOS_PlayerDataStorage_DeleteFileOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-delete-file-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `filename` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### duplicate_file

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.duplicate_file(options: DuplicateFileOptions) -> EOSGRequest
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.DuplicateFile` returns `Request<DuplicateFileResult>`.

SDK: [EOS_PlayerDataStorage_DuplicateFile](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-duplicate-file)

Options: `DuplicateFileOptions` ([EOS_PlayerDataStorage_DuplicateFileOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-duplicate-file-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `source_filename` | String |  |
| `destination_filename` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### get_file_metadata_count

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.get_file_metadata_count(options: GetFileMetadataCountOptions) -> Dictionary
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.GetFileMetadataCount` returns `GetFileMetadataCountResult`.

SDK: [EOS_PlayerDataStorage_GetFileMetadataCount](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-get-file-metadata-count)

Options: `GetFileMetadataCountOptions` ([EOS_PlayerDataStorage_GetFileMetadataCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-get-file-metadata-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `file_metadata_count` | int |

### query_file

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file(options: QueryFileOptions) -> EOSGRequest
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.QueryFile` returns `Request<QueryFileResult>`.

SDK: [EOS_PlayerDataStorage_QueryFile](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-query-file)

Options: `QueryFileOptions` ([EOS_PlayerDataStorage_QueryFileOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-query-file-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `filename` | String |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |

### query_file_list

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.query_file_list(options: QueryFileListOptions) -> EOSGRequest
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.QueryFileList` returns `Request<QueryFileListResult>`.

SDK: [EOS_PlayerDataStorage_QueryFileList](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-query-file-list)

Options: `QueryFileListOptions` ([EOS_PlayerDataStorage_QueryFileListOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-query-file-list-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `file_count` | int |

### read_file

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file(options: ReadFileOptions) -> EOSGPlayerDataStorageFileTransferRequest
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.ReadFile` returns `FileTransferRequest<ReadFileResult>`.

SDK: [EOS_PlayerDataStorage_ReadFile](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-read-file)

Options: `ReadFileOptions` ([EOS_PlayerDataStorage_ReadFileOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-read-file-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `filename` | String |  |
| `read_chunk_length_bytes` | int | defaults to 4096 |

Emits `read_file_data` on the request:

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `filename` | String |
| `total_file_size_bytes` | int |
| `is_last_chunk` | bool |
| `data_chunk_length_bytes` | int |
| `data_chunk` | PackedByteArray |

Emits `file_transfer_progress` on the request:

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `filename` | String |
| `bytes_transferred` | int |
| `total_file_size_bytes` | int |

Returns [EOSGPlayerDataStorageFileTransferRequest](./eosgfiletransferrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `filename` | String |

### write_file

```gdscript
EOS.PlayerDataStorage.PlayerDataStorageInterface.write_file(options: WriteFileOptions) -> EOSGPlayerDataStorageFileTransferRequest
```

C#: `PlayerDataStorage.PlayerDataStorageInterface.WriteFile` returns `FileTransferRequest<WriteFileResult>`.

SDK: [EOS_PlayerDataStorage_WriteFile](https://dev.epicgames.com/docs/api-ref/functions/eos-player-data-storage-write-file)

Options: `WriteFileOptions` ([EOS_PlayerDataStorage_WriteFileOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-write-file-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `filename` | String |  |
| `chunk_length_bytes` | int | defaults to 4096 |
| `data` | PackedByteArray |  |

Emits `write_file_data` on the request:

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `filename` | String |
| `data_buffer_length_bytes` | int |

Emits `file_transfer_progress` on the request:

| Key | Type |
| --- | --- |
| `local_user_id` | String |
| `filename` | String |
| `bytes_transferred` | int |
| `total_file_size_bytes` | int |

Returns [EOSGPlayerDataStorageFileTransferRequest](./eosgfiletransferrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `filename` | String |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_PlayerDataStorage_FileMetadata

SDK: [EOS_PlayerDataStorage_FileMetadata](https://dev.epicgames.com/docs/api-ref/structs/eos-player-data-storage-file-metadata)

| Key | Type |
| --- | --- |
| `file_size_bytes` | int |
| `md5_hash` | String |
| `filename` | String |
| `last_modified_time` | int |
| `unencrypted_data_size_bytes` | int |
