/****************************************
 * EOSGMultiplayerPeer
 * Author: Dallin Lovin aka LowFire
 * Description: Multiplayer peer that uses the EOS P2P Interface to allow users to
 * establish direct peer-to-peer connections with other players over the internet.
 * NAT punchthrough is handled automatically by the P2P interface and a relay server
 * is used if direct connection is not possible. EOSGMultiplayerPeer allows users to
 * create either a client, server, or mesh instance. A server opens a socket and actively listens
 * for incoming connection requests. When a connection request is received, a server can either
 * accept or reject the connection request. Servers auto accept connection requests by default.
 * Clients can only connect to a server instance and cannot accept connection requests
 * from anyone. Clients are only allowed to be connected to a single peer and that peer
 * must be a server. Mesh instances can arbitrarily connect to each other using a common
 * socket id. They can also connect to a server instance. The socket id must be the same on
 * all mesh instances if they are to connect to each other. Once connected, mesh instances can
 * send packets to each other just like a server and clients, but those packets will not be relayed. A mesh instance can only send
 * packets to peers they are directly connected to.
 ****************************************/

#include "eosg_multiplayer_peer.h"
#include "eosg_packet_peer_mediator.h"
#include "godot_cpp/variant/char_utils.hpp"
#include "ieos.h"
#include <chrono>

using namespace godot;

EOS_ProductUserId EOSGMultiplayerPeer::s_local_user_id = nullptr;

static EOS_HP2P _p2p() {
    return IEOS::get_singleton()->get_p2p_interface();
}

static void _encode_uint16(uint8_t *buffer, uint16_t value) {
    buffer[0] = value & 0xff;
    buffer[1] = value >> 8;
}

static uint16_t _decode_uint16(const uint8_t *buffer) {
    return static_cast<uint16_t>(buffer[0] | (buffer[1] << 8));
}

static uint64_t _fragment_key(uint32_t peer_id, uint8_t channel, uint16_t message_id) {
    return (static_cast<uint64_t>(peer_id) << 24) | (static_cast<uint64_t>(channel) << 16) | message_id;
}

void EOSGMultiplayerPeer::_bind_methods() {
    ClassDB::bind_static_method("EOSGMultiplayerPeer", D_METHOD("get_local_user_id"), &EOSGMultiplayerPeer::get_local_user_id);

    ClassDB::bind_method(D_METHOD("accept_all_connection_requests"), &EOSGMultiplayerPeer::accept_all_connection_requests);
    ClassDB::bind_method(D_METHOD("accept_connection_request", "remote_user_id"), &EOSGMultiplayerPeer::accept_connection_request);
    ClassDB::bind_method(D_METHOD("add_mesh_peer", "remote_user_id"), &EOSGMultiplayerPeer::add_mesh_peer);
    ClassDB::bind_method(D_METHOD("create_client", "socket_id", "remote_user_id"), &EOSGMultiplayerPeer::create_client);
    ClassDB::bind_method(D_METHOD("create_mesh", "socket_id"), &EOSGMultiplayerPeer::create_mesh);
    ClassDB::bind_method(D_METHOD("create_server", "socket_id"), &EOSGMultiplayerPeer::create_server);
    ClassDB::bind_method(D_METHOD("deny_all_connection_requests"), &EOSGMultiplayerPeer::deny_all_connection_requests);
    ClassDB::bind_method(D_METHOD("deny_connection_request", "remote_user_id"), &EOSGMultiplayerPeer::deny_connection_request);
    ClassDB::bind_method(D_METHOD("get_active_mode"), &EOSGMultiplayerPeer::get_active_mode);
    ClassDB::bind_method(D_METHOD("get_all_connection_requests"), &EOSGMultiplayerPeer::get_all_connection_requests);
    ClassDB::bind_method(D_METHOD("get_all_peers"), &EOSGMultiplayerPeer::get_all_peers);
    ClassDB::bind_method(D_METHOD("get_peer_id", "remote_user_id"), &EOSGMultiplayerPeer::get_peer_id);
    ClassDB::bind_method(D_METHOD("get_peer_user_id", "peer_id"), &EOSGMultiplayerPeer::get_peer_user_id);
    ClassDB::bind_method(D_METHOD("get_socket"), &EOSGMultiplayerPeer::get_socket);
    ClassDB::bind_method(D_METHOD("has_peer", "peer_id"), &EOSGMultiplayerPeer::has_peer);
    ClassDB::bind_method(D_METHOD("has_user_id", "remote_user_id"), &EOSGMultiplayerPeer::has_user_id);
    ClassDB::bind_method(D_METHOD("is_allowing_delayed_delivery"), &EOSGMultiplayerPeer::is_allowing_delayed_delivery);
    ClassDB::bind_method(D_METHOD("is_auto_accepting_connection_requests"), &EOSGMultiplayerPeer::is_auto_accepting_connection_requests);
    ClassDB::bind_method(D_METHOD("is_polling"), &EOSGMultiplayerPeer::is_polling);
    ClassDB::bind_method(D_METHOD("set_allow_delayed_delivery", "allow"), &EOSGMultiplayerPeer::set_allow_delayed_delivery);
    ClassDB::bind_method(D_METHOD("set_auto_accept_connection_requests", "enable"), &EOSGMultiplayerPeer::set_auto_accept_connection_requests);
    ClassDB::bind_method(D_METHOD("set_is_polling", "polling"), &EOSGMultiplayerPeer::set_is_polling);

    BIND_ENUM_CONSTANT(MODE_NONE);
    BIND_ENUM_CONSTANT(MODE_SERVER);
    BIND_ENUM_CONSTANT(MODE_CLIENT);
    BIND_ENUM_CONSTANT(MODE_MESH);

    ADD_SIGNAL(MethodInfo("peer_connection_established", PropertyInfo(Variant::DICTIONARY, "callback_data")));
    ADD_SIGNAL(MethodInfo("peer_connection_interrupted", PropertyInfo(Variant::DICTIONARY, "callback_data")));
    ADD_SIGNAL(MethodInfo("peer_connection_closed", PropertyInfo(Variant::DICTIONARY, "callback_data")));
    ADD_SIGNAL(MethodInfo("incoming_connection_request", PropertyInfo(Variant::DICTIONARY, "callback_data")));
}

/****************************************
 * create_server
 * Parameters:
 *   socket_id - The socket id the server uses to listen for connection requests.
 * Description: Creates a server instance using the given socket id.
 ****************************************/
Error EOSGMultiplayerPeer::create_server(const String &socket_id) {
    ERR_FAIL_NULL_V_MSG(s_local_user_id, ERR_UNCONFIGURED, "Failed to create server. Local user id has not been set.");
    ERR_FAIL_COND_V_MSG(_is_active(), ERR_ALREADY_IN_USE, "Failed to create server. Multiplayer instance is already active.");

    unique_id = 1;
    active_mode = MODE_SERVER;
    connection_status = CONNECTION_CONNECTED;
    polling = true;
    set_refuse_new_connections(false);

    socket = EOSGSocket(socket_id);
    if (socket.get_name().is_empty()) {
        _close();
        ERR_FAIL_V_MSG(ERR_CANT_CREATE, "Failed to create server.");
    }

    bool success = EOSGPacketPeerMediator::get_singleton()->register_peer(this);

    if (!success) {
        _close();
        ERR_FAIL_V_MSG(ERR_CANT_CREATE, "Failed to create server.");
    }

    return OK;
}

