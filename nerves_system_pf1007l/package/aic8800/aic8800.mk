################################################################################
#
# aic8800
#
################################################################################

# radxa-pkg/aic8800 packages the AICSemi vendor drivers (SDIO, USB, PCIe)
# with their firmware. Only the SDIO driver and the AIC8800DC firmware are
# used here.
AIC8800_VERSION = e9e43ed79c50483080e9bcdfb08caeeb869d7191
AIC8800_SITE = $(call github,radxa-pkg,aic8800,$(AIC8800_VERSION))

# Per debian/copyright the driver sources (src/*) are GPL-2; the top-level
# LICENSE file (GPL-3) only covers Radxa's packaging. The firmware blobs are
# binary-only with no license of their own, hence PROPRIETARY. The package
# is left redistributable (the default) because the GPL-2 driver sources
# have to be, and the blobs are published in the same public repository.
AIC8800_LICENSE = GPL-2.0 (driver), PROPRIETARY (firmware)
AIC8800_LICENSE_FILES = debian/copyright

# Builds aic8800_bsp.ko, aic8800_fdrv.ko and aic8800_btlpm.ko
AIC8800_MODULE_SUBDIRS = src/SDIO/driver_fw/driver/aic8800

# The driver loads firmware from /lib/firmware/aic8800_fw/SDIO/<chip>/
define AIC8800_INSTALL_FIRMWARE
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware/aic8800_fw/SDIO/aic8800DC
	$(INSTALL) -m 0644 $(@D)/src/SDIO/driver_fw/fw/aic8800DC/* \
		$(TARGET_DIR)/lib/firmware/aic8800_fw/SDIO/aic8800DC/
endef
AIC8800_POST_INSTALL_TARGET_HOOKS += AIC8800_INSTALL_FIRMWARE

$(eval $(kernel-module))
$(eval $(generic-package))
