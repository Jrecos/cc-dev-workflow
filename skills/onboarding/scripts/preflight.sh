#!/usr/bin/env bash
# Read-only preflight for the cc-dev-workflow knowledge-track skills.
# Prints one line per check: [PASS] / [WARN] / [FAIL]. Never modifies anything.
# Usage: preflight.sh [repo-dir]   (defaults to the current directory)

set -u
REPO="${1:-$PWD}"
P=0; W=0; F=0
pass(){ echo "[PASS] $1"; P=$((P+1)); }
warn(){ echo "[WARN] $1"; W=$((W+1)); }
fail(){ echo "[FAIL] $1"; F=$((F+1)); }

echo "== Tooling =="
command -v git >/dev/null 2>&1 && pass "git installed" || fail "git not found"
if command -v gh >/dev/null 2>&1; then
  if gh auth status >/dev/null 2>&1; then
    pass "gh installed and authenticated"
  else
    warn "gh installed but NOT authenticated (run: gh auth login)"
  fi
else
  fail "gh (GitHub CLI) not found — capture opens the vault PR with it"
fi

echo "== Skills installed (~/.claude/skills) =="
for s in capture-to-vault prime-from-vault speckit-capture onboarding; do
  if [ -e "$HOME/.claude/skills/$s/SKILL.md" ]; then
    pass "skill present: $s"
  else
    warn "skill not installed: $s  (symlink it into ~/.claude/skills/)"
  fi
done

echo "== Repo onboarding =="
MAP="$REPO/.claude/vault-mapping.yml"
if [ -f "$MAP" ]; then
  pass "vault-mapping.yml present"
  VR=$(sed -n 's/^vault_repo:[[:space:]]*//p' "$MAP" | head -1)
  PP=$(sed -n 's/^project_path:[[:space:]]*//p' "$MAP" | head -1)
  CL=$(sed -n 's/^client:[[:space:]]*//p' "$MAP" | head -1)
  [ -n "$VR" ] && pass "  vault_repo: $VR"     || fail "  vault_repo missing in mapping"
  [ -n "$PP" ] && pass "  project_path: $PP"   || fail "  project_path missing in mapping"
  [ -n "$CL" ] && pass "  client: $CL"         || warn "  client missing in mapping"
  if [ -n "$VR" ]; then
    if git ls-remote "$VR" >/dev/null 2>&1; then
      pass "  vault reachable (git ls-remote)"
    else
      fail "  vault NOT reachable: $VR  (check URL / deploy key / auth)"
    fi
  fi
else
  warn "no .claude/vault-mapping.yml in this repo — not onboarded (capture/prime disabled here)"
fi

echo "== Summary =="
echo "PASS=$P  WARN=$W  FAIL=$F"
if [ "$F" -eq 0 ]; then
  echo "READY (address any WARNs to fully enable)"
else
  echo "NOT READY — fix the FAILs above"
fi
