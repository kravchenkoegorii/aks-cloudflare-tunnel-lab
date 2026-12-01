terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  backend "azurerm" {}

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.68.0"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id
  features {}
}

resource "azurerm_resource_group" "lab" {
  name     = "rg-${var.lab_name}"
  location = var.location
}

module "aks" {
  source = "../modules/aks"

  aks_name                     = var.lab_name
  aks_node_resource_group_name = "rg-${var.lab_name}-nodes"
  resource_group_name          = azurerm_resource_group.lab.name
  resource_group_location      = azurerm_resource_group.lab.location
  kubernetes_version           = var.kubernetes_version
  default_node_pool_vm_size    = var.node_vm_size
  system_node_count            = var.node_count
}

output "subscription_id" {
  value = var.subscription_id
}

output "aks_name" {
  value = module.aks.name
}

output "resource_group_name" {
  value = module.aks.resource_group_name
}
