

#!/bin/bash

# 增加inotify手表限制
echo 1048576 | sudo tee /proc/sys/fs/inotify/max_user_watches

# 使用原始的oe-init-build-env脚本
. ../yeti-yak-sdk-source/poky/oe-init-build-env

# 确保使用64位架构
export MACHINE=raspberrypi4-64

# 运行bitbake命令
bitbake yeti-yak-image -c cleanall
bitbake yeti-yak-image


