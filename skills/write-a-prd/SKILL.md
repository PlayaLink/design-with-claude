---
name: write-a-prd
description: Create a PRD (Product Requirements Document) through a guided conversation, project exploration, and structured design, then submit as a GitHub issue. Use when user wants to write a PRD, plan a new feature, or formalize a design idea.
---

This skill helps you turn an idea into a structured Product Requirements Document (a PRD). A PRD captures what you want to build, who it's for, and how it should work — so that anyone on the team can understand and implement it.

You may skip steps if you don't consider them necessary.

1. Ask the user for a detailed description of the problem they want to solve and any ideas they have for the solution. Encourage them to think about the user's perspective — who has this problem, and what does their experience look like today?

2. Explore the project files to understand the current state of things and verify what the user has described.

3. Interview the user about every aspect of this plan until you reach a shared understanding. Walk down each branch of the design tree, resolving dependencies between decisions one-by-one. **Ask questions ONE AT A TIME** — present a single question, wait for the user's answer, then move to the next. Do not dump all questions in a single message. This keeps the conversation focused and avoids being overwhelming.

   Focus on questions a designer would care about:
   - What's the user flow? What screens or states are involved?
   - What happens when things go wrong (error states, empty states)?
   - How does this affect the overall navigation and information architecture?
   - Are there accessibility considerations?
   - What existing patterns or components can be reused?

4. Sketch out the major pieces that need to be built or changed. Look for opportunities to create reusable components or patterns that can be shared across the project.

   A well-designed component hides complexity behind a simple interface — it does a lot of work internally but is easy to use from the outside.

   Check with the user that these pieces match their expectations. Ask which parts they want tested.

5. Once you have a complete understanding of the problem and solution, use the template below to write the PRD. The PRD should be submitted as a GitHub issue (a GitHub issue is like a task card that the team can track and discuss).

<prd-template>

## Problem Statement

The problem that the user is facing, from the user's perspective. Describe the pain point and who experiences it.

## Solution

The solution to the problem, from the user's perspective. Describe the desired experience.

## User Stories

A LONG, numbered list of user stories. Each user story follows this pattern:

1. As a [type of user], I want [a feature or capability], so that [benefit or outcome]

<user-story-example>
1. As a patient using the portal, I want to see my upcoming appointments at a glance, so that I can plan my week without digging through multiple screens
2. As a clinic manager, I want to filter the provider schedule by specialty, so that I can quickly find available time slots for referrals
</user-story-example>

This list should be extensive and cover all aspects of the feature — happy paths, edge cases, and error scenarios.

## Implementation Decisions

A list of key decisions that were made. This can include:

- The components or modules that will be built or changed
- How different parts of the system will talk to each other
- Design decisions and trade-offs
- Data or schema changes
- How the UI flow works
- Specific interactions and behaviors

Do NOT include specific file paths or code snippets. They may end up being outdated very quickly.

## Testing Decisions

A list of testing decisions that were made. Include:

- What kinds of testing make sense (does the feature need visual testing, user flow testing, etc.)
- Which components will be tested
- Examples of similar tests in the project, if any

## Out of Scope

What this PRD intentionally does NOT cover. Being clear about boundaries prevents scope creep.

## Further Notes

Any additional context, links to designs, related features, or things to keep in mind.

</prd-template>
