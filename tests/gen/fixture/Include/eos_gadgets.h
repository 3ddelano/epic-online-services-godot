#pragma once
#include "eos_base.h"

#define EOS_GADGETS_VENDOR "Gadget Works"
#define EOS_GADGETS_MAJOR 3
#define EOS_GADGETS_BANNER EOS_GADGETS_VENDOR " gadgets"

#define EOS_GF_NO_SOUND 0x00001
#define EOS_GF_LOW_POWER_USB 0x00002
#define EOS_GF_WIFI_ONLY 0x004

EOS_ENUM(EOS_EGadgetLevel,
        EOS_GL_Off = 0,
        EOS_GL_Loud = 100);

EOS_DECLARE_FUNC(EOS_EResult)
EOS_Gadgets_SetLevel(EOS_EGadgetLevel Level);

EOS_DECLARE_FUNC(const char *)
EOS_Gadgets_GetVendor(void);
