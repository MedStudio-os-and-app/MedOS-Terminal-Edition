#!/usr/bin/env bash
# scripts/make-checksums.sh - Generate SHA256SUMS for release artifacts
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUTPUT_DIR="${PROJECT_DIR}/output"

cd "${OUTPUT_DIR}"
targets=()
for f in MedOS-Terminal-Edition-1.0-x86_64.iso MedOS-Terminal-Edition-1.0-source.zip; do
    [[ -f "$f" ]] && targets+=("$f")
done

if [[ ${#targets[@]} -eq 0 ]]; then
    echo "Error: No release artifacts found in ${OUTPUT_DIR}." >&2
    exit 1
fi

sha256sum "${targets[@]}" > SHA256SUMS
echo "Generated ${OUTPUT_DIR}/SHA256SUMS:"
cat SHA256SUMS
