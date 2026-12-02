#include "ieos.h"

EOS_EResult IEOS::_p2p_send_packet(const EOS_P2P_SendPacketOptions *options) {
    if (s_p2pInterface == nullptr)
        return EOS_EResult::EOS_InvalidParameters;
    EOS_EResult result = EOS_P2P_SendPacket(s_p2pInterface, options);
    return result;
}

EOS_EResult IEOS::_p2p_receive_packet(const EOS_P2P_ReceivePacketOptions *options, void *out_packet_data, uint32_t *out_packet_size,
        uint8_t *out_channel, EOS_ProductUserId *out_remote_user, EOS_P2P_SocketId *out_socket) {
    if (s_p2pInterface == nullptr)
        return EOS_EResult::EOS_InvalidParameters;
    EOS_EResult result = EOS_P2P_ReceivePacket(s_p2pInterface, options, out_remote_user, out_socket,
            out_channel, out_packet_data, out_packet_size);
    return result;
}

EOS_EResult IEOS::_p2p_accept_connection(const EOS_P2P_AcceptConnectionOptions *options) {
    if (s_p2pInterface == nullptr)
        return EOS_EResult::EOS_InvalidParameters;
    EOS_EResult result = EOS_P2P_AcceptConnection(s_p2pInterface, options);
    return result;
}

EOS_EResult IEOS::_p2p_close_connection(const EOS_P2P_CloseConnectionOptions *options) {
    if (s_p2pInterface == nullptr)
        return EOS_EResult::EOS_InvalidParameters;
    EOS_EResult result = EOS_P2P_CloseConnection(s_p2pInterface, options);
    return result;
}

EOS_EResult IEOS::_p2p_close_all_connections(const EOS_P2P_CloseConnectionsOptions *options) {
    if (s_p2pInterface == nullptr)
        return EOS_EResult::EOS_InvalidParameters;
    EOS_EResult result = EOS_P2P_CloseConnections(s_p2pInterface, options);
    return result;
}

EOS_EResult IEOS::_p2p_get_next_packet_size(const EOS_P2P_GetNextReceivedPacketSizeOptions *options, uint32_t *out_size) {
    if (s_p2pInterface == nullptr)
        return EOS_EResult::EOS_InvalidParameters;
    EOS_EResult result = EOS_P2P_GetNextReceivedPacketSize(s_p2pInterface, options, out_size);
    return result;
}

EOS_EResult IEOS::_p2p_clear_packet_queue(const EOS_P2P_ClearPacketQueueOptions *options) {
    if (s_p2pInterface == nullptr)
        return EOS_EResult::EOS_InvalidParameters;
    EOS_EResult result = EOS_P2P_ClearPacketQueue(s_p2pInterface, options);
    return result;
}

EOS_NotificationId IEOS::_p2p_add_notify_peer_connection_established(const EOS_P2P_AddNotifyPeerConnectionEstablishedOptions *options,
        EOS_P2P_OnPeerConnectionEstablishedCallback callback) {
    if (s_p2pInterface == nullptr)
        return EOS_INVALID_NOTIFICATIONID;
    EOS_NotificationId callback_id = EOS_P2P_AddNotifyPeerConnectionEstablished(s_p2pInterface, options, nullptr, callback);
    return callback_id;
}

EOS_NotificationId IEOS::_p2p_add_notify_peer_connection_closed(const EOS_P2P_AddNotifyPeerConnectionClosedOptions *options,
        EOS_P2P_OnRemoteConnectionClosedCallback callback) {
    if (s_p2pInterface == nullptr)
        return EOS_INVALID_NOTIFICATIONID;
    EOS_NotificationId callback_id = EOS_P2P_AddNotifyPeerConnectionClosed(s_p2pInterface, options, nullptr, callback);
    return callback_id;
}

EOS_NotificationId IEOS::_p2p_add_notify_peer_connection_request(const EOS_P2P_AddNotifyPeerConnectionRequestOptions *options,
        EOS_P2P_OnIncomingConnectionRequestCallback callback) {
    if (s_p2pInterface == nullptr)
        return EOS_INVALID_NOTIFICATIONID;
    EOS_NotificationId callback_id = EOS_P2P_AddNotifyPeerConnectionRequest(s_p2pInterface, options, nullptr, callback);
    return callback_id;
}

EOS_NotificationId IEOS::_p2p_add_notify_peer_connection_interrupted(const EOS_P2P_AddNotifyPeerConnectionInterruptedOptions *options,
        EOS_P2P_OnPeerConnectionInterruptedCallback callback) {
    if (s_p2pInterface == nullptr)
        return EOS_INVALID_NOTIFICATIONID;
    EOS_NotificationId callback_id = EOS_P2P_AddNotifyPeerConnectionInterrupted(s_p2pInterface, options, nullptr, callback);
    return callback_id;
}

void IEOS::_p2p_remove_notify_peer_connection_established(EOS_NotificationId callback_id) {
    if (s_p2pInterface == nullptr)
        return;
    EOS_P2P_RemoveNotifyPeerConnectionEstablished(s_p2pInterface, callback_id);
}

void IEOS::_p2p_remove_notify_peer_connection_interrupted(EOS_NotificationId callback_id) {
    if (s_p2pInterface == nullptr)
        return;
    EOS_P2P_RemoveNotifyPeerConnectionInterrupted(s_p2pInterface, callback_id);
}

void IEOS::_p2p_remove_notify_peer_connection_closed(EOS_NotificationId callback_id) {
    if (s_p2pInterface == nullptr)
        return;
    EOS_P2P_RemoveNotifyPeerConnectionClosed(s_p2pInterface, callback_id);
}

void IEOS::_p2p_remove_notify_peer_connection_request(EOS_NotificationId callback_id) {
    if (s_p2pInterface == nullptr)
        return;
    EOS_P2P_RemoveNotifyPeerConnectionRequest(s_p2pInterface, callback_id);
}