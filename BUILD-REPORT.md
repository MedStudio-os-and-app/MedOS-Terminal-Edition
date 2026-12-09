# MedOS Terminal Edition 1.0 — Build Report

| Field | Value |
|---|---|
| **Distribution** | MedOS Terminal Edition |
| **Version** | 1.0 |
| **Architecture** | x86_64 |
| **ISO Filename** | `MedOS-Terminal-Edition-1.0-x86_64.iso` |
| **ISO Volume Label** | `MEDOS_TERM_1_0` |
| **ISO Size** | 1.2G (1287356416 bytes) |
| **SHA256 Checksum** | `c27c4efcf885fc75e81a6254ea72126ede81e69e2588e55618758cd4df5da633` |
| **Kernel Package** | `linux 7.3.7.arch1-1` |
| **Kernel Version** | `7.3.7-arch1-1` |
| **Build Date (UTC)** | 2026-12-08 21:46:03 UTC |
| **Build Mode** | docker (official `archiso` / `mkarchiso`) |
| **Build Log** | `logs/build-20261208-214600.log` |

## Artifact Locations

- ISO Image: `output/MedOS-Terminal-Edition-1.0-x86_64.iso`
- Checksums: `output/SHA256SUMS`
- Package Manifest: `build/pkglist.x86_64.txt`
- Source archive: `output/MedOS-Terminal-Edition-1.0-source.zip`

## Verification and Boot Tests

- ISO exists, is non-empty, and passes SHA256 verification: **PASS**
- ISO 9660 volume label and BIOS/UEFI boot entries: **PASS**
- Kernel, initramfs, SquashFS root filesystem, expected live files, and required packages: **PASS**
- Automated ISO verification: **50 passed, 0 failed** (`scripts/verify.sh`)
- Custom shell syntax and safe help/status smoke checks: **PASS**
- Fastfetch JSON configuration syntax (`jq empty`): **PASS**
- BIOS QEMU runtime boot: **FAIL** — reached early kernel output, then did not reach a login prompt within the test timeout. See `logs/qemu-bios-test.log`.
- UEFI QEMU runtime boot: **FAIL** — reached early kernel output, then did not reach a login prompt within the test timeout. See `logs/qemu-uefi-test.log`.

The ISO has valid BIOS and UEFI boot structures, but this build has **not** passed a complete virtual-machine boot or interactive live-session test. The QEMU runtime failure remains an open issue.
