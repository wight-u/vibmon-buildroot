################################################################################
#
# vibmon-kmod
#
################################################################################

# Local development: sources read directly from the sibling directory.
# Switch to the git block once the repo is pushed to GitHub.
VIBMON_KMOD_VERSION = local
VIBMON_KMOD_SITE = $(TOPDIR)/../vibmon-kmod
VIBMON_KMOD_SITE_METHOD = local

# Production:
#VIBMON_KMOD_VERSION = main
#VIBMON_KMOD_SITE = https://github.com/wight-u/vibmon-kmod
#VIBMON_KMOD_SITE_METHOD = git

VIBMON_KMOD_LICENSE = GPL-2.0
VIBMON_KMOD_LICENSE_FILES = LICENSE

# Install the shared ioctl header so user space can include it
define VIBMON_KMOD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/include/vibmon_ioctl.h \
		$(TARGET_DIR)/usr/include/vibmon_ioctl.h
endef

# The RPi kernel has CONFIG_MODULE_COMPRESS_XZ=y so vibmon.ko gets compressed,
# but the Buildroot host depmod is built without XZ support and skips .ko.xz.
# Decompress here (at install time, before the LINUX_DEPMOD finalize hook runs)
# so depmod can index it.
define VIBMON_KMOD_DECOMPRESS
	$(foreach moddir,$(wildcard $(TARGET_DIR)/lib/modules/*), \
		$(if $(wildcard $(moddir)/updates/vibmon.ko.xz), \
			xz -d $(moddir)/updates/vibmon.ko.xz \
		) \
	)
endef
VIBMON_KMOD_POST_INSTALL_TARGET_HOOKS += VIBMON_KMOD_DECOMPRESS

$(eval $(kernel-module))
$(eval $(generic-package))
