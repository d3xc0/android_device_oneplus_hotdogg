#
# Copyright (C) 2019 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
TARGET_SUPPORTS_OMX_SERVICE := false
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from hotdogg device
$(call inherit-product, device/oneplus/hotdogg/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Device identifier. This must come after all inclusions.
PRODUCT_NAME := lineage_hotdogg
PRODUCT_DEVICE := hotdogg
PRODUCT_MANUFACTURER := OnePlus
# Verified: ro.product.model=HD1925 in the McLaren firmware
PRODUCT_MODEL := HD1925
PRODUCT_BRAND := OnePlus

PRODUCT_GMS_CLIENTID_BASE := android-oneplus

# Values below are from the McLaren's own OxygenOS 12 firmware (my_manifest/build.prop, HD1925_11_F.04).
# BuildDesc is composed in AOSP's standard format from those values.
PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="OnePlus7TProNR-user 12 SKQ1.220303.001 Q.202302251721 release-keys" \
    BuildFingerprint=OnePlus/OnePlus7TProNR/OnePlus7TProNR:12/SKQ1.220303.001/Q.202302251721:user/release-keys \
    DeviceName=OnePlus7TProNR \
    DeviceProduct=OnePlus7TProNR \
    SystemDevice=OnePlus7TProNR \
    SystemName=OnePlus7TProNR
