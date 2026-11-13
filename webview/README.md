# WebView for EWA OS

Android System WebView (`com.android.webview`) built from Chromium source, Chromium
version **156.0.8078.48**, without proprietary codecs (H.264, AAC) and without Google API keys.

1. Get the source with depot_tools (see the build instructions in the README of
   https://github.com/EwaERP-Org/EwaOS):
   `gclient sync --nohooks --no-history -r src@refs/tags/156.0.8078.48` with `target_os = ["android"]`
2. `build/install-build-deps.sh --android`, then `gclient runhooks`
3. `gn gen out/ewaerp-webview` with `args.gn` from this directory
   (Linux sysroots: `build/linux/sysroot_scripts/install-sysroot.py --arch=amd64` and `--arch=i386`)
4. `autoninja -C out/ewaerp-webview system_webview_64_32_apk` (64-bit primary, 32-bit secondary ABI)
5. Copy `out/ewaerp-webview/apks/SystemWebView6432.apk` to `vendor/ewaerp-webview/webview.apk`
   in the Android tree. The Android build signs it with the platform release key.
