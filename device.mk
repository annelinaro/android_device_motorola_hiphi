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

PRODUCT_PROPERTY_OVERRIDES += \
    debug.sf.enable_gl_backpressure=false \
    debug.sf.enable_hwc_vds=1 \
    debug.sf.high_fps_early_gl_phase_offset_ns=-4000000 \
    debug.sf.high_fps_late_sf_phase_offset_ns=-4000000 \
    persist.sys.sf.color_mode=0 \
    persist.vendor.audio.bcl.enabled=false \
    persist.vendor.audio.fluence.speaker=false \
    persist.vendor.audio.vbat.enabled=false \
    persist.vendor.audio.voicecall.speaker.stereo=false \
    vendor.audio.feature.concurrent_capture.enable=false \
    vendor.audio.feature.dynamic_ecns.enable=false \
    vendor.audio.feature.spkr_prot.enable=false \
    vendor.audio.feature.vbat.enable=false \
    vendor.audio.use.sw.alac.decoder=false \
    vendor.audio.use.sw.ape.decoder=false \
    vendor.display.disable_hw_recovery_dump=1 \
    vendor.display.enable_async_powermode=1 \
    log.tag.PAL=V \
    log.tag.PLUGIN=V \
    log.tag.agm_client_wrapper=V \
    vendor.usb.use_gadget_hal=1

$(call soong_config_set_bool,rmnetctl,old_rmnet_data,true)

$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

TARGET_BOARD_PLATFORM := taro

PRODUCT_SOONG_NAMESPACES += device/qcom/common/vendor/telephony

TARGET_COMMON_QTI_COMPONENTS += \
    audio \
    av \
    bt \
    display \
    media \
    overlay \
    perf \
    usb \
    vibrator \
    wfd \
    wlan

PRODUCT_ENFORCE_RRO_TARGETS := *

PRODUCT_PACKAGES += \
    FrameworksResCommon \
    FrameworksResProduct \
    FrameworksResTarget \
    NcmTetheringOverlay \
    SettingsResCommon \
    SystemUIResCommon \
    TelephonyResCommon \
    TelephonyResProduct \
    WifiResCommon \
    WifiResTarget

ifeq ($(TARGET_IS_VAB),true)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)
endif

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=erofs \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=erofs \
    POSTINSTALL_OPTIONAL_vendor=true

PRODUCT_PACKAGES += \
    checkpoint_gc \
    otapreopt_script

PRODUCT_PACKAGES += \
    android.hardware.audio@7.0-impl \
    android.hardware.audio.effect@7.0-impl \
    android.hardware.audio.service \
    android.hardware.bluetooth.audio-impl \
    android.hardware.soundtrigger@2.3-impl \
    audioadsprpcd \
    audio.bluetooth.default \
    audio.r_submix.default \
    audio.primary.taro \
    audio.usb.default \
    lib_bt_aptx \
    lib_bt_ble \
    lib_bt_bundle \
    libagm_compress_plugin \
    libagm_mixer_plugin \
    libagm_pcm_plugin \
    vendor.qti.hardware.AGMIPC@1.0-service \
    libpalclient \
    vendor.qti.hardware.ListenSoundModel@1.0-stock \
    libfmpal \
    libqcompostprocbundle \
    libqcomvisualizer \
    libqcomvoiceprocessing \
    libvolumelistener \
    sound_trigger.primary.taro \
    vendor.qti.hardware.AGMIPC@1.0-service

PRODUCT_COPY_FILES += \
    frameworks/av/services/audiopolicy/config/a2dp_in_audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/a2dp_in_audio_policy_configuration_7_0.xml \
    frameworks/av/services/audiopolicy/config/bluetooth_audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth_audio_policy_configuration_7_0.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/sku_cape/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_cape/audio_effects.xml \
    $(LOCAL_PATH)/configs/audio/sku_cape/audio_policy_configuration_a2dp_offload_disabled.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_cape/audio_policy_configuration_a2dp_offload_disabled.xml \
    $(LOCAL_PATH)/configs/audio/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml \
    $(LOCAL_PATH)/configs/audio/card-defs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/card-defs.xml

PRODUCT_PACKAGES += \
    android.hardware.boot-service.qti \
    android.hardware.boot-service.qti.recovery

PRODUCT_PACKAGES_DEBUG += \
    bootctl

$(call soong_config_set_bool,stagefright,target_disable_thumbnail_block_model,true)

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.software.device_id_attestation.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.device_id_attestation.xml

PRODUCT_PACKAGES += \
    android.hardware.graphics.mapper@4.0-impl-qti-display \
    init.qti.display_boot.rc \
    init.qti.display_boot.sh \
    vendor.qti.hardware.display.allocator-service \
    vendor.qti.hardware.display.composer-service \
    vendor.qti.hardware.display.demura-service

PRODUCT_PACKAGES += \
    android.hardware.drm-service.clearkey

ifeq ($(WITH_GMS),true)
GMS_MAKEFILE=gms_minimal.mk
endif

PRODUCT_PACKAGES += \
    android.hardware.gnss@2.1-impl-qti \
    android.hardware.gnss-aidl-impl-qti \
    android.hardware.gnss-aidl-service-qti \
    gnss@2.0-base.policy \
    gnss@2.0-xtra-daemon.policy \
    libbatching \
    libgeofencing \
    libgnss \
    libloc_socket

PRODUCT_PACKAGES += \
    batching.conf \
    gnss_antenna_info.conf \
    gps.conf \
    izat.conf

PRODUCT_PACKAGES += \
    android.hardware.health-service.qti \
    android.hardware.health-service.qti_recovery

PRODUCT_PACKAGES += \
    fstab.qcom \
    fstab.qcom.vendor_ramdisk \
    fstab.qcom.zram \
    init.mmi.charge_only.rc \
    init.mmi.chipset.rc \
    init.mmi.rc \
    init.qcom.rc \
    init.qcom.recovery.rc \
    init.target.rc \
    ueventd.qcom.rc \
    init.class_main.sh \
    init.mmi.boot.sh \
    init.mmi.touch.sh \
    init.oem.hw.sh \
    init.qcom.class_core.sh \
    init.qcom.early_boot.sh \
    init.qcom.post_boot.sh \
    init.qcom.sh

$(call soong_config_set_bool,libion,legacy_impl,true)

PRODUCT_PACKAGES += \
    ipacm \
    IPACM_cfg.xml \
    IPACM_Filter_cfg.xml

PRODUCT_PACKAGES += \
    MotoActions \
    MotoCommonOverlay \
    MotoExtTelephony

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/permissions/privapp-permissions-qti-phone.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-qti-phone.xml
