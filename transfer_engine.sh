#!/bin/bash
set -e

# 配置项
TARGET_IP="raspberrypi4-64"
TARGET_USER="root"
TARGET_APP_DIR="/opt/flutter-app"
# 使用Yocto构建过程中生成的libflutter_engine.so文件
LOCAL_ENGINE_FILE="/home/ccjian/yeti-yak/yeti-yak-sdk/build/tmp/work/cortexa72-poky-linux/flutter-engine/3.27.4-r0/out/embedded-linux-release/libflutter_engine.so"

# 验证本地引擎文件是否存在
if [ ! -f "$LOCAL_ENGINE_FILE" ]; then
    echo "错误: 本地 libflutter_engine.so 文件不存在!"
    echo "请检查文件路径: $LOCAL_ENGINE_FILE"
    exit 1
fi

# 传输引擎库到目标设备
echo "传输 libflutter_engine.so 到目标设备..."
ssh -o StrictHostKeyChecking=no $TARGET_USER@$TARGET_IP "mkdir -p $TARGET_APP_DIR/lib"
scp -o StrictHostKeyChecking=no "$LOCAL_ENGINE_FILE" "$TARGET_USER@$TARGET_IP:$TARGET_APP_DIR/lib/"
scp -o StrictHostKeyChecking=no "$LOCAL_ENGINE_FILE" "$TARGET_USER@$TARGET_IP:$TARGET_APP_DIR/"

# 设置权限
echo "设置文件权限..."
ssh -o StrictHostKeyChecking=no $TARGET_USER@$TARGET_IP "chmod 755 $TARGET_APP_DIR/lib/libflutter_engine.so && chmod 755 $TARGET_APP_DIR/libflutter_engine.so"

echo "libflutter_engine.so 传输完成!"
