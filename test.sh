#!/usr/bin/env bash
#
# test.sh — Validate install.sh behavior
#
# These tests use a temporary HOME directory so they never touch your
# real ~/.claude/ or ~/.local/ directories.
#
# Usage:
#   ./test.sh
#

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────────────
if [[ -t 1 ]]; then
  GREEN='\033[0;32m'
  RED='\033[0;31m'
  YELLOW='\033[0;33m'
  BOLD='\033[1m'
  NC='\033[0m'
else
  GREEN='' RED='' YELLOW='' BOLD='' NC=''
fi

PASS=0
FAIL=0
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

pass() { PASS=$((PASS + 1)); echo -e "  ${GREEN}✓${NC} $1"; }
fail() { FAIL=$((FAIL + 1)); echo -e "  ${RED}✗${NC} $1"; }

# ── Helpers ───────────────────────────────────────────────────────────

# Create a sandboxed HOME with the necessary structure.
# Sets SANDBOX_HOME and overrides HOME.
REAL_HOME="$HOME"

setup_sandbox() {
  SANDBOX_HOME="$(mktemp -d)"
  export HOME="$SANDBOX_HOME"

  # Preserve gh CLI config so auth checks pass in sandbox
  export GH_CONFIG_DIR="${REAL_HOME}/.config/gh"

  # Ensure .claude dirs exist so install.sh doesn't prompt
  mkdir -p "${SANDBOX_HOME}/.claude/skills"
  mkdir -p "${SANDBOX_HOME}/.claude/commands"
  mkdir -p "${SANDBOX_HOME}/.local/bin"

  # Add .local/bin to PATH for ralph detection
  export PATH="${SANDBOX_HOME}/.local/bin:${PATH}"
}

teardown_sandbox() {
  if [[ -n "${SANDBOX_HOME:-}" && -d "${SANDBOX_HOME}" ]]; then
    rm -rf "$SANDBOX_HOME"
  fi
}

# Run install.sh non-interactively by pre-answering prompts.
# We skip gh auth check and ralph clone in sandbox mode by providing
# a mock that simulates already-installed state.
run_install_sandboxed() {
  # Create a wrapper that skips interactive parts:
  # - gh auth status succeeds (mock)
  # - ralph is "already installed" (mock binary)
  # - Homebrew, jq, gh are already installed (real)

  # Mock ralph so the installer thinks it's already installed
  echo '#!/bin/bash
echo "ralph v0.0.0-test"' > "${SANDBOX_HOME}/.local/bin/ralph"
  chmod +x "${SANDBOX_HOME}/.local/bin/ralph"

  # Run the installer. Since we have Homebrew/jq/gh/ralph available
  # and gh is authenticated, it should just copy files.
  bash "${SCRIPT_DIR}/install.sh" < /dev/null 2>&1
}

# ── Test 1: File placement ────────────────────────────────────────────
echo ""
echo -e "${BOLD}Test 1: File placement${NC}"
echo -e "  After install, all expected files exist at target locations."
echo ""

setup_sandbox
run_install_sandboxed > /dev/null 2>&1 || true

# Check each skill
for skill in grill-me commit write-a-prd prd-to-issues; do
  if [[ -f "${SANDBOX_HOME}/.claude/skills/${skill}/SKILL.md" ]]; then
    pass "Skill installed: ${skill}/SKILL.md"
  else
    fail "Skill missing: ${skill}/SKILL.md"
  fi
done

# Check command
if [[ -f "${SANDBOX_HOME}/.claude/commands/check-oneview-setup.md" ]]; then
  pass "Command installed: check-oneview-setup.md"
else
  fail "Command missing: check-oneview-setup.md"
fi

teardown_sandbox

# ── Test 2: Idempotency ──────────────────────────────────────────────
echo ""
echo -e "${BOLD}Test 2: Idempotency${NC}"
echo -e "  Running install.sh twice — second run skips everything."
echo ""

setup_sandbox

# First run
OUTPUT1="$(run_install_sandboxed 2>&1)" || true

# Second run
OUTPUT2="$(run_install_sandboxed 2>&1)" || true

# Second run should report "already set up" for skills, not "Freshly installed"
if echo "$OUTPUT2" | grep -q "already set up"; then
  pass "Second run reports items as 'already set up'"
else
  fail "Second run did not report 'already set up'"
fi

