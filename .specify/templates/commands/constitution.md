---
description: Create or update the project constitution from interactive or provided principle inputs, ensuring all dependent templates stay in sync.
handoffs:
  - label: Build Specification
    agent: speckit.specify
    prompt: Implement the feature specification based on the updated constitution. I want to build...
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

Update `.specify/memory/constitution.md` by replacing placeholders or stale principles with concrete, testable governance.

Required outcomes:

1. Fill all required constitution sections with concrete project rules.
2. Bump the constitution version using semver.
3. Keep dependent templates aligned when principles materially change.
4. Write the updated constitution back to disk.

## Final Output

Summarize:

- New version and bump rationale
- Files updated for consistency
- Any remaining TODOs
- Suggested commit message
