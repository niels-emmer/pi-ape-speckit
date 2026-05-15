---
description: Execute an approved implementation plan using the artifact set that actually exists for the active feature.
---

## Repo Truth

- This repository's primary checked-in platform workflow uses `PRODUCT.md`, `TECH.md`, and
  `MILESTONES.md`.
- The optional native `/spec:*` scaffold may also produce `tasks.md`, `plan.md`, and related artifacts.
- This repo does **not** include the helper `scripts/` paths used in some upstream spec-kit examples.
  Resolve the active artifact set from checked-in files directly.

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

1. Load the approved implementation artifacts for the active feature.
2. Refuse to proceed automatically if required review or checklist gates are incomplete unless the user
   explicitly overrides.
3. Execute work phase by phase, respecting dependencies and parallel markers when a native `tasks.md`
   exists.
4. Keep implementation status aligned with the checked-in artifacts that the team is actually using.
5. Validate the completed implementation against the approved plan and feature requirements.
6. Report what was completed, what failed, and what remains.

## Artifact rules

- If the feature uses the native `/spec:*` flow, operate on `tasks.md`, `plan.md`, and the supporting
  design artifacts.
- If the feature uses the repo's primary platform workflow, treat `PRODUCT.md`, `TECH.md`,
  `MILESTONES.md`, and any explicit task list or milestone log as the controlling artifacts.
- Do not claim task completion against files that do not exist.

## Important rules

- Complete setup and foundational work before story-specific work.
- Prefer test-first execution when tests are part of the approved task plan.
- Stop on blocking failures and explain the next recovery step.
- Keep implementation evidence and checked-in status aligned.
