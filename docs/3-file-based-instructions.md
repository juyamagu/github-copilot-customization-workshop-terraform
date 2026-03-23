# File-based Instructions: ファイル種別ルールの適用

## 概要

File-based Instructions は、「ファイルの種類ごとに異なるルールを適用したい」時に効果を発揮するカスタマイズ方法です。たとえば `.tf` ファイルと `.tfvars` ファイルで異なるルールを設定したり、モジュール内のコードに特有の制約を課すことができます。

> [!NOTE] 参考リンク
> - [Adding repository custom instructions for GitHub Copilot - GitHub Docs](https://docs.github.com/en/copilot/customizing-copilot/adding-repository-custom-instructions-for-github-copilot)
> - [Use custom instructions in VS Code](https://code.visualstudio.com/docs/copilot/customization/custom-instructions)

## 前提条件

- パート 2「Custom Instructions」まで完了していること
- Terraform の基本的なファイル構成（`.tf`、`.tfvars`、モジュール）を理解していること

## 仕組み

- ファイル: `.github/instructions/*.instructions.md`
- 適用タイミング: `applyTo` パターンにマッチするファイルが関連するリクエスト時に適用
- スコープ: ファイル種別単位
- 互換性: GitHub Copilot のみ

## 手順

### 1. instructions ディレクトリの作成

::: code-group

```bash [bash]
mkdir -p .github/instructions
touch .github/instructions/terraform.instructions.md
touch .github/instructions/tfvars.instructions.md
touch .github/instructions/module.instructions.md
```

```powershell [Windows (PowerShell)]
New-Item -ItemType Directory -Force -Path .github/instructions
New-Item -ItemType File -Force -Path .github/instructions/terraform.instructions.md
New-Item -ItemType File -Force -Path .github/instructions/tfvars.instructions.md
New-Item -ItemType File -Force -Path .github/instructions/module.instructions.md
```

:::

### 2. Terraform 用インストラクションの作成

以下の内容で `.github/instructions/terraform.instructions.md` を編集します。

```markdown
---
applyTo: "**/*.tf"
---

# Terraform コーディングルール

- `count` と `for_each` の使い分け:
  - リソースの ON/OFF には `count` を使用する
  - 複数の類似リソース生成には `for_each` を使用する
- 変数には必ず `validation` ブロックを追加し、不正な値を早期に検出する
- `locals` ブロックで中間値（リソース名の組み立て等）を管理する
- `lifecycle` ブロックの活用:
  - 本番環境リソースには `prevent_destroy = true` を検討する
  - タグ変更を無視する場合は `ignore_changes` を使用する
- `depends_on` は暗黙の依存関係で解決できない場合のみ使用する
- データソース(`data`)を活用し、既存リソースの参照にはハードコーディングしない
- `terraform fmt` に準拠したフォーマットを維持する
```

> [!WARNING] applyTo の指定について
> `applyTo: "**"` はアンチパターンです。全ファイルで読み込まれてコンテキストを浪費します。具体的なグロブパターンを使いましょう。


### 3. tfvars 用インストラクションの作成

以下の内容で `.github/instructions/tfvars.instructions.md` を編集します。

```markdown
---
applyTo: "**/*.tfvars*"
---

# tfvars ファイルのルール

- シークレット値（パスワード、API キー等）は tfvars ファイルに含めない
  - 代わりに環境変数 `TF_VAR_*` または Key Vault 参照を使用する
- 各値の上にコメントで説明を付記する
- `.tfvars` ファイルは `.gitignore` に追加し、`.tfvars.example` のみをコミットする
- 値の形式:
  - 文字列はダブルクォートで囲む
  - リストは `[]` で記述する
  - マップは `{}` で記述する
```

### 4. モジュール用インストラクションの作成

以下の内容で `.github/instructions/module.instructions.md` を編集します。

```markdown
---
applyTo: "modules/**/*.tf"
---

# モジュール開発ルール

- ハードコーディング禁止: すべての設定値は変数として外部から注入する
- `outputs.tf` に以下を必ず定義する:
  - リソース ID (`*_id`)
  - リソース名 (`*_name`)
  - 他モジュールから参照される可能性のある属性
- 変数のデフォルト値は最小限にする（呼び出し側で明示的に指定させる）
- モジュール内で `provider` ブロックを定義しない（ルートモジュールから継承する）
- リソース間の依存関係は暗黙参照（属性参照）で表現する
```

### 5. 動作確認

File-based Instructions が正しく読み込まれるか確認します。

#### モジュールコード生成で確認

GitHub Copilot Chat（VS Code）に以下を入力します。

```
networking モジュールに Route Table を追加してください。
カスタムルートでトラフィックを制御します。
```

生成されたコードを確認し、以下の点が反映されているかチェックします。

| チェック項目 | 期待する結果 |
|------------|------------|
| ハードコーディング | なし（すべて変数化） |
| outputs.tf | Route Table の ID と名前が出力定義に追加 |
| validation | 新しい変数に validation ブロックあり |
| locals | リソース名の組み立てに locals を使用 |

#### tfvars 生成で確認

GitHub Copilot Chat（VS Code）で `terraform.tfvars.example` の更新を依頼すると、tfvars 用の指示（シークレット禁止、コメント付記等）が反映されることを確認できます。

```
新しく追加した変数を terraform.tfvars.example に反映してください。
```

![](/images/3-tfvars-file.png)

## Instructions の使い分け

前節で学んだ Custom Instructions（`.github/copilot-instructions.md`）は、常にシステムプロンプトに反映されるため、プロジェクト全体に適用したいルールを定義するのに最適です。File-based Instructions は、ファイルの種類や場所に応じて異なるルールを適用したい場合に適しています。

- Custom Instructions が適しているケース
  - プロジェクト概要
  - ディレクトリ構造の説明
  - 開発プロセス（テストの書き方、コードレビューのポイントなど）
  - 命名規則
  - ソフトウェア設計の思想（例: YAGNI、KISS、DRY）
  - AI エージェントの動作に関するルール（例: サブエージェントの活用）
- File-based Instructions が適しているケース
  - 特定の言語のベストプラクティス
  - ファイルの種類や場所に応じたルール

> [!TIP] 最新モデルについて
> Claude Opus 4.6 や GPT-5.4 などの最新モデルでは、調査すればわかる内容（例：ディレクトリ構造）を記述しなくても、ターミナルコマンドの操作などで必要に応じて自ら調査して理解できるようになっています。
>
> そのため、Custom Instructions には、調べてもわからないプロジェクト固有のルールや、GitHub Copilot に特に注意してほしいポイントを記述するのが効果的です。

## まとめ

このパートでは、File-based Instructions を使い、ファイルの種類や場所に応じた異なるルールを GitHub Copilot に適用する方法を学びました。

- `.tf` ファイルには Terraform コーディングルール、`.tfvars` にはシークレット管理ルール、モジュールにはモジュール設計規約を設定した
- `applyTo` のグロブパターンで適用対象を制御できることを確認した
- Custom Instructions（プロジェクト全体）と File-based Instructions（ファイル種別単位）の使い分けを整理した

次のパートでは、Prompt Files を使って `/コマンド` 形式のスラッシュコマンドを作成し、モジュール追加やコードレビューを定型化する方法を学びます。
