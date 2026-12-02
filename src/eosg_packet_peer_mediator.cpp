/****************************************
 * EOSGPacketPeerMediator
 * Author: Dallin Lovin aka LowFire
 ****************************************/

#include "utils.h"
#include "eosg_packet_peer_mediator.h"

EOSGPacketPeerMediator *EOSGPacketPeerMediator::singleton = nullptr;

void EOSGPacketPeerMediator::_bind_methods() {
    ClassDB::bind_method(D_METHOD("_on_connect_interface_login"), &EOSGPacketPeerMediator::_on_connect_interface_login);
    ClassDB::bind_method(D_METHOD("_on_connect_interface_create_user"), &EOSGPacketPeerMediator::_on_connect_interface_create_user);
    ClassDB::bind_method(D_METHOD("_on_connect_interface_logout"), &EOSGPacketPeerMediator::_on_connect_interface_logout);
    ClassDB::bind_method(D_METHOD("_on_process_frame"), &EOSGPacketPeerMediator::_on_process_frame);
    ClassDB::bind_method(D_METHOD("get_connection_request_count"), &EOSGPacketPeerMediator::get_connection_request_count);
    ClassDB::bind_method(D_METHOD("get_packet_count_for_socket", "socket_id"), &EOSGPacketPeerMediator::get_packet_count_for_socket);
    ClassDB::bind_method(D_METHOD("get_packet_count_from_remote_user"), &EOSGPacketPeerMediator::get_packet_count_from_remote_user);
    ClassDB::bind_method(D_METHOD("get_queue_size_limit"), &EOSGPacketPeerMediator::get_queue_size_limit);
    ClassDB::bind_method(D_METHOD("get_sockets"), &EOSGPacketPeerMediator::get_sockets);
    ClassDB::bind_method(D_METHOD("get_total_packet_count"), &EOSGPacketPeerMediator::get_total_packet_count);
    ClassDB::bind_method(D_METHOD("has_socket"), &EOSGPacketPeerMediator::has_socket);
    ClassDB::bind_method(D_METHOD("set_queue_size_limit", "limit"), &EOSGPacketPeerMediator::set_queue_size_limit);

    ADD_SIGNAL(MethodInfo("packet_queue_full"));
    ADD_SIGNAL(MethodInfo("connection_request_received", PropertyInfo(Variant::DICTIONARY, "callback_data")));
    ADD_SIGNAL(MethodInfo("connection_request_removed", PropertyInfo(Variant::DICTIONARY, "callback_data")));
}

void EOSGPacketPeerMediator::_on_process_frame() {
    if (socket_packet_queues.size() == 0)
        return;
    if (get_total_packet_count() >= max_queue_size)
        return;

    String local_user_id_str = EOSGMultiplayerPeer::get_local_user_id();
    if (local_user_id_str.is_empty())
        return;
    EOS_ProductUserId local_user_id = eosg_string_to_product_user_id(local_user_id_str.utf8().get_data());
    EOS_P2P_GetNextReceivedPacketSizeOptions packet_size_options;
    packet_size_options.ApiVersion = EOS_P2P_GETNEXTRECEIVEDPACKETSIZE_API_LATEST;
    packet_size_options.LocalUserId = local_user_id;
    packet_size_options.RequestedChannel = nullptr;
    uint32_t max_packet_size;

    EOS_P2P_ReceivePacketOptions recieve_packet_options;
    recieve_packet_options.ApiVersion = EOS_P2P_RECEIVEPACKET_API_LATEST;
    recieve_packet_options.LocalUserId = local_user_id;
    recieve_packet_options.MaxDataSizeBytes = EOS_P2P_MAX_PACKET_SIZE;
    recieve_packet_options.RequestedChannel = nullptr;

    bool next_packet_available = true;
    EOS_EResult result = EOS_EResult::EOS_Success;

    do {
        result = IEOS::get_singleton()->_p2p_get_next_packet_size(&packet_size_options, &max_packet_size);

        ERR_FAIL_COND_MSG(result == EOS_EResult::EOS_InvalidParameters, "Failed to get packet size! Invalid parameters.");

        if (result == EOS_EResult::EOS_Success) {
            next_packet_available = true;
        } else {
            next_packet_available = false;
        }

        if (next_packet_available) {
            PackedByteArray packet_data;
            packet_data.resize(max_packet_size > 0 ? max_packet_size : 1);
            uint32_t buffer_size = 0;
            uint8_t channel;
            EOS_P2P_SocketId socket;
            EOS_ProductUserId remote_user;
            result = IEOS::get_singleton()->_p2p_receive_packet(&recieve_packet_options, packet_data.ptrw(), &buffer_size, &channel, &remote_user, &socket);
            String socket_id_str = socket.SocketName;

            ERR_FAIL_COND_MSG(result == EOS_EResult::EOS_InvalidParameters, "Failed to get packet! Invalid parameters.");
            ERR_FAIL_COND_MSG(result == EOS_EResult::EOS_NotFound, "Failed to get packet! Packet is too large. This should not have happened.");

            if (result != EOS_EResult::EOS_Success) {
                break;
            }
            if (buffer_size < static_cast<uint32_t>(EOSGMultiplayerPeer::PACKET_HEADER_SIZE)) {
                continue;
            }

            if (!socket_packet_queues.has(socket_id_str))
                continue;

            PacketData packet;
            packet.store(packet_data.ptrw(), max_packet_size);
            packet.set_channel(channel);
            packet.set_sender(remote_user);
            uint8_t event = packet.get_data()->ptrw()[0];
            if (event == 1) {
                socket_packet_queues[socket_id_str].push_front(packet);
            } else {
                socket_packet_queues[socket_id_str].push_back(packet);
            }
            if (get_total_packet_count() >= max_queue_size) {
                emit_signal("packet_queue_full");
                break;
            }
        }
    } while (next_packet_available);
}

