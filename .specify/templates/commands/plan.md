---
description: Execute the implementation-planning workflow using the artifact model that the active feature actually uses.
handoffs:
  - label: Create Tasks
    agent: speckit.tasks
    prompt: Break the approved plan into tasks.
    send: true
  - label: Create Checklist
    agent: speckit.checklist
    prompt: Create a requirements-quality checklist for the approved plan.
---

## Repo Truth

- This repository's primary checked-in platform workflow uses `PRODUCT.md`, `TECH.md`, and
  `MILESTONES.md` under `specs/YYYY-MM-DD-kebab-feature/`.
- The optional native `/spec:*` scaffold may also generate `spec.md`, `plan.md`, and `tasks.md`.
- This repo does **not** include the helper `scripts/` paths used in some upstream spec-kit examples.
  Build planning context from checked-in files directly.

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

1. Resolve the active feature path and determine which artifact model is in use.
2. Load the governing specification and the constitution.
3. Fill the implementation plan template with concrete technical context.
4. Generate supporting design artifacts such as research, data model, quickstart, or contracts only when
   they are actually needed.
5. Re-evaluate constitution gates after the design is complete.
6. Stop after planning and report the generated artifact paths.

## Key rules

- Resolve unknowns with research instead of guessing.
- Keep the plan traceable to approved product behavior.
- Record architecture, risks, validation, rollout decisions, and governance expectations explicitly.
- Do not imply helper scripts or auto-generated files exist unless they are actually present in the repo.
