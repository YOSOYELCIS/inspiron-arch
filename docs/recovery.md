# Backup and Recovery

The repository preserves the configuration and source
code required to reconstruct the workstation.

It is not a full disk image or personal data backup.

## Preserved Components

- Native and foreign package inventories
- Desktop and application preferences
- Custom source code and patches
- Pinned upstream source commits
- System-wide configuration files
- Bootloader and filesystem templates
- Service inventories
- Hardware benchmarks
- Automated restoration scripts

## Excluded Components

- Passwords and authentication tokens
- SSH private keys
- Browser profiles and cookies
- Personal documents
- Application histories and caches
- Generated software binaries

## Deployment Backups

User configuration backups are stored under:

    ~/.local/state/inspiron-arch/backups/

System configuration backups are stored under:

    /var/backups/inspiron-arch/

Timestamped directories distinguish installation runs.
Existing files are backed up where supported before
replacement.

## Initramfs Recovery

The boot configuration module attempts to preserve:

- /etc/mkinitcpio.conf
- /etc/mkinitcpio.d/linux.preset
- /boot/initramfs-linux.img
- /boot/initramfs-linux-fallback.img

If initramfs generation or validation fails, the
installer attempts to restore available backups.

Automatic rollback remains untested on a clean system.

## Boot Recovery

The reference system provides a standard boot entry
and a fallback initramfs boot entry.

If deployment reports a boot-critical failure, do not
reboot until the configuration and images are verified.

If the system cannot boot, an Arch Linux installation
USB can be used to mount the installed filesystems,
inspect backups and enter the system using arch-chroot.

Recovery commands depend on the actual partition layout
and installed kernel version.

## Limitations

Configuration backups do not provide complete rollback
of package upgrades or every installation operation.

Initramfs backups must remain compatible with the
installed kernel. Recovery from interrupted writes,
power failure or missing original files is not guaranteed.

Backups stored on the same physical disk do not protect
against disk failure.

The original reference HDD has recorded SMART read
failures. Replacement remains a hardware priority.
