# Prompt Files: スラッシュコマンドの作成

## 概要

Prompt Files は、「同じ入力・プロンプトを繰り返している」時に効果を発揮するカスタマイズ方法です。プロンプトを再利用可能なファイルとして定義し、スラッシュコマンド（`/コマンド名`）で定型タスクを素早く実行できるようになります。

> [!NOTE] 参考リンク
> - [Your first prompt file - GitHub Docs](https://docs.github.com/en/copilot/tutorials/customization-library/prompt-files/your-first-prompt-file)
> - [Use prompt files in VS Code](https://code.visualstudio.com/docs/copilot/customization/prompt-files)

## 前提条件

- パート 3「File-based Instructions」まで完了していること
- Terraform のモジュール構成を理解していること

## 仕組み

- **ファイル**: `.github/prompts/*.prompt.md`
- **適用タイミング**: `/コマンド` で呼び出し
- **指示スコープ**: 特定のタスク
- **互換性**: GitHub Copilot のみ

## 手順

### 1. prompts ディレクトリの作成

::: code-group

```bash [bash]
mkdir -p .github/prompts
touch .github/prompts/add-module.prompt.md
touch .github/prompts/terraform-review.prompt.md
```

```powershell [Windows (PowerShell)]
New-Item -ItemType Directory -Force -Path .github/prompts
New-Item -ItemType File -Force -Path .github/prompts/add-module.prompt.md
New-Item -ItemType File -Force -Path .github/prompts/terraform-review.prompt.md
```

:::

### 2. モジュール追加プロンプトの作成

以下の内容で `.github/prompts/add-module.prompt.md` を編集します。

```markdown
---
name: add-module
description: "新しい Terraform モジュールの雛形を生成する"
agent: agent
argument-hint: "モジュール名と要件を入力してください（例: database: SQL Server, Key Vault を含む）"
---

# Terraform モジュール追加

${input:モジュール名と要件}

## 作成するファイル

入力からモジュール名を判別し、以下の 3 ファイルを作成する:

1. `modules/<モジュール名>/main.tf`: リソース定義
2. `modules/<モジュール名>/variables.tf`: 入力変数
3. `modules/<モジュール名>/outputs.tf`: 出力値

## ワークフロー

**必ず以下の 2 ステップで進めること。Step 1 の承認前にファイルを作成してはいけない。**

### Step 1: プラン提示

プロジェクトの既存コード（`*.tf`, `SPEC.md`）を読み取り、入力の要件を踏まえて以下の形式で構成案を提示する:

- 作成するリソース一覧（Terraform リソースタイプと主要設定）
- 入力変数一覧（名前・型・sensitive の有無）
- 出力値一覧
- ルートモジュールへの呼び出しブロック案

ユーザーの承認を待つ。

### Step 2: コード生成

承認後、プランに従ってコードを生成する。

## コーディング規約

- リソース名は `<種別略称>-var.project_name-var.environment` の命名規則に従う
- `locals {}` でリソース名を組み立てる
- すべての設定値は変数として外部から注入する（ハードコーディング禁止）
- 変数には `description`, `type` を必ず指定する
- パスワード等の機密情報は `sensitive = true` を設定する
- すべてのリソースに `var.tags` でタグを設定する
- `outputs.tf` にはリソース ID と名前を出力する
- ルートモジュールの `main.tf` にモジュール呼び出しブロックを追記する
```

### 3. Terraform レビュープロンプトの作成

以下の内容で `.github/prompts/terraform-review.prompt.md` を編集します。

```markdown
---
name: terraform-review
description: "Terraform コードをセキュリティ・コスト・ベストプラクティスの観点でレビューする"
agent: agent
argument-hint: "レビュー対象のコードやファイルを指定してください（例: modules/networking/）"
---

# Terraform コードレビュー

プロジェクト内のすべての `.tf` ファイルを対象に、以下の観点でコードレビューを実施してください:

## チェック項目

1. **セキュリティ**
   - NSG ルールで不必要にワイドなポート開放がないか
   - パブリックアクセスが不要なリソースで無効化されているか
   - Key Vault 参照が適切に使われているか
   - `sensitive = true` が必要な変数に設定されているか

2. **コスト最適化**
   - SKU / サイズが適切か（過剰スペックでないか）
   - 不要なリソースが定義されていないか
   - 開発環境で高コストな設定が使われていないか

3. **Terraform ベストプラクティス**
   - 命名規則の一貫性
   - モジュール間の依存関係が適切か
   - `count` / `for_each` の使い分け
   - `locals` での中間値管理
   - プロバイダーバージョンの固定

4. **保守性**
   - 変数に `description` が設定されているか
   - `outputs.tf` に必要な出力が定義されているか
   - コメントが適切に記述されているか

## 出力フォーマット

各指摘事項について以下の形式で報告してください:

- 🔴 **Critical**: 即座に修正が必要
- 🟡 **Warning**: 修正を推奨
- 🟢 **Suggestion**: あると良い改善
```

### 4. 動作確認

#### モジュール追加の実行

チャットパネルに以下を入力します。`/add-module` の後にモジュール名と、含めたいリソースの要件を自然言語で記述します。

```
/add-module database モジュールを作成して。以下のリソースを含めること:
- Azure SQL Server (azurerm_mssql_server): パブリックアクセス無効、TLS 1.2
- SQL Database (azurerm_mssql_database)
- Key Vault (azurerm_key_vault): ネットワーク制限付き
- Key Vault Secret (azurerm_key_vault_secret): SQL パスワードを保存
- SQL VNet Rule (azurerm_mssql_virtual_network_rule): サブネット接続用
```

> [!TIP] ヒント
> このようにプロンプトに詳細な要件を記述するかはユーザー次第です。あいまいな要件を避けるために、プロンプトファイルにチェックリストを記載しておくのも効果的です。もし、要件が曖昧な場合は、プロンプト内で `#tool:vscode/askQuestions` を使ってユーザーに質問し、必要な情報を引き出すこともできます。

![](/images/4-add-module-database.png)

**確認ポイント**

- 構成案（リソース一覧・変数・出力）がプランとして提示されること
- 承認後に `modules/database/` ディレクトリに `main.tf`, `variables.tf`, `outputs.tf` が生成されること
- ルートモジュール (`main.tf`) にモジュール呼び出しブロックが追記されること
- 生成されるモジュールの命名規則・タグ・変数定義が規約に準拠していること

#### コードレビューの実行

```
/terraform-review
```

![](/images/4-terraform-review.png)

**確認ポイント**

- 🔴 / 🟡 / 🟢 の重要度分類でレビュー結果が出力されること
- セキュリティ・コスト・ベストプラクティス・保守性の各観点がカバーされていること

## まとめ

このパートでは以下を学びました。

- Prompt Files（`.github/prompts/*.prompt.md`）でプロンプトを再利用可能なスラッシュコマンドとして定義できること
- モジュール追加やコードレビューなどの定型タスクを標準化し、チーム全体で品質を均一に保てること

次のパートでは、手動呼び出しが不要な Agent Skills を学びます。AI がタスク内容を分析して自動的にスキルを呼び出す仕組みを扱います。
