#include "ieos.h"
#include "eosg_platform_generation.h"

using namespace godot;

#define IEOS_BIND_METHOD(m_name) ClassDB::bind_method(D_METHOD(#m_name), &IEOS::m_name)
#define IEOS_BIND_SIGNAL(m_name) ADD_SIGNAL(MethodInfo(#m_name, PropertyInfo(Variant::DICTIONARY, "callback_data")))

void IEOS::_bind_methods() {
    ClassDB::bind_static_method("IEOS", D_METHOD("tick"), &IEOS::tick);
    IEOS_BIND_METHOD(is_operation_complete);

#include "gen/achievements_interface_bind_methods.h"
    IEOS_BIND_METHOD(anticheat_client_interface_add_external_integrity_catalog);
    IEOS_BIND_METHOD(anticheat_client_interface_get_module_build_id);
    IEOS_BIND_METHOD(anticheat_client_interface_is_available);
    IEOS_BIND_METHOD(anticheat_client_interface_protect_message);
    IEOS_BIND_METHOD(anticheat_client_interface_unprotect_message);
#include "gen/anticheat_client_interface_bind_methods.h"
    IEOS_BIND_METHOD(anticheat_server_interface_log_event);
    IEOS_BIND_METHOD(anticheat_server_interface_protect_message);
    IEOS_BIND_METHOD(anticheat_server_interface_unprotect_message);
#include "gen/anticheat_server_interface_bind_methods.h"
    IEOS_BIND_METHOD(auth_interface_copy_user_auth_token);
    IEOS_BIND_METHOD(auth_interface_login);
    IEOS_BIND_METHOD(auth_interface_verify_id_token);
#include "gen/auth_interface_bind_methods.h"
    IEOS_BIND_METHOD(auth_interface_verify_user_auth);
    IEOS_BIND_METHOD(connect_interface_login);
    IEOS_BIND_METHOD(connect_interface_verify_id_token);
#include "gen/connect_interface_bind_methods.h"
#include "gen/custom_invites_interface_bind_methods.h"
#include "gen/ecom_interface_bind_methods.h"
#include "gen/friends_interface_bind_methods.h"
#include "gen/kws_interface_bind_methods.h"
#include "gen/leaderboards_interface_bind_methods.h"
    IEOS_BIND_METHOD(lobby_interface_get_rtc_room_name);
#include "gen/lobby_interface_bind_methods.h"
    IEOS_BIND_METHOD(logging_interface_set_log_level);
#include "gen/metrics_interface_bind_methods.h"
#include "gen/mods_interface_bind_methods.h"
    IEOS_BIND_METHOD(p2p_interface_get_nat_type);
    IEOS_BIND_METHOD(p2p_interface_get_packet_queue_info);
    IEOS_BIND_METHOD(p2p_interface_get_port_range);
    IEOS_BIND_METHOD(p2p_interface_get_relay_control);
    IEOS_BIND_METHOD(p2p_interface_query_nat_type);
    IEOS_BIND_METHOD(p2p_interface_set_packet_queue_size);
    IEOS_BIND_METHOD(p2p_interface_set_port_range);
    IEOS_BIND_METHOD(p2p_interface_set_relay_control);
    IEOS_BIND_METHOD(platform_interface_create);
    IEOS_BIND_METHOD(platform_interface_get_desktop_crossplay_status_info);
    IEOS_BIND_METHOD(platform_interface_initialize);
    IEOS_BIND_METHOD(platform_interface_release);
    IEOS_BIND_METHOD(platform_interface_shutdown);
#include "gen/platform_interface_bind_methods.h"
    IEOS_BIND_METHOD(playerdatastorage_interface_read_file);
#include "gen/playerdatastorage_interface_bind_methods.h"
    IEOS_BIND_METHOD(playerdatastorage_interface_write_file);
#include "gen/presence_interface_bind_methods.h"
#include "gen/progression_snapshot_interface_bind_methods.h"
#include "gen/reports_interface_bind_methods.h"
    IEOS_BIND_METHOD(rtc_audio_interface_add_notify_audio_before_render);
    IEOS_BIND_METHOD(rtc_audio_interface_add_notify_audio_before_send);
    IEOS_BIND_METHOD(rtc_audio_interface_query_input_devices_information);
    IEOS_BIND_METHOD(rtc_audio_interface_query_output_devices_information);
    IEOS_BIND_METHOD(rtc_audio_interface_send_audio);
#include "gen/rtc_audio_interface_bind_methods.h"
#include "gen/rtc_data_interface_bind_methods.h"
#include "gen/rtc_interface_bind_methods.h"
#include "gen/sanctions_interface_bind_methods.h"
#include "gen/sessions_interface_bind_methods.h"
#include "gen/stats_interface_bind_methods.h"
    IEOS_BIND_METHOD(titlestorage_interface_read_file);
#include "gen/titlestorage_interface_bind_methods.h"
#include "gen/ui_interface_bind_methods.h"
#include "gen/user_info_interface_bind_methods.h"
    IEOS_BIND_METHOD(version_interface_get_constants);
    IEOS_BIND_METHOD(version_interface_get_version);

    ADD_SIGNAL(MethodInfo("logging_interface_callback", PropertyInfo(Variant::DICTIONARY, "log_message")));
#include "gen/achievements_interface_bind_signals.h"
#include "gen/anticheat_client_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(anticheatserver_interface_client_action_required_callback);
    IEOS_BIND_SIGNAL(anticheatserver_interface_client_auth_status_changed_callback);
    IEOS_BIND_SIGNAL(anticheatserver_interface_message_to_client_callback);
    IEOS_BIND_SIGNAL(auth_interface_login_callback);
    IEOS_BIND_SIGNAL(auth_interface_login_status_changed);
    IEOS_BIND_SIGNAL(auth_interface_verify_id_token_callback);
#include "gen/auth_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(auth_interface_verify_user_auth_callback);
    IEOS_BIND_SIGNAL(connect_interface_auth_expiration);
    IEOS_BIND_SIGNAL(connect_interface_login_callback);
    IEOS_BIND_SIGNAL(connect_interface_login_status_changed);
    IEOS_BIND_SIGNAL(connect_interface_verify_id_token_callback);
#include "gen/connect_interface_bind_signals.h"
#include "gen/custom_invites_interface_bind_signals.h"
#include "gen/ecom_interface_bind_signals.h"
#include "gen/friends_interface_bind_signals.h"
#include "gen/kws_interface_bind_signals.h"
#include "gen/leaderboards_interface_bind_signals.h"
#include "gen/metrics_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(lobby_interface_join_lobby_accepted_callback);
    IEOS_BIND_SIGNAL(lobby_interface_leave_lobby_requested_callback);
    IEOS_BIND_SIGNAL(lobby_interface_lobby_invite_accepted_callback);
    IEOS_BIND_SIGNAL(lobby_interface_lobby_invite_received_callback);
    IEOS_BIND_SIGNAL(lobby_interface_lobby_invite_rejected_callback);
    IEOS_BIND_SIGNAL(lobby_interface_lobby_member_status_received_callback);
    IEOS_BIND_SIGNAL(lobby_interface_lobby_member_update_received_callback);
    IEOS_BIND_SIGNAL(lobby_interface_lobby_update_received_callback);
    IEOS_BIND_SIGNAL(lobby_interface_rtc_room_connection_changed_callback);
#include "gen/lobby_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(lobby_interface_send_lobby_native_invite_requested_callback);
    IEOS_BIND_SIGNAL(lobby_search_find_callback);
#include "gen/mods_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(p2p_interface_incoming_packet_queue_full);
    IEOS_BIND_SIGNAL(p2p_interface_query_nat_type_callback);
    IEOS_BIND_SIGNAL(playerdatastorage_interface_file_transfer_progress_callback);
    IEOS_BIND_SIGNAL(playerdatastorage_interface_read_file_callback);
    IEOS_BIND_SIGNAL(playerdatastorage_interface_read_file_data_callback);
    IEOS_BIND_SIGNAL(playerdatastorage_interface_write_file_callback);
    IEOS_BIND_SIGNAL(playerdatastorage_interface_write_file_data_callback);
#include "gen/playerdatastorage_interface_bind_signals.h"
#include "gen/presence_interface_bind_signals.h"
#include "gen/progression_snapshot_interface_bind_signals.h"
#include "gen/reports_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(rtc_audio_audio_before_render);
    IEOS_BIND_SIGNAL(rtc_audio_audio_before_send);
    IEOS_BIND_SIGNAL(rtc_audio_audio_devices_changed);
    IEOS_BIND_SIGNAL(rtc_audio_interface_query_input_devices_information_callback);
    IEOS_BIND_SIGNAL(rtc_audio_interface_query_output_devices_information_callback);
#include "gen/rtc_audio_interface_bind_signals.h"
#include "gen/rtc_data_interface_bind_signals.h"
#include "gen/rtc_interface_bind_signals.h"
#include "gen/sanctions_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(session_search_find_callback);
    IEOS_BIND_SIGNAL(sessions_interface_join_session_accepted_callback);
    IEOS_BIND_SIGNAL(sessions_interface_leave_session_requested_callback);
    IEOS_BIND_SIGNAL(sessions_interface_send_session_native_invite_requested_callback);
    IEOS_BIND_SIGNAL(sessions_interface_session_invite_accepted_callback);
    IEOS_BIND_SIGNAL(sessions_interface_session_invite_received_callback);
#include "gen/sessions_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(sessions_interface_session_invite_rejected_callback);
#include "gen/stats_interface_bind_signals.h"
    IEOS_BIND_SIGNAL(titlestorage_interface_file_transfer_progress_callback);
    IEOS_BIND_SIGNAL(titlestorage_interface_read_file_callback);
    IEOS_BIND_SIGNAL(titlestorage_interface_read_file_data_callback);
#include "gen/titlestorage_interface_bind_signals.h"
#include "gen/ui_interface_bind_signals.h"
#include "gen/user_info_interface_bind_signals.h"
}

