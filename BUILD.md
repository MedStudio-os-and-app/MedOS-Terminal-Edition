# Building MedOS Terminal Edition 1.0

## Requirements

You can build the ISO in the cloud (recommended) or on any 64-bit (`x86_64`) Linux machine with:
- Either **Docker** (runs `mkarchiso` inside an official `archlinux:latest` container — works on Ubuntu/Debian/GitHub Actions)
- Or native **Arch Linux** with `archiso` installed
- At least **6 GiB** free space in `/tmp` (work directory) and **2 GiB** in `output/`

Optional tools for local verification and boot testing:
- `xorriso` and `squashfs-tools` (for `scripts/verify.sh`)
- `qemu-system-x86` and `ovmf` (for `scripts/test-qemu.sh`)

## Build Commands

```bash
chmod +x scripts/*.sh
./scripts/build.sh
```

The script outputs:
- `output/MedOS-Terminal-Edition-1.0-x86_64.iso`
- `output/SHA256SUMS`
- `BUILD-REPORT.md`
- `logs/build-<timestamp>.log`

## Verification & Boot Testing

```bash
./scripts/verify.sh
./scripts/test-qemu.sh
```

## Cleaning Temporary Build Files

```bash
./scripts/clean-build.sh        # removes temporary work directory (keeps package cache)
./scripts/clean-build.sh --all  # removes work directory, cache, and output artifacts
```
