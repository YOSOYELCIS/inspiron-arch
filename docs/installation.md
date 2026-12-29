# Installation

## Prerequisites

- Existing bootable x86-64 Arch Linux installation
- Internet connectivity
- Git and sudo
- Regular user account with administrative privileges
- Sufficient storage for packages and source compilation

The restoration framework does not partition disks,
format filesystems or install the base operating system.

## Repository Setup

git clone https://github.com/YOSOYELCIS/inspiron-arch.git
cd inspiron-arch

## Installation Profiles

| Profile | Purpose |
|---|---|
| General | General Arch Linux workstation |
| Inspiron | Dell Inspiron 3650-specific configuration |

## Preview Deployment

    ./setup.sh --general --dry-run
    ./setup.sh --inspiron --dry-run

Dry runs preview deployment commands and inspect the
existing system without applying configuration changes.

## Deployment

Live deployment remains experimental. Use a disposable
test environment before deploying to a physical system.

    ./setup.sh --general

For supported Inspiron 3650 hardware:

    ./setup.sh --inspiron

Run the installer as a regular user, not as root.
Administrative operations request sudo when necessary.

## Boot Configuration

Automatic boot configuration targets a conventional
UEFI systemd-boot installation with an ext4 root
filesystem and a FAT32 boot partition mounted at /boot.

The Inspiron profile assumes the documented reference
layout and compatible kernel configuration.

Unsupported layouts may require manual configuration.

## After Installation

- Review the verification report.
- Investigate any failures before rebooting.
- Verify networking, audio and graphical functionality.
- Confirm memory and storage settings after reboot.
- Sign into personal applications manually.

Firefox profiles, credentials and personal application
data are intentionally excluded.
