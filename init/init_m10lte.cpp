/*
   Copyright (c) 2019-2026, The LineageOS Project

   Redistribution and use in source and binary forms, with or without
   modification, are permitted provided that the following conditions are
   met:
    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above
      copyright notice, this list of conditions and the following
      disclaimer in the documentation and/or other materials provided
      with the distribution.
    * Neither the name of The Linux Foundation nor the names of its
      contributors may be used to endorse or promote products derived
      from this software without specific prior written permission.

   THIS SOFTWARE IS PROVIDED "AS IS" AND ANY EXPRESS OR IMPLIED
   WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
   MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT
   ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS
   BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
   CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
   SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR
   BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
   WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE
   OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN
   IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

#include <stdlib.h>
#include <string>

#define _REALLY_INCLUDE_SYS__SYSTEM_PROPERTIES_H_
#include <sys/_system_properties.h>
#include <android-base/logging.h>
#include <android-base/properties.h>

#include "vendor_init.h"

using ::android::base::GetProperty;
using ::android::base::SetProperty;

static void property_override(const std::string& name, const std::string& value)
{
    prop_info* pi = (prop_info*) __system_property_find(name.c_str());
    if (pi != nullptr) {
        __system_property_update(pi, value.c_str(), value.size());
    } else if (__system_property_add(name.c_str(), name.size(), value.c_str(), value.size()) < 0) {
        LOG(ERROR) << "Failed to add property " << name << "=" << value;
    }
}

/*
 * Dual SIM, like the SM-M105M/DS. This cannot be probed here: the M10 kernel is
 * built without CONFIG_GPIO_DS_DETECT, so there is no /proc/simslot_count, and
 * /efs/factory.prop is not mounted yet.
 */
static void init_dsds()
{
    property_override("ro.multisim.simslotcount", "2");
    property_override("ro.vendor.multisim.simslotcount", "2");
    SetProperty("ro.vendor.multisim.set_audio_params", "true");
    SetProperty("persist.radio.multisim.config", "dsds");
}

void vendor_load_properties()
{
    const std::string bootloader = GetProperty("ro.bootloader", "");

    /*
     * Model, name and fingerprint are those of the SM-M105M and come from
     * lineage_m10lte.mk. Other M10 variants are not supported by this tree.
     */
    if (bootloader.find("M105M") != 0) {
        LOG(ERROR) << "Bootloader " << bootloader << " is not from an SM-M105M";
    }

    init_dsds();
}
