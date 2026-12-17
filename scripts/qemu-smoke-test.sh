#!/usr/bin/env bash
# 🔬 PICXY ARCH OS — QEMU boot + desktop smoke test (runs on GitHub Actions runners)
# 1. Boots the ISO headless (serial console capture)
# 2. Waits for a login prompt
# 3. Waits for the PICXY session marker (SDDM → KWin → menu bar pipeline)
# 4. Captures a screenshot of the live desktop for visual verification
set -euo pipefail

ISO="${1:?Usage: qemu-smoke-test.sh <path-to-iso>}"
LOGIN_TIMEOUT="${PICXY_LOGIN_TIMEOUT:-300}"
SESSION_TIMEOUT="${PICXY_SESSION_TIMEOUT:-600}"
PAINT_WAIT="${PICXY_PAINT_WAIT:-25}"
MONITOR_PORT="${PICXY_MONITOR_PORT:-4444}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$(cd "$(dirname "$ISO")/.." && pwd)/logs"
mkdir -p "$LOG_DIR"
SERIAL_LOG="$LOG_DIR/qemu-serial.log"
QEMU_LOG="$LOG_DIR/qemu-smoke.log"
SCREEN_PPM="$LOG_DIR/picxy-screen.ppm"
SCREEN_PNG="$LOG_DIR/picxy-screen.png"
: > "$SERIAL_LOG"
: > "$QEMU_LOG"

echo "🔬 PICXY QEMU smoke test v2"
echo "   ISO      : $ISO"
echo "   log dir  : $LOG_DIR"
echo "─────────────────────────────"

# ─────────────────────────── start VM
qemu-system-x86_64 \
  -machine q35,accel=tcg \
  -m 2048 -smp 2 \
  -vga std \
  -cdrom "$ISO" \
  -boot d \
  -display none \
  -serial "file:$SERIAL_LOG" \
  -monitor "tcp:127.0.0.1:${MONITOR_PORT},server=on,wait=off" \
  -no-reboot \
  >>"$QEMU_LOG" 2>&1 &
QPID=$!
cleanup() { kill "$QPID" 2>/dev/null || true; }
trap cleanup EXIT

wait_for() { # <pattern> <timeout_s> <label>
    local pattern="$1" timeout="$2" label="$3" elapsed=0
    while [ "$elapsed" -lt "$timeout" ]; do
        if grep -q "$pattern" "$SERIAL_LOG" 2>/dev/null; then
            echo "✅ $label (after ~${elapsed}s)"
            return 0
        fi
        if grep -q "PICXY_SESSION_FAIL" "$SERIAL_LOG" 2>/dev/null; then
            echo "❌ $label — session reported failure"
            tail -30 "$SERIAL_LOG"
            return 1
        fi
        if ! kill -0 "$QPID" 2>/dev/null; then
            echo "❌ $label — QEMU exited early"
            tail -30 "$QEMU_LOG"
            return 1
        fi
        sleep 5
        elapsed=$((elapsed + 5))
    done
    echo "❌ $label — timeout after ${timeout}s"
    echo "─── serial tail ───"
    tail -40 "$SERIAL_LOG"
    return 1
}

# ─────────────────────────── stage 1: kernel + login prompt
wait_for "login:" "$LOGIN_TIMEOUT" "Login prompt reached"

# ─────────────────────────── stage 2: SDDM autologin → PICXY session
wait_for "PICXY_SESSION_STARTED" "$SESSION_TIMEOUT" "PICXY session started (SDDM→KWin→menubar)"

# give the compositor, wallpaper and menu bar time to paint
echo "⏳ Waiting ${PAINT_WAIT}s for the desktop to paint…"
sleep "$PAINT_WAIT"

# ─────────────────────────── stage 3: screenshots via QEMU monitor (keep the brightest)
echo "📸 Capturing screenshots (up to 4 tries, keep the one with content)…"
BEST=""
for n in 1 2 3 4; do
    printf 'screendump %s\n' "$SCREEN_PPM" | nc -w 5 127.0.0.1 "$MONITOR_PORT" >/dev/null 2>&1 || true
    sleep 2
    if [ -s "$SCREEN_PPM" ]; then
        cp "$SCREEN_PPM" "$LOG_DIR/try$n.ppm"
        if [ -z "$BEST" ] || [ "$(stat -c%s "$LOG_DIR/try$n.ppm")" -gt "$(stat -c%s "$BEST")" ]; then
            BEST="$LOG_DIR/try$n.ppm"
        fi
        # a shot over 100 KB clearly contains rendered desktop content
        if [ "$(stat -c%s "$BEST")" -gt 100000 ]; then
            echo "   ✅ try $n has content ($(du -h "$BEST" | cut -f1))"
            break
        fi
    fi
    echo "   ⚠️ try $n looks empty, retrying…"
    sleep 8
done

if [ -n "$BEST" ]; then
    cp "$BEST" "$SCREEN_PPM"
    if command -v convert >/dev/null 2>&1; then
        convert "$SCREEN_PPM" "$SCREEN_PNG" 2>/dev/null || cp "$SCREEN_PPM" "$SCREEN_PNG"
    else
        cp "$SCREEN_PPM" "$SCREEN_PNG"
    fi
    SIZE=$(stat -c%s "$SCREEN_PNG")
    if [ "$SIZE" -gt 100000 ]; then
        echo "✅ Screenshot saved: $SCREEN_PNG ($((SIZE / 1024)) KB)"
    else
        echo "⚠️ Screenshot is small ($SIZE B) — desktop may not have painted"
    fi
else
    echo "⚠️ Screenshot empty — check qemu monitor port"
fi

echo "─────────────────────────────"
echo "📋 Serial session markers:"
grep "PICXY_SESSION" "$SERIAL_LOG" || true
echo "🎉 SMOKE TEST PASSED"
