# 付録: Plan モード

## 概要

Plan モード（Plan エージェント）は、コード変更を行う前にタスクの調査と実装計画の作成を行う組み込みエージェントです。複雑な機能追加やリファクタリングにおいて、いきなりコードを書き始めるのではなく、**要件の理解 → エッジケースの発見 → 実装方針の合意** というプロセスを踏むことで、手戻りを減らし、品質の高い実装を実現します。

![従来のアプローチ vs Plan アプローチ](/images/appendix-plan-comparison.drawio.png)

## なぜ Plan が重要か

GitHub Blog の記事 "[Context windows, Plan agent, and TDD](https://github.blog/developer-skills/application-development/context-windows-plan-agent-and-tdd-what-i-learned-building-a-countdown-app-with-github-copilot/)" で、GitHub の Chris Reddington 氏は Plan エージェントの価値を次のように述べています。

> **The Plan エージェントasks questions you may have forgotten.**
> （Plan エージェントは、あなたが忘れていた質問をしてくれる）

Plan エージェントは単にプロンプトから計画を作るのではなく、**明確化のための質問（Clarifying Questions）** を生成します。この質問を通じて、開発者自身が気づいていなかったエッジケースや要件の曖昧さが明らかになります。

### Plan が効果を発揮する場面

| 場面 | Plan なしのリスク | Plan ありの効果 |
|------|-----------------|----------------|
| 新しいモジュールの追加 | 既存コードとの不整合、依存関係の見落とし | アーキテクチャの事前検討、影響範囲の特定 |
| リファクタリング | 影響範囲の見落とし、テスト漏れ | ステップごとの計画、テスト更新の事前把握 |
| 曖昧な要件の実装 | 実装後の大幅な手戻り | 質問による要件の明確化 |
| 複数ファイルにまたがる変更 | 一貫性のない変更、コンフリクト | 変更順序と依存関係の整理 |

また、"[How to maximize GitHub Copilot's agentic capabilities](https://github.blog/ai-and-ml/github-copilot/how-to-maximize-github-copilots-agentic-capabilities/)" では、**"Start with architecture, not implementation"**（実装ではなくアーキテクチャから始めよ）という原則が強調されています。Plan エージェントはこの原則を実践するためのツールです。

## 4 フェーズのワークフロー

Plan エージェントは以下の 4 フェーズで動作します。

![Plan エージェントの 4 フェーズ](/images/appendix-plan-phases.drawio.png)

### ① Discovery（調査）

読み取り専用のツールを使ってコードベースを調査し、タスクの全体像を把握します。

- ファイル構造の確認
- 既存コードのパターン分析
- 依存関係の特定

### ② Alignment（すり合わせ）

要件の曖昧な点について **明確化のための質問** を生成します。

例えば、「database モジュールを追加して」というリクエストに対して：

- 「SQL Server のパブリックアクセスは無効にしますか？」
- 「Key Vault のネットワーク制限はどの程度にしますか？」
- 「既存の networking モジュールとの接続はどのように行いますか？」

### ③ Design（設計）

調査結果と回答を踏まえて、構造化された実装計画を生成します。

- 実装ステップの一覧
- 各ステップの詳細（変更対象ファイル、追加するリソース等）
- 検証方法（`terraform validate`, `terraform plan` 等）

### ④ Refinement（洗練）

フィードバックに基づいて計画を反復的に改善します。計画が承認されるまで、③ と ④ を繰り返します。

## 使い方

Chat ビューのエージェントドロップダウンから **Plan** を選択するか、`/plan` コマンドを使用します。

```
/plan database モジュールを追加して。Azure SQL Server、SQL Database、
Key Vault、Key Vault Secret を含む構成。パブリックアクセスは無効にする。
```

## 計画書の管理

Plan エージェントの出力（計画書）は、メモリと呼ばれる特別なファイルシステム上（`/memories/session/plan.md`）に保存されます。これは `vscode/memory` ツールでのみアクセス可能な、仮想ファイルシステムです。

計画が完成したら、新しいチャットセッションを開始して実装に移りますが、この計画書は `/memories/session/plan.md` からいつでも参照できます。実装中に計画を見返すことで、要件やステップを確認しながら作業を進めることができます。

