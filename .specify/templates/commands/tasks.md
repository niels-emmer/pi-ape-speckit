---
description: Generate an actionable, dependency-ordered tasks.md for the feature based on available design artifacts.
handoffs:
  - label: Analyze For Consistency
    agent: speckit.analyze
    prompt: Run a project analysis for consistency
    send: true
  - label: Implement Project
    agent: speckit.implement
    prompt: Start the implementation in phases
    send: true
scripts:
  sh: scripts/bash/check-prerequisites.sh --json
  ps: scripts/powershell/check-prerequisites.ps1 -Json
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

1. Load the active feature's plan and design artifacts.
2. Extract user stories, dependencies, and implementation boundaries.
3. Produce a dependency-ordered `tasks.md` organized by user story.
4. Use strict checklist formatting with file paths in each task.
5. Highlight parallel work opportunities and MVP scope.
6. Report task counts and readiness for implementation.
