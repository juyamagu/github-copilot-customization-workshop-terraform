# イントロダクション

## 概要

このハンズオンでは、GitHub Copilot のカスタマイズ手法を実際に体験しながら学びます。Azure Web アプリケーション基盤の Terraform コードを題材に、各カスタマイズを段階的に導入していくことで、GitHub Copilot を自分のプロジェクトに最適化する方法を実践的に理解できます。

## 所要時間

<!-- textlint-disable ja-technical-writing/ja-no-mixed-period -->

約 2 時間

<!-- textlint-enable ja-technical-writing/ja-no-mixed-period -->

## 前提条件

- Visual Studio Code がインストールされていること
- GitHub Copilot Chat（VS Code）拡張機能がインストールされていること
- Terraform CLI（`terraform`）がインストールされていること
- 想定ターミナル環境: bash または PowerShell（他の環境でも動作可能ですが未検証）

> [!NOTE] 動作確認
> VS Code 左下の GitHub Copilot アイコンが有効状態（✓）になっていることを確認してください。

## 体験するカスタマイズ手法

GitHub Copilot には様々なカスタマイズ方法があります。今回は、以下の手法を順番に体験していきます。

| 手法 | 設定場所 | 概要 |
|------|---------|------|
| Custom Instructions | `.github/copilot-instructions.md` / `AGENTS.md` | 全リクエストに自動適用されるプロジェクトルール |
| File-based Instructions | `.github/instructions/*.instructions.md` | ファイルパターン別のルール |
| Prompt Files | `.github/prompts/*.prompt.md` | `/コマンド` で呼び出すスラッシュコマンド |
| Agent Skills | `.github/skills/<name>/SKILL.md` | AI が自動選択 or `/コマンド` で呼び出すタスク特化指示 |
| Custom Agents | `.github/agents/*.agent.md` | タスク特化＋ツール制限付きエージェント |
| MCP | `.vscode/mcp.json` | ツール追加、外部サービス連携 |
| Hooks | `.github/hooks/*.json` | イベントトリガーな自動処理 |

## 全体ストーリー

本ハンズオンでは、Azure Web アプリケーション基盤の Terraform コードを 1 つのプロジェクトとして段階的に育てていきます。

1. Agent Mode で骨格を生成する
2. Custom Instructions / File-based Instructions でルールを設定する
3. Prompt Files / Agent Skills で定型タスクを効率化する
4. Custom Agents / MCP で安全なガバナンスと外部連携を実現する
5. Hooks で自動処理を挿入する

各パートで新しいカスタマイズ手法を導入し、「カスタマイズ前後の GitHub Copilot の振る舞いの変化」を体験的に学べる構成になっています。

## 最終的に作成するプロジェクトの構成

```
プロジェクト/
├── .github/
│   ├── copilot-instructions.md            # パート 2 で作成
│   ├── instructions/
│   │   ├── terraform.instructions.md      # パート 3 で作成
│   │   ├── tfvars.instructions.md         # パート 3 で作成
│   │   └── module.instructions.md         # パート 3 で作成
│   ├── prompts/
│   │   ├── add-module.prompt.md           # パート 4 で作成
│   │   ├── terraform-review.prompt.md     # パート 4 で作成
│   │   └── compliance-checker.prompt.md   # パート 6 で作成
│   ├── skills/
│   │   ├── security-auditor/              # パート 5 で作成
│   │   │   └── SKILL.md
│   │   └── cost-optimizer/                # パート 5 で作成
│   │       └── SKILL.md
│   ├── agents/
│   │   ├── terraform-reviewer.agent.md    # パート 6 で作成
│   │   └── compliance-checker.agent.md    # パート 6 で作成
│   └── hooks/
│       └── terraform-fmt.json             # パート 8 で作成
├── .vscode/
│   └── mcp.json                           # パート 7 で作成
├── .gitignore                             # パート 1 で生成
├── main.tf                                # パート 1 で生成
├── variables.tf                           # パート 1 で生成
├── outputs.tf                             # パート 1 で生成
├── providers.tf                           # パート 1 で生成
├── terraform.tfvars.example               # パート 1 で生成
└── modules/
    ├── networking/                         # パート 1 で生成
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── database/                           # パート 4 で追加
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

## ゴール

本ワークショップを通して、以下のスキルを習得することを目指します。

- GitHub Copilot のカスタマイズ手法を理解し、実際に適用できるようになる
- Terraform コードの品質と一貫性を保ちながら、GitHub Copilot を効果的に活用する方法を学ぶ

それでは、次のパートから実際にハンズオンを始めましょう！
