#pragma once
#include "eos_ecom.h"
#include "eosg_platform_generation.h"
#include "godot_cpp/classes/ref_counted.hpp"

namespace godot {

class EOSGTransaction : public RefCounted {
    GDCLASS(EOSGTransaction, RefCounted)

protected:
    EOS_Ecom_HTransaction m_internal = nullptr;
    uint64_t m_platform_generation = 0;
    static void _bind_methods();

public:
    Dictionary copy_entitlement_by_index(int p_entitlement_index);
    int get_entitlement_count();
    String get_id();

    EOSGTransaction(){};
    ~EOSGTransaction() {
        if (m_internal != nullptr && eosg_is_current_platform(m_platform_generation)) {
            EOS_Ecom_Transaction_Release(m_internal);
            m_internal = nullptr;
        }
    };

    void set_internal(EOS_Ecom_HTransaction p_internal) {
        m_internal = p_internal;
        m_platform_generation = eosg_current_platform_generation();
    }

    EOS_Ecom_HTransaction get_internal() {
        return m_internal;
    }
};
}