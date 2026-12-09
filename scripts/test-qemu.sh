#!/usr/bin/env bash
# scripts/test-qemu.sh - Boot-test MedOS Terminal Edition 1.0 ISO in QEMU (BIOS & UEFI)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ISO_PATH="${PROJECT_DIR}/output/MedOS-Terminal-Edition-1.0-x86_64.iso"
LOGS_DIR="${PROJECT_DIR}/logs"
mkdir -p "${LOGS_DIR}"

if [[ ! -s "${ISO_PATH}" ]]; then
    echo "Error: ISO not found at ${ISO_PATH}" >&2
    exit 1
fi

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    echo "Error: qemu-system-x86_64 not installed." >&2
    exit 1
fi

run_qemu_boot_test() {
    local mode="$1"
    local log_file="$2"
    shift 2
    local extra_args=("$@")

    echo ">>> Running QEMU ${mode} boot test (log: ${log_file})..."
    python3 - "${ISO_PATH}" "${log_file}" "${mode}" "${extra_args[@]}" <<'PYEOF'
import os, pty, re, select, subprocess, sys, time

ansi_re = re.compile(r"\x1b\[[0-9;]*[a-zA-Z]")

iso_path = sys.argv[1]
log_path = sys.argv[2]
mode = sys.argv[3]
extra_args = sys.argv[4:]

cmd = [
    "qemu-system-x86_64",
    "-m", "2048",
    "-smp", "2",
    "-cdrom", iso_path,
    "-boot", "d",
    "-nographic",
    "-no-reboot",
    "-net", "nic,model=virtio",
    "-net", "user",
] + extra_args

master_fd, slave_fd = pty.openpty()
proc = subprocess.Popen(
    cmd,
    stdin=slave_fd,
    stdout=slave_fd,
    stderr=slave_fd,
    close_fds=True,
)
os.close(slave_fd)

buf = bytearray()
deadline = time.time() + 240  # allow up to 4 min for TCG decompression + systemd boot
logged_in = False
tested_cmds = False
sent_login_user = False
sent_login_pass = False

with open(log_path, "wb") as lf:
    while time.time() < deadline:
        r, _, _ = select.select([master_fd], [], [], 1.0)
        if r:
            try:
                chunk = os.read(master_fd, 4096)
            except OSError:
                break
            if not chunk:
                break
            buf.extend(chunk)
            lf.write(chunk)
            lf.flush()
            text = buf.decode("utf-8", errors="replace")
            clean_text = ansi_re.sub("", text)

            # On serial console, wait for login prompt
            if not sent_login_user and ("MEDOS login:" in clean_text or "archiso login:" in clean_text):
                time.sleep(0.5)
                os.write(master_fd, b"medos\n")
                sent_login_user = True
            elif sent_login_user and not sent_login_pass and "Password:" in clean_text[-200:]:
                time.sleep(0.3)
                os.write(master_fd, b"medos\n")
                sent_login_pass = True
            elif sent_login_pass and not logged_in and "medos@MEDOS" in clean_text[-300:]:
                logged_in = True
                time.sleep(1.0)
                os.write(master_fd, b"version && about && help >/dev/null && echo MEDOS_HELP_OK && sysinfo && cpuinfo | head -n 5 && meminfo | head -n 4 && diskinfo | head -n 5 && network status | head -n 8 && fastfetch --pipe | head -n 15 && echo MEDOS_BOOT_TEST_PASS && sudo poweroff\n")
                tested_cmds = True
            elif "MEDOS_BOOT_TEST_PASS" in text and proc.poll() is not None:
                break
        elif proc.poll() is not None:
            break

    # Give poweroff a moment to exit cleanly
    if proc.poll() is None and tested_cmds:
        for _ in range(20):
            r, _, _ = select.select([master_fd], [], [], 1.0)
            if r:
                try:
                    chunk = os.read(master_fd, 4096)
                except OSError:
                    break
                if not chunk:
                    break
                buf.extend(chunk)
                lf.write(chunk)
            if proc.poll() is not None:
                break

if proc.poll() is None:
    proc.terminate()
    try:
        proc.wait(timeout=5)
    except subprocess.TimeoutExpired:
        proc.kill()

os.close(master_fd)
final_text = buf.decode("utf-8", errors="replace")

if "MEDOS_BOOT_TEST_PASS" in final_text and "MEDOS_HELP_OK" in final_text:
    print(f"[PASS] QEMU {mode} boot + login + command tests succeeded!")
    sys.exit(0)
else:
    print(f"[FAIL] QEMU {mode} boot test did not reach MEDOS_BOOT_TEST_PASS. Check {log_path}", file=sys.stderr)
    sys.exit(1)
PYEOF
}

BIOS_STATUS="SKIPPED"
UEFI_STATUS="SKIPPED"

run_qemu_boot_test "BIOS" "${LOGS_DIR}/qemu-bios-test.log" && BIOS_STATUS="PASS" || BIOS_STATUS="FAIL"

OVMF_CODE=""
for candidate in \
    /usr/share/OVMF/OVMF_CODE_4M.fd \
    /usr/share/OVMF/OVMF_CODE.fd \
    /usr/share/ovmf/OVMF.fd \
    /usr/share/edk2/x64/OVMF_CODE.4m.fd; do
    if [[ -f "${candidate}" ]]; then
        OVMF_CODE="${candidate}"
        break
    fi
done

if [[ -n "${OVMF_CODE}" ]]; then
    run_qemu_boot_test "UEFI" "${LOGS_DIR}/qemu-uefi-test.log" -drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}" && UEFI_STATUS="PASS" || UEFI_STATUS="FAIL"
else
    echo "Warning: OVMF firmware not found; skipping QEMU UEFI test."
fi

echo ""
echo "=== QEMU Boot Test Summary ==="
echo "  BIOS: ${BIOS_STATUS}"
echo "  UEFI: ${UEFI_STATUS}"
[[ "${BIOS_STATUS}" == "PASS" && "${UEFI_STATUS}" == "PASS" ]]
