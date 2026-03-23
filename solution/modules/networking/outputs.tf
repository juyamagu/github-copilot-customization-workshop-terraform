# ネットワークモジュール — 出力値

output "vnet_id" {
  description = "VNet のリソース ID"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "VNet の名前"
  value       = azurerm_virtual_network.main.name
}

output "app_subnet_id" {
  description = "アプリケーション用サブネットの ID"
  value       = azurerm_subnet.app.id
}

output "data_subnet_id" {
  description = "データベース用サブネットの ID"
  value       = azurerm_subnet.data.id
}

output "nsg_id" {
  description = "NSG のリソース ID"
  value       = azurerm_network_security_group.main.id
}
