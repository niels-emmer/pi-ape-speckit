---
description: Generate an actionable, dependency-ordered task list for the active feature based on the design artifacts that actually exist.
handoffs:
  - label: Analyze For Consistency
    agent: speckit.analyze
    prompt: Run a project analysis for consistency.
    send: true
  - label: Implement Project
    agent: speckit.implement
    prompt: Start the implementation in phases.
    send: true
---

## Repo Truth

- This repository's primary checked-in platform workflow uses `PRODUCT.md`, `TECH.md`, and
  `MILESTONES.md`.
- The optional native `/spec:*` scaffold may also generate `tasks.md`.
- This repo does **not** include the helper `scripts/` paths used in some upstream spec-kit examples.
  Resolve feature context from checked-in files directly.

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

1. Load the active feature's plan and design artifacts.
2. Extract user stories, dependencies, and implementation boundaries.
3. Produce a dependency-ordered task list organized by user story or milestone.
4. Use strict checklist formatting with exact file paths in each task.
5. Highlight parallel work opportunities and MVP scope.
6. Report task counts and readiness for implementation.

## Artifact rules

- If the feature uses the native `/spec:*` scaffold, generate or update `tasks.md`.
- If the feature uses the repo's primary platform workflow, create the task list in the agreed checked-in
  location and keep it traceable to `PRODUCT.md`, `TECH.md`, and `MILESTONES.md`.
- Do not claim a `tasks.md` exists if the repo is using only the primary platform-spec workflow.
