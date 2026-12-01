#pragma once
#include "eos_lobby.h"
#include "eosg_platform_generation.h"
#include "godot_cpp/classes/ref_counted.hpp"

namespace godot {

class EOSGLobbyModification : public RefCounted {
    GDCLASS(EOSGLobbyModification, RefCounted)

private:
    EOS_HLobbyModification m_internal = nullptr;
    uint64_t m_platform_generation = 0;
    static void _bind_methods();

public:
    int add_attribute(const String &key, Variant value, int visibility);
    int add_member_attribute(const String &key, Variant value, int visibility);
    int remove_attribute(const String &key);
    int remove_member_attribute(const String &key);
    int set_allowed_platform_ids(const TypedArray<int> &platform_ids);
    int set_bucket_id(const String &bucket_id);
    int set_invites_allowed(bool invites_allowed);
    int set_max_members(int max_members);
    int set_permission_level(int permission_level);

    EOSGLobbyModification(){};
    ~EOSGLobbyModification() {
        if (m_internal != nullptr && eosg_is_current_platform(m_platform_generation)) {
            EOS_LobbyModification_Release(m_internal);
            m_internal = nullptr;
        }
    };

    void set_internal(EOS_HLobbyModification p_internal) {
        m_internal = p_internal;
        m_platform_generation = eosg_current_platform_generation();
    }

    EOS_HLobbyModification get_internal() {
        return m_internal;
    }
};
}
