#pragma once
#include "eosg_continuance_token.h"
#include "eosg_playerdatastorage_file_transfer_request.h"
#include "eosg_titlestorage_file_transfer_request.h"
#include "gen/handles.h"
#include "godot_cpp/core/memory.hpp"
#include "godot_cpp/templates/local_vector.hpp"
#include "godot_cpp/templates/vector.hpp"
#include "godot_cpp/variant/char_string.hpp"
#include "godot_cpp/variant/utility_functions.hpp"
#include "ieos.h"

using namespace godot;

static inline CharString eosg_variant_to_charstring(const Variant &p_value) {
    return p_value.get_type() == Variant::NIL ? CharString() : String(p_value).utf8();
}

static inline EOS_AntiCheatCommon_Vec3f eosg_variant_to_anticheat_vec3f(const Variant &p_value) {
    Vector3 value = p_value.get_type() == Variant::VECTOR3 ? Vector3(p_value) : Vector3();
    EOS_AntiCheatCommon_Vec3f ret;
    ret.x = value.x;
    ret.y = value.y;
    ret.z = value.z;
    return ret;
}

static inline EOS_AntiCheatCommon_Quat eosg_variant_to_anticheat_quat(const Variant &p_value) {
    Quaternion value = p_value.get_type() == Variant::QUATERNION ? Quaternion(p_value) : Quaternion();
    EOS_AntiCheatCommon_Quat ret;
    ret.w = value.w;
    ret.x = value.x;
    ret.y = value.y;
    ret.z = value.z;
    return ret;
}

#define VARIANT_TO_CHARSTRING(str) eosg_variant_to_charstring(str)
#define VARIANT_TO_EOS_BOOL(var) \
    ((var.get_type() == Variant::BOOL) ? ((var.operator bool()) ? EOS_TRUE : EOS_FALSE) : EOS_FALSE)
#define EOSG_GET_STRING(str) ((str == nullptr) ? String("") : String::utf8(str))
#define EOSG_GET_BOOL(eosBool) ((eosBool == EOS_TRUE) ? true : false)

#ifdef _MSC_VER
#define STRNCPY_S(dest, destsz, src, count) strncpy_s(dest, destsz, src, count)
#else
#define STRNCPY_S(dest, destsz, src, count) strncpy(dest, src, count)
#endif

#define EOSG_EOS_HANDLE_TO_WRAPPER(m_eos_handle, m_wrapper) \
    if (m_eos_handle == nullptr) {                          \
        return Variant();                                   \
    }                                                       \
    Ref<m_wrapper> wrapper = memnew(m_wrapper());           \
    wrapper->set_internal(m_eos_handle);                    \
    return wrapper;

#define PERSISTENT_CHAR_ARRAY_CREATE(array_name, storage_vector, count) \
    Vector<CharString> storage_vector;                                  \
    storage_vector.resize(count);                                       \
    LocalVector<const char *> array_name##_storage;                     \
    array_name##_storage.resize(count);                                 \
    const char **array_name = array_name##_storage.ptr();

#define PERSISTENT_CHAR_ARRAY_SET(array_name, storage_vector, index, variant_value) \
    storage_vector.write[index] = VARIANT_TO_CHARSTRING(variant_value);             \
    array_name[index] = storage_vector[index].get_data();

String eosg_epic_account_id_to_string(EOS_EpicAccountId accountId);

static EOS_EpicAccountId eosg_string_to_epic_account_id(const char *p_account_id) {
    EOS_EpicAccountId accountId = EOS_EpicAccountId_FromString(p_account_id);
    return accountId;
}

String eosg_product_user_id_to_string(EOS_ProductUserId localUserId);

static EOS_ProductUserId eosg_string_to_product_user_id(const char *p_account_id) {
    EOS_ProductUserId productUserId = EOS_ProductUserId_FromString(p_account_id);
    return productUserId;
}

static Variant eosg_auth_pin_grant_info_to_dict(const EOS_Auth_PinGrantInfo *pinGrantInfo) {
    if (pinGrantInfo == nullptr) {
        return Variant();
    }
    Dictionary ret;
    ret["user_code"] = EOSG_GET_STRING(pinGrantInfo->UserCode);
    ret["verification_uri"] = EOSG_GET_STRING(pinGrantInfo->VerificationURI);
    ret["expires_in"] = pinGrantInfo->ExpiresIn;
    ret["verification_uri_complete"] = EOSG_GET_STRING(pinGrantInfo->VerificationURIComplete);

    return ret;
}

static Variant eosg_continuance_token_to_wrapper(EOS_ContinuanceToken p_continuance_token) {
    EOSG_EOS_HANDLE_TO_WRAPPER(p_continuance_token, EOSGContinuanceToken);
}

#include "gen/auth_interface_utils.h"

#include "gen/connect_interface_utils.h"

static Variant eosg_auth_token_to_dict_and_release(EOS_Auth_Token *authToken) {
    if (authToken == nullptr) {
        return Variant();
    }
    Dictionary ret;
    ret["app"] = EOSG_GET_STRING(authToken->App);
    ret["client_id"] = EOSG_GET_STRING(authToken->ClientId);
    ret["account_id"] = eosg_epic_account_id_to_string(authToken->AccountId);
    ret["access_token"] = EOSG_GET_STRING(authToken->AccessToken);
    ret["expires_in"] = authToken->ExpiresIn;
    ret["expires_at"] = EOSG_GET_STRING(authToken->ExpiresAt);
    ret["auth_type"] = static_cast<int>(authToken->AuthType);
    ret["refresh_token"] = EOSG_GET_STRING(authToken->RefreshToken);
    ret["refresh_expires_in"] = authToken->RefreshExpiresIn;
    ret["refresh_expires_at"] = EOSG_GET_STRING(authToken->RefreshExpiresAt);
    EOS_Auth_Token_Release(authToken);
    return ret;
}

#include "gen/ecom_interface_utils.h"

#include "gen/user_info_interface_utils.h"

#include "gen/mods_interface_utils.h"

#include "gen/presence_interface_utils.h"

#include "gen/achievements_interface_utils.h"

#include "gen/custom_invites_interface_utils.h"

#include "gen/friends_interface_utils.h"

#include "gen/stats_interface_utils.h"

#include "gen/reports_interface_utils.h"

#include "gen/leaderboards_interface_utils.h"

#include "gen/metrics_interface_utils.h"

#include "gen/progression_snapshot_interface_utils.h"

#include "gen/kws_interface_utils.h"

#include "gen/rtc_interface_utils.h"

#include "gen/rtc_data_interface_utils.h"

#include "gen/p2p_interface_utils.h"

#include "gen/lobby_interface_utils.h"

#include "gen/playerdatastorage_interface_utils.h"

#include "gen/titlestorage_interface_utils.h"

#include "gen/sanctions_interface_utils.h"

#include "gen/sessions_interface_utils.h"

#include "gen/rtc_audio_interface_utils.h"

static Variant eosg_rtc_audio_audio_buffer_to_dict(EOS_RTCAudio_AudioBuffer *audio_buffer) {
    if (audio_buffer == nullptr) {
        return Variant();
    }

    Dictionary ret;
    ret["frames_count"] = static_cast<int>(audio_buffer->FramesCount);
    Array frames = Array();
    const uint32_t samples_count = audio_buffer->FramesCount * audio_buffer->Channels;
    for (uint32_t i = 0; i < samples_count; i++) {
        frames.append(audio_buffer->Frames[i]);
    }
    ret["frames"] = frames;
    ret["sample_rate"] = audio_buffer->SampleRate;
    ret["channels"] = audio_buffer->Channels;
    return ret;
}
