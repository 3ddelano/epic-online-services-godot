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