/****************************************
 * create_client
 * Parameters:
 *   socket_id - The socket id of the server the client is trying to connect to.
 *   remote_user_id - The user id of the server the client is trying to connect to.
 * Description: Creates a client instance and sends a connection request to the server using
 * the socket id and remote user id. Clients are only allowed to connect to servers. If the
 * remote user is another client or a mesh instance, connection will fail.
 ****************************************/
Error EOSGMultiplayerPeer::create_client(const String &socket_id, const String &remote_user_id) {
    ERR_FAIL_NULL_V_MSG(s_local_user_id, ERR_UNCONFIGURED, "Failed to create client. Local user id has not been set.");
    ERR_FAIL_COND_V_MSG(!_is_valid_user_id(remote_user_id), ERR_INVALID_PARAMETER, "Failed to create client. remote_user_id is not a product user id: it has 32 hexadecimal characters.");
    ERR_FAIL_COND_V_MSG(remote_user_id == get_local_user_id(), ERR_INVALID_PARAMETER, "Failed to create client. remote_user_id is the local user's own id; pass the host's product user id.");
    ERR_FAIL_COND_V_MSG(_is_active(), ERR_ALREADY_IN_USE, "Failed to create client. Multiplayer instance is already active.");

    unique_id = generate_unique_id();
    active_mode = MODE_CLIENT;
    connection_status = CONNECTION_CONNECTING;
    polling = true;
    set_refuse_new_connections(false);

    socket = EOSGSocket(socket_id);
    if (socket.get_name().is_empty()) {
        _close();
        ERR_FAIL_V_MSG(ERR_CANT_CREATE, "Failed to create client.");
    }

    bool success = EOSGPacketPeerMediator::get_singleton()->register_peer(this);

    if (!success) {
        _close();
        ERR_FAIL_V_MSG(ERR_CANT_CREATE, "Failed to create client.");
    }

    EOSGPacket packet;
    packet.set_event(EVENT_RECIEVE_PEER_ID);
    packet.set_channel(CH_RELIABLE);
    packet.set_reliability(EOS_EPacketReliability::EOS_PR_ReliableUnordered);
    packet.set_sender(unique_id);
    packet.prepare();

    Error result = _send_to(eosg_string_to_product_user_id(remote_user_id.utf8().get_data()), packet);

    if (result != OK) {
        _close();
        return result;
    }
    return OK;
}

/****************************************
 * create_mesh
 * Parameters:
 *   socket_id - The socket id the mesh instance uses to listen for connection requests.
 * Description: Creates a mesh instance using the given socket id. Other mesh instances can send
 * connection requests to this instance using the socket id.
 ****************************************/
Error EOSGMultiplayerPeer::create_mesh(const String &socket_id) {
    ERR_FAIL_NULL_V_MSG(s_local_user_id, ERR_UNCONFIGURED, "Failed to create mesh. Local user id has not been set.");
    ERR_FAIL_COND_V_MSG(_is_active(), ERR_ALREADY_IN_USE, "Failed to create mesh. Multiplayer instance is already active.");

    unique_id = generate_unique_id();
    active_mode = MODE_MESH;
    connection_status = CONNECTION_CONNECTED;
    polling = true;

    socket = EOSGSocket(socket_id);
    if (socket.get_name().is_empty()) {
        _close();
        ERR_FAIL_V_MSG(ERR_CANT_CREATE, "Failed to create mesh.");
    }

    bool success = EOSGPacketPeerMediator::get_singleton()->register_peer(this);

    if (!success) {
        _close();
        ERR_FAIL_V_MSG(ERR_CANT_CREATE, "Failed to create mesh.");
    }

    return OK;
}

/****************************************
 * add_mesh_peer
 * Parameters:
 *   remote_user_id - The remote user id of the other mesh instance this mesh instance is trying to
 * connect to.
 * Description: Sends a connection request to another mesh instance using the remote user id. If the connection
 * request is accepted, the other instance is added as a peer.
 ****************************************/
Error EOSGMultiplayerPeer::add_mesh_peer(const String &remote_user_id) {
    ERR_FAIL_NULL_V_MSG(s_local_user_id, ERR_UNCONFIGURED, "Failed to add mesh peer. Local user id has not been set.");
    ERR_FAIL_COND_V_MSG(!_is_valid_user_id(remote_user_id), ERR_INVALID_PARAMETER, "Failed to add mesh peer. remote_user_id is not a product user id: it has 32 hexadecimal characters.");
    ERR_FAIL_COND_V_MSG(remote_user_id == get_local_user_id(), ERR_INVALID_PARAMETER, "Failed to add mesh peer. remote_user_id is the local user's own id.");
    ERR_FAIL_COND_V_MSG(active_mode != MODE_MESH, ERR_UNCONFIGURED, "Failed to add mesh peer. Multiplayer instance is not in mesh mode.");
    ERR_FAIL_COND_V_MSG(has_user_id(remote_user_id), ERR_ALREADY_EXISTS, "Failed to add mesh peer. Already connected to peer");

    EOSGPacket packet;
    packet.set_event(EVENT_MESH_CONNECTION_REQUEST);
    packet.set_channel(CH_RELIABLE);
    packet.set_reliability(EOS_EPacketReliability::EOS_PR_ReliableUnordered);
    packet.set_sender(unique_id);
    packet.prepare();

    _send_to(eosg_string_to_product_user_id(remote_user_id.utf8().get_data()), packet);

    return OK;
}

/****************************************
 * get_socket
 * Description: Returns the socket id of this multiplayer instance.
 ****************************************/
String EOSGMultiplayerPeer::get_socket() const {
    return socket.get_name();
}

/****************************************
 * get_all_connection_requests
 * Description: Returns all connection requests currently pending. Returns an empty
 * array if there are none.
 ****************************************/
Array EOSGMultiplayerPeer::get_all_connection_requests() {
    Array ret = Array();
    for (const EOS_ProductUserId &remote_user : pending_connection_requests) {
        ret.push_back(eosg_product_user_id_to_string(remote_user));
    }
    return ret;
}

/****************************************
 * get_peer_user_id
 * Parameters:
 *   p_id - The peer id of the peer to return the user id of.
 * Description: Returns the remote user id of the given peer. Returns an empty string
 * if the peer could not be found.
 ****************************************/
String EOSGMultiplayerPeer::get_peer_user_id(int p_id) {
    String ret = "";
    if (!peers.has(p_id)) {
        return ret;
    }
    EOS_ProductUserId user_id = peers.get(p_id);
    ret = eosg_product_user_id_to_string(user_id);
    return ret;
}

