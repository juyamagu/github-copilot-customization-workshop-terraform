# データベースモジュール — SQL Server, SQL Database, Key Vault

data "azurerm_client_config" "current" {}

locals {
  # リソース名の組み立て
  sql_server_name = "sql-${var.project_name}-${var.environment}"
  sql_db_name     = "sqldb-${var.project_name}-${var.environment}"
  key_vault_name  = "kv-${var.project_name}-${var.environment}"
}

# Key Vault
resource "azurerm_key_vault" "main" {
  name                       = local.key_vault_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false

  # パブリックネットワークアクセスを制限
  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    virtual_network_subnet_ids = [var.subnet_id]
  }

  tags = var.tags
}

# SQL Server
resource "azurerm_mssql_server" "main" {
  name                         = local.sql_server_name
  location                     = var.location
  resource_group_name          = var.resource_group_name
  version                      = "12.0"
  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password

  # パブリックネットワークアクセスを無効化
  public_network_access_enabled = false

  # TLS 1.2 を最小バージョンに設定
  minimum_tls_version = "1.2"

  tags = var.tags
}

# SQL Database
resource "azurerm_mssql_database" "main" {
  name      = local.sql_db_name
  server_id = azurerm_mssql_server.main.id
  sku_name  = var.sql_database_sku

  # 保存時暗号化（TDE）はデフォルトで有効
  tags = var.tags
}

# SQL Server のパスワードを Key Vault に保存
resource "azurerm_key_vault_secret" "sql_password" {
  name         = "sql-admin-password"
  value        = var.sql_admin_password
  key_vault_id = azurerm_key_vault.main.id
}

# SQL Server の VNet ルール
resource "azurerm_mssql_virtual_network_rule" "main" {
  name      = "sql-vnet-rule"
  server_id = azurerm_mssql_server.main.id
  subnet_id = var.subnet_id
}
