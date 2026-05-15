# Contributing

Thanks for contributing to `pi-ape-speckit`.

This repository is a **spec-driven Azure platform engineering** repo. Contributions should improve either:

- the checked-in platform specifications
- the Terraform/OpenTofu implementation
- the governance and review controls
- the supporting contributor experience

## Core workflow

For non-trivial changes, follow:

**Spec -> Plan -> Implement -> Audit**

Use the checked-in repo contract in:

- `AGENTS.md`
- `.specify/memory/constitution.md`
- `governance/`
- `specs/`

## Before opening a PR

1. Make sure the docs still reflect truth.
2. Update the relevant checked-in spec artifacts when behavior or implementation direction changes.
3. Record notable design or implementation decisions in `MILESTONES.md` when appropriate.
4. Run the local validation steps that apply to your change.

For Terraform/OpenTofu changes, the minimum local validation is:

```bash
terraform fmt -check -recursive infra/terraform
terraform -chdir=infra/terraform/bootstrap-state init -backend=false
terraform -chdir=infra/terraform/bootstrap-state validate
terraform -chdir=infra/terraform/environments/dev init -backend=false
terraform -chdir=infra/terraform/environments/dev validate
terraform -chdir=infra/terraform/environments/prod init -backend=false
terraform -chdir=infra/terraform/environments/prod validate
```

## Pull request expectations

A good PR for this repo should:

- explain the problem and intended outcome
- link the governing spec or research when relevant
- call out any risk, operational impact, or policy implication
- mention any known follow-up work
- keep documentation, code, and governance artifacts aligned

## Scope guidance

### Good contributions
- Improve or refine `PRODUCT.md`, `TECH.md`, or `MILESTONES.md`
- Improve Terraform/OpenTofu module quality, validation, or documentation
- Improve governance controls, review checklists, or release readiness
- Fix documentation drift or truth-boundary problems

### Changes that need extra care
- Breaking repo-convention changes
- Azure Policy effect escalation from audit to deny/remediation
- Changes that alter environment layout, naming, addressing, or state strategy
- Changes that change the repo's source-of-truth artifacts

## Commit and review style

- Prefer small, reviewable commits.
- Keep file paths explicit in task and PR descriptions.
- Be honest about what is implemented, validated, and merely planned.
- Do not claim live Azure correctness without Azure evidence.

## Questions

If a contribution needs a policy, licensing, or release-direction decision, open an issue or PR and call
out the decision clearly rather than guessing.
