#!/usr/bin/env bash
# 🔍 PICXY ARCH OS — build environment validator
# Verifies the host/runner has everything needed to build the ISO.
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
fail() { echo -e "${RED}[FAIL]${NC} $1"; FAILED=1; }

FAILED=0
echo "🔍 PICXY environment validation"
echo "================================"

# 🖥️ Operating system check
if [ -f /etc/os-release ]; then
    . /etc/os-release
    ok "OS: ${PRETTY_NAME:-unknown}"
else
    fail "/etc/os-release missing"
fi

# 🏗️ Architecture
ARCH="$(uname -m)"
if [ "$ARCH" = "x86_64" ]; then
    ok "Architecture: x86_64"
else
    fail "Architecture must be x86_64 (found: $ARCH)"
fi

# 🛠️ Required tools
for tool in git curl bash; do
    if command -v "$tool" >/dev/null 2>&1; then
        ok "Tool present: $tool"
    else
        fail "Missing tool: $tool"
    fi
done

# 💿 Archiso (required only on Arch-based build hosts)
if command -v mkarchiso >/dev/null 2>&1; then
    ok "archiso present: $(mkarchiso -V 2>/dev/null || echo 'version unknown')"
else
    warn "mkarchiso not found (required on Arch build host, not on CI lint runners)"
fi

# 📂 Profile integrity
PROFILE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/distro/archiso"
if [ -f "$PROFILE_DIR/profiledef.sh" ]; then
    ok "Archiso profiledef.sh found"
else
    warn "Archiso profiledef.sh not yet created (Phase 2)"
fi

# 🔐 No credentials in tree
if grep -rn --include='*.sh' --include='*.yml' --include='*.conf' \
     -E 'github_pat_[A-Za-z0-9_]+|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY' \
     "$(dirname "${BASH_SOURCE[0]}")/.." 2>/dev/null | grep -v '.git/' ; then
    fail "Potential credential found in repository tree"
else
    ok "No credentials committed in repository tree"
fi

echo "================================"
if [ "$FAILED" -eq 0 ]; then
    echo -e "${GREEN}✅ Environment validation passed${NC}"
    exit 0
else
    echo -e "${RED}❌ Environment validation failed${NC}"
    exit 1
fi
