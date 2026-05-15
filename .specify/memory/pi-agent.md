# PI Agent Context

Auto-generated project guidance. Last updated: 2026-05-15

## Active Technologies

- Node.js / npm for local package management
- Markdown-based spec workflow under `.specify/` and `specs/`
- Planned Azure IaC stack: Terraform/OpenTofu-compatible HCL + Azure CLI

## Project Structure

```text
.specify/
specs/
infra/terraform/
governance/
package.json
AGENTS.md
```

## Commands

- `npm install`
- `terraform fmt -check -recursive infra/terraform`
- `terraform -chdir=infra/terraform/environments/<env> init -backend-config=backend.hcl`
- `terraform -chdir=infra/terraform/environments/<env> validate`
- `terraform -chdir=infra/terraform/environments/<env> plan -var-file=terraform.tfvars -out=core-hub-spoke.tfplan`

If the team standardizes on OpenTofu, replace `terraform` with `tofu`.

## Code Style

- Keep specs concise, numbered, and testable.
- Keep Azure implementation modular, environment-rooted, and Terraform/OpenTofu-compatible.
- Prefer Entra ID-backed auth, remote state in Azure Blob Storage, and parameterized environment values.
- Record Azure Well-Architected alignment, risks, and exceptions in checked-in spec artifacts.

## Recent Changes

- Initialized spec workflow scaffold.
- Added platform personas and spec conventions.
- Authored initial hub-and-spoke landing zone specs.
- Pivoted repo governance to Terraform/OpenTofu and Azure WAF-aligned controls.

<!-- MANUAL ADDITIONS START -->
<!-- MANUAL ADDITIONS END -->
