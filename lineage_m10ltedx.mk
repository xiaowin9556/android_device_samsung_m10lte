#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# SM-M105G, except the Russian one, and, not verified, SM-M105Y

$(call inherit-product, device/samsung/m10lte/lineage_common.mk)

# RIL, GNSS and sensors of the stock firmware M105GDXSACWA1
$(call inherit-product, vendor/samsung/m10lte/m10ltedx/m10ltedx-vendor.mk)

# Device identifier. This must come after all inclusions.
PRODUCT_NAME := lineage_m10ltedx
PRODUCT_DEVICE := m10lte
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-M105G
PRODUCT_MANUFACTURER := samsung

# Bootloader versions this build is for. releasetools.py makes the installer
# refuse the others.
PRODUCT_VENDOR_PROPERTIES += \
    ro.vendor.m10lte.bootloaders=M105GD,M105Y

# init_m10lte.cpp replaces these values at boot if the bootloader is the one of
# another model
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="m10ltedx-user 10 QP1A.190711.020 M105GDXSACWA1 release-keys" \
    BuildFingerprint=samsung/m10ltedx/m10lte:10/QP1A.190711.020/M105GDXSACWA1:user/release-keys \
    DeviceProduct=m10ltedx
