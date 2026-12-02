#pragma once
#include "eosg_request.h"

namespace godot {

class EOSGFileTransferRequest : public EOSGRequest {
    GDCLASS(EOSGFileTransferRequest, EOSGRequest)

private:
    static void _bind_methods() {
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

        ADD_SIGNAL(MethodInfo("read_file_data", PropertyInfo(Variant::DICTIONARY, "data")));
        ADD_SIGNAL(MethodInfo("write_file_data", PropertyInfo(Variant::DICTIONARY, "data")));
        ADD_SIGNAL(MethodInfo("file_transfer_progress", PropertyInfo(Variant::DICTIONARY, "data")));
    };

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

    EOSGFileTransferRequest(){};
    ~EOSGFileTransferRequest(){};
};
}
