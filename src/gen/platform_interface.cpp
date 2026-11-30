#include "ieos.h"
using namespace godot;

int IEOS::platform_interface_check_for_launcher_and_restart() {
    ERR_FAIL_NULL_V(s_platformInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));
    return static_cast<int>(EOS_Platform_CheckForLauncherAndRestart(s_platformInterface));
}

Dictionary IEOS::platform_interface_get_active_country_code(const String &p_local_user_id) {
    ERR_FAIL_NULL_V(s_platformInterface, {});
    CharString user_id = p_local_user_id.utf8();
    EOS_EpicAccountId localUserId = EOS_EpicAccountId_FromString(user_id.get_data());
    char OutBuffer[EOS_COUNTRYCODE_MAX_LENGTH + 1] = {};
    int32_t OutBufferLength = sizeof(OutBuffer);
    EOS_EResult res = EOS_Platform_GetActiveCountryCode(s_platformInterface, localUserId, OutBuffer, &OutBufferLength);

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["country_code"] = "";
    if (res == EOS_EResult::EOS_Success) {
        ret["country_code"] = String(OutBuffer);
    }
    return ret;
}

Dictionary IEOS::platform_interface_get_active_locale_code(const String &p_user_id) {
    ERR_FAIL_NULL_V(s_platformInterface, {});
    CharString user_id = p_user_id.utf8();
    EOS_EpicAccountId LocalUserId = EOS_EpicAccountId_FromString(user_id.get_data());
    char OutBuffer[EOS_LOCALECODE_MAX_LENGTH + 1] = {};
    int32_t OutBufferLength = sizeof(OutBuffer);
    EOS_EResult res = EOS_Platform_GetActiveLocaleCode(s_platformInterface, LocalUserId, OutBuffer, &OutBufferLength);

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["locale_code"] = "";
    if (res == EOS_EResult::EOS_Success) {
        ret["locale_code"] = String(OutBuffer);
    }
    return ret;
}

int IEOS::platform_interface_get_application_status() {
    ERR_FAIL_NULL_V(s_platformInterface, static_cast<int>(EOS_EApplicationStatus::EOS_AS_Foreground));
    EOS_EApplicationStatus status = EOS_Platform_GetApplicationStatus(s_platformInterface);
    return static_cast<int>(status);
}

int IEOS::platform_interface_get_network_status() {
    ERR_FAIL_NULL_V(s_platformInterface, static_cast<int>(EOS_ENetworkStatus::EOS_NS_Online));
    EOS_ENetworkStatus status = EOS_Platform_GetNetworkStatus(s_platformInterface);
    return static_cast<int>(status);
}

Dictionary IEOS::platform_interface_get_override_country_code() {
    ERR_FAIL_NULL_V(s_platformInterface, {});
    char OutBuffer[EOS_COUNTRYCODE_MAX_LENGTH + 1] = {};
    int32_t OutBufferLength = sizeof(OutBuffer);
    EOS_EResult res = EOS_Platform_GetOverrideCountryCode(s_platformInterface, OutBuffer, &OutBufferLength);

    Dictionary dict;
    dict["result_code"] = static_cast<int>(res);
    dict["country_code"] = "";
    if (res == EOS_EResult::EOS_Success) {
        dict["country_code"] = String(OutBuffer);
    }
    return dict;
}

Dictionary IEOS::platform_interface_get_override_locale_code() {
    ERR_FAIL_NULL_V(s_platformInterface, {});
    char OutBuffer[EOS_LOCALECODE_MAX_LENGTH + 1] = {};
    int32_t OutBufferLength = sizeof(OutBuffer);
    EOS_EResult res = EOS_Platform_GetOverrideLocaleCode(s_platformInterface, OutBuffer, &OutBufferLength);

    Dictionary dict;
    dict["result_code"] = static_cast<int>(res);
    dict["locale_code"] = "";
    if (res == EOS_EResult::EOS_Success) {
        dict["locale_code"] = String(OutBuffer);
    }
    return dict;
}

int IEOS::platform_interface_set_application_status(int p_status) {
    ERR_FAIL_NULL_V(s_platformInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));
    EOS_EResult result = EOS_Platform_SetApplicationStatus(s_platformInterface, static_cast<EOS_EApplicationStatus>(p_status));
    return static_cast<int>(result);
}

int IEOS::platform_interface_set_network_status(int p_status) {
    ERR_FAIL_NULL_V(s_platformInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));
    EOS_EResult result = EOS_Platform_SetNetworkStatus(s_platformInterface, static_cast<EOS_ENetworkStatus>(p_status));
    return static_cast<int>(result);
}

int IEOS::platform_interface_set_override_country_code(const String &p_country_code) {
    ERR_FAIL_NULL_V(s_platformInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));
    CharString country_code = p_country_code.utf8();
    return static_cast<int>(EOS_Platform_SetOverrideCountryCode(s_platformInterface, country_code.get_data()));
}

int IEOS::platform_interface_set_override_locale_code(const String &p_locale_code) {
    ERR_FAIL_NULL_V(s_platformInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));
    CharString locale_code = p_locale_code.utf8();
    return static_cast<int>(EOS_Platform_SetOverrideLocaleCode(s_platformInterface, locale_code.get_data()));
}
