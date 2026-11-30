static Variant eosg_sessions_active_session_to_wrapper(EOS_HActiveSession p_active_session) {
    EOSG_EOS_HANDLE_TO_WRAPPER(p_active_session, EOSGActiveSession);
}

static Variant eosg_sessions_session_details_to_wrapper(EOS_HSessionDetails p_session_details) {
    EOSG_EOS_HANDLE_TO_WRAPPER(p_session_details, EOSGSessionDetails);
}

static Variant eosg_sessions_session_modification_to_wrapper(EOS_HSessionModification p_session_modification) {
    EOSG_EOS_HANDLE_TO_WRAPPER(p_session_modification, EOSGSessionModification);
}

static Variant eosg_sessions_session_search_to_wrapper(EOS_HSessionSearch p_session_search) {
    EOSG_EOS_HANDLE_TO_WRAPPER(p_session_search, EOSGSessionSearch);
}
