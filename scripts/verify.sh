#!/usr/bin/env bash
# scripts/verify.sh - Automated verification suite for MedOS Terminal Edition 1.0 ISO
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUTPUT_DIR="${PROJECT_DIR}/output"
ISO_PATH="${OUTPUT_DIR}/MedOS-Terminal-Edition-1.0-x86_64.iso"
TMP_EXTRACT="/tmp/medos-verify-$$"

cleanup() {
    rm -rf "${TMP_EXTRACT}"
}
trap cleanup EXIT

PASS=0
FAIL=0

check_ok() {
    printf '  [PASS] %s\n' "$1"
    PASS=$((PASS + 1))
}

check_fail() {
    printf '  [FAIL] %s\n' "$1" >&2
    FAIL=$((FAIL + 1))
}

echo "=== MedOS Terminal Edition 1.0 Verification Suite ==="

# 1. ISO exists & non-empty
if [[ -s "${ISO_PATH}" ]]; then
    check_ok "ISO file exists and is non-empty ($(du -h "${ISO_PATH}" | awk '{print $1}'))"
else
    check_fail "ISO file missing or empty: ${ISO_PATH}"
    exit 1
fi

# 2. SHA256 checksum
if [[ -f "${OUTPUT_DIR}/SHA256SUMS" ]] && (cd "${OUTPUT_DIR}" && sha256sum -c SHA256SUMS >/dev/null 2>&1); then
    check_ok "SHA256SUMS verification passed"
else
    check_fail "SHA256SUMS missing or checksum mismatch"
fi

# 3. ISO filesystem & volume label check
if command -v xorriso >/dev/null 2>&1; then
    PVD_INFO="$(xorriso -indev "${ISO_PATH}" -pvd_info 2>/dev/null || true)"
    if echo "${PVD_INFO}" | grep -q "Volume Id    : MEDOS_TERM_1_0"; then
        check_ok "ISO 9660 filesystem valid with Volume ID 'MEDOS_TERM_1_0'"
    else
        check_fail "ISO Volume ID mismatch (expected MEDOS_TERM_1_0)"
    fi

    ISO_TREE="$(xorriso -indev "${ISO_PATH}" -find / 2>/dev/null || true)"
    for iso_file in \
        "/boot/syslinux/isolinux.bin" \
        "/boot/syslinux/syslinux.cfg" \
        "/EFI/BOOT/BOOTx64.EFI" \
        "/loader/entries/01-medos-linux.conf" \
        "/medos/boot/x86_64/vmlinuz-linux" \
        "/medos/boot/x86_64/initramfs-linux.img" \
        "/medos/x86_64/airootfs.sfs" \
        "/medos/pkglist.x86_64.txt"; do
        if echo "${ISO_TREE}" | grep -qF "'${iso_file}'"; then
            check_ok "ISO contains ${iso_file}"
        else
            check_fail "ISO missing ${iso_file}"
        fi
    done

    # Check El Torito boot catalog
    TORITO_INFO="$(xorriso -indev "${ISO_PATH}" -toc 2>/dev/null || true)"
    if echo "${TORITO_INFO}" | grep -qi "El Torito"; then
        check_ok "El Torito BIOS/UEFI boot images registered in ISO"
    else
        check_fail "El Torito boot records not found in ISO"
    fi
else
    check_fail "xorriso not installed on host; cannot inspect ISO tree"
fi

# 4. Extract airootfs.sfs & pkglist to inspect rootfs contents
mkdir -p "${TMP_EXTRACT}"
if command -v xorriso >/dev/null 2>&1 && command -v unsquashfs >/dev/null 2>&1; then
    xorriso -osirrox on -indev "${ISO_PATH}" \
        -extract /medos/x86_64/airootfs.sfs "${TMP_EXTRACT}/airootfs.sfs" >/dev/null 2>&1
    xorriso -osirrox on -indev "${ISO_PATH}" \
        -extract /medos/pkglist.x86_64.txt "${TMP_EXTRACT}/pkglist.x86_64.txt" >/dev/null 2>&1

    unsquashfs -l "${TMP_EXTRACT}/airootfs.sfs" > "${TMP_EXTRACT}/sfs.list" 2>/dev/null || true

    for root_file in \
        "usr/bin/bash" \
        "usr/bin/fastfetch" \
        "usr/bin/pacman" \
        "usr/bin/sudo" \
        "usr/bin/nmcli" \
        "usr/bin/archinstall" \
        "usr/bin/cal" \
        "usr/local/bin/medos" \
        "usr/local/bin/medos-install" \
        "usr/local/bin/medos-firstboot" \
        "usr/local/bin/medos-tty1-wrapper" \
        "usr/local/bin/medos-help" \
        "usr/local/bin/help" \
        "usr/local/bin/about" \
        "usr/local/bin/version" \
        "usr/local/bin/sysinfo" \
        "usr/local/bin/cpuinfo" \
        "usr/local/bin/meminfo" \
        "usr/local/bin/diskinfo" \
        "usr/local/bin/network" \
        "usr/local/bin/update" \
        "usr/local/bin/search" \
        "etc/medos/fastfetch/config.jsonc" \
        "etc/medos/fastfetch/medos-logo.txt" \
        "etc/bash.bashrc" \
        "etc/os-release" \
        "etc/medos-release" \
        "etc/hostname"; do
        if grep -qE "(^|/)${root_file}$" "${TMP_EXTRACT}/sfs.list"; then
            check_ok "airootfs contains /${root_file}"
        else
            check_fail "airootfs missing /${root_file}"
        fi
    done

    for pkg in base linux linux-firmware bash fastfetch networkmanager archinstall grub efibootmgr sudo; do
        if grep -qE "^${pkg} " "${TMP_EXTRACT}/pkglist.x86_64.txt"; then
            check_ok "Package installed in ISO: ${pkg}"
        else
            check_fail "Package missing from pkglist: ${pkg}"
        fi
    done
else
    check_fail "unsquashfs not installed; cannot inspect airootfs.sfs contents"
fi

echo ""
echo "Verification summary: ${PASS} passed, ${FAIL} failed."
[[ ${FAIL} -eq 0 ]]