/****************************************
 * get_peer_id
 * Parameters:
 *   remote_user_id - The remote user id used to find a peer.
 * Description: Retrieves the peer id of a peer using their remote user id. Returns 0
 * if no peer with a matching remote user id could be found.
 ****************************************/
int EOSGMultiplayerPeer::get_peer_id(const String &remote_user_id) {
    for (KeyValue<uint32_t, EOS_ProductUserId> &E : peers) {
        EOS_ProductUserId user_id = E.value;
        String user_id_str = eosg_product_user_id_to_string(user_id);
        if (remote_user_id == user_id_str) {
            return E.key;
        }
    }
    return 0;
}

/****************************************
 * has_peer
 * Parameters:
 *   peer_id - The peer id of the peer to find.
 * Description: Returns whether or not this multiplayer instance has the given
 * peer.
 ****************************************/
bool EOSGMultiplayerPeer::has_peer(int peer_id) {
    return peers.has(peer_id);
}

/****************************************
 * has_user_id
 * Parameters:
 *   remote_user_id - The remote user id to look for.
 * Description: Returns whether or not this multiplayer instance has a peer with the given
 * remote user id.
 ****************************************/
bool EOSGMultiplayerPeer::has_user_id(const String &remote_user_id) {
    for (KeyValue<uint32_t, EOS_ProductUserId> &E : peers) {
        String peer_user_id = eosg_product_user_id_to_string(E.value);
        if (remote_user_id != peer_user_id)
            continue;
        return true;
    }
    return false;
}

void EOSGMultiplayerPeer::_clear_peer_packet_queue(int p_id) {
    ERR_FAIL_COND_MSG(!peers.has(p_id), "Failed to clear packet queue for peer. Peer was not found.");

    socket.clear_packets_from_peer(p_id);
    _clear_fragments_from_peer(p_id);
    String remote_user_id = eosg_product_user_id_to_string(peers[p_id]);
    EOSGPacketPeerMediator::get_singleton()->clear_packets_from_remote_user(socket.get_name(), remote_user_id);
}

/****************************************
 * get_all_peers
 * Description: Gets all connected peers. Returns a dictionary, using the peer id as key
 * and the peer's remote user id as value.
 ****************************************/
Dictionary EOSGMultiplayerPeer::get_all_peers() {
    Dictionary ret;
    for (KeyValue<uint32_t, EOS_ProductUserId> &E : peers) {
        EOS_ProductUserId user_id = E.value;
        ret[E.key] = eosg_product_user_id_to_string(user_id);
    }
    return ret;
}

/****************************************
 * set_allow_delayed_delivery
 * Parameters:
 *   allow - bool used to set allowed delivery.
 * Description: Set whether or not delayed delivery should be allowed on all sent packets.
 * This means that packets will be delayed in their delivery if a connenetion with the other
 * peer has not been estalished yet, otherwise the packets will be dropped.
 ****************************************/
void EOSGMultiplayerPeer::set_allow_delayed_delivery(bool allow) {
    allow_delayed_delivery = allow;
}

/****************************************
 * is_allowing_delayed_delivery
 * Description: Returns whether or not delayed deliver is turned on.
 ****************************************/
bool EOSGMultiplayerPeer::is_allowing_delayed_delivery() {
    return allow_delayed_delivery;
}

/****************************************
 * set_auto_accept_connection_requests
 * Parameters:
 *   enable - bool used to set auto accept connection requests.
 * Description: Set whether or not to auto accept connection requests when they are
 * recieved. If this is off, connection requests are put into a list to be accepted
 * or denied later if desired.
 ****************************************/
void EOSGMultiplayerPeer::set_auto_accept_connection_requests(bool enable) {
    auto_accept_connection_requests = enable;
}

/****************************************
 * is_auto_accepting_connection_requests
 * Description: Returns whether or not auto accepting connection requests is on.
 ****************************************/
bool EOSGMultiplayerPeer::is_auto_accepting_connection_requests() {
    return auto_accept_connection_requests;
}

/****************************************
 * accept_connection_request
 * Parameters:
 *   remote_user - The remote user id of the peer to accept a connection request from.
 * Description: Accepts a connection request from the given peer. If the connection request is accepted,
 * the peer will establish a connection with this multiplayer instance and peer id's will be exchanged.
 * The method does nothing if no connection request could be found using the given remote user id.
 ****************************************/
void EOSGMultiplayerPeer::accept_connection_request(const String &remote_user) {
    ERR_FAIL_COND_MSG(active_mode == MODE_NONE, "Cannot accept connection requests when multiplayer instance is not active.");
    ERR_FAIL_COND_MSG(active_mode == MODE_CLIENT, "Clients are not allowed to accept connection requests.");
    ERR_FAIL_NULL_MSG(s_local_user_id, "Cannot accept connection requests. Local user id has not been set.");

    EOS_ProductUserId remote_user_id;
    if (!_find_connection_request(remote_user, remote_user_id))
        return;

    EOS_P2P_AcceptConnectionOptions options;
    options.ApiVersion = EOS_P2P_ACCEPTCONNECTION_API_LATEST;
    options.LocalUserId = s_local_user_id;
    options.RemoteUserId = remote_user_id;
    options.SocketId = socket.get_id();
    EOS_EResult result = _p2p() ? EOS_P2P_AcceptConnection(_p2p(), &options) : EOS_EResult::EOS_InvalidState;

    ERR_FAIL_COND_MSG(result == EOS_EResult::EOS_InvalidParameters, "Failed to accept connection request! Invalid parameters.");

    pending_connection_requests.erase(remote_user_id);
}

/****************************************
 * deny_connection_request
 * Parameters:
 *   remote_user - The remote user id of the peer to deny a connection request from.
 * Description: Denies a connection request from the given peer. The connection request is removed
 * from the list of pending connection requests when denied and the connection is closed with the peer.
 ****************************************/
void EOSGMultiplayerPeer::deny_connection_request(const String &remote_user) {
    ERR_FAIL_NULL_MSG(s_local_user_id, "Failed to deny connection request. Local user id not set");
    if (active_mode == MODE_NONE || active_mode == MODE_CLIENT)
        return;
    EOS_ProductUserId remote_user_id;
    if (!_find_connection_request(remote_user, remote_user_id))
        return;

    EOS_P2P_AcceptConnectionOptions accept_options;
    accept_options.ApiVersion = EOS_P2P_ACCEPTCONNECTION_API_LATEST;
    accept_options.LocalUserId = s_local_user_id;
    accept_options.RemoteUserId = remote_user_id;
    accept_options.SocketId = socket.get_id();
    if (_p2p()) {
        EOS_P2P_AcceptConnection(_p2p(), &accept_options);
    }

    EOS_P2P_CloseConnectionOptions options;
    options.ApiVersion = EOS_P2P_CLOSECONNECTION_API_LATEST;
    options.LocalUserId = s_local_user_id;
    options.RemoteUserId = remote_user_id;
    options.SocketId = socket.get_id();
    EOS_EResult result = _p2p() ? EOS_P2P_CloseConnection(_p2p(), &options) : EOS_EResult::EOS_InvalidState;

    ERR_FAIL_COND_MSG(result == EOS_EResult::EOS_InvalidParameters, "Failed to deny connection. Invalid parameters.");

    EOSGPacketPeerMediator::get_singleton()->clear_packets_from_remote_user(socket.get_name(), remote_user);
    pending_connection_requests.erase(remote_user_id);
}

