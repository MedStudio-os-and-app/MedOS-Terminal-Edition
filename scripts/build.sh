#!/usr/bin/env bash
# scripts/build.sh - Reproducible ISO build script for MedOS Terminal Edition 1.0
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROFILE_DIR="${PROJECT_DIR}/profile"
OUTPUT_DIR="${PROJECT_DIR}/output"
LOGS_DIR="${PROJECT_DIR}/logs"
BUILD_WORK_ROOT="${MEDOS_WORK_ROOT:-/tmp/medos-build}"
WORK_DIR="${BUILD_WORK_ROOT}/work"
PKGCACHE_DIR="${BUILD_WORK_ROOT}/pkgcache"
ISO_FILENAME="MedOS-Terminal-Edition-1.0-x86_64.iso"
ISO_PATH="${OUTPUT_DIR}/${ISO_FILENAME}"
TIMESTAMP="$(date -u +%Y%m%d-%H%M%S)"
BUILD_LOG="${LOGS_DIR}/build-${TIMESTAMP}.log"

mkdir -p "${OUTPUT_DIR}" "${LOGS_DIR}" "${PROJECT_DIR}/build" "${WORK_DIR}" "${PKGCACHE_DIR}"

log() {
    printf '[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "${BUILD_LOG}"
}

log "=== MedOS Terminal Edition 1.0 Build Started ==="
log "Project directory: ${PROJECT_DIR}"

# 1. Check architecture
HOST_ARCH="$(uname -m)"
if [[ "${HOST_ARCH}" != "x86_64" ]]; then
    log "Error: Unsupported host architecture '${HOST_ARCH}'. x86_64 is required."
    exit 1
fi
log "Host architecture check passed: ${HOST_ARCH}"

# 2. Check dependencies
BUILD_MODE=""
if command -v mkarchiso >/dev/null 2>&1; then
    BUILD_MODE="native"
elif command -v docker >/dev/null 2>&1; then
    BUILD_MODE="docker"
else
    log "Error: Neither 'mkarchiso' nor 'docker' is installed."
    exit 1
fi
log "Build mode selected: ${BUILD_MODE}"

# 3. Check available storage (require >= 6 GB on workdir, >= 2 GB on output)
WORK_AVAIL_KB="$(df -Pk "${BUILD_WORK_ROOT}" | awk 'NR==2 {print $4}')"
OUT_AVAIL_KB="$(df -Pk "${OUTPUT_DIR}" | awk 'NR==2 {print $4}')"
log "Available storage — workdir: $((WORK_AVAIL_KB / 1024)) MiB, output: $((OUT_AVAIL_KB / 1024)) MiB"
if (( WORK_AVAIL_KB < 6 * 1024 * 1024 )); then
    log "Error: Less than 6 GiB free space in ${BUILD_WORK_ROOT}."
    exit 1
fi
if (( OUT_AVAIL_KB < 2 * 1024 * 1024 )); then
    log "Error: Less than 2 GiB free space in ${OUTPUT_DIR}."
    exit 1
fi

# 4. Validate profile
for req in profiledef.sh packages.x86_64 pacman.conf bootstrap_packages efiboot grub syslinux airootfs; do
    if [[ ! -e "${PROFILE_DIR}/${req}" ]]; then
        log "Error: Missing required profile entry '${PROFILE_DIR}/${req}'."
        exit 1
    fi
done
# Verify bash syntax of scripts in profile
while IFS= read -r -d '' script; do
    bash -n "${script}"
done < <(find "${PROFILE_DIR}/airootfs/usr/local/bin" -type f -print0)
log "Profile validation passed."

# 5. Prepare clean workdir (keep pkgcache to avoid repeated downloads)
log "Cleaning previous mkarchiso work directory: ${WORK_DIR}"
if [[ "${BUILD_MODE}" == "docker" ]]; then
    docker run --rm -v "${BUILD_WORK_ROOT}:/build" archlinux:latest rm -rf /build/work
    mkdir -p "${WORK_DIR}"
else
    sudo rm -rf "${WORK_DIR}"
    mkdir -p "${WORK_DIR}"
fi

# Record build start date
BUILD_DATE_UTC="$(date -u '+%Y-%m-%d %H:%M:%S UTC')"

# 6. Build ISO using official Archiso tools
log "Running mkarchiso..."
if [[ "${BUILD_MODE}" == "native" ]]; then
    sudo mkarchiso -v -w "${WORK_DIR}" -o "${OUTPUT_DIR}" "${PROFILE_DIR}" 2>&1 | tee -a "${BUILD_LOG}"
