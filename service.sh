#!/system/bin/sh

MODDIR="${0%/*}"

while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 1
done
sleep 5

echo 15 > /proc/sys/vm/swappiness 2>/dev/null
echo 40 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
echo 25 > /proc/sys/vm/dirty_ratio 2>/dev/null
echo 8 > /proc/sys/vm/dirty_background_ratio 2>/dev/null
echo 250 > /proc/sys/vm/dirty_expire_centisecs 2>/dev/null
echo 100 > /proc/sys/vm/dirty_writeback_centisecs 2>/dev/null
echo 0 > /proc/sys/vm/page-cluster 2>/dev/null
echo 1 > /proc/sys/vm/compact_unevictable_allowed 2>/dev/null
echo 16384 > /proc/sys/vm/min_free_kbytes 2>/dev/null
echo 10 > /proc/sys/vm/stat_interval 2>/dev/null
echo 0 > /proc/sys/vm/laptop_mode 2>/dev/null

for queue in /sys/block/*/queue; do
  device=$(echo "$queue" | sed 's|/sys/block/||;s|/queue||')
  case "$device" in ram*|loop*) continue ;; esac

  if [ "$device" != "${device#zram}" ]; then
    echo 0 > "$queue/iostats" 2>/dev/null
    echo 0 > "$queue/add_random" 2>/dev/null
    echo 0 > "$queue/rotational" 2>/dev/null
    echo 4 > "$queue/read_ahead_kb" 2>/dev/null
    echo 2 > "$queue/rq_affinity" 2>/dev/null
    continue
  fi

  echo 512 > "$queue/read_ahead_kb" 2>/dev/null
  [ -e "$queue/nr_requests" ] && echo 128 > "$queue/nr_requests" 2>/dev/null
  echo 0 > "$queue/iostats" 2>/dev/null
  echo 0 > "$queue/rotational" 2>/dev/null
  echo 0 > "$queue/add_random" 2>/dev/null
  echo 2 > "$queue/rq_affinity" 2>/dev/null
  [ -e "$queue/nomerges" ] && echo 1 > "$queue/nomerges" 2>/dev/null
  [ -e "$queue/scheduler" ] && {
    echo "none" > "$queue/scheduler" 2>/dev/null || \
    echo "noop" > "$queue/scheduler" 2>/dev/null
  }
done

echo 250000 > /proc/sys/kernel/sched_migration_cost_ns 2>/dev/null
echo 500000 > /proc/sys/kernel/sched_min_granularity_ns 2>/dev/null
echo 1000000 > /proc/sys/kernel/sched_wakeup_granularity_ns 2>/dev/null
echo 5000000 > /proc/sys/kernel/sched_latency_ns 2>/dev/null
echo 128 > /proc/sys/kernel/sched_nr_migrate 2>/dev/null
echo 990000 > /proc/sys/kernel/sched_rt_runtime_us 2>/dev/null
echo 1 > /proc/sys/kernel/sched_child_runs_first 2>/dev/null
echo 1 > /proc/sys/kernel/sched_autogroup_enabled 2>/dev/null

for cpu in /sys/devices/system/cpu/cpu[0-9]*; do
  [ -d "$cpu/cpufreq" ] || continue
  if [ -e "$cpu/cpufreq/scaling_governor" ]; then
    echo "schedutil" > "$cpu/cpufreq/scaling_governor" 2>/dev/null || \
    echo "interactive" > "$cpu/cpufreq/scaling_governor" 2>/dev/null
  fi
  if [ -e "$cpu/cpufreq/schedutil/up_rate_limit_us" ]; then
    echo 250 > "$cpu/cpufreq/schedutil/up_rate_limit_us" 2>/dev/null
  fi
  if [ -e "$cpu/cpufreq/schedutil/down_rate_limit_us" ]; then
    echo 15000 > "$cpu/cpufreq/schedutil/down_rate_limit_us" 2>/dev/null
  fi
  if [ -e "$cpu/cpufreq/schedutil/hispeed_freq" ]; then
    cat "$cpu/cpufreq/cpuinfo_max_freq" > "$cpu/cpufreq/schedutil/hispeed_freq" 2>/dev/null
  fi
  if [ -d "$cpu/cpufreq/interactive" ]; then
    echo 250 > "$cpu/cpufreq/interactive/min_sample_time" 2>/dev/null
    echo 15000 > "$cpu/cpufreq/interactive/timer_rate" 2>/dev/null
    echo "80 1800000:90" > "$cpu/cpufreq/interactive/target_loads" 2>/dev/null
    echo 10000 > "$cpu/cpufreq/interactive/above_hispeed_delay" 2>/dev/null
    cat "$cpu/cpufreq/cpuinfo_max_freq" > "$cpu/cpufreq/interactive/hispeed_freq" 2>/dev/null
  fi
done

[ -e /sys/module/cpu_boost/parameters/input_boost_enabled ] && echo 1 > /sys/module/cpu_boost/parameters/input_boost_enabled 2>/dev/null
[ -e /sys/module/cpu_boost/parameters/input_boost_ms ] && echo 150 > /sys/module/cpu_boost/parameters/input_boost_ms 2>/dev/null
[ -e /proc/sys/kernel/sched_boost ] && echo 1 > /proc/sys/kernel/sched_boost 2>/dev/null

if [ -d /dev/stune ]; then
  echo 40 > /dev/stune/foreground/schedtune.boost 2>/dev/null
  echo 1 > /dev/stune/foreground/schedtune.prefer_idle 2>/dev/null
  echo 60 > /dev/stune/top-app/schedtune.boost 2>/dev/null
  echo 1 > /dev/stune/top-app/schedtune.prefer_idle 2>/dev/null
fi

if [ -d /dev/cpuset ]; then
  echo "0-7" > /dev/cpuset/top-app/cpus 2>/dev/null
  echo "0-7" > /dev/cpuset/foreground/cpus 2>/dev/null
  echo "0-3" > /dev/cpuset/background/cpus 2>/dev/null
  echo "0-3" > /dev/cpuset/system-background/cpus 2>/dev/null
fi

if [ -d /sys/class/kgsl/kgsl-3d0 ]; then
  echo 1 > /sys/class/kgsl/kgsl-3d0/force_clk_on 2>/dev/null
  echo 1 > /sys/class/kgsl/kgsl-3d0/force_bus_on 2>/dev/null
  echo 1 > /sys/class/kgsl/kgsl-3d0/force_rail_on 2>/dev/null
  echo 1 > /sys/class/kgsl/kgsl-3d0/force_no_nap 2>/dev/null
  echo 50 > /sys/class/kgsl/kgsl-3d0/idle_timer 2>/dev/null
  echo 0 > /sys/class/kgsl/kgsl-3d0/default_pwrlevel 2>/dev/null
  [ -e /sys/module/adreno_idler/parameters/adreno_idler_active ] && echo N > /sys/module/adreno_idler/parameters/adreno_idler_active 2>/dev/null
fi

for gpu in /sys/devices/platform/*/mali.0; do
  [ -d "$gpu" ] || continue
  [ -e "$gpu/dvfs" ] && echo 1 > "$gpu/dvfs" 2>/dev/null
  if [ -e "$gpu/highspeed_clock" ] && [ -e "$gpu/max_clock" ]; then
    cat "$gpu/max_clock" > "$gpu/highspeed_clock" 2>/dev/null
  fi
  [ -e "$gpu/highspeed_load" ] && echo 50 > "$gpu/highspeed_load" 2>/dev/null
