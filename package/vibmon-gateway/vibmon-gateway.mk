################################################################################
#
# vibmon-gateway
#
################################################################################

# Local development: sources read directly from the sibling directory.
# Switch to the git block once the repo is pushed to GitHub.
VIBMON_GATEWAY_VERSION = local
VIBMON_GATEWAY_SITE = $(TOPDIR)/../vibmon-gateway
VIBMON_GATEWAY_SITE_METHOD = local

# Production (pin to a specific commit for reproducible builds):
# Update hash with: git -C vibmon-gateway rev-parse HEAD
#VIBMON_GATEWAY_VERSION = main
#VIBMON_GATEWAY_SITE = https://github.com/wight-u/vibmon-gateway
#VIBMON_GATEWAY_SITE_METHOD = git
#VIBMON_GATEWAY_GIT_SUBMODULES = NO

VIBMON_GATEWAY_LICENSE = MIT
VIBMON_GATEWAY_LICENSE_FILES = LICENSE

VIBMON_GATEWAY_DEPENDENCIES = host-pkgconf fftw-double sqlite openssl

VIBMON_GATEWAY_CONF_OPTS = \
	-DCMAKE_BUILD_TYPE=Release \
	-DBUILD_TESTING=OFF \
	-DCPM_USE_LOCAL_PACKAGES=ON

# systemd sd_notify support — available when the image uses systemd init
ifeq ($(BR2_INIT_SYSTEMD),y)
VIBMON_GATEWAY_DEPENDENCIES += systemd
VIBMON_GATEWAY_CONF_OPTS += -DHAVE_SYSTEMD_HINT=ON
endif

define VIBMON_GATEWAY_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/vibmon-gateway \
		$(TARGET_DIR)/usr/bin/vibmon-gateway
	$(INSTALL) -D -m 0644 $(@D)/systemd/vibmon-gateway.service \
		$(TARGET_DIR)/usr/lib/systemd/system/vibmon-gateway.service
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants
	ln -sf ../vibmon-gateway.service \
		$(TARGET_DIR)/usr/lib/systemd/system/multi-user.target.wants/vibmon-gateway.service
	$(INSTALL) -D -m 0644 $(@D)/udev/99-vibmon.rules \
		$(TARGET_DIR)/usr/lib/udev/rules.d/99-vibmon.rules
endef

$(eval $(cmake-package))
