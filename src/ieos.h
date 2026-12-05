#pragma once
#include "eosg_file_transfer_request.h"
#include "eosg_playerdatastorage_file_transfer_request.h"
#include "eosg_request.h"
#include "eosg_titlestorage_file_transfer_request.h"
#include "gen/interface_sdk_includes.h"
#include "godot_cpp/classes/engine.hpp"
#include "godot_cpp/classes/object.hpp"
#include "godot_cpp/classes/os.hpp"
#include "godot_cpp/classes/project_settings.hpp"
#include "godot_cpp/classes/ref_counted.hpp"
#include "godot_cpp/classes/scene_tree.hpp"
#include "godot_cpp/classes/window.hpp"
#include "godot_cpp/core/binder_common.hpp"
#include "godot_cpp/core/class_db.hpp"
#include "godot_cpp/templates/hash_map.hpp"
#include "godot_cpp/variant/utility_functions.hpp"
#include "utils.h"
#ifdef _WIN32
#include "Windows/eos_Windows.h"
#endif

namespace godot {

class IEOS : public Object {
    GDCLASS(IEOS, Object)

    static IEOS *singleton;

public:
    struct PendingRequest {
        Ref<RefCounted> options;
        Ref<EOSGRequest> request;
        PackedByteArray upload;
        int64_t uploaded = 0;
    };

protected:
    static void _bind_methods();

#include "gen/interface_members.h"
    EOS_HPlatform s_platformInterface = nullptr;

    struct AntiCheatHandles {
        HashMap<String, void *> by_id;
        HashMap<void *, String> by_handle;
    };
    AntiCheatHandles anticheat_server_handles;
    AntiCheatHandles anticheat_client_handles;
    uintptr_t anticheat_last_handle = 0;

    HashMap<uint64_t, PendingRequest> pending_requests;
    uint64_t last_request_id = 0;

    Dictionary platform_notification_ids;
    void _keep_platform_notification(const String &p_signal, int64_t p_notification_id);

public:
    bool isEOSPlatformCreated = false;
    uint64_t platformGeneration = 0;
    bool isEOSInitialized = false;

    static IEOS *get_singleton();

    IEOS();
    ~IEOS();

#include "gen/interface_methods.h"

    bool is_operation_complete(int result_code);

    template <typename... Args>
    void emit_signal_deferred(const StringName &p_signal, const Args &...p_args) {
        call_deferred("emit_signal", p_signal, p_args...);
    }

    void *begin_request(const Ref<RefCounted> &p_options, const Ref<EOSGRequest> &p_request, const PackedByteArray &p_upload = PackedByteArray());
    PendingRequest get_request(void *p_client_data) const;
    PendingRequest finish_request(void *p_client_data, EOS_EResult p_result_code);
    bool next_upload_chunk(void *p_client_data, void *r_buffer, uint32_t p_capacity, uint32_t *r_written);
    void drop_requests();
    void detach_requests();
    void detach_requests_on_tree_exit();
    static void tick();

    bool platform_interface_create(Ref<RefCounted> options);
    Dictionary platform_interface_get_notification_ids();
    Dictionary platform_interface_get_interface_availability();
    int platform_interface_initialize(Ref<RefCounted> options);
    void platform_interface_release();
    int platform_interface_shutdown();

    EOS_EResult _p2p_accept_connection(const EOS_P2P_AcceptConnectionOptions *options);
    EOS_NotificationId _p2p_add_notify_peer_connection_closed(const EOS_P2P_AddNotifyPeerConnectionClosedOptions *options, EOS_P2P_OnRemoteConnectionClosedCallback callback);
    EOS_NotificationId _p2p_add_notify_peer_connection_established(const EOS_P2P_AddNotifyPeerConnectionEstablishedOptions *options, EOS_P2P_OnPeerConnectionEstablishedCallback callback);
    EOS_NotificationId _p2p_add_notify_peer_connection_interrupted(const EOS_P2P_AddNotifyPeerConnectionInterruptedOptions *options, EOS_P2P_OnPeerConnectionInterruptedCallback callback);
    EOS_NotificationId _p2p_add_notify_peer_connection_request(const EOS_P2P_AddNotifyPeerConnectionRequestOptions *options, EOS_P2P_OnIncomingConnectionRequestCallback callback);
    EOS_EResult _p2p_clear_packet_queue(const EOS_P2P_ClearPacketQueueOptions *options);
    EOS_EResult _p2p_close_all_connections(const EOS_P2P_CloseConnectionsOptions *options);
    EOS_EResult _p2p_close_connection(const EOS_P2P_CloseConnectionOptions *options);
    EOS_EResult _p2p_get_next_packet_size(const EOS_P2P_GetNextReceivedPacketSizeOptions *options, uint32_t *out_size);
    EOS_EResult _p2p_receive_packet(const EOS_P2P_ReceivePacketOptions *options, void *out_packet_data, uint32_t *out_packet_size, uint8_t *out_channel, EOS_ProductUserId *remote_user, EOS_P2P_SocketId *out_socket);
    void _p2p_remove_notify_peer_connection_closed(EOS_NotificationId callback_id);
    void _p2p_remove_notify_peer_connection_established(EOS_NotificationId callback_id);
    void _p2p_remove_notify_peer_connection_interrupted(EOS_NotificationId callback_id);
    void _p2p_remove_notify_peer_connection_request(EOS_NotificationId callback_id);
    EOS_EResult _p2p_send_packet(const EOS_P2P_SendPacketOptions *options);

    void *_anticheat_find_handle(const AntiCheatHandles &p_handles, const CharString &p_id) const {
        void *const *handle = p_handles.by_id.getptr(String::utf8(p_id.get_data()));
        return handle == nullptr ? nullptr : *handle;
    }

    void *_anticheat_handle_to_register(const AntiCheatHandles &p_handles, const CharString &p_id) {
        void *handle = _anticheat_find_handle(p_handles, p_id);
        if (handle != nullptr) {
            return handle;
        }
        do {
            handle = reinterpret_cast<void *>(++anticheat_last_handle);
        } while (handle == nullptr || handle == EOS_ANTICHEATCLIENT_PEER_SELF);
        return handle;
    }

    void _anticheat_bind_handle(AntiCheatHandles &p_handles, const CharString &p_id, void *p_handle) {
        String id = String::utf8(p_id.get_data());
        p_handles.by_id.insert(id, p_handle);
        p_handles.by_handle.insert(p_handle, id);
    }

    String _anticheat_handle_to_id(const AntiCheatHandles &p_handles, void *p_handle) {
        const String *id = p_handles.by_handle.getptr(p_handle);
        return id == nullptr ? String() : *id;
    }

    void _anticheat_release_handle(AntiCheatHandles &p_handles, const CharString &p_id) {
        String id = String::utf8(p_id.get_data());
        void **handle = p_handles.by_id.getptr(id);
        if (handle == nullptr) {
            return;
        }
        p_handles.by_handle.erase(*handle);
        p_handles.by_id.erase(id);
    }

    void _anticheat_clear_handles() {
        anticheat_server_handles = AntiCheatHandles();
        anticheat_client_handles = AntiCheatHandles();
    }

    String _anticheat_peer_handle_to_id(void *p_peer_handle) {
        if (p_peer_handle == EOS_ANTICHEATCLIENT_PEER_SELF) {
            return String("self");
        }
        return _anticheat_handle_to_id(anticheat_client_handles, p_peer_handle);
    }
};

}
