#!/system/bin/sh

MODDIR=${0%/*}

# 等待系统启动完成
until [ -d /sys/module ]; do
    sleep 1
done

# 检查是否为小米 15 系列 (kernel 6.6)
KERNEL_VERSION=$(uname -r)
if ! echo "$KERNEL_VERSION" | grep -q "6.6"; then
    echo "[Mi15Opt] 警告：内核版本不是 6.6，当前版本：$KERNEL_VERSION"
    exit 0
fi

# 移除可能已加载的模块 (如果存在)
rmmod binder_prio 2>/dev/null
rmmod kshrink_slabd 2>/dev/null
rmmod mi_rmap_efficiency 2>/dev/null
rmmod mi_async_reclaim 2>/dev/null

sleep 1

# 加载内核模块
echo "[Mi15Opt] 正在加载内核模块..."

insmod $MODDIR/system/lib/modules/binder_prio.ko 2>/dev/null && \
    echo "[Mi15Opt] binder_prio.ko 加载成功" || \
    echo "[Mi15Opt] binder_prio.ko 加载失败"

insmod $MODDIR/system/lib/modules/kshrink_slabd.ko 2>/dev/null && \
    echo "[Mi15Opt] kshrink_slabd.ko 加载成功" || \
    echo "[Mi15Opt] kshrink_slabd.ko 加载失败"

insmod $MODDIR/system/lib/modules/mi_rmap_efficiency.ko 2>/dev/null && \
    echo "[Mi15Opt] mi_rmap_efficiency.ko 加载成功" || \
    echo "[Mi15Opt] mi_rmap_efficiency.ko 加载失败"

insmod $MODDIR/system/lib/modules/mi_async_reclaim.ko 2>/dev/null && \
    echo "[Mi15Opt] mi_async_reclaim.ko 加载成功" || \
    echo "[Mi15Opt] mi_async_reclaim.ko 加载失败"

echo "[Mi15Opt] 内核模块加载完成"
