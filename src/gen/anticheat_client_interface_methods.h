    int anticheat_client_interface_begin_session(Ref<RefCounted> options);
    int anticheat_client_interface_end_session(Ref<RefCounted> options);
    Dictionary anticheat_client_interface_get_protect_message_output_length(Ref<RefCounted> options);
    int anticheat_client_interface_receive_message_from_peer(Ref<RefCounted> options);
    int anticheat_client_interface_receive_message_from_server(Ref<RefCounted> options);
    int anticheat_client_interface_register_peer(Ref<RefCounted> options);
    int anticheat_client_interface_reserved02(Ref<RefCounted> options);
    int anticheat_client_interface_unregister_peer(Ref<RefCounted> options);