bool EOSGPacketPeerMediator::poll_next_packet(const String &socket_id, PacketData *out_packet) {
    if (!socket_packet_queues.has(socket_id))
        return false;
    if (socket_packet_queues[socket_id].size() == 0)
        return false;

    PacketData next_packet = socket_packet_queues[socket_id].front()->get();
    *out_packet = next_packet;
    socket_packet_queues[socket_id].pop_front();
    return true;
}

bool EOSGPacketPeerMediator::register_peer(EOSGMultiplayerPeer *peer) {
    ERR_FAIL_COND_V_MSG(!initialized, false, "Failed to register peer. EOSGPacketPeerMediator has not been initialized. Call EOSGPacketPeerMediator.init() before starting a multiplayer instance.");
    ERR_FAIL_COND_V_MSG(peer->get_socket().is_empty(), false, "Failed to register peer. Peer is not active.");
    ERR_FAIL_COND_V_MSG(active_peers.has(peer->get_socket()), false, "Failed to register peer. This peer has already been registered.");

    active_peers.insert(peer->get_socket(), peer);
    socket_packet_queues.insert(peer->get_socket(), List<PacketData>());

    _forward_pending_connection_requests(peer);

    return true;
}

bool EOSGPacketPeerMediator::unregister_peer(EOSGMultiplayerPeer *peer) {
    String socket_id = peer->get_socket();
    if (!active_peers.has(socket_id) || active_peers[socket_id] != peer)
        return false;

    socket_packet_queues.erase(socket_id);
    active_peers.erase(socket_id);
    return true;
}

void EOSGPacketPeerMediator::clear_packet_queue(const String &socket_id) {
    ERR_FAIL_COND_MSG(!socket_packet_queues.has(socket_id), vformat("Failed to clear packet queue for socket \"%s\". Socket was not registered.", socket_id));

    socket_packet_queues[socket_id].clear();
}

void EOSGPacketPeerMediator::clear_packets_from_remote_user(const String &socket_id, const String &remote_user_id) {
    ERR_FAIL_COND_MSG(!socket_packet_queues.has(socket_id), vformat("Failed to clear packet queue for socket \"%s\". Socket was not registered.", socket_id));

    List<List<PacketData>::Element *> del;
    for (List<PacketData>::Element *e = socket_packet_queues[socket_id].front(); e != nullptr; e = e->next()) {
        if (e->get().get_sender() != remote_user_id)
            continue;
        del.push_back(e);
    }
    for (List<PacketData>::Element *e : del) {
        e->erase();
    }
}

