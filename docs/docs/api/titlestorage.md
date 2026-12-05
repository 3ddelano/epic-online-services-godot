---
title: TitleStorage
---

# TitleStorage

GDScript: `EOS.TitleStorage`. C#: `EOSG.TitleStorage`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HStorage](../heos/hstorage.md). Classes: [EOSGFileTransferRequest](./eosgfiletransferrequest.md). Guide: [Cloud saves](../topics/cloud-saves.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Functions

### copy_all_file_metadata

```gdscript
EOS.TitleStorage.TitleStorageInterface.copy_all_file_metadata(options: CopyAllFileMetadataOptions) -> Array[Dictionary]
```

C#: `TitleStorage.TitleStorageInterface.CopyAllFileMetadata` returns `FileMetadata[]`.

SDK: [EOS_TitleStorage_CopyFileMetadataAtIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-title-storage-copy-file-metadata-at-index)

Calls `get_file_metadata_count`, then `copy_file_metadata_at_index` for each index, and returns every item, each a [Dictionary (EOS_TitleStorage_FileMetadata)](#eos_titlestorage_filemetadata). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllFileMetadataOptions` ([EOS_TitleStorage_CopyFileMetadataAtIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-copy-file-metadata-at-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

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
| `result_code` | [Result](./enums.md#result) |
| `metadata` | [Dictionary (EOS_TitleStorage_FileMetadata)](#eos_titlestorage_filemetadata) |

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
| `result_code` | [Result](./enums.md#result) |
| `metadata` | [Dictionary (EOS_TitleStorage_FileMetadata)](#eos_titlestorage_filemetadata) |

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

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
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

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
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
| `list_of_tags` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `file_count` | int |

### read_file

```gdscript
EOS.TitleStorage.TitleStorageInterface.read_file(options: ReadFileOptions) -> EOSGTitleStorageFileTransferRequest
```

C#: `TitleStorage.TitleStorageInterface.ReadFile` returns `FileTransferRequest<ReadFileResult>`.

SDK: [EOS_TitleStorage_ReadFile](https://dev.epicgames.com/docs/api-ref/functions/eos-title-storage-read-file)

Options: `ReadFileOptions` ([EOS_TitleStorage_ReadFileOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-read-file-options))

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

Returns [EOSGTitleStorageFileTransferRequest](./eosgfiletransferrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `filename` | String |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_TitleStorage_FileMetadata

SDK: [EOS_TitleStorage_FileMetadata](https://dev.epicgames.com/docs/api-ref/structs/eos-title-storage-file-metadata)

| Key | Type |
| --- | --- |
| `file_size_bytes` | int |
| `md5_hash` | String |
| `filename` | String |
| `unencrypted_data_size_bytes` | int |
