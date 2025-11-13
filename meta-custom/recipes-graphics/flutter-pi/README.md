# Flutter-Pi 集成指南

本指南说明如何在 Yeti-Yak SDK 中集成和使用 flutter-pi。

## 什么是 Flutter-Pi

Flutter-Pi 是一个为树莓派优化的 Flutter Engine 嵌入器，允许在树莓派上运行 Flutter 应用程序，无需完整的 Android 或 iOS 环境。

## 已完成的工作

我们已经在 meta-custom 层中添加了 flutter-pi 的支持，包括：

1. 创建了 flutter-pi 的 recipe 文件
2. 配置了必要的依赖项
3. 添加了 systemd 服务支持
4. 更新了构建配置以包含 flutter-pi

## 构建包含 Flutter-Pi 的镜像

### 步骤 1: 初始化 SDK

如果您尚未初始化 SDK，请按照以下步骤操作：

```bash
cd yeti-yak/yeti-yak-sdk
./setup --init
```

### 步骤 2: 配置环境

```bash
source ../yeti-yak-sdk-source/poky/oe-init-build-env
```

### 步骤 3: 构建镜像

```bash
bitbake yeti-yak-image
```

构建完成后，镜像将包含 flutter-pi 及其所有依赖项。

## 部署 Flutter 应用

### 步骤 1: 构建 Flutter 应用

在您的 Flutter 项目目录中，运行以下命令来构建可在树莓派上运行的应用：

```bash
flutter build bundle --target-platform linux-arm64
```

### 步骤 2: 部署应用到目标设备

将生成的 bundle 目录复制到树莓派上的 `/opt/flutter-app` 目录：

```bash
scp -r build/flutter_assets pi@your-device-ip:/opt/flutter-app/
```

### 步骤 3: 启动 Flutter-Pi 服务

在目标设备上，运行以下命令启动 flutter-pi 服务：

```bash
sudo systemctl start flutter-pi.service
```

要使服务在启动时自动运行，请启用该服务：

```bash
sudo systemctl enable flutter-pi.service
```

## 配置 Flutter-Pi

flutter-pi 的配置文件位于 `/etc/flutter-pi/config.json`。您可以根据需要修改以下选项：

- `render_driver`: 渲染驱动程序（"gl" 或 "drm"）
- `enable_mouse_cursor`: 是否启用鼠标光标
- `default_font_family`: 默认字体家族
- `vsync`: 是否启用垂直同步
- `text_scale_factor`: 文本缩放因子

## 故障排除

### 常见问题

1. **Flutter 应用无法启动**
   - 确保 `/opt/flutter-app` 目录包含正确的 Flutter 构建产物
   - 检查 flutter-pi 服务状态：`systemctl status flutter-pi.service`
   - 查看日志：`journalctl -u flutter-pi.service`

2. **图形显示问题**
   - 确保已正确配置图形驱动程序
   - 检查是否启用了必要的内核模块

3. **性能问题**
   - 尝试禁用 vsync 以提高性能
   - 确保使用了发布版本的 Flutter 应用

## 参考资料

- Flutter-Pi GitHub 仓库: [https://github.com/ardera/flutter-pi](https://github.com/ardera/flutter-pi)
- Flutter 官方文档: [https://flutter.dev/docs](https://flutter.dev/docs)
- Yocto Project 文档: [https://docs.yoctoproject.org](https://docs.yoctoproject.org)