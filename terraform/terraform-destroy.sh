#!/usr/bin/env bash
set -euo pipefail

terraform_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

: "${TF_BACKEND_STORAGE_ACCOUNT_NAME:?Set the Azure backend storage account name}"
: "${TF_BACKEND_CONTAINER_NAME:?Set the Azure backend container name}"

state_prefix="${TF_BACKEND_KEY_PREFIX:-aks-cloudflare-tunnel-lab}"

export TF_WORKSPACE=default
export TF_VAR_aks_state_key="$state_prefix/aks.tfstate"
export TF_VAR_state_storage_account_name="$TF_BACKEND_STORAGE_ACCOUNT_NAME"
export TF_VAR_state_container_name="$TF_BACKEND_CONTAINER_NAME"

if [[ -n "${ARM_SAS_TOKEN:-}" ]]; then
  export ARM_USE_AZUREAD=false
else
  export ARM_USE_AZUREAD=true
  export ARM_USE_CLI=true
fi

for stage in aks bootstrap; do
  terraform -chdir="$terraform_dir/$stage" init -input=false \
    -backend-config="storage_account_name=$TF_BACKEND_STORAGE_ACCOUNT_NAME" \
    -backend-config="container_name=$TF_BACKEND_CONTAINER_NAME" \
    -backend-config="key=$state_prefix/$stage.tfstate"
done

terraform -chdir="$terraform_dir/bootstrap" destroy
terraform -chdir="$terraform_dir/aks" destroy
