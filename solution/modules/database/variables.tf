# データベースモジュール — 入力変数

variable "project_name" {
  description = "プロジェクト名"
  type        = string
}

variable "environment" {
  description = "環境名（dev / staging / prod）"
  type        = string
}

variable "location" {
  description = "Azure リージョン"
  type        = string
}

variable "resource_group_name" {
  description = "リソースグループ名"
  type        = string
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
}

variable "sql_database_sku" {
  description = "SQL Database の SKU 名"
  type        = string
  default     = "S0"
}

variable "subnet_id" {
  description = "VNet ルール用のサブネット ID"
  type        = string
}

variable "tags" {
  description = "リソースに付与するタグ"
  type        = map(string)
  default     = {}
}
