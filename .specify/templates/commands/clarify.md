---
description: Identify underspecified areas in the current feature specification by asking a small number of targeted clarification questions and recording the accepted answers in the checked-in spec artifacts.
handoffs:
  - label: Build Technical Plan
    agent: speckit.plan
    prompt: Create a plan for the approved specification direction.
---

## Repo Truth

- This repository's primary checked-in platform workflow uses `PRODUCT.md`, `TECH.md`, and
  `MILESTONES.md`.
- The optional native `/spec:*` scaffold may use `spec.md` instead.
- This repo does **not** include the helper `scripts/` paths used in some upstream spec-kit examples.
  Resolve the active spec files directly from the repo structure.

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

Goal: detect and reduce ambiguity or missing decision points in the active checked-in specification and
record the clarifications directly in the appropriate spec file.

Key rules:

- Ask at most 5 high-impact clarification questions.
- Present exactly one question at a time.
- Recommend an answer when multiple valid options exist.
- After each accepted answer, update the relevant checked-in spec immediately.
- Stop early if critical ambiguities are already resolved or the user says to proceed.

## Artifact selection

- If the feature is being managed through the repo's primary platform workflow, update `PRODUCT.md` or
  `TECH.md` as appropriate and record notable decisions in `MILESTONES.md` when needed.
- If the feature is intentionally using the native `/spec:*` scaffold, update `spec.md`.
- Do not pretend both artifact models exist if only one is present.

## Completion

When finished, report:

- number of questions asked and answered
- path(s) to the updated spec artifact(s)
- sections touched
- deferred or outstanding clarifications
- suggested next command
