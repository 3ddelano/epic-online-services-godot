#include "godot_cpp/variant/packed_byte_array.hpp"
#include "ieos.h"

using namespace godot;

Ref<EOSGTitleStorageFileTransferRequest> IEOS::titlestorage_interface_read_file(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_titleStorageInterface, EOSGRequest::failed<EOSGTitleStorageFileTransferRequest>(EOS_EResult::EOS_InvalidState));
    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    CharString filename = VARIANT_TO_CHARSTRING(p_options->get("filename"));
    int read_chunk_length_bytes = p_options->get("read_chunk_length_bytes");

    EOS_TitleStorage_ReadFileOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_TITLESTORAGE_READFILE_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.Filename = filename.get_data();
    options.ReadChunkLengthBytes = static_cast<uint32_t>(read_chunk_length_bytes);
    options.ReadFileDataCallback = [](const EOS_TitleStorage_ReadFileDataCallbackInfo *data) {
        Dictionary ret;
        ERR_FAIL_NULL_V(IEOS::get_singleton()->get_request(data->ClientData).request, EOS_TitleStorage_EReadResult::EOS_TS_RR_CancelRequest);
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = EOSG_GET_STRING(data->Filename);
        ret["total_file_size_bytes"] = static_cast<int>(data->TotalFileSizeBytes);
        ret["is_last_chunk"] = EOSG_GET_BOOL(data->bIsLastChunk);
        ret["data_chunk_length_bytes"] = static_cast<int>(data->DataChunkLengthBytes);

        PackedByteArray data_chunk;
        data_chunk.resize(data->DataChunkLengthBytes);
        memcpy(data_chunk.ptrw(), data->DataChunk, data->DataChunkLengthBytes);
        ret["data_chunk"] = data_chunk;

        IEOS::get_singleton()->emit_request_signal(data->ClientData, "read_file_data", ret);
        return EOS_TitleStorage_EReadResult::EOS_TS_RR_ContinueReading;
    };
    options.FileTransferProgressCallback = [](const EOS_TitleStorage_FileTransferProgressCallbackInfo *data) {
        Dictionary ret;
        ERR_FAIL_NULL(IEOS::get_singleton()->get_request(data->ClientData).request);
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = EOSG_GET_STRING(data->Filename);
        ret["bytes_transferred"] = static_cast<int>(data->BytesTransferred);
        ret["total_file_size_bytes"] = static_cast<int>(data->TotalFileSizeBytes);
        IEOS::get_singleton()->emit_request_signal(data->ClientData, "file_transfer_progress", ret);
    };

    Ref<EOSGTitleStorageFileTransferRequest> transfer_request;
    transfer_request.instantiate();
    EOS_HTitleStorageFileTransferRequest handle = EOS_TitleStorage_ReadFile(s_titleStorageInterface, &options, begin_request(p_options, transfer_request), [](const EOS_TitleStorage_ReadFileCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<EOSGRequest> request = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode).request;
        ERR_FAIL_NULL(request);
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["filename"] = EOSG_GET_STRING(data->Filename);
        request->complete(ret);
    });

    transfer_request->set_internal(handle);
    return transfer_request;
}
