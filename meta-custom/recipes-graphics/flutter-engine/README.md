# Flutter Engine for Yocto Project

本目录包含用于在Yocto Project中构建和集成Flutter Engine的recipes文件。

## 文件说明

- `flutter-engine.inc`: 包含Flutter Engine的通用配置和依赖项
- `flutter-engine_git.bb`: 主构建文件，定义如何获取和构建Flutter Engine
- `files/build-flutter-engine.sh`: 用于配置和构建Flutter Engine的脚本

## 依赖项

Flutter Engine依赖以下组件：

- libglvnd - OpenGL支持
- vulkan-loader - Vulkan图形API支持
- libx11 - X11窗口系统支持
- fontconfig - 字体配置
- libpng, libjpeg-turbo - 图像格式支持
- harfbuzz - 文本渲染
- libdrm - 直接渲染管理器
- libxkbcommon - 键盘输入支持
- freetype - 字体渲染
- zlib - 压缩库
- ninja-native, gn-native, clang-native - 构建工具

## 配置选项

主要配置选项：

- `FLUTTER_ENGINE_VERSION`: Flutter Engine的版本号（默认为3.19.6）
- `default_buildtype`: 构建类型（debug或release，默认为release）
- `default_arch_config()`: 根据TARGET_ARCH自动选择适当的架构配置

## 安装内容

构建完成后，将安装以下内容：

- `${libdir}/libflutter_engine.so` - Flutter Engine主库
- `${includedir}/flutter/` - Flutter Embedder API头文件
- `${datadir}/flutter/icudtl.dat` - ICU数据文件（用于国际化支持）

## 使用方法

在其他recipes中依赖Flutter Engine：

```bitbake
DEPENDS += "flutter-engine"
RDEPENDS_${PN} += "flutter-engine"
```

链接Flutter Engine：

```cmake
target_link_libraries(your_app PRIVATE flutter_engine)
target_include_directories(your_app PRIVATE ${includedir}/flutter)
```

## 注意事项

1. Flutter Engine构建需要大量磁盘空间和内存
2. 确保系统安装了所有必要的构建工具
3. 对于交叉编译，确保设置了正确的TARGET_ARCH