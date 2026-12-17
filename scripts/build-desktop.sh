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
BUILD_DIR="$ROOT/out/build"
echo "🔨 Compiling picxy-menubar…"
cmake -S "$ROOT/desktop/menu-bar" -B "$BUILD_DIR/menu-bar" -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build "$BUILD_DIR/menu-bar" -j"$(nproc)" >/dev/null
test -x "$BUILD_DIR/menu-bar/picxy-menubar"
echo "✅ picxy-menubar built"

# 2️⃣.2 Build the dock
echo "🔨 Compiling picxy-dock…"
cmake -S "$ROOT/desktop/dock" -B "$BUILD_DIR/dock" -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build "$BUILD_DIR/dock" -j"$(nproc)" >/dev/null
test -x "$BUILD_DIR/dock/picxy-dock"
echo "✅ picxy-dock built"

# 2️⃣.3 Build the GUI installer
echo "🔨 Compiling picxy-installer…"
cmake -S "$ROOT/desktop/installer" -B "$BUILD_DIR/installer" -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build "$BUILD_DIR/installer" -j"$(nproc)" >/dev/null
test -x "$BUILD_DIR/installer/picxy-installer"
echo "✅ picxy-installer built"

# 3️⃣ Install binaries + session assets into airootfs
install -Dm755 "$BUILD_DIR/menu-bar/picxy-menubar" "$AIROOTFS/usr/bin/picxy-menubar"
install -Dm755 "$BUILD_DIR/dock/picxy-dock"        "$AIROOTFS/usr/bin/picxy-dock"
install -Dm755 "$BUILD_DIR/installer/picxy-installer" "$AIROOTFS/usr/bin/picxy-installer"
install -Dm755 "$ROOT/desktop/picxy-shell/picxy-session" "$AIROOTFS/usr/bin/picxy-session"
install -Dm644 "$ROOT/desktop/picxy-shell/picxy.desktop" "$AIROOTFS/usr/share/wayland-sessions/picxy.desktop"
install -Dm644 "$ROOT/distro/archiso/airootfs/usr/share/applications/picxy-installer.desktop" \
               "$AIROOTFS/usr/share/applications/picxy-installer.desktop"
install -Dm644 "$ROOT/desktop/picxy-shell/kwinrc"        "$AIROOTFS/root/.config/kwinrc"
install -Dm644 "$ROOT/desktop/picxy-shell/kwinrc"        "$AIROOTFS/etc/skel/.config/kwinrc"
install -Dm644 "$ROOT/desktop/dock/dock.favorites"       "$AIROOTFS/usr/share/picxy/dock.favorites"
install -Dm644 "$ROOT/desktop/dock/dock.favorites"       "$AIROOTFS/etc/skel/.config/picxy/dock.favorites"

echo "✅ Session assets installed into airootfs:"
echo "   📦 usr/bin/picxy-menubar"
echo "   📦 usr/bin/picxy-dock"
echo "   📦 usr/bin/picxy-session"
echo "   📦 usr/share/wayland-sessions/picxy.desktop"
echo "   📦 usr/share/picxy/dock.favorites"
echo "   📦 root/.config/kwinrc + /etc/skel/.config/kwinrc"
