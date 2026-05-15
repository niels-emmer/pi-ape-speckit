# Tech Spec: Core Hub-and-Spoke Networking

Product spec: `specs/2026-05-15-core-hub-and-spoke-networking/PRODUCT.md`
Research:
- `specs/2026-05-15-core-hub-and-spoke-networking/research/2026-05-15-azure-landing-zone-network-reference-study.md`
- `specs/2026-05-15-core-hub-and-spoke-networking/research/2026-05-15-hybrid-gateway-and-private-dns-decisions.md`
- `specs/2026-05-15-core-hub-and-spoke-networking/research/2026-05-15-terraform-opentofu-pivot.md`

## Context

Current repository state is intentionally lightweight but governed:

- `AGENTS.md` defines the `PlatformArchitect` persona and requires the `Spec -> Plan -> Implement -> Audit`
  lifecycle, PRODUCT invariants for every Azure resource, and both `Cloud Risk Assessment` and
  `Azure Best Practice Alignment` sections in `TECH.md`.
- `package.json` installs `@capyup/pi-specs` and `@ifi/pi-spec`, and the repository now includes an
  initial Terraform/OpenTofu implementation skeleton under `infra/terraform/`.
- `.specify/` contains the spec workflow scaffold, while `governance/` contains review checklists,
  control mappings, and the initial Azure Policy baseline.
- `infra/terraform/modules/policy_baseline/` now implements the first subscription-level runtime policy
  baseline in code, but this spec does **not** claim that those policy definitions or assignments have
  already been proven by live Azure apply from this repo.

The product behavior remains the same: traditional hub-and-spoke Azure Landing Zone networking with a
platform-owned hub, parameterized spokes, centralized routing, and centralized DNS. What changes in this
revision is the implementation approach: **IaC is now Terraform / OpenTofu from the start**.

This decision supersedes the previous Bicep-first assumption. The acceptance gate for this spec is now
**OpenTofu/Terraform validation and plan review**, not `az deployment sub validate`. The implementation
plan below uses **OpenTofu as the default CLI** with a Terraform-compatible HCL layout. If teams prefer
Terraform, they should be able to use the same configuration with equivalent commands.

## Azure Best Practice Alignment

### Security

- Prefer Microsoft Entra ID-backed authentication for Terraform/OpenTofu backend access and operational
  access; do not rely on checked-in storage keys or long-lived secrets.
- Keep shared network security controls centralized in the hub via Azure Firewall rather than letting
  each spoke define ad hoc egress patterns.
- Preserve workload isolation by placing shared services in the hub and by avoiding direct spoke-to-spoke
  peerings.
- Treat diagnostics, tagging, RBAC, and runtime policy as required controls rather than optional review
  reminders.

### Reliability

- Isolate state by environment and backend key so lower and higher environments do not share mutable
  state.
- Keep the hub design additive: spokes can be added later without requiring destructive replacement of
  the hub or previously deployed spokes.
- Reserve `GatewaySubnet` and compatible peering flags now so later hybrid connectivity does not force a
  redesign of the core topology.
- Use variable validation, plan review, and post-apply smoke checks to catch overlapping address spaces,
  Azure reserved subnet misuse, and dependency-order issues before they become outages.

### Cost Optimization

- Lower environments can omit or reduce optional components such as DDoS association or diagnostics
  destinations when those costs are not justified yet.
- Environment-root modules make it easier to tune lower-cost and higher-cost variants without hiding the
  cost tradeoffs in conditional sprawl.
- Keep Private DNS zone inventory curated and parameter-driven so the baseline only deploys the zones it
  actually needs.

### Operational Excellence

- Keep the spec, implementation, milestones, governance checklist, and CI workflow checked in together so
  the review process is reproducible.
- Use `fmt`, `init`, `validate`, and reviewed `plan` output as the core environment rollout gate, while
  also keeping CI lint/static-analysis checks aligned with the same design intent.
- Require `Cloud Risk Assessment`, `Azure Best Practice Alignment`, and policy expectations to be updated
  whenever the design changes materially.
- Distinguish between controls that are checked into the repo, controls that are enforced in CI, and
  controls that have actually been exercised in a live Azure environment.

