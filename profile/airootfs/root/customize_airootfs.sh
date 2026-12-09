#!/usr/bin/env bash
# /root/customize_airootfs.sh - Executed inside chroot by mkarchiso during ISO build
set -euo pipefail

# Ensure root uses Bash and has documented live password
chsh -s /usr/bin/bash root
printf 'root:medos\n' | chpasswd

# Ensure required groups exist for the temporary live user
for grp in wheel audio video storage optical network; do
    getent group "${grp}" >/dev/null 2>&1 || groupadd -f "${grp}"
done

# Create temporary live environment user 'medos' (UID 1000)
if ! id medos >/dev/null 2>&1; then
    useradd -m -u 1000 -s /usr/bin/bash -G wheel,audio,video,storage,optical,network \
        -c "MedOS Live User" medos
fi
printf 'medos:medos\n' | chpasswd

# Ensure /home/medos has skeleton files and correct ownership
install -d -m 0750 -o 1000 -g 1000 /home/medos
cp -a /etc/skel/. /home/medos/
chown -R 1000:1000 /home/medos

# Preserve MedOS branding in /usr/lib/os-release as well as /etc/os-release
if [[ -f /etc/os-release ]]; then
    cp -f /etc/os-release /usr/lib/os-release
fi

# Configure reliable Arch Linux HTTPS mirrors for live package operations
cat > /etc/pacman.d/mirrorlist <<'EOF'
# MedOS Terminal Edition 1.0 - Arch Linux Mirrorlist
Server = https://mirrors.kernel.org/archlinux/$repo/os/$arch
Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch
Server = https://mirror.rackspace.com/archlinux/$repo/os/$arch
EOF