void EOSGPacketPeerMediator::_init() {
    ERR_FAIL_COND_MSG(EOSGMultiplayerPeer::get_local_user_id().is_empty(), "Failed to initialize EOSGPacketPeerMediator. Local user id has not been set.");
    if (initialized)
        return;

    #ifdef GDEXTENSION
    MainLoop *main_loop = Engine::get_singleton()->get_main_loop();
    #else
    MainLoop *main_loop = OS::get_singleton()->get_main_loop();
    #endif

    ERR_FAIL_COND_MSG(!main_loop->has_signal("process_frame"), "Failed to initialize EOSGPacketPeerMediator. Main loop does not have the process_frame() signal.");
    main_loop->connect("process_frame", process_frame_callback);

    _add_connection_closed_callback();
    _add_connection_established_callback();
    _add_connection_interrupted_callback();
    _add_connection_request_callback();

    initialized = true;
}

void EOSGPacketPeerMediator::_terminate() {
    if (!initialized)
        return;

    #ifdef GDEXTENSION
    MainLoop *main_loop = Engine::get_singleton()->get_main_loop();
    #else
    MainLoop *main_loop = OS::get_singleton()->get_main_loop();
    #endif
    if (main_loop != nullptr && main_loop->is_connected("process_frame", process_frame_callback)) {
        main_loop->disconnect("process_frame", process_frame_callback);
    }

    IEOS *ieos = IEOS::get_singleton();
    if (ieos != nullptr) {
        ieos->_p2p_remove_notify_peer_connection_established(connection_established_callback_id);
        ieos->_p2p_remove_notify_peer_connection_interrupted(connection_interrupted_callback_id);
        ieos->_p2p_remove_notify_peer_connection_closed(connection_closed_callback_id);
        ieos->_p2p_remove_notify_peer_connection_request(connection_request_callback_id);
    }
    connection_established_callback_id = EOS_INVALID_NOTIFICATIONID;
    connection_interrupted_callback_id = EOS_INVALID_NOTIFICATIONID;
    connection_closed_callback_id = EOS_INVALID_NOTIFICATIONID;
    connection_request_callback_id = EOS_INVALID_NOTIFICATIONID;

    for (const ConnectionRequestData &request : pending_connection_requests) {
        Dictionary ret;
        ret["local_user_id"] = request.local_user_id;
        ret["remote_user_id"] = request.remote_user_id;
        ret["socket_id"] = request.socket_name;
        emit_signal("connection_request_removed", ret);
    }
    pending_connection_requests.clear();

    initialized = false;
}

void EOSGPacketPeerMediator::terminate() {
    _terminate();
    EOSGMultiplayerPeer::set_local_user_id("");
}

/****************************************
 * get_packet_count_from_remote_user
 * Parameters:
 *   remote_user - The user to count packets for.
 *   socket_id - The socket to count packets for.
 * Description: Counts the number of packets from the given remote user and for
 * the given socket. Returns the packet count.
 ****************************************/
int EOSGPacketPeerMediator::get_packet_count_from_remote_user(const String &remote_user, const String &socket_id) {
    ERR_FAIL_COND_V_MSG(!socket_packet_queues.has(socket_id), 0, vformat("Failed to get packet count for remote user. Socket \"%s\" does not exist", socket_id));
    int ret = 0;
    for (PacketData &data : socket_packet_queues[socket_id]) {
        if (data.get_sender() == remote_user) {
            ret++;
        }
    }
    return ret;
}

bool EOSGPacketPeerMediator::next_packet_is_peer_id_packet(const String &socket_id) {
    ERR_FAIL_COND_V_MSG(!socket_packet_queues.has(socket_id), false, "Failed to check next packet. Socket \"%s\" does not exist.");
    if (socket_packet_queues[socket_id].size() == 0)
        return false;
    PacketData packet = socket_packet_queues[socket_id].front()->get();
    uint8_t event = packet.get_data()->ptrw()[0];
    if (event == 1)
        return true;
    return false;
}

void EOS_CALL EOSGPacketPeerMediator::_on_peer_connection_established(const EOS_P2P_OnPeerConnectionEstablishedInfo *data) {
    String socket_id = data->SocketId->SocketName;
    if (!singleton->active_peers.has(socket_id))
        return;
    singleton->active_peers[socket_id]->peer_connection_established_callback(data);
}

void EOS_CALL EOSGPacketPeerMediator::_on_peer_connection_interrupted(const EOS_P2P_OnPeerConnectionInterruptedInfo *data) {
    String socket_id = data->SocketId->SocketName;
    if (!singleton->active_peers.has(socket_id))
        return;
    singleton->active_peers[socket_id]->peer_connection_interrupted_callback(data);
}

