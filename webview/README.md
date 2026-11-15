# WebView for EWA OS

Android System WebView (`com.android.webview`) built from Chromium source, Chromium
version **156.0.8078.48**, without proprietary codecs (H.264, AAC) and without Google API keys.

The scripts that build it are in `scripts/webview/` of https://github.com/EwaERP-Org/EwaOS:

1. `1-fetch.sh 156.0.8078.48` – depot_tools and the Chromium source at this tag
   (`gclient sync --nohooks --no-history -r src@refs/tags/156.0.8078.48`, `target_os = ["android"]`)
2. `2-build-deps.sh` (as root) – `build/install-build-deps.sh --android`
3. `3-build.sh` – `gclient runhooks`, the Linux sysroots, `gn gen out/ewaerp-webview` with `args.gn`
   from this directory and `autoninja -C out/ewaerp-webview system_webview_64_32_apk`
   (64-bit primary, 32-bit secondary ABI)
4. `4-install.sh <android tree>` – copies `out/ewaerp-webview/apks/SystemWebView6432.apk` to
   `vendor/ewaerp-webview/webview.apk` and writes `vendor/ewaerp-webview/NOTICE` with the licenses
   of all Chromium components of the APK (`tools/licenses/licenses.py license_file --format notice
   --gn-target //android_webview:system_webview_64_32_apk`). The Android build signs the APK with
   the platform release key and puts the NOTICE into `NOTICE.html`.
