#pragma once
#include <cstdint>

namespace godot {

uint64_t eosg_current_platform_generation();
bool eosg_is_current_platform(uint64_t p_generation);

}
