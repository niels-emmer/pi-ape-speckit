---
description: Identify underspecified areas in the current feature spec by asking up to 5 highly targeted clarification questions and encoding answers back into the spec.
handoffs:
  - label: Build Technical Plan
    agent: speckit.plan
    prompt: Create a plan for the spec. I am building with...
scripts:
  sh: scripts/bash/check-prerequisites.sh --json --paths-only
  ps: scripts/powershell/check-prerequisites.ps1 -Json -PathsOnly
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

Goal: Detect and reduce ambiguity or missing decision points in the active feature specification and record the clarifications directly in the spec file.

Key rules:

- Ask at most 5 high-impact clarification questions.
- Present exactly one question at a time.
- Recommend an answer when multiple valid options exist.
- After each accepted answer, update the spec immediately.
- Stop early if critical ambiguities are already resolved or the user says to proceed.

## Completion

When finished, report:

- Number of questions asked and answered
- Path to the updated spec
- Sections touched
- Deferred or outstanding clarifications
- Suggested next command
