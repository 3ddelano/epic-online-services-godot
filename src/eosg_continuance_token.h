#pragma once
#include "eos_common.h"
#include "eosg_platform_generation.h"
#include "godot_cpp/classes/ref_counted.hpp"

namespace godot {

class EOSGContinuanceToken : public RefCounted {
    GDCLASS(EOSGContinuanceToken, RefCounted)

private:
    EOS_ContinuanceToken m_internal = nullptr;
    uint64_t m_platform_generation = 0;
    static void _bind_methods(){};

public:
    EOSGContinuanceToken(){};
    ~EOSGContinuanceToken(){};

    void set_internal(EOS_ContinuanceToken p_internal) {
        m_internal = p_internal;
        m_platform_generation = eosg_current_platform_generation();
    }

    EOS_ContinuanceToken get_internal() const {
        return eosg_is_current_platform(m_platform_generation) ? m_internal : nullptr;
    }
};
}
