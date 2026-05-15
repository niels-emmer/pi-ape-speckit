---
description: Generate a custom checklist for the current feature based on user requirements.
---

## Repo Truth

- This repository's primary checked-in platform workflow uses `PRODUCT.md`, `TECH.md`, and
  `MILESTONES.md`.
- This checklist template can also be used with the optional native `/spec:*` flow when `spec.md`,
  `plan.md`, and `tasks.md` exist.
- This repo does **not** include the helper `scripts/` paths used in some upstream spec-kit examples.
  Resolve feature paths from checked-in files directly.

## Checklist Purpose: "Unit Tests for English"

**CRITICAL CONCEPT**: Checklists are **UNIT TESTS FOR REQUIREMENTS WRITING**. They validate the quality,
clarity, and completeness of requirements in a given domain.

**NOT for verification/testing**:

- ❌ NOT "Verify the button clicks correctly"
- ❌ NOT "Test error handling works"
- ❌ NOT "Confirm the API returns 200"
- ❌ NOT checking whether code or infrastructure already behaves correctly

**FOR requirements quality validation**:

- ✅ "Are visual hierarchy requirements defined for all card types?" (completeness)
- ✅ "Is 'prominent display' quantified with specific sizing/positioning?" (clarity)
- ✅ "Are hover state requirements consistent across all interactive elements?" (consistency)
- ✅ "Are accessibility requirements defined for keyboard navigation?" (coverage)
- ✅ "Does the spec define what happens when the logo image fails to load?" (edge cases)

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Execution Steps

1. **Set up context**
   - Determine whether the active feature is using native `/spec:*` artifacts or the repo's primary
     `PRODUCT.md` / `TECH.md` / `MILESTONES.md` workflow.
   - Resolve absolute paths to the checked-in files that actually exist.

2. **Clarify intent dynamically**
   - Derive up to THREE contextual clarifying questions only when the user's request materially leaves the
     checklist scope ambiguous.

3. **Understand the request**
   - Combine `$ARGUMENTS` and any clarifying answers.
   - Derive the checklist theme (for example: security, review, deploy, networking, governance).
   - Use the checked-in artifacts as the source of truth; do not hallucinate missing context.

4. **Load feature context**
   - If using the native scaffold: read `spec.md`, `plan.md`, and `tasks.md` when present.
   - If using the repo's primary platform workflow: read `PRODUCT.md`, `TECH.md`, and supporting docs such
     as `MILESTONES.md` or `governance/*.md` when relevant.

5. **Generate the checklist**
   - Create a checklist file in the appropriate checked-in location for the chosen workflow.
   - Use a short, descriptive filename based on the domain.
   - Preserve existing checklist content rather than silently replacing it.
   - Focus every item on requirement quality, not implementation testing.

6. **Structure reference**
   - Follow the canonical checklist structure from `templates/checklist-template.md`.
   - Replace scaffold references such as `spec.md` with the actual repo artifacts in use.

7. **Report**
   - Output the checklist path, item count, and whether the run created a new file or appended to an
     existing one.

## Anti-Examples: What NOT To Do

**❌ WRONG - These test implementation, not requirements:**

```markdown
- [ ] CHK001 - Verify landing page displays 3 episode cards
- [ ] CHK002 - Test hover states work correctly on desktop
```

**✅ CORRECT - These test requirements quality:**

```markdown
- [ ] CHK001 - Are the number and layout of featured episodes explicitly specified?
- [ ] CHK002 - Are hover state requirements consistently defined for all interactive elements?
```
