---
description: Execute the implementation plan by processing and executing all tasks defined in tasks.md
scripts:
  sh: scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks
  ps: scripts/powershell/check-prerequisites.ps1 -Json -RequireTasks -IncludeTasks
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

1. Load `tasks.md`, `plan.md`, and supporting design artifacts for the active feature.
2. Refuse to proceed automatically if required checklist gates are incomplete unless the user explicitly overrides.
3. Execute work phase by phase, respecting dependencies and parallel markers.
4. Mark completed tasks as `[x]` in `tasks.md`.
5. Validate the completed implementation against the plan and feature requirements.
6. Report what was completed, what failed, and what remains.

## Important rules

- Complete setup and foundational work before story-specific work.
- Prefer test-first execution when tests are part of the task plan.
- Stop on blocking failures and explain the next recovery step.
- Keep implementation and task status aligned.
