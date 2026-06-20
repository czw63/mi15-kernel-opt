# Mi15 Kernel Opt - ABK External Module

小米 15 系列内核优化模块，通过 ABK 自定义外部模块功能集成到 AnyKernel3 打包流程。

## 文件结构

```
├── setup.sh              # ABK 入口脚本 (after_patch 阶段)
├── module.conf           # ABK 模块元信息
├── post-fs-data.sh       # 内核模块加载脚本 (insmod)
├── service.sh            # 系统优化参数 (boot_completed 后)
├── system/
│   └── lib/
│       └── modules/
│           ├── binder_prio.ko        # Binder 优先级调度
│           ├── kshrink_slabd.ko      # 内存收缩优化
│           ├── mi_rmap_efficiency.ko # 反向映射效率
│           └── mi_async_reclaim.ko   # 异步内存回收
```

## 使用方式

在 ABK 构建时填入自定义外部模块：

```
https://github.com/czw63/mi15-kernel-opt;after_patch
```

⚠️ 重要：这些 .ko 是预编译好的二进制文件，必须确保编译时使用的内核版本与你通过 ABK 编译出的内核版本一致（vermagic 匹配），否则模块不会加载。

## 模块功能

| 模块 | 功能 |
|------|------|
| binder_prio | 提升 Top 应用和 WMShell 的 Binder 优先级 |
| kshrink_slabd | 异步内存回收，优化桌面和前台应用内存分配 |
| mi_rmap_efficiency | 优化页面回收效率，减少误回收 |
| mi_async_reclaim | 改善内存回收锁争用 (12GB 设备受益) |
| IO 调度器 (service.sh) | 针对 SSD 优化 read/write expire 和 async depth |

## 适用条件

- 小米 15 系列 / HyperOS 3.0+
- 内核版本 6.6
- 内存 12GB+