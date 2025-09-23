

### 2025.9.23
1. fork from https://github.com/PionixPublic/yeti-yak-sdk kirkstone(branch) 54ce7638dc5cddcd39644a0e8de6923ac71463f3(hash)
2. setup 文件：将 repo 值从 “EVerest/meta-everest” 修改为 “EVerestSeek/meta-everest”，以及branch改为release/kirkstone/fork/2025.4.1


### 2025.9.25
1. 修改 build/conf/bblayers.conf 中的 BBLAYERS 参数，增加 meta-custom 层，用于自定义配置
2. 修改 local.conf
3. 新增 meta-custom 目录，用于自定义配置
4. 改成 git协议
```
remotes = [
    {"name": "yocto", "url": "git://git.yoctoproject.org"},
    {"name": "openembedded", "url": "git://git.openembedded.org"},
    {"name": "github", "url": "https://github.com"},
    {"name": "github-ssh", "url": "ssh://git@github.com"},
]
```
改成
```
remotes = [
    {"name": "yocto", "url": "git://git.yoctoproject.org"},
    {"name": "openembedded", "url": "git://git.openembedded.org"},
    {"name": "github", "url": "ssh://git@github.com"},
    {"name": "github-ssh", "url": "ssh://git@github.com"},
]
```