done

echo 1 > /proc/sys/net/ipv4/tcp_low_latency 2>/dev/null
echo 0 > /proc/sys/net/ipv4/tcp_slow_start_after_idle 2>/dev/null
echo 20 > /proc/sys/net/ipv4/tcp_keepalive_time 2>/dev/null
echo 3 > /proc/sys/net/ipv4/tcp_keepalive_intvl 2>/dev/null
echo 3 > /proc/sys/net/ipv4/tcp_keepalive_probes 2>/dev/null
echo 10 > /proc/sys/net/ipv4/tcp_fin_timeout 2>/dev/null
echo 1 > /proc/sys/net/ipv4/tcp_syn_retries 2>/dev/null
echo 1 > /proc/sys/net/ipv4/tcp_synack_retries 2>/dev/null
echo "4096 87380 6291456" > /proc/sys/net/ipv4/tcp_rmem 2>/dev/null
echo "4096 65536 6291456" > /proc/sys/net/ipv4/tcp_wmem 2>/dev/null
echo 6291456 > /proc/sys/net/core/rmem_max 2>/dev/null
echo 6291456 > /proc/sys/net/core/wmem_max 2>/dev/null
echo 2000 > /proc/sys/net/core/netdev_max_backlog 2>/dev/null
echo 300000 > /proc/sys/net/core/netdev_budget 2>/dev/null
echo "bbr" > /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null || \
echo "westwood" > /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null
echo 3 > /proc/sys/net/ipv4/tcp_fastopen 2>/dev/null

