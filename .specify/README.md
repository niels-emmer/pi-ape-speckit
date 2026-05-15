# Native Spec Workflows

This repository is initialized for two complementary pi spec workflows:

- `@ifi/pi-spec` provides the native `/spec:*` scaffold and lifecycle commands.
- `@capyup/pi-specs` provides the `/specs*` PRODUCT.md / TECH.md workflow.

## Repository conventions

- Spec root: `specs/`
- Spec naming: `specs/YYYY-MM-DD-kebab-feature/`
- Primary artifacts: `PRODUCT.md`, `TECH.md`, `MILESTONES.md`
- Research artifacts: `research/YYYY-MM-DD-<purpose>.md`

## Useful commands

- `/spec:init`
- `/spec:constitution <principles>`
- `/spec:specify <feature description>`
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
- For this project, Azure platform changes follow `Spec -> Plan -> Implement -> Audit`.
