#include "ieos.h"
using namespace godot;

void IEOS::connect_interface_login(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL(s_connectInterface);
    Ref<RefCounted> p_credentials = p_options->get("credentials");
    Ref<RefCounted> p_user_login_info = p_options->get("user_login_info");
    CharString token = VARIANT_TO_CHARSTRING(p_credentials->get("token"));
    String p_display_name;
    String p_nsa_id_token;
    if (p_user_login_info != nullptr) {
        p_display_name = p_user_login_info->get("display_name");
        p_nsa_id_token = p_user_login_info->get("nsa_id_token");
    }
    CharString display_name = p_display_name.utf8();
    CharString nsa_id_token = p_nsa_id_token.utf8();

    EOS_Connect_Credentials credentials;
    memset(&credentials, 0, sizeof(credentials));
    credentials.ApiVersion = EOS_CONNECT_CREDENTIALS_API_LATEST;
    credentials.Type = static_cast<EOS_EExternalCredentialType>((int)p_credentials->get("type"));
    if (credentials.Type == EOS_EExternalCredentialType::EOS_ECT_DEVICEID_ACCESS_TOKEN) {
        credentials.Token = nullptr; //It needs to be nullptr for deviceid, otherwise login will fail
    } else {
        credentials.Token = token.get_data();
    }

    EOS_Connect_UserLoginInfo userLoginInfo;
    memset(&userLoginInfo, 0, sizeof(userLoginInfo));
    if (!p_display_name.is_empty()) {
        userLoginInfo.ApiVersion = EOS_CONNECT_USERLOGININFO_API_LATEST;
        userLoginInfo.DisplayName = display_name.get_data();
    }
    if (!p_nsa_id_token.is_empty()) {
        userLoginInfo.ApiVersion = EOS_CONNECT_USERLOGININFO_API_LATEST;
        userLoginInfo.NsaIdToken = nsa_id_token.get_data();
    }

    EOS_Connect_LoginOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_CONNECT_LOGIN_API_LATEST;
    options.Credentials = &credentials;
    if (!p_display_name.is_empty()) {
        options.UserLoginInfo = &userLoginInfo;
    }

    EOS_Connect_Login(s_connectInterface, &options, begin_request(p_options), [](const EOS_Connect_LoginCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["continuance_token"] = eosg_continuance_token_to_wrapper(data->ContinuanceToken);
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);

        if (data->ResultCode == EOS_EResult::EOS_Success) {
            ret["success"] = true;
            ret["pending"] = false;
        } else if (EOS_EResult_IsOperationComplete(data->ResultCode)) {
            ret["success"] = false;
            ret["pending"] = false;
        } else {
            ret["success"] = false;
            ret["pending"] = true;
        }

        IEOS::get_singleton()->emit_signal_deferred("connect_interface_login_callback", ret);
    });
}

void IEOS::connect_interface_create_user(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL(s_connectInterface);
    Ref<EOSGContinuanceToken> p_continuance_token = Object::cast_to<EOSGContinuanceToken>(p_options->get("continuance_token"));
    ERR_FAIL_NULL_MSG(p_continuance_token, "Error linking account. LinkAccountOptions.continuance_token is null.");
    ERR_FAIL_NULL_MSG(p_continuance_token->get_internal(), "Error linking account. EOSGContinuanceToken is null.");

    EOS_Connect_CreateUserOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_CONNECT_CREATEUSER_API_LATEST;
    options.ContinuanceToken = p_continuance_token->get_internal();

    EOS_Connect_CreateUser(s_connectInterface, &options, begin_request(p_options), [](const EOS_Connect_CreateUserCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);

        IEOS::get_singleton()->emit_signal_deferred("connect_interface_create_user_callback", ret);
    });
}

String IEOS::connect_interface_get_logged_in_user_by_index(int p_index) {
    ERR_FAIL_NULL_V(s_connectInterface, "");
    return eosg_product_user_id_to_string(EOS_Connect_GetLoggedInUserByIndex(s_connectInterface, p_index));
}

int IEOS::connect_interface_get_logged_in_users_count() {
    ERR_FAIL_NULL_V(s_connectInterface, 0);
    return static_cast<int>(EOS_Connect_GetLoggedInUsersCount(s_connectInterface));
}