/****************************************
 * accept_all_connection_requests
 * Description: Accepts all connection requests currently pending.
 ****************************************/
void EOSGMultiplayerPeer::accept_all_connection_requests() {
    if (pending_connection_requests.size() == 0)
        return;

    ERR_FAIL_COND_MSG(active_mode == MODE_NONE, "Cannot accept connection requests when multiplayer instance is not active.");
    ERR_FAIL_COND_MSG(active_mode == MODE_CLIENT, "Clients are not allowed to accept connection requests.");
    ERR_FAIL_NULL_MSG(s_local_user_id, "Cannot accept connection requests. Local user id has not been set.");

    List<EOS_ProductUserId> requests = pending_connection_requests;
    for (const EOS_ProductUserId &remote_user_id : requests) {
        String remote_user_id_str = eosg_product_user_id_to_string(remote_user_id);
        accept_connection_request(remote_user_id_str);
    }
}

/****************************************
 * deny_all_connection_requests
 * Description: Denies all connection requests currently pending.
 ****************************************/
void EOSGMultiplayerPeer::deny_all_connection_requests() {
    ERR_FAIL_NULL_MSG(s_local_user_id, "Failed to deny connection requests. Local user id not set");
    if (active_mode == MODE_NONE || active_mode == MODE_CLIENT)
        return;

    List<EOS_ProductUserId> requests = pending_connection_requests;
    for (const EOS_ProductUserId &remote_user_id : requests) {
        String remote_user_id_str = eosg_product_user_id_to_string(remote_user_id);
        deny_connection_request(remote_user_id_str);
    }

    pending_connection_requests.clear();
}

/****************************************
 * get_active_mode
 * Description: Returns the active mode of the multiplayer peer, which could be either be MODE_CLIENT,
 * MODE_SERVER, MODE_MESH, or MODE_NONE. MODE_NONE is returned if the multiplayer instance is not
 * currently active.
 ****************************************/
EOSGMultiplayerPeer::Mode EOSGMultiplayerPeer::get_active_mode() {
    return active_mode;
}

Error EOSGMultiplayerPeer::_get_packet(const uint8_t **r_buffer, int32_t *r_buffer_size) {
    ERR_FAIL_COND_V_MSG(!socket.has_packet(), ERR_UNAVAILABLE, "No packets available.");
    current_packet = socket.pop_packet();

    *r_buffer = current_packet.get_payload();
    *r_buffer_size = current_packet.payload_size();

    return OK;
}

Error EOSGMultiplayerPeer::_put_packet(const uint8_t *p_buffer, int32_t p_buffer_size) {
    ERR_FAIL_NULL_V_MSG(s_local_user_id, ERR_UNCONFIGURED, "Local user id has not been set.");
    ERR_FAIL_COND_V_MSG(!_is_active(), ERR_UNCONFIGURED, "The multiplayer instance isn't currently active.");
    ERR_FAIL_COND_V_MSG(connection_status != CONNECTION_CONNECTED, ERR_UNCONFIGURED, "The multiplayer instance isn't currently connected");
    ERR_FAIL_COND_V_MSG(target_peer != 0 && !peers.has(ABS(target_peer)), ERR_INVALID_PARAMETER, vformat("Invalid target peer: %d", target_peer));
    ERR_FAIL_COND_V_MSG(p_buffer_size > _get_max_packet_size(), ERR_UNAVAILABLE, vformat("Failed to send packet. Its %d bytes exceed the limit of %d bytes.", p_buffer_size, _get_max_packet_size()));
    ERR_FAIL_COND_V(active_mode == MODE_CLIENT && !peers.has(1), ERR_BUG);

    TransferMode mode = _get_transfer_mode();
    EOS_EPacketReliability reliability = _convert_transfer_mode_to_eos_reliability(mode);
    uint8_t channel = mode == TRANSFER_MODE_UNRELIABLE ? CH_UNRELIABLE : CH_RELIABLE;
    uint8_t tr_channel = _get_transfer_channel();
    if (tr_channel > 0) {
        channel = CH_MAX + tr_channel - 1;
    }

    ERR_FAIL_COND_V_MSG(p_buffer_size < 0, ERR_INVALID_PARAMETER, "Failed to send packet. Buffer size is negative.");
    if (p_buffer_size > EOS_P2P_MAX_PACKET_SIZE - PACKET_HEADER_SIZE) {
        return _send_fragmented(p_buffer, p_buffer_size, reliability, channel);
    }

    EOSGPacket packet;
    packet.set_sender(unique_id);
    packet.set_reliability(reliability);
    packet.set_channel(channel);
    packet.set_event(EVENT_STORE_PACKET);
    Error store_result = packet.store_payload(p_buffer, p_buffer_size);
    ERR_FAIL_COND_V_MSG(store_result != OK, store_result, "Failed to send packet. Payload is too large.");
    packet.prepare();

    return _send(packet);
}

Error EOSGMultiplayerPeer::_send(const EOSGPacket &packet) {
    if (_is_server() || active_mode == MODE_MESH) {
        if (target_peer == 0) {
            return _broadcast(packet);
        }
        if (target_peer < 0) {
            return _broadcast(packet, ABS(target_peer));
        }
        return _send_to(peers[target_peer], packet);
    }
    return _send_to(peers[1], packet);
}

