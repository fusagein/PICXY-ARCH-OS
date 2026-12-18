#!/usr/bin/env bash
# 🖤 PICXY desktop build — compiles the GUI installer and installs the
# Hyprland rice configs into the airootfs (root + skel copies).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AIROOTFS="$ROOT/distro/archiso/airootfs"
BUILD_DIR="$ROOT/out/build"

echo "🖥️ PICXY desktop build"
echo "════════════════════════"

# 0️⃣ Toolchain sanity
for tool in cmake g++ pkg-config; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "❌ Missing tool: $tool"
    exit 1
  fi
done
echo "✅ Toolchain OK"

# 1️⃣ Build the GUI installer
echo "🔨 Compiling picxy-installer…"
cmake -S "$ROOT/desktop/installer" -B "$BUILD_DIR/installer" -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build "$BUILD_DIR/installer" -j"$(nproc)" >/dev/null
test -x "$BUILD_DIR/installer/picxy-installer"
echo "✅ picxy-installer built"

install -Dm755 "$BUILD_DIR/installer/picxy-installer" "$AIROOTFS/usr/bin/picxy-installer"

# 2️⃣ Install Hyprland rice configs (root for autologin + skel for new users)
for DEST in "$AIROOTFS/root/.config" "$AIROOTFS/etc/skel/.config"; do
  mkdir -p "$DEST/hypr" "$DEST/waybar" "$DEST/fuzzel" "$DEST/foot"
  cp "$ROOT/desktop/hyprland/hyprland.conf"  "$DEST/hypr/"
  cp "$ROOT/desktop/hyprland/hyprland.lua"   "$DEST/hypr/"
  cp "$ROOT/desktop/hyprland/hyprpaper.conf" "$DEST/hypr/"
  cp "$ROOT/desktop/hyprland/wallpaper.png"  "$DEST/hypr/"
  cp "$ROOT/desktop/hyprland/waybar/config"  "$DEST/waybar/config"
  cp "$ROOT/desktop/hyprland/waybar/style.css" "$DEST/waybar/style.css"
  cp "$ROOT/desktop/hyprland/fuzzel/fuzzel.ini" "$DEST/fuzzel/"
  cp "$ROOT/desktop/hyprland/foot/foot.ini"     "$DEST/foot/"
done

echo "✅ Session assets installed into airootfs:"
echo "   📦 usr/bin/picxy-installer"
echo "   📦 root/.config/{hypr,waybar,fuzzel,foot}"
echo "   📦 etc/skel/.config/{hypr,waybar,fuzzel,foot}"
