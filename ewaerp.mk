# EWA Desktop OS: product configuration on top of BlissOS 14.10.3

# Web browser built from source (AOSP), instead of prebuilt browsers
PRODUCT_PACKAGES += \
    Browser2

# Own signing keys (kept outside the source tree)
ifneq ($(EWAERP_KEYS_DIR),)
PRODUCT_DEFAULT_DEV_CERTIFICATE := $(EWAERP_KEYS_DIR)/releasekey
endif
