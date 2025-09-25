FILESEXTRAPATHS:prepend := "${THISDIR}/systemd:"

SRC_URI += "file://network/10-eth0-static.network"

do_install:append() {
    # 明确安装到 /etc/systemd/network
    install -d ${D}/etc/systemd/network
    install -m 0644 ${WORKDIR}/network/10-eth0-static.network ${D}/etc/systemd/network/10-eth0-static.network
}

RDEPENDS_${PN} += "systemd-networkd"
