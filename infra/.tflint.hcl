# TFLint configuration: a linter that finds mistakes terraform validate cannot (invalid VM sizes, unused variables, ...).

# TFLint: linter for Terraform code (unused variables, deprecated syntax, invalid Azure VM sizes, ...)
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "azurerm" {
  enabled = true
  version = "0.27.0"
  source  = "github.com/terraform-linters/tflint-ruleset-azurerm"
}
