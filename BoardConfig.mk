#
# Copyright (C) 2018-2019 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Include the common OEM chipset BoardConfig.
include device/oneplus/sm8150-common/BoardConfigCommon.mk

DEVICE_PATH := device/oneplus/hotdogg

# DTBO: the LineageOS kernel has no overlays for the McLaren (hotdogg: board-id <8 2>, project 19861).
# Use the stock OxygenOS 12 DTBO (HD1925_11_F.04), which contains them. Checked offline: all 5 hotdogg overlays apply
# cleanly onto base DTBs built from this kernel's 18821 directory (sm8150, sm8150-v2, sm8150p, sm8150p-v2).
# TODO(verify on first build): out/target/product/hotdogg/dtbo.img must be this prebuilt (about 5 MB, 15 overlays).
BOARD_KERNEL_SEPARATED_DTBO :=
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
# Without BOARD_KERNEL_SEPARATED_DTBO the build no longer passes DTC_EXT; the kernel bundled dtc cannot parse its overlays.
TARGET_KERNEL_ADDITIONAL_FLAGS += DTC_EXT=$(abspath out/host/linux-x86/bin/dtc)

# Kernel: the McLaren has an external SDX55M modem, which oplus.config disables
TARGET_KERNEL_CONFIG += vendor/hotdogg.config

# SELinux: one extra file_contexts line for the McLaren modem NV daemon (see sepolicy/vendor/file_contexts)
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# A/B
AB_OTA_PARTITIONS += \
    odm \
    product \
    recovery \
    system_ext \
    vbmeta_system \
    vendor_dlkm

# Display
TARGET_SCREEN_DENSITY := 560

# Partitions
# TODO(verify): sizes below are from hotdog (7T Pro). Check them against the McLaren (`ls -l /dev/block/bootdevice/by-name`,
# `lpdump` or `fastboot getvar all`) before flashing anything.
-include vendor/lineage/config/BoardConfigReservedSize.mk
BOARD_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE := 25165824
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 100663296
# TODO(verify): hotdog value; the McLaren has 256 GB storage. Only used for userdata.img generation, not for the OTA.
BOARD_USERDATAIMAGE_PARTITION_SIZE := 115601780736
BOARD_SUPER_PARTITION_SIZE := 15032385536
BOARD_SUPER_PARTITION_GROUPS := oneplus_dynamic_partitions
BOARD_ONEPLUS_DYNAMIC_PARTITIONS_PARTITION_LIST := odm product system system_ext vendor vendor_dlkm
BOARD_ONEPLUS_DYNAMIC_PARTITIONS_SIZE := 7511998464
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm

# Properties
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/product.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/init/fstab.qcom

# Verified Boot
BOARD_AVB_VBMETA_SYSTEM := system
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 1

# Include the proprietary files BoardConfig.
include vendor/oneplus/hotdogg/BoardConfigVendor.mk
