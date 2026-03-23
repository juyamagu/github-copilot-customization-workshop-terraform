# まとめ & 応用

## 振り返り

本ハンズオンでは、GitHub Copilot の主要なカスタマイズ手法を実際に体験しました。Azure Web アプリケーション基盤の Terraform コードを育てながら、段階的にカスタマイズを導入してきました。

### 体験したカスタマイズ

| パート | 手法 | ファイル | 体験したこと |
|-------|------|---------|------------|
| 2 | Custom Instructions | `.github/copilot-instructions.md` | 命名規則・タグ・日本語コメントの自動適用 |
| 3 | File-based Instructions | `.github/instructions/terraform.instructions.md` | `.tf` ファイル固有のルール適用 |
| 3 | File-based Instructions | `.github/instructions/tfvars.instructions.md` | `.tfvars` ファイルのシークレット管理ルール |
| 3 | File-based Instructions | `.github/instructions/module.instructions.md` | モジュール固有の設計ルール |
| 4 | Prompt Files | `.github/prompts/add-module.prompt.md` | `/add-module` コマンドでモジュール雛形生成 |
| 4 | Prompt Files | `.github/prompts/terraform-review.prompt.md` | `/terraform-review` コマンドでレビュー |
| 5 | Agent Skills | `.github/skills/security-auditor/SKILL.md` | AI がセキュリティ監査要求を自動検出 |
| 5 | Agent Skills | `.github/skills/cost-optimizer/SKILL.md` | AI がコスト最適化要求を自動検出 |
| 6 | Custom Agents | `.github/agents/terraform-reviewer.agent.md` | 読み取り専用レビューア |
| 6 | Custom Agents | `.github/agents/compliance-checker.agent.md` | コンプライアンス監査エージェント |
| 7 | MCP | `.vscode/mcp.json` | MS Learn から公式ドキュメント検索 |
| 8 | Hooks | `.github/hooks/terraform-fmt.json` | ツール実行後の terraform fmt 自動実行 |

### カスタマイズ手法の比較

| 手法 | 適用 | 指示スコープ | 互換性 |
|------|------|---------|------------|
| Custom Instructions | 自動 | リポジトリ全体 | GitHub Copilot のみ |
| File-based Instructions | 自動 | ファイル・ディレクトリ | GitHub Copilot のみ |
| Prompt Files | 手動（`/コマンド`） | タスク | GitHub Copilot のみ |
| Agent Skills | 自動、手動（`/コマンド`） | タスク | オープン標準 |
| Custom Agents | 手動、サブエージェント呼び出し | タスク・ワークフロー | GitHub Copilot のみ |
| MCP | 自動（ツール選択） | - | オープン標準 |
| Hooks | 自動（イベント駆動） | - | GitHub Copilot のみ |

## 推奨導入ステップ

自分のプロジェクトに GitHub Copilot のカスタマイズを導入する際は、以下のステップで段階的に進めることを推奨します。公式ガイド「[Customize AI for your project](https://code.visualstudio.com/docs/copilot/guides/customize-copilot-guide)」に沿った流れです。

### Step 1: プロジェクト全体のコーディング規約を設定する

- 命名規則・コードスタイル・プロジェクト固有のルールを Custom Instructions（`.github/copilot-instructions.md`）に集約します。
- チャットで `/init` を実行すると、プロジェクト構造を分析してテンプレートを自動生成できます。

### Step 2: ファイル固有の指示を追加する

- プロジェクト内でファイル種別ごとに異なる規約がある場合、`applyTo` パターンを使った Instructions ファイル（`.github/instructions/*.instructions.md`）を作成します。
- チャットで `/create-instructions` を実行すると、テンプレートを生成できます。

### Step 3: 再利用可能なプロンプトファイルを作成する

- 定型タスクをスラッシュコマンド（`/コマンド名`）として定義します。`.github/prompts/*.prompt.md` にタスクの手順・使用ツール・参照ファイルを記述することで、チーム全体で同じワークフローを共有できます。
- 提携タスクが汎用的なもので、様々なエージェントから呼び出すことでメリットがある場合は、後述の Agent Skills 化することを検討します。
- チャットで `/create-prompt` を実行すると、テンプレートを生成できます。

### Step 4: スキルで専門的な能力を追加する

- 特定のタスクを実行するための指示とスクリプトなどを Agent Skills（`.github/skills/*/SKILL.md`）として定義します。
- チャットで `/create-skill` を実行すると、テンプレートを生成できます。

### Step 5: カスタムエージェントを構築する

- 特定の役割やツール制限を持つエージェント（`.github/agents/*.agent.md`）を作成します。例えばコードを変更せずレビューだけ行う読み取り専用のレビューアや、コンプライアンスチェック専用のエージェントなど、用途に応じたペルソナを定義できます。
- チャットで `/create-agent` を実行すると、テンプレートを生成できます。

### さらに拡張する

上記の 5 ステップでプロジェクトの基本的なカスタマイズが整ったら、以下の手段でさらに拡張できます。

| 手段 | 概要 | ワークショップ |
|------|------|--------------|
| [MCP サーバー](https://code.visualstudio.com/docs/copilot/customization/mcp-servers) | 外部ツール・サービスとの連携 | パート 7 |
| [Hooks](https://code.visualstudio.com/docs/copilot/customization/hooks) | エージェントライフサイクルのイベント駆動タスク自動化 | パート 8 |

## Agent Plugins（Preview）について

上記のようなカスタマイズ設定をプロジェクトチームのメンバーで共有したい場合、[Agent Plugins](https://code.visualstudio.com/docs/copilot/customization/agent-plugins) と呼ばれる仕組みを活用できます。

Agent Plugins は、MCP 設定、Skills、エージェント定義などをパッケージ化して、Git レポジトリ経由で配布できる仕組みです。これを使うと、プロジェクト固有のカスタマイズを簡単にチーム全体で共有したり、他のプロジェクトに移植したりできます。

また、複数の Agent Plugins をまとめてマーケットプレイスとして公開することも可能です。デフォルトでは、以下のパブリック マーケットプレイスが利用可能です。拡張機能ビューで `@agentPlugins` を検索すると、マーケットプレイスに公開されたエージェントプラグインの一覧が表示できます。

- [copilot-plugins](https://github.com/github/copilot-plugins)
- [awesome-copilot](https://github.com/github/awesome-copilot)

> [!NOTE] 注意
> Agent Plugins は Preview 機能のため、VS Code のバージョンや環境によっては利用できない場合があります。

## 次のステップ

- 自分のプロジェクトに `/init` で `copilot-instructions.md` を生成してみる
- チームの定型タスクを Skills として定義する
- プロジェクトで使う外部サービスの MCP サーバーを設定する
- コードレビューや Terraform の自動化に Hooks を活用する
- 付録の応用トピックを確認する

> [!NOTE] 付録
> - [付録: Plan モード](./appendix-plan.md): Plan モードによる効果的な AI 駆動開発ワークフロー
> - [付録: CI/CD ワークフロー](./appendix-ci-cd.md): GitHub Copilot を活用した Terraform CI/CD ワークフロー
> - [付録: Agent Plugins](./appendix-agent-plugins.md): カスタマイズのパッケージ化と配布
> - [付録: Spec-Driven Development](./appendix-spec-driven-dev.md): 仕様駆動の IaC 開発手法

お疲れさまでした！
