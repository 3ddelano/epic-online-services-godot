#pragma once
#include "eosg_includes.h"
#include "eosg_file_transfer_request.h"

class EOSGFileTransferRequest : public RefCounted {
    GDCLASS(EOSGFileTransferRequest, RefCounted)

protected:
    static void _bind_methods() {
#ifdef GDEXTENSION
    // godot-cpp >= 4.4 added a hash argument to BIND_VIRTUAL_METHOD.
    #if GODOT_CPP_VERSION_MAJOR > 4 || (GODOT_CPP_VERSION_MAJOR == 4 && GODOT_CPP_VERSION_MINOR >= 4)
        BIND_VIRTUAL_METHOD(EOSGFileTransferRequest, get_file_request_state, 0);
        BIND_VIRTUAL_METHOD(EOSGFileTransferRequest, get_filename, 0);
        BIND_VIRTUAL_METHOD(EOSGFileTransferRequest, cancel_request, 0);
    #else
        BIND_VIRTUAL_METHOD(EOSGFileTransferRequest, get_file_request_state);
        BIND_VIRTUAL_METHOD(EOSGFileTransferRequest, get_filename);
        BIND_VIRTUAL_METHOD(EOSGFileTransferRequest, cancel_request);
    #endif
#else
        ClassDB::bind_method(D_METHOD("get_file_request_state"), &EOSGFileTransferRequest::get_file_request_state);
        ClassDB::bind_method(D_METHOD("get_filename"), &EOSGFileTransferRequest::get_filename);
        ClassDB::bind_method(D_METHOD("cancel_request"), &EOSGFileTransferRequest::cancel_request);
#endif

        ADD_SIGNAL(MethodInfo("read_file_data", PropertyInfo(Variant::DICTIONARY, "data")));
        ADD_SIGNAL(MethodInfo("write_file_data", PropertyInfo(Variant::DICTIONARY, "data")));
        ADD_SIGNAL(MethodInfo("file_transfer_progress", PropertyInfo(Variant::DICTIONARY, "data")));
        ADD_SIGNAL(MethodInfo("completed", PropertyInfo(Variant::DICTIONARY, "data")));
    }

private:
    void _emit_kept_alive(const Variant &p_self, const StringName &p_signal, const Dictionary &p_data) {
        emit_signal(p_signal, p_data);
    }

public:
    virtual int get_file_request_state() {
        return -1;
    }
    virtual Dictionary get_filename() {
        return Dictionary();
    }
    virtual int cancel_request() {
        return -1;
    }

    void emit_signal_deferred(const StringName &p_signal, const Dictionary &p_data) {
        callable_mp(this, &EOSGFileTransferRequest::_emit_kept_alive).call_deferred(Ref<EOSGFileTransferRequest>(this), p_signal, p_data);
    }

    EOSGFileTransferRequest(){};
    ~EOSGFileTransferRequest(){};
};
