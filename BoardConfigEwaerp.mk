# EWA OS: board configuration

# Kernel options on top of android-x86_64_defconfig (see kernel/ewaerp.config)
TARGET_KERNEL_DIFFCONFIG += vendor/ewaerp/kernel/ewaerp.config

# No modules from external/kernel-drivers: EWA OS runs only in a virtual machine. broadcom-wl links Broadcom's
# proprietary wlc_hybrid.o_shipped; the Realtek Wi-Fi drivers contain firmware as byte arrays without source;
# the others (Razer, ThinkPad, NFC, Xbox gamepad) have no hardware in the virtual machine.
# Read by device/generic/common/build/tasks/kernel.mk ("%" leaves out all of them).
EWAERP_KERNEL_MODULES_EXCLUDE := %
