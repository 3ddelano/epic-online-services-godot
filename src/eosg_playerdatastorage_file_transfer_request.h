#pragma once
#include "eos_playerdatastorage.h"
#include "eosg_file_transfer_request.h"
#include "eosg_platform_generation.h"
#include "godot_cpp/classes/ref_counted.hpp"

namespace godot {

class EOSGPlayerDataStorageFileTransferRequest : public EOSGFileTransferRequest {
    GDCLASS(EOSGPlayerDataStorageFileTransferRequest, EOSGFileTransferRequest)

private:
    EOS_HPlayerDataStorageFileTransferRequest m_internal = nullptr;
    uint64_t m_platform_generation = 0;
    static void _bind_methods();

public:
    int cancel_request() override;
    int get_file_request_state() override;
    Dictionary get_filename() override;

    EOSGPlayerDataStorageFileTransferRequest(){};
    ~EOSGPlayerDataStorageFileTransferRequest() {
        if (m_internal != nullptr && eosg_is_current_platform(m_platform_generation)) {
            EOS_PlayerDataStorageFileTransferRequest_Release(m_internal);
            m_internal = nullptr;
        }
    }

    void set_internal(EOS_HPlayerDataStorageFileTransferRequest p_internal) {
        m_internal = p_internal;
        m_platform_generation = eosg_current_platform_generation();
    }

    EOS_HPlayerDataStorageFileTransferRequest get_internal() const {
        return eosg_is_current_platform(m_platform_generation) ? m_internal : nullptr;
    }
};

}
