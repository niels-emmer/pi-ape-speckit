# Azure Platform Review Checklist

**Purpose**: Verify that Azure platform changes in this repo align to the approved spec, Azure best
practices, and the repository's delivery controls.

**Use this checklist during**:
- spec review
- pull request review
- pre-apply plan review
- post-deploy audit

## 1. Spec Readiness

- [ ] `PRODUCT.md` defines numbered, testable invariants for every Azure capability and resource family in scope.
- [ ] `TECH.md` matches the current implementation direction and does not rely on superseded tooling or assumptions.
- [ ] `TECH.md` includes both `Cloud Risk Assessment` and `Azure Best Practice Alignment`.
- [ ] Research references are cited when Microsoft guidance materially influenced the design.
- [ ] `MILESTONES.md` records the key decisions, pivots, and governance exceptions.

## 2. Azure Well-Architected Alignment

### Security
- [ ] Identity uses Microsoft Entra ID, managed identities, or federated workload identity where possible.
- [ ] Secrets, backend credentials, and sensitive tokens are not committed to source control.
- [ ] Public exposure is minimized and any public endpoint has an explicit rationale.
- [ ] Least-privilege RBAC is defined for operators, pipelines, and workload identities.
- [ ] Diagnostic and audit data needed for security operations is enabled or intentionally deferred with rationale.

### Reliability
- [ ] Blast radius is understood and scoped by environment, state file, and subscription/resource-group boundaries.
- [ ] Recovery, rollback, and partial-failure behavior are documented.
- [ ] Quota, regional, and dependency risks are captured in `Cloud Risk Assessment`.
- [ ] Changes avoid destructive replacement unless explicitly reviewed and approved.

### Cost Optimization
- [ ] Expensive Azure services and SKUs are identified.
- [ ] Lower-environment cost-reduction posture is documented.
- [ ] Diagnostics, DDoS, premium SKUs, or other optional cost drivers are intentional.
- [ ] Cost exceptions or tradeoffs are documented.

### Operational Excellence
- [ ] Validation commands and evidence are defined before implementation is considered complete.
- [ ] Ownership for deployment, monitoring, support, and follow-up actions is clear.
- [ ] Required tags, diagnostics, and monitoring destinations are documented.
- [ ] Operational runbooks or smoke-check expectations are identified.

### Performance Efficiency
- [ ] Service/SKU choices are justified against expected scale and future growth.
- [ ] Azure service limits or scale constraints are documented where relevant.
- [ ] Capacity, region, and feature availability assumptions are explicit.

## 3. Terraform/OpenTofu Quality

- [ ] `terraform fmt -check -recursive infra/terraform` or the OpenTofu equivalent passes.
- [ ] `init`, `validate`, and `plan` commands are documented for each environment root.
- [ ] Remote state uses separate backend keys per environment.
- [ ] Provider versions are pinned and upgrades are reviewed intentionally.
- [ ] Variable validation or preconditions guard against invalid address spaces, reserved subnet misuse, and other unsafe inputs.
- [ ] Module outputs and interfaces are explicit enough for downstream composition.

## 4. Build-Time Governance

- [ ] CI runs formatting and validation checks for the Terraform/OpenTofu stack.
- [ ] Linting/static analysis is configured (for example `tflint` and `checkov`/`tfsec`).
- [ ] Cost visibility is addressed for meaningful changes, either in CI or pre-apply review.
- [ ] Build-time policy checks are aligned with the runtime policy baseline.
- [ ] Plan artifacts are reviewed before apply when credentials and target environment access are available.

## 5. Runtime Governance

- [ ] Azure Policy controls are defined for required tags, allowed locations, diagnostics, and public exposure guardrails.
- [ ] Runtime enforcement scope is clear (management group, subscription, resource group, or environment).
- [ ] Any policy exemptions are time-bound and include rationale and approver.
- [ ] RBAC assignments use least privilege and are tracked as part of the change.

## 6. Release and Audit Evidence

- [ ] The implementation matches the approved `PRODUCT.md` and `TECH.md` intent.
- [ ] Smoke-check expectations are listed for post-apply verification.
- [ ] Policy compliance results are captured after deployment.
- [ ] `MILESTONES.md` is updated with what changed, what was validated, and any unresolved follow-ups.
