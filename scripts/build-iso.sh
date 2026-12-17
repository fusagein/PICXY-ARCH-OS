#!/usr/bin/env bash
# 💿 PICXY ARCH OS — ISO build script (runs on Arch-based GitHub Actions runners)
# Builds the PICXY Archiso profile, verifies output, and generates checksums.
# ⚠️ Never claims success without a real mkarchiso run.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="$ROOT/distro/archiso"
WORK_DIR="${PICXY_WORK_DIR:-$ROOT/out/work}"
OUT_DIR="${PICXY_OUT_DIR:-$ROOT/out/iso}"
LOG_DIR="$ROOT/out/logs"
TIMESTAMP="$(date -u +%Y%m%d-%H%M%S)"

echo "💿 PICXY ISO build — $TIMESTAMP"
echo "================================="

# 1️⃣ Validate environment
echo "1️⃣ Validating build environment..."
bash "$ROOT/scripts/validate-env.sh"

# 2️⃣ Validate profile sources
echo "2️⃣ Validating Archiso profile..."
if [ ! -f "$PROFILE/profiledef.sh" ]; then
  echo "❌ profiledef.sh not found — Phase 2 has not configured the profile yet."
  exit 1
fi
if [ ! -f "$PROFILE/packages.x86_64" ]; then
  echo "❌ packages.x86_64 not found."
  exit 1
fi
bash "$ROOT/scripts/check-structure.sh"

# 2️⃣.5 Build PICXY desktop components into the airootfs
echo "2️⃣.5 Building PICXY desktop (installer + Hyprland rice)…"
bash "$ROOT/scripts/build-desktop.sh"

# 2️⃣.6 Fetch hardware control tools into the airootfs
echo "2️⃣.6 Installing hardware tools (ryzenadj + nbfc)…"
bash "$ROOT/scripts/build-hwtools.sh"

# 3️⃣ Prepare isolated work/output directories
echo "3️⃣ Preparing isolated directories..."
mkdir -p "$WORK_DIR" "$OUT_DIR" "$LOG_DIR"
# 🛡️ Preserve previous known-good artifacts
if ls "$OUT_DIR"/*.iso >/dev/null 2>&1; then
  ARCHIVE="$OUT_DIR/archive-$TIMESTAMP"
  mkdir -p "$ARCHIVE"
  mv "$OUT_DIR"/*.iso "$OUT_DIR"/*.sha256 "$ARCHIVE"/ 2>/dev/null || true
  echo "📦 Previous artifacts preserved in $ARCHIVE"
fi

# 4️⃣ Build
echo "4️⃣ Running mkarchiso (this is a real build — do not interrupt)..."
LOG="$LOG_DIR/iso-$TIMESTAMP.log"
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE" 2>&1 | tee "$LOG"

# 5️⃣ Verify + checksums + manifest
echo "5️⃣ Verifying output..."
ISO="$(ls -t "$OUT_DIR"/*.iso 2>/dev/null | head -1)"
if [ -z "$ISO" ] || [ ! -s "$ISO" ]; then
  echo "❌ No ISO produced — build FAILED. See $LOG"
  exit 1
fi
(cd "$OUT_DIR" && sha256sum "$(basename "$ISO")" > "$(basename "$ISO").sha256")
{
  echo "PICXY ARCH OS — Release Manifest"
  echo "built: $TIMESTAMP"
  echo "iso:   $(basename "$ISO")"
  echo "size:  $(du -h "$ISO" | cut -f1)"
  echo "sha256:$(cut -d' ' -f1 "$ISO.sha256")"
} > "$OUT_DIR/MANIFEST.txt"

echo "✅ ISO build complete:"
echo "   📀 $ISO"
echo "   🔏 $(cat "$ISO.sha256")"
echo "   📋 $OUT_DIR/MANIFEST.txt"
