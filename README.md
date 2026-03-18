# Speed Booting and Speed for Loading Game and App
**Version: v2.0-EXTREME**

### Overview
This Magisk/KernelSU module is designed for the most aggressive speed optimizations on Android. It targets critical kernel parameters, virtual memory, I/O schedulers, and CPU/GPU governors to deliver professional-grade performance improvements for boot time and application/game loading speeds.

**WARNING: This is an EXTREME configuration. Use at your own risk.**

---

### Key Features
- **Extreme Boot Speed**: Disables all kernel debugging, tracing, and logging (printk/audit) to reduce CPU overhead during early boot.
- **Aggressive VM Tuning**: Optimizes `swappiness`, `vfs_cache_pressure`, and `min_free_kbytes` to keep apps in RAM and reduce disk access.
- **I/O Optimization**: Forces I/O schedulers to `none` or `noop` with enhanced `read_ahead` (512KB) for modern flash storage (UFS/eMMC).
- **Pro-Grade Scheduler**: Reduces task migration costs and latency to prioritize foreground apps and game processes.
- **GPU Boost**: Disables unnecessary Adreno/Mali throttling and forces high-performance power levels for smoother rendering.
- **FSTrim at Boot**: Automatically performs filesystem trim on `/data`, `/system`, and `/cache` to maintain peak storage performance.
- **Network Low-Latency**: Implements TCP BBR/Westwood and fast-open protocols for better online gaming stability.

### Installation
1. Download the latest `Speed-Boot-Load-v2.0-EXTREME.zip`.
2. Flash it via **Magisk** or **KernelSU**.
3. Reboot your device.

### Technical Details (No Gimmicks)
- **Swappiness**: 15 (Aggressively prioritizes RAM over Swap)
- **VFS Cache Pressure**: 40 (Aggressively caches filesystem metadata)
- **Read Ahead**: 512KB (Ideal for high-speed sequential data loading)
- **Sched Latency**: 5ms (Ultra-responsive task switching)
- **Noatime**: Remounts partitions with `noatime` to eliminate metadata write overhead.

---
**Author: kyytech**