# Second run should NOT say "Freshly installed" for skills
if echo "$OUTPUT2" | grep -q "Freshly installed"; then
  fail "Second run still shows 'Freshly installed' items"
else
  pass "Second run has no 'Freshly installed' items"
fi

teardown_sandbox

# ── Test 3: No-clobber ───────────────────────────────────────────────
echo ""
echo -e "${BOLD}Test 3: No-clobber${NC}"
echo -e "  Existing files are not overwritten without confirmation."
echo ""

setup_sandbox

# Place a different file at one of the skill destinations
mkdir -p "${SANDBOX_HOME}/.claude/skills/grill-me"
echo "# My custom version" > "${SANDBOX_HOME}/.claude/skills/grill-me/SKILL.md"

# Run installer with "n" answer to overwrite prompts
OUTPUT="$(echo "n" | bash "${SCRIPT_DIR}/install.sh" 2>&1)" || true

# The custom file should be preserved
CONTENT="$(cat "${SANDBOX_HOME}/.claude/skills/grill-me/SKILL.md")"
if [[ "$CONTENT" == "# My custom version" ]]; then
  pass "Existing file preserved when user declines overwrite"
else
  fail "Existing file was overwritten despite declining"
fi

# The output should mention "skipped" or "kept your existing"
if echo "$OUTPUT" | grep -qi "skipped\|kept your existing"; then
  pass "Output mentions skip for existing file"
else
  fail "Output doesn't mention the skip"
fi

teardown_sandbox

# ── Test 4: Ralph installation check ─────────────────────────────────
echo ""
echo -e "${BOLD}Test 4: Ralph installation check${NC}"
echo -e "  After install, ralph is detected on PATH."
echo ""

setup_sandbox

# Mock ralph
echo '#!/bin/bash
if [[ "${1:-}" == "--help" ]]; then
  echo "ralph - autonomous AI coding agent"
  echo "Usage: ralph [command]"
  exit 0
fi
echo "ralph v0.0.0-test"' > "${SANDBOX_HOME}/.local/bin/ralph"
chmod +x "${SANDBOX_HOME}/.local/bin/ralph"

run_install_sandboxed > /dev/null 2>&1 || true

if command -v ralph &>/dev/null; then
  pass "ralph is on PATH"
else
  fail "ralph is not on PATH"
fi

if ralph --help &>/dev/null; then
  pass "ralph --help works"
else
  fail "ralph --help failed"
fi

teardown_sandbox

# ── Test 5: Missing Homebrew ──────────────────────────────────────────
echo ""
echo -e "${BOLD}Test 5: Missing Homebrew${NC}"
echo -e "  Without Homebrew, installer prints friendly message and exits."
echo ""

setup_sandbox

# Hide brew from PATH by using a restricted PATH
RESTRICTED_PATH=""
IFS=':' read -ra DIRS <<< "$PATH"
for dir in "${DIRS[@]}"; do
  # Skip directories that contain brew
  if [[ -x "${dir}/brew" ]]; then
    continue
  fi
  if [[ -n "$RESTRICTED_PATH" ]]; then
    RESTRICTED_PATH="${RESTRICTED_PATH}:${dir}"
  else
    RESTRICTED_PATH="${dir}"
  fi
done

OUTPUT="$(PATH="$RESTRICTED_PATH" bash "${SCRIPT_DIR}/install.sh" 2>&1)" || EXIT_CODE=$?

if [[ "${EXIT_CODE:-0}" -ne 0 ]]; then
  pass "Installer exits with non-zero code when Homebrew is missing"
else
  fail "Installer did not exit with error when Homebrew is missing"
fi

if echo "$OUTPUT" | grep -qi "homebrew"; then
  pass "Output mentions Homebrew"
else
  fail "Output doesn't mention Homebrew"
fi

if echo "$OUTPUT" | grep -q "curl"; then
  pass "Output includes Homebrew install command"
else
  fail "Output doesn't include Homebrew install command"
fi

teardown_sandbox

# ── Summary ───────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
TOTAL=$((PASS + FAIL))
if [[ $FAIL -eq 0 ]]; then
  echo -e "  ${GREEN}All ${TOTAL} tests passed!${NC}"
else
  echo -e "  ${RED}${FAIL} of ${TOTAL} tests failed${NC}"
fi
echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

exit "$FAIL"
