#include "ieos.h"

int IEOS::anticheat_client_interface_add_external_integrity_catalog(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatClientInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));
    CharString p_path_to_bin_file = VARIANT_TO_CHARSTRING(p_options->get("path_to_bin_file"));
    EOS_AntiCheatClient_AddExternalIntegrityCatalogOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATCLIENT_ADDEXTERNALINTEGRITYCATALOG_API_LATEST;
    CharString path_to_bin_file = ProjectSettings::get_singleton()->globalize_path(p_path_to_bin_file.get_data()).utf8();
    options.PathToBinFile = path_to_bin_file.get_data();

    return static_cast<int>(EOS_AntiCheatClient_AddExternalIntegrityCatalog(s_antiCheatClientInterface, &options));
}

Dictionary IEOS::anticheat_client_interface_protect_message(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatClientInterface, {});
    PackedByteArray p_data = p_options->get("data");
    int data_length_bytes = p_data.size();
    int out_buffer_size_bytes = p_options->get("out_buffer_size_bytes");

    EOS_AntiCheatClient_ProtectMessageOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATCLIENT_PROTECTMESSAGE_API_LATEST;
    options.DataLengthBytes = static_cast<uint32_t>(data_length_bytes);
    options.Data = p_data.ptr();
    options.OutBufferSizeBytes = static_cast<uint32_t>(out_buffer_size_bytes);

    uint32_t outBytesWritten = 0;
    PackedByteArray outBuffer;
    outBuffer.resize(out_buffer_size_bytes);

    EOS_EResult res = EOS_AntiCheatClient_ProtectMessage(s_antiCheatClientInterface, &options, outBuffer.ptrw(), &outBytesWritten);

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["out_buffer"] = Variant();
    ret["out_bytes_written"] = 0;
    if (res == EOS_EResult::EOS_Success) {
        outBuffer.resize(outBytesWritten);
        ret["out_buffer"] = outBuffer;
        ret["out_bytes_written"] = outBytesWritten;
    }
    return ret;
}

Dictionary IEOS::anticheat_client_interface_unprotect_message(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatClientInterface, {});
    PackedByteArray p_data = p_options->get("data");
    int data_length_bytes = p_data.size();
    int out_buffer_size_bytes = p_options->get("out_buffer_size_bytes");

    EOS_AntiCheatClient_UnprotectMessageOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATCLIENT_UNPROTECTMESSAGE_API_LATEST;
    options.DataLengthBytes = static_cast<uint32_t>(data_length_bytes);
    options.Data = p_data.ptr();
    options.OutBufferSizeBytes = static_cast<uint32_t>(out_buffer_size_bytes);

    uint32_t outBytesWritten = 0;
    PackedByteArray outBuffer;
    outBuffer.resize(out_buffer_size_bytes);

    EOS_EResult res = EOS_AntiCheatClient_UnprotectMessage(s_antiCheatClientInterface, &options, outBuffer.ptrw(), &outBytesWritten);

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["out_buffer"] = Variant();
    ret["out_bytes_written"] = 0;
    if (res == EOS_EResult::EOS_Success) {
        outBuffer.resize(outBytesWritten);
        ret["out_buffer"] = outBuffer;
        ret["out_bytes_written"] = outBytesWritten;
    }
    return ret;
}

bool IEOS::anticheat_client_interface_is_available() {
    return s_antiCheatClientInterface != nullptr;
}

int IEOS::anticheat_client_interface_get_module_build_id(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatClientInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));

    EOS_AntiCheatClient_GetModuleBuildIdOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATCLIENT_GETMODULEBUILDID_API_LATEST;

    uint32_t outModuleBuildId = 0;
    EOS_EResult res = EOS_AntiCheatClient_GetModuleBuildId(s_antiCheatClientInterface, &options, &outModuleBuildId);

    if (res != EOS_EResult::EOS_Success) {
        return 0;
    }

    return static_cast<int>(outModuleBuildId);
}
