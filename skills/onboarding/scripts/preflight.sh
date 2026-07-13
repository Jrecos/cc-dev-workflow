#!/usr/bin/env bash
# Read-only preflight for the full dev-workflow prerequisites (see SKILL.md checklist).
# Prints [PASS]/[WARN]/[FAIL] per check, plus raw dumps for Claude to interpret.
# Never modifies anything. Usage: preflight.sh [repo-dir]  (defaults to current directory)

set -u
REPO="${1:-$PWD}"
P=0; W=0; F=0
pass(){ echo "[PASS] $1"; P=$((P+1)); }
warn(){ echo "[WARN] $1"; W=$((W+1)); }
fail(){ echo "[FAIL] $1"; F=$((F+1)); }
have(){ command -v "$1" >/dev/null 2>&1; }

echo "== Tooling =="
have git && pass "git" || fail "git not found"
if have gh; then
  gh auth status >/dev/null 2>&1 && pass "gh (authenticated)" || warn "gh present but NOT authenticated — run: gh auth login"
else
  fail "gh (GitHub CLI) not found"
fi
have uv && pass "uv (for uvx installs)" || warn "uv not found — used to install spec-kit / Semgrep via uvx"
have python3 && pass "python3" || warn "python3 not found"

echo "== spec-kit core (skills - self-hosted) =="
if have specify; then
  pass "specify CLI installed"
  echo "-- specify extension list --"
  specify extension list 2>/dev/null | sed 's/^/   /' || echo "   (could not list extensions)"
else
  fail "specify CLI not found — spec-kit is the workflow spine (github/spec-kit)"
fi
echo "   expected extensions: superspec, loop (REQUIRED), ralph, aide, git"

echo "== MCP servers =="
if grep -rIiq 'semgrep' "$REPO/.mcp.json" "$HOME/.claude.json" 2>/dev/null; then
  pass "Semgrep MCP referenced in config"
else
  warn "Semgrep MCP not in .mcp.json/~/.claude.json — add: claude mcp add semgrep uvx semgrep-mcp --metrics off"
fi

echo "== Plugins (external) =="
if [ -d "$HOME/.claude/plugins" ] && find "$HOME/.claude/plugins" -maxdepth 6 -type d -iname superpowers 2>/dev/null | grep -q .; then
  pass "superpowers plugin present"
else
  warn "superpowers plugin not detected — it is the engine Superspec drives"
fi
echo "   also expected (often bundled): /code-review, /security-review — confirm from the available skills"

echo "== Knowledge-track skills (~/.claude/skills) =="
for s in capture-to-vault prime-from-vault speckit-capture onboarding; do
  [ -e "$HOME/.claude/skills/$s/SKILL.md" ] && pass "skill: $s" || warn "skill not installed: $s (symlink from this repo)"
done

echo "== Repo onboarding =="
MAP="$REPO/.claude/vault-mapping.yml"
if [ -f "$MAP" ]; then
  pass "vault-mapping.yml present"
  VR=$(sed -n 's/^vault_repo:[[:space:]]*//p' "$MAP" | head -1)
  if [ -n "$VR" ]; then
    git ls-remote "$VR" >/dev/null 2>&1 && pass "  vault reachable" || fail "  vault NOT reachable: $VR"
  else
    fail "  vault_repo missing in mapping"
  fi
else
  warn "no .claude/vault-mapping.yml — repo not onboarded (capture/prime disabled here)"
fi

echo "== Summary =="
echo "PASS=$P  WARN=$W  FAIL=$F"
if [ "$F" -eq 0 ]; then
  echo "core tooling OK — review WARNs and the full checklist in SKILL.md"
else
  echo "NOT READY — fix the FAILs above"
fi