### Performance Efficiency

- Use modular, environment-rooted HCL so the baseline can scale from zero spokes to multiple spokes
  without rewriting the orchestration model.
- Keep service choices explicit and parameter-driven so SKU and feature decisions can be revisited as the
  platform grows.
- Record quota, region, and service-limit assumptions during design review so expansion work starts from
  known constraints rather than trial-and-error.

### Runtime Governance

- Back the checked-in design and CI controls with Azure Policy guardrails for locations, tags,
  diagnostics, and public exposure.
- Treat policy exemptions as time-bound design exceptions with rationale, approver, and review date.

## Proposed changes

### 1. IaC selection and execution model

**Primary choice: OpenTofu-compatible Terraform HCL**

Use Terraform/OpenTofu from the first implementation because:

- the team has now chosen Terraform/OpenTofu as the strategic IaC direction
- the hub-and-spoke baseline maps cleanly to reusable HCL child modules
- remote state, plan output, and provider-based graph execution are acceptable tradeoffs for this repo
- the same HCL structure can usually be executed by OpenTofu and Terraform with minimal behavioral drift

**Runtime recommendation**

- Document **OpenTofu** as the primary CLI for local and CI usage
- Keep provider and module syntax Terraform-compatible
- Avoid engine-specific features unless there is a clear operational benefit

This gives the project an open-source default without forcing a second configuration dialect.

### 2. Proposed repository layout

```text
infra/
└── terraform/
    ├── bootstrap-state/
    │   ├── main.tf
    │   ├── providers.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── modules/
    │   ├── resource_group/
    │   ├── hub_network/
    │   ├── firewall_policy/
    │   ├── firewall/
    │   ├── bastion/
    │   ├── dns_resolver/
    │   ├── private_dns_zones/
    │   ├── route_tables/
    │   ├── spoke_network/
    │   ├── vnet_peering/
    │   ├── diagnostics/
    │   └── policy_baseline/
    ├── environments/
    │   ├── dev/
    │   │   ├── backend.hcl
    │   │   ├── main.tf
    │   │   ├── providers.tf
    │   │   ├── variables.tf
    │   │   ├── outputs.tf
    │   │   └── terraform.tfvars
    │   └── prod/
    │       ├── backend.hcl
    │       ├── main.tf
    │       ├── providers.tf
    │       ├── variables.tf
    │       ├── outputs.tf
    │       └── terraform.tfvars
    └── README.md
```

### 3. Deployment scope and orchestration

This design uses **root modules per environment**, not one monolithic root with deep conditional logic.
Each environment root module is responsible for:

- selecting the target Azure subscription and provider settings
- configuring the remote backend using environment-specific state keys
- passing environment-specific values into shared child modules
- composing hub resources and zero or more spokes in dependency order
- exporting outputs for downstream landing zone composition

Why this is preferred:

- state is isolated per environment
- plan output is easier to review
- promotion paths are clearer
- lower environments can omit costly optional resources without making the root module unreadable

### 4. Module responsibilities

#### `modules/resource_group`

Creates required resource groups for the environment slice so the rest of the configuration can remain
module-driven and predictable.

#### `modules/hub_network`

Creates the hub VNet and required shared-service subnets. Reserved subnet names must be explicit where
Azure requires them, including `AzureFirewallSubnet`, `AzureBastionSubnet`, and `GatewaySubnet`.
`GatewaySubnet` should be sized at `/27` or larger so later VPN/ExpressRoute gateway introduction does
not force hub readdressing.

#### `modules/firewall_policy` and `modules/firewall`

Create the central Azure Firewall policy and firewall instance used as the shared routed security
boundary for centralized egress and spoke-to-spoke flows.

#### `modules/bastion`

Creates Azure Bastion in the hub for operator access patterns that should not require direct public IPs on
workload resources.

#### `modules/dns_resolver` and `modules/private_dns_zones`

Create hub-based private DNS resolver endpoints and the centrally managed private DNS zones and links
needed for the initial Private Link-ready baseline. The zone module must consume a curated,
parameter-driven list rather than hardcoding a broad Azure-wide catalog.

#### `modules/route_tables`

