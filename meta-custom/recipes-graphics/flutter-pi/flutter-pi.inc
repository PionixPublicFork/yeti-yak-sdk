# flutter-pi.inc - Common configuration for flutter-pi

DESCRIPTION = "Raspberry Pi Flutter Engine Embedder"
HOMEPAGE = "https://github.com/ardera/flutter-pi"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=49fada46694956cdf2fc0292d72d888c"

DEPENDS = " \
    cmake-native \
    libx11 \
    mesa \
    libinput \
    systemd \
    fontconfig \
    libpng \
    libjpeg-turbo \
    harfbuzz \
    libxkbcommon \
    libdrm \
    flutter-engine \
"

S = "${WORKDIR}/git"

# 由于flutter-pi使用了子模块，需要确保递归获取所有子模块
SRCREV = "${AUTOREV}"

EXTRA_OECMAKE = " \
    -DCMAKE_BUILD_TYPE=Release \
    -DFLUTTER_PI_INSTALL_PREFIX=${prefix} \
    -DFLUTTER_PI_ENABLE_SYSTEMD=ON \
    -DFLUTTER_PI_ENABLE_X11=ON \
    -DFLUTTER_PI_ENABLE_DRM=ON \
    -DUSE_SYSTEM_LIBS=ON \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TOOLCHAIN_FILE} \
    -DFLUTTER_ENGINE_PATH=${STAGING_DIR_TARGET}${libdir} \
    -DFLUTTER_INCLUDE_PATH=${STAGING_DIR_TARGET}${includedir}/flutter \
"

inherit cmake systemd

# 安装服务文件
systemd_SERVICE_${PN} = "flutter-pi.service"

# 安装配置文件
FILES_${PN} += " \
    ${systemd_system_unitdir}/flutter-pi.service \
    ${sysconfdir}/flutter-pi/ \
"

# 确保编译时包含所有必要的依赖
RDEPENDS_${PN} += " \
    mesa \
    libinput \
    libudev \
    systemd \
    fontconfig \
    libpng \
    libjpeg-turbo \
    harfbuzz \
    libxkbcommon \
    libdrm \
    font-roboto \
    flutter-engine \
"

# 配置安装路径
FILES_${PN} += " \
    ${bindir}/flutter-pi \
    ${sysconfdir}/flutter-pi/* \
    ${systemd_system_unitdir}/flutter-pi.service \
    /opt/flutter-app/* \
"