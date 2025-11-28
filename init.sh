

. ../yeti-yak-sdk-source/poky/oe-init-build-env

# 确保使用64位架构
export MACHINE=raspberrypi4-64

bitbake yeti-yak-image -c cleanall
bitbake yeti-yak-image