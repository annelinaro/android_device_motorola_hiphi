DEVICE_PATH := device/motorola/hiphi

include device/motorola/sm8450-common/BoardConfigCommon.mk

TARGET_BOOTLOADER_BOARD_NAME := hiphi

TARGET_HAS_WIDE_COLOR_DISPLAY := true
TARGET_HAS_HDR_DISPLAY := true

BOARD_KERNEL_CMDLINE += androidboot.hab.product=hiphi

BOARD_MOT_DP_GROUP_SIZE := 9659482112
BOARD_SUPER_PARTITION_SIZE := 9663676416

TARGET_PRODUCT_PROP += $(DEVICE_PATH)/product.prop
TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/system_ext.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

TARGET_RECOVERY_UI_MARGIN_HEIGHT := 90

TARGET_POWERSHARE_NODE := /sys/class/power_supply/wireless/device/tx_mode
$(call soong_config_set_bool,motorola_hiphi,powershare_guard,true)

BOOT_SECURITY_PATCH := 2025-02-01
VENDOR_SECURITY_PATCH := $(BOOT_SECURITY_PATCH)

BOARD_AVB_ROLLBACK_INDEX := 25
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(BOARD_AVB_ROLLBACK_INDEX)

include vendor/motorola/hiphi/BoardConfigVendor.mk
