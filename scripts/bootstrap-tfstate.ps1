# =====================================================================================
# bootstrap-tfstate.ps1  -  ONE-TIME setup for Windows PowerShell.
# Creates the Azure Storage account that stores the Terraform state files (one per environment).
# Run it yourself after:  az login
# Usage:  .\scripts\bootstrap-tfstate.ps1 -StorageAccountName tfstatenextops4821
# (the name must be globally unique: 3-24 characters, lowercase letters and numbers only)
# =====================================================================================
param(
  [Parameter(Mandatory = $true)] [string] $StorageAccountName,
  [string] $ResourceGroup = "rg-tfstate",
  [string] $Location = "centralindia",
  [string] $Container = "tfstate"
)
$ErrorActionPreference = "Stop"

# 1. Resource group for the state storage
az group create -n $ResourceGroup -l $Location -o none

# 2. Storage account (private, TLS 1.2, no anonymous access)
az storage account create -n $StorageAccountName -g $ResourceGroup -l $Location `
  --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 --allow-blob-public-access false -o none

# 3. Versioning and soft delete: lets you restore a damaged or deleted state file for 14 days
az storage account blob-service-properties update --account-name $StorageAccountName -g $ResourceGroup `
  --enable-versioning true --enable-delete-retention true --delete-retention-days 14 -o none

# 4. Container that holds dev.terraform.tfstate, qa.terraform.tfstate, prod.terraform.tfstate
az storage container create -n $Container --account-name $StorageAccountName --auth-mode login -o none

Write-Host "Done. Put '$StorageAccountName' in infra/backend/dev.hcl, qa.hcl and prod.hcl"
