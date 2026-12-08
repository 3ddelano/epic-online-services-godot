#include "eosg_editor_help.h"

#include "godot_cpp/godot.hpp"

#include <string>

using namespace godot;

using EOSGEditorHelpLoadXml = void (*)(const char *p_data, GDExtensionInt p_size);

void eosg_load_editor_help() {
    const GDExtensionGodotVersion &version = internal::godot_version;
    if (version.major < 4 || (version.major == 4 && version.minor < 3)) {
        return;
    }
    EOSGEditorHelpLoadXml load_xml = reinterpret_cast<EOSGEditorHelpLoadXml>(internal::gdextension_interface_get_proc_address("editor_help_load_xml_from_utf8_chars_and_len"));
    if (load_xml == nullptr) {
        return;
    }
    std::string xml;
    for (const char *const *chunk = eosg_editor_help_xml; *chunk != nullptr; chunk++) {
        xml += *chunk;
    }
    load_xml(xml.data(), static_cast<GDExtensionInt>(xml.size()));
}
