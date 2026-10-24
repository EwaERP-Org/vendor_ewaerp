# EWA OS: applications removed from the image.
# An uninstallable module that overrides them, so they are not installed
# (they were disabled after installation before). Kept: Settings, Files,
# printing (PrintSpooler), Browser2, launcher, keyboard.
# Not needed in a virtual machine either: touch screen calibration
# (TSCalibration2), Terminal, cell broadcast alerts (APEX com.android.cellbroadcast).
LOCAL_PATH := $(call my-dir)
include $(CLEAR_VARS)
LOCAL_MODULE := RemovePackages
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
# Command line tools without an open source license: unrar (unRAR license)
# and 7z/lib7z (p7zip includes RAR code under the same license)
LOCAL_OVERRIDES_PACKAGES := \
    7z \
    lib7z \
    unrar \
    BasicDreams \
    BlissUpdater \
    BookmarkProvider \
    CalendarProvider \
    CellBroadcastLegacyApp \
    Contacts \
    DeskClock \
    Dialer \
    DynamicSystemInstallationService \
    EasterEgg \
    EmergencyInfo \
    Etar \
    ExactCalculator \
    Gallery2 \
    GamingMode \
    LiveWallpapers \
    LiveWallpapersPicker \
    LocalContactsBackup \
    LocalTransport \
    ManagedProvisioning \
    MusicFX \
    OmniJaws \
    OneTimeInitializer \
    ONS \
    PrintRecommendationService \
    Recorder \
    Seedvault \
    SettingsIntelligence \
    SimAppDialog \
    SimpleDeviceConfig \
    SoftAPManager \
    Stk \
    TSCalibration2 \
    Terminal \
    Traceur \
    VisualizationWallpapers \
    WallpaperBackup \
    WallpaperCropper \
    com.android.cellbroadcast \
    messaging
LOCAL_UNINSTALLABLE_MODULE := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SRC_FILES := /dev/null
include $(BUILD_PREBUILT)
