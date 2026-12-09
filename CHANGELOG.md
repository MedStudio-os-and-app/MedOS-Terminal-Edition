# Changelog

## [1.0] - 2026-12-08

### Added
- Initial release of **MedOS Terminal Edition 1.0** (`x86_64`) based on Arch Linux.
- Official Archiso profile supporting both Legacy BIOS (Syslinux) and UEFI x86_64 (`systemd-boot`).
- Latest stable official Arch Linux `linux` kernel, modules, and `linux-firmware`.
- Real Bash terminal with custom colorized `USERNAME@MEDOS ~ $` prompt.
- Custom `fastfetch` branding with MEDOS ASCII logo and automatic launch on interactive login (toggleable via `medos fastfetch on|off`).
- Official MedOS command suite (`medos`, `help`, `about`, `version`, `sysinfo`, `cpuinfo`, `meminfo`, `diskinfo`, `network`, `update`, `search`).
- NetworkManager configuration with Ethernet, Wi-Fi, DHCP, and `systemd-resolved` DNS support.
- First-boot user setup wizard (`medos-firstboot`) for installed systems without a pre-created user.
- 12-step guided disk installer (`medos-install`) with `archinstall` option and explicit destructive-operation confirmation.
- Automated build (`scripts/build.sh`), ISO verification (`scripts/verify.sh`), QEMU boot test (`scripts/test-qemu.sh`), and GitHub Actions CI workflow (`.github/workflows/build-iso.yml`).
