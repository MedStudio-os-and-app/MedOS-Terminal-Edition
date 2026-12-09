# MedOS Terminal Edition 1.0 — Troubleshooting

## 1. Wi-Fi Adapter Not Detected
- Check detected network hardware:
  ```bash
  lspci -k | grep -A 3 -i network
  lsusb
  ```
- Verify NetworkManager sees the device:
  ```bash
  nmcli device status
  ```
- Some specialized wireless chipsets require out-of-tree drivers not included in the mainline kernel. Use Ethernet or USB smartphone tethering during installation, then install any needed driver package afterward.

## 2. `pacman` Reports Untrusted Key or Empty Database
- In the Live ISO, `pacman-init.service` initializes the keyring at boot. If you run `pacman` immediately before initialization completes:
  ```bash
  sudo systemctl status pacman-init.service
  sudo pacman -Sy
  ```

## 3. Booting on Older Hardware / Virtual Machines
- If screen output freezes during boot, select the **Safe Graphics (`nomodeset`)** boot entry in the Syslinux (BIOS) or GRUB menu.
- Both Legacy BIOS and UEFI x86_64 boot modes are supported.

## 4. Disabling or Re-enabling Auto-Fastfetch
- Disable Fastfetch on interactive Bash startup:
  ```bash
  medos fastfetch off
  ```
- Re-enable anytime:
  ```bash
  medos fastfetch on
  ```

## 5. First-Boot User Setup Did Not Run
- First-boot user setup (`medos-firstboot`) intentionally runs **only once** on an installed system when no non-root user was created during `medos-install`.
- It never runs automatically in the Live ISO environment (which uses the temporary `medos` live user).
- To add another user on an installed system anytime:
  ```bash
  sudo useradd -m -s /usr/bin/bash -G wheel <username>
  sudo passwd <username>
  ```
