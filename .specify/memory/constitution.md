# PI APE Speckit Constitution

## Core Principles

### I. Spec-First Delivery

All non-trivial platform changes MUST follow the `Spec -> Plan -> Implement -> Audit` lifecycle.
`PRODUCT.md` defines observable behavior, `TECH.md` defines implementation shape, and implementation
must not start until the relevant spec is approved enough to build.

### II. Azure Resources as Testable Invariants

Every Azure resource introduced or changed by this repository MUST be represented in `PRODUCT.md` as a
numbered, testable invariant. If a resource is important enough to deploy, it is important enough to
state why it exists and how operators will know it is correct.

### III. Bicep-First Platform Changes

Bicep is the default infrastructure language for Azure platform resources in this repository. All
subscription-scoped infrastructure changes MUST be safe to validate with `az deployment sub validate`
before they are considered complete.

### IV. Secure and Operable by Default

Platform designs MUST default to private connectivity, least privilege, diagnostic visibility, and
repeatable tagging. Shared platform services belong in dedicated platform subscriptions or resource
groups, not in workload spokes.

### V. Cloud Risk Assessment Required

Every `TECH.md` MUST include a `Cloud Risk Assessment` section covering quota, cost, regional
constraints, blast radius, dependency risks, and validation limits.

## Additional Constraints

- Prefer Azure CLI and Bicep-native validation over custom wrappers.
- Never require local state files or long-lived secrets in the repository.
- Use parameter files for environment-specific values and keep deployable defaults explicit.

## Delivery Workflow

1. Write or update `PRODUCT.md`.
2. Write or update `TECH.md`.
3. Implement only after approval.
4. Validate with the required Azure CLI command for the deployment scope.
5. Record meaningful milestones in `MILESTONES.md`.

## Governance

This constitution supersedes ad hoc workflow preferences for this repository. Amendments require a
checked-in update, a clear rationale, and review by the platform owner. Compliance is verified during
spec review, implementation review, and final audit.

**Version**: 1.0.0 | **Ratified**: 2026-05-15 | **Last Amended**: 2026-05-15
