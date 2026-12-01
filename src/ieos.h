#pragma once
#include "eos_achievements.h"
#include "eos_anticheatclient.h"
#include "eos_anticheatserver.h"
#include "eos_auth.h"
#include "eos_custominvites.h"
#include "eos_ecom.h"
#include "eos_friends.h"
#include "eos_kws.h"
#include "eos_leaderboards.h"
#include "eos_lobby.h"
#include "eos_logging.h"
#include "eos_metrics.h"
#include "eos_mods.h"
#include "eos_p2p.h"
#include "eos_playerdatastorage.h"
#include "eos_presence.h"
#include "eos_progressionsnapshot.h"
#include "eos_reports.h"
#include "eos_rtc.h"
#include "eos_rtc_audio.h"
#include "eos_rtc_data.h"
#include "eos_sanctions.h"
#include "eos_sdk.h"
#include "eos_sessions.h"
#include "eos_stats.h"
#include "eos_titlestorage.h"
#include "eos_ui.h"
#include "eos_userinfo.h"
#include "eos_version.h"
#include "eosg_file_transfer_request.h"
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
#include "string"
#include "unordered_map"
#include "utils.h"
#ifdef _WIN32
#include "Windows/eos_Windows.h"
#endif

namespace godot {

class IEOS : public Object {
    GDCLASS(IEOS, Object)

    static IEOS *singleton;

protected:
    static void _bind_methods();

    EOS_HAchievements s_achievementsInterface = nullptr;
    EOS_HAuth s_authInterface = nullptr;
    EOS_HConnect s_connectInterface = nullptr;
    EOS_HCustomInvites s_customInvitesInterface = nullptr;
    EOS_HEcom s_ecomInterface = nullptr;
    EOS_HFriends s_friendsInterface = nullptr;
    EOS_HKWS s_kwsInterface = nullptr;
    EOS_HLeaderboards s_leaderboardsInterface = nullptr;
    EOS_HLobby s_lobbyInterface = nullptr;
    EOS_HMetrics s_metricsInterface = nullptr;
    EOS_HMods s_modsInterface = nullptr;
    EOS_HP2P s_p2pInterface = nullptr;
    EOS_HPlatform s_platformInterface = nullptr;
    EOS_HPlayerDataStorage s_playerDataStorageInterface = nullptr;
    EOS_HPresence s_presenceInterface = nullptr;
    EOS_HProgressionSnapshot s_progressionSnapshotInterface = nullptr;
    EOS_HReports s_reportsInterface = nullptr;
    EOS_HRTC s_rtcInterface = nullptr;
    EOS_HRTCAudio s_rtcAudioInterface = nullptr;
    EOS_HRTCData s_rtcDataInterface = nullptr;
    EOS_HSanctions s_sanctionsInterface = nullptr;
    EOS_HSessions s_sessionsInterface = nullptr;
    EOS_HStats s_statsInterface = nullptr;
    EOS_HTitleStorage s_titleStorageInterface = nullptr;
    EOS_HUI s_uiInterface = nullptr;
    EOS_HUserInfo s_userInfoInterface = nullptr;
    EOS_HAntiCheatServer s_antiCheatServerInterface = nullptr;
    EOS_HAntiCheatClient s_antiCheatClientInterface = nullptr;

    struct AntiCheatHandles {
        std::unordered_map<std::string, void *> by_id;
        std::unordered_map<void *, std::string> by_handle;
    };
    AntiCheatHandles anticheat_server_handles;
    AntiCheatHandles anticheat_client_handles;
    uintptr_t anticheat_last_handle = 0;

    struct PendingRequest {
        Ref<RefCounted> options;
        Ref<EOSGFileTransferRequest> transfer_request;
    };
    HashMap<uint64_t, PendingRequest> pending_requests;
    uint64_t last_request_id = 0;

public:
    bool isEOSPlatformCreated = false;
    uint64_t platformGeneration = 0;
    bool isEOSInitialized = false;

    static IEOS *get_singleton();

    IEOS();
    ~IEOS();

    bool is_operation_complete(int result_code);

    template <typename... Args>
    void emit_signal_deferred(const StringName &p_signal, const Args &...p_args) {
        call_deferred("emit_signal", p_signal, p_args...);
    }

    void *begin_request(const Ref<RefCounted> &p_options, const Ref<EOSGFileTransferRequest> &p_transfer_request = Ref<EOSGFileTransferRequest>());
    Ref<RefCounted> get_request(void *p_client_data) const;
    Ref<EOSGFileTransferRequest> get_transfer_request(void *p_client_data) const;
    void emit_transfer_request_signal(void *p_client_data, const StringName &p_signal, const Dictionary &p_data) const;
    Ref<RefCounted> finish_request(void *p_client_data, EOS_EResult p_result_code);
    void drop_requests();
    void detach_requests();
    void detach_requests_on_tree_exit();
    static void tick();

    bool platform_interface_create(Ref<RefCounted> options);
    Dictionary platform_interface_get_desktop_crossplay_status_info();
    int platform_interface_initialize(Ref<RefCounted> options);
    void platform_interface_release();
    int platform_interface_shutdown();
#include "gen/platform_interface_methods.h"

