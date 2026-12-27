#!/usr/bin/env bash
# One-time setup (Linux/macOS/Git Bash): creates the storage account that holds the Terraform state.
# Run it yourself after `az login`. It is NOT part of the pipelines.
set -euo pipefail
LOCATION="${LOCATION:-centralindia}"
RG="${RG:-rg-tfstate}"
SA="${SA:?Set SA to a globally unique name, 3-24 lowercase letters/numbers, e.g. SA=tfstatenextops4821}"
CONTAINER="${CONTAINER:-tfstate}"

az group create -n "$RG" -l "$LOCATION" -o none
az storage account create -n "$SA" -g "$RG" -l "$LOCATION" --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --allow-blob-public-access false -o none
# Versioning + soft delete let you restore an older state file if it is ever damaged or deleted
az storage account blob-service-properties update --account-name "$SA" -g "$RG" \
  --enable-versioning true --enable-delete-retention true --delete-retention-days 14 -o none
az storage container create -n "$CONTAINER" --account-name "$SA" --auth-mode login -o none
echo "Done. Put '$SA' in infra/backend/dev.hcl, qa.hcl and prod.hcl"
