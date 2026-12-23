TARGET_USES_KERNEL_PLATFORM := true

KERNEL_PREBUILT_DIR := device/motorola/hiphi-kernel

include device/qcom/common/dlkm/kernel-platform.mk

PRODUCT_PACKAGES += \
    vendor_bt_firmware_mountpoint \
    vendor_dsp_mountpoint \
    vendor_firmware_mnt_mountpoint \
    vendor_fsg_mountpoint \
    vendor_super_fsg_mountpoint \
    vendor_super_modem_mountpoint

PRODUCT_USE_DYNAMIC_PARTITIONS := true

PRODUCT_ENABLE_UFFD_GC := true

$(call soong_config_set,ufsbsg,ufsframework,bsg)
