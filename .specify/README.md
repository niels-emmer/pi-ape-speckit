# Native Spec Workflows

This repository includes **two different spec workflows**.

## 1. Primary repo truth for platform work

For this repository, the primary checked-in source of truth for Azure platform changes lives under:

- `specs/YYYY-MM-DD-kebab-feature/PRODUCT.md`
- `specs/YYYY-MM-DD-kebab-feature/TECH.md`
- `specs/YYYY-MM-DD-kebab-feature/MILESTONES.md`
- optional `specs/.../research/*.md`

Use this workflow for substantive platform design, governance, implementation planning, and audit.

## 2. Optional native `/spec:*` scaffold

The `.specify/` directory also carries the native `@ifi/pi-spec` scaffold and templates. That scaffold is
available if you intentionally want to work in the native `spec.md` / `plan.md` / `tasks.md` style.
Those artifacts are **not** the primary checked-in platform contract for this repo unless you choose to
use that workflow explicitly.

## Repository conventions

- Spec root: `specs/`
- Spec naming: `specs/YYYY-MM-DD-kebab-feature/`
- Primary repo artifacts: `PRODUCT.md`, `TECH.md`, `MILESTONES.md`
- Research artifacts: `research/YYYY-MM-DD-<purpose>.md`

## Useful commands

### `@ifi/pi-spec`

- `/spec:init`
- `/spec:constitution <principles>`
- `/spec:specify <feature description>`
- `/spec:clarify`
- `/spec:plan`
- `/spec:tasks`
- `/spec:analyze`
- `/spec:implement`
- `/spec:status`
- `/spec:next`

### `@capyup/pi-specs`

- `/specs <feature>`
- `/specs-research <topic>`
- `/specs-product <feature>`
- `/specs-tech <feature>`
- `/specs-implement <spec-dir>`
- `/specs-audit [area]`

## Runtime notes

- Project-specific workflow memory lives under `.specify/memory/`.
- Reusable workflow templates live under `.specify/templates/`.
- Checked-in feature specs live under `specs/`.
- Checked-in governance references and review checklists live under `governance/`.
- For this project, Azure platform changes follow `Spec -> Plan -> Implement -> Audit` and must record
  Azure best-practice alignment in `TECH.md`.
- The command templates under `.specify/templates/commands/` are generic scaffold content. This repo does
  **not** include the helper `scripts/` paths referenced by some upstream spec-kit examples, so treat any
  command-template script references as illustrative unless you add those scripts yourself.
