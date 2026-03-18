#!/system/bin/sh

MODDIR="${0%/*}"

echo 0 > /proc/sys/kernel/audit_enabled 2>/dev/null
echo "0 0 0 0" > /proc/sys/kernel/printk 2>/dev/null
echo 0 > /proc/sys/kernel/printk_ratelimit 2>/dev/null
echo 0 > /proc/sys/kernel/printk_ratelimit_burst 2>/dev/null

echo 0 > /proc/sys/kernel/panic_on_oops 2>/dev/null
echo 0 > /proc/sys/kernel/panic 2>/dev/null
echo 0 > /proc/sys/kernel/hung_task_timeout_secs 2>/dev/null
echo 0 > /proc/sys/kernel/softlockup_panic 2>/dev/null
echo 0 > /proc/sys/kernel/soft_watchdog 2>/dev/null
[ -e /proc/sys/kernel/watchdog ] && echo 0 > /proc/sys/kernel/watchdog 2>/dev/null
[ -e /proc/sys/kernel/nmi_watchdog ] && echo 0 > /proc/sys/kernel/nmi_watchdog 2>/dev/null

if [ -d /sys/kernel/tracing ]; then
  echo 0 > /sys/kernel/tracing/tracing_on 2>/dev/null
  echo nop > /sys/kernel/tracing/current_tracer 2>/dev/null
fi
if [ -d /sys/kernel/debug/tracing ]; then
  echo 0 > /sys/kernel/debug/tracing/tracing_on 2>/dev/null
  echo nop > /sys/kernel/debug/tracing/current_tracer 2>/dev/null
fi
echo 0 > /proc/sys/kernel/sched_debug 2>/dev/null

echo 200 > /proc/sys/vm/dirty_expire_centisecs 2>/dev/null
echo 100 > /proc/sys/vm/dirty_writeback_centisecs 2>/dev/null

echo 64 > /proc/sys/kernel/random/read_wakeup_threshold 2>/dev/null
echo 896 > /proc/sys/kernel/random/write_wakeup_threshold 2>/dev/null
echo 256 > /proc/sys/kernel/random/urandom_min_reseed_secs 2>/dev/null

log -t "SpeedBootLoad" "post-fs-data EXTREME applied"
