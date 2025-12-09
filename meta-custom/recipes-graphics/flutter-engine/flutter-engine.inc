# flutter-engine.inc - Common configuration for flutter-engine

DESCRIPTION = "Flutter Engine for Embedded Devices"
HOMEPAGE = "https://github.com/flutter/engine"
LICENSE = "BSD-3-Clause"
LIC_FILES_CHKSUM = "file://LICENSE;md5=6e700a7a83c3d94294c43810d88168dc"

# 定义依赖项 - 简化为核心依赖，确保构建能够进行
DEPENDS = " \
    freetype \
    zlib \
    ninja-native \
    pkgconfig-native \
    python3-native \
    xz \
    bzip2 \
    openssl \
    expat \
"

# 构建配置
S = "${WORKDIR}/git"

# 定义输出目录
B = "${S}/out/embedded-linux-${default_buildtype}"

# Flutter引擎版本
FLUTTER_ENGINE_VERSION ?= "3.27.4"

# 构建优化设置
PARALLEL_MAKE = "-j${BB_NUMBER_THREADS}"
EXTRA_OEMAKE = "PARALLEL=${BB_NUMBER_THREADS}"

# 配置环境变量
# 直接设置必要的变量，不修改PATH以避免循环引用
export CCACHE_DISABLE = "1"
export CXXFLAGS += " -std=c++17"
export CFLAGS += " -fPIC"
export LDFLAGS += " -Wl,--as-needed"

# 确保正确的构建类型
default_buildtype ?= "release"

# 安装配置
FILES_${PN} += " \
    ${libdir}/libflutter_engine.so \
    ${libdir}/libflutter_engine.so.${FLUTTER_ENGINE_VERSION} \
    ${includedir}/flutter/ \
    ${datadir}/flutter/icudtl.dat \
"

# 确保符号链接正确处理
SOLIBS = ".so"
INSANE_SKIP_${PN} = "ldflags"

# 提供包配置文件
inherit pkgconfig

# 创建pkg-config文件
do_install:append() {
    # 创建pkgconfig目录
    install -d ${D}${libdir}/pkgconfig
    
    # 创建flutter-engine.pc文件
    cat > ${D}${libdir}/pkgconfig/flutter-engine.pc << EOF
prefix=${prefix}
exec_prefix=${exec_prefix}
libdir=${libdir}
includedir=${includedir}

Name: Flutter Engine
Description: Flutter Engine for Embedded Devices
Version: ${FLUTTER_ENGINE_VERSION}
Libs: -L${libdir} -lflutter_engine
Cflags: -I${includedir}/flutter
Requires: libglvnd vulkan-loader fontconfig harfbuzz libxkbcommon
EOF
}

# 运行时依赖
RDEPENDS_${PN} += " \
    libglvnd \
    vulkan-loader \
    libx11 \
    fontconfig \
    libpng \
    libjpeg-turbo \
    harfbuzz \
    libdrm \
    libxkbcommon \
    freetype \
    zlib \
"

# 定义构建配置选项
default_variant ?= "host"

# 设置flutter引擎的arch配置
default_arch_config() {
    case "${TARGET_ARCH}" in
        "arm")
            echo "armv7"
            ;;
        "aarch64")
            echo "arm64"
            ;;
        "x86_64")
            echo "x64"
            ;;
        *)
            echo "${TARGET_ARCH}"
            ;;
    esac
}

# 直接设置架构配置，避免函数调用问题
FLUTTER_ARCH ?= "armv7"

# 特定机器的优化
default_machine_optimization() {
    case "${MACHINE}" in
        "raspberrypi4"|"raspberrypi4-64")
            echo "-mcpu=cortex-a72 -mfpu=neon-fp-armv8"
            ;;
        "raspberrypi3"|"raspberrypi3-64")
            echo "-mcpu=cortex-a53 -mfpu=neon-fp-armv8"
            ;;
        "raspberrypi2")
            echo "-mcpu=cortex-a7 -mfpu=neon-vfpv4"
            ;;
        "raspberrypi0-wifi"|"raspberrypi0"|"raspberrypi")
            echo "-mcpu=arm1176jzf-s -mfpu=vfp"
            ;;
        *)
            echo ""
            ;;
    esac
}

# 应用机器特定优化
MACHINE_CFLAGS:append = " ${@default_machine_optimization()}"
MACHINE_CXXFLAGS:append = " ${@default_machine_optimization()}"