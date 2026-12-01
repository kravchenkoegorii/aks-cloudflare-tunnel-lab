variable "subscription_id" {
  type        = string
  description = "Existing Azure subscription ID for the lab."
}

variable "lab_name" {
  type        = string
  description = "Name of the new AKS cluster. Use a distinct lab name."
  default     = "aks-cloudflare-tunnel-lab"
}

variable "location" {
  type        = string
  description = "Azure region for the new cluster."
  default     = "northeurope"
}

variable "node_vm_size" {
  type        = string
  description = "System node SKU available in the selected region and subscription."
  default     = "Standard_D4s_v5"
}

variable "node_count" {
  type    = number
  default = 1

  validation {
    condition     = var.node_count >= 1 && floor(var.node_count) == var.node_count
    error_message = "node_count must be a positive integer."
  }
}

variable "kubernetes_version" {
  type        = string
  description = "AKS Kubernetes version. Null uses the regional default."
  default     = null
}
