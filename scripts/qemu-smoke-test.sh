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
PAINT_WAIT="${PICXY_PAINT_WAIT:-30}"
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

# ─────────────────────────── start VM (blank 2nd disk = install target, SSH forwarded)
TEST_DISK="$LOG_DIR/test-disk.img"
qemu-img create -f raw "$TEST_DISK" 32G >/dev/null
SSH_PORT="${PICXY_SSH_PORT:-2222}"
SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 -tt"
SSHCMD="sshpass -p picxy ssh $SSH_OPTS -p $SSH_PORT root@127.0.0.1"

ssh_dump() { # best-effort pull of in-guest logs over SSH
    echo "--- SSH: in-guest session logs ---"
    $SSHCMD 'echo "== picxy-hyprland.log =="; tail -80 /tmp/picxy-hyprland.log 2>&1;
             echo "== /dev/dri =="; ls -la /dev/dri/ 2>&1;
             echo "== crash reports =="; ls /root/.cache/hyprland/ 2>&1; tail -50 /root/.cache/hyprland/hyprlandCrashReport*.txt 2>&1;
             echo "== getty@tty1 journal =="; journalctl -u getty@tty1 -b --no-pager 2>&1 | tail -30;
             echo "== waybar log =="; tail -20 /tmp/picxy-waybar.log 2>&1;
             echo "== hyprpaper =="; pgrep -a hyprpaper 2>&1; tail -20 /tmp/picxy-hyprpaper.log 2>&1' || echo "(SSH dump unavailable)"
}

# UEFI boot (OVMF) — matches real hardware and the fat32 /boot layout;
# systemd-boot/grub both need a firmware environment, QEMU defaults to BIOS.
OVMF_CODE=""
for candidate in /usr/share/OVMF/OVMF_CODE.fd /usr/share/OVMF/OVMF_CODE_4M.fd \
                 /usr/share/ovmf/OVMF_CODE.fd /usr/share/edk2/x64/OVMF_CODE.fd \
                 /usr/share/edk2/ovmf/OVMF_CODE.fd; do
    if [ -f "$candidate" ]; then OVMF_CODE="$candidate"; break; fi
done
if [ -z "$OVMF_CODE" ]; then
    echo "❌ OVMF firmware not found (install the 'ovmf' package)"; exit 1
fi
OVMF_VARS_SRC="$(echo "$OVMF_CODE" | sed 's/CODE/VARS/')"
if [ ! -f "$OVMF_VARS_SRC" ]; then
    echo "❌ OVMF_VARS not found next to $OVMF_CODE"; exit 1
fi
OVMF_VARS="$LOG_DIR/OVMF_VARS.fd"
cp "$OVMF_VARS_SRC" "$OVMF_VARS"
echo "UEFI firmware: $OVMF_CODE"

qemu-system-x86_64 \
  -machine q35,accel=tcg \
  -m 3072 -smp 2 \
  -vga virtio \
  -drive "if=pflash,format=raw,readonly=on,file=$OVMF_CODE" \
  -drive "if=pflash,format=raw,file=$OVMF_VARS" \
  -cdrom "$ISO" \
  -boot d \
  -drive "file=$TEST_DISK,if=virtio,format=raw,cache=none" \
  -netdev "user,id=picxynet,hostfwd=tcp:127.0.0.1:${SSH_PORT}-:22" \
  -device virtio-net-pci,netdev=picxynet \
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
        if grep -qE "PICXY_[A-Z_]*FAIL" "$SERIAL_LOG" 2>/dev/null; then
            echo "❌ $label — desktop reported failure"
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

# ─────────────────────────── stage 1: kernel + tty1 autologin marker
wait_for "PICXY_LOGIN_OK" "$LOGIN_TIMEOUT" "tty1 autologin reached"

# ─────────────────────────── stage 2: getty autologin → Hyprland → waybar
if ! wait_for "PICXY_HYPRLAND_STARTED" "$SESSION_TIMEOUT" "Hyprland session started (tty1→picxy-hyprland)"; then
    ssh_dump
    exit 1
fi
if ! wait_for "PICXY_WAYBAR_OK" "$SESSION_TIMEOUT" "waybar up (with CPU temperature module)"; then
    ssh_dump
    exit 1
fi

# give the compositor, wallpaper and menu bar time to paint
echo "⏳ Waiting ${PAINT_WAIT}s for the desktop to paint…"
sleep "$PAINT_WAIT"

