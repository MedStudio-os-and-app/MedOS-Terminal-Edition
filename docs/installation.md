# MedOS Terminal Edition 1.0 — Installation Guide

## Creating a Bootable USB Drive (From Windows)

1. Download `MedOS-Terminal-Edition-1.0-x86_64.iso` and `SHA256SUMS`.
2. Verify the SHA256 checksum (optional, recommended):
   In Windows Command Prompt or PowerShell:
   ```powershell
   certutil -hashfile MedOS-Terminal-Edition-1.0-x86_64.iso SHA256
   ```
3. Write the ISO to a USB flash drive (4 GB or larger) using **Rufus** or **Ventoy** or **balenaEtcher** (on Windows 7, Rufus 3.22 supports Windows 7 and writes Arch-based ISOs cleanly in ISO/DD mode).
4. Boot from the USB drive (Legacy BIOS or UEFI x86_64).

## Connecting to Wi-Fi in the Live Environment

If you are using Ethernet, DHCP usually connects automatically.
For Wi-Fi:

```bash
network wifi scan
network wifi connect "YourWiFiName" "YourPassword"
network test
```

You can also use the interactive NetworkManager TUI:

```bash
nmtui
```

> Note: Compatible Wi-Fi drivers are provided by the official `linux` kernel and `linux-firmware`, though some proprietary or unsupported wireless chipsets may require Ethernet or USB tethering during installation.

## Installing MedOS to Disk

Run the MedOS installer:

```bash
sudo medos-install
```

The installer walks through 12 clear steps:
1. Introduction & firmware mode check (UEFI or BIOS)
2. Keyboard layout selection
3. Target disk selection (`lsblk`)
4. Partitioning (guided automatic or manual `cfdisk`)
5. Root filesystem selection (`ext4`, `btrfs`, or `xfs`)
6. Bootloader selection (GRUB BIOS/UEFI or systemd-boot UEFI)
7. User creation (create now, or defer to **MedOS First-Boot Welcome Setup**)
8. Hostname configuration (`MEDOS` by default)
9. Package installation (`pacstrap`)
10. Kernel (`mkinitcpio`) & bootloader installation
11. Complete installation summary
12. Explicit `YES` confirmation before erasing/formatting any partition

> **Warning:** Automatic partitioning or formatting erases existing data on the selected disk/partitions. Always double-check the disk name (`/dev/sda`, `/dev/nvme0n1`, etc.) before typing `YES`.

To launch the upstream Archinstall TUI directly with MedOS presets:

```bash
sudo medos-install --archinstall
```
