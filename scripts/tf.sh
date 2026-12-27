#!/usr/bin/env bash
# =====================================================================================
# tf.sh  -  small wrapper that the infra pipeline calls:  tf.sh <init|plan|apply>
#
# WHY A WRAPPER? Pipeline YAML stays short and the same commands can be run on your laptop.
# It expects these environment variables (the pipeline sets them):
#   ENVIRONMENT            dev | qa | prod            -> picks backend/<env>.hcl and envs/<env>.tfvars
#   ACTION                 plan | apply | destroy     -> destroy makes plan create a destroy plan
#   TF_VAR_ssh_public_key  public key for the VM admin user
# Azure login values (servicePrincipalId, tenantId, idToken or servicePrincipalKey) are provided by the
# AzureCLI@2 task when addSpnToEnvironment is true.
# =====================================================================================
set -euo pipefail

cmd="${1:?usage: tf.sh <init|plan|apply>}"
env="${ENVIRONMENT:?ENVIRONMENT is required}"

# ---- 1. Tell Terraform how to authenticate to Azure (it reads ARM_* variables) ----
export ARM_CLIENT_ID="${servicePrincipalId:-}"
export ARM_TENANT_ID="${tenantId:-}"
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
if [[ -n "${idToken:-}" ]]; then
  # Service connection uses workload identity federation (recommended): no secret exists.
  export ARM_USE_OIDC=true ARM_OIDC_TOKEN="$idToken"
else
  # Service connection uses a service principal secret.
  export ARM_CLIENT_SECRET="${servicePrincipalKey:-}"
fi
export TF_IN_AUTOMATION=1        # makes Terraform output friendlier for logs

# ---- 2. Work inside the infra folder (the folder that contains main.tf) ----
cd "$(dirname "$0")/../infra"

case "$cmd" in
  init)
    # Connects to the remote state in Azure Storage and downloads providers
    terraform init -input=false -backend-config="backend/${env}.hcl"
    ;;
  plan)
    extra=()
    [[ "${ACTION:-plan}" == "destroy" ]] && extra+=(-destroy)     # destroy = plan that removes everything
    # -lock-timeout waits up to 5 minutes if someone else holds the state lock instead of failing at once
    terraform plan -input=false -lock-timeout=5m -var-file="envs/${env}.tfvars" "${extra[@]}" -out=tfplan
    # Human-readable copy of the plan so reviewers can read it before approving
    terraform show -no-color tfplan > tfplan.txt
    ;;
  apply)
    # Applies EXACTLY the plan file that was reviewed and approved (nothing can change in between)
    terraform apply -input=false -lock-timeout=5m tfplan
    terraform output
    ;;
  *)
    echo "unknown command: $cmd" >&2; exit 1
    ;;
esac
