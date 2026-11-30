#pragma once

#ifdef GDEXTENSION
void initialize_eosg_module();
void uninitialize_eosg_module();
#else
#include "modules/register_module_types.h"

void initialize_eosg_module(ModuleInitializationLevel p_level);
void uninitialize_eosg_module(ModuleInitializationLevel p_level);
#endif