else
    # Ensure reliable mirrors and cached packages inside privileged Arch Linux container
    docker run --rm --privileged \
        -v "${PROFILE_DIR}:/profile:ro" \
        -v "${OUTPUT_DIR}:/out" \
        -v "${WORK_DIR}:/work" \
        -v "${PKGCACHE_DIR}:/var/cache/pacman/pkg" \
        archlinux:latest bash -euo pipefail -c '
            cat > /etc/pacman.d/mirrorlist <<'\''MIRRORS'\''
Server = https://mirrors.kernel.org/archlinux/$repo/os/$arch
Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch
MIRRORS
            pacman -Syu --noconfirm archiso
            # Keep workdir clean of stale state and build
            mkarchiso -v -w /work -o /out /profile
            chown -R '"$(id -u):$(id -g)"' /out
        ' 2>&1 | tee -a "${BUILD_LOG}"
fi

# 7. Verify ISO exists
if [[ ! -s "${ISO_PATH}" ]]; then
    log "Error: Expected ISO file '${ISO_PATH}' was not generated or is empty."
    exit 1
fi
ISO_SIZE_BYTES="$(stat -c '%s' "${ISO_PATH}")"
ISO_SIZE_HUMAN="$(du -h "${ISO_PATH}" | awk '{print $1}')"
log "ISO created successfully: ${ISO_PATH} (${ISO_SIZE_HUMAN}, ${ISO_SIZE_BYTES} bytes)"

# 8. Calculate SHA256 checksums
"${SCRIPT_DIR}/make-checksums.sh" | tee -a "${BUILD_LOG}"
SHA256_VAL="$(awk '{print $1}' "${OUTPUT_DIR}/SHA256SUMS" | head -n 1)"

# Extract exact kernel version & package list from ISO workdir or ISO
KERNEL_PKG_LINE=""
if [[ -f "${WORK_DIR}/iso/medos/pkglist.x86_64.txt" ]]; then
    cp -f "${WORK_DIR}/iso/medos/pkglist.x86_64.txt" "${PROJECT_DIR}/build/pkglist.x86_64.txt"
    KERNEL_PKG_LINE="$(grep -E '^linux ' "${PROJECT_DIR}/build/pkglist.x86_64.txt" || true)"
fi

KERNEL_RELEASE="unknown"
if [[ -f "${WORK_DIR}/iso/medos/boot/x86_64/vmlinuz-linux" ]] && command -v file >/dev/null 2>&1; then
    KERNEL_RELEASE="$(file -b "${WORK_DIR}/iso/medos/boot/x86_64/vmlinuz-linux" | sed -n 's/.*version \([^ ]*\).*/\1/p')"
fi
if [[ -z "${KERNEL_RELEASE}" || "${KERNEL_RELEASE}" == "unknown" ]] && [[ -n "${KERNEL_PKG_LINE}" ]]; then
    KERNEL_RELEASE="$(echo "${KERNEL_PKG_LINE}" | awk '{print $2}')"
fi

# 9. Generate BUILD-REPORT.md
REPORT_FILE="${PROJECT_DIR}/BUILD-REPORT.md"
cat > "${REPORT_FILE}" <<EOF
# MedOS Terminal Edition 1.0 — Build Report

| Field | Value |
|---|---|
| **Distribution** | MedOS Terminal Edition |
| **Version** | 1.0 |
| **Architecture** | x86_64 |
| **ISO Filename** | \`${ISO_FILENAME}\` |
| **ISO Volume Label** | \`MEDOS_TERM_1_0\` |
| **ISO Size** | ${ISO_SIZE_HUMAN} (${ISO_SIZE_BYTES} bytes) |
| **SHA256 Checksum** | \`${SHA256_VAL}\` |
| **Kernel Package** | \`${KERNEL_PKG_LINE:-linux (see pkglist)}\` |
| **Kernel Version** | \`${KERNEL_RELEASE}\` |
| **Build Date (UTC)** | ${BUILD_DATE_UTC} |
| **Build Mode** | ${BUILD_MODE} (official \`archiso\` / \`mkarchiso\`) |
| **Build Log** | \`logs/$(basename "${BUILD_LOG}")\` |

## Artifact Locations

- ISO Image: \`output/${ISO_FILENAME}\`
- Checksums: \`output/SHA256SUMS\`
- Package Manifest: \`build/pkglist.x86_64.txt\`
EOF

ln -sf "$(basename "${BUILD_LOG}")" "${LOGS_DIR}/latest-build.log"
log "Build report generated: ${REPORT_FILE}"
log "=== Build Completed Successfully ==="
