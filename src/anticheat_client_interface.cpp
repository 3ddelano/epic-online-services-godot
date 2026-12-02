#include "ieos.h"
using namespace godot;

bool IEOS::anticheat_client_interface_is_available() {
    return s_antiCheatClientInterface != nullptr;
}
