### 2026-05-15 17:32:00 - Initialized spec workflow

Initialized `.specify/` for native spec workflows, recorded repository spec conventions in `AGENTS.md`,
and established the default spec root at `specs/YYYY-MM-DD-kebab-feature/`.

### 2026-05-15 17:32:30 - Completed initial research and spec drafting

Created a research report grounded in Microsoft Learn and Azure ALZ references, then drafted
`PRODUCT.md` and `TECH.md` for the Core Hub-and-Spoke Networking baseline. The current technical
recommendation is subscription-scope Bicep with `az deployment sub validate` as the required pre-complete
validation gate.

### 2026-05-15 17:40:00 - Researched gateway and private DNS decision branches

Added a focused research report on two unresolved design decisions: whether v1 should deploy actual
VPN/ExpressRoute gateways or reserve only the gateway path, and how much Private DNS zone inventory
should ship in the first baseline. Current recommendation: reserve `GatewaySubnet` and gateway transit
intent in v1, and keep Private DNS zones curated and parameter-driven rather than exhaustive.

### 2026-05-15 17:43:00 - Resolved gateway decision for v1

Accepted the recommendation to reserve `GatewaySubnet` and preserve gateway-transit-compatible peering,
while deferring actual VPN/ExpressRoute gateway resources to a later hybrid-connectivity spec. Updated
`PRODUCT.md` and `TECH.md` to remove this as an open question.

### 2026-05-15 17:45:00 - Chosen curated Private DNS zone strategy

Accepted the recommendation to keep Private DNS zones curated and parameter-driven in v1 rather than
shipping a broad default catalog. Updated `PRODUCT.md` and `TECH.md`; the remaining DNS question is now
which exact starter zones belong in the first environment parameter files.

### 2026-05-15 17:55:00 - Pivoted technical design to Terraform/OpenTofu

Rebuilt `TECH.md` so the implementation starts with Terraform/OpenTofu rather than Bicep. Added a
supporting research report covering remote state, backend locking, validation flow, and the implications
of replacing Azure-native deployment validation with `tofu`/`terraform` validation and plan review.
`PRODUCT.md` stayed unchanged because the desired infrastructure behavior did not change.

### 2026-05-15 17:58:00 - Replaced the completion gate in the spec

Updated `TECH.md` so the spec now explicitly treats OpenTofu/Terraform formatting, initialization,
validation, and plan generation as the required completion gate. Removed the old `az deployment sub
validate` follow-up and reframed the remaining risk as preventing validation-process drift.

### 2026-05-15 18:10:00 - Scaffolded the Terraform/OpenTofu implementation skeleton

Created the initial `infra/terraform/` layout with remote-state bootstrap files, reusable child modules,
and environment roots for `dev` and `prod`. Verified that `terraform fmt -check -recursive
infra/terraform` passes and that both environment roots validate successfully with `terraform validate`
after `init -backend=false`.
