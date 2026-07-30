output "resource_group_name" {
  description = "Name of the application resource group"
  value       = azurerm_resource_group.app.name
}

output "virtual_network_name" {
  description = "Name of the application virtual network"
  value       = azurerm_virtual_network.app.name
}

output "subnet_name" {
  description = "Name of the application subnet"
  value       = azurerm_subnet.app.name
}
