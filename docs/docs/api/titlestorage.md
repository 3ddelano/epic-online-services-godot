---
title: TitleStorage
---

# TitleStorage

GDScript: `EOS.TitleStorage`. C#: `EOSG.TitleStorage`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

## Functions

### copy_file_metadata_at_index

```gdscript
EOS.TitleStorage.TitleStorageInterface.copy_file_metadata_at_index(options: CopyFileMetadataAtIndexOptions) -> Dictionary
```

C#: `TitleStorage.TitleStorageInterface.CopyFileMetadataAtIndex` returns `CopyFileMetadataAtIndexResult`.

SDK: [EOS_TitleStorage_CopyFileMetadataAtIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-title-storage-copy-file-metadata-at-index)

Options: `CopyFileMetadataAtIndexOptions` ([EOS_TitleStorage_CopyFileMetadataAtIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-copy-file-metadata-at-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `metadata` | Dictionary (EOS_TitleStorage_FileMetadata) |

### copy_file_metadata_by_filename

```gdscript
EOS.TitleStorage.TitleStorageInterface.copy_file_metadata_by_filename(options: CopyFileMetadataByFilenameOptions) -> Dictionary
```

C#: `TitleStorage.TitleStorageInterface.CopyFileMetadataByFilename` returns `CopyFileMetadataByFilenameResult`.

SDK: [EOS_TitleStorage_CopyFileMetadataByFilename](https://dev.epicgames.com/docs/api-ref/functions/eos-title-storage-copy-file-metadata-by-filename)

Options: `CopyFileMetadataByFilenameOptions` ([EOS_TitleStorage_CopyFileMetadataByFilenameOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-copy-file-metadata-by-filename-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `filename` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `metadata` | Dictionary (EOS_TitleStorage_FileMetadata) |

### delete_cache

```gdscript
EOS.TitleStorage.TitleStorageInterface.delete_cache(options: DeleteCacheOptions) -> EOSGRequest
```

C#: `TitleStorage.TitleStorageInterface.DeleteCache` returns `Request<DeleteCacheResult>`.

SDK: [EOS_TitleStorage_DeleteCache](https://dev.epicgames.com/docs/api-ref/functions/eos-title-storage-delete-cache)

Options: `DeleteCacheOptions` ([EOS_TitleStorage_DeleteCacheOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-delete-cache-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |

### get_file_metadata_count

```gdscript
EOS.TitleStorage.TitleStorageInterface.get_file_metadata_count(options: GetFileMetadataCountOptions) -> int
```

C#: `TitleStorage.TitleStorageInterface.GetFileMetadataCount` returns `long`.

SDK: [EOS_TitleStorage_GetFileMetadataCount](https://dev.epicgames.com/docs/api-ref/functions/eos-title-storage-get-file-metadata-count)

Options: `GetFileMetadataCountOptions` ([EOS_TitleStorage_GetFileMetadataCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-get-file-metadata-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

### query_file

```gdscript
EOS.TitleStorage.TitleStorageInterface.query_file(options: QueryFileOptions) -> EOSGRequest
```

C#: `TitleStorage.TitleStorageInterface.QueryFile` returns `Request<QueryFileResult>`.

SDK: [EOS_TitleStorage_QueryFile](https://dev.epicgames.com/docs/api-ref/functions/eos-title-storage-query-file)

Options: `QueryFileOptions` ([EOS_TitleStorage_QueryFileOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-query-file-options))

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
EOS.TitleStorage.TitleStorageInterface.query_file_list(options: QueryFileListOptions) -> EOSGRequest
```

C#: `TitleStorage.TitleStorageInterface.QueryFileList` returns `Request<QueryFileListResult>`.

SDK: [EOS_TitleStorage_QueryFileList](https://dev.epicgames.com/docs/api-ref/functions/eos-title-storage-query-file-list)

Options: `QueryFileListOptions` ([EOS_TitleStorage_QueryFileListOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-query-file-list-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `list_of_tags` | Array |  |

Completes with:

| Key | Type |
| --- | --- |
| `result_code` | Result |
| `local_user_id` | String |
| `file_count` | int |
