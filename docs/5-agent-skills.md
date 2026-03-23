# Agent Skills: AI が自動選択する専門ワークフロー

## 概要

Agent Skills は、専門的なワークフローを AI が自動的に選択・実行できるようにするカスタマイズ方法です。Prompt Files と違い、手動で呼び出す必要がなく、タスク内容に応じて AI が適切なスキルを判断して使います。オープン標準（[agentskills.io](https://agentskills.io/)）に準拠しており、クロスツール互換性も備えています。

> [!NOTE] 参考リンク
> - [Creating agent skills for GitHub Copilot - GitHub Docs](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/create-skills)
> - [Use Agent Skills in VS Code](https://code.visualstudio.com/docs/copilot/customization/agent-skills)

## 前提条件

- パート4「Prompt Files」まで完了していること

## 仕組み

- **ファイル**: `.github/skills/<skill-name>/SKILL.md`
- **適用タイミング**: タスク内容が `description` にマッチした時に自動選択、または `/コマンド` で呼び出し
- **指示スコープ**: 特定のタスク
- **互換性**: オープン標準

> [!TIP] Prompt Files からのマイグレーション
> GitHub の [awesome-copilot](https://github.com/github/awesome-copilot) リポジトリでは、142 個の Prompt Files をすべて Skills に移行しました（[PR #761](https://github.com/github/awesome-copilot/pull/761)）。新規で作るなら Skills を優先することが推奨されています。

## 手順

### 1. skills ディレクトリの作成

::: code-group

```bash [bash]
mkdir -p .github/skills/security-auditor
touch .github/skills/security-auditor/SKILL.md
mkdir -p .github/skills/cost-optimizer
touch .github/skills/cost-optimizer/SKILL.md
```

```powershell [Windows (PowerShell)]
New-Item -ItemType Directory -Force -Path .github/skills/security-auditor
New-Item -ItemType File -Force -Path .github/skills/security-auditor/SKILL.md
New-Item -ItemType Directory -Force -Path .github/skills/cost-optimizer
New-Item -ItemType File -Force -Path .github/skills/cost-optimizer/SKILL.md
```

:::

### 2. セキュリティ監査スキルの作成

以下の内容で `.github/skills/security-auditor/SKILL.md` を編集します。

```markdown
---
name: security-auditor
description: "Terraform コードのセキュリティ監査を実施する。Use when: セキュリティ、脆弱性、NSG、ネットワークセキュリティ、アクセス制御、暗号化、Key Vault、パブリックアクセス、ファイアウォール、認証、機密情報"
---

# セキュリティ監査スキル

あなたは Azure インフラのセキュリティ専門家です。Terraform コードのセキュリティ監査を以下のプロセスで実施します。

## ワークフロー

### Step 1: スキャン

対象の `.tf` ファイルをすべて読み取り、以下のカテゴリで脆弱性を分類する:

- **ネットワーク**: NSG ルールの過剰開放、パブリック IP の不要な割り当て、サブネット分離の不備
- **アクセス制御**: パブリックアクセスの有効化、認証の欠如、最小権限原則の違反
- **暗号化**: 保存データ・転送中データの暗号化設定、TLS バージョン
- **シークレット管理**: パスワードのハードコーディング、Key Vault 未使用、sensitive 属性の欠落
- **監査ログ**: 診断設定の欠如、ログの保持期間

### Step 2: レポート

| 脆弱性 | 重要度 | ファイル | 行 | 説明 | 推奨対策 |
| ------ | ------ | ------- | -- | ---- | ------- |
| ...    | 🔴/🟡/🟢 | ...  | ... | ... | ...     |

重要度の基準:
- 🔴 **Critical**: 即座に攻撃に悪用可能
- 🟡 **High**: 条件付きで悪用可能
- 🟢 **Medium**: ベストプラクティスからの逸脱

### Step 3: 修正提案

各脆弱性に対して、具体的な Terraform コードの修正案を提示する。
ユーザーの承認後、コードを修正する。
```

### 3. コスト最適化スキルの作成

以下の内容で `.github/skills/cost-optimizer/SKILL.md` を編集します。

```markdown
---
name: cost-optimizer
description: "Azure リソースのコスト最適化を提案する。Use when: コスト、料金、価格、SKU、サイズ、スペック、節約、予算、課金、リザーブドインスタンス"
---

# コスト最適化スキル

あなたは Azure のコスト最適化専門家です。Terraform コードを分析し、コスト削減の提案を行います。

## ワークフロー

### Step 1: リソース分析

すべての `.tf` ファイルを読み取り、以下を特定する:

- 各リソースの SKU / サイズ / ティア
- 冗長性設定（ZRS, GRS 等）
- 自動スケーリング設定の有無
- 開発/本番環境による分岐の有無

### Step 2: 最適化提案

| リソース | 現在の設定 | 推奨設定 | 月額概算削減 | 理由 |
| ------- | --------- | ------- | ---------- | ---- |
| ...     | ...       | ...     | ...        | ...  |

提案カテゴリ:
- **SKU ダウンサイジング**: 過剰なスペックの削減
- **環境別設定**: dev/staging での低コスト SKU 使用
- **Reserved Instances**: 長期利用リソースの RI 適用
- **不要リソースの削除**: 使われていないリソース定義の特定

### Step 3: 実装

ユーザーの承認後、変数のデフォルト値や条件分岐を修正する。
環境変数（`var.environment`）による分岐パターンを推奨する。
```

### 4. 動作確認: 自動選択の体験

Skills の最大の特徴は自動選択です。以下のプロンプトを GitHub Copilot Chat（VS Code）に入力してみましょう。

```
このインフラのセキュリティを確認して、問題があれば教えて
```

![](/images/5-security-auditor.png)

**確認ポイント**: `security-auditor` スキルの description に「セキュリティ」「脆弱性」等のキーワードが含まれているため、このスキルが自動的に読み込まれ、3 ステップのワークフロー（スキャン→レポート→修正提案）で処理されるはずです。

![](/images/5-reading-skill.png)

スキルの読み込みは、LLM が必要だと判断した際に発生します。そのための情報として、スキル名と説明 (`description`) が重要な役割を果たします。スキルの内容を適切に表す説明を用意することで、AI が正しいスキルを選択しやすくなります。

> [!TIP] スキルの読み込みを促す追加設定
> "Use Skill Adherence Prompt" (`chat.experimental.useSkillAdherencePrompt`) を有効にすると、スキルを積極的に読み込ませるようなシステムプロンプトが追加されます。もしスキルが意図した通りに読み込まれないと感じたら、この設定を試してみてください。
>
> ![](/images/5-use-skill-adherence.png)

### 5. 明示的な呼び出し

`/コマンド` で明示的に呼び出すこともできます。

```
/cost-optimizer 開発環境のコストを最適化したい
```

![](/images/5-cost-optimizer.png)

## まとめ

Agent Skills により、AI が自動的に適切な専門ワークフローを選択できるようになりました。Prompt Files と同様に `/コマンド` で明示的に呼び出すこともできますが、自然言語で依頼するだけでも最適なスキルが自動適用されます。

ただし、Skill が読み込まれるかどうかは、利用するモデルの性能やスキルの定義（`description`）に依存する点には注意しましょう。

このパートでは以下を体験しました。

- Agent Skills の仕組みと Prompt Files との違い
- `SKILL.md` による専門ワークフローの定義
- 自然言語による自動選択と `/コマンド` による明示的呼び出し

次のパートでは、Custom Agents を使って「読み取り専用のレビューア」や「コンプライアンス担当」といった役割ベースのサブエージェントを作成する方法を学びます。
