#pragma once

#include <string>
#include <cstring>
#include <cstdint>
#include <climits>
#include <memory>

#ifdef GDEXTENSION
#include "godot_cpp/classes/engine.hpp"
#include "godot_cpp/classes/multiplayer_peer_extension.hpp"
#include "godot_cpp/classes/object.hpp"
#include "godot_cpp/classes/os.hpp"
#include "godot_cpp/classes/project_settings.hpp"
#include "godot_cpp/classes/ref_counted.hpp"
#include "godot_cpp/classes/rendering_server.hpp"
#include "godot_cpp/classes/scene_tree.hpp"
#include "godot_cpp/classes/window.hpp"
#include "godot_cpp/core/binder_common.hpp"
#include "godot_cpp/core/class_db.hpp"
#include "godot_cpp/core/error_macros.hpp"
#include "godot_cpp/core/memory.hpp"
#include "godot_cpp/godot.hpp"
#include "godot_cpp/templates/hash_map.hpp"
#include "godot_cpp/templates/local_vector.hpp"
#include "godot_cpp/templates/vector.hpp"
#include "godot_cpp/variant/char_string.hpp"
#include "godot_cpp/variant/char_utils.hpp"
#include "godot_cpp/variant/dictionary.hpp"
#include "godot_cpp/variant/packed_byte_array.hpp"
#include "godot_cpp/variant/packed_int32_array.hpp"
#include "godot_cpp/variant/utility_functions.hpp"
#include "godot_cpp/variant/callable_method_pointer.hpp"

using namespace godot;

#else
#include "core/config/engine.h"
#include "core/config/project_settings.h"
#include "core/error/error_macros.h"
#include "core/object/class_db.h"
#include "core/object/object.h"
#include "core/object/ref_counted.h"
#include "core/os/memory.h"
#include "core/os/os.h"
#include "core/string/ustring.h"
#include "core/string/char_utils.h"
#include "core/templates/hash_map.h"
#include "core/templates/local_vector.h"
#include "core/templates/vector.h"
#include "core/object/callable_mp.h"
#include "core/variant/dictionary.h"
#include "core/variant/variant.h"
#include "modules/register_module_types.h"
#include "scene/main/multiplayer_peer.h"
#include "scene/main/window.h"
#include "scene/main/scene_tree.h"
#include "servers/rendering/rendering_server.h"
#endif
