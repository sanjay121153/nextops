#!/usr/bin/env bash
# =====================================================================================
# infracost-gate.sh <env> <monthly-limit-usd>
# Estimates the monthly cost of the Terraform code for ONE environment with Infracost and
# FAILS the pipeline if the estimate is above the limit. This is the "tfcost" step.
# Needs INFRACOST_API_KEY in the environment (free key: run `infracost auth login`).
# =====================================================================================
set -euo pipefail

env="${1:?usage: infracost-gate.sh <env> <limit>}"
limit="${2:?usage: infracost-gate.sh <env> <limit>}"

# Infracost reads the Terraform code but never calls Azure; it only needs a value for the required variable
export TF_VAR_ssh_public_key="${SSH_PUBLIC_KEY:-ssh-ed25519 AAAAplaceholder}"

# 1) Price every resource and save the result as JSON
infracost breakdown --path infra --terraform-var-file "envs/${env}.tfvars" \
  --format json --out-file "infracost-${env}.json"
# 2) Print a readable table in the pipeline log
infracost output --path "infracost-${env}.json" --format table

# 3) Compare the total with the limit
total="$(jq -r '.totalMonthlyCost // "0"' "infracost-${env}.json")"
echo "Estimated monthly cost for ${env}: USD ${total} (limit USD ${limit})"
if awk -v t="$total" -v l="$limit" 'BEGIN{exit !(t+0 > l+0)}'; then
  echo "##vso[task.logissue type=error]Estimated cost USD ${total} is above the ${env} limit of USD ${limit}"
  exit 1
fi