## Terraform プロジェクトでの活用例

### シナリオ 1: 新しいモジュールの追加

```
/plan modules/database ディレクトリに database モジュールを追加したい。
Azure SQL Server（パブリックアクセス無効、TLS 1.2）、SQL Database、
Key Vault（ネットワーク制限付き）、Key Vault Secret（SQL パスワード保存）を含む。
既存の networking モジュールの VNet/Subnet との接続も考慮して。
```

Plan エージェントが以下のような質問をしてくれます：

- SQL Server の管理者認証方式は？（パスワード認証 / Entra ID 認証）
- Key Vault のアクセスポリシーモデルは？（Vault アクセスポリシー / RBAC）
- 既存の `variables.tf` にどのような変数を追加する必要があるか？

### シナリオ 2: セキュリティ強化のリファクタリング

```
/plan 全モジュールのセキュリティを強化したい。
NSG ルールの見直し、Key Vault のネットワーク制限追加、
SQL Server の監査ログ有効化を計画して。
```

### シナリオ 3: モジュール構成の見直し

```
/plan 現在ルートモジュールにある App Service 関連リソースを
modules/app_service に分離するリファクタリングを計画して。
既存の output や変数参照への影響も含めて検討して。
```

## Plan エージェントのカスタマイズ

### ツールを追加する

`github.copilot.chat.planAgent.additionalTools` 設定を使って、Plan エージェントが利用できるツールを追加できます。例えば、`todo` ツールを追加すれば、計画の中でタスク管理が可能になります。また、MCP サーバーを追加すれば、外部サービスからの情報も活用できます。

```json:settings.json
{
    "github.copilot.chat.planAgent.additionalTools": [
        "todo", // ビルトイン ツール
        "microsoft-docs-mcp/*" // MCP サーバー提供のツール
    ],
}
```

### Plan エージェントの自作

本ハンズオンのパート 6 で学んだ [Custom Agents](./6-custom-agents.md) の仕組みを使って、プロジェクト固有の Plan エージェントを作成できます。

自作の Plan エージェントを記述する際は、Plan エージェントの元々の実装を踏襲することが重要です。本来の実装は、以下のボタンから確認できます。

![](/images/appendix-plan-view.png)

Plan エージェントとして振る舞うためのポイントは、以下の通りです。

- **読み取り専用**: `edit` や `execute/runInTerminal` などのファイルへの書き込みが可能なツールを選択しない
- **要件の明確化のための質問**: 要件の曖昧な点を洗い出す質問を生成するようプロンプトを工夫する（例: `vscode/askQuestions` ツールの利用）
- **計画の構造化**: 調査結果と回答を基に、実装ステップや検証方法を明確に整理する
- **計画の永続化**: `vscode/memory` ツールにより、`/memories/session/plan.md` に計画を保存する

## まとめ

- **Plan エージェント** は、複雑なタスクに取り組む前に詳細な実装計画を作成する組み込みエージェントである
- **Discovery → Alignment → Design → Refinement** の 4 フェーズで要件を明確化し、エッジケースを発見する
- **明確化のための質問** により、開発者自身が気づいていなかった課題が明らかになる
- Custom Agents と Handoffs を組み合わせることで、**計画と実装の分離** をプロジェクト固有のワークフローとして定義できる
- ツールを追加したり、プロジェクト固有の Plan エージェントを作成することで、さらに効果的に活用できる

## 参考リンク

- [Planning with agents in VS Code](https://code.visualstudio.com/docs/copilot/agents/planning)
- [Agents concepts - Planning](https://code.visualstudio.com/docs/copilot/concepts/agents#_planning)
- [Context windows, Plan agent, and TDD: What I learned building a countdown app with GitHub Copilot](https://github.blog/developer-skills/application-development/context-windows-plan-agent-and-tdd-what-i-learned-building-a-countdown-app-with-github-copilot/)
- [How to maximize GitHub Copilot's agentic capabilities](https://github.blog/ai-and-ml/github-copilot/how-to-maximize-github-copilots-agentic-capabilities/)
- [Custom agents in VS Code](https://code.visualstudio.com/docs/copilot/customization/custom-agents)
