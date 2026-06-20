#!/usr/bin/env bash
set -euo pipefail

###############################################################################
# ABK 自定义外部模块 - Mi15 内核优化
# 阶段: after_patch
# 作用: 将预编译的内核模块和 KSU/Magisk module 脚本注入 AnyKernel3 打包
###############################################################################

# ABK 执行 setup.sh 时 cwd 是模块仓库根目录
MODULE_ROOT="$PWD"

echo "===== Mi15 Kernel Opt ABK Module ====="
echo "MODULE_ROOT: $MODULE_ROOT"
echo "ANYKERNEL3: ${ANYKERNEL3:-未设置}"
echo "STAGE: ${CUSTOM_EXTERNAL_MODULE_STAGE:-未设置}"

if [ -z "${ANYKERNEL3:-}" ] || [ ! -d "$ANYKERNEL3" ]; then
  echo "::error::ANYKERNEL3 目录不存在: ${ANYKERNEL3:-未设置}"
  exit 1
fi

MODULES_DEST="$ANYKERNEL3/modules"
mkdir -p "$MODULES_DEST/system/lib/modules"

# 复制 .ko 文件
echo "复制内核模块..."
ko_count=0
for ko in "$MODULE_ROOT"/system/lib/modules/*.ko; do
  [ -f "$ko" ] || continue
  echo "  -> $(basename "$ko")"
  cp "$ko" "$MODULES_DEST/system/lib/modules/"
  ko_count=$((ko_count + 1))
done
echo "已复制 $ko_count 个内核模块"
ls -la "$MODULES_DEST/system/lib/modules/"

# 复制 post-fs-data.sh (AK3 的 do_modules systemless 模式下
# 会自动重命名为 post-fs-data.2.sh，用自己的 post-fs-data.sh 做版本检测)
if [ -f "$MODULE_ROOT/post-fs-data.sh" ]; then
  echo "复制 post-fs-data.sh..."
  cp "$MODULE_ROOT/post-fs-data.sh" "$MODULES_DEST/"
fi

# 复制 service.sh 到 modules 根目录 (systemless helper 会保留)
if [ -f "$MODULE_ROOT/service.sh" ]; then
  echo "复制 service.sh..."
  cp "$MODULE_ROOT/service.sh" "$MODULES_DEST/"
fi

echo "===== Mi15 Kernel Opt 注入完毕 ====="