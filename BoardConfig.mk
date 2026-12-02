#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/motorola/tundra

# Inherit from motorola sm7325-common
include device/motorola/sm7325-common/BoardConfigCommon.mk

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := tundra

# Fingerprint
TARGET_USES_FOD_ZPOS := true

# Display
TARGET_HAS_WIDE_COLOR_DISPLAY := true
TARGET_HAS_HDR_DISPLAY := true

# HIDL
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += $(DEVICE_PATH)/device_framework_matrix.xml

# Kernel
BOARD_KERNEL_CMDLINE += androidboot.hab.product=tundra
KERNEL_DEFCONFIG := vendor/tundra-qgki_defconfig
# Same toolchain as LineageOS, whose kernel boots here: clang r596125, full LLVM (no GNU binutils).
# AOSPA's default (r584948, LLVM + GNU cross compile) built a kernel that hangs on the boot logo.
KERNEL_CLANG_VERSION := r596125
KERNEL_FULL_LLVM := true

# Kernel Modules
# AOSPA kernelscripts stage modules in $(KERNEL_MODULES_OUT) and install nothing by
# themselves (default staging is system/lib/modules, which nobody loads). Stage them
# outside system like AOSPA lahaina and list them explicitly (Lineage's
# BOOT_KERNEL_MODULES is not used by AOSPA).
KERNEL_MODULES_INSTALL := dlkm
KERNEL_MODULES_OUT := $(OUT_DIR)/target/product/tundra/$(KERNEL_MODULES_INSTALL)/lib/modules

# vendor: every module the kernel builds (modules.vendor); rc files insmod some directly
BOARD_VENDOR_KERNEL_MODULES := $(addprefix $(KERNEL_MODULES_OUT)/,$(strip $(shell cat $(DEVICE_PATH)/modules.vendor)))
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/modules.load))
BOARD_VENDOR_KERNEL_MODULES_BLOCKLIST_FILE := $(DEVICE_PATH)/modules.blocklist

# vendor_boot ramdisk: first stage loads nothing (as LineageOS; "false" = empty modules.load);
# recovery (recovery-as-boot) loads modules.load.recovery from the same ramdisk
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat $(DEVICE_PATH)/modules.load.recovery))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(addprefix $(KERNEL_MODULES_OUT)/,$(BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := false

# Partitions
BOARD_MOT_DP_GROUP_SIZE := 8921284608 # ( BOARD_SUPER_PARTITION_SIZE - 4MB )
BOARD_SUPER_PARTITION_SIZE := 8925478912

# Properties
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/product.prop
TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/system_ext.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Recovery
TARGET_RECOVERY_UI_MARGIN_HEIGHT := 90

# Security
BOOT_SECURITY_PATCH := 2025-08-01
VENDOR_SECURITY_PATCH := $(BOOT_SECURITY_PATCH)

# Verified Boot
BOARD_AVB_ROLLBACK_INDEX := 30
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(BOARD_AVB_ROLLBACK_INDEX)

# inherit from the proprietary version
include vendor/motorola/tundra/BoardConfigVendor.mk
