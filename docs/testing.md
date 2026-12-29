# Testing and Verification

## Reference Environment

- Dell Inspiron 3650
- Arch Linux x86-64
- Intel Core i3-6100
- 6 GB DDR3L memory
- 1 TB WD Blue HDD
- Custom dwm desktop

## Completed Verification

| Test | Passed | Warnings | Failed | Skipped |
|---|---:|---:|---:|---:|
| General profile | 121 | 0 | 0 | 2 |
| Inspiron profile | 129 | 0 | 0 | 0 |
| Bash syntax | 11 | 0 | 0 | 0 |

Both installation profiles successfully completed
dry-run verification on the existing reference system.

## Verification Coverage

- Installed package availability
- Custom executable availability
- User configuration consistency
- Enabled system and user services
- Persistent memory configuration
- Runtime zram and zswap configuration
- Filesystem table validation
- Kernel and initramfs configuration
- Bootloader preferences
- Hardware-specific configuration

## Additional Checks

The initial portability audit found no hardcoded
/home/cis, /dev/sda or /dev/zram0 references within
the respective searched configuration and script files.

## Reproduce Verification

    ./setup.sh --general --dry-run
    ./setup.sh --inspiron --dry-run

Validate Bash syntax:

    for script in setup.sh scripts/*.sh; do
        bash -n "$script" || exit 1
    done

## Deferred Testing

The following tests are outside the current
implementation milestone:

- ShellCheck static analysis
- Clean Arch Linux virtual machine deployment
- Actual source compilation and patch application
- Repeated deployment and idempotency
- Configuration backup and recovery testing
- Simulated initramfs generation failure
- Unsupported bootloader and filesystem handling
- Hardware-specific deployment on a fresh installation

The planned virtual machine testing environment is
a separate Dell XPS 15 9520.

## Interpretation

Passing dry-run verification confirms consistency
between the existing reference system and the
configuration expected by the verifier.

It does not establish successful clean-system
installation or complete deployment safety.

The current restoration framework is considered
implementation-complete for the initial project scope.
