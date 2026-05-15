# Quickstart: dev environment

This quickstart is the shortest honest path to exercising the checked-in `dev` environment.

## What this quickstart proves

If completed successfully, this quickstart proves that the checked-in `dev` root can:

- initialize with the configured backend
- validate successfully
- produce a plan against a real Azure subscription
- optionally apply and create the baseline resources

## What this quickstart does **not** prove by itself

- that `prod` is ready
- that all quotas and policy settings are already satisfied in your target tenant
- that the release should be described as production-ready without further evidence

## Prerequisites

- Terraform installed locally
- access to an Azure subscription intended for non-production testing
- Azure authentication through your approved method
- completed backend bootstrap or an existing compatible remote-state backend

## Files you must review

- `infra/terraform/environments/dev/backend.hcl`
- `infra/terraform/environments/dev/terraform.tfvars`
- `specs/2026-05-15-core-hub-and-spoke-networking/PRODUCT.md`
- `specs/2026-05-15-core-hub-and-spoke-networking/TECH.md`

## 1. Validate locally

```bash
terraform fmt -check -recursive infra/terraform
terraform -chdir=infra/terraform/bootstrap-state init -backend=false
terraform -chdir=infra/terraform/bootstrap-state validate
terraform -chdir=infra/terraform/environments/dev init -backend=false
terraform -chdir=infra/terraform/environments/dev validate
```

## 2. Configure backend and variables

Update the checked-in placeholders before running a real plan:

- `infra/terraform/environments/dev/backend.hcl`
- `infra/terraform/environments/dev/terraform.tfvars`

Pay particular attention to:

- `subscription_id`
- `tenant_id`
- resource-group and naming values
- address ranges
- `policy_config`
- optional diagnostics workspace values

## 3. Authenticate to Azure

Use your team-approved method. For example:

```bash
az login
az account set --subscription <subscription-id>
```

## 4. Run a real plan

```bash
terraform -chdir=infra/terraform/environments/dev init -backend-config=backend.hcl
terraform -chdir=infra/terraform/environments/dev plan \
  -var-file=terraform.tfvars \
  -out=core-hub-spoke.tfplan
```

## 5. Review the plan carefully

Review whether the plan shows the expected creation of:

- hub resource group and VNet
- firewall policy and firewall
- Bastion resources if enabled
- DNS resolver and Private DNS zones if enabled
- spoke resources and peerings
- route table wiring
- Azure Policy initiative and assignment if `policy_config.enable = true`

## 6. Apply only after approval

```bash
terraform -chdir=infra/terraform/environments/dev apply core-hub-spoke.tfplan
```

## 7. Post-apply smoke checks

At minimum, verify:

- hub VNet exists with the expected subnets
- spoke VNet exists and is peered correctly
- firewall has the expected private IP and policy attachment
- route table associations exist for centralized-routing spokes
- Private DNS zones and links exist if enabled
- Azure Policy initiative and assignment exist if enabled

## Suggested evidence to retain

- plan output or plan artifact reference
- screenshots or CLI evidence of deployed core resources
- Azure Policy assignment and compliance snapshot
- any follow-up issues discovered during the run
