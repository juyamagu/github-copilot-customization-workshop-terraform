# GitHub Copilot カスタマイズ ハンズオン — Terraform 編

Azure リソースの Terraform 管理を題材に、GitHub Copilot の **各カスタマイズ手法** を体験するワークショップ資料です。

## リポジトリ構成

```
├── docs/               # VitePress ソース（公開用ハンズオン資料）
├── solution/            # 模範解答（全パート完了後の成果物）
└── package.json         # VitePress 依存
```

## ローカル開発

ローカル環境でハンズオン資料を閲覧するには、以下のコマンドを実行してください。

```bash
npm install
npm run docs:dev      # http://localhost:5173 で開発サーバー起動
npm run docs:build    # 静的サイトビルド
npm run docs:preview  # ビルド結果のプレビュー
```

## ワークショップ概要

| 項目 | 内容 |
|------|------|
| 所要時間 | 約 2 時間 |
| 対象者 | インフラエンジニア、アプリ開発エンジニア |
| テーマ | クラウドインフラの Terraform 管理における GitHub Copilot 活用 |
| 前提環境 | VS Code + GitHub Copilot Chat + Terraform CLI（Linux / macOS / WSL / Windows） |

### パート構成

| # | タイトル | カスタマイズ手法 |
|---|---------|----------------|
| 0 | イントロダクション | — |
| 1 | Agent Mode で骨格を生成 | Agent Mode |
| 2 | Custom Instructions | `.github/copilot-instructions.md` |
| 3 | File-based Instructions | `.github/instructions/*.instructions.md` |
| 4 | Prompt Files | `.github/prompts/*.prompt.md` |
| 5 | Agent Skills | `.github/skills/*/SKILL.md` |
| 6 | Custom Agents | `.github/agents/*.agent.md` |
| 7 | MCP | `.vscode/mcp.json` |
| 8 | Hooks | `.github/hooks/*.json` |
| 9 | まとめ & 応用 | — |

## 付録

- **Plan モード**: GitHub Copilot の Plan モード（エージェント）を活用して、効率的な Terraform コード生成を行う方法を紹介
- **GitHub Copilot を活用した CI/CD ワークフロー**: GitHub Flow をベースに、ローカル開発・CI（Trivy 等）・Copilot Code Review・Coding Agent による修正まで、Terraform 開発の一連のワークフローを解説（上級者向け）
- **Agent Plugins**: 公式マーケットプレイスからエージェントプラグインをインストールして体験する方法を紹介
- **Spec-Driven Development**: Azure Verified Modules と Spec Kit を使った仕様駆動の IaC 開発手法を紹介

## ライセンス

© 2026 Microsoft Japan Co., Ltd. All rights reserved.
