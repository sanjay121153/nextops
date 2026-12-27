# Remote state settings for the prod environment (used by: terraform init -backend-config=backend/prod.hcl).
# Each environment has its OWN state file (key), so a mistake in one environment cannot damage another.
# Replace storage_account_name with the account created by scripts/bootstrap-tfstate.ps1

resource_group_name  = "rg-tfstate"
storage_account_name = "REPLACE_WITH_YOUR_STATE_STORAGE_ACCOUNT"
container_name       = "tfstate"
key                  = "prod.terraform.tfstate"
use_azuread_auth     = true
