# プロジェクト共通ルール

## 基本方針

- 言語: HCL (Terraform) を使用する
- コメントは日本語で記述する
- Terraform のバージョンは 1.5 以上を前提とする

## 命名規則

- リソース名は `<リソース種別略称>-<プロジェクト名>-<環境>` の形式に従う
  - 例: `rg-myapp-prod`, `vnet-myapp-prod`, `app-myapp-prod`
- 変数名・ローカル変数名は snake_case を使用する
- リソース種別略称は Azure の公式略称に準拠する
  - Resource Group → `rg`, VNet → `vnet`, Subnet → `snet`
  - App Service Plan → `plan`, App Service → `app`
  - SQL Server → `sql`, Key Vault → `kv`

## 必須タグ

すべての Azure リソースに以下のタグを設定する:

- `environment` — 環境名（dev / staging / prod）
- `project` — プロジェクト名
- `managed_by` — `"terraform"` 固定

## プロバイダー

- azurerm プロバイダーのバージョンは `~> 4.0` で固定する
- `features {}` ブロックは必須

## 変数ルール

- 変数には必ず `description` と `type` を指定する
- パスワード・接続文字列等の機密値には `sensitive = true` を付与する
- デフォルトのロケーションは `japaneast` とする

## プロジェクト構成

- `modules/` — 再利用可能なモジュール
- 各モジュールは `main.tf`, `variables.tf`, `outputs.tf` の 3 ファイル構成