# 📏 mean brightness of a PPM (qemu screendump writes P6 with a 3-line header)
ppm_mean() {
    python3 - "$1" <<'PYEOF'
import sys
with open(sys.argv[1], "rb") as f:
    data = f.read()
parts = data.split(b"\n", 3)
if len(parts) < 4:
    print(0.0)
    sys.exit(0)
pixels = parts[3]
step = max(3, (len(pixels) // 20000) * 3)
vals = pixels[::step]
print(round(sum(vals) / len(vals), 3) if vals else 0.0)
PYEOF
}

# ─────────────────────────── stage 3: screenshots (brightness-aware, up to 6 tries)
echo "📸 Capturing screenshots (mean-brightness check, up to 6 tries)…"
BEST_PPM=""
BEST_MEAN=0
for n in 1 2 3 4 5 6; do
    printf 'screendump %s\n' "$SCREEN_PPM" | nc -w 5 127.0.0.1 "$MONITOR_PORT" >/dev/null 2>&1 || true
    sleep 2
    if [ ! -s "$SCREEN_PPM" ]; then
        echo "   ⚠️ try $n: empty capture"
        sleep 8
        continue
    fi
    MEAN="$(ppm_mean "$SCREEN_PPM")"
    echo "   try $n: mean brightness = $MEAN"
    HIGHER=$(python3 -c "print(1 if float('$MEAN') > float('$BEST_MEAN') else 0)")
    if [ "$HIGHER" = "1" ]; then
        BEST_MEAN="$MEAN"
        cp "$SCREEN_PPM" "$LOG_DIR/best.ppm"
        BEST_PPM="$LOG_DIR/best.ppm"
    fi
    OK=$(python3 -c "print(1 if float('$MEAN') >= 4.0 else 0)")
    if [ "$OK" = "1" ]; then
        echo "   ✅ try $n has real desktop content"
        break
    fi
    sleep 8
done

# convert the best capture for the artifact either way
if [ -n "$BEST_PPM" ]; then
    if command -v convert >/dev/null 2>&1; then
        convert "$BEST_PPM" "$SCREEN_PNG" 2>/dev/null || cp "$BEST_PPM" "$SCREEN_PNG"
    else
        cp "$BEST_PPM" "$SCREEN_PNG"
    fi
    echo "📸 Best capture: mean=$BEST_MEAN → $SCREEN_PNG"
fi

FINAL_OK=$(python3 -c "print(1 if float('$BEST_MEAN') >= 4.0 else 0)")
if [ "$FINAL_OK" != "1" ]; then
    echo "❌ SMOKE FAILED — desktop never painted visible content (best mean=$BEST_MEAN)"
    exit 1
fi

# ─────────────────────────── stage 4: GUI installer end-to-end (SSH → real install)
echo "─────────────────────────────"
echo "🔐 Stage 4: waiting for live SSH on port $SSH_PORT…"
ssh_ready=0
for _ in $(seq 1 60); do
    if sshpass -p picxy ssh $SSH_OPTS -p "$SSH_PORT" root@127.0.0.1 'true' 2>/dev/null; then
        ssh_ready=1
        break
    fi
    sleep 3
done
if [ "$ssh_ready" != "1" ]; then
    echo "❌ live SSH never came up"
    tail -20 "$SERIAL_LOG"
    exit 1
fi
echo "✅ SSH login works (root/picxy)"

echo "🌐 Guest network diagnostics:"
$SSHCMD 'echo "--- resolv.conf"; cat /etc/resolv.conf 2>/dev/null; echo "--- routes"; ip route 2>/dev/null; echo "--- dns lookup"; getent hosts geo.mirror.pkgbuild.com || echo "DNS-LOOKUP-FAILED"; echo "--- https probe"; curl -sI --max-time 15 https://geo.mirror.pkgbuild.com/ | head -1 || echo "HTTPS-FAILED"' || true

echo "🔁 Pre-sync package databases with pacman (clearer errors than archinstall)…"
if $SSHCMD 'pacman -Sy --noconfirm >/tmp/pacsync.log 2>&1'; then
    echo "✅ pacman -Sy OK"
else
    echo "⚠️ pacman -Sy failed — tail:"
    $SSHCMD 'tail -25 /tmp/pacsync.log' || true
fi

echo "🧪 Installer batch --dry-run (validates archinstall config schema)…"
if $SSHCMD 'picxy-installer --batch --disk /dev/vda --user picxy --password picxy123 --hostname picxy --dry-run'; then
    echo "✅ dry-run passed"
else
    echo "⚠️ dry-run failed — archinstall log:"
    $SSHCMD 'tail -60 /var/log/archinstall/install.log 2>/dev/null || tail -60 /var/log/archinstall/*.log 2>/dev/null || true' || true
    echo "🔁 retrying dry-run once…"
    if ! $SSHCMD 'picxy-installer --batch --disk /dev/vda --user picxy --password picxy123 --hostname picxy --dry-run'; then
        echo "❌ dry-run failed twice — aborting before real install"
        exit 1
    fi
    echo "✅ dry-run passed on retry"
fi

echo "🚀 REAL unattended install onto /dev/vda (this takes a while)…"
if timeout 1800 $SSHCMD 'picxy-installer --batch --disk /dev/vda --user picxy --password picxy123 --hostname picxy'; then
    echo "✅ archinstall completed with exit 0"
else
    echo "❌ install failed"
    $SSHCMD 'tail -60 /var/log/archinstall/install.log 2>/dev/null || tail -60 /var/log/archinstall/*.log 2>/dev/null || true' || true
    $SSHCMD 'echo "== lsblk =="; lsblk -f; echo "== findmnt =="; findmnt | grep -E "vda|/mnt" || true; echo "== df =="; df -h /mnt / 2>&1' || true
    exit 1
fi

echo "🔎 Verifying the installed system on /dev/vda…"
$SSHCMD 'mountpoint -q /mnt/archinstall || { mkdir -p /mnt/chk && mount /dev/vda2 /mnt/chk 2>/dev/null && ln -sfn /mnt/chk /mnt/archinstall; }; test -x /mnt/archinstall/usr/bin/picxy-installer && test -x /mnt/archinstall/usr/bin/picxy-hyprland && echo "PICXY_INSTALL_VERIFIED" || { echo "PICXY_INSTALL_MISSING"; ls /mnt/archinstall/usr/bin/ 2>/dev/null | head; exit 1; }'
echo "✅ installed system contains PICXY desktop binaries"

echo "─────────────────────────────"
echo "📋 Serial session markers:"
grep "PICXY_HYPRLAND\|PICXY_WAYBAR" "$SERIAL_LOG" || true
echo "🎉 SMOKE TEST PASSED (desktop + screenshot + real install)"
