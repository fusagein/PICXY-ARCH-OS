#!/usr/bin/env bash
# 📂 PICXY ARCH OS — repository structure check
# Ensures every required module directory exists (Phase 1 foundation contract).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILED=0

REQUIRED_DIRS=(
  "distro/archiso"
  "distro/packages"
  "distro/configuration"
  "distro/boot"
  "distro/live-environment"
  "desktop/hyprland"
  "desktop/hyprland/waybar"
  "desktop/hyprland/fuzzel"
  "desktop/hyprland/foot"
  "desktop/installer"
  "desktop/installer/qml"
  "desktop/launcher"
  "desktop/control-center"
  "desktop/notification-center"
  "desktop/lock-screen"
  "services/session-service"
  "services/power-service"
  "services/hardware-service"
  "services/update-service"
  "services/search-service"
  "applications/welcome"
  "applications/settings"
  "applications/store"
  "applications/gaming-hub"
  "applications/system-monitor"
  "applications/recovery"
  "installer"
  "branding"
  "packaging"
  "tests"
  "scripts"
  "documentation"
  ".github/workflows"
)

REQUIRED_FILES=(
  "README.md"
  "documentation/ARCHITECTURE.md"
  "documentation/ROADMAP.md"
  "documentation/DESIGN-TOKENS.md"
  "documentation/TESTING.md"
  "scripts/validate-env.sh"
  "scripts/build-iso.sh"
  "scripts/build-desktop.sh"
  "scripts/build-hwtools.sh"
  "scripts/check-structure.sh"
  "scripts/qemu-smoke-test.sh"
  "tests/run-tests.sh"
  ".github/workflows/ci.yml"
  ".github/workflows/iso-build.yml"
  "distro/archiso/profiledef.sh"
  "distro/archiso/pacman.conf"
  "distro/archiso/packages.x86_64"
  "distro/archiso/syslinux/syslinux.cfg"
  "distro/archiso/efiboot/loader/loader.conf"
  "distro/archiso/airootfs/etc/sddm.conf.d/00-picxy.conf"
  "distro/archiso/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
  "distro/archiso/airootfs/root/.bash_profile"
  "distro/archiso/airootfs/etc/pacman.d/mirrorlist"
  "distro/archiso/airootfs/usr/bin/picxy-temp"
  "distro/archiso/airootfs/etc/systemd/system/picxy-thermal.service"
  "distro/archiso/airootfs/etc/systemd/system/picxy-nbfc.service"
  "distro/archiso/airootfs/usr/bin/picxy-hyprland"
  "distro/archiso/airootfs/usr/share/wayland-sessions/picxy-hyprland.desktop"
  "branding/wallpapers/picxy-default.png"
  "desktop/hyprland/hyprland.conf"
  "desktop/hyprland/hyprland.lua"
  "desktop/hyprland/hyprpaper.conf"
  "desktop/hyprland/wallpaper.png"
  "desktop/hyprland/waybar/config"
  "desktop/hyprland/waybar/style.css"
  "desktop/hyprland/fuzzel/fuzzel.ini"
  "desktop/hyprland/foot/foot.ini"
  "desktop/installer/CMakeLists.txt"
  "desktop/installer/main.cpp"
  "desktop/installer/qml/main.qml"
  "distro/archiso/airootfs/usr/share/applications/picxy-installer.desktop"
  "distro/archiso/airootfs/etc/ssh/sshd_config.d/20-picxy.conf"
  "distro/archiso/airootfs/etc/systemd/system/picxy-live-ssh.service"
  "documentation/INSTALL.md"
  "documentation/screenshots/latest-desktop.png"
  "packaging/RELEASE.md"
)

echo "📂 Checking PICXY repository structure..."

for d in "${REQUIRED_DIRS[@]}"; do
  if [ ! -d "$ROOT/$d" ]; then
    echo "❌ Missing directory: $d"
    FAILED=1
  fi
done

for f in "${REQUIRED_FILES[@]}"; do
  if [ ! -f "$ROOT/$f" ]; then
    echo "❌ Missing file: $f"
    FAILED=1
  fi
done

if [ "$FAILED" -eq 0 ]; then
  echo "✅ Structure check passed (${#REQUIRED_DIRS[@]} dirs, ${#REQUIRED_FILES[@]} files)"
  exit 0
else
  echo "❌ Structure check failed"
  exit 1
fi
