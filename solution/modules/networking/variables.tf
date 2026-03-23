# ネットワークモジュール — 入力変数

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

variable "vnet_address_space" {
  description = "VNet のアドレス空間"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "tags" {
  description = "リソースに付与するタグ"
  type        = map(string)
  default     = {}
}
