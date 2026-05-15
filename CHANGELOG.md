# Changelog

All notable changes to this repository will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html) for repository releases.

## [Unreleased]

### Planned
- Live Azure plan/apply evidence for the first environment release gate
- Additional Azure Policy controls beyond the initial baseline
- Further release automation and repo governance hardening

## [0.1.0] - 2026-05-15

### Added
- Spec-first repository structure for Azure platform engineering work
- Checked-in `PRODUCT.md`, `TECH.md`, `MILESTONES.md`, and supporting research for the first hub-and-spoke feature
- Terraform/OpenTofu-compatible infrastructure layout under `infra/terraform/`
- Initial reusable networking modules and example `dev` / `prod` environment roots
- Subscription-level Azure Policy baseline module with example environment configuration
- Governance documentation for review, control mapping, and policy-baseline rollout
- GitHub Actions workflow for Terraform validation, TFLint, and advisory Checkov scanning
- Release-readiness, contribution, security, code-of-conduct, quickstart, and release-notes documentation

### Changed
- Repository governance now explicitly requires Azure Best Practice Alignment and Cloud Risk Assessment
- Documentation has been audited to distinguish current repo truth, optional scaffold behavior, target-state controls, and historical context
- npm dependency declarations are pinned to the currently installed package versions for reproducibility

### Known limitations
- This release does **not** claim a successful live Azure `plan` / `apply` from the checked-in environment roots yet
- The GitHub workflow is present, but this changelog does **not** claim branch protection or required-check settings are already configured in GitHub
- The initial Azure Policy baseline is intentionally limited to locations, tags, approved public IP names, and optional diagnostics audit
- This release is intentionally positioned as a **starter / baseline scaffold** until live Azure execution evidence is attached
