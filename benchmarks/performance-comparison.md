# Dell Inspiron 3650 — Linux Performance Comparison

This document tracks the performance of a customized Arch Linux installation on the original hardware, before and after backend optimization. The goal is to improve boot time and everyday responsiveness without sacrificing desktop functionality, security, or power management.

## System specifications

| Component | Baseline configuration |
|---|---|
| Computer | Dell Inspiron 3650 (2016) |
| CPU | Intel Core i3-6100, 3.70 GHz, 2 cores / 4 threads |
| Chipset | Intel H110 |
| RAM | 6 GB DDR3L (5.7 GiB usable; both slots populated) |
| Graphics | Intel HD Graphics 530 (integrated) |
| Storage | Western Digital WD10EZEX-75WN4A0, 1 TB SATA HDD (931.5 GiB) |
| Partition table | GPT; 1 GiB EFI, 4 GiB swap, 926.5 GiB ext4 root |
| Ethernet | Realtek RTL8111/8168/8411 family |
| Wi-Fi | Qualcomm Atheros QCA9565 (Dell DW1707) |
| BIOS | Dell 3.11.1, dated May 25, 2020 |
| OS | Arch Linux, x86_64 |
| Kernel | 7.3.11-arch1-2 for the idle baseline and latest boot diagnostics |
| Bootloader / initramfs | systemd-boot / mkinitcpio with systemd hook |
| Desktop | Xorg, customized dwm 6.8, st 0.9.3, custom C status monitor |
| Audio | PipeWire, WirePlumber |
| Power management | Suspend-to-idle (s2idle), disk-backed hibernation, screen locking |

No hardware upgrades have been installed as of the baseline. RAM and SSD upgrades are future possibilities and should be compared separately from software-only changes.

## Benchmark summary

Baseline measurements were collected in December 2026, after desktop customization and HDD expansion but before backend performance tuning. A dash means not yet measured. Improvement is intentionally blank until comparable measurements are available.

### Boot performance

Two pre-optimization boots were recorded. The latest is the working comparison baseline, while the earlier result illustrates natural variation and differences in system state, including a kernel update. Neither is an optimization result.

| Metric | Earlier boot | Latest baseline | After optimization | Improvement |
|---|---:|---:|---:|---:|
| Firmware | 7.931 s | 7.928 s | — | — |
| Bootloader | 3.746 s | 3.716 s | — | — |
| Kernel | 0.906 s | 0.909 s | — | — |
| Initramfs | 17.708 s | 6.601 s | — | — |
| Userspace | 22.206 s | 19.469 s | — | — |
| Total boot | 52.498 s | 38.624 s | — | — |
| Graphical target (userspace) | 22.200 s | 19.464 s | — | — |

The boot measurement excludes manual login and subsequent dwm startup. Reported component times are rounded independently.

### Idle resources

| Metric | Before | After | Improvement |
|---|---:|---:|---:|
| RAM used | 541 MiB | — | — |
| RAM available | 5.2 GiB | — | — |
| Completely free RAM | 3.2 GiB | — | — |
| Buffers/cache | 2.3 GiB | — | — |
| CPU idle | 98.62% | — | — |
| CPU non-idle (includes I/O wait) | 1.38% | — | — |
| CPU I/O wait | 0.13% | — | — |
| Swap used | 0 B | — | — |
| Running system services | 12 | — | — |
| Running user services | 13 | — | — |
| Idle disk utilization | Mostly inactive; observed bursts 0.10%, 4.20% | — | — |

Memory accounting categories are not strictly additive. Reclaimable filesystem cache is useful, especially on an HDD; reducing cache is not an optimization objective.

### CPU performance

Sysbench 1.0.20, prime limit 20,000, 30 seconds per run.

| Metric | Before | After | Improvement |
|---|---:|---:|---:|
| 1 thread | 505.43 events/s | — | — |
| 2 threads | 1,009.40 events/s | — | — |
| 4 threads | 1,613.95 events/s | — | — |
| 1-thread mean latency | 1.98 ms | — | — |
| 2-thread mean latency | 1.98 ms | — | — |
| 4-thread mean latency | 2.48 ms | — | — |

Baseline scaling: 2 threads achieve 2.00× single-thread throughput; 4 threads achieve 3.19×, or approximately 59.9% more throughput than 2 threads.

### Memory performance

Sysbench, 4 workers, local 64 MiB blocks, 30 seconds, sequential access.

