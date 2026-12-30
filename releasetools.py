# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
"""Make the installer refuse the build of another Galaxy M10 model.

The device name is m10lte on every model, so TARGET_OTA_ASSERT_DEVICE is not
enough. The bootloader version starts with the model.
"""

PROP = "ro.vendor.m10lte.bootloaders="


def FullOTA_Assertions(info):
  build_prop = info.input_zip.read("VENDOR/build.prop").decode()
  values = [line[len(PROP):].strip() for line in build_prop.splitlines()
            if line.startswith(PROP)]
  if len(values) != 1 or not values[0]:
    raise ValueError("VENDOR/build.prop needs one %s line" % PROP)
  models = values[0].split(",")
  checks = " || ".join(
      'is_substring("%s", getprop("ro.bootloader"))' % model for model in models)
  info.script.AppendExtra(
      '(%s) || abort("E3004: This build is for bootloaders %s; this device has " '
      '+ getprop("ro.bootloader") + ".");' % (checks, " ".join(models)))
