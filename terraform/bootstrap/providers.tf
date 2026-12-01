terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  backend "azurerm" {}

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.68.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.25.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.5.0"
    }
  }
}

data "terraform_remote_state" "aks" {
  backend = "azurerm"
  config = {
    storage_account_name = var.state_storage_account_name
    container_name       = var.state_container_name
    key                  = var.aks_state_key
  }
}

provider "azurerm" {
  subscription_id = data.terraform_remote_state.aks.outputs.subscription_id
  features {}
}

data "azurerm_kubernetes_cluster" "lab" {
  name                = data.terraform_remote_state.aks.outputs.aks_name
  resource_group_name = data.terraform_remote_state.aks.outputs.resource_group_name
}

locals {
  aks_credentials = data.azurerm_kubernetes_cluster.lab.kube_config[0]
}

provider "kubernetes" {
  host                   = local.aks_credentials.host
  client_certificate     = base64decode(local.aks_credentials.client_certificate)
  client_key             = base64decode(local.aks_credentials.client_key)
  cluster_ca_certificate = base64decode(local.aks_credentials.cluster_ca_certificate)
}

provider "cloudflare" {}
