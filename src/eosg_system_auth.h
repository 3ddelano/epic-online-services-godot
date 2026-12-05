#pragma once

#ifdef IOS_ENABLED
void *eosg_system_auth_credentials_options();
#else
inline void *eosg_system_auth_credentials_options() {
    return nullptr;
}
#endif
