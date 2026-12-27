# Pins the Terraform and provider versions so every machine and the pipeline behave the same.

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Partial configuration: the real values come from backend/<env>.hcl at `terraform init`
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  # subscription_id and credentials come from the ARM_* environment variables
  # that scripts/tf.sh sets from the Azure DevOps service connection.
}
