# データベースモジュール — 出力値

output "sql_server_id" {
  description = "SQL Server のリソース ID"
  value       = azurerm_mssql_server.main.id
}

output "sql_server_name" {
  description = "SQL Server の名前"
  value       = azurerm_mssql_server.main.name
}

output "sql_server_fqdn" {
  description = "SQL Server の FQDN"
  value       = azurerm_mssql_server.main.fully_qualified_domain_name
}

output "sql_database_id" {
  description = "SQL Database のリソース ID"
  value       = azurerm_mssql_database.main.id
}

output "sql_database_name" {
  description = "SQL Database の名前"
  value       = azurerm_mssql_database.main.name
}

output "key_vault_id" {
  description = "Key Vault のリソース ID"
  value       = azurerm_key_vault.main.id
}

output "key_vault_uri" {
  description = "Key Vault の URI"
  value       = azurerm_key_vault.main.vault_uri
}
