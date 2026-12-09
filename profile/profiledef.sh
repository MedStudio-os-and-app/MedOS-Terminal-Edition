#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="MedOS-Terminal-Edition"
iso_label="MEDOS_TERM_1_0"
iso_publisher="MedOS Project <https://github.com/medos-linux/MedOS-Terminal-Edition>"
iso_application="MedOS Terminal Edition 1.0 Live & Installer ISO"
iso_version="1.0"
install_dir="medos"
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '10' '-b' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/sudoers.d"]="0:0:750"
  ["/etc/sudoers.d/medos-live"]="0:0:440"
  ["/etc/sudoers.d/medos-wheel"]="0:0:440"
  ["/root"]="0:0:750"
  ["/root/.gnupg"]="0:0:700"
  ["/root/customize_airootfs.sh"]="0:0:755"
  ["/usr/local/bin/medos"]="0:0:755"
  ["/usr/local/bin/medos-install"]="0:0:755"
  ["/usr/local/bin/medos-firstboot"]="0:0:755"
  ["/usr/local/bin/medos-tty1-wrapper"]="0:0:755"
  ["/usr/local/bin/medos-help"]="0:0:755"
  ["/usr/local/bin/help"]="0:0:755"
  ["/usr/local/bin/about"]="0:0:755"
  ["/usr/local/bin/version"]="0:0:755"
  ["/usr/local/bin/sysinfo"]="0:0:755"
  ["/usr/local/bin/cpuinfo"]="0:0:755"
  ["/usr/local/bin/meminfo"]="0:0:755"
  ["/usr/local/bin/diskinfo"]="0:0:755"
  ["/usr/local/bin/network"]="0:0:755"
  ["/usr/local/bin/update"]="0:0:755"
  ["/usr/local/bin/search"]="0:0:755"
)