void EOS_CALL EOSGPacketPeerMediator::_on_remote_connection_closed(const EOS_P2P_OnRemoteConnectionClosedInfo *data) {
    String socket_name = data->SocketId->SocketName;
    List<ConnectionRequestData>::Element *e = singleton->pending_connection_requests.front();
    for (; e != nullptr; e = e->next()) {
        String request_remote_user_id = e->get().remote_user_id;
        String closed_remote_user_id = eosg_product_user_id_to_string(data->RemoteUserId);
        String request_socket_name = e->get().socket_name;
        if (request_remote_user_id == closed_remote_user_id && socket_name == request_socket_name) {
            Dictionary ret;
            ret["local_user_id"] = e->get().local_user_id;
            ret["remote_user_id"] = e->get().remote_user_id;
            ret["socket_id"] = e->get().socket_name;
            singleton->emit_signal("connection_request_removed", ret);
            e->erase();
            break;
        }
    }
    if (!singleton->active_peers.has(socket_name))
        return;
    singleton->active_peers[socket_name]->remote_connection_closed_callback(data);
}

void EOS_CALL EOSGPacketPeerMediator::_on_incoming_connection_request(const EOS_P2P_OnIncomingConnectionRequestInfo *data) {
    ConnectionRequestData request_data;
    request_data.local_user_id = eosg_product_user_id_to_string(data->LocalUserId);
    request_data.remote_user_id = eosg_product_user_id_to_string(data->RemoteUserId);
    request_data.socket_name = data->SocketId->SocketName;
    if (!singleton->active_peers.has(request_data.socket_name)) {
        singleton->pending_connection_requests.push_back(request_data);
        Dictionary ret;
        ret["local_user_id"] = request_data.local_user_id;
        ret["remote_user_id"] = request_data.remote_user_id;
        ret["socket_id"] = request_data.socket_name;
        singleton->emit_signal("connection_request_received", ret);
        return;
    }
    singleton->active_peers[request_data.socket_name]->connection_request_callback(request_data);
}

void EOSGPacketPeerMediator::_on_connect_interface_login(Dictionary data) {
    int result_code = data["result_code"];
    if (static_cast<EOS_EResult>(result_code) != EOS_EResult::EOS_Success) {
        return;
    }
    String local_user_id = data["local_user_id"];
    ERR_FAIL_COND_MSG(local_user_id.is_empty(), "Local user id was not set on connect interface login.");

    if (initialized && local_user_id == EOSGMultiplayerPeer::get_local_user_id()) {
        return;
    }

    _terminate();

    EOSGMultiplayerPeer::set_local_user_id(local_user_id);
    _init();
}

void EOSGPacketPeerMediator::_on_connect_interface_create_user(Dictionary data) {
    _on_connect_interface_login(data);
}

void EOSGPacketPeerMediator::_on_connect_interface_logout(Dictionary data) {
    int result_code = data["result_code"];
    if (static_cast<EOS_EResult>(result_code) != EOS_EResult::EOS_Success) {
        return;
    }
    String local_user_id = data["local_user_id"];
    if (local_user_id != EOSGMultiplayerPeer::get_local_user_id()) {
        return;
    }
    terminate();
}

bool EOSGPacketPeerMediator::_add_connection_established_callback() {
    String local_user_id_str = EOSGMultiplayerPeer::get_local_user_id();
    EOS_ProductUserId local_user_id = eosg_string_to_product_user_id(local_user_id_str.utf8().get_data());
    EOS_P2P_AddNotifyPeerConnectionEstablishedOptions connection_established_options;
    connection_established_options.ApiVersion = EOS_P2P_ADDNOTIFYPEERCONNECTIONESTABLISHED_API_LATEST;
    connection_established_options.LocalUserId = local_user_id;
    connection_established_options.SocketId = nullptr;
    connection_established_callback_id = IEOS::get_singleton()->_p2p_add_notify_peer_connection_established(&connection_established_options,
            _on_peer_connection_established);
    ERR_FAIL_COND_V_MSG(connection_established_callback_id == EOS_INVALID_NOTIFICATIONID, false, "Failed to add connection established callback.");
    return true;
}