void *IEOS::begin_request(const Ref<RefCounted> &p_options, const Ref<EOSGFileTransferRequest> &p_transfer_request) {
    last_request_id++;
    pending_requests.insert(last_request_id, { p_options, p_transfer_request });
    return reinterpret_cast<void *>(static_cast<uintptr_t>(last_request_id));
}

Ref<RefCounted> IEOS::get_request(void *p_client_data) const {
    const PendingRequest *request = pending_requests.getptr(static_cast<uint64_t>(reinterpret_cast<uintptr_t>(p_client_data)));
    return request == nullptr ? Ref<RefCounted>() : request->options;
}

Ref<EOSGFileTransferRequest> IEOS::get_transfer_request(void *p_client_data) const {
    const PendingRequest *request = pending_requests.getptr(static_cast<uint64_t>(reinterpret_cast<uintptr_t>(p_client_data)));
    return request == nullptr ? Ref<EOSGFileTransferRequest>() : request->transfer_request;
}

void IEOS::emit_transfer_request_signal(void *p_client_data, const StringName &p_signal, const Dictionary &p_data) const {
    Ref<EOSGFileTransferRequest> transfer_request = get_transfer_request(p_client_data);
    if (transfer_request.is_valid()) {
        transfer_request->emit_signal_deferred(p_signal, p_data);
    }
}

