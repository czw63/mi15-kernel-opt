#!/system/bin/sh

MODDIR=${0%/*}

# 等待 boot_completed
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 1
done

sleep 5

echo "[Mi15Opt] 开始系统优化..."

# 获取内存大小 (MB)
memsize=$(expr $(grep MemTotal /proc/meminfo | awk '{print $2}') / 1024)

# VM 参数优化
kernel_vm_param=/proc/sys/vm

# 16GB+ 内存设备优化
if [ $memsize -gt 12288 ]; then
    echo 800 > $kernel_vm_param/extfrag_threshold 2>/dev/null
    echo 0 > $kernel_vm_param/compact_unevictable_allowed 2>/dev/null
    echo "[Mi15Opt] 已应用 16GB 内存优化参数"
fi

# 禁用 OOM dump Task Info (减少卡顿)
echo 0 > $kernel_vm_param/oom_dump_tasks 2>/dev/null

# IO 调度器优化 (针对 SSD)
sda_iosched=/sys/block/sda/queue/iosched
if [ -d "$sda_iosched" ]; then
    echo 4 > $sda_iosched/read_expire 2>/dev/null
    echo 8 > $sda_iosched/write_expire 2>/dev/null
    echo 126 > $sda_iosched/async_depth 2>/dev/null
    echo 200 > $sda_iosched/prio_aging_expire 2>/dev/null
    echo 256 > $sda_iosched/io_threshold 2>/dev/null
    echo "[Mi15Opt] 已应用 IO 调度器优化"
fi

# F2FS 检查点线程优先级优化
f2fs_sysfs=/dev/sys/fs/by-name/userdata
if [ -d "$f2fs_sysfs" ]; then
    echo "rt,3" > $f2fs_sysfs/ckpt_thread_ioprio 2>/dev/null
    echo "[Mi15Opt] 已应用 F2FS 优化"
fi

echo "[Mi15Opt] 系统优化完成"
