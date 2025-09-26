# 强制make使用有限CPU核心编译，避免程序耗尽内存
# 强制使用全部核心
EXTRA_OEMAKE += " -j $(nproc)"
