FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append = " \
	file://mcp2515-can0-spi1-overlay.dts;subdir=git/arch/${ARCH}/boot/dts/overlays \
	file://qca7000.cfg \
	file://drm.cfg \
	file://rpi4_fake-kms.cfg \
	file://fb-support.cfg \
	file://0001-Add-EVerest-bootlogo.patch \
"

PACKAGE_ARCH = "${MACHINE_ARCH}"

# 为64位架构指定正确的内核镜像格式
KERNEL_IMAGETYPE:aarch64 = "Image"
KERNEL_DEFCONFIG:aarch64 = "bcm2711_defconfig"

