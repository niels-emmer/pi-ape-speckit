# Research: Terraform / OpenTofu Pivot for Core Hub-and-Spoke Networking

## Purpose

Assess the impact of rebuilding the technical plan so the Azure Landing Zone networking baseline is
implemented with **Terraform / OpenTofu from the start** instead of Bicep.

## Sources

1. OpenTofu docs — `azurerm` backend  
   https://opentofu.org/docs/language/settings/backends/azurerm/
2. OpenTofu docs — remote state overview  
   https://opentofu.org/docs/language/state/remote
3. Microsoft Learn — Validate a hub and spoke network in Azure using Terraform  
   https://learn.microsoft.com/en-us/azure/developer/terraform/azurerm/hub-spoke-validation
4. Prior local spec artifacts for the same feature:
   - `PRODUCT.md`
   - `TECH.md`
   - prior networking research reports

## Key findings

### 1. The infrastructure behavior does not require Bicep specifically

The hub-and-spoke outcomes in `PRODUCT.md` are implementation-agnostic. Terraform/OpenTofu can model the
same Azure resources, topology, routing, DNS, and outputs as long as the technical plan is rewritten to
fit provider-backed state and HCL module conventions.

### 2. Remote state becomes a first-class platform concern

OpenTofu documents that the `azurerm` backend stores state in Azure Blob Storage and supports state
locking and consistency checking using Azure native blob capabilities. This means a Terraform/OpenTofu
version of the spec must explicitly define:

- where remote state lives
- how it is bootstrapped
- how teams authenticate to it
- how environment isolation is represented in state keys or root modules

### 3. Sensitive backend configuration must not be hardcoded

OpenTofu recommends using environment variables for credentials and other sensitive backend data because
backend config values can be persisted into local metadata or plan artifacts when hardcoded. This means
backend auth design belongs in `TECH.md`, not as an implementation afterthought.

### 4. Validation changes materially if the IaC engine changes

Microsoft Learn's Terraform validation flow centers on:

- `terraform init`
- `terraform validate`
- `terraform plan`
- later connectivity verification after apply

This is materially different from the prior Bicep assumption of `az deployment sub validate`. A pivot to
Terraform/OpenTofu therefore requires a new completion gate and command set.

### 5. Root-module-per-environment is a cleaner fit than one giant conditional root

With Terraform/OpenTofu, per-environment root modules or environment directories are a cleaner way to
separate state, variable files, and deployment intent than a single monolithic root with deeply nested
conditionals. This also makes approvals and plans easier to reason about.

### 6. OpenTofu-primary with Terraform-compatible layout is a reasonable compromise

The user asked for "terraform/opentofu from start." A practical interpretation is:

- author HCL in a Terraform-compatible style
- run OpenTofu as the primary open-source CLI in project guidance
- keep commands easy to map to Terraform equivalents when engineers still use Terraform

## Conclusions

1. Rebuilding `TECH.md` for Terraform/OpenTofu is feasible without rewriting `PRODUCT.md`.
2. The technical plan must add a remote-state bootstrap and authentication model from day one.
3. The technical validation gate must move from `az deployment sub validate` to `tofu/terraform fmt`,
   `init`, `validate`, and `plan`, plus post-apply smoke checks.
4. The repo layout should move toward environment-specific root modules and reusable child modules.
5. OpenTofu should be the documented default runtime, with Terraform compatibility called out explicitly.

## Impact on specs

- `PRODUCT.md`: no required change because desired behavior is unchanged.
- `TECH.md`: major rewrite required.
- `MILESTONES.md`: should record the IaC pivot and validation gate change.
