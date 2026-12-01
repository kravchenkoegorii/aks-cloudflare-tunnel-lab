variable "cloudflare_account_id" {
  type = string
}

variable "cloudflare_zone_id" {
  type = string
}

variable "tunnel_name" {
  type    = string
  default = "aks-tunnel-lab"
}

variable "state_storage_account_name" {
  type        = string
  description = "Azure Storage account containing the AKS state."
}

variable "state_container_name" {
  type        = string
  description = "Azure Blob container containing the AKS state."
}

variable "aks_state_key" {
  type        = string
  description = "Azure Blob key of the AKS Terraform state."
}
