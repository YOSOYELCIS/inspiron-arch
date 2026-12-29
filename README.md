# Inspiron Arch Linux Workstation

A personal project focused on restoring a 2016 Dell Inspiron 3650 and manually building a lightweight, customized Arch Linux development environment.

The objective is to maximize functionality while minimizing system overhead, with an emphasis on performance, customization and reproducibility.

This repository contains custom configurations, source code, patches, benchmarks and automated restoration scripts rather than complete software packages.

## Goals

- Minimal operating system overhead
- Custom C-based window management
- Reproducible system configuration
- Hardware performance benchmarking and optimization
- Hands-on Linux system administration
- Automated system deployment and verification

## Features

- Custom dwm window manager, st terminal and dmenu
- C-based system status bar and keyboard shortcut utility
- Lightweight graphical development environment
- Customized memory, storage and boot configurations
- Hardware-aware installation profiles
- Modular Bash restoration framework
- Configuration backups and initramfs recovery mechanisms
- Automated installation verification

## Reference Hardware

| Component | Original specification |
|---|---|
| System | Dell Inspiron 3650 (2016) |
| CPU | Intel Core i3-6100 |
| Graphics | Intel HD Graphics 530 |
| Memory | 6 GB DDR3L |
| Storage | 1 TB WD Blue HDD |
| Operating System | Arch Linux |
| Window Manager | Custom dwm |

## Installation

The restoration framework requires an existing, bootable Arch Linux installation, internet connectivity, Git and a regular user with sudo privileges.

It does not partition drives or install Arch Linux itself.

### Clone the repository

```bash
git clone https://github.com/YOSOYELCIS/inspiron-arch.git
cd inspiron-arch
```

### Preview installation

```bash
./setup.sh --general --dry-run
```

For the Dell Inspiron 3650:

```bash
./setup.sh --inspiron --dry-run
```

### Installation profiles

| Profile | Description |
|---|---|
| `--general` | General Arch Linux workstation configuration |
| `--inspiron` | Includes Inspiron-specific hardware and performance optimizations |
| `--dry-run` | Previews deployment without applying changes |
| `--help` | Displays available arguments |

### Deployment

Once validated in a test environment, deployment can be performed using the selected profile:

```bash
./setup.sh --general
```

Or, on supported Inspiron hardware:

```bash
./setup.sh --inspiron
```

The installer handles package installation, source compilation, configuration deployment, service initialization settings, system optimizations and verification.

**Warning:** The restoration framework is currently under development. Both profiles have passed dry-run verification on the reference system, but clean-system deployment and recovery testing remain pending. Test in a virtual machine before using on a production system.

## Repository Structure

| Directory | Purpose |
|---|---|
| `benchmarks/` | Hardware and performance measurements |
| `docs/` | Technical documentation |
| `dotfiles/` | User and desktop configurations |
| `packages/` | Installed package inventories |
| `programs/` | Custom C programs |
| `scripts/` | Automated restoration modules |
| `suckless/` | Source patches, configurations and pinned upstream commits |
| `system/` | System-wide configurations and boot templates |

## Performance

Hardware benchmarks and optimization results:

- [Original hardware benchmarks](benchmarks/original-hardware.md)
- [Performance comparison](benchmarks/performance-comparison.md)

## Verification Status

| Test | Result |
|---|---|
| General profile | 121/121 applicable checks passed |
| Inspiron profile | 129/129 checks passed |
| Bash syntax validation | 11/11 scripts passed |
| Clean virtual machine deployment | Pending |
| Recovery testing | Pending |

## Project Status

- [x] Manual Arch Linux installation
- [x] Custom desktop environment
- [x] Hardware benchmarking
- [x] Software and system optimization
- [x] Configuration backup
- [x] Automated restoration framework
- [x] Dry-run verification
- [x] Static analysis
- [x] Clean-system deployment testing
- [x] Hardware upgrades and subsequent benchmarking

This project remains an ongoing experiment in Linux customization, system performance and deployment automation.

## Documentation

- [Installation](docs/installation.md)
- [Restoration architecture](docs/architecture.md)
- [System optimization](docs/optimization.md)
- [Backup and recovery](docs/recovery.md)
- [Testing and verification](docs/testing.md)
