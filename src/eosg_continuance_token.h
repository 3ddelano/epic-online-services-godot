#pragma once
#include "eos_common.h"
#include "eosg_platform_generation.h"
#include "godot_cpp/classes/ref_counted.hpp"
#include "godot_cpp/templates/local_vector.hpp"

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

    String to_string() {
        if (get_internal() == nullptr) {
            return "ContinuanceToken[invalid]";
        }
        int32_t outBufferLength = 0;
        EOS_ContinuanceToken_ToString(m_internal, nullptr, &outBufferLength);

        LocalVector<char> outBuffer;
        outBuffer.resize(outBufferLength + 1);

        EOS_EResult res = EOS_ContinuanceToken_ToString(m_internal, outBuffer.ptr(), &outBufferLength);

        if (res == EOS_EResult::EOS_Success) {
            return String("ContinuanceToken[") + String::utf8(outBuffer.ptr()) + String("]");
        }

        return "ContinuanceToken[to_string failed]";
    }
};
}
