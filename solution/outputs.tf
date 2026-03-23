# ルート出力値

output "resource_group_name" {
  description = "リソースグループ名"
  value       = azurerm_resource_group.main.name
}

output "vnet_id" {
  description = "VNet のリソース ID"
  value       = module.networking.vnet_id
}

output "app_service_url" {
  description = "App Service のデフォルト URL"
  value       = "https://${azurerm_linux_web_app.main.default_hostname}"
}

output "sql_server_fqdn" {
  description = "SQL Server の FQDN"
  value       = module.database.sql_server_fqdn
}

output "key_vault_uri" {
  description = "Key Vault の URI"
  value       = module.database.key_vault_uri
}
