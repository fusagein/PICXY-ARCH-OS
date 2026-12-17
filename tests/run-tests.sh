#!/usr/bin/env bash
# 🧪 PICXY ARCH OS — master test runner (executed on GitHub Actions runners)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0; FAIL=0

step() { echo ""; echo "🧪 $1"; echo "─────────────────────────────"; }
ok()   { echo "  ✅ $1"; PASS=$((PASS+1)); }
bad()  { echo "  ❌ $1"; FAIL=$((FAIL+1)); }

# 1️⃣ Shell syntax validation for every script
step "Shell syntax check (bash -n)"
while IFS= read -r script; do
  if bash -n "$script" 2>/dev/null; then
    ok "syntax: ${script#$ROOT/}"
  else
    bad "syntax: ${script#$ROOT/}"
  fi
done < <(find "$ROOT/scripts" "$ROOT/tests" -name '*.sh' 2>/dev/null)

# 1️⃣.5 Session script syntax (extension-less bash file)
step "Session script syntax (picxy-session)"
if bash -n "$ROOT/desktop/picxy-shell/picxy-session" 2>/dev/null; then
  ok "syntax: desktop/picxy-shell/picxy-session"
else
  bad "syntax: desktop/picxy-shell/picxy-session"
fi

# 2️⃣ Executable bits on scripts
step "Executable bits"
for script in "$ROOT"/scripts/*.sh "$ROOT"/tests/*.sh; do
  [ -f "$script" ] || continue
  if [ -x "$script" ]; then
    ok "executable: $(basename "$script")"
  else
    bad "not executable: $(basename "$script")"
  fi
done

# 3️⃣ Repository structure contract
step "Repository structure"
if bash "$ROOT/scripts/check-structure.sh"; then
  ok "structure contract"
else
  bad "structure contract"
fi

# 4️⃣ README quality gates (English + emoji headings + palette)
step "README quality gates"
if grep -q "PICXY ARCH OS" "$ROOT/README.md"; then
  ok "README contains project name"
else
  bad "README contains project name"
fi
if grep -q "## 🎯 Mission" "$ROOT/README.md"; then
  ok "README uses emoji headings"
else
  bad "README uses emoji headings"
fi
for hex in "#080808" "#151515" "#1B1B1B" "#202020" "#F5F5F5" "#E0E0E0" "#FFFFFF"; do
  if grep -q "$hex" "$ROOT/README.md"; then
    ok "palette token documented: $hex"
  else
    bad "palette token missing: $hex"
  fi
done

# 5️⃣ Security gate — no credentials in tree
step "Security gate"
if git -C "$ROOT" grep -nE 'github_pat_[A-Za-z0-9_]+|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY' -- . >/dev/null 2>&1; then
  bad "credential-like string found in tracked files"
else
  ok "no credentials in tracked files"
fi

# 6️⃣ Design tokens consistency
step "Design tokens"
if [ -f "$ROOT/documentation/DESIGN-TOKENS.md" ]; then
  ok "DESIGN-TOKENS.md present"
else
  bad "DESIGN-TOKENS.md present"
fi

echo ""
echo "═══════════════════════════════"
echo "🧪 Result: $PASS passed, $FAIL failed"
if [ "$FAIL" -eq 0 ]; then
  echo "✅ ALL TESTS PASSED"
  exit 0
else
  echo "❌ TESTS FAILED"
  exit 1
fi
