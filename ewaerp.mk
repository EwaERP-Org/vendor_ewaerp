# EWA OS: product configuration on top of BlissOS 14.10.3

# Web browser built from source (AOSP), instead of prebuilt browsers
PRODUCT_PACKAGES += \
    Browser2

# Applications removed from the image (see RemovePackages/Android.mk)
PRODUCT_PACKAGES += \
    RemovePackages

# sqlite3 command line tool (AOSP external/sqlite, public domain)
PRODUCT_PACKAGES += \
    sqlite3

# Resource overlays (navigation bar, wallpaper, default settings, About device,
# no videos in Settings)
PRODUCT_PACKAGE_OVERLAYS += vendor/ewaerp/overlay
PRODUCT_ENFORCE_RRO_EXCLUDED_OVERLAYS += vendor/ewaerp/overlay

# Defaults: no PC mode (BoringdroidManager defaults to true when unset),
# Serbian (Latin) and Belgrade time zone, adb over TCP port 5555
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    persist.sys.pcmode.enabled=false \
    persist.sys.locale=sr-Latn-RS \
    persist.sys.timezone=Europe/Belgrade \
    persist.adb.tcp.port=5555

# Own signing keys (directory inside the source tree, outside all repositories)
ifneq ($(EWAERP_KEYS_DIR),)
PRODUCT_DEFAULT_DEV_CERTIFICATE := $(EWAERP_KEYS_DIR)/releasekey
endif
