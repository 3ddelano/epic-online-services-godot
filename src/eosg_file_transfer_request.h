#pragma once
#include "eosg_includes.h"
#include "eosg_file_transfer_request.h"

class EOSGFileTransferRequest : public RefCounted {
    GDCLASS(EOSGFileTransferRequest, RefCounted)

protected:
    static void _bind_methods() {}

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
