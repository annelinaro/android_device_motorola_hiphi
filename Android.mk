ifeq ($(TARGET_DEVICE),hiphi)
$(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/prebuilt/include: $(TARGET_BOARD_KERNEL_HEADERS)
	$(hide) mkdir -p $(dir $@)
	$(hide) ln -sfnrT $< $@

$(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/usr: $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/prebuilt/include
	$(hide) ln -sfnT prebuilt $@

LOCAL_PATH := $(call my-dir)
include $(CLEAR_VARS)
LOCAL_MODULE := libacdb_headers
LOCAL_VENDOR_MODULE := true
LOCAL_EXPORT_C_INCLUDE_DIRS := $(LOCAL_PATH)/audio/acdb
include $(BUILD_HEADER_LIBRARY)
endif
