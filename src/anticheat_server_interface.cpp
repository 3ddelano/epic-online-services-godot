#include "ieos.h"
using namespace godot;

Dictionary IEOS::anticheat_server_interface_protect_message(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatServerInterface, {});
    CharString p_client_handle = VARIANT_TO_CHARSTRING(p_options->get("client_handle"));
    PackedByteArray p_data = p_options->get("data");
    int data_length_bytes = p_data.size();
    int out_buffer_size_bytes = p_options->get("out_buffer_size_bytes");

    EOS_AntiCheatServer_ProtectMessageOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATSERVER_PROTECTMESSAGE_API_LATEST;
    options.ClientHandle = _anticheat_id_to_handle(anticheat_server_handles, p_client_handle);
    options.DataLengthBytes = static_cast<uint32_t>(data_length_bytes);
    options.Data = p_data.ptr();
    options.OutBufferSizeBytes = static_cast<uint32_t>(out_buffer_size_bytes);

    uint32_t outBytesWritten = 0;
    PackedByteArray outBuffer;
    outBuffer.resize(out_buffer_size_bytes);

    EOS_EResult res = EOS_AntiCheatServer_ProtectMessage(s_antiCheatServerInterface, &options, outBuffer.ptrw(), &outBytesWritten);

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

Dictionary IEOS::anticheat_server_interface_unprotect_message(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatServerInterface, {});
    CharString p_client_handle = VARIANT_TO_CHARSTRING(p_options->get("client_handle"));
    PackedByteArray p_data = p_options->get("data");
    int data_length_bytes = p_data.size();

    int out_buffer_size_bytes = p_options->get("out_buffer_size_bytes");

    EOS_AntiCheatServer_UnprotectMessageOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATSERVER_UNPROTECTMESSAGE_API_LATEST;
    options.ClientHandle = _anticheat_id_to_handle(anticheat_server_handles, p_client_handle);
    options.DataLengthBytes = static_cast<uint32_t>(data_length_bytes);
    options.Data = p_data.ptr();
    options.OutBufferSizeBytes = static_cast<uint32_t>(out_buffer_size_bytes);

    uint32_t outBytesWritten = 0;
    PackedByteArray outBuffer;
    outBuffer.resize(out_buffer_size_bytes);

    EOS_EResult res = EOS_AntiCheatServer_UnprotectMessage(s_antiCheatServerInterface, &options, outBuffer.ptrw(), &outBytesWritten);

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

int IEOS::anticheat_server_interface_log_event(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatServerInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));
    CharString p_client_handle = VARIANT_TO_CHARSTRING(p_options->get("client_handle"));
    int p_event_id = p_options->get("event_id");
    Array p_params = p_options->get("params");

    int params_count = p_params.size();
    LocalVector<EOS_AntiCheatCommon_LogEventParamPair> params;
    params.resize(params_count);
    Vector<CharString> param_strings;
    param_strings.resize(params_count);
    for (int i = 0; i < params_count; i++) {
        Variant param = p_params[i];

        if (param.get_type() == Variant::INT) {
            params[i].ParamValueType = EOS_EAntiCheatCommonEventParamType::EOS_ACCEPT_Int64;
            params[i].ParamValue.Int64 = param;
        } else if (param.get_type() == Variant::STRING) {
            params[i].ParamValueType = EOS_EAntiCheatCommonEventParamType::EOS_ACCEPT_String;
            param_strings.write[i] = VARIANT_TO_CHARSTRING(param);
            params[i].ParamValue.String = param_strings[i].get_data();
        } else if (param.get_type() == Variant::VECTOR3) {
            params[i].ParamValueType = EOS_EAntiCheatCommonEventParamType::EOS_ACCEPT_Vector3f;
            Vector3 vec = param;
            params[i].ParamValue.Vec3f.x = vec.x;
            params[i].ParamValue.Vec3f.y = vec.y;
            params[i].ParamValue.Vec3f.z = vec.z;
        } else if (param.get_type() == Variant::FLOAT) {
            params[i].ParamValueType = EOS_EAntiCheatCommonEventParamType::EOS_ACCEPT_Float;
            params[i].ParamValue.Float = param;
        } else if (param.get_type() == Variant::QUATERNION) {
            Quaternion quat = param;
            params[i].ParamValueType = EOS_EAntiCheatCommonEventParamType::EOS_ACCEPT_Quat;
            params[i].ParamValue.Quat.x = quat.x;
            params[i].ParamValue.Quat.y = quat.y;
            params[i].ParamValue.Quat.z = quat.z;
            params[i].ParamValue.Quat.w = quat.w;
        } else {
            ERR_FAIL_V_MSG(static_cast<int>(EOS_EResult::EOS_InvalidParameters), "Invalid param type provided.");
        }
    }

    EOS_AntiCheatCommon_LogEventOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATCOMMON_LOGEVENT_API_LATEST;
    options.ClientHandle = _anticheat_id_to_handle(anticheat_server_handles, p_client_handle);
    options.EventId = static_cast<uint32_t>(p_event_id);
    options.ParamsCount = params_count;
    options.Params = params.ptr();

    return static_cast<int>(EOS_AntiCheatServer_LogEvent(s_antiCheatServerInterface, &options));
}