Create route tables for centralized routing. Route configuration must allow selective enablement so a
spoke can opt into or out of centralized routing based on environment or use case.

#### `modules/spoke_network`

Create each spoke VNet from a spoke definition object. The module must be iteration-safe so additional
spokes can be added by variable change without redesigning the root module.

#### `modules/vnet_peering`

Create hub-to-spoke and spoke-to-hub peerings with the correct toggles for gateway transit and remote
gateway use. In v1, these settings preserve future hybrid compatibility without deploying actual gateway
resources.

#### `modules/diagnostics`

Associate diagnostic settings when a monitoring destination is provided. The module should be optional so
lower environments can avoid hard dependencies on observability infrastructure not yet present.

#### `modules/policy_baseline`

Create and assign a subscription-level Azure Policy initiative that captures the first runtime guardrails
for the platform subscription, including allowed locations, required tags, approved public IP names, and
optional audit of diagnostics on selected shared network resource types.

### 5. Input model

Each environment root module should expose variables equivalent to the earlier Bicep shape:

- `location`
- `platform_tags`
- `hub_config`
  - `name`
  - `address_space`
  - subnet CIDRs for firewall, bastion, dns resolver, gateway, and management if used
  - `enable_ddos_protection`
  - `ddos_plan_id`
- `dns_config`
  - `private_dns_zone_names` (curated starter set plus later environment expansion)
  - resolver endpoint subnet references
  - optional forwarding targets
- `monitoring_config`
  - `log_analytics_workspace_id`
  - `enable_diagnostics`
- `policy_config`
  - `enable`
  - `initiative_name`
  - `assignment_name`
  - `allowed_locations`
  - `required_tags`
  - `allowed_public_ip_names`
  - policy effect overrides for locations, tags, public IPs, and diagnostics audit
- `spokes`
  - `name`
  - `address_space`
  - `subnets`
  - `enable_centralized_routing`
  - `use_remote_gateway`
  - `tags`

The root module should allow **zero spokes**, so the hub can be deployed first and expanded later.

### 6. State management

For this implementation, **state is remote Terraform/OpenTofu state stored in Azure Blob Storage**.

#### Backend approach

Use the `azurerm` backend with one state object per environment. OpenTofu documents that this backend:

- stores state in Azure Blob Storage
- supports state locking and consistency checking using Azure native blob capabilities

#### Bootstrap strategy

Remote state introduces a bootstrap dependency, so the repo should separate backend creation from the main
platform stack:

- `infra/terraform/bootstrap-state/` creates the storage account, blob container, and related RBAC for
  remote state
- bootstrap can run once with temporary local state or in a separate admin pipeline
- after bootstrap, environment roots use `backend.hcl` files to bind to the remote state location

#### Authentication model

Prefer **Microsoft Entra ID authentication** for backend access, not storage account keys checked into the
repo. Engineers and CI identities that need backend access should receive the minimum required blob role,
for example `Storage Blob Data Contributor`, on the state container or storage account.

Sensitive backend values and credentials must not be hardcoded into source files. They should come from:

- environment variables
- secure CI secret stores
- federated workload identity where available

#### State isolation rules

- each environment must have its own backend key
- long-lived shared state across multiple environments is prohibited
- destructive refactors that would require manual state surgery must be explicitly documented in
  `MILESTONES.md` and reviewed before apply

### 7. End-to-end deployment flow

```mermaid
flowchart TD
  A[Bootstrap remote state] --> B[Select environment root module]
  B --> C[tofu fmt -check -recursive]
  C --> D[tofu init -backend-config=backend.hcl]
  D --> E[tofu validate]
  E --> F[tofu plan -var-file=terraform.tfvars -out=core-hub-spoke.tfplan]
  F --> G[Review plan output]
  G --> H[tofu apply core-hub-spoke.tfplan]
  H --> I[Post-apply smoke checks and Azure verification]
```

Equivalent Terraform commands are acceptable if the project standardizes on `terraform` instead of `tofu`.

## Cloud Risk Assessment

