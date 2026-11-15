# EWA OS: complete NOTICE.html.
#
# Android 11 takes the NOTICE file of a module only from the module's own directory (Make: LOCAL_PATH/NOTICE;
# Soong: NOTICE or LICENSE in the module directory). Modules in a subdirectory of their project (for example
# external/e2fsprogs/e2fsck), projects with only a COPYING file and files installed with PRODUCT_COPY_FILES
# therefore had no entry in NOTICE.html. For every file of the image without an entry, ewaerp_notices.py takes
# the license of the module (or of the copied file) from the nearest directory with a license file, from the
# module directory up to the root of its project; symlinks and files of post-install commands get the notice
# of their target or of the project that installs them. The kernel modules get the kernel license in
# device/generic/common/build/tasks/kernel.mk.
#
# build/make/core/Makefile includes this file after ALL_DEFAULT_INSTALLED_MODULES holds the final list of
# installed files and after the rule for NOTICE.html; this file only adds a prerequisite to that rule.

EWAERP_NOTICES_LIST := $(TARGET_OUT_INTERMEDIATES)/ewaerp-notices.list
EWAERP_NOTICES_STAMP := $(TARGET_OUT_INTERMEDIATES)/ewaerp-notices.stamp
EWAERP_NOTICES_TOOL := vendor/ewaerp/build/tools/ewaerp_notices.py

# installed file -> module (the first module that installs it)
$(foreach m,$(ALL_MODULES),\
  $(foreach f,$(ALL_MODULES.$(m).INSTALLED),\
    $(if $(_ewaerp_mod.$(f)),,$(eval _ewaerp_mod.$(f) := $(m)))))
# installed file -> source file of PRODUCT_COPY_FILES (src:dest[:owner], dest relative to PRODUCT_OUT)
$(foreach p,$(PRODUCT_COPY_FILES),\
  $(eval _ewaerp_cp := $(subst :,$(space),$(p)))\
  $(if $(_ewaerp_copy.$(PRODUCT_OUT)/$(word 2,$(_ewaerp_cp))),,\
    $(eval _ewaerp_copy.$(PRODUCT_OUT)/$(word 2,$(_ewaerp_cp)) := $(word 1,$(_ewaerp_cp)))))

# one entry per installed file: <path in PRODUCT_OUT>|<notice files of the module, comma-separated>|<directory>
define _ewaerp-notice-entry
$(patsubst $(PRODUCT_OUT)/%,%,$(1))|$(subst $(space),$(comma),$(strip $(2)))|$(strip $(3))
endef
_ewaerp_notice_entries := $(foreach f,$(sort $(filter $(TARGET_OUT)/% $(TARGET_ROOT_OUT)/%,$(ALL_DEFAULT_INSTALLED_MODULES))),\
  $(if $(_ewaerp_mod.$(f)),\
    $(call _ewaerp-notice-entry,$(f),$(ALL_MODULES.$(_ewaerp_mod.$(f)).NOTICES),$(firstword $(ALL_MODULES.$(_ewaerp_mod.$(f)).PATH))),\
    $(if $(_ewaerp_copy.$(f)),\
      $(call _ewaerp-notice-entry,$(f),,$(patsubst %/,%,$(dir $(_ewaerp_copy.$(f))))))))

$(shell mkdir -p $(TARGET_OUT_INTERMEDIATES))
$(file >$(EWAERP_NOTICES_LIST).tmp,$(_ewaerp_notice_entries))
# the list (and with it NOTICE.html) changes only when the installed files change
$(shell if [ -f $(EWAERP_NOTICES_LIST).tmp ]; then if cmp -s $(EWAERP_NOTICES_LIST).tmp $(EWAERP_NOTICES_LIST); \
  then rm -f $(EWAERP_NOTICES_LIST).tmp; else mv -f $(EWAERP_NOTICES_LIST).tmp $(EWAERP_NOTICES_LIST); fi; fi)

# after all files are installed (files of post-install commands and symlinks included); the NOTICE files
# themselves depend on this stamp
$(EWAERP_NOTICES_STAMP): $(EWAERP_NOTICES_LIST) $(EWAERP_NOTICES_TOOL) $(wildcard vendor/ewaerp/licenses/*) \
    $(filter-out %/NOTICE.html.gz %/NOTICE.xml.gz,$(filter $(TARGET_OUT)/% $(TARGET_ROOT_OUT)/%,$(ALL_DEFAULT_INSTALLED_MODULES)))
	@echo "EWA OS: notices for files without one: $(EWAERP_NOTICES_LIST)"
	$(hide) python3 $(EWAERP_NOTICES_TOOL) $(EWAERP_NOTICES_LIST) $(TARGET_OUT_NOTICE_FILES)/src vendor/ewaerp/licenses \
	    $(PRODUCT_OUT) > $(TARGET_OUT_INTERMEDIATES)/ewaerp-notices.log
	$(hide) tail -n 4 $(TARGET_OUT_INTERMEDIATES)/ewaerp-notices.log
	$(hide) touch $@

$(TARGET_OUT_INTERMEDIATES)/NOTICE.html: $(EWAERP_NOTICES_STAMP)

_ewaerp_notice_entries :=
_ewaerp_cp :=
