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
# No Bluetooth: there is no Bluetooth hardware in the virtual machine, and the
# Bluetooth stack (libbluetooth) includes an AAC encoder (patents). Also MIDI over
# Bluetooth and the A2DP audio HAL.
LOCAL_OVERRIDES_PACKAGES += \
    Bluetooth \
    BluetoothMidiService \
    audio.a2dp.default
# Themes not used by EWA OS that carry BlissOS, LineageOS or other brand names:
# BlissOS accent colors, accent colors named after other brands, the "Bliss Black"
# primary color, BlissOS status bar icon shapes, OmniStyle, LineageOS themes.
LOCAL_OVERRIDES_PACKAGES += \
    AccentBliss \
    AccentBlueMonday \
    AccentBubblegumPink \
    AccentBurningRed \
    AccentCandyRed \
    AccentDeadRed \
    AccentDeepOrange \
    AccentDeepPurple \
    AccentDiffDayGreen \
    AccentDreamyPurple \
    AccentDuskPurple \
    AccentExtendedGreen \
    AccentFlare \
    AccentFootprintPurple \
    AccentFrenchBleu \
    AccentFromHell \
    AccentGoldenShower \
    AccentHazedPink \
    AccentHeirloomBleu \
    AccentHolillusion \
    AccentIllusionsPurple \
    AccentJadeGreen \
    AccentManiaAmber \
    AccentMisticBrown \
    AccentMoveMint \
    AccentNewHouseOrange \
    AccentNotImpPurple \
    AccentObfusBleu \
    AccentOrangeCoral \
    AccentPaleBlue \
    AccentPaleRed \
    AccentPixel \
    AccentPureLust \
    AccentQuepal \
    AccentRottenOrange \
    AccentSeasideMint \
    AccentShadesOfGrey \
    AccentSincityRed \
    AccentSluttyPink \
    AccentSmokingGreen \
    AccentSublime \
    AccentTeal \
    AccentTruFilPink \
    AccentWarmthOrange \
    AccentWhite \
    AndroidOneGreen \
    AospaGreen \
    CocaColaRed \
    DiscordPurple \
    FacebookBlue \
    InstagramCerise \
    JollibeeCrimson \
    MonsterEnergyGreen \
    NextbitMint \
    OneplusRed \
    PepsiBlue \
    PocophoneYellow \
    RazerGreen \
    SamsungBlue \
    SpotifyGreen \
    StarbucksGreen \
    TwitchPurple \
    TwitterBlue \
    XboxGreen \
    XiaomiOrange \
    PrimaryColorBlissBlackOverlay \
    BarsSignalOverlay \
    BarsWiFiOverlay \
    InsideSignalOverlay \
    InsideWiFiOverlay \
    RoundSignalOverlay \
    RoundWiFiOverlay \
    SneakySignalOverlay \
    SneakyWiFiOverlay \
    StrokeSignalOverlay \
    StrokeWiFiOverlay \
    WavySignalOverlay \
    WavyWiFiOverlay \
    XperiaSignalOverlay \
    XperiaWiFiOverlay \
    ZigZagSignalOverlay \
    ZigZagWiFiOverlay \
    OmniStyle \
    LineageThemesStub \
    LineageBlackTheme \
    LineageLatoFont \
    LineageNavigationBarNoHint \
    LineageRubikFont
# HarmonyOS Sans font: HarmonyOS Sans Fonts License Agreement (revocable, no
# modifications allowed), not an open source license.
LOCAL_OVERRIDES_PACKAGES += \
    FontHarmonyOSSansOverlay \
    HarmonyOSSans-Black.ttf \
    HarmonyOSSans-BlackItalic.ttf \
    HarmonyOSSans-Bold.ttf \
    HarmonyOSSans-BoldItalic.ttf \
    HarmonyOSSans-Italic.ttf \
    HarmonyOSSans-Light.ttf \
    HarmonyOSSans-LightItalic.ttf \
    HarmonyOSSans-Medium.ttf \
    HarmonyOSSans-MediumItalic.ttf \
    HarmonyOSSans-Regular.ttf \
    HarmonyOSSans-Thin.ttf \
    HarmonyOSSans-ThinItalic.ttf
# RTP audio for android.net.rtp (VoIP/SIP): librtp_jni includes an AMR-NB encoder and
# decoder (patents); EWA OS has no audio device and no SIP calls.
LOCAL_OVERRIDES_PACKAGES += \
    librtp_jni
LOCAL_UNINSTALLABLE_MODULE := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SRC_FILES := /dev/null
include $(BUILD_PREBUILT)
