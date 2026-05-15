# Azure Control Matrix

This matrix maps Azure best-practice controls to the stages where they should be enforced.

| Stage | Objective | Required Controls | Primary Evidence | Owner | Enforcement |
| --- | --- | --- | --- | --- | --- |
| Intent / Product | Define the platform behavior clearly | `PRODUCT.md` numbered invariants, scope boundaries, non-goals, acceptance criteria | Checked-in `PRODUCT.md` | Spec Author + Platform Engineer | Human review |
| Technical design | Prove architectural quality | `TECH.md`, `Cloud Risk Assessment`, `Azure Best Practice Alignment`, Microsoft guidance references, exception log | Checked-in `TECH.md` | PlatformArchitect + Reviewer | Human review |
| Planning | Turn design into executable work | Environment targets, dependencies, validation commands, rollout order, smoke checks | Plan artifact, task list, `MILESTONES.md` | Platform Engineer | Human review |
| Implementation | Keep code aligned to the approved design | Module boundaries, provider pinning, variable validation, explicit outputs, remote state configuration | Terraform/OpenTofu source under `infra/terraform/` | Implementer | PR review |
| Build validation | Catch structural drift early | `fmt`, `init -backend=false`, `validate`, `tflint`, `checkov`/`tfsec`, optional cost analysis | CI logs, workflow results | CI pipeline | Automated |
| Plan review | Confirm change intent before deployment | Reviewed plan artifact, target environment variables, identity/RBAC review, exception approvals | Saved plan output, approval record | Platform owner / reviewer | Human + automated |
| Runtime governance | Prevent or flag unsafe Azure changes | Azure Policy initiatives, RBAC, tagging requirements, diagnostics enforcement, location restrictions, public exposure controls | Policy assignments, compliance results, Azure activity logs | Platform team | Automated |
| Post-deploy audit | Verify the deployed state matches the spec | Smoke checks, policy compliance review, drift review, milestone update | Audit notes, `MILESTONES.md`, Azure evidence | Reviewer + Platform Engineer | Human review |
| Exceptions | Control deviations from the standard | Time-bound exemption, rationale, compensating controls, approver, follow-up date | `TECH.md`, `MILESTONES.md`, policy exemption record | Platform owner | Human review |

## Currently implemented in this repo

1. Checked-in `PRODUCT.md`, `TECH.md`, and `MILESTONES.md` for the active platform feature
2. Constitution-level requirements for `Cloud Risk Assessment` and `Azure Best Practice Alignment`
3. Terraform/OpenTofu source under `infra/terraform/`
4. Local validation evidence for `fmt` and `validate`
5. A checked-in GitHub Actions workflow for `fmt`, backend-disabled `init`, `validate`, `tflint`, and advisory `checkov`
6. A checked-in `policy_baseline` Terraform module that can create a first subscription-level Azure Policy initiative and assignment

## Currently enforced or proven end-to-end

Only claim these controls as enforced or proven when evidence exists for the specific environment:

- CI has actually run for the branch or PR in question
- the target environment has a reviewed plan artifact
- the target environment has been applied successfully in Azure
- Azure Policy assignments exist at the intended scope
- post-apply smoke checks and compliance review have been completed

This repository does **not** treat the mere presence of a workflow file or a Terraform module as proof that
those controls have already run successfully in a real environment.

## Target-state / recommended controls

These are the controls the repo is aiming to make routine for production-impacting changes:

1. Checked-in `PRODUCT.md` and `TECH.md`
2. `Cloud Risk Assessment` and `Azure Best Practice Alignment` in `TECH.md`
3. Terraform/OpenTofu `fmt`, `init`, `validate`, and reviewed `plan`
4. Static analysis in CI (`tflint`, `checkov`/`tfsec`)
5. Reviewed plan before apply when target-environment credentials are available
6. Azure Policy baseline for tags, locations, diagnostics, and public-exposure guardrails
7. Azure-side smoke checks and policy compliance review after apply

## Recommended evidence to retain

- PR link or review reference
- Validation command output or CI run link
- Plan approval evidence
- Azure Policy compliance snapshot
- `MILESTONES.md` update describing the change and any residual risk
