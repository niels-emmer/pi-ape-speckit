---
description: Perform a non-destructive cross-artifact consistency and quality analysis for the native `/spec:*` artifact set when `spec.md`, `plan.md`, and `tasks.md` exist.
---

## Repo Truth

- This repository's **primary checked-in platform workflow** uses `PRODUCT.md`, `TECH.md`, and
  `MILESTONES.md` under `specs/YYYY-MM-DD-kebab-feature/`.
- This command template applies to the **optional native `/spec:*` scaffold** that uses `spec.md`,
  `plan.md`, and `tasks.md`.
- This repo does **not** include the helper `scripts/` paths used in some upstream spec-kit examples.
  Resolve paths from checked-in files directly instead of assuming repo-local automation exists.

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Goal

Identify inconsistencies, duplications, ambiguities, and underspecified items across the three core
native-spec artifacts (`spec.md`, `plan.md`, `tasks.md`) before implementation. Run this only after the
native `/spec:*` flow has produced a complete `tasks.md`.

## Operating Constraints

**STRICTLY READ-ONLY**: Do **not** modify any files. Output a structured analysis report. Offer an
optional remediation plan, but do not apply edits automatically.

**Constitution Authority**: The project constitution in `.specify/memory/constitution.md` is
non-negotiable within this analysis scope. Constitution conflicts are automatically CRITICAL and require
adjustment of the relevant spec, plan, or tasks rather than silent reinterpretation.

## Execution Steps

### 1. Initialize Analysis Context

From repo root, determine whether the active feature is using the native `/spec:*` artifact set. Resolve:

- SPEC = `<feature-dir>/spec.md`
- PLAN = `<feature-dir>/plan.md`
- TASKS = `<feature-dir>/tasks.md`

Abort with a clear error if those native artifacts are missing. If the repo is instead using the primary
`PRODUCT.md` / `TECH.md` / `MILESTONES.md` workflow, say so explicitly rather than pretending the native
artifacts exist.

### 2. Load Artifacts (Progressive Disclosure)

Load only the minimal necessary context from each artifact:

**From `spec.md`:**

- overview/context
- functional requirements
- non-functional requirements
- user stories
- edge cases (if present)

**From `plan.md`:**

- architecture/stack choices
- data model references
- phases
- technical constraints

**From `tasks.md`:**

- task IDs
- descriptions
- phase grouping
- parallel markers `[P]`
- referenced file paths

**From the constitution:**

- `.specify/memory/constitution.md`

### 3. Build Semantic Models

Create internal representations (do not include raw artifacts in output):

- **Requirements inventory**: each functional + non-functional requirement with a stable key
- **User story/action inventory**: discrete user actions with acceptance criteria
- **Task coverage mapping**: map each task to one or more requirements or stories
- **Constitution rule set**: principle names and MUST/SHOULD normative statements

### 4. Detection Passes

Focus on high-signal findings. Limit to 50 findings total; aggregate the remainder in an overflow summary.

#### A. Duplication Detection

- Identify near-duplicate requirements
- Mark lower-quality phrasing for consolidation

#### B. Ambiguity Detection

- Flag vague adjectives lacking measurable criteria
- Flag unresolved placeholders (`TODO`, `TKTK`, `???`, `<placeholder>`, etc.)

#### C. Underspecification

- Requirements with verbs but missing object or measurable outcome
- User stories missing acceptance-criteria alignment
- Tasks referencing files or components not defined in spec/plan

#### D. Constitution Alignment

- Any requirement or plan element conflicting with a MUST principle
- Missing mandated sections or quality gates from the constitution

#### E. Coverage Gaps

- Requirements with zero associated tasks
- Tasks with no mapped requirement/story
- Non-functional requirements not reflected in tasks

#### F. Inconsistency

- Terminology drift across files
- Entities referenced in plan but absent in spec (or vice versa)
- Task ordering contradictions
- Conflicting requirements

### 5. Severity Assignment

- **CRITICAL**: violates constitution MUST, missing core artifact, or uncovered requirement that blocks
  baseline functionality
- **HIGH**: conflicting requirement, ambiguous security/performance requirement, or untestable criterion
- **MEDIUM**: terminology drift, missing non-functional coverage, underspecified edge case
- **LOW**: wording improvements or minor redundancy

### 6. Produce Compact Analysis Report

Output a Markdown report (no file writes) with:

## Specification Analysis Report

| ID  | Category    | Severity | Location(s) | Summary | Recommendation |
| --- | ----------- | -------- | ----------- | ------- | -------------- |

Also include:

- **Coverage Summary Table**
- **Constitution Alignment Issues**
- **Unmapped Tasks**
- **Metrics**: total requirements, total tasks, coverage %, ambiguity count, duplication count, critical count

### 7. Provide Next Actions

At the end of the report:

- recommend resolving CRITICAL issues before implementation
- if only LOW/MEDIUM issues exist, say whether the user may proceed
- suggest the next command or artifact to refine

### 8. Offer Remediation

Ask whether the user wants concrete remediation edits suggested for the top issues, but do not apply them
automatically.
