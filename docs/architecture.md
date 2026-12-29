# Restoration Architecture

The restoration framework uses a modular Bash design
to reproduce the customized Arch Linux environment.

## Deployment Controller

setup.sh handles argument parsing, operating system
validation, hardware compatibility checks and module
execution.

## Modules

| Script | Responsibility |
|---|---|
| common.sh | Shared functions and deployment utilities |
| 01-packages.sh | Native and foreign package installation |
| 02-build.sh | Custom software compilation |
| 03-dotfiles.sh | User configuration deployment |
| 04-services.sh | System and user service configuration |
| 05-system.sh | General system configuration |
| 06-hardware.sh | Hardware detection and optimization |
| 07-boot.sh | Kernel, bootloader and filesystem configuration |
| 08-verify.sh | Installation verification |

## Design Principles

- Modular implementation
- Hardware-aware configuration
- Repeatable deployment
- Minimal necessary administrative privileges
- Configuration backups before replacement
- Dynamic partition UUID detection
- Dry-run support
- Automated verification

## Custom Software

dwm, st and dmenu are reconstructed using pinned
upstream Git commits, configuration headers and
custom source patches.

The statusbar and keyhelp utilities are compiled
from the C source code included in this repository.

Build files are generated separately from the original
development directories.

## Package Management

Explicit native packages are installed through pacman.
Dependencies are resolved by the package manager.

Supported foreign packages are installed separately
using their AUR build files.

Package inventories document the reference system but
do not guarantee exact package-version reproduction.

## Hardware Profiles

The general profile preserves hardware-specific
configuration wherever possible.

The Inspiron profile validates the system manufacturer
and model before applying additional optimizations.

## Current Limitations

The implementation has passed dry-run verification.
Live deployment, repeat-install behavior, source
reconstruction and failure recovery remain unvalidated.

The framework is not a complete Arch Linux installer
or a transactional system rollback utility.
