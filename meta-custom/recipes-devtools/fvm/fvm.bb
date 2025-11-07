SUMMARY = "Flutter Version Management (FVM)"
HOMEPAGE = "https://fvm.app/"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=8d1d706f3d02d060b61c20ec32832a82"

# 绑定版本，解决浮动标签问题
PV = "2.4.1+git${SRCPV}"
SRC_URI = "git://github.com/fluttertools/fvm.git;protocol=https;branch=main;tag=v2.4.1"
S = "${WORKDIR}/git"

# 明确依赖 meta-flutter 层的 dart-sdk-native
DEPENDS += "dart-sdk-native"
RDEPENDS:${PN} += "dart-sdk flutter-sdk"

do_install() {
    # 关键：搜索所有可能的 pub 路径（覆盖 meta-flutter 层的自定义安装路径）
    PUB_CMD=$(find ${STAGING_DIR_NATIVE} ${RECIPE_SYSROOT_NATIVE} -name "pub" -type f -executable | head -n 1)
    
    # 校验 pub 是否找到
    if [ -z "$PUB_CMD" ] || [ ! -x "$PUB_CMD" ]; then
        bbfatal "未找到 pub 命令！请执行以下步骤：
1. 重新构建 dart-sdk-native：bitbake dart-sdk-native -c cleanall && bitbake dart-sdk-native
2. 手动搜索 pub 实际路径：find ${STAGING_DIR_NATIVE} ${RECIPE_SYSROOT_NATIVE} -name 'pub'
3. 将找到的路径手动替换到 PUB_CMD 变量中"
    fi

    # 激活 FVM（使用找到的 pub 路径）
    $PUB_CMD global activate --source path ${S} --executable=fvm --overwrite
    
    # 搜索生成的 fvm 可执行文件
    FVM_NATIVE_BIN=$(find ${STAGING_DIR_NATIVE} -name "fvm" -type f -executable | head -n 1)
    if [ -z "$FVM_NATIVE_BIN" ] || [ ! -x "$FVM_NATIVE_BIN" ]; then
        bbfatal "pub 激活失败，未生成 fvm 可执行文件。查看调试日志：bitbake fvm -c do_install -D"
    fi

    # 安装到目标系统
    install -d ${D}${bindir}
    install -m 0755 "$FVM_NATIVE_BIN" ${D}${bindir}/fvm
}

# 打包目标系统的 fvm 可执行文件
FILES:${PN} = "${bindir}/fvm"