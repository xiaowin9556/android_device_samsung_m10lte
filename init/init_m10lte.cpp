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

struct Variant {
    const char* bootloader;  // prefix of ro.bootloader
    const char* model;
    const char* name;         // empty: unknown, keep the value of the build
    const char* incremental;  // stock build used for the fingerprint
};

/*
 * Values of the latest stock firmware of each model. The first match wins.
 * No SM-M105Y firmware could be examined, so only its model is set.
 */
static const Variant kVariants[] = {
    {"M105F", "SM-M105F", "m10ltedd", "M105FDDS5CWA1"},
    {"M105GP", "SM-M105G", "m10lteser", "M105GPUSACVJ1"},
    {"M105G", "SM-M105G", "m10ltedx", "M105GDXSACWA1"},
    {"M105M", "SM-M105M", "m10lteub", "M105MUBSACWB1"},
    {"M105Y", "SM-M105Y", "", ""},
};

static void product_override(const std::string& prop, const std::string& value)
{
    property_override("ro.product." + prop, value);
    for (const char* part : {"odm", "product", "system", "system_ext", "vendor"}) {
        property_override(std::string("ro.product.") + part + "." + prop, value);
    }
}

static void set_variant(const Variant& variant)
{
    const std::string name = variant.name;
    const std::string incremental = variant.incremental;

    product_override("model", variant.model);
    if (name.empty()) {
        LOG(WARNING) << variant.model << " is supported by assumption only";
        return;
    }
    product_override("name", name);

    const std::string release = "10 QP1A.190711.020 " + incremental;
    property_override("ro.build.description", name + "-user " + release + " release-keys");

    const std::string fingerprint =
            "samsung/" + name + "/m10lte:10/QP1A.190711.020/" + incremental + ":user/release-keys";
    property_override("ro.build.fingerprint", fingerprint);
    for (const char* part : {"bootimage", "odm", "product", "system", "system_ext", "vendor"}) {
        property_override(std::string("ro.") + part + ".build.fingerprint", fingerprint);
    }
}

/*
 * Dual SIM, like the /DS models. This cannot be probed here: the M10 kernel is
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

    bool found = false;
    for (const Variant& variant : kVariants) {
        if (bootloader.find(variant.bootloader) == 0) {
            set_variant(variant);
            found = true;
            break;
        }
    }
    if (!found) {
        LOG(ERROR) << "Bootloader " << bootloader << " is not from a known Galaxy M10";
    }

    /*
     * The SM-M105F has no grip sensor and has its own sensors HAL. If the blob
     * is not in the vendor image, libhardware falls back to the default one.
     */
    if (bootloader.find("M105F") == 0) {
        property_override("ro.hardware.sensors", "m10ltedd");
    }

    init_dsds();
}
