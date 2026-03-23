#!/usr/bin/env bash
#
# install.sh — Set up a UX designer's Claude Code environment
#
# Usage:
#   git clone https://github.com/PlayaLink/design-with-claude.git
#   cd design-with-claude
#   ./install.sh
#

set -euo pipefail

# ── Colors (disabled if not a terminal) ───────────────────────────────
if [[ -t 1 ]]; then
  GREEN='\033[0;32m'
  YELLOW='\033[0;33m'
  CYAN='\033[0;36m'
  BOLD='\033[1m'
  NC='\033[0m'
else
  GREEN='' YELLOW='' CYAN='' BOLD='' NC=''
fi

info()    { echo -e "${CYAN}▸${NC} $*"; }
success() { echo -e "${GREEN}✓${NC} $*"; }
warn()    { echo -e "${YELLOW}⚠${NC} $*"; }
die()     { echo -e "${YELLOW}✖${NC} $*" >&2; exit 1; }

# ── Resolve this script's directory ───────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Summary tracking ─────────────────────────────────────────────────
ACTIONS_INSTALLED=()
ACTIONS_SKIPPED=()
ACTIONS_ALREADY=()

installed() { ACTIONS_INSTALLED+=("$1"); success "$1"; }
skipped()   { ACTIONS_SKIPPED+=("$1"); warn "$1 — skipped"; }
already()   { ACTIONS_ALREADY+=("$1"); success "$1 — already set up"; }

# ── Step 1: Check for Homebrew ────────────────────────────────────────
echo ""
echo -e "${BOLD}Setting up your Claude Code environment${NC}"
echo -e "This will install a few tools and copy some files."
echo -e "It's safe to run more than once — nothing gets overwritten."
echo ""

info "Checking for Homebrew..."
if ! command -v brew &>/dev/null; then
  echo ""
  echo "  Homebrew is a tool that helps install software on your Mac."
  echo "  We need it to install a couple of things."
  echo ""
  echo "  To install Homebrew, open Terminal and paste this command:"
  echo ""
  echo "    /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
  echo ""
  echo "  Once that finishes, run this installer again:"
  echo ""
  echo "    ./install.sh"
  echo ""
  die "Homebrew not found. Install it first, then come back!"
fi
already "Homebrew"

# ── Step 2: Install jq ───────────────────────────────────────────────
info "Checking for jq (a tool ralph needs)..."
if ! command -v jq &>/dev/null; then
  info "Installing jq..."
  brew install jq
  installed "jq"
else
  already "jq"
fi

# ── Step 3: Install gh CLI ───────────────────────────────────────────
info "Checking for GitHub CLI..."
if ! command -v gh &>/dev/null; then
  info "Installing GitHub CLI..."
  brew install gh
  installed "GitHub CLI (gh)"
else
  already "GitHub CLI (gh)"
fi

# ── Step 4: Check gh auth ────────────────────────────────────────────
info "Checking GitHub authentication..."
if ! gh auth token &>/dev/null; then
  echo ""
  echo "  You're not logged into GitHub yet — that's totally fine!"
  echo "  A browser window will open in a moment."
  echo ""
  echo "  When it does:"
  echo "    1. Log in with your CHG account"
  echo "    2. Click \"Authorize\" when asked"
  echo "    3. Come back here — the installer will continue automatically"
  echo ""
  read -rp "  Press Enter when you're ready to log in... "
  gh auth login --web --git-protocol https
  if gh auth token &>/dev/null; then
    installed "GitHub authentication"
  else
    die "GitHub login didn't complete. Run this installer again when you're ready."
  fi
else
  already "GitHub authentication"
fi

# ── Step 5: Copy skills ──────────────────────────────────────────────
CLAUDE_DIR="${HOME}/.claude"
SKILLS_DIR="${CLAUDE_DIR}/skills"
COMMANDS_DIR="${CLAUDE_DIR}/commands"

mkdir -p "$SKILLS_DIR"
mkdir -p "$COMMANDS_DIR"

info "Installing Claude Code skills..."

