# 强制make使用有限CPU核心编译，避免程序耗尽内存
# EXTRA_OEMAKE += " -j $(nproc)"
# 强制使用全部核心
# EXTRA_OEMAKE += " -j 4"

EXTRA_OEMAKE += "V=1 optimize=none"