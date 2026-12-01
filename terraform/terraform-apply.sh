#!/usr/bin/env bash
set -euo pipefail

operation="${1:-apply}"
stages=(aks bootstrap)
case "$operation" in
  init|validate|plan|apply) ;;
  plan-aks)
    operation=plan
    stages=(aks)
    ;;
  *)
    printf '%s\n' "Usage: $0 [init|validate|plan|plan-aks|apply]" >&2
    exit 2
    ;;
esac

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

for stage in "${stages[@]}"; do
  terraform -chdir="$terraform_dir/$stage" init -input=false \
    -backend-config="storage_account_name=$TF_BACKEND_STORAGE_ACCOUNT_NAME" \
    -backend-config="container_name=$TF_BACKEND_CONTAINER_NAME" \
    -backend-config="key=$state_prefix/$stage.tfstate"
done

[[ "$operation" == init ]] && exit 0

for stage in "${stages[@]}"; do
  terraform -chdir="$terraform_dir/$stage" validate
done

case "$operation" in
  plan|apply)
    for stage in "${stages[@]}"; do
      terraform -chdir="$terraform_dir/$stage" "$operation"
    done
    ;;
esac