Error EOSGMultiplayerPeer::_send_fragmented(const uint8_t *p_buffer, int32_t p_buffer_size, EOS_EPacketReliability reliability, uint8_t channel) {
    const int32_t count = (p_buffer_size + FRAGMENT_PAYLOAD_SIZE - 1) / FRAGMENT_PAYLOAD_SIZE;
    const uint16_t message_id = next_fragment_message_id++;
    const int32_t fragment_header_size = INDEX_FRAGMENT_DATA - INDEX_FRAGMENT_MESSAGE_ID;

    EOS_P2P_GetPacketQueueInfoOptions queue_options;
    queue_options.ApiVersion = EOS_P2P_GETPACKETQUEUEINFO_API_LATEST;
    EOS_P2P_PacketQueueInfo queue = {};
    if (_p2p() && EOS_P2P_GetPacketQueueInfo(_p2p(), &queue_options, &queue) == EOS_EResult::EOS_Success && queue.OutgoingPacketQueueMaxSizeBytes != EOS_P2P_MAX_QUEUE_SIZE_UNLIMITED) {
        uint64_t recipients = 1;
        if ((_is_server() || active_mode == MODE_MESH) && target_peer <= 0) {
            recipients = peers.size() - (target_peer < 0 && peers.has(ABS(target_peer)) ? 1 : 0);
        }
        const uint64_t needed_bytes = recipients * count * EOS_P2P_MAX_PACKET_SIZE;
        ERR_FAIL_COND_V_MSG(queue.OutgoingPacketQueueCurrentSizeBytes + needed_bytes > queue.OutgoingPacketQueueMaxSizeBytes, ERR_OUT_OF_MEMORY, vformat("Failed to send packet. Its %d bytes don't fit in the outgoing EOS P2P packet queue, which holds %d of at most %d bytes. Send less at a time, or raise the limit with HP2P.set_packet_queue_size().", p_buffer_size, queue.OutgoingPacketQueueCurrentSizeBytes, queue.OutgoingPacketQueueMaxSizeBytes));
    }

    uint8_t fragment[EOS_P2P_MAX_PACKET_SIZE - PACKET_HEADER_SIZE];
    _encode_uint16(fragment + INDEX_FRAGMENT_MESSAGE_ID - PACKET_HEADER_SIZE, message_id);
    _encode_uint16(fragment + INDEX_FRAGMENT_COUNT - PACKET_HEADER_SIZE, static_cast<uint16_t>(count));

    for (int32_t index = 0; index < count; index++) {
        const int32_t offset = index * FRAGMENT_PAYLOAD_SIZE;
        const int32_t size = MIN(static_cast<int32_t>(FRAGMENT_PAYLOAD_SIZE), p_buffer_size - offset);
        _encode_uint16(fragment + INDEX_FRAGMENT_INDEX - PACKET_HEADER_SIZE, static_cast<uint16_t>(index));
        memcpy(fragment + fragment_header_size, p_buffer + offset, size);

        EOSGPacket packet;
        packet.set_sender(unique_id);
        packet.set_reliability(reliability);
        packet.set_channel(channel);
        packet.set_event(EVENT_FRAGMENT);
        packet.store_payload(fragment, fragment_header_size + size);
        packet.prepare();

        Error result = _send(packet);
        if (result != OK) {
            return result;
        }
    }
    return OK;
}

void EOSGMultiplayerPeer::_receive_fragment(const uint8_t *packet, int32_t packet_size, uint32_t peer_id, uint8_t channel) {
    if (packet_size <= INDEX_FRAGMENT_DATA) {
        return;
    }
    const uint16_t message_id = _decode_uint16(packet + INDEX_FRAGMENT_MESSAGE_ID);
    const uint16_t index = _decode_uint16(packet + INDEX_FRAGMENT_INDEX);
    const uint16_t count = _decode_uint16(packet + INDEX_FRAGMENT_COUNT);
    const int32_t size = packet_size - INDEX_FRAGMENT_DATA;
    if (count < 2 || count > MAX_FRAGMENT_COUNT || index >= count || size > FRAGMENT_PAYLOAD_SIZE) {
        return;
    }
    const bool is_last = index == count - 1;
    if (!is_last && size != FRAGMENT_PAYLOAD_SIZE) {
        return;
    }

    const EOS_EPacketReliability reliability = static_cast<EOS_EPacketReliability>(packet[INDEX_TRANSFER_MODE]);
    const bool reliable = reliability != EOS_EPacketReliability::EOS_PR_UnreliableUnordered;
    const uint64_t key = _fragment_key(peer_id, channel, message_id);
    const uint64_t now_msec = static_cast<uint64_t>(std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch()).count());

    HashMap<uint64_t, FragmentedPacket>::Iterator found = incoming_fragments.find(key);
    if (found != incoming_fragments.end() && (found->value.count != count || found->value.reliable != reliable)) {
        incoming_fragments.erase(key);
        found = incoming_fragments.end();
    }
    if (found == incoming_fragments.end()) {
        _make_room_for_fragments(peer_id, channel, reliable, now_msec);
        FragmentedPacket started;
        started.data.resize(count * FRAGMENT_PAYLOAD_SIZE);
        started.received.resize(count);
        started.received.fill(0);
        started.count = count;
        started.reliable = reliable;
        started.started_msec = now_msec;
        found = incoming_fragments.insert(key, started);
    }

    FragmentedPacket &message = found->value;
    if (message.received[index] != 0) {
        return;
    }
    memcpy(message.data.ptrw() + index * FRAGMENT_PAYLOAD_SIZE, packet + INDEX_FRAGMENT_DATA, size);
    message.received.ptrw()[index] = 1;
    message.received_count++;
    if (is_last) {
        message.last_fragment_size = size;
    }
    if (message.received_count < count) {
        return;
    }

    EOSGPacket complete;
    complete.store_payload(message.data.ptr(), (count - 1) * FRAGMENT_PAYLOAD_SIZE + message.last_fragment_size);
    complete.set_event(EVENT_STORE_PACKET);
    complete.set_sender(peer_id);
    complete.set_reliability(reliability);
    complete.set_channel(channel);
    incoming_fragments.erase(key);
    socket.push_packet(complete);
}

void EOSGMultiplayerPeer::_make_room_for_fragments(uint32_t peer_id, uint8_t channel, bool reliable, uint64_t now_msec) {
    const uint64_t stream = _fragment_key(peer_id, channel, 0) >> 16;
    List<uint64_t> stale;
    for (KeyValue<uint64_t, FragmentedPacket> &E : incoming_fragments) {
        if (E.value.reliable) {
            if (reliable && (E.key >> 16) == stream) {
                stale.push_back(E.key);
            }
        } else if (now_msec - E.value.started_msec > UNRELIABLE_FRAGMENT_TIMEOUT_MSEC) {
            stale.push_back(E.key);
        }
    }
    for (const uint64_t &key : stale) {
        incoming_fragments.erase(key);
    }
    if (reliable) {
        return;
    }

    while (true) {
        int64_t waiting_bytes = 0;
        uint64_t oldest_key = 0;
        uint64_t oldest_msec = UINT64_MAX;
        for (KeyValue<uint64_t, FragmentedPacket> &E : incoming_fragments) {
            if (E.value.reliable || (E.key >> 24) != peer_id) {
                continue;
            }
            waiting_bytes += E.value.data.size();
            if (E.value.started_msec < oldest_msec) {
                oldest_msec = E.value.started_msec;
                oldest_key = E.key;
            }
        }
        if (waiting_bytes <= MAX_FRAGMENTED_PACKET_SIZE) {
            return;
        }
        incoming_fragments.erase(oldest_key);
    }
}

void EOSGMultiplayerPeer::_clear_fragments_from_peer(uint32_t peer_id) {
    List<uint64_t> keys;
    for (KeyValue<uint64_t, FragmentedPacket> &E : incoming_fragments) {
        if ((E.key >> 24) == peer_id) {
            keys.push_back(E.key);
        }
    }
    for (const uint64_t &key : keys) {
        incoming_fragments.erase(key);
    }
}

bool EOSGMultiplayerPeer::_is_valid_user_id(const String &user_id) {
    if (user_id.length() != EOS_PRODUCTUSERID_MAX_LENGTH) {
        return false;
    }
    for (int i = 0; i < user_id.length(); i++) {
        if (!is_hex_digit(user_id[i])) {
            return false;
        }
    }
    return true;
}

int32_t EOSGMultiplayerPeer::_get_available_packet_count() const {
    return socket.get_packet_count();
}