| Metric | Before | After | Improvement |
|---|---:|---:|---:|
| Read throughput | 16,057.12 MiB/s (15.68 GiB/s) | — | — |
| Write throughput | 6,904.25 MiB/s (6.74 GiB/s) | — | — |
| Read mean operation latency | 15.94 ms | — | — |
| Write mean operation latency | 37.07 ms | — | — |

These are effective software throughput measurements, not theoretical DRAM bandwidth.

### Storage performance

fio 3.43, 4 GiB test file on ext4, direct I/O, one worker, queue depth 1. Sequential requests use 1 MiB blocks; random requests use 4 KiB blocks.

| Workload | Before bandwidth | Before IOPS | Before mean latency | Before max latency | Before disk utilization |
|---|---:|---:|---:|---:|---:|
| Sequential read | 176 MiB/s | 175 | 5.68 ms | 428 ms | 96.17% |
| Sequential write | 174 MiB/s | 174 | 5.73 ms | 165 ms | 94.51% |
| Random read | 556 KiB/s | 139 | 7.18 ms | 466 ms | 98.25% |
| Random write | 1,568 KiB/s | 392 | 2.50 ms | 569 ms | 95.05% |

| Metric | Before | After | Improvement |
|---|---:|---:|---:|
| Sequential read bandwidth | 176 MiB/s | — | — |
| Sequential write bandwidth | 174 MiB/s | — | — |
| Random read bandwidth | 556 KiB/s | — | — |
| Random write bandwidth | 1,568 KiB/s | — | — |
| Sequential read IOPS | 175 | — | — |
| Sequential write IOPS | 174 | — | — |
| Random read IOPS | 139 | — | — |
| Random write IOPS | 392 | — | — |
| Sequential read mean latency | 5.68 ms | — | — |
| Sequential write mean latency | 5.73 ms | — | — |
| Random read mean latency | 7.18 ms | — | — |
| Random write mean latency | 2.50 ms | — | — |
| Random read p95 completion latency | 12 ms | — | — |
| Random read p99 completion latency | 12 ms | — | — |

Direct I/O bypasses the Linux page cache, not necessarily the HDD's internal cache. Writes are synchronized at the end, not after each request. The sequential/random comparison also reflects the different request sizes, not merely seek latency.

### Compilation performance

Clean build of the customized dwm 6.8 source (three C compilation units and linking). No installation performed during the tests.

| Build | Before elapsed | After elapsed | Improvement |
|---|---:|---:|---:|
| `make -j1` | 1.152 s | — | — |
| `make -j2` | 0.871 s | — | — |
| `make -j4` | 0.890 s | — | — |

| Build | Before user CPU | Before system CPU |
|---|---:|---:|
| `-j1` | 1.012 s | 0.061 s |
| `-j2` | 1.045 s | 0.058 s |
| `-j4` | 1.093 s | 0.064 s |

Two jobs were fastest in this single set of tests; the 19 ms difference from four jobs is too small to establish a general advantage.

### Application startup

Elapsed time until X11 detects a matching visible window. Filesystem cache was not deliberately cleared.

| Application | Before runs (s) | Before mean | After mean | Improvement |
|---|---|---:|---:|---:|
| Thunar | 0.513, 0.518 | 0.516 s | — | — |
| Firefox (blank page) | 1.015, 1.020 | 1.018 s | — | — |
| VS Code (Welcome window) | 6.574, 6.555, 6.557 | 6.562 s | — | — |

Only two retained runs are available for Thunar and Firefox. VS Code initially timed out because the window class was incorrect; those runs are excluded. Its actual class is `com.microsoft.VSCode`, and the successful test waits for the Welcome window title, which may appear later than the first visible window. These measurements do not establish full application readiness or cold-start performance.

## Reproducing the benchmarks

Keep hardware, desktop configuration, benchmark versions and workload parameters consistent. Close unrelated applications, leave normal desktop services running, and let the system settle before testing. Run workloads individually. For final comparisons, repeat both baseline and optimized tests where possible, report medians and retain raw logs. Do not drop caches unless performing a separately labeled cold-cache test.

### Boot and idle

```sh
systemd-analyze
systemd-analyze blame --no-pager
systemd-analyze critical-chain
free -h
swapon --show
mpstat -P ALL 1 10
iostat -xz -y 1 10
ps -eo pid,comm,rss,%mem,%cpu --sort=-rss | head -n 20
systemctl list-units --type=service --state=running --no-pager
systemctl --user list-units --type=service --state=running --no-pager
```

