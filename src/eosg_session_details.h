#pragma once
#include "eos_sessions.h"
#include "eosg_platform_generation.h"
#include "godot_cpp/classes/ref_counted.hpp"

namespace godot {

class EOSGSessionDetails : public RefCounted {
    GDCLASS(EOSGSessionDetails, RefCounted)

private:
    EOS_HSessionDetails m_internal = nullptr;
    uint64_t m_platform_generation = 0;
    static void _bind_methods();

public:
    Dictionary copy_info();
    Dictionary copy_session_attribute_by_index(int attribute_index);
    Dictionary copy_session_attribute_by_key(const String &attribute_key);
    int get_session_attribute_count();

    EOSGSessionDetails(){};
    ~EOSGSessionDetails() {
        if (m_internal != nullptr && eosg_is_current_platform(m_platform_generation)) {
            EOS_SessionDetails_Release(m_internal);
            m_internal = nullptr;
        }
    };

    void set_internal(EOS_HSessionDetails p_internal) {
        m_internal = p_internal;
        m_platform_generation = eosg_current_platform_generation();
    }

    EOS_HSessionDetails get_internal() {
        return m_internal;
    }
};
}