int IEOS::connect_interface_get_login_status(const String &p_local_user_id) {
    ERR_FAIL_NULL_V(s_connectInterface, static_cast<int>(EOS_ELoginStatus::EOS_LS_NotLoggedIn));
    CharString local_user_id = p_local_user_id.utf8();
    EOS_ProductUserId localUserId = eosg_string_to_product_user_id(local_user_id.get_data());

    return static_cast<int>(EOS_Connect_GetLoginStatus(s_connectInterface, localUserId));
}

Dictionary IEOS::connect_interface_get_product_user_id_mapping(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_connectInterface, {});
    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    CharString target_product_user_id = VARIANT_TO_CHARSTRING(p_options->get("target_product_user_id"));
    int account_id_type = p_options->get("account_id_type");

    EOS_Connect_GetProductUserIdMappingOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_CONNECT_GETPRODUCTUSERIDMAPPING_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.AccountIdType = static_cast<EOS_EExternalAccountType>(account_id_type);
    options.TargetProductUserId = eosg_string_to_product_user_id(target_product_user_id.get_data());

    char outAccountId[EOS_CONNECT_EXTERNAL_ACCOUNT_ID_MAX_LENGTH + 1] = {};
    int32_t outAccountIdLength = sizeof(outAccountId);
    EOS_EResult res = EOS_Connect_GetProductUserIdMapping(s_connectInterface, &options, outAccountId, &outAccountIdLength);

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["account_id"] = EOSG_GET_STRING(outAccountId);
    return ret;
}

void IEOS::connect_interface_link_account(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL(s_connectInterface);
    Ref<EOSGContinuanceToken> p_continuance_token = Object::cast_to<EOSGContinuanceToken>(p_options->get("continuance_token"));
    ERR_FAIL_NULL_MSG(p_continuance_token, "Error linking account. LinkAccountOptions.continuance_token is null.");
    ERR_FAIL_NULL_MSG(p_continuance_token->get_internal(), "Error linking account. EOSGContinuanceToken is null.");

    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));

    EOS_Connect_LinkAccountOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_CONNECT_LINKACCOUNT_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.ContinuanceToken = p_continuance_token->get_internal();

    EOS_Connect_LinkAccount(s_connectInterface, &options, begin_request(p_options), [](const EOS_Connect_LinkAccountCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        IEOS::get_singleton()->emit_signal_deferred("connect_interface_link_account_callback", ret);
    });
}

void IEOS::connect_interface_verify_id_token(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL(s_connectInterface);
    Ref<RefCounted> p_id_token = p_options->get("id_token");
    CharString p_product_user_id = VARIANT_TO_CHARSTRING(p_id_token->get("product_user_id"));
    CharString p_json_web_token = VARIANT_TO_CHARSTRING(p_id_token->get("json_web_token"));

    EOS_Connect_IdToken idToken;
    memset(&idToken, 0, sizeof(idToken));
    idToken.ApiVersion = EOS_CONNECT_IDTOKEN_API_LATEST;
    idToken.ProductUserId = eosg_string_to_product_user_id(p_product_user_id.get_data());
    idToken.JsonWebToken = p_json_web_token.get_data();

    EOS_Connect_VerifyIdTokenOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_CONNECT_VERIFYIDTOKEN_API_LATEST;
    options.IdToken = &idToken;

    EOS_Connect_VerifyIdToken(s_connectInterface, &options, begin_request(p_options), [](const EOS_Connect_VerifyIdTokenCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<RefCounted> client_data = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode);
        ERR_FAIL_NULL(client_data);
        ret["client_data"] = client_data->get("client_data");
        ret["product_user_id"] = eosg_product_user_id_to_string(data->ProductUserId);
        ret["is_account_info_present"] = EOSG_GET_BOOL(data->bIsAccountInfoPresent);
        ret["account_id_type"] = static_cast<int>(data->AccountIdType);
        ret["account_id"] = EOSG_GET_STRING(data->AccountId);
        IEOS::get_singleton()->emit_signal_deferred("connect_interface_verify_id_token_callback", ret);
    });
}
