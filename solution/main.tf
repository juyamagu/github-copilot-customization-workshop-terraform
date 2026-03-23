# ルートモジュール — Azure Web アプリケーション基盤

locals {
  # 共通タグ
  common_tags = {
    environment = var.environment
    project     = var.project_name
    managed_by  = "terraform"
  }

  # リソース名の組み立て
  plan_name = "plan-${var.project_name}-${var.environment}"
  app_name  = "app-${var.project_name}-${var.environment}"
}

# リソースグループ
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location
  tags     = local.common_tags
}

# ネットワークモジュール
module "networking" {
  source = "./modules/networking"

  project_name        = var.project_name
  environment         = var.environment
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  vnet_address_space  = var.vnet_address_space
  tags                = local.common_tags
}

# App Service Plan
resource "azurerm_service_plan" "main" {
  name                = local.plan_name
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  os_type             = "Linux"
  sku_name            = var.app_service_sku
  tags                = local.common_tags
}

# App Service
resource "azurerm_linux_web_app" "main" {
  name                = local.app_name
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  service_plan_id     = azurerm_service_plan.main.id

  # VNet 統合
  virtual_network_subnet_id = module.networking.app_subnet_id

  site_config {
    application_stack {
      dotnet_version = var.dotnet_version
    }

    # HTTPS のみ許可
    minimum_tls_version = "1.2"
  }

  # HTTPS リダイレクトを有効化
  https_only = true

  tags = local.common_tags
}

# データベースモジュール
module "database" {
  source = "./modules/database"

  project_name         = var.project_name
  environment          = var.environment
  location             = azurerm_resource_group.main.location
  resource_group_name  = azurerm_resource_group.main.name
  sql_admin_login      = var.sql_admin_login
  sql_admin_password   = var.sql_admin_password
  sql_database_sku     = var.sql_database_sku
  subnet_id            = module.networking.data_subnet_id
  tags                 = local.common_tags
}