int32_t EOSGMultiplayerPeer::_get_max_packet_size() const {
    return MAX_FRAGMENTED_PACKET_SIZE;
}

int32_t EOSGMultiplayerPeer::_get_packet_channel() const {
    int32_t channel = socket.get_packet_channel();
    if (channel >= CH_MAX) {
        return channel - CH_MAX + 1;
    }
    return 0;
}

MultiplayerPeer::TransferMode EOSGMultiplayerPeer::_get_packet_mode() const {
    return _convert_eos_reliability_to_transfer_mode(socket.get_packet_reliability());
}

void EOSGMultiplayerPeer::_set_transfer_channel(int32_t p_channel) {
    transfer_channel = p_channel;
}

int32_t EOSGMultiplayerPeer::_get_transfer_channel() const {
    return transfer_channel;
}

void EOSGMultiplayerPeer::_set_transfer_mode(MultiplayerPeer::TransferMode p_mode) {
    if (p_mode == TRANSFER_MODE_UNRELIABLE_ORDERED) {
        WARN_PRINT_ONCE("EOSGMultiplayerPeer does not support unreliable ordered. Setting to reliable instead.");
        transfer_mode = TRANSFER_MODE_RELIABLE;
        return;
    }
    transfer_mode = p_mode;
}

MultiplayerPeer::TransferMode EOSGMultiplayerPeer::_get_transfer_mode() const {
    return transfer_mode;
}

void EOSGMultiplayerPeer::_set_target_peer(int32_t p_peer) {
    target_peer = p_peer;
}

int32_t EOSGMultiplayerPeer::_get_packet_peer() const {
    return socket.get_packet_peer();
}

bool EOSGMultiplayerPeer::_is_server() const {
    return active_mode == MODE_SERVER;
}

void EOSGMultiplayerPeer::_poll() {
    ERR_FAIL_COND_MSG(!_is_active(), "The multiplayer instance isn't currently active.");
    if (!polling && !EOSGPacketPeerMediator::get_singleton()->next_packet_is_peer_id_packet(socket.get_name()))
        return;
    if (EOSGPacketPeerMediator::get_singleton()->get_packet_count_for_socket(socket.get_name()) == 0)
        return;

    List<PacketData> packets;
    PacketData next_packet;
    if (!polling) {
        while (EOSGPacketPeerMediator::get_singleton()->next_packet_is_peer_id_packet(socket.get_name())) {
            EOSGPacketPeerMediator::get_singleton()->poll_next_packet(socket.get_name(), &next_packet);
            packets.push_back(next_packet);
        }
    } else {
        while (EOSGPacketPeerMediator::get_singleton()->poll_next_packet(socket.get_name(), &next_packet)) {
            packets.push_back(next_packet);
        }
    }

    for (PacketData &packet_data : packets) {
        if (packet_data.size() < PACKET_HEADER_SIZE) {
            continue;
        }
        PackedByteArray *data_ptr = packet_data.get_data();
        Event event = static_cast<Event>(data_ptr->ptrw()[INDEX_EVENT_TYPE]);
        switch (event) {
            case Event::EVENT_STORE_PACKET: {
                uint32_t peer_id = *reinterpret_cast<uint32_t *>(data_ptr->ptrw() + INDEX_PEER_ID);
                if (!peers.has(peer_id) || get_peer_id(packet_data.get_sender()) != static_cast<int>(peer_id)) {
                    continue;
                }

                EOS_EPacketReliability reliability = static_cast<EOS_EPacketReliability>(data_ptr->ptrw()[INDEX_TRANSFER_MODE]);

                EOSGPacket packet;
                packet.store_payload(data_ptr->ptrw() + INDEX_PAYLOAD_DATA, packet_data.size() - EOSGPacket::PACKET_HEADER_SIZE);
                packet.set_event(event);
                packet.set_sender(peer_id);
                packet.set_reliability(reliability);
                packet.set_channel(packet_data.get_channel());

                socket.push_packet(packet);
                break;
            }
            case Event::EVENT_FRAGMENT: {
                uint32_t peer_id = *reinterpret_cast<uint32_t *>(data_ptr->ptrw() + INDEX_PEER_ID);
                if (!peers.has(peer_id) || get_peer_id(packet_data.get_sender()) != static_cast<int>(peer_id)) {
                    continue;
                }
                _receive_fragment(data_ptr->ptr(), packet_data.size(), peer_id, static_cast<uint8_t>(packet_data.get_channel()));
                break;
            }
            case Event::EVENT_RECIEVE_PEER_ID: {
                ERR_CONTINUE_MSG(active_mode == MODE_CLIENT && connection_status == CONNECTION_CONNECTED, "Client has recieved a EVENT_RECIEVE_PEER_ID packet when already connected. This shouldn't have happened!");

                uint32_t peer_id = *reinterpret_cast<uint32_t *>(data_ptr->ptrw() + INDEX_PEER_ID);
                EOS_ProductUserId remote_user = eosg_string_to_product_user_id(packet_data.get_sender().utf8().get_data());
                if (peer_id > static_cast<uint32_t>(INT32_MAX)) {
                    _disconnect_remote_user(remote_user);
                    break;
                }
                if (active_mode == MODE_CLIENT && peer_id != 1) {
                    _close();
                    ERR_FAIL_MSG("Failed to connect. Instance is not a server.");
                }

                if (peer_id < 1 || peers.has(peer_id) || unique_id == peer_id) {
                    _disconnect_remote_user(remote_user);
                    break;
                }

                if (has_user_id(packet_data.get_sender())) {
                    int old_id = get_peer_id(packet_data.get_sender());
                    _clear_fragments_from_peer(old_id);
                    peers.erase(old_id);
                    emit_signal("peer_disconnected", old_id);
                }

                peers.insert(peer_id, remote_user);
                if (active_mode == MODE_CLIENT) {
                    connection_status = CONNECTION_CONNECTED;
                }

                emit_signal("peer_connected", peer_id);
                break;
            }
            case Event::EVENT_MESH_CONNECTION_REQUEST:
                break;
        }
    }
}

void EOSGMultiplayerPeer::_close() {
    if (!_is_active()) {
        return;
    }

    polling = false;
    EOSGPacketPeerMediator *mediator = EOSGPacketPeerMediator::get_singleton();
    if (mediator != nullptr && mediator->unregister_peer(this)) {
        socket.close();
    } else {
        socket.clear_packet_queue();
    }
    peers.clear();
    incoming_fragments.clear();
    active_mode = MODE_NONE;
    connection_status = CONNECTION_DISCONNECTED;
    pending_connection_requests.clear();
    unique_id = 0;
    set_refuse_new_connections(false);
}

void EOSGMultiplayerPeer::_disconnect_peer(int32_t p_peer, bool p_force) {
    ERR_FAIL_COND(!_is_active() || !peers.has(p_peer));
    ERR_FAIL_NULL_MSG(s_local_user_id, "Cannot close connection. Local user id is not set");

    EOS_ProductUserId user_id = peers.get(p_peer);
    if (p_force) {
        _clear_peer_packet_queue(p_peer);
        peers.erase(p_peer);
    }
    _disconnect_remote_user(user_id);
}

