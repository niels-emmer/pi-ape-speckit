# Azure Policy Baseline

This document defines the runtime guardrails that should back the repo's spec and CI controls.

## Purpose

Use Azure Policy to enforce or audit the platform rules that should not depend only on human review.
Start with a small baseline that covers high-value, low-ambiguity controls, then expand once teams are
comfortable with the operational model.

## Suggested initiative scope

Assign the first initiative at the management-group or platform-subscription scope used by the shared
connectivity environment.

## Implemented in this repo now

The checked-in Terraform module `infra/terraform/modules/policy_baseline/` currently implements:

- **Allowed locations**
- **Required tags** on resources and resource groups
- **Approved public IP names**
- **Optional diagnostics audit** (`AuditIfNotExists`) for selected shared network resource types when a
  Log Analytics workspace ID is supplied

The example `dev` and `prod` environment roots include `policy_config` inputs for this module.

## Recommended next controls (not yet implemented in the current module)

These controls are still recommended, but this document does **not** claim they are already implemented in
`modules/policy_baseline/`:

| Control Area | Example Policy Intent | Initial Effect | Target Effect | Notes |
| --- | --- | --- | --- | --- |
| Public network access | Disable or deny public network access for supported PaaS services in platform-managed scopes | Audit | Deny | Scope carefully to services where private access is the standard |
| Approved SKUs / tiers | Limit service SKUs when cost or compliance requires it | Audit | Deny | Apply only where the platform standard is well understood |
| Resource locks / deletion protection | Require deletion protection on critical shared resources where supported | Audit | DeployIfNotExists / Manual | Some resource types may need operational rather than policy enforcement |
| Additional diagnostics auto-remediation | Move from audit to managed deployment where operationally safe | AuditIfNotExists | DeployIfNotExists | Ensure workspace/identity prerequisites exist first |

## Rollout approach

1. Start in `Audit` or `AuditIfNotExists` mode where appropriate.
2. Review violations and tune exclusions.
3. Move mature controls to `Deny`, `Modify`, or `DeployIfNotExists` only after the operational impact is
   understood.
4. Review the initiative regularly as new platform capabilities are added.

## Exemptions

Every exemption should include:

- business or platform rationale
- compensating controls
- approver
- scope
- expiry/review date
- link back to the checked-in `TECH.md` and `MILESTONES.md`

Do not create indefinite exemptions without a recurring review process.

## Relationship to repo controls

- `PRODUCT.md` explains the desired behavior.
- `TECH.md` explains why the behavior is designed that way and how it aligns to WAF pillars.
- CI validates the source before deployment.
- Azure Policy validates or enforces the deployed runtime posture.
- `infra/terraform/modules/policy_baseline/` is the checked-in implementation path for the first
  subscription-level baseline in this repository.

## Truth boundary

This document describes the intended runtime baseline and the part of it that is implemented in code.
It does **not** by itself prove that the policy baseline has already been assigned, enforced, or validated
in a live Azure environment from this repository.
