TARGET_IS_VAB := true

TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080

TARGET_SCREEN_DENSITY := 400

PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := 400dpi
PRODUCT_AAPT_PREBUILT_DPI := xxxhdpi xxhdpi xhdpi hdpi

BOARD_SHIPPING_API_LEVEL := 31
PRODUCT_SHIPPING_API_LEVEL := $(BOARD_SHIPPING_API_LEVEL)

TARGET_DISABLES_FEATURE_ENABLER := true

TARGET_INCLUDE_OPLUSCAM := false
TARGET_INCLUDE_APERTURECAM := false
TARGET_EXCLUDES_APERTURE := true

PRODUCT_DEFAULT_DEV_CERTIFICATE := vendor/aospa-priv/keys/releasekey

$(call inherit-product, device/motorola/sm8450-common/common.mk)

PRODUCT_PACKAGES += \
    FrameworksResDevice \
    SettingsResDevice \
    SystemUIResDevice \
    UpdaterResDevice \
    WifiResDevice

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/sku_taro/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_taro/audio_policy_configuration.xml \
    $(LOCAL_PATH)/configs/audio/sku_taro/mixer_paths_waipio_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_taro/mixer_paths_waipio_mtp.xml \
    $(LOCAL_PATH)/configs/audio/sku_taro/resourcemanager_waipio_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_taro/resourcemanager_waipio_mtp.xml \
    $(LOCAL_PATH)/configs/audio/sku_taro_qssi/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_taro_qssi/audio_policy_configuration.xml \
    $(LOCAL_PATH)/configs/audio/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    $(LOCAL_PATH)/configs/audio/audio_ext_spkr.conf:$(TARGET_COPY_OUT_VENDOR)/etc/audio_ext_spkr.conf \
    $(LOCAL_PATH)/configs/audio/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml \
    $(LOCAL_PATH)/configs/audio/microphone_characteristics.xml:$(TARGET_COPY_OUT_VENDOR)/etc/microphone_characteristics.xml \
    $(LOCAL_PATH)/configs/audio/usecaseKvManager.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usecaseKvManager.xml

PRODUCT_PACKAGES += \
    fastbootd \
    vendor.aospa.powershare-service

PRODUCT_PACKAGES += \
    android.hardware.biometrics.fingerprint@2.1-service.hiphi

PRODUCT_PACKAGES += \
    init.mmi.overlay.rc \
    init.vendor.st21nfc.rc \
    init.oem.fingerprint2.sh

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/keylayout/goodix_ts.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/goodix_ts.kl

PRODUCT_PACKAGES += \
    android.hardware.nfc-service.st \
    com.android.nfc_extras \
    Tag

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/permissions/unavailable-features.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/unavailable-features.xml

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.nfc.hcef.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.nfc.hcef.xml \
    frameworks/native/data/etc/com.nxp.mifare.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/com.nxp.mifare.xml

PRODUCT_PACKAGES += \
    hardware.sku.XT2201-2.prop \
    hardware.sku.XT2201-3.prop \
    hardware.sku.XT2201-4.prop \
    hardware.sku.XT2201-6.prop

PRODUCT_PACKAGES += \
    HiphiParts

PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

DEVICE_MANIFEST_FILE += \
    device/motorola/hiphi/vintf/manifest.xml
ODM_MANIFEST_SKUS += dn dnp n np
ODM_MANIFEST_DN_FILES := \
    device/motorola/hiphi/vintf/manifest_dn.xml
ODM_MANIFEST_DNP_FILES := \
    device/motorola/hiphi/vintf/manifest_dnp.xml
ODM_MANIFEST_N_FILES := \
    device/motorola/hiphi/vintf/manifest_n.xml \
    device/motorola/sm8450-common/vintf/manifest_ss.xml
ODM_MANIFEST_NP_FILES := \
    device/motorola/hiphi/vintf/manifest_np.xml \
    device/motorola/sm8450-common/vintf/manifest_ss.xml

$(call inherit-product, hardware/dolby/dolby.mk)

$(call inherit-product, vendor/motorola/hiphi/hiphi-vendor.mk)
