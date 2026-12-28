#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
# The M10 launched with Android 8.1 (ro.product.first_api_level=27).
$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_o_mr1.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from m10lte device
$(call inherit-product, device/samsung/m10lte/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Device identifier. This must come after all inclusions.
PRODUCT_NAME := lineage_m10lte
PRODUCT_DEVICE := m10lte
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-M105M
PRODUCT_MANUFACTURER := samsung

PRODUCT_GMS_CLIENTID_BASE := android-samsung

# Values of the stock SM-M105M firmware M105MUBSACWB1.
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="m10lteub-user 10 QP1A.190711.020 M105MUBSACWB1 release-keys" \
    BuildFingerprint=samsung/m10lteub/m10lte:10/QP1A.190711.020/M105MUBSACWB1:user/release-keys \
    DeviceProduct=m10lteub

TARGET_BOOT_ANIMATION_RES := 720