int32_t EOSGMultiplayerPeer::_get_unique_id() const {
    return unique_id;
}

void EOSGMultiplayerPeer::_set_refuse_new_connections(bool p_enable) {
    refusing_connections = p_enable;
}

bool EOSGMultiplayerPeer::_is_refusing_new_connections() const {
    return refusing_connections;
}

bool EOSGMultiplayerPeer::_is_server_relay_supported() const {
    return active_mode == MODE_SERVER || active_mode == MODE_CLIENT;
}

MultiplayerPeer::ConnectionStatus EOSGMultiplayerPeer::_get_connection_status() const {
    return connection_status;
}

void EOSGMultiplayerPeer::set_local_user_id(const String &p_local_user_id) {
    if (p_local_user_id.is_empty()) {
        s_local_user_id = nullptr;
        return;
    }
    CharString local_user_id = p_local_user_id.utf8();
    s_local_user_id = eosg_string_to_product_user_id(local_user_id.get_data());
}

/****************************************
 * get_local_user_id
 * Description: Returns the currently set local user id. Returns an empty string if it was not set.
 ****************************************/
String EOSGMultiplayerPeer::get_local_user_id() {
    if (s_local_user_id == nullptr)
        return "";
    String local_user_id = eosg_product_user_id_to_string(s_local_user_id);
    return local_user_id;
}

Error EOSGMultiplayerPeer::_broadcast(const EOSGPacket &packet, int exclude) {
    ERR_FAIL_COND_V_MSG(packet.packet_size() > EOS_P2P_MAX_PACKET_SIZE, ERR_OUT_OF_MEMORY, "Failed to send packet. Packet exceeds max size limits.");

    EOS_P2P_SendPacketOptions options;
    options.ApiVersion = EOS_P2P_SENDPACKET_API_LATEST;
    options.LocalUserId = s_local_user_id;
    options.Channel = packet.get_channel();
    options.DataLengthBytes = packet.packet_size();
    options.Data = packet.get_packet();
    options.bAllowDelayedDelivery = allow_delayed_delivery;
    options.Reliability = packet.get_reliability();
    options.bDisableAutoAcceptConnection = EOS_FALSE;
    options.SocketId = socket.get_id();

    Error ret = OK;
    for (KeyValue<uint32_t, EOS_ProductUserId> &E : peers) {
        if (E.key == exclude) {
            continue;
        }

        options.RemoteUserId = E.value;
        EOS_EResult result = _p2p() ? EOS_P2P_SendPacket(_p2p(), &options) : EOS_EResult::EOS_InvalidState;

        if (result == EOS_EResult::EOS_InvalidParameters) {
            ERR_PRINT(vformat("Failed to send packet to peer %d! Invalid parameters.", E.key));
            ret = ERR_INVALID_PARAMETER;
        } else if (result == EOS_EResult::EOS_LimitExceeded) {
            ERR_PRINT(vformat("Failed to send packet to peer %d! Packet is either too large or outgoing packet queue is full.", E.key));
            ret = FAILED;
        } else if (result == EOS_EResult::EOS_NoConnection) {
            ERR_PRINT(vformat("Failed to send packet to peer %d! No connection.", E.key));
            ret = ERR_CANT_CONNECT;
        }
    }

    return ret;
}

Error EOSGMultiplayerPeer::_send_to(const EOS_ProductUserId &remote_peer, const EOSGPacket &packet) {
    ERR_FAIL_COND_V_MSG(packet.packet_size() > EOS_P2P_MAX_PACKET_SIZE, ERR_OUT_OF_MEMORY, "Failed to send packet. Packet exceeds max size limits.");

    EOS_P2P_SendPacketOptions options;
    options.ApiVersion = EOS_P2P_SENDPACKET_API_LATEST;
    options.LocalUserId = s_local_user_id;
    options.RemoteUserId = remote_peer;
    options.SocketId = socket.get_id();
    options.Channel = packet.get_channel();
    options.DataLengthBytes = packet.packet_size();
    options.Data = packet.get_packet();
    options.bAllowDelayedDelivery = allow_delayed_delivery;
    options.Reliability = packet.get_reliability();
    options.bDisableAutoAcceptConnection = EOS_FALSE;

    EOS_EResult result = _p2p() ? EOS_P2P_SendPacket(_p2p(), &options) : EOS_EResult::EOS_InvalidState;

    ERR_FAIL_COND_V_MSG(result == EOS_EResult::EOS_InvalidParameters, ERR_INVALID_PARAMETER, "Failed to send packet! Invalid parameters.");
    ERR_FAIL_COND_V_MSG(result == EOS_EResult::EOS_LimitExceeded, FAILED, "Failed to send packet! Packet is either too large or outgoing packet queue is full.");
    ERR_FAIL_COND_V_MSG(result == EOS_EResult::EOS_NoConnection, ERR_CANT_CONNECT, "Failed to send packet! No connection.");

    return OK;
}

bool EOSGMultiplayerPeer::_find_connection_request(const String &remote_user, EOS_ProductUserId &out_request) {
    for (const EOS_ProductUserId &remote_user_id : pending_connection_requests) {
        String remote_user_id_str = eosg_product_user_id_to_string(remote_user_id);
        if (remote_user == remote_user_id_str) {
            out_request = remote_user_id;
            return true;
        }
    }
    return false;
}

EOS_EPacketReliability EOSGMultiplayerPeer::_convert_transfer_mode_to_eos_reliability(TransferMode mode) const {
    switch (mode) {
        case TRANSFER_MODE_UNRELIABLE:
            return EOS_EPacketReliability::EOS_PR_UnreliableUnordered;
        case TRANSFER_MODE_UNRELIABLE_ORDERED:
            return EOS_EPacketReliability::EOS_PR_ReliableOrdered;
        case TRANSFER_MODE_RELIABLE:
            return EOS_EPacketReliability::EOS_PR_ReliableOrdered;
        default:
            return EOS_EPacketReliability::EOS_PR_UnreliableUnordered;
    }
}

MultiplayerPeer::TransferMode EOSGMultiplayerPeer::_convert_eos_reliability_to_transfer_mode(EOS_EPacketReliability reliability) const {
    switch (reliability) {
        case EOS_EPacketReliability::EOS_PR_UnreliableUnordered:
            return TRANSFER_MODE_UNRELIABLE;
        case EOS_EPacketReliability::EOS_PR_ReliableOrdered:
            return TRANSFER_MODE_RELIABLE;
        default:
            return TRANSFER_MODE_UNRELIABLE;
    }
}

void EOSGMultiplayerPeer::_disconnect_remote_user(const EOS_ProductUserId &remote_user) {
    EOS_P2P_CloseConnectionOptions options;
    options.ApiVersion = EOS_P2P_CLOSECONNECTION_API_LATEST;
    options.LocalUserId = s_local_user_id;
    options.RemoteUserId = remote_user;
    options.SocketId = socket.get_id();
    EOS_EResult result = _p2p() ? EOS_P2P_CloseConnection(_p2p(), &options) : EOS_EResult::EOS_InvalidState;

    ERR_FAIL_COND_MSG(result == EOS_EResult::EOS_InvalidParameters, "Failed to close peer connection. Invalid parameters.");
}