    int logging_interface_set_log_level(int category, int level);

    Dictionary version_interface_get_constants();
    String version_interface_get_version();

    Dictionary auth_interface_copy_user_auth_token(Ref<RefCounted> options, const String &local_user_id);
    void auth_interface_login(Ref<RefCounted> options);
    void auth_interface_verify_id_token(Ref<RefCounted> options);
#include "gen/auth_interface_methods.h"
    void auth_interface_verify_user_auth(Ref<RefCounted> _options);

    void connect_interface_login(Ref<RefCounted> options);
    void connect_interface_verify_id_token(Ref<RefCounted> options);
#include "gen/connect_interface_methods.h"

#include "gen/achievements_interface_methods.h"

#include "gen/custom_invites_interface_methods.h"

#include "gen/stats_interface_methods.h"

#include "gen/leaderboards_interface_methods.h"

#include "gen/friends_interface_methods.h"

#include "gen/user_info_interface_methods.h"

#include "gen/ecom_interface_methods.h"

#include "gen/ui_interface_methods.h"

#include "gen/kws_interface_methods.h"

#include "gen/metrics_interface_methods.h"

#include "gen/mods_interface_methods.h"

#include "gen/reports_interface_methods.h"

#include "gen/progression_snapshot_interface_methods.h"

#include "gen/presence_interface_methods.h"

    Dictionary lobby_interface_get_rtc_room_name(Ref<RefCounted> options);
#include "gen/lobby_interface_methods.h"

    Dictionary p2p_interface_get_nat_type();
    Dictionary p2p_interface_get_packet_queue_info();
    Dictionary p2p_interface_get_port_range();
    Dictionary p2p_interface_get_relay_control();
    void p2p_interface_query_nat_type();
    int p2p_interface_set_packet_queue_size(Ref<RefCounted> options);
    int p2p_interface_set_port_range(Ref<RefCounted> options);
    int p2p_interface_set_relay_control(int control);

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

    Variant playerdatastorage_interface_read_file(Ref<RefCounted> options);
#include "gen/playerdatastorage_interface_methods.h"
    Variant playerdatastorage_interface_write_file(Ref<RefCounted> options);

    Variant titlestorage_interface_read_file(Ref<RefCounted> options);
#include "gen/titlestorage_interface_methods.h"

#include "gen/sanctions_interface_methods.h"

#include "gen/sessions_interface_methods.h"

    int rtc_audio_interface_add_notify_audio_before_render(Ref<RefCounted> options);
    int rtc_audio_interface_add_notify_audio_before_send(Ref<RefCounted> options);
    void rtc_audio_interface_query_input_devices_information(Ref<RefCounted> options);
    void rtc_audio_interface_query_output_devices_information(Ref<RefCounted> options);
    int rtc_audio_interface_send_audio(const Ref<RefCounted> &options);
#include "gen/rtc_audio_interface_methods.h"

#include "gen/rtc_data_interface_methods.h"

#include "gen/rtc_interface_methods.h"

    int anticheat_server_interface_log_event(Ref<RefCounted> options);
    Dictionary anticheat_server_interface_protect_message(Ref<RefCounted> options);
    Dictionary anticheat_server_interface_unprotect_message(Ref<RefCounted> options);
#include "gen/anticheat_server_interface_methods.h"

    int anticheat_client_interface_add_external_integrity_catalog(Ref<RefCounted> options);
    bool anticheat_client_interface_is_available();
    Dictionary anticheat_client_interface_protect_message(Ref<RefCounted> options);
    Dictionary anticheat_client_interface_unprotect_message(Ref<RefCounted> options);
#include "gen/anticheat_client_interface_methods.h"

    void *_anticheat_id_to_handle(AntiCheatHandles &p_handles, const CharString &p_id) {
        std::string id = p_id.get_data();
        auto it = p_handles.by_id.find(id);
        if (it != p_handles.by_id.end()) {
            return it->second;
        }
        void *handle;
        do {
            handle = reinterpret_cast<void *>(++anticheat_last_handle);
        } while (handle == nullptr || handle == EOS_ANTICHEATCLIENT_PEER_SELF);
        p_handles.by_id[id] = handle;
        p_handles.by_handle[handle] = id;
        return handle;
    }

    String _anticheat_handle_to_id(const AntiCheatHandles &p_handles, void *p_handle) {
        auto it = p_handles.by_handle.find(p_handle);
        if (it == p_handles.by_handle.end()) {
            return String("");
        }
        return String(it->second.c_str());
    }

    void _anticheat_release_handle(AntiCheatHandles &p_handles, const CharString &p_id) {
        auto it = p_handles.by_id.find(p_id.get_data());
        if (it == p_handles.by_id.end()) {
            return;
        }
        p_handles.by_handle.erase(it->second);
        p_handles.by_id.erase(it);
    }

    String _anticheat_peer_handle_to_id(void *p_peer_handle) {
        if (p_peer_handle == EOS_ANTICHEATCLIENT_PEER_SELF) {
            return String("self");
        }
        return _anticheat_handle_to_id(anticheat_client_handles, p_peer_handle);
    }
};

}