Ref<RefCounted> IEOS::finish_request(void *p_client_data, EOS_EResult p_result_code) {
    Ref<RefCounted> options = get_request(p_client_data);
    if (EOS_EResult_IsOperationComplete(p_result_code)) {
        pending_requests.erase(static_cast<uint64_t>(reinterpret_cast<uintptr_t>(p_client_data)));
    }
    return options;
}

void IEOS::drop_requests() {
    pending_requests.clear();
}

void IEOS::detach_requests() {
    if (pending_requests.is_empty()) {
        return;
    }
    Ref<RefCounted> detached;
    detached.instantiate();
    for (KeyValue<uint64_t, PendingRequest> &request : pending_requests) {
        request.value = { detached, Ref<EOSGFileTransferRequest>() };
    }
}

void IEOS::detach_requests_on_tree_exit() {
    SceneTree *tree = Object::cast_to<SceneTree>(Engine::get_singleton()->get_main_loop());
    if (tree == nullptr || tree->get_root() == nullptr) {
        return;
    }
    Callable detach = callable_mp(this, &IEOS::detach_requests);
    if (!tree->get_root()->is_connected("tree_exited", detach)) {
        tree->get_root()->connect("tree_exited", detach);
    }
}

bool IEOS::is_operation_complete(int p_result_code) {
    return EOSG_GET_BOOL(EOS_EResult_IsOperationComplete(static_cast<EOS_EResult>(p_result_code)));
}

IEOS *IEOS::singleton = nullptr;

IEOS *IEOS::get_singleton() { return singleton; }

uint64_t godot::eosg_current_platform_generation() {
    IEOS *ieos = IEOS::get_singleton();
    if (ieos == nullptr || !ieos->isEOSPlatformCreated) {
        return 0;
    }
    return ieos->platformGeneration;
}

bool godot::eosg_is_current_platform(uint64_t p_generation) {
    return p_generation != 0 && p_generation == eosg_current_platform_generation();
}

IEOS::IEOS() {
    ERR_FAIL_COND(singleton != nullptr);
    singleton = this;
}

IEOS::~IEOS() {
    ERR_FAIL_COND(singleton != this);
    if (s_platformInterface != nullptr) {
        platform_interface_release();
    }
    if (isEOSInitialized) {
        platform_interface_shutdown();
    }

    for (auto const &[key, val] : anticheat_client_map) {
        memfree(val);
    }
    anticheat_client_map.clear();

    singleton = nullptr;
}

void IEOS::tick() {
    if (singleton != nullptr && IEOS::get_singleton()->s_platformInterface != nullptr && IEOS::get_singleton()->isEOSPlatformCreated) {
        EOS_Platform_Tick(IEOS::get_singleton()->s_platformInterface);
    }
}