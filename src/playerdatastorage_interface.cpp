#include "godot_cpp/variant/packed_byte_array.hpp"
#include "ieos.h"

using namespace godot;

Variant IEOS::playerdatastorage_interface_read_file(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_playerDataStorageInterface, Variant());
    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    CharString filename = VARIANT_TO_CHARSTRING(p_options->get("filename"));
    int read_chunk_length_bytes = p_options->get("read_chunk_length_bytes");

    EOS_PlayerDataStorage_ReadFileOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_PLAYERDATASTORAGE_READFILE_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.Filename = filename.get_data();
    options.ReadChunkLengthBytes = static_cast<uint32_t>(read_chunk_length_bytes);
    options.ReadFileDataCallback = [](const EOS_PlayerDataStorage_ReadFileDataCallbackInfo *data) {
        Dictionary ret;
        Ref<RefCounted> client_data = IEOS::get_singleton()->get_request(data->ClientData);
        ERR_FAIL_NULL_V(client_data, EOS_PlayerDataStorage_EReadResult::EOS_RR_CancelRequest);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = data->Filename;
        ret["total_file_size_bytes"] = static_cast<int>(data->TotalFileSizeBytes);
        ret["is_last_chunk"] = EOSG_GET_BOOL(data->bIsLastChunk);
        ret["data_chunk_length_bytes"] = static_cast<int>(data->DataChunkLengthBytes);

        PackedByteArray data_chunk;
        data_chunk.resize(data->DataChunkLengthBytes);
        memcpy(data_chunk.ptrw(), data->DataChunk, data->DataChunkLengthBytes);
        ret["data_chunk"] = data_chunk;

        IEOS::get_singleton()->emit_signal_deferred("playerdatastorage_interface_read_file_data_callback", ret);
        IEOS::get_singleton()->emit_transfer_request_signal(data->ClientData, "read_file_data", ret);
        return EOS_PlayerDataStorage_EReadResult::EOS_RR_ContinueReading;
    };
    options.FileTransferProgressCallback = [](const EOS_PlayerDataStorage_FileTransferProgressCallbackInfo *data) {
        Dictionary ret;
        Ref<RefCounted> client_data = IEOS::get_singleton()->get_request(data->ClientData);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = data->Filename;
        ret["bytes_transferred"] = static_cast<int>(data->BytesTransferred);
        ret["total_file_size_bytes"] = static_cast<int>(data->TotalFileSizeBytes);
        IEOS::get_singleton()->emit_signal_deferred("playerdatastorage_interface_file_transfer_progress_callback", ret);
        IEOS::get_singleton()->emit_transfer_request_signal(data->ClientData, "file_transfer_progress", ret);
    };

    Ref<EOSGPlayerDataStorageFileTransferRequest> transfer_request;
    transfer_request.instantiate();
    EOS_HPlayerDataStorageFileTransferRequest handle = EOS_PlayerDataStorage_ReadFile(s_playerDataStorageInterface, &options, begin_request(p_options, transfer_request), [](const EOS_PlayerDataStorage_ReadFileCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<EOSGFileTransferRequest> transfer_request = IEOS::get_singleton()->get_transfer_request(data->ClientData);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = data->Filename;
        IEOS::get_singleton()->emit_signal_deferred("playerdatastorage_interface_read_file_callback", ret);
        if (transfer_request.is_valid()) {
            transfer_request->emit_signal_deferred("completed", ret);
        }
    });

    transfer_request->set_internal(handle);
    return transfer_request;
}

Variant IEOS::playerdatastorage_interface_write_file(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_playerDataStorageInterface, Variant());
    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    CharString filename = VARIANT_TO_CHARSTRING(p_options->get("filename"));
    PackedByteArray data = p_options->get("data");
    int chunk_length_bytes = p_options->get("chunk_length_bytes");

    EOS_PlayerDataStorage_WriteFileOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_PLAYERDATASTORAGE_WRITEFILE_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.Filename = filename.get_data();
    options.ChunkLengthBytes = static_cast<uint32_t>(chunk_length_bytes);
    p_options->set("written_buffer_length_bytes", 0);

    options.WriteFileDataCallback = [](const EOS_PlayerDataStorage_WriteFileDataCallbackInfo *data, void *outDataBuffer, uint32_t *bytesWritten) {
        Dictionary ret;
        Ref<RefCounted> client_data = IEOS::get_singleton()->get_request(data->ClientData);
        ERR_FAIL_NULL_V(client_data, EOS_PlayerDataStorage_EWriteResult::EOS_WR_CancelRequest);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = data->Filename;
        ret["data_buffer_length_bytes"] = static_cast<int>(data->DataBufferLengthBytes);

        int written_buffer_length_bytes = client_data->get("written_buffer_length_bytes");
        PackedByteArray data_buffer = client_data->get("data");

        IEOS::get_singleton()->emit_signal_deferred("playerdatastorage_interface_write_file_data_callback", ret);
        IEOS::get_singleton()->emit_transfer_request_signal(data->ClientData, "write_file_data", ret);

        *bytesWritten = 0;
        uint32_t remaining = static_cast<uint32_t>(MAX(data_buffer.size() - written_buffer_length_bytes, 0));
        uint32_t bytes_to_write = std::min(data->DataBufferLengthBytes, remaining);
        if (bytes_to_write > 0) {
            memcpy(outDataBuffer, data_buffer.ptr() + written_buffer_length_bytes, bytes_to_write);
            *bytesWritten = static_cast<uint32_t>(bytes_to_write);
            written_buffer_length_bytes += bytes_to_write;
            client_data->set("written_buffer_length_bytes", written_buffer_length_bytes);

            if (written_buffer_length_bytes == data_buffer.size()) {
                return EOS_PlayerDataStorage_EWriteResult::EOS_WR_CompleteRequest;
            }
            return EOS_PlayerDataStorage_EWriteResult::EOS_WR_ContinueWriting;
        }
        return EOS_PlayerDataStorage_EWriteResult::EOS_WR_CompleteRequest;
    };
    options.FileTransferProgressCallback = [](const EOS_PlayerDataStorage_FileTransferProgressCallbackInfo *data) {
        Dictionary ret;
        Ref<RefCounted> client_data = IEOS::get_singleton()->get_request(data->ClientData);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = data->Filename;
        ret["bytes_transferred"] = static_cast<int>(data->BytesTransferred);
        ret["total_file_size_bytes"] = static_cast<int>(data->TotalFileSizeBytes);
        IEOS::get_singleton()->emit_signal_deferred("playerdatastorage_interface_file_transfer_progress_callback", ret);
        IEOS::get_singleton()->emit_transfer_request_signal(data->ClientData, "file_transfer_progress", ret);
    };

    Ref<EOSGPlayerDataStorageFileTransferRequest> transfer_request;
    transfer_request.instantiate();
    EOS_HPlayerDataStorageFileTransferRequest handle = EOS_PlayerDataStorage_WriteFile(s_playerDataStorageInterface, &options, begin_request(p_options, transfer_request), [](const EOS_PlayerDataStorage_WriteFileCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<EOSGFileTransferRequest> transfer_request = IEOS::get_singleton()->get_transfer_request(data->ClientData);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = data->Filename;
        IEOS::get_singleton()->emit_signal_deferred("playerdatastorage_interface_write_file_callback", ret);
        if (transfer_request.is_valid()) {
            transfer_request->emit_signal_deferred("completed", ret);
        }
    });

    transfer_request->set_internal(handle);
    return transfer_request;
}
