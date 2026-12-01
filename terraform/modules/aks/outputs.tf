output "name" {
  description = "AKS cluster name."
  value       = azurerm_kubernetes_cluster.aks.name
}

output "resource_group_name" {
  description = "AKS resource group name."
  value       = azurerm_kubernetes_cluster.aks.resource_group_name
}
