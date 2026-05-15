# Azure Governance Baseline

This directory holds the checked-in governance artifacts that turn Azure best practices into repeatable
project controls.

## Files

- `azure-platform-review-checklist.md` — reviewer checklist for specs, plans, builds, and releases
- `azure-control-matrix.md` — control mapping across design, build, runtime, and audit stages
- `azure-policy-baseline.md` — initial Azure Policy initiative scope, rollout posture, and exemption model
- `release-readiness-v0.1.0.md` — first-release readiness checklist, posture, and outstanding blockers

## How to use these artifacts

1. Use `PRODUCT.md` to define the platform behavior as testable invariants.
2. Use `TECH.md` to explain implementation, cloud risks, and Azure best-practice alignment.
3. Use the review checklist during spec review, PR review, and pre-release approval.
4. Use the control matrix when deciding which checks belong in human review, CI, or Azure Policy.
5. Use the policy baseline to define the first management-group or subscription guardrails.
6. Use the release-readiness file to separate what is implemented, what is proven, and what still blocks a confident first release.

These artifacts are meant to work together with `AGENTS.md`, `.specify/memory/constitution.md`, and the
Terraform/OpenTofu validation workflow.
