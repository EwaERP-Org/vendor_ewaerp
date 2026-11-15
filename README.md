# vendor/ewaerp

Configuration of **EWA OS**, a build of [BlissOS](https://blissos.org) 14.10.3
(Android 11) by EWA ERP. EWA OS is based on BlissOS; see https://blisslabs.org.

This repository is included by `device/generic/common` (`device.mk` and `BoardConfig.mk`)
of the EWA ERP fork. It contains only configuration; everything is built from source.

* `ewaerp.mk` – product configuration (packages, properties); the `ro.bliss.*` build
  properties are removed (EWA OS is not presented as a BlissOS build)
* `BoardConfigEwaerp.mk` – board configuration (kernel options)
* `kernel/ewaerp.config` – kernel options applied on top of `android-x86_64_defconfig`
  (no KernelSU, no Bluetooth)
* `webview/` – Android System WebView built from Chromium source (instructions inside)
* `RemovePackages/` – applications not installed (overrides): among them Bluetooth,
  themes and styles with BlissOS, LineageOS or other brand names, and the HarmonyOS Sans font
  (not under an open source license)
* `permissions/` – no Bluetooth features
* `build/tasks/ewaerp-notices.mk`, `build/tools/ewaerp_notices.py` – a complete `NOTICE.html`:
  Android 11 takes the NOTICE file of a module only from the module's own directory, so files of
  modules in subdirectories of their project, of projects with only a `COPYING` file and of
  `PRODUCT_COPY_FILES` had no entry; they get the license of the nearest directory with a license
  file, up to the root of their project
* `licenses/GPL-2.0.txt` – the text of the GNU General Public License, version 2, for the notices
  of projects that have only a `MODULE_LICENSE_GPL` file
* `overlay/` – resource overlays: navigation bar in the middle, white wallpaper,
  default settings (no screen timeout, no lock screen), "Based on BlissOS" in About device,
  launcher named "Home screen", empty videos in Settings (the animations are hidden: H.264
  is not shipped, and video in a TextureView breaks virgl rendering on Windows hosts)

Signing keys are not part of this repository. To sign with your own keys, set
`EWAERP_KEYS_DIR` to a directory inside the source tree (relative path, required by Soong)
with `releasekey`, `platform`, `shared`, `media`, `networkstack` and `testkey`
keys (see `development/tools/make_key`).

License: MIT (see `LICENSE`), except `licenses/GPL-2.0.txt`, which is the text of the GNU GPL
version 2. Until 2026-11 this repository was under the Apache License 2.0.
