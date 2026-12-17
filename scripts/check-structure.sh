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
  "desktop/picxy-shell"
  "desktop/menu-bar"
  "desktop/dock"
  "desktop/finder"
  "desktop/launcher"
  "desktop/spotlight"
  "desktop/mission-control"
  "desktop/control-center"
  "desktop/notification-center"
  "desktop/window-decorations"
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
  "branding/wallpapers/picxy-default.png"
  "desktop/menu-bar/CMakeLists.txt"
  "desktop/menu-bar/main.cpp"
  "desktop/menu-bar/qml/main.qml"
  "desktop/common/app-model.h"
  "desktop/common/app-model.cpp"
  "desktop/dock/CMakeLists.txt"
  "desktop/dock/main.cpp"
  "desktop/dock/qml/main.qml"
  "desktop/dock/dock.favorites"
  "desktop/installer/CMakeLists.txt"
  "desktop/installer/main.cpp"
  "desktop/installer/qml/main.qml"
  "distro/archiso/airootfs/usr/share/applications/picxy-installer.desktop"
  "distro/archiso/airootfs/etc/ssh/sshd_config.d/20-picxy.conf"
  "distro/archiso/airootfs/etc/systemd/system/picxy-live-ssh.service"
  "desktop/picxy-shell/picxy-session"
  "desktop/picxy-shell/picxy.desktop"
  "scripts/build-desktop.sh"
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
