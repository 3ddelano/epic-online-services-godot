#pragma once
#include "eos_common.h"
#include "godot_cpp/classes/ref_counted.hpp"
#include "godot_cpp/core/class_db.hpp"
#include "godot_cpp/variant/callable_method_pointer.hpp"
#include "godot_cpp/variant/dictionary.hpp"

namespace godot {

class EOSGRequest : public RefCounted {
    GDCLASS(EOSGRequest, RefCounted)

    Dictionary m_result;
    bool m_done = false;

    void _emit_kept_alive(const Variant &p_self, const StringName &p_signal, const Dictionary &p_data) {
        emit_signal(p_signal, p_data);
    }

protected:
    static void _bind_methods() {
        ClassDB::bind_method(D_METHOD("is_done"), &EOSGRequest::is_done);
        ClassDB::bind_method(D_METHOD("get_result"), &EOSGRequest::get_result);
        ADD_SIGNAL(MethodInfo("completed", PropertyInfo(Variant::DICTIONARY, "result")));
        ADD_SIGNAL(MethodInfo("progressed", PropertyInfo(Variant::DICTIONARY, "result")));
    }

public:
    bool is_done() const {
        return m_done;
    }

    Dictionary get_result() const {
        return m_result;
    }

    void emit_signal_deferred(const StringName &p_signal, const Dictionary &p_data) {
        callable_mp(this, &EOSGRequest::_emit_kept_alive).call_deferred(Ref<EOSGRequest>(this), p_signal, p_data);
    }

    void complete(const Dictionary &p_result) {
        if (m_done) {
            return;
        }
        EOS_EResult result_code = static_cast<EOS_EResult>(static_cast<int>(p_result.get("result_code", static_cast<int>(EOS_EResult::EOS_Success))));
        if (EOS_EResult_IsOperationComplete(result_code) == EOS_FALSE) {
            emit_signal_deferred("progressed", p_result);
            return;
        }
        m_result = p_result;
        m_done = true;
        emit_signal_deferred("completed", p_result);
    }

    template <typename T = EOSGRequest>
    static Ref<T> failed(EOS_EResult p_result_code) {
        Dictionary result;
        result["result_code"] = static_cast<int>(p_result_code);
        Ref<T> request;
        request.instantiate();
        request->complete(result);
        return request;
    }
};

}
