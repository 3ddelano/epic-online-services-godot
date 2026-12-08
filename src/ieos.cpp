#include "ieos.h"
#include "eosg_platform_generation.h"
#include "godot_cpp/classes/engine.hpp"
#include "godot_cpp/classes/scene_tree.hpp"
#include "godot_cpp/classes/window.hpp"

using namespace godot;

#define IEOS_BIND_SIGNAL(m_name) ADD_SIGNAL(MethodInfo(#m_name, PropertyInfo(Variant::DICTIONARY, "callback_data")))

void IEOS::_bind_methods() {
    ClassDB::bind_static_method("IEOS", D_METHOD("tick"), &IEOS::tick);
    ClassDB::bind_method(D_METHOD("is_operation_complete", "result_code"), &IEOS::is_operation_complete);

#include "gen/interface_bind_methods.h"
    ClassDB::bind_method(D_METHOD("platform_interface_create", "options"), &IEOS::platform_interface_create);
    ClassDB::bind_method(D_METHOD("platform_interface_get_notification_ids"), &IEOS::platform_interface_get_notification_ids);
    ClassDB::bind_method(D_METHOD("platform_interface_get_interface_availability"), &IEOS::platform_interface_get_interface_availability);
    ClassDB::bind_method(D_METHOD("platform_interface_initialize", "options"), &IEOS::platform_interface_initialize);
    ClassDB::bind_method(D_METHOD("platform_interface_release"), &IEOS::platform_interface_release);
    ClassDB::bind_method(D_METHOD("platform_interface_shutdown"), &IEOS::platform_interface_shutdown);
    ClassDB::bind_method(D_METHOD("platform_interface_is_initialized"), &IEOS::platform_interface_is_initialized);
    ClassDB::bind_method(D_METHOD("platform_interface_is_created"), &IEOS::platform_interface_is_created);

    ADD_SIGNAL(MethodInfo("logging_interface_log_message", PropertyInfo(Variant::DICTIONARY, "log_message")));
#include "gen/interface_bind_signals.h"
}

void *IEOS::begin_request(const Ref<RefCounted> &p_options, const Ref<EOSGRequest> &p_request, const PackedByteArray &p_upload) {
    last_request_id++;
    pending_requests.insert(last_request_id, { p_options, p_request, p_upload });
    return reinterpret_cast<void *>(static_cast<uintptr_t>(last_request_id));
}

IEOS::PendingRequest IEOS::get_request(void *p_client_data) const {
    const PendingRequest *request = pending_requests.getptr(static_cast<uint64_t>(reinterpret_cast<uintptr_t>(p_client_data)));
    return request == nullptr ? PendingRequest() : *request;
}

IEOS::PendingRequest IEOS::finish_request(void *p_client_data, EOS_EResult p_result_code) {
    PendingRequest request = get_request(p_client_data);
    if (EOS_EResult_IsOperationComplete(p_result_code)) {
        pending_requests.erase(static_cast<uint64_t>(reinterpret_cast<uintptr_t>(p_client_data)));
    }
    return request;
}

bool IEOS::next_upload_chunk(void *p_client_data, void *r_buffer, uint32_t p_capacity, uint32_t *r_written) {
    *r_written = 0;
    PendingRequest *request = pending_requests.getptr(static_cast<uint64_t>(reinterpret_cast<uintptr_t>(p_client_data)));
    if (request == nullptr) {
        return false;
    }
    int64_t remaining = MAX(request->upload.size() - request->uploaded, static_cast<int64_t>(0));
    uint32_t count = static_cast<uint32_t>(MIN(static_cast<int64_t>(p_capacity), remaining));
    if (count == 0) {
        return false;
    }
    memcpy(r_buffer, request->upload.ptr() + request->uploaded, count);
    *r_written = count;
    request->uploaded += count;
    return request->uploaded < request->upload.size();
}

void IEOS::drop_requests() {
    pending_requests.clear();
}

void IEOS::detach_requests() {
    if (pending_requests.is_empty()) {
        return;
    }
    Ref<RefCounted> detached_options;
    detached_options.instantiate();
    Ref<EOSGRequest> detached_request;
    detached_request.instantiate();
    for (KeyValue<uint64_t, PendingRequest> &request : pending_requests) {
        request.value = { detached_options, detached_request };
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

    singleton = nullptr;
}

void IEOS::tick() {
    if (singleton != nullptr && IEOS::get_singleton()->s_platformInterface != nullptr && IEOS::get_singleton()->isEOSPlatformCreated) {
        EOS_Platform_Tick(IEOS::get_singleton()->s_platformInterface);
    }
}