# Core Hub-and-Spoke Networking Terraform/OpenTofu Skeleton

This directory contains the first Terraform/OpenTofu implementation skeleton for the
**Core Hub-and-Spoke Networking** spec.

## What is true right now

- The directory structure in this folder exists and is wired together.
- The checked-in configuration is **Terraform-compatible** and also intended to be **OpenTofu-compatible**.
- In this repository environment, the skeleton was validated with **Terraform** because Terraform is
  currently installed here.
- The stack has been checked with:
  - `terraform fmt -check -recursive infra/terraform`
  - `terraform validate` for `infra/terraform/environments/dev`
  - `terraform validate` for `infra/terraform/environments/prod`
- The stack has **not** yet been planned or applied against a real Azure environment from this repo.

## Layout

- `bootstrap-state/` — creates the Azure Storage backend used for remote Terraform/OpenTofu state
- `modules/` — reusable child modules for hub, spokes, routing, DNS, peering, and diagnostics
- `environments/dev` — example lower-environment root module
- `environments/prod` — example production root module

## CLI choice

The current technical design treats **OpenTofu as the preferred runtime**, but the code is written to stay
Terraform-compatible.

Use whichever CLI your team standardizes on:

- if you use **Terraform**, run the commands below as written
- if you use **OpenTofu**, replace `terraform` with `tofu`

## Workflow

### 1. Bootstrap remote state

```bash
terraform -chdir=infra/terraform/bootstrap-state init
terraform -chdir=infra/terraform/bootstrap-state plan
terraform -chdir=infra/terraform/bootstrap-state apply
```

### 2. Configure an environment

Update the target environment files before planning or applying:

- `backend.hcl`
- `terraform.tfvars`

The checked-in values are placeholders and examples only.

### 3. Validate the environment root module

```bash
terraform fmt -check -recursive infra/terraform
terraform -chdir=infra/terraform/environments/dev init -backend-config=backend.hcl
terraform -chdir=infra/terraform/environments/dev validate
terraform -chdir=infra/terraform/environments/dev plan -var-file=terraform.tfvars -out=core-hub-spoke.tfplan
```

### 4. Apply only after review

```bash
terraform -chdir=infra/terraform/environments/dev apply core-hub-spoke.tfplan
```

## Notes

- `backend.hcl` files are checked in as placeholders and must be replaced with real environment values.
- Remote state is expected to use the `azurerm` backend with Azure Blob Storage.
- The original Bicep-era `az deployment sub validate` gate does **not** apply to this implementation.
- The completion gate for this stack is `fmt` + `init` + `validate` + `plan`, followed by Azure-side smoke
  checks after apply.
- The environment roots are examples, not proof that production values or quotas are ready.

## Attribution

This structure is informed by:

- the repo's checked-in spec workflow under `specs/` and `.specify/`
- `@capyup/pi-specs` and `@ifi/pi-spec`
- Terraform / OpenTofu backend and validation workflows
- Azure landing zone networking guidance from Microsoft Learn and the Cloud Adoption Framework
