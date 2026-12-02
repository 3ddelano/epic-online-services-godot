---
title: PlayerDataStorage
---

# PlayerDataStorage

GDScript: `EOS.PlayerDataStorage`. C#: `EOSG.PlayerDataStorage`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

## Functions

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
| `result_code` | Result |
| `metadata` | Dictionary (EOS_PlayerDataStorage_FileMetadata) |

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
| `result_code` | Result |
| `metadata` | Dictionary (EOS_PlayerDataStorage_FileMetadata) |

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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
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
| `result_code` | Result |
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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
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

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `file_count` | int |
