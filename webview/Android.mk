# EWA OS: Android System WebView (com.android.webview) built from Chromium source,
# without proprietary codecs. The APK is not part of this repository: build it with
# the instructions in webview/README.md and copy it to vendor/ewaerp-webview/webview.apk.
LOCAL_PATH := $(call my-dir)
EWAERP_WEBVIEW_APK := vendor/ewaerp-webview/webview.apk
ifneq ($(wildcard $(EWAERP_WEBVIEW_APK)),)
include $(CLEAR_VARS)
LOCAL_MODULE := webview
LOCAL_MODULE_CLASS := APPS
LOCAL_PRODUCT_MODULE := true
LOCAL_MULTILIB := both
LOCAL_CERTIFICATE := $(DEFAULT_SYSTEM_DEV_CERTIFICATE)
LOCAL_REQUIRED_MODULES := \
        libwebviewchromium_loader \
        libwebviewchromium_plat_support
LOCAL_MODULE_TARGET_ARCH := x86 x86_64
LOCAL_PREBUILT_MODULE_FILE := $(EWAERP_WEBVIEW_APK)
LOCAL_PREBUILT_JNI_LIBS_x86 := @lib/x86/libwebviewchromium.so
LOCAL_PREBUILT_JNI_LIBS_x86_64 := @lib/x86_64/libwebviewchromium.so
include $(BUILD_PREBUILT)
else
$(warning EWA OS: $(EWAERP_WEBVIEW_APK) is missing, the image will have no WebView)
endif
