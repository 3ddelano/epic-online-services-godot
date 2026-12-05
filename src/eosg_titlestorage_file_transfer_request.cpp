#include "eosg_titlestorage_file_transfer_request.h"
#include "eos_titlestorage.h"
#include "utils.h"

using namespace godot;

void EOSGTitleStorageFileTransferRequest::_bind_methods() {
    ClassDB::bind_method(D_METHOD("cancel_request"), &EOSGTitleStorageFileTransferRequest::cancel_request);
    ClassDB::bind_method(D_METHOD("get_file_request_state"), &EOSGTitleStorageFileTransferRequest::get_file_request_state);
    ClassDB::bind_method(D_METHOD("get_filename"), &EOSGTitleStorageFileTransferRequest::get_filename);
}

int EOSGTitleStorageFileTransferRequest::get_file_request_state() {
    ERR_FAIL_NULL_V_MSG(get_internal(), static_cast<int>(EOS_EResult::EOS_InvalidState), "EOSGTitleStorageFileTransferRequest has no EOS handle, or the platform it came from was released.");
    return static_cast<int>(EOS_TitleStorageFileTransferRequest_GetFileRequestState(m_internal));
}

Dictionary EOSGTitleStorageFileTransferRequest::get_filename() {
    ERR_FAIL_NULL_V_MSG(get_internal(), eosg_invalid_state_result(), "EOSGTitleStorageFileTransferRequest has no EOS handle, or the platform it came from was released.");
    char outBuffer[EOS_TITLESTORAGE_FILENAME_MAX_LENGTH_BYTES + 1] = {};
    int32_t outBufferLength = 0;
    EOS_EResult result = EOS_TitleStorageFileTransferRequest_GetFilename(m_internal, sizeof(outBuffer), outBuffer, &outBufferLength);
    Dictionary ret;
    ret["result_code"] = static_cast<int>(result);
    ret["filename"] = eosg_get_string(outBuffer);
    return ret;
}

int EOSGTitleStorageFileTransferRequest::cancel_request() {
    ERR_FAIL_NULL_V_MSG(get_internal(), static_cast<int>(EOS_EResult::EOS_InvalidState), "EOSGTitleStorageFileTransferRequest has no EOS handle, or the platform it came from was released.");
    return static_cast<int>(EOS_TitleStorageFileTransferRequest_CancelRequest(m_internal));
}