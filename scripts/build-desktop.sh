#!/usr/bin/env bash
# 🖥️ PICXY — build desktop components and install session assets into the Archiso airootfs
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AIROOTFS="$ROOT/distro/archiso/airootfs"

echo "🖥️ PICXY desktop build"
echo "════════════════════════"

# 1️⃣ Toolchain validation
for tool in cmake g++ make; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "❌ Missing build tool: $tool"
        exit 1
    fi
done
if ! pkg-config --exists Qt6Quick 2>/dev/null; then
    echo "❌ Qt6 Quick development files not found (qt6-declarative)"
    exit 1
fi
if ! pkg-config --exists LayerShellQt6 2>/dev/null && ! [ -f /usr/lib/cmake/LayerShellQt/LayerShellQtConfig.cmake ]; then
    echo "❌ LayerShellQt not found (layer-shell-qt package)"
    exit 1
fi
echo "✅ Toolchain OK"

# 2️⃣ Build the menu bar
BUILD_DIR="$ROOT/out/build/menu-bar"
echo "🔨 Compiling picxy-menubar…"
cmake -S "$ROOT/desktop/menu-bar" -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build "$BUILD_DIR" -j"$(nproc)" >/dev/null
test -x "$BUILD_DIR/picxy-menubar"
echo "✅ picxy-menubar built"

# 3️⃣ Install binary + session assets into airootfs
install -Dm755 "$BUILD_DIR/picxy-menubar"      "$AIROOTFS/usr/bin/picxy-menubar"
install -Dm755 "$ROOT/desktop/picxy-shell/picxy-session" "$AIROOTFS/usr/bin/picxy-session"
install -Dm644 "$ROOT/desktop/picxy-shell/picxy.desktop" "$AIROOTFS/usr/share/wayland-sessions/picxy.desktop"
install -Dm644 "$ROOT/desktop/picxy-shell/kwinrc"        "$AIROOTFS/root/.config/kwinrc"
install -Dm644 "$ROOT/desktop/picxy-shell/kwinrc"        "$AIROOTFS/etc/skel/.config/kwinrc"

echo "✅ Session assets installed into airootfs:"
echo "   📦 usr/bin/picxy-menubar"
echo "   📦 usr/bin/picxy-session"
echo "   📦 usr/share/wayland-sessions/picxy.desktop"
echo "   📦 root/.config/kwinrc + /etc/skel/.config/kwinrc"