### CPU and memory

```sh
for n in 1 2 4; do
    sysbench cpu --cpu-max-prime=20000 --threads="$n" --time=30 run
done
for op in read write; do
    sysbench memory --threads=4 --memory-block-size=64M \
        --memory-total-size=1T --memory-scope=local \
        --memory-oper="$op" --time=30 run
done
```

Allow cooling between runs. The memory test's 1 TiB limit is cumulative transfer volume, not allocated RAM.

### HDD

Run these commands in a dedicated test directory. The named test file is overwritten; do not substitute a raw disk device or an existing important file.

```sh
mkdir -p ~/benchmarks/storage
cd ~/benchmarks/storage
fio --name=seq-write --filename=storage-test.bin --size=4G --bs=1M --rw=write \
    --direct=1 --ioengine=psync --iodepth=1 --numjobs=1 --end_fsync=1 --group_reporting
fio --name=seq-read --filename=storage-test.bin --size=4G --bs=1M --rw=read \
    --direct=1 --ioengine=psync --iodepth=1 --numjobs=1 --group_reporting
fio --name=rand-read --filename=storage-test.bin --size=4G --bs=4k --rw=randread \
    --direct=1 --ioengine=psync --iodepth=1 --numjobs=1 --runtime=30 --time_based --group_reporting
fio --name=rand-write --filename=storage-test.bin --size=4G --bs=4k --rw=randwrite \
    --direct=1 --ioengine=psync --iodepth=1 --numjobs=1 --runtime=30 --time_based \
    --end_fsync=1 --group_reporting
# Remove only the generated test file after all four tests finish.
rm storage-test.bin
```

### Compilation

```sh
cd ~/src/dwm
for n in 1 2 4; do
    make clean && time make -j"$n"
done
```

Record the exact source revision and local modifications for future comparisons.

### Application startup (Bash)

Close the relevant application fully before each run, verify no matching visible window already exists, and close it again between repetitions. Discard timeouts. Use the same window match when retesting.

```bash
time { thunar >/dev/null 2>&1 &
    timeout 60s xdotool search --sync --onlyvisible --class '^thunar$' >/dev/null; }

time { firefox about:blank >/dev/null 2>&1 &
    timeout 60s xdotool search --sync --onlyvisible --class '^firefox$' >/dev/null; }

time { code --new-window >/dev/null 2>&1 &
    timeout 15s xdotool search --sync --onlyvisible --name 'Welcome - Visual Studio Code' >/dev/null; }
```

## Pre-optimization observations

- Latest boot: `ldconfig.service` took 12.380 s; `initrd-switch-root.service` took 1.873 s; early tmpfiles setup took 1.223 s; journal flush took 1.024 s. These are unit durations, not necessarily additive or on the critical path.
- Earlier boot: `man-db.service` took 94.862 s. Its vendor unit already specifies `Nice=19`, `IOSchedulingClass=idle`, and `IOSchedulingPriority=7`. The timer runs daily with a randomized delay of up to 12 hours and persistent catch-up. There is no evidence yet that it blocks boot.
- Idle desktop overhead is low. Xorg had approximately 89.4 MiB RSS; dwm 11.9 MiB; Flameshot 44.5 MiB. RSS can include shared pages.
- Random storage access and occasional high latency are more compelling bottlenecks than idle CPU or RAM consumption.
- The current boot diagnostics and earlier measurements reflect different boots; the first 100 journal lines do not establish the cause of the boot delay.

## Optimization log

| Date | Change | Reason | Validation / rollback |
|---|---|---|---|
| — | No backend optimization changes recorded yet | — | — |

## Post-optimization evaluation

Pending. Compare the same hardware first; record any future hardware upgrades as separate test configurations. For throughput and available capacity, improvement = `(after - before) / before × 100%`. For elapsed time, latency and resource consumption, reduction = `(before - after) / before × 100%`. For a zero baseline, report the absolute change instead. Do not treat lower filesystem cache, fewer services, or lower CPU idle percentage as inherently better.

Verify networking, audio, Bluetooth, screen locking, suspend, hibernation, and normal desktop operation after changes. Preserve recovery options. Results are preliminary single runs except where repeated application measurements are explicitly reported.