| Risk | Why it matters | Mitigation |
| --- | --- | --- |
| Remote state bootstrap gap | Terraform/OpenTofu cannot use the remote backend until backend infrastructure already exists. | Separate backend bootstrap into its own stack or admin pipeline and document it as a prerequisite. |
| State locking and concurrency | Multiple engineers or CI runs can corrupt changes if state is not shared and locked correctly. | Use the `azurerm` backend with blob-backed locking and require remote backend usage for all shared environments. |
| Sensitive data exposure | Backend credentials or plan artifacts can leak secrets if values are hardcoded. | Use Entra ID or secret-backed environment variables; never commit secrets or backend credentials to the repo. |
| Address space overlap | Overlapping hub/spoke CIDRs break peering and future hybrid connectivity. | Enforce variable validation for CIDR structure, keep environment-specific address plans explicit, and review plan output before apply. |
| Azure Firewall cost and quota | Firewall, Bastion, DNS Resolver, and optional DDoS can make dev/test expensive or quota-constrained. | Provide reduced-cost lower-environment variable files and document quota prerequisites before rollout. |
| DNS design lock-in | Private DNS zone placement and resolver choices are hard to unwind later. | Centralize DNS in the hub from day one and keep zone lists curated and parameter-driven for later expansion. |
| Provider drift and breaking changes | Provider upgrades can change behavior even when HCL stays the same. | Pin provider versions, review upgrades explicitly, and treat provider bumps as planned changes. |
| Acceptance gate drift | The team could keep using the old Bicep-era validation habit and falsely treat the implementation as validated. | Make OpenTofu/Terraform validation and plan review the only completion gate for this spec and document the required commands in the runbook and CI pipeline. |
| Future hybrid complexity | ExpressRoute/VPN can force peering and route changes if the design is not prepared. | Reserve `GatewaySubnet`, keep gateway-related peering flags in the design, and treat actual hybrid gateway resources as a later spec. |

## Testing and validation

Planned validation must map back to `PRODUCT.md` behaviors.

**Completion gate for this spec**: do not mark an environment rollout complete until the environment root
module passes formatting, initialization, validation, and plan generation with the approved variable file
using OpenTofu or Terraform, and until the reviewed change has gone through the expected CI/static-analysis
and post-apply verification steps for the target environment.

- Behavior #1, #2, #3, #4, #11, #12: `tofu validate` and `tofu plan` against an environment root module
  and `terraform.tfvars` file confirm configuration shape, input completeness, and the dependency graph.
- Behavior #5 and #8: review plan output for route tables, peering properties, and gateway-related flags,
  then verify the generated topology from deployed Azure resources once implementation exists.
- Behavior #6: validate creation of DNS resolver resources, private DNS zones, and virtual network links.
- Behavior #9 and #10: validate optional diagnostics wiring, required tag propagation, and policy
  baseline inputs through plan output and post-apply Azure inspection.
- Behavior #13: use variable validation, resource preconditions where useful, and plan-time review to
  catch invalid parameter combinations before apply.

Expected commands for the local configuration gate:

```bash
tofu fmt -check -recursive infra/terraform
tofu -chdir=infra/terraform/environments/<env> init -backend-config=backend.hcl
tofu -chdir=infra/terraform/environments/<env> validate
tofu -chdir=infra/terraform/environments/<env> plan \
  -var-file=terraform.tfvars \
  -out=core-hub-spoke.tfplan
```

Terraform equivalents are acceptable:

```bash
terraform -chdir=infra/terraform/environments/<env> init -backend-config=backend.hcl
terraform -chdir=infra/terraform/environments/<env> validate
terraform -chdir=infra/terraform/environments/<env> plan \
  -var-file=terraform.tfvars \
  -out=core-hub-spoke.tfplan
```

A checked-in CI workflow should also cover backend-disabled initialization, validation, linting, and
advisory static analysis, but that CI presence alone is not proof of live Azure correctness.

Post-apply validation should include Azure-side smoke checks such as:

- hub and spoke VNet existence and address space verification
- bidirectional peering verification
- route table association verification for centralized-routing spokes
- firewall private IP and policy attachment verification
- private DNS zone and virtual network link verification

## Follow-ups

- Decide the exact initial Private DNS zone starter set for the baseline.
- Decide whether diagnostics target an existing Log Analytics workspace or a later observability spec.
- Decide who owns and bootstraps the remote-state storage account for each environment.
