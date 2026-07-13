#!/usr/bin/env bash
# Read-only preflight for the dev-workflow prerequisites.
#
# SCOPE MODEL:
#   * MACHINE (installed once per machine): git, gh, uv, the `specify` CLI, plugins
#     (incl. the dev-workflow plugin, which SHIPS the knowledge-track skills).
#   * PER-PROJECT (installed INTO this repo, so it's self-contained): spec-kit extensions
#     (.specify/), the Semgrep MCP server (.mcp.json), and .claude/vault-mapping.yml.
#
# Prints [PASS]/[WARN]/[FAIL] per check plus raw dumps for Claude to interpret. No changes.
# Usage: preflight.sh [repo-dir]  (defaults to the current directory)

set -u
REPO="${1:-$PWD}"
P=0; W=0; F=0
pass(){ echo "[PASS] $1"; P=$((P+1)); }
warn(){ echo "[WARN] $1"; W=$((W+1)); }
fail(){ echo "[FAIL] $1"; F=$((F+1)); }
have(){ command -v "$1" >/dev/null 2>&1; }

echo "Repo (project scope): $REPO"

echo "== Machine tools (once per machine) =="
have git && pass "git" || fail "git not found"
if have gh; then
  gh auth status >/dev/null 2>&1 && pass "gh (authenticated)" || warn "gh present but NOT authenticated — run: gh auth login"
else
  fail "gh (GitHub CLI) not found"
fi
have uv && pass "uv (for uvx installs)" || warn "uv not found — used to install spec-kit / Semgrep via uvx"
have python3 && pass "python3" || warn "python3 not found"
have specify && pass "specify CLI (spec-kit)" || fail "specify CLI not found — spec-kit is the workflow spine (github/spec-kit)"

echo "== Plugins (machine / user, or project-enabled) =="
if [ -d "$HOME/.claude/plugins" ] && find "$HOME/.claude/plugins" -maxdepth 6 -type d -iname superpowers 2>/dev/null | grep -q .; then
  pass "superpowers plugin present"
else
  warn "superpowers plugin not detected — the engine Superspec drives"
fi
echo "   also expected (often bundled): /code-review, /security-review — confirm from the available skills"

echo "== spec-kit extensions  [PER-PROJECT: .specify/] =="
if have specify; then
  echo "-- specify extension list (in $REPO) --"
  ( cd "$REPO" && specify extension list 2>/dev/null ) | sed 's/^/   /' || echo "   (could not list extensions)"
  echo "   expected: superspec, loop (REQUIRED), ralph, aide, git"
else
  warn "cannot list extensions — specify CLI missing"
fi

echo "== MCP servers  [PER-PROJECT: .mcp.json] =="
if grep -rIiq 'semgrep' "$REPO/.mcp.json" 2>/dev/null; then
  pass "Semgrep MCP in this repo's .mcp.json"
else
  warn "Semgrep MCP not in $REPO/.mcp.json — add: claude mcp add semgrep --scope project uvx semgrep-mcp --metrics off"
fi

echo "== dev-workflow plugin  [ships the knowledge-track skills] =="
if [ -d "$HOME/.claude/plugins" ] && find "$HOME/.claude/plugins" -maxdepth 6 -type d -iname 'dev-workflow' 2>/dev/null | grep -q .; then
  pass "dev-workflow plugin present — it delivers capture-to-vault / prime-from-vault / speckit-capture / onboarding"
else
  warn "dev-workflow plugin not detected — install it from the cc-dev-workflow marketplace (it ships the knowledge-track skills)"
fi

echo "== Repo onboarding  [PER-PROJECT: .claude/vault-mapping.yml] =="
MAP="$REPO/.claude/vault-mapping.yml"
if [ -f "$MAP" ]; then
  pass "vault-mapping.yml present"
  VR=$(sed -n 's/^vault_repo:[[:space:]]*//p' "$MAP" | head -1)
  # Redact any embedded credentials (://user:pass@) before echoing the URL anywhere.
  VR_SAFE=$(printf '%s' "$VR" | sed -E 's#://[^/@]*@#://***@#')
  if [ -n "$VR" ]; then
    # Only probe recognized schemes; refuse anything that could invoke an arbitrary transport.
    case "$VR" in
      https://*|ssh://*|git@*)
        if GIT_ALLOW_PROTOCOL=https:ssh:git git ls-remote --end-of-options "$VR" >/dev/null 2>&1; then
          pass "  vault reachable"
        else
          fail "  vault NOT reachable: $VR_SAFE"
        fi
        ;;
      *)
        warn "  vault_repo scheme not allowed (expected https:// , ssh:// , or git@...) — skipping reachability check: $VR_SAFE"
        ;;
    esac
  else
    fail "  vault_repo missing in mapping"
  fi
else
  warn "no .claude/vault-mapping.yml — repo not onboarded (capture/prime disabled here)"
fi

echo "== Summary =="
echo "PASS=$P  WARN=$W  FAIL=$F"
if [ "$F" -eq 0 ]; then
  echo "machine + project scope OK — review WARNs and the checklist in SKILL.md"
else
  echo "NOT READY — fix the FAILs above"
fi
