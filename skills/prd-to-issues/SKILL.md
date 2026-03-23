---
name: prd-to-issues
description: Break a PRD into independently-grabbable GitHub issues using vertical slices. Use when user wants to convert a PRD to issues, create work items, or break down a requirements doc into tasks.
---

# PRD to Issues

Break a PRD (Product Requirements Document) into individual GitHub issues that the team can pick up and work on independently.

**What's a GitHub issue?** Think of it as a task card — it describes one piece of work, who it's for, and what "done" looks like. Issues live in your project's GitHub repo where the team can discuss, assign, and track them.

## Process

### 1. Find the PRD

Ask the user for the PRD's GitHub issue number (or URL).

If the PRD is not already in your context window, fetch it with `gh issue view <number>` (with comments).

### 2. Explore the project (optional)

If you haven't already looked at the project files, do so to understand what exists today.

### 3. Draft the work items

Break the PRD into **vertical slices** — each issue is a thin piece of work that cuts through the full stack end-to-end (from the user interface down to the data layer), rather than just one layer at a time.

Think of it like slicing a cake vertically instead of horizontally — each slice has a bit of every layer, and each slice is a complete, demoable piece of work on its own.

Slices may be 'HITL' or 'AFK':
- **HITL** (Human in the Loop) — needs someone to make a decision, review a design, or provide input before it can be completed
- **AFK** (Away from Keyboard) — can be fully implemented and merged without waiting on anyone

Prefer AFK over HITL where possible — more work can happen in parallel that way.

<vertical-slice-rules>
- Each slice delivers a narrow but COMPLETE path through every layer (data, logic, UI, tests)
- A completed slice is demoable or verifiable on its own
- Prefer many thin slices over few thick ones
</vertical-slice-rules>

### 4. Review with the user

Present the proposed breakdown as a numbered list. For each slice, show:

- **Title**: short descriptive name
- **Type**: HITL / AFK
- **Blocked by**: which other slices (if any) must complete first
- **User stories covered**: which user stories from the PRD this addresses

Ask the user:

- Does the granularity feel right? (too big / too small)
- Are the dependency relationships correct?
- Should any items be merged or split further?
- Are the correct items marked as HITL and AFK?

Iterate until the user approves the breakdown.

### 5. Create the GitHub issues

For each approved slice, create a GitHub issue using `gh issue create`. Use the issue template below.

Create issues in dependency order (blockers first) so you can reference real issue numbers in the "Blocked by" field.

<issue-template>
## Parent PRD

#<prd-issue-number>

## What to build

A concise description of this piece of work. Describe the end-to-end behavior — what the user will experience — not layer-by-layer implementation details. Reference specific sections of the parent PRD rather than duplicating content.

## Acceptance criteria

- [ ] Criterion 1
- [ ] Criterion 2
- [ ] Criterion 3

## Blocked by

- Blocked by #<issue-number> (if any)

Or "None - can start immediately" if no blockers.

## User stories addressed

Reference by number from the parent PRD:

- User story 3
- User story 7

</issue-template>

Do NOT close or modify the parent PRD issue.
