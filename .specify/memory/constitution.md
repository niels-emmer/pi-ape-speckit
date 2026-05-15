# PI APE Speckit Constitution

## Core Principles

### I. Spec-First Delivery

All non-trivial platform changes MUST follow the `Spec -> Plan -> Implement -> Audit` lifecycle.
`PRODUCT.md` defines observable behavior, `TECH.md` defines implementation shape and control strategy, and
implementation must not start until the relevant spec is approved enough to build.

### II. Azure Resources as Testable Invariants

Every Azure resource introduced or changed by this repository MUST be represented in `PRODUCT.md` as a
numbered, testable invariant. If a resource is important enough to deploy, it is important enough to
state why it exists, how operators will know it is correct, and which downstream capability it enables.

### III. Azure Best Practice Alignment

Every `TECH.md` MUST include an `Azure Best Practice Alignment` section that explains how the design
aligns to the relevant Azure Well-Architected Framework pillars: Security, Reliability,
Cost Optimization, Operational Excellence, and Performance Efficiency. Designs MUST also cite the
relevant Azure Architecture Center, Cloud Adoption Framework, or Microsoft Learn guidance when those
sources materially shape the architecture.

### IV. Terraform/OpenTofu-First Platform Changes

Terraform/OpenTofu-compatible HCL is the default infrastructure language for Azure platform resources in
this repository. Shared-environment infrastructure changes MUST be safe to validate with
`fmt -> init -> validate -> plan` before they are considered complete. Remote state MUST use separate
backend keys per environment and MUST NOT depend on long-lived secrets committed to the repository.

### V. Secure and Operable by Default

Platform designs MUST default to private connectivity, least privilege, Microsoft Entra ID-backed
access, diagnostic visibility, and repeatable tagging. Shared platform services belong in dedicated
platform subscriptions or resource groups, not inside workload spokes, and every design MUST identify
how operators will observe, troubleshoot, and safely roll forward or back.

### VI. Policy-Enforced Governance and Exceptions

Azure best practices MUST be enforced at design time, build time, and runtime. This means checked-in
spec review criteria, automated CI validation, and Azure Policy or equivalent runtime controls for the
most important guardrails. Any exception MUST be documented in `TECH.md` and `MILESTONES.md` with the
rationale, compensating controls, approver, and review/expiry date.

## Additional Constraints

- Use Azure Well-Architected Framework, Azure Architecture Center, and Cloud Adoption Framework guidance
  as the default source of truth when a platform design choice is not self-evident.
- Prefer OpenTofu as the documented CLI and keep all HCL Terraform-compatible unless a clear operational
  benefit justifies divergence.
- Never require local shared state, checked-in backend credentials, or long-lived secrets in the repo.
- Every production-impacting design MUST define tagging, diagnostics, identity, networking, cost/quota,
  and validation expectations explicitly.
- Shared environments MUST use remote state and reviewed plan artifacts before apply.

## Delivery Workflow

1. Research and write or refine `PRODUCT.md`.
2. Write or refine `TECH.md`, including `Cloud Risk Assessment` and `Azure Best Practice Alignment`.
3. Review the spec, risks, controls, and any requested exceptions before implementation.
4. Implement only from the approved direction.
5. Pass build-time governance checks appropriate to the change, including formatting, initialization,
   validation, linting/static analysis, and plan review where credentials are available.
6. Apply only from a reviewed plan with an approved workload identity.
7. Record meaningful milestones, post-apply smoke checks, and policy compliance outcomes.

## Governance

This constitution supersedes ad hoc workflow preferences for this repository. Compliance is verified
through spec review, implementation review, CI checks, Azure Policy compliance review, and final audit.
Amendments require a checked-in update, a clear rationale, and review by the platform owner.
Non-compliant changes MUST be blocked or tracked as explicit, time-bound exceptions.

**Version**: 2.0.0 | **Ratified**: 2026-05-15 | **Last Amended**: 2026-05-15
