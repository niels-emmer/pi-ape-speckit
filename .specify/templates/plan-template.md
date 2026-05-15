# Implementation Plan: [FEATURE]

**Branch**: `[###-feature-name]` | **Date**: [DATE] | **Spec**: [link]
**Input**: Native `/spec:*` feature specification from `/specs/[###-feature-name]/spec.md`, or the repo's primary checked-in platform spec artifacts when that workflow is in use.

**Note**: This template belongs to the native `.specify/` scaffold. In this repository, the primary checked-in platform workflow usually uses `PRODUCT.md`, `TECH.md`, and `MILESTONES.md` under `specs/YYYY-MM-DD-kebab-feature/`. Adapt this template to the artifact model that actually exists instead of assuming `spec.md`-style files are present.

## Summary

[Extract from feature spec: primary requirement + technical approach from research]

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: [e.g., Python 3.11, Swift 5.9, Rust 1.75 or NEEDS CLARIFICATION]  
**Primary Dependencies**: [e.g., FastAPI, UIKit, LLVM or NEEDS CLARIFICATION]  
**Storage**: [if applicable, e.g., PostgreSQL, CoreData, files or N/A]  
**Testing**: [e.g., pytest, XCTest, cargo test or NEEDS CLARIFICATION]  
**Target Platform**: [e.g., Linux server, iOS 15+, WASM or NEEDS CLARIFICATION]
**Project Type**: [e.g., library/cli/web-service/mobile-app/compiler/desktop-app or NEEDS CLARIFICATION]  
**Performance Goals**: [domain-specific, e.g., 1000 req/s, 10k lines/sec, 60 fps or NEEDS CLARIFICATION]  
**Constraints**: [domain-specific, e.g., <200ms p95, <100MB memory, offline-capable or NEEDS CLARIFICATION]  
**Scale/Scope**: [domain-specific, e.g., 10k users, 1M LOC, 50 screens or NEEDS CLARIFICATION]

## Azure Best Practice Alignment

<!--
  ACTION REQUIRED: For Azure-impacting work, map the design to the relevant
  Azure Well-Architected Framework pillars and cite the Microsoft guidance that
  materially shaped the approach. Use N/A only with a clear justification.
-->

**Relevant Guidance**: [e.g., Azure Well-Architected Framework, CAF, Azure Architecture Center, Microsoft Learn links]

### Security

[Identity model, least privilege, network exposure, secrets handling, policy guardrails]

### Reliability

[Failure domains, state/recovery, blast radius, rollout/rollback, dependency resilience]

### Cost Optimization

[SKU strategy, lower-environment posture, cost hotspots, budgets/alerts, optional components]

### Operational Excellence

[Deployment workflow, diagnostics, ownership, runbooks, validation and audit evidence]

### Performance Efficiency

[Scale assumptions, SKU/performance rationale, quotas, service limits, future growth path]

### Runtime Governance

[Azure Policy controls, CI/static analysis gates, exception process, required approvals]

## Constitution Check

_GATE: Must pass before Phase 0 research. Re-check after Phase 1 design._

- [ ] `PRODUCT.md` defines numbered, testable invariants for every Azure resource or platform behavior in scope.
- [ ] `TECH.md` includes both `Cloud Risk Assessment` and `Azure Best Practice Alignment`.
- [ ] The relevant WAF pillars are addressed with evidence or an explicit N/A rationale.
- [ ] Build-time validation commands and evidence are defined (`fmt`, `init`, `validate`, `plan`, plus lint/static analysis as needed).
- [ ] Runtime controls are identified (Azure Policy, RBAC, diagnostics, monitoring, tagging, networking guardrails).
- [ ] Any exception includes rationale, compensating controls, approver, and review/expiry date.

## Project Structure

### Documentation (this feature)

```text
# Native `/spec:*` flow
specs/[###-feature]/
├── spec.md
├── plan.md              # This file when using the native planning scaffold
├── research.md          # Optional Phase 0 output
├── data-model.md        # Optional Phase 1 output
├── quickstart.md        # Optional Phase 1 output
├── contracts/           # Optional Phase 1 output
└── tasks.md             # Typically created after planning
```

For this repository's primary platform workflow, the equivalent checked-in artifacts are usually:

```text
specs/YYYY-MM-DD-kebab-feature/
├── PRODUCT.md
├── TECH.md
├── MILESTONES.md
└── research/
```

### Source Code (repository root)

<!--
  ACTION REQUIRED: Replace the placeholder tree below with the concrete layout
  for this feature. Delete unused options and expand the chosen structure with
  real paths (e.g., apps/admin, packages/something). The delivered plan must
  not include Option labels.
-->

```text
# [REMOVE IF UNUSED] Option 1: Single project (DEFAULT)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# [REMOVE IF UNUSED] Option 2: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# [REMOVE IF UNUSED] Option 3: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure: feature modules, UI flows, platform tests]
```

**Structure Decision**: [Document the selected structure and reference the real
directories captured above]

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation                  | Why Needed         | Simpler Alternative Rejected Because |
| -------------------------- | ------------------ | ------------------------------------ |
| [e.g., 4th project]        | [current need]     | [why 3 projects insufficient]        |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient]  |
