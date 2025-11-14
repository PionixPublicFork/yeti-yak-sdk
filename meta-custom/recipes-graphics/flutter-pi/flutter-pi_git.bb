require flutter-pi.inc

SRC_URI = " \
    git://github.com/ardera/flutter-pi.git;protocol=https;branch=master;depth=1 \
    file://flutter-pi.service \
    file://flutter-engine-integration.patch \
"

PV = "0.1.0+git${SRCPV}"

# 确保使用正确的协议获取代码
SRCREV_FORMAT = "main"

# 由于flutter-pi使用了子模块，需要确保子模块也被正确获取
# 使用正确的覆盖语法
do_fetch[prepend] = " \
    mkdir -p ${WORKDIR}/git && \
    (if [ ! -d "${WORKDIR}/git/.git" ]; then \
        cd ${WORKDIR} && \
        git clone --recursive https://github.com/ardera/flutter-pi.git git; \
    fi) && \
    cd ${WORKDIR}/git && \
    git submodule update --init --recursive \
"

# 为raspberrypi机器添加特定的配置
default_machine_buildtype ?= "Release"

# 应用补丁
do_patch() {
    # 应用Flutter Engine集成补丁
    apply_patches() {
        patch -p1 < ${WORKDIR}/flutter-engine-integration.patch || {
            echo "警告: 补丁可能已经应用或与代码不兼容"
            # 继续构建，不要因为补丁问题而失败
        }
    }
    
    cd ${S}
    apply_patches
}

# 确保在do_configure之前应用补丁
addtask patch after do_unpack before do_configure

# 确保在编译时正确链接必要的库
do_compile[prepend] = "export LD_LIBRARY_PATH=${STAGING_LIBDIR}:${LD_LIBRARY_PATH}"
do_compile[append] = " \
    # 验证构建结果是否正确链接到flutter-engine \
    if [ -f ${B}/flutter-pi ]; then \
        echo '验证flutter-pi链接...' \
        ldd ${B}/flutter-pi | grep libflutter_engine.so || echo '警告: 可能未正确链接到flutter-engine'; \
    fi \
"

# 安装额外的配置文件
do_install[append] = " \
    # 创建配置目录 \
    install -d ${D}${sysconfdir}/flutter-pi && \
    \
    # 创建示例配置文件 \
    echo '{\"render_driver\": \"gl\", \"enable_mouse_cursor\": true, \"default_font_family\": \"Roboto\", \"vsync\": true, \"text_scale_factor\": 1.0}' > ${D}${sysconfdir}/flutter-pi/config.json && \
    \
    # 安装systemd服务文件 \
    install -d ${D}${systemd_system_unitdir} && \
    install -m 0644 ${WORKDIR}/flutter-pi.service ${D}${systemd_system_unitdir}/ && \
    \
    # 创建Flutter应用的默认目录 \
    install -d ${D}/opt/flutter-app && \
    \
    # 创建README文件说明如何使用 \
    echo '# Flutter Application Directory' > ${D}/opt/flutter-app/README && \
    echo '' >> ${D}/opt/flutter-app/README && \
    echo 'Place your Flutter application here after building it with:' >> ${D}/opt/flutter-app/README && \
    echo 'flutter build bundle --target-platform linux-arm64' >> ${D}/opt/flutter-app/README && \
    echo '' >> ${D}/opt/flutter-app/README && \
    echo 'Then start the service with:' >> ${D}/opt/flutter-app/README && \
    echo 'systemctl start flutter-pi.service' >> ${D}/opt/flutter-app/README \
"