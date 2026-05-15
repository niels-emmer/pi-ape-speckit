# Security Policy

## Supported release line

At the moment, the active release line is:

- `0.1.x`

Because this repository is still early, security fixes may be delivered by updating the most recent
release rather than maintaining multiple supported branches.

## Reporting a vulnerability

Please **do not** open a public GitHub issue for a suspected security vulnerability.

Instead:

1. Use GitHub Security Advisories / private vulnerability reporting if enabled for the repository.
2. If private reporting is not enabled, contact the repository maintainers through the approved private
   channel for this project.
3. Include enough detail to reproduce and assess the problem safely:
   - affected files or modules
   - expected vs actual behavior
   - impact assessment
   - any proof-of-concept details that are necessary for maintainers

## What counts as sensitive in this repo

Examples include:

- leaked secrets, credentials, or tokens
- unsafe Terraform/OpenTofu patterns that could expose privileged infrastructure
- policy or RBAC mistakes that materially weaken guardrails
- documentation that incorrectly instructs contributors to handle secrets unsafely

## Disclosure expectations

- Please give maintainers reasonable time to assess and fix the issue before public disclosure.
- We will aim to acknowledge reports promptly and communicate next steps once triage is complete.

## Repo-specific caution

This repository contains infrastructure patterns and governance guidance. A vulnerability may be in:

- the Terraform/OpenTofu code
- the documented operational guidance
- the review or policy baseline assumptions

Please report any of those if they create a meaningful security risk.
