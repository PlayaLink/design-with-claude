---
allowed-tools: Bash(git add:*), Bash(git status:*), Bash(git commit:*)
name: commit
description: Create a git commit. Use when the user wants to save their changes with a clear message.
---

## What's a commit?

A commit is like saving a snapshot of your work. It records what changed and why, so you (and your team) can look back at the history of a project and understand each change.

## Context

- Current git status: !`git status`
- Current changes: !`git diff HEAD`
- Current branch: !`git branch --show-current`
- Recent commits: !`git log --oneline -10`

## Your task

Based on the above changes, create a single git commit with a clear, descriptive message.

Write the commit message in plain language — describe what changed and why. Follow the style of the recent commits shown above so things stay consistent.

You have the capability to call multiple tools in a single response. Stage the files and create the commit using a single message. Do not use any other tools or do anything else. Do not send any other text or messages besides these tool calls.
