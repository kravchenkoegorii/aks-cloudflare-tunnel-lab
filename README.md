# AKS Cloudflare Tunnel Lab

Cloudflare Tunnel forwards HTTPS requests to `cloudflared` in AKS, then through Traefik to an Nginx welcome page.

## 1. Prepare access

- Install Terraform 1.11+, Azure CLI, and Helm 3. Run `az login` with access to create an AKS cluster in your subscription.
- Use an existing Azure Storage Account and Blob Container for Terraform state. Use Azure CLI with **Storage Blob Data Contributor** on the container or set `ARM_SAS_TOKEN` from your secret store.
- In Cloudflare Dashboard, open **My Profile → API Tokens → Create Token → Create Custom Token**. Grant **Account → Cloudflare Tunnel → Edit** on the account that owns the DNS zone and **Zone → DNS → Edit** on that zone. Load the token as `CLOUDFLARE_API_TOKEN`. Terraform retrieves the tunnel connector token and stores it in Kubernetes. [Cloudflare permissions](https://developers.cloudflare.com/tunnel/get-started/)

## 2. Provision AKS and Cloudflare

Before running Terraform, replace `tunnel-lab.example.com` in [charts/nginx/values.yaml](charts/nginx/values.yaml) with a hostname in your Cloudflare DNS zone. Terraform uses this value for the tunnel route and DNS, and Helm uses it for the Ingress.

```sh
export TF_BACKEND_STORAGE_ACCOUNT_NAME="<storage-account-name>"
export TF_BACKEND_CONTAINER_NAME="<container-name>"
export TF_VAR_subscription_id="<azure-subscription-id>"
export TF_VAR_cloudflare_account_id="<cloudflare-account-id>"
export TF_VAR_cloudflare_zone_id="<cloudflare-zone-id>"

./terraform/terraform-apply.sh
```

Review and approve each plan. The second stage creates the tunnel, DNS record, `tunnel-lab` namespace, and `cloudflared-token` Secret.

## 3. Install the workloads

Get credentials for the newly created AKS. If you use Azure CLI authentication for the state backend, export `ARM_USE_AZUREAD=true` and `ARM_USE_CLI=true` before running the direct Terraform output commands below. Use a dedicated kubeconfig so the Helm commands target the lab.

```sh
export KUBECONFIG="$HOME/.kube/aks-cloudflare-tunnel-lab"

az aks get-credentials \
  --subscription "$TF_VAR_subscription_id" \
  --resource-group "$(terraform -chdir=terraform/aks output -raw resource_group_name)" \
  --name "$(terraform -chdir=terraform/aks output -raw aks_name)" \
  --file "$KUBECONFIG"

helm upgrade --install tunnel-lab-traefik traefik \
  --repo https://traefik.github.io/charts --version 42.4.3 \
  --namespace tunnel-lab --skip-crds --values charts/traefik-values.yaml --wait

helm upgrade --install nginx ./charts/nginx --namespace tunnel-lab --wait
helm upgrade --install cloudflared ./charts/cloudflared --namespace tunnel-lab --wait
```

## 4. Verify and destroy

```sh
url="$(terraform -chdir=terraform/bootstrap output -raw application_url)"
curl -fsS "$url/" | grep -F 'Welcome to the AKS Tunnel Lab'
curl -fsS -o /dev/null "$url/style.css"
```

When finished, run `./terraform/terraform-destroy.sh` with the same variables and backend settings. Terraform removes the lab namespace and its workloads, the Cloudflare resources, and the AKS cluster. The shared Azure state storage remains available.
