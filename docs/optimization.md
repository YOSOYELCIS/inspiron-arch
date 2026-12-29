# System Optimization

The reference workstation is a 2016 Dell Inspiron 3650
with an Intel Core i3-6100, 6 GB DDR3L memory and a
1 TB WD Blue mechanical hard drive.

Optimizations were selected through system inspection,
benchmarking and practical desktop usage.

## Desktop Environment

- Lightweight Xorg and dwm environment
- Customized st terminal and application launchers
- Native C-based statusbar and shortcut utility
- Minimal unnecessary background services

## Memory Management

| Setting | Value |
|---|---|
| Zram capacity | 50% of available system RAM |
| Compression | ZSTD |
| Zram swap priority | 100 |
| Physical swap | 4 GiB on reference system |
| Physical swap priority | -1 on reference system |
| Swappiness | 133 |
| Zswap | Disabled |

Zram provides higher-priority compressed swap.
Physical swap remains available as a lower-priority
fallback when configured.

The reference system provides approximately 2.8 GiB
of logical zram capacity.

## Storage

| Setting | Configuration |
|---|---|
| HDD scheduler | BFQ |
| HDD read-ahead | 1024 KiB |
| Root filesystem | ext4 |
| Root mount option | noatime |
| SSD maintenance | Conditional periodic TRIM |

Rotational-storage rules exclude non-rotational drives.
TRIM detection excludes virtual block devices such as
zram.

## CPU and Power Management

- Intel P-state CPU frequency management
- Balanced performance energy preference
- Existing CPU security mitigations retained
- S2idle suspension workaround for the Inspiron
- Hibernation supported on the reference configuration

CPU tuning was evaluated through benchmarking.
More aggressive energy preferences did not demonstrate
a meaningful performance improvement in our tests.

## Kernel and Boot

- UEFI systemd-boot
- Systemd-based initramfs
- Hardware autodetection for the default image
- Integrated CPU microcode hook
- Default and fallback initramfs images
- One-second boot menu timeout

The fallback image omits hardware autodetection to
include a broader selection of drivers.

## Reference Measurements

| Metric | Recorded result |
|---|---|
| Baseline idle memory | 541 MiB |
| Baseline idle CPU time | 98.62% |
| Initial recorded boot | 52.498 seconds |
| Later recorded boot | 25.070 seconds |
| Sequential HDD read | 176 MiB/s |
| Sequential HDD write | 174 MiB/s |

Boot measurements were collected under different
package-update conditions and should not be interpreted
as a controlled comparison of optimization alone.

## Additional Results

- [Original hardware benchmarks](../benchmarks/original-hardware.md)
- [Performance comparison](../benchmarks/performance-comparison.md)

These configurations reflect the original reference
hardware and are not universal recommendations for
every Linux system.
