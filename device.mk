#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# A/B
TARGET_IS_VAB := true

# Boot animation
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080

# Screen
TARGET_SCREEN_DENSITY := 400

# AAPT
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := 400dpi
PRODUCT_AAPT_PREBUILT_DPI := xxxhdpi xxhdpi xhdpi hdpi

PRODUCT_SHIPPING_API_LEVEL := 31

# QTI display feature_enabler_client needs a QSEE app Motorola firmware lacks: it only crash-loops.
TARGET_DISABLES_FEATURE_ENABLER := true

# Inherit from motorola sm7325-common
$(call inherit-product, device/motorola/sm7325-common/common.mk)

# Overlay
PRODUCT_PACKAGES += \
    FrameworksResDevice \
    SettingsResDevice \
    SystemUIResDevice \
    WifiResDevice

# Audio
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/audio_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_lahaina/audio_platform_info.xml \
    $(LOCAL_PATH)/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_lahaina/mixer_paths.xml \
    $(LOCAL_PATH)/audio/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    $(LOCAL_PATH)/audio/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml \
    $(LOCAL_PATH)/audio/audio_ext_spkr.conf:$(TARGET_COPY_OUT_VENDOR)/etc/audio_ext_spkr.conf \
    $(LOCAL_PATH)/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    $(LOCAL_PATH)/audio/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml

# fastbootd (recovery-as-boot; LineageOS adds it in vendor/lineage, AOSPA doesn't)
PRODUCT_PACKAGES += \
    fastbootd

# Fingerprint
PRODUCT_PACKAGES += \
    android.hardware.biometrics.fingerprint@2.3-service.tundra

$(call soong_config_set,surfaceflinger,udfps_lib,//$(LOCAL_PATH):libudfps_extension.tundra)

# Init
PRODUCT_PACKAGES += \
    init.mmi.overlay.rc

# Keylayout
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/keylayout/goodix_ts.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/goodix_ts.kl

# Display
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/display_id_4630947043778501762.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_id_4630947043778501762.xml

# NFC
PRODUCT_PACKAGES += \
    android.hardware.nfc-service.nxp \
    com.android.nfc_extras \
    Tag

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.nfc.hcef.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.nfc.hcef.xml \
    frameworks/native/data/etc/com.nxp.mifare.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/com.nxp.mifare.xml

# Properties
PRODUCT_PACKAGES += \
    hardware.sku.XT2243-2.prop

# Test builds: on-device battery / heat / crash logger with report export (drop for releases)
PRODUCT_PACKAGES += \
    PenguinTester

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# Thermal: stock U1SJS34.2-92-10-9 thermal-engine configs, unmodified.
# Default = stock default (not the game-perf profile); all mode profiles shipped so
# every vendor.thermal.mode resolves to a stock file.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/thermal-engine-tundra.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine-tundra.conf \
    $(LOCAL_PATH)/configs/thermal-engine-tundra-CHINA.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine-tundra-CHINA.conf \
    $(LOCAL_PATH)/configs/thermal-engine-tundra-game-normal.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine-tundra-game-normal.conf \
    $(LOCAL_PATH)/configs/thermal-engine-tundra-game-perf.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine-tundra-game-perf.conf \
    $(LOCAL_PATH)/configs/thermal-engine-tundra-highload.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine-tundra-highload.conf \
    $(LOCAL_PATH)/configs/thermal-engine-tundra-perf.conf:$(TARGET_COPY_OUT_VENDOR)/etc/thermal-engine-tundra-perf.conf

# Touch HAL
# TODO(penguin): the LineageOS touch HAL (high touch polling rate) needs
# vendor.lineage.touch AIDL, which PenguinOS doesn't have. Port it later.

# VINTF
ODM_MANIFEST_SKUS += e n
ODM_MANIFEST_E_FILES := \
    device/motorola/sm7325-common/vintf/manifest_ss.xml
ODM_MANIFEST_N_FILES := \
    device/motorola/sm7325-common/vintf/manifest_ss.xml

# Moto Camera (MotCamera4 from stock, vendor/motorola/MotCamera-tundra)
$(call inherit-product, vendor/motorola/MotCamera-tundra/motcamera.mk)

# Debloat (apps picked in the Tundra Debloat Picker)
$(call inherit-product, $(LOCAL_PATH)/debloat.mk)

# Inherit from vendor blobs
$(call inherit-product, vendor/motorola/tundra/tundra-vendor.mk)