bool EOSGPacketPeerMediator::_add_connection_interrupted_callback() {
    String local_user_id_str = EOSGMultiplayerPeer::get_local_user_id();
    EOS_ProductUserId local_user_id = eosg_string_to_product_user_id(local_user_id_str.utf8().get_data());
    EOS_P2P_AddNotifyPeerConnectionInterruptedOptions connection_interrupted_options;
    connection_interrupted_options.ApiVersion = EOS_P2P_ADDNOTIFYPEERCONNECTIONINTERRUPTED_API_LATEST;
    connection_interrupted_options.LocalUserId = local_user_id;
    connection_interrupted_options.SocketId = nullptr;
    connection_interrupted_callback_id = IEOS::get_singleton()->_p2p_add_notify_peer_connection_interrupted(&connection_interrupted_options,
            _on_peer_connection_interrupted);
    ERR_FAIL_COND_V_MSG(connection_interrupted_callback_id == EOS_INVALID_NOTIFICATIONID, false, "Failed to add connection interrupted callback.");
    return true;
}

bool EOSGPacketPeerMediator::_add_connection_closed_callback() {
    String local_user_id_str = EOSGMultiplayerPeer::get_local_user_id();
    EOS_ProductUserId local_user_id = eosg_string_to_product_user_id(local_user_id_str.utf8().get_data());
    EOS_P2P_AddNotifyPeerConnectionClosedOptions connection_closed_options;
    connection_closed_options.ApiVersion = EOS_P2P_ADDNOTIFYPEERCONNECTIONCLOSED_API_LATEST;
    connection_closed_options.LocalUserId = local_user_id;
    connection_closed_options.SocketId = nullptr;
    connection_closed_callback_id = IEOS::get_singleton()->_p2p_add_notify_peer_connection_closed(&connection_closed_options,
            _on_remote_connection_closed);
    ERR_FAIL_COND_V_MSG(connection_closed_callback_id == EOS_INVALID_NOTIFICATIONID, false, "Failed to add connection closed callback.");
    return true;
}

bool EOSGPacketPeerMediator::_add_connection_request_callback() {
    String local_user_id_str = EOSGMultiplayerPeer::get_local_user_id();
    EOS_ProductUserId local_user_id = eosg_string_to_product_user_id(local_user_id_str.utf8().get_data());
    EOS_P2P_AddNotifyPeerConnectionRequestOptions connection_request_options;
    connection_request_options.ApiVersion = EOS_P2P_ADDNOTIFYPEERCONNECTIONREQUEST_API_LATEST;
    connection_request_options.LocalUserId = local_user_id;
    connection_request_options.SocketId = nullptr;
    connection_request_callback_id = IEOS::get_singleton()->_p2p_add_notify_peer_connection_request(&connection_request_options,
            _on_incoming_connection_request);
    ERR_FAIL_COND_V_MSG(connection_request_callback_id == EOS_INVALID_NOTIFICATIONID, false, "Failed to add connection request callback.");
    return true;
}

void EOSGPacketPeerMediator::_forward_pending_connection_requests(EOSGMultiplayerPeer *peer) {
    List<ConnectionRequestData>::Element *e = pending_connection_requests.front();
    List<List<ConnectionRequestData>::Element *> del;
    for (; e != nullptr; e = e->next()) {
        if (peer->get_socket() != e->get().socket_name)
            continue;
        peer->connection_request_callback(e->get());
        del.push_back(e);
    }
    for (List<ConnectionRequestData>::Element *e : del) {
        Dictionary ret;
        ret["local_user_id"] = e->get().local_user_id;
        ret["remote_user_id"] = e->get().remote_user_id;
        ret["socket_id"] = e->get().socket_name;
        emit_signal("connection_request_removed", ret);
        e->erase();
    }
}

EOSGPacketPeerMediator::EOSGPacketPeerMediator() {
    ERR_FAIL_COND_MSG(singleton != nullptr, "EOSGPacketPeerMediator already initialized");
    singleton = this;

    process_frame_callback = Callable(this, "_on_process_frame");

    connect_interface_login_callback = Callable(this, "_on_connect_interface_login");
    IEOS::get_singleton()->connect("connect_interface_login_callback", connect_interface_login_callback);

    connect_interface_create_user_callback = Callable(this, "_on_connect_interface_create_user");
    IEOS::get_singleton()->connect("connect_interface_create_user_callback", connect_interface_create_user_callback);

    connect_interface_logout_callback = Callable(this, "_on_connect_interface_logout");
    IEOS::get_singleton()->connect("connect_interface_logout_callback", connect_interface_logout_callback);
}

EOSGPacketPeerMediator::~EOSGPacketPeerMediator() {
    if (singleton != this)
        return;
    singleton = nullptr;
}