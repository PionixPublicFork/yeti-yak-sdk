# 修复64位架构下的OpenSSL构建问题

# 为aarch64架构添加正确的配置选项
# 使用正确的配置标志而不是直接修改make命令
EXTRA_OECONF:append:aarch64 = " --shared"

# 确保在构建阶段正确处理共享库
do_configure:append:aarch64() {
    # 确保配置正确识别64位架构
    sed -i 's|^SHARED_LDFLAGS=.*|SHARED_LDFLAGS="-L. -Wl,-z,defs -Wl,-znodelete -shared -Wl,-Bsymbolic"|g' ${B}/Makefile
}

# 确保在安装阶段正确处理共享库
do_install:append:aarch64() {
    # 修复legacy.so的链接
    if [ -d ${D}${libdir}/ossl-modules ]; then
        find ${D}${libdir}/ossl-modules -name "*.so" -exec chmod 755 {} \;
    fi
}

# 确保构建环境正确设置
DEPENDS += "openssl-native"

# 强制重新构建以应用修复
PR = "r2"
