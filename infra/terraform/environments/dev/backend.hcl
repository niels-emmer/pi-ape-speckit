# Replace these placeholder values before running `tofu init` or `terraform init`.
resource_group_name  = "rg-platform-tfstate-dev"
storage_account_name = "stplatformtfstatedev"
container_name       = "tfstate"
key                  = "core-hub-spoke/dev.tfstate"
use_azuread_auth     = true
