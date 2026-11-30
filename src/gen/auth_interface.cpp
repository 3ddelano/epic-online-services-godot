#include "ieos.h"
using namespace godot;

Dictionary IEOS::auth_interface_copy_id_token(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_authInterface, {});
    CharString account_id = VARIANT_TO_CHARSTRING(p_options->get("account_id"));

    EOS_Auth_CopyIdTokenOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_AUTH_COPYIDTOKEN_API_LATEST;
    options.AccountId = eosg_string_to_epic_account_id(account_id.get_data());

    EOS_Auth_IdToken *outToken = nullptr;
    EOS_EResult res = EOS_Auth_CopyIdToken(s_authInterface, &options, &outToken);

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["id_token"] = eosg_auth_id_token_to_dict_and_release(outToken);
    return ret;
}

void IEOS::auth_interface_delete_persistent_auth(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL(s_authInterface);
    CharString refresh_token = VARIANT_TO_CHARSTRING(p_options->get("refresh_token"));

    EOS_Auth_DeletePersistentAuthOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_AUTH_DELETEPERSISTENTAUTH_API_LATEST;
    options.RefreshToken = nullptr;

    if (refresh_token.length() != 0) {
        options.RefreshToken = refresh_token.get_data();
    }

    EOS_Auth_DeletePersistentAuth(s_authInterface, &options, begin_request(p_options), [](const EOS_Auth_DeletePersistentAuthCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        IEOS::get_singleton()->emit_signal_deferred("auth_interface_delete_persistent_auth_callback", ret);
    });
}

String IEOS::auth_interface_get_logged_in_account_by_index(int index) {
    ERR_FAIL_NULL_V(s_authInterface, "");
    EOS_EpicAccountId accountId = EOS_Auth_GetLoggedInAccountByIndex(s_authInterface, index);
    return eosg_epic_account_id_to_string(accountId);
}

int IEOS::auth_interface_get_logged_in_accounts_count() {
    ERR_FAIL_NULL_V(s_authInterface, 0);
    return static_cast<int>(EOS_Auth_GetLoggedInAccountsCount(s_authInterface));
}

int IEOS::auth_interface_get_login_status(const String &p_local_user_id) {
    ERR_FAIL_NULL_V(s_authInterface, static_cast<int>(EOS_ELoginStatus::EOS_LS_NotLoggedIn));
    CharString local_user_id = p_local_user_id.utf8();
    EOS_EpicAccountId accountId = eosg_string_to_epic_account_id(local_user_id.get_data());
    return static_cast<int>(EOS_Auth_GetLoginStatus(s_authInterface, accountId));
}

String IEOS::auth_interface_get_merged_account_by_index(const String &p_local_user_id, int index) {
    ERR_FAIL_NULL_V(s_authInterface, "");
    CharString local_user_id = p_local_user_id.utf8();
    EOS_EpicAccountId localUserId = eosg_string_to_epic_account_id(local_user_id.get_data());
    EOS_EpicAccountId accountId = EOS_Auth_GetMergedAccountByIndex(s_authInterface, localUserId, index);
    return eosg_epic_account_id_to_string(accountId);
}

int IEOS::auth_interface_get_merged_accounts_count(const String &p_local_user_id) {
    ERR_FAIL_NULL_V(s_authInterface, 0);
    CharString local_user_id = p_local_user_id.utf8();
    EOS_EpicAccountId localUserId = eosg_string_to_epic_account_id(local_user_id.get_data());
    return static_cast<int>(EOS_Auth_GetMergedAccountsCount(s_authInterface, localUserId));
}

Dictionary IEOS::auth_interface_get_selected_account_id(const String &p_local_user_id) {
    ERR_FAIL_NULL_V(s_authInterface, {});
    CharString local_user_id = p_local_user_id.utf8();
    EOS_EpicAccountId localUserId = eosg_string_to_epic_account_id(local_user_id.get_data());
    EOS_EpicAccountId outSelectedAccountId = nullptr;
    EOS_EResult res = EOS_Auth_GetSelectedAccountId(s_authInterface, localUserId, &outSelectedAccountId);

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["selected_account_id"] = eosg_epic_account_id_to_string(outSelectedAccountId);
    return ret;
}

void IEOS::auth_interface_link_account(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL(s_authInterface);
    Ref<EOSGContinuanceToken> p_continuance_token = Object::cast_to<EOSGContinuanceToken>(p_options->get("continuance_token"));
    ERR_FAIL_NULL_MSG(p_continuance_token, "Error linking account. LinkAccountOptions.continuance_token is null.");
    ERR_FAIL_NULL_MSG(p_continuance_token->get_internal(), "Error linking account. EOSGContinuanceToken is null.");

    CharString p_local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));

    EOS_Auth_LinkAccountOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_AUTH_LINKACCOUNT_API_LATEST;
    options.LinkAccountFlags = static_cast<EOS_ELinkAccountFlags>((int)p_options->get("link_account_flags"));
    options.ContinuanceToken = p_continuance_token->get_internal();
    options.LocalUserId = eosg_string_to_epic_account_id(p_local_user_id.get_data());

    EOS_Auth_LinkAccount(s_authInterface, &options, begin_request(p_options), [](const EOS_Auth_LinkAccountCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_epic_account_id_to_string(data->LocalUserId);
        ret["pin_grant_info"] = eosg_auth_pin_grant_info_to_dict(data->PinGrantInfo);
        ret["selected_account_id"] = eosg_epic_account_id_to_string(data->SelectedAccountId);
        IEOS::get_singleton()->emit_signal_deferred("auth_interface_link_account_callback", ret);
    });
}

void IEOS::auth_interface_logout(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL(s_authInterface);
    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));

    EOS_Auth_LogoutOptions logoutOptions;
    memset(&logoutOptions, 0, sizeof(logoutOptions));
    logoutOptions.ApiVersion = EOS_AUTH_LOGOUT_API_LATEST;
    logoutOptions.LocalUserId = eosg_string_to_epic_account_id(local_user_id.get_data());

    EOS_Auth_Logout(s_authInterface, &logoutOptions, begin_request(p_options), [](const EOS_Auth_LogoutCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_epic_account_id_to_string(data->LocalUserId);
        IEOS::get_singleton()->emit_signal_deferred("auth_interface_logout_callback", ret);
    });
}

void IEOS::auth_interface_query_id_token(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL(s_authInterface);
    CharString p_local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    CharString p_target_account_id = VARIANT_TO_CHARSTRING(p_options->get("target_account_id"));

    EOS_Auth_QueryIdTokenOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_AUTH_QUERYIDTOKEN_API_LATEST;
    options.LocalUserId = eosg_string_to_epic_account_id(p_local_user_id.get_data());
    options.TargetAccountId = eosg_string_to_epic_account_id(p_target_account_id.get_data());

    EOS_Auth_QueryIdToken(s_authInterface, &options, begin_request(p_options), [](const EOS_Auth_QueryIdTokenCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_epic_account_id_to_string(data->LocalUserId);
        ret["target_account_id"] = eosg_epic_account_id_to_string(data->TargetAccountId);
        IEOS::get_singleton()->emit_signal_deferred("auth_interface_query_id_token_callback", ret);
    });
}
