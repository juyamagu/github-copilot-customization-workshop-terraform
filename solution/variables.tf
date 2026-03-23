# ルート変数定義

variable "project_name" {
  description = "プロジェクト名。リソース命名に使用される"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "プロジェクト名は小文字英数字とハイフンのみ使用できます"
  }
}

variable "environment" {
  description = "環境名（dev / staging / prod）"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment は dev, staging, prod のいずれかを指定してください"
  }
}

variable "location" {
  description = "Azure リージョン"
  type        = string
  default     = "japaneast"
}

variable "vnet_address_space" {
  description = "VNet のアドレス空間"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "app_service_sku" {
  description = "App Service Plan の SKU 名"
  type        = string
  default     = "B1"
}

variable "dotnet_version" {
  description = ".NET ランタイムバージョン"
  type        = string
  default     = "8.0"
}

variable "sql_admin_login" {
  description = "SQL Server の管理者ログイン名"
  type        = string
  sensitive   = true
}

variable "sql_admin_password" {
  description = "SQL Server の管理者パスワード"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.sql_admin_password) >= 12
    error_message = "パスワードは 12 文字以上で指定してください"
  }
}

variable "sql_database_sku" {
  description = "SQL Database の SKU 名"
  type        = string
  default     = "S0"
}