[ -e /sys/kernel/mm/uksm/run ] && echo 0 > /sys/kernel/mm/uksm/run 2>/dev/null
[ -e /sys/kernel/mm/ksm/run ] && echo 0 > /sys/kernel/mm/ksm/run 2>/dev/null
[ -e /sys/kernel/mm/transparent_hugepage/enabled ] && echo never > /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null
[ -e /sys/kernel/mm/transparent_hugepage/defrag ] && echo never > /sys/kernel/mm/transparent_hugepage/defrag 2>/dev/null

if [ -e /sys/module/lowmemorykiller/parameters/minfree ]; then
  echo "18432,23040,27648,32256,55296,110592" > /sys/module/lowmemorykiller/parameters/minfree 2>/dev/null
  [ -e /sys/module/lowmemorykiller/parameters/enable_adaptive_lmk ] && echo 1 > /sys/module/lowmemorykiller/parameters/enable_adaptive_lmk 2>/dev/null
fi

for ctf in /sys/devices/system/cpu/cpu*/core_ctl/enable; do
  [ -e "$ctf" ] && echo 0 > "$ctf" 2>/dev/null
done
[ -e /sys/module/msm_thermal/core_control/enabled ] && echo 0 > /sys/module/msm_thermal/core_control/enabled 2>/dev/null
[ -e /sys/module/msm_thermal/parameters/enabled ] && echo N > /sys/module/msm_thermal/parameters/enabled 2>/dev/null

setprop debug.atrace.tags.enableflags 0 2>/dev/null
setprop dalvik.vm.dex2oat-threads $(nproc) 2>/dev/null
setprop dalvik.vm.image-dex2oat-threads $(nproc) 2>/dev/null
setprop dalvik.vm.boot-dex2oat-threads $(nproc) 2>/dev/null
setprop debug.hwui.renderer skiagl 2>/dev/null
setprop debug.renderengine.backend skiaglthreaded 2>/dev/null
setprop debug.sf.hw 1 2>/dev/null

settings put global window_animation_scale 0.5 2>/dev/null
settings put global transition_animation_scale 0.5 2>/dev/null
settings put global animator_duration_scale 0.5 2>/dev/null

for mp in $(mount | grep -E "ext4|f2fs|erofs" | awk '{print $3}'); do
  mount -o remount,noatime,nodiratime "$mp" 2>/dev/null
done

for f2fs_sysfs in /sys/fs/f2fs/*; do
  [ -d "$f2fs_sysfs" ] || continue
  echo 0 > "$f2fs_sysfs/gc_urgent" 2>/dev/null
  echo 60 > "$f2fs_sysfs/cp_interval" 2>/dev/null
  echo 20 > "$f2fs_sysfs/ram_thresh" 2>/dev/null
  echo 1 > "$f2fs_sysfs/trim_sections" 2>/dev/null
done

[ -e /sys/module/workqueue/parameters/power_efficient ] && echo N > /sys/module/workqueue/parameters/power_efficient 2>/dev/null
if [ -e /sys/kernel/debug/sched_features ]; then
  echo NO_GENTLE_FAIR_SLEEPERS > /sys/kernel/debug/sched_features 2>/dev/null
  echo NEXT_BUDDY > /sys/kernel/debug/sched_features 2>/dev/null
fi

vold_trim=$(getprop vold.post_trim)
[ "$vold_trim" != "1" ] && {
  fstrim /data 2>/dev/null
  fstrim /system 2>/dev/null
  fstrim /cache 2>/dev/null
  setprop vold.post_trim 1
}

sync
echo 3 > /proc/sys/vm/drop_caches 2>/dev/null
echo 1 > /proc/sys/vm/compact_memory 2>/dev/null

log -t "SpeedBootLoad" "service.sh EXTREME applied - final"
