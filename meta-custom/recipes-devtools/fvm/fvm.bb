SUMMARY = "Flutter Version Management (FVM)"
HOMEPAGE = "https://fvm.app/"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=..."

SRC_URI = "https://github.com/fluttertools/fvm/archive/refs/tags/v2.4.1.tar.gz;name=fvm"
SRC_URI[fvm.md5sum] = "..."
SRC_URI[fvm.sha256sum] = "..."

S = "${WORKDIR}/fvm-2.4.1"

DEPENDS = "dart-sdk flutter-sdk"

do_install() {
  # 安装FVM到系统
  ${STAGING_BINDIR_NATIVE}/pub global activate --source path ${S} --executable=fvm --overwrite
  install -d ${D}${bindir}
  ln -s ${STAGING_BINDIR_NATIVE}/fvm ${D}${bindir}/fvm
}

FILES_${PN} += "${bindir}/fvm"