#!/usr/bin/env bash
# scripts/clean-build.sh - Clean temporary mkarchiso build directories
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_WORK_ROOT="${MEDOS_WORK_ROOT:-/tmp/medos-build}"

echo "Cleaning build artifacts in ${BUILD_WORK_ROOT}/work..."
if command -v docker >/dev/null 2>&1 && [[ ! -w "${BUILD_WORK_ROOT}/work" ]] 2>/dev/null; then
    docker run --rm -v "${BUILD_WORK_ROOT}:/build" archlinux:latest rm -rf /build/work
else
    rm -rf "${BUILD_WORK_ROOT}/work"
fi

if [[ "${1:-}" == "--all" ]]; then
    echo "Removing cached packages and project build/output files..."
    if command -v docker >/dev/null 2>&1; then
        docker run --rm -v "${BUILD_WORK_ROOT}:/build" archlinux:latest rm -rf /build/pkgcache
    fi
    rm -rf "${BUILD_WORK_ROOT}" "${PROJECT_DIR}/build/"* "${PROJECT_DIR}/output/"*
fi

echo "Clean complete."
