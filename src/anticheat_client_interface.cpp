#include "ieos.h"
using namespace godot;

bool IEOS::anticheat_client_interface_is_available() {
    return s_antiCheatClientInterface != nullptr;
}

Dictionary IEOS::anticheat_client_interface_get_system_requirement_status(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatClientInterface, eosg_invalid_state_result());
    ERR_FAIL_NULL_V(p_options, eosg_invalid_state_result());

    LocalVector<char> reason;
    reason.resize(512);

    EOS_AntiCheatClient_GetSystemRequirementStatusOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATCLIENT_GETSYSTEMREQUIREMENTSTATUS_API_LATEST;
    options.ClientSystemConfig = static_cast<EOS_EAntiCheatCommonClientSystemConfig>(static_cast<int64_t>(p_options->get("client_system_config")));
    options.OutReasonLength = reason.size();

    EOS_EAntiCheatClientSystemRequirementStatus status = EOS_EAntiCheatClientSystemRequirementStatus::EOS_ACCSRS_NotMet;
    reason[0] = '\0';
    EOS_EResult res = EOS_AntiCheatClient_GetSystemRequirementStatus(s_antiCheatClientInterface, &options, &status, reason.ptr());

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["requirement_status"] = static_cast<int>(status);
    ret["reason"] = res == EOS_EResult::EOS_Success ? String::utf8(reason.ptr()) : String("");
    return ret;
}

Dictionary IEOS::anticheat_client_interface_get_persistent_setting(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_antiCheatClientInterface, eosg_invalid_state_result());
    ERR_FAIL_NULL_V(p_options, eosg_invalid_state_result());

    LocalVector<char> string_value;
    string_value.resize(EOS_ANTICHEATCLIENT_PERSISTENTSETTING_MAX_VALUE_LENGTH);

    EOS_AntiCheatClient_GetPersistentSettingOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_ANTICHEATCLIENT_GETPERSISTENTSETTING_API_LATEST;
    options.Setting = static_cast<EOS_EAntiCheatClientPersistentSetting>(static_cast<int64_t>(p_options->get("setting")));
    options.OutValueStringBufferLength = string_value.size();

    EOS_AntiCheatClient_PersistentSettingValue value;
    memset(&value, 0, sizeof(value));
    string_value[0] = '\0';
    EOS_EResult res = EOS_AntiCheatClient_GetPersistentSetting(s_antiCheatClientInterface, &options, &value, string_value.ptr());

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    if (res != EOS_EResult::EOS_Success) {
        ret["value"] = Variant();
        ret["is_default_value"] = false;
        return ret;
    }
    ret["is_default_value"] = EOSG_GET_BOOL(value.bIsDefaultValue);
    switch (value.ValueType) {
        case EOS_EAttributeType::EOS_AT_BOOLEAN:
            ret["value"] = EOSG_GET_BOOL(value.Value.AsBool);
            break;
        case EOS_EAttributeType::EOS_AT_INT64:
            ret["value"] = static_cast<int64_t>(value.Value.AsInt64);
            break;
        case EOS_EAttributeType::EOS_AT_STRING:
            ret["value"] = String::utf8(value.Value.AsUtf8 ? value.Value.AsUtf8 : string_value.ptr());
            break;
        default:
            ret["value"] = Variant();
            break;
    }
    return ret;
}