void EOSGMultiplayerPeer::peer_connection_established_callback(const EOS_P2P_OnPeerConnectionEstablishedInfo *data) {
    if (data->ConnectionType == EOS_EConnectionEstablishedType::EOS_CET_NewConnection &&
            active_mode != MODE_CLIENT) {
        EOSGPacket packet;
        packet.set_event(EVENT_RECIEVE_PEER_ID);
        packet.set_channel(CH_RELIABLE);
        packet.set_reliability(EOS_EPacketReliability::EOS_PR_ReliableUnordered);
        packet.set_sender(unique_id);
        packet.prepare();

        Error result = _send_to(data->RemoteUserId, packet);
    }

    String local_user_id_str = eosg_product_user_id_to_string(data->LocalUserId);
    String remote_user_id_str = eosg_product_user_id_to_string(data->RemoteUserId);
    int connection_type = static_cast<int>(data->ConnectionType);
    int network_type = static_cast<int>(data->NetworkType);

    Dictionary ret;
    ret["local_user_id"] = local_user_id_str;
    ret["remote_user_id"] = remote_user_id_str;
    ret["socket"] = data->SocketId->SocketName;
    ret["connection_type"] = connection_type;
    ret["network_type"] = network_type;
    emit_signal("peer_connection_established", ret);
}

void EOSGMultiplayerPeer::remote_connection_closed_callback(const EOS_P2P_OnRemoteConnectionClosedInfo *data) {
    String local_user_id_str = eosg_product_user_id_to_string(data->LocalUserId);
    String remote_user_id_str = eosg_product_user_id_to_string(data->RemoteUserId);
    int reason = static_cast<int>(data->Reason);

    EOS_ProductUserId remote_user_id;
    if (_find_connection_request(remote_user_id_str, remote_user_id)) {
        pending_connection_requests.erase(remote_user_id);
    }

    int peer_id = get_peer_id(remote_user_id_str);
    if (peer_id != 0) {
        _clear_peer_packet_queue(peer_id);
        peers.erase(peer_id);
        emit_signal("peer_disconnected", peer_id);
    }

    if (active_mode == MODE_CLIENT && data->Reason != EOS_EConnectionClosedReason::EOS_CCR_ClosedByLocalUser) {
        _close();
    }

    Dictionary ret;
    ret["local_user_id"] = local_user_id_str;
    ret["remote_user_id"] = remote_user_id_str;
    ret["socket"] = data->SocketId->SocketName;
    ret["reason"] = reason;
    emit_signal("peer_connection_closed", ret);
}

void EOSGMultiplayerPeer::peer_connection_interrupted_callback(const EOS_P2P_OnPeerConnectionInterruptedInfo *data) {
    String local_user_id_str = eosg_product_user_id_to_string(data->LocalUserId);
    String remote_user_id_str = eosg_product_user_id_to_string(data->RemoteUserId);
    Dictionary ret;
    ret["local_user_id"] = local_user_id_str;
    ret["remote_user_id"] = remote_user_id_str;
    ret["socket"] = data->SocketId->SocketName;
    emit_signal("peer_connection_interrupted", ret);
}

void EOSGMultiplayerPeer::connection_request_callback(const ConnectionRequestData &data) {
    if (active_mode == MODE_CLIENT || is_refusing_new_connections())
        return;

    EOS_ProductUserId remote_user_id = eosg_string_to_product_user_id(data.remote_user_id.utf8().get_data());

    pending_connection_requests.push_back(remote_user_id);

    Dictionary ret;
    ret["local_user_id"] = data.local_user_id;
    ret["remote_user_id"] = data.remote_user_id;
    ret["socket"] = String(data.socket_name);
    emit_signal("incoming_connection_request", ret);

    if (!is_auto_accepting_connection_requests())
        return;

    accept_connection_request(data.remote_user_id);
}

EOSGMultiplayerPeer::~EOSGMultiplayerPeer() {
    _close();
    EOSGPacketPeerMediator *mediator = EOSGPacketPeerMediator::get_singleton();
    if (mediator != nullptr) {
        mediator->unregister_peer(this);
    }
}

void EOSGMultiplayerPeer::EOSGPacket::prepare() {
    if (packet == nullptr) {
        _alloc_packet();
    }

    packet->ptrw()[INDEX_EVENT_TYPE] = static_cast<uint8_t>(event);
    packet->ptrw()[INDEX_TRANSFER_MODE] = static_cast<uint8_t>(reliability);
    memcpy(packet->ptrw() + INDEX_PEER_ID, &from, sizeof(int));
}

Error EOSGMultiplayerPeer::EOSGPacket::store_payload(const uint8_t *payload_data, const uint32_t payload_size_bytes) {
    if (payload_size_bytes > static_cast<uint32_t>(INT32_MAX - PACKET_HEADER_SIZE)) {
        return ERR_INVALID_PARAMETER;
    }
    const int32_t total_size_bytes = static_cast<int32_t>(payload_size_bytes) + PACKET_HEADER_SIZE;
    if (packet == nullptr) {
        _alloc_packet(total_size_bytes);
    }
    if (packet->size() != total_size_bytes) {
        size_bytes = total_size_bytes;
        packet->resize(size_bytes);
    }
    if (payload_size_bytes > 0) {
        memcpy(packet->ptrw() + INDEX_PAYLOAD_DATA, payload_data, payload_size_bytes);
    }
    return OK;
}

void EOSGMultiplayerPeer::EOSGSocket::close() {
    clear_packet_queue();

    EOS_P2P_CloseConnectionsOptions options;
    options.ApiVersion = EOS_P2P_CLOSECONNECTIONS_API_LATEST;
    options.LocalUserId = s_local_user_id;
    options.SocketId = &socket;
    if (_p2p() != nullptr) {
        EOS_P2P_CloseConnections(_p2p(), &options);
    }
}

void EOSGMultiplayerPeer::EOSGSocket::clear_packets_from_peer(int p_peer) {
    List<List<EOSGPacket>::Element *> del;
    for (List<EOSGPacket>::Element *e = incoming_packets.front(); e != nullptr; e = e->next()) {
        if (e->get().get_sender() != p_peer)
            continue;
        del.push_back(e);
    }
    for (List<EOSGPacket>::Element *e : del) {
        e->erase();
    }
}

bool EOSGMultiplayerPeer::EOSGSocket::_socket_id_is_valid(const String &socket_id) {
    if (socket_id.is_empty())
        return false;

    if (socket_id.length() >= EOS_P2P_SOCKETID_SOCKETNAME_SIZE) {
        return false;
    }

    for (int i = 0; i < socket_id.length(); i++) {
        if (!is_ascii_alphanumeric_char(socket_id[i])) {
            return false;
        }
    }
    return true;
}
