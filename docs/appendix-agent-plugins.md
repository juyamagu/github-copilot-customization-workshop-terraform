# 付録: Agent Plugins（Preview）

## 概要

Agent Plugins は、GitHub Copilot のカスタマイズ（Skills, Agents, MCP 等）を **パッケージ化してチーム・組織に配布できる仕組み** です。個々のカスタマイズファイルを手動でコピーする必要がなく、プラグインとしてインストールするだけで一括適用できます。

## 仕組み

Agent Plugins は GitHub リポジトリをデータソースとしたマーケットプレイス上になりたっています。VS Code の Extensions サイドバー（`Ctrl+Shift+X`）で `@agentPlugins` と検索すると、利用可能なプラグインが一覧表示されます。

### デフォルトのマーケットプレイス

- [github/copilot-plugins](https://github.com/github/copilot-plugins): 公式プラグイン
- [github/awesome-copilot](https://github.com/github/awesome-copilot): コミュニティ公開のプラグインコレクション

### インストール方法

1. VS Code の Extensions サイドバーを開く（`Ctrl+Shift+X`）
2. 検索バーに `@agentPlugins` と入力
3. 一覧からプラグインを選択してインストール

## 設定

### 追加のマーケットプレイス

組織独自のプラグインリポジトリをマーケットプレイスとして登録できます。

```json
// settings.json
{
  // 追加のマーケットプレイスリポジトリ
  "chat.plugins.marketplaces": [
    "your-org/copilot-plugins"
  ]
}
```

### ローカルプラグイン

開発中のプラグインをローカルパスから読み込むことも可能です。

```json
// settings.json
{
  "chat.plugins.paths": [
    "/path/to/local/plugin"
  ]
}
```

## プラグインの構造

Agent Plugins は、本ハンズオンで学んだカスタマイズファイルをまとめたパッケージです。

```
my-terraform-plugin/
├── copilot-instructions.md      # Custom Instructions
├── instructions/
│   ├── terraform.instructions.md
│   └── module.instructions.md
├── skills/
│   ├── security-auditor/
│   │   └── SKILL.md
│   └── cost-optimizer/
│       └── SKILL.md
├── agents/
│   └── compliance-checker.agent.md
├── prompts/
│   └── add-module.prompt.md
└── plugin.json                  # プラグインメタデータ
```

## Terraform プロジェクトでの活用例

### 組織標準ルールセットの配布

組織で統一したい Terraform のルールをプラグインとしてパッケージ化できます。

- **copilot-instructions.md**: 命名規則、タグポリシー、リージョン制約
- **instructions/**: ファイル種別ごとのルール
- **skills/**: セキュリティ監査、コスト最適化の専門知識

```json
// plugin.json の例
{
  "name": "terraform-azure-standards",
  "description": "Azure Terraform プロジェクト向け組織標準ルールセット",
  "version": "1.0.0"
}
```

### Azure ランディングゾーン用スキルパック

Azure のエンタープライズ規模のランディングゾーン構築に必要な専門知識をスキルとして配布できます。

- Hub-Spoke ネットワーク設計スキル
- Azure Policy 準拠チェックスキル
- コスト最適化スキル
- RBAC 設計スキル

### MCP サーバー設定テンプレート

MCP サーバーの設定をプラグインに含めることで、チーム全員が同じ外部連携を利用できます。

- Azure Resource Graph MCP
- Terraform Registry MCP
- Microsoft Learn MCP

## 公式プラグインの例

[github/copilot-plugins](https://github.com/github/copilot-plugins) リポジトリには、以下のような公式プラグインが公開されています。

- **コード品質系**: リンティングルールやベストプラクティスの適用
- **セキュリティ系**: セキュリティ監査の知識とワークフロー
- **フレームワーク系**: 特定フレームワーク向けのルールとスキル

## ポイント

- プラグインは GitHub リポジトリとして管理されるため、**バージョン管理・レビュー・CI** が適用できる
- 組織内で共通のルールセットを **コードとして管理・配布** できる
- 本ハンズオンのカスタマイズ資産をプラグイン化すれば、他プロジェクトでも再利用可能
- 将来的には VS Code Marketplace での公開も想定される

> [!TIP] 参考リンク
> - [github/copilot-plugins](https://github.com/github/copilot-plugins): 公式プラグインマーケットプレイス
> - [github/awesome-copilot](https://github.com/github/awesome-copilot): コミュニティプラグインコレクション

## まとめ

- Agent Plugins は GitHub Copilot のカスタマイズ（Instructions, Skills, Agents, MCP, Prompts）をパッケージ化して配布する仕組みである
- GitHub リポジトリをマーケットプレイスとして活用し、組織内での共有が可能になる
- プラグインをインストールするだけで、チーム全員に統一されたルール・スキルを適用できる
- Terraform プロジェクトでは、組織標準ルールセット、ランディングゾーン用スキルパック、MCP 設定テンプレートの配布に活用できる
