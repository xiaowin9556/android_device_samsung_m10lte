#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/samsung/m10lte

# Audio. Every HAL flag is read by universal7870-common (device and vendor).
TARGET_DEVICE_HAS_TFA_SEC_AUDIO_HAL := true
TARGET_DEVICE_HAS_TFA_SEC_AUDIO := true
TARGET_DEVICE_HAS_SEC_AUDIO_HAL := false
TARGET_DEVICE_HAS_OSS_AUDIO_HAL := false
TARGET_DEVICE_HAS_TFA_AMP := true
TARGET_DEVICE_TFA_MODEL := 9896

# RIL and GNSS: use the ones of the M10 (vendor/samsung/m10lte) and not the ones of
# universal7870-common, which come from the J7 Duo and the A6
TARGET_DEVICE_HAS_SEC_RIL := false
TARGET_DEVICE_HAS_SEC_GNSS := false

# Use the open source samsung_slsi HALs
TARGET_DEVICE_HAS_SAMSUNG_SLSI_EXYNOS7870 := false

PRODUCT_SOONG_NAMESPACES += \
    hardware/broadcom/libbt

# API level of the firmware the device was launched with
PRODUCT_SHIPPING_API_LEVEL := 27

# Display
TARGET_SCREEN_HEIGHT := 1520
TARGET_SCREEN_WIDTH := 720

PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi
PRODUCT_AAPT_PREBUILT_DPI := xhdpi hdpi

# Bluetooth
$(call soong_config_set,brcm_libbt,bdroid_buildcfg_include_dir,$(DEVICE_PATH)/bluetooth)
$(call soong_config_set,brcm_libbt,custom_bt_config,//$(DEVICE_PATH):vnd_m10lte.txt)

PRODUCT_PACKAGES += \
    android.hardware.bluetooth@1.0-impl \
    android.hardware.bluetooth@1.0.vendor \
    android.hardware.bluetooth@1.0-service \
    android.hardware.bluetooth.audio-impl \
    android.hardware.bluetooth.audio@2.0-impl \
    audio.bluetooth.default \
    libbt-vendor

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/bluetooth/bt_vendor.conf:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth/bt_vendor.conf

# Overlays
DEVICE_PACKAGE_OVERLAYS += \
    $(DEVICE_PATH)/overlay

# Permissions
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/permissions/m10lte-unavailable-features.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/m10lte-unavailable-features.xml

# Power
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/power/powerhint.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.json

# Ramdisk
PRODUCT_PACKAGES += \
    init.m10lte.radio.rc \
    mobicore.rc \
    wifi_device.rc

# Wi-Fi
PRODUCT_PACKAGES += \
    android.hardware.wifi-service \
    hostapd \
    libwifi-hal \
    libwpa_client \
    wificond \
    wpa_supplicant \
    wpa_supplicant.conf

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/wifi/p2p_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant_overlay.conf \
    $(DEVICE_PATH)/configs/wifi/wpa_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant_overlay.conf

# Properties
include $(DEVICE_PATH)/vendor_prop.mk

# Inherit from the common tree
$(call inherit-product, device/samsung/universal7870-common/device-common.mk)

# Inherit from the proprietary version
$(call inherit-product, vendor/samsung/m10lte/m10lte-vendor.mk)
