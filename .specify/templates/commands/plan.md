---
description: Execute the implementation planning workflow using the plan template to generate design artifacts.
handoffs:
  - label: Create Tasks
    agent: speckit.tasks
    prompt: Break the plan into tasks
    send: true
  - label: Create Checklist
    agent: speckit.checklist
    prompt: Create a checklist for the following domain...
scripts:
  sh: scripts/bash/setup-plan.sh --json
  ps: scripts/powershell/setup-plan.ps1 -Json
agent_scripts:
  sh: scripts/bash/update-agent-context.sh __AGENT__
  ps: scripts/powershell/update-agent-context.ps1 -AgentType __AGENT__
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

1. Set up planning context and resolve active spec paths.
2. Load the feature spec and constitution.
3. Fill the implementation plan template with concrete technical context.
4. Generate supporting design artifacts such as research, data model, quickstart, or contracts when the feature needs them.
5. Re-evaluate constitution gates after the design is complete.
6. Stop after planning and report the generated artifact paths.

## Key rules

- Resolve unknowns with research instead of guessing.
- Keep the plan traceable to product behavior.
- Record architecture, risks, validation, and rollout decisions explicitly.
