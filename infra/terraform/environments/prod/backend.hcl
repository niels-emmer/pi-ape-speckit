# Replace these placeholder values before running `tofu init` or `terraform init`.
resource_group_name  = "rg-platform-tfstate-prod"
storage_account_name = "stplatformtfstateprod"
container_name       = "tfstate"
key                  = "core-hub-spoke/prod.tfstate"
use_azuread_auth     = true
