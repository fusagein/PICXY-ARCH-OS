#!/usr/bin/env bash
# 🌡️ PICXY hardware tools — ships into the airootfs before mkarchiso:
#   • ryzenadj  : official static musl binary → CPU Tctl locked at 70°C
#   • nbfc-linux: official Arch package     → laptop fan control
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AIROOTFS="$ROOT/distro/archiso/airootfs"

echo "🌡️ PICXY hardware tools"
echo "═══════════════════════"

# 1️⃣ ryzenadj (static binary — no runtime deps)
RZ_URL="https://github.com/FlyGoat/ryzenadj/releases/download/v0.19.0/ryzenadj-linux-musl-static-x86_64.tar.gz"
echo "⬇️  ryzenadj v0.19.0 (static)…"
curl -fsSL "$RZ_URL" -o /tmp/ryzenadj.tar.gz
mkdir -p /tmp/ryzenadj-x
tar -xzf /tmp/ryzenadj.tar.gz -C /tmp/ryzenadj-x
RZ_BIN="$(find /tmp/ryzenadj-x -type f -name 'ryzenadj' | head -1)"
if [ -z "$RZ_BIN" ]; then
  echo "❌ ryzenadj binary not found in release tarball"
  exit 1
fi
install -Dm755 "$RZ_BIN" "$AIROOTFS/usr/bin/ryzenadj"
"$AIROOTFS/usr/bin/ryzenadj" --help >/dev/null 2>&1 || true
echo "✅ ryzenadj installed"

# 2️⃣ nbfc-linux (official Arch package, extracted into the live root)
NBFC_URL="https://github.com/nbfc-linux/nbfc-linux/releases/download/1.1.0/arch-linux-nbfc-linux-git-1.1.0-1-x86_64.pkg.tar.zst"
echo "⬇️  nbfc-linux 1.1.0…"
curl -fsSL "$NBFC_URL" -o /tmp/nbfc.pkg.tar.zst
tar --zstd -xf /tmp/nbfc.pkg.tar.zst -C "$AIROOTFS" \
  --exclude='.PKGINFO' --exclude='.MTREE' --exclude='.BUILDINFO'
test -x "$AIROOTFS/usr/bin/nbfc"
echo "✅ nbfc-linux installed (fan control)"

echo "✅ Hardware tools ready in airootfs"
