---
description: Create or update the feature specification from a natural language feature description.
handoffs:
  - label: Build Technical Plan
    agent: speckit.plan
    prompt: Create a plan for the spec. I am building with...
  - label: Clarify Spec Requirements
    agent: speckit.clarify
    prompt: Clarify specification requirements
    send: true
scripts:
  sh: scripts/bash/create-new-feature.sh "{ARGS}"
  ps: scripts/powershell/create-new-feature.ps1 "{ARGS}"
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

1. Create the next feature workspace and branch for the feature description.
2. Load the spec template.
3. Turn the feature request into testable user stories, requirements, edge cases, and success criteria.
4. Limit unresolved ambiguities and prefer informed defaults.
5. Write the resulting specification to the prepared spec path.
6. Generate a requirements-quality checklist and report readiness for clarification or planning.
