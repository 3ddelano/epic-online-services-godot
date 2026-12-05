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
#include <limits>

using namespace godot;

static inline Dictionary eosg_invalid_state_result() {
    Dictionary ret;
    ret["result_code"] = static_cast<int>(EOS_EResult::EOS_InvalidState);
    return ret;
}

static inline Dictionary eosg_invalid_parameters_result() {
    Dictionary ret;
    ret["result_code"] = static_cast<int>(EOS_EResult::EOS_InvalidParameters);
    return ret;
}

template <typename T>
static inline bool eosg_int_to(const Variant &p_value, T &r_value) {
    int64_t value = p_value;
    if (value < static_cast<int64_t>(std::numeric_limits<T>::min()) || value > static_cast<int64_t>(std::numeric_limits<T>::max())) {
        return false;
    }
    r_value = static_cast<T>(value);
    return true;
}

static inline String eosg_get_string(const char *p_value) {
    return p_value == nullptr ? String() : String::utf8(p_value);
}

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

#include "gen/interface_utils.h"
