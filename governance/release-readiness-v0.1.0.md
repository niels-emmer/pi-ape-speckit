# Release Readiness: v0.1.0

This checklist captures the current release posture for the first GitHub release.

## Recommended release framing

**Current recommendation**: release `v0.1.0` as a **spec-driven starter / baseline scaffold** rather than
as a fully Azure-proven production baseline.

Why:
- the repository structure, governance, and Terraform/OpenTofu implementation are now coherent
- local validation passes
- CI is checked in
- but the checked-in environment roots have not yet been proven by a live Azure `plan` / `apply` from this
  repo

## Status summary

| Area | Status | Notes |
| --- | --- | --- |
| Repo structure | Ready | Core repo structure, specs, governance docs, and Terraform layout are present |
| Documentation truth | Ready | Human docs were audited and patched to reflect current truth boundaries |
| Terraform/OpenTofu local validation | Ready | `fmt` and `validate` pass locally for bootstrap, dev, and prod roots |
| CI workflow | Ready and verified | Workflow file is checked in and has passed on PR `#1` |
| Azure Policy baseline code | Ready in repo | Module and example env wiring exist; live Azure proof still pending |
| Real Azure plan evidence | Blocked / pending | Still needed for a stronger release claim |
| Real Azure apply evidence | Blocked / pending | Still needed for a stronger release claim |
| CHANGELOG / contributor docs | Ready | Added for release readiness |
| PR / issue templates | Ready | Added in `.github/` |
| Version pinning | Ready | npm dependencies are pinned for reproducibility |
| License decision | Ready | MIT license selected and added to the repo |
| Branch protection / required checks | Ready | `main` now requires PR review plus passing checks |
| PR review / merge readiness | Pending review | PR `#1` is blocked only by the required approving review |

## Release gates

### Required before tagging `v0.1.0`

- [x] Docs audited for truth
- [x] CHANGELOG present
- [x] CONTRIBUTING / SECURITY / CODE_OF_CONDUCT present
- [x] PR and issue templates present
- [x] Local Terraform/OpenTofu validation passes
- [x] GitHub workflow verified on a real PR run
- [x] Maintainer confirmed release framing: starter scaffold
- [x] Maintainer confirmed licensing posture: MIT
- [ ] PR approved and merged to `main`

### Strongly recommended before calling the release production-usable

- [ ] Successful real Azure `plan` for `dev`
- [ ] Successful real Azure `apply` for `dev` or equivalent non-prod environment
- [ ] Smoke-check evidence captured
- [ ] Policy assignment evidence captured
- [ ] Release notes finalized from actual validation evidence

## Manual GitHub settings to confirm

Completed:
- pull requests are now required for `main`
- status checks are now required for `main`

Still optional / recommended:
- protect release tags if applicable
- enable private vulnerability reporting if desired
- confirm repository visibility and MIT licensing match long-term intent

## Suggested next execution order

1. Get PR `#1` approved and merged to `main`
2. Run a real `terraform plan` for `dev`
3. If acceptable, run a real `terraform apply` in a safe Azure environment
4. Capture smoke-check evidence
5. Finalize release notes
6. Tag `v0.1.0` as a starter scaffold release
