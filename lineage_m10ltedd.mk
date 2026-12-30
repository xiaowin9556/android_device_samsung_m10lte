#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# SM-M105F. The kernel has its own device tree, without the grip sensor

$(call inherit-product, device/samsung/m10lte/lineage_common.mk)

# RIL, GNSS and sensors of the stock firmware M105FDDS5CWA1
$(call inherit-product, vendor/samsung/m10lte/m10ltedd/m10ltedd-vendor.mk)

# Device identifier. This must come after all inclusions.
PRODUCT_NAME := lineage_m10ltedd
PRODUCT_DEVICE := m10lte
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-M105F
PRODUCT_MANUFACTURER := samsung

# Bootloader versions this build is for. releasetools.py makes the installer
# refuse the others.
PRODUCT_VENDOR_PROPERTIES += \
    ro.vendor.m10lte.bootloaders=M105F

# init_m10lte.cpp replaces these values at boot if the bootloader is the one of
# another model
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="m10ltedd-user 10 QP1A.190711.020 M105FDDS5CWA1 release-keys" \
    BuildFingerprint=samsung/m10ltedd/m10lte:10/QP1A.190711.020/M105FDDS5CWA1:user/release-keys \
    DeviceProduct=m10ltedd
