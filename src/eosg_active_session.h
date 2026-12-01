#pragma once
#include "eos_sessions.h"
#include "eosg_platform_generation.h"
#include "godot_cpp/classes/ref_counted.hpp"

namespace godot {

class EOSGActiveSession : public RefCounted {
    GDCLASS(EOSGActiveSession, RefCounted)

private:
    EOS_HActiveSession m_internal = nullptr;
    uint64_t m_platform_generation = 0;
    static void _bind_methods();

public:
    Dictionary copy_info();
    String get_registered_player_by_index(int index);
    int get_registered_player_count();

    EOSGActiveSession(){};
    ~EOSGActiveSession() {
        if (m_internal != nullptr && eosg_is_current_platform(m_platform_generation)) {
            EOS_ActiveSession_Release(m_internal);
            m_internal = nullptr;
        }
    };

    void set_internal(EOS_HActiveSession p_internal) {
        m_internal = p_internal;
        m_platform_generation = eosg_current_platform_generation();
    }

    EOS_HActiveSession get_internal() {
        return m_internal;
    }
};
}
