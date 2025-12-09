#!/bin/bash -e

# build-flutter-engine.sh - 用于构建Flutter Engine的脚本

# 设置错误时退出
set -e
set -o pipefail

# 默认参数
OUTPUT_DIR="${PWD}/out/embedded-linux-release"
ARCH="arm64"
BUILD_TYPE="release"
VERBOSE=false
USE_SYSTEM_LIBS=true

# 解析命令行参数
while [[ $# -gt 0 ]]; do
  key="$1"
  case $key in
    --output-dir)
      OUTPUT_DIR="$2"
      shift # 跳过参数名
      shift # 跳过参数值
      ;;
    --arch)
      ARCH="$2"
      shift
      shift
      ;;
    --build-type)
      BUILD_TYPE="$2"
      shift
      shift
      ;;
    --verbose)
      VERBOSE=true
      shift
      ;;
    --use-system-libs)
      USE_SYSTEM_LIBS=true
      shift
      ;;
    --no-system-libs)
      USE_SYSTEM_LIBS=false
      shift
      ;;
    *)    # 未知参数
      echo "未知参数: $1"
      echo "用法: $0 [选项]"
      echo "选项:"
      echo "  --output-dir <目录>    指定输出目录"
      echo "  --arch <架构>         指定目标架构 (armv7, arm64, x64)"
      echo "  --build-type <类型>   指定构建类型 (debug, release)"
      echo "  --verbose             启用详细输出"
      echo "  --use-system-libs     使用系统库"
      echo "  --no-system-libs      不使用系统库"
      exit 1
      ;;
  esac
done

# 显示配置信息
echo "===== Flutter Engine 构建配置 ====="
echo "输出目录: ${OUTPUT_DIR}"
echo "目标架构: ${ARCH}"
echo "构建类型: ${BUILD_TYPE}"
echo "使用系统库: ${USE_SYSTEM_LIBS}"
echo "=================================="

# 确保输出目录存在
echo "创建输出目录: ${OUTPUT_DIR}"
mkdir -p "${OUTPUT_DIR}" || { echo "错误: 无法创建输出目录"; exit 1; }

# 导出环境变量
export PATH="${PATH}:${PWD}/third_party/dart/tools/sdks/dart-sdk/bin"
export CCACHE_DISABLE="1"

# 设置日志级别
if [ "${VERBOSE}" = "true" ]; then
    VERBOSE_FLAG="--verbose"
else
    VERBOSE_FLAG=""
fi

# 根据架构设置目标CPU
case "${ARCH}" in
  "armv7")
    TARGET_CPU="arm"
    ARM_VERSION="7"
    ;;
  "arm64")
    TARGET_CPU="arm64"
    ARM_VERSION="8"
    ;;
  "x64")
    TARGET_CPU="x64"
    ;;
  *)
    TARGET_CPU="${ARCH}"
    ;;
esac

# 根据构建类型设置配置
if [ "${BUILD_TYPE}" = "debug" ]; then
  IS_DEBUG="true"
  VISIBILITY="hidden"
  BUILD_VARIANT="debug"
else
  IS_DEBUG="false"
  VISIBILITY="default"
  BUILD_VARIANT="release"
fi

# 构建额外的参数
EXTRA_ARGS=""

# 系统库设置
if [ "${USE_SYSTEM_LIBS}" = "true" ]; then
  EXTRA_ARGS="${EXTRA_ARGS} -Duse_system_libs=true"
else
  EXTRA_ARGS="${EXTRA_ARGS} -Duse_system_libs=false"
fi

# ARM特定优化
if [ ! -z "${ARM_VERSION}" ]; then
  EXTRA_ARGS="${EXTRA_ARGS} -Darm_version=${ARM_VERSION}"
fi

# 检查GN工具是否存在
if [ ! -f "./tools/gn" ]; then
  echo "错误: 找不到GN工具，请确保在Flutter Engine源代码目录中运行此脚本"
  exit 1
fi

# 构建GN命令
GN_COMMAND="./tools/gn gen ${OUTPUT_DIR} --no-goma --embedded-linux \
  --target-cpu=\"${TARGET_CPU}\" \
  --target-os=\"linux\" \
  --is-debug=\"${IS_DEBUG}\" \
  --visibility=\"${VISIBILITY}\" \
  --embedder-for-target \
  --no-lto \
  --flutter-engine-symbols=\"none\" \
  --enable-vulkan \
  --enable-fontconfig \
  --enable-texture-rectangle \
  --enable-skshaper \
  --flutter-build-mode=\"${BUILD_TYPE}\" \
  -Dflutter_runtime_mode=\"release\" \
  -Dskia_enable_gpu=\"true\" \
  -Dskia_use_egl=\"true\" \
  -Dskia_use_vulkan=\"true\" \
  -Dskia_use_fontconfig=\"true\" \
  -Dbuild_with_fuchsia=\"false\" \
  -Dskia_enable_skottie=\"true\" \
  -Dtarget_os=\"linux\" \
  ${EXTRA_ARGS}"

# 输出GN命令（如果启用详细模式）
if [ "${VERBOSE}" = "true" ]; then
  echo "执行GN命令:"
  echo "${GN_COMMAND}"
fi

# 执行GN配置
echo "执行GN配置..."
${GN_COMMAND}

# 检查配置是否成功
if [ $? -ne 0 ]; then
  echo "错误: GN配置失败"
  exit 1
fi

echo "✅ GN配置完成！"
echo "输出目录: ${OUTPUT_DIR}"
echo ""
echo "构建命令示例: ninja -C ${OUTPUT_DIR} flutter_engine libflutter_engine.so"
echo "使用多线程构建: ninja -j$(nproc) -C ${OUTPUT_DIR} flutter_engine libflutter_engine.so"