#!/usr/bin/env bash
# 🔬 PICXY ARCH OS — QEMU boot smoke test (runs on GitHub Actions runners)
# Boots the ISO headless over a serial console and waits for a login prompt.
set -euo pipefail

ISO="${1:?Usage: qemu-smoke-test.sh <path-to-iso>}"
TIMEOUT_S="${PICXY_BOOT_TIMEOUT:-720}"
LOG_DIR="$(dirname "$ISO")/../logs"
mkdir -p "$LOG_DIR"
LOG="$LOG_DIR/qemu-smoke.log"
: > "$LOG"

echo "🔬 PICXY QEMU smoke test"
echo "   ISO     : $ISO"
echo "   timeout : ${TIMEOUT_S}s"
echo "─────────────────────────────"

qemu-system-x86_64 \
  -machine q35,accel=tcg \
  -m 2048 -smp 2 \
  -cdrom "$ISO" \
  -boot d \
  -display none \
  -serial stdio \
  -monitor none \
  -no-reboot \
  >>"$LOG" 2>&1 &
QPID=$!
cleanup() { kill "$QPID" 2>/dev/null || true; }
trap cleanup EXIT

# 👀 Poll the serial log for a login prompt or a fatal boot error
ELAPSED=0
while [ "$ELAPSED" -lt "$TIMEOUT_S" ]; do
  if grep -q "login:" "$LOG"; then
    echo "✅ BOOT OK — login prompt reached after ~${ELAPSED}s"
    grep -E "login:" "$LOG" | tail -1
    exit 0
  fi
  if grep -qiE "Kernel panic|not syncing|VFS: Unable to mount root fs" "$LOG"; then
    echo "❌ BOOT FAILED — fatal kernel error detected"
    tail -40 "$LOG"
    exit 1
  fi
  if ! kill -0 "$QPID" 2>/dev/null; then
    echo "❌ BOOT FAILED — QEMU exited early"
    tail -40 "$LOG"
    exit 1
  fi
  sleep 5
  ELAPSED=$((ELAPSED + 5))
done

echo "❌ BOOT FAILED — no login prompt within ${TIMEOUT_S}s"
tail -60 "$LOG"
exit 1
