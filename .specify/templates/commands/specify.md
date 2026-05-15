---
description: Create or update the checked-in feature specification from a natural-language feature description.
handoffs:
  - label: Build Technical Plan
    agent: speckit.plan
    prompt: Create a plan for the approved specification direction.
  - label: Clarify Spec Requirements
    agent: speckit.clarify
    prompt: Clarify specification requirements.
    send: true
---

## Repo Truth

- This repository's primary checked-in platform workflow uses `PRODUCT.md`, `TECH.md`, and
  `MILESTONES.md` under `specs/YYYY-MM-DD-kebab-feature/`.
- The optional native `/spec:*` scaffold may instead use `spec.md`.
- This repo does **not** include helper scripts that automatically create branches or feature folders.
  Follow the checked-in repo conventions directly.

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

1. Create or identify the next feature workspace using the repo's checked-in naming convention.
2. Load the appropriate specification template for the chosen workflow.
3. Turn the feature request into testable user stories, requirements, edge cases, and success criteria.
4. Limit unresolved ambiguities and prefer informed defaults that can be reviewed explicitly.
5. Write the resulting specification to the prepared checked-in spec path.
6. Generate a requirements-quality checklist and report readiness for clarification or planning.

## Artifact rules

- For the repo's primary platform workflow, create or update `PRODUCT.md`, `TECH.md`, and
  `MILESTONES.md` in `specs/YYYY-MM-DD-kebab-feature/`.
- For the optional native `/spec:*` workflow, create or update `spec.md` and related native artifacts.
- Do not imply that branch creation or feature scaffolding is automated unless the repo actually includes
  that automation.
