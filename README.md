# Design with Claude

A one-command installer that sets up a UX designer's Claude Code environment with curated skills, [ralph](https://github.com/PlayaLink/ralph) (an autonomous AI coding agent), and a `/check-oneview-setup` command.

## Quickstart

```bash
git clone https://github.com/PlayaLink/design-with-claude.git
cd design-with-claude
./install.sh
```

That's it. The installer handles everything — it checks what's already on your machine, installs what's missing, and skips what's already there. Safe to re-run anytime.

## Prerequisites

- **Mac** (macOS)
- **Homebrew** — if you don't have it, the installer will tell you how to get it
- **Claude Code** — already installed and working ([install guide](https://docs.anthropic.com/en/docs/claude-code))

## What's Included

### Skills

Skills are prompts that teach Claude how to help you with specific tasks. After installing, use them by typing the command in Claude Code.

| Command | What it does |
|---------|-------------|
| `/grill-me` | Interviews you about a design or plan, questioning every assumption until the idea is solid |
| `/write-a-prd` | Walks you through creating a Product Requirements Document — turns a rough idea into a structured spec |
| `/prd-to-issues` | Takes a PRD and breaks it into individual GitHub issues the team can pick up |
| `/commit` | Saves your current changes to Git with a clear, descriptive message |

### Ralph

[Ralph](https://github.com/PlayaLink/ralph) is an autonomous AI coding agent that can pick up GitHub issues and implement them — writing code, running tests, and opening pull requests. After you break a PRD into issues with `/prd-to-issues`, ralph can work through them.

### `/check-oneview-setup`

A command that scans your machine and checks whether you have everything needed to run OneView locally — Node.js, Docker, AWS CLI, and 11 other dependencies. It reports what's working, what's missing, and gives you plain-language fix instructions.

## Two Development Paths

### Basic: Plan Mode + `/grill-me`

Best for getting started. Open Claude Code in a project directory, switch to plan mode, and use `/grill-me` to flesh out your idea. Claude will interview you until the plan is solid, then you can ask it to help implement.

### Advanced: `/grill-me` → PRD → Issues → Ralph

The full workflow:

1. **`/grill-me`** — Stress-test your design idea with Claude
2. **`/write-a-prd`** — Turn the refined idea into a formal PRD (saved as a GitHub issue)
3. **`/prd-to-issues`** — Break the PRD into individual, implementable work items
4. **`ralph run`** — Let ralph autonomously work through the issues, writing code and opening PRs

## Learn More

See the UXD "Design with Claude" pages on the [CHG Confluence wiki](https://chghealthcare.atlassian.net/wiki) for full educational context, walkthroughs, and team conventions.