copy_skill() {
  local name="$1"
  local src="${SCRIPT_DIR}/skills/${name}/SKILL.md"
  local dest_dir="${SKILLS_DIR}/${name}"
  local dest="${dest_dir}/SKILL.md"

  if [[ ! -f "$src" ]]; then
    warn "Skill source not found: ${src} — skipping"
    return
  fi

  if [[ -f "$dest" ]]; then
    # Check if content is identical
    if diff -q "$src" "$dest" &>/dev/null; then
      already "Skill: ${name}"
      return
    fi

    echo ""
    echo "  The skill \"${name}\" already exists and is different from"
    echo "  the version in this installer."
    echo ""
    read -rp "  Overwrite it? (y/N) " answer
    if [[ "${answer,,}" != "y" ]]; then
      skipped "Skill: ${name} (kept your existing version)"
      return
    fi
  fi

  mkdir -p "$dest_dir"
  cp "$src" "$dest"
  installed "Skill: ${name}"
}

copy_skill "grill-me"
copy_skill "commit"
copy_skill "write-a-prd"
copy_skill "prd-to-issues"

# ── Step 6: Copy commands ─────────────────────────────────────────────
info "Installing Claude Code commands..."

copy_command() {
  local filename="$1"
  local src="${SCRIPT_DIR}/commands/${filename}"
  local dest="${COMMANDS_DIR}/${filename}"

  if [[ ! -f "$src" ]]; then
    warn "Command source not found: ${src} — skipping"
    return
  fi

  if [[ -f "$dest" ]]; then
    if diff -q "$src" "$dest" &>/dev/null; then
      already "Command: ${filename%.md}"
      return
    fi

    echo ""
    echo "  The command \"${filename%.md}\" already exists and is different"
    echo "  from the version in this installer."
    echo ""
    read -rp "  Overwrite it? (y/N) " answer
    if [[ "${answer,,}" != "y" ]]; then
      skipped "Command: ${filename%.md} (kept your existing version)"
      return
    fi
  fi

  cp "$src" "$dest"
  installed "Command: ${filename%.md}"
}

copy_command "check-oneview-setup.md"

# ── Step 7: Clone and install ralph ───────────────────────────────────
RALPH_DIR="${HOME}/.local/share/ralph"

info "Checking for ralph..."

if command -v ralph &>/dev/null; then
  already "ralph"
else
  if [[ -d "$RALPH_DIR" ]]; then
    info "ralph directory exists, pulling latest..."
    git -C "$RALPH_DIR" pull --ff-only 2>/dev/null || true
  else
    info "Downloading ralph..."
    git clone https://github.com/PlayaLink/ralph.git "$RALPH_DIR"
  fi

  info "Installing ralph..."
  (cd "$RALPH_DIR" && bash ./install.sh)

  if command -v ralph &>/dev/null; then
    installed "ralph"
  else
    warn "ralph was installed but isn't on your PATH yet."
    echo "  Add this line to your ~/.zshrc:"
    echo ""
    echo "    export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""
    echo "  Then restart your terminal or run: source ~/.zshrc"
    ACTIONS_INSTALLED+=("ralph (needs PATH update)")
  fi
fi

# ── Step 8: Print summary ────────────────────────────────────────────
echo ""
echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}  All done! Here's what happened:${NC}"
echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

if [[ ${#ACTIONS_INSTALLED[@]} -gt 0 ]]; then
  echo -e "  ${GREEN}Freshly installed:${NC}"
  for action in "${ACTIONS_INSTALLED[@]}"; do
    echo -e "    ${GREEN}✓${NC} ${action}"
  done
  echo ""
fi

if [[ ${#ACTIONS_ALREADY[@]} -gt 0 ]]; then
  echo -e "  ${CYAN}Already set up (no changes needed):${NC}"
  for action in "${ACTIONS_ALREADY[@]}"; do
    echo -e "    ${CYAN}✓${NC} ${action}"
  done
  echo ""
fi

if [[ ${#ACTIONS_SKIPPED[@]} -gt 0 ]]; then
  echo -e "  ${YELLOW}Skipped:${NC}"
  for action in "${ACTIONS_SKIPPED[@]}"; do
    echo -e "    ${YELLOW}⚠${NC} ${action}"
  done
  echo ""
fi

echo -e "  ${BOLD}What's next?${NC}"
echo ""
echo "  Open Claude Code and try these commands:"
echo "    /grill-me        Stress-test a design idea"
echo "    /write-a-prd     Turn an idea into a product requirements doc"
echo "    /prd-to-issues   Break a PRD into work items"
echo "    /commit          Save your changes with a good message"
echo ""
echo "  Check your OneView setup:"
echo "    /check-oneview-setup"
echo ""
