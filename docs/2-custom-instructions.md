# Custom Instructions: コーディング規約の自動適用

## 概要

Custom Instructions は、プロジェクト全体のコーディング規約やアーキテクチャ方針を GitHub Copilot に「常時オン」で伝えるカスタマイズ方法です。ルールを記述したファイルをリポジトリに配置するだけで、すべてのチャットリクエストに自動的に適用されます。

> [!NOTE] 参考リンク
> - [Adding repository custom instructions for GitHub Copilot - GitHub Docs](https://docs.github.com/en/copilot/customizing-copilot/adding-repository-custom-instructions-for-github-copilot)
> - [Use custom instructions in VS Code](https://code.visualstudio.com/docs/copilot/customization/custom-instructions)

## 前提条件

- パート 1「Agent Mode」まで完了していること
- Terraform の基本的なファイル構成（`.tf`、`.tfvars`、モジュール）を理解していること

## 仕組み

- **ファイル**: `.github/copilot-instructions.md`
- **適用タイミング**: 全リクエストに自動適用
- **スコープ**: リポジトリ全体
- **互換性**: GitHub Copilot のみ

> [!NOTE] Custom Instructions と AGENTS.md の違い
> [AGENTS.md](https://agents.md/) も同様の機能を提供するエージェント指示ファイルです。ほとんど同じコンセプトですが、`AGENTS.md` ではディレクトリごとに配置できる（最も近い場所の `AGENTS.md` が適用される）点が異なります。
>
> Custom Instructions は GitHub Copilot に特化した機能で、`AGENTS.md` が登場する前から存在していました。標準化された `AGENTS.md` フォーマットが登場したことで、GitHub Copilot でもサポートされるようになりましたが、引き続き Custom Instructions もサポートしています。

## 手順

### 1. 既存コードの現状を確認する

Part 1 で生成した Terraform コードを眺めて、以下の観点で現状を把握しましょう。
この時点ではまだカスタマイズを導入していないため、GitHub Copilot が「素の状態」で生成したコードです。

各ファイルを開いて、以下の点をメモしてください。

| チェック項目 | 確認するファイル | あなたのコードは？ |
|------------|-----------------|------------------|
| コメント言語 | `modules/networking/main.tf` | 日本語？英語？混在？ |
| 命名規則 | `main.tf`, `modules/networking/main.tf` | `<種別>-<プロジェクト>-<環境>` 形式？ |
| タグ | すべての `.tf` | `environment`, `project`, `managed_by` がある？ |
| 変数 description | `variables.tf` | すべての変数に付いている？ |

> [!TIP] ヒント
> Part 1 の生成結果は毎回異なります。命名規則やタグがすでに整っている場合もあれば、バラバラな場合もあります。
> どちらの場合でも、次のステップで Custom Instructions の効果を確認できます。

### 2. Custom Instructions ファイルの作成

プロジェクトのルートに `.github/` ディレクトリを作成し、`copilot-instructions.md` を配置します。

::: code-group

```bash [bash]
mkdir -p .github
touch .github/copilot-instructions.md
```

```powershell [Windows (PowerShell)]
New-Item -ItemType Directory -Force -Path .github
New-Item -ItemType File -Force -Path .github/copilot-instructions.md
```

:::

以下の内容で `.github/copilot-instructions.md` を編集します。

```markdown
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
  - App Service Plan → `asp`, App Service → `app`
  - SQL Server → `sql`, Key Vault → `kv`

## 必須タグ

すべての Azure リソースに以下のタグを設定する:

- `environment`: 環境名（dev / staging / prod）
- `project`: プロジェクト名
- `managed_by`: `"terraform"` 固定

## プロバイダー

- azurerm プロバイダーのバージョンは `~> 4.0` で固定する
- `features {}` ブロックは必須

## 変数ルール

- 変数には必ず `description` と `type` を指定する
- パスワード・接続文字列等の機密値には `sensitive = true` を付与する
- デフォルトのロケーションは `japaneast` とする

## プロジェクト構成

- `modules/`: 再利用可能なモジュール
- 各モジュールは `main.tf`, `variables.tf`, `outputs.tf` の 3 ファイル構成

## タスク分解とサブエージェント

長時間実行タスクは避け、可能な限りタスクを細分化して並列実行することを推奨する。#tool:agent/runSubagent を使用して、以下のタスクをサブエージェントに並列実行させる:

- 独立したコンテキストで実行が望ましいタスク（例：レビュー、テスト）
- 並列化によりスループットが向上するタスク（例：モジュール単位でのレビュー）
- 調査や分析など、他のタスクと独立して実行できるタスク
```

### 3. カスタマイズを適用して既存コードをリファクタリングする

VS Code を再読み込みした後（`Ctrl+Shift+P` → `Developer: Reload Window`）、新しいチャットを開き、以下のプロンプトを実行します。

```
ガイドラインルールに従って、既存の Terraform コードをリファクタリングしてください。
```

ここで、ガイドラインルールとは、先ほど `.github/copilot-instructions.md` に記述した内容を指します。GitHub Copilot が既存コードを Custom Instructions のルールに合わせて修正します。

![](/images/2-refactoring.png)

### 4. 違いを確認する

リファクタリングで どこが変わったか を確認しましょう。以下の点がリファクタリングで修正されたかをチェックします。

| チェック項目 | Before（ステップ 1 の状態） | After（リファクタ後） |
|------------|---------------------------|---------------------|
| コメント言語 | 英語や混在の可能性あり | 日本語で統一 |
| 命名規則 | バラバラの可能性あり | `<種別>-<プロジェクト>-<環境>` 形式 |
| タグ | 不完全 or 不統一の可能性 | `environment`, `project`, `managed_by` を一括設定 |
| 変数 description | 欠落あり | すべての変数に付与 |


> [!TIP] ヒント
> もし Part 1 のコードが既にルールに準拠していた場合は、変更点が少ないかもしれません。
> その場合は「素の GitHub Copilot でもここまでできるが、Custom Instructions があることでチーム全体の一貫性が保証される」と理解してください。

### 5. 新規リソース追加でも確認する（任意）

Custom Instructions がリファクタリングだけでなく、新規コード生成にも適用されることを確認してみましょう。

```
networking モジュールに Azure Bastion を追加してください。
Bastion 用のサブネット（AzureBastionSubnet）と Public IP も作成してください。
```

生成されたコードが Custom Instructions のルールに従っていることを確認します。

確認後、この変更は Undo して元に戻してください（Bastion リソースは不要）。

## まとめ

このパートでは、以下を学び、体験しました。

- `.github/copilot-instructions.md` にプロジェクト共通ルールを記述することで、GitHub Copilot の出力を一貫性のあるものにできる
- Custom Instructions は新規コード生成だけでなく、既存コードのリファクタリングにも適用される
- 命名規則・タグ・コメント言語などのルールをチーム全体で統一できる

ただし、`.github/copilot-instructions.md` はすべてのファイルの編集で常に適用されます。実際には、
ディレクトリやファイルタイプごとに異なるルールを適用したいケースも多いでしょう。たとえば、モジュールコードには「ハードコーディング禁止」のルールを適用したいが、ルートコードには適用したくない場合などです。

次のパートでは、File-based Instructions を使ってファイルのディレクトリ、種別ごとのルールを設定する方法を学びます。
