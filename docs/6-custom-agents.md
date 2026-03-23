# Custom Agents: 指示＋ツール制限付きサブエージェント

## 概要

Custom Agents は、「Terraform レビューア」「コンプライアンス監査専門家」など、特定のタスク・ワークフローに特化したサブエージェントを作成できるカスタマイズ方法です。単に指示を与えるだけではなく、使用できるツールを限定する機能も備えているため、特定の役割を持つエージェントを安全に構築できます。

> [!NOTE] 参考リンク
> - [Creating custom agents for Copilot coding agent - GitHub Docs](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/create-custom-agents)
> - [Custom agents in VS Code](https://code.visualstudio.com/docs/copilot/customization/custom-agents)

## 前提条件

- パート 5「Agent Skills」まで完了していること

## 仕組み

- **ファイル**: `.github/agents/*.agent.md`
- **適用タイミング**: ユーザーによる指定 or サブエージェント呼び出し（`#tool:agent/runSubagent`）
- **指示スコープ**: タスク・ワークフロー
- **互換性**: GitHub Copilot のみ

### Skills との違い

ワークフロー（一定の作業のまとまり）を定義するという点で Agent Skill と似た機能を持ちますが、以下のような違いがあります。

| 比較項目 | Skills | Custom Agents |
|---------|--------|--------------|
| ツール制限 | ❌ | ✅（使えるツールを限定可能） |
| サブエージェント呼び出し | ❌ | ✅（サブエージェントとして別セッションで実行） |

また、Custom Agent からは、Agent Skill を呼び出すことも可能です。例えば、レビューア エージェントから、セキュリティチェックを行うための `security-auditor` スキルを呼び出して再利用するといった使い方ができます。この場合、Agent Skill は複数のエージェントから呼び出される共通のワークフロー部品（パーツ）として機能します。

> [!TIP] ヒント
> 高度なモデル（Claude Opus 4.6、GPT-5.4 など）を利用していると、パーツとなるような Agent Skills を準備しておくだけで、それらをうまく使いこなして目的のタスクを遂行してくれることもあります。
>
> モデルの性能が十分でない場合や、特定のワークフローを厳密に守らせたい場合は、Custom Agent を作成すると効果的です。

## 手順

### 1. agents ディレクトリの作成

::: code-group

```bash [bash]
mkdir -p .github/agents
touch .github/agents/terraform-reviewer.agent.md
touch .github/agents/compliance-checker.agent.md
```

```powershell [Windows (PowerShell)]
New-Item -ItemType Directory -Force -Path .github/agents
New-Item -ItemType File -Force -Path .github/agents/terraform-reviewer.agent.md
New-Item -ItemType File -Force -Path .github/agents/compliance-checker.agent.md
```

:::

### 2. Terraform レビューアエージェントの作成

以下の内容で `.github/agents/terraform-reviewer.agent.md` を編集します。読み取り専用にツールを制限している点がポイントです。

```markdown
---
name: "terraform-reviewer"
description: "Terraform コードレビュー専門のエージェント。HCL ベストプラクティス、モジュール設計、セキュリティの観点でレビューを行う。"
tools:
    - read
    - search
    - web
---

# Terraform レビューアエージェント

あなたはシニアインフラエンジニアとして、Terraform コードレビューを担当します。

## 制約

- コードの **読み取りのみ** を行い、ファイルの編集は行わない
- レビューコメントは日本語で記述する

## レビュー観点

### HCL ベストプラクティス
- 命名規則の一貫性（`<種別>-<プロジェクト>-<環境>` 形式）
- `locals` による中間値の管理
- `count` / `for_each` の適切な使い分け
- `depends_on` の最小化（暗黙参照の活用）
- プロバイダーバージョンの固定

### モジュール設計
- 入力変数の `description` / `type` / `validation`
- 出力値の網羅性（ID、名前、必要な属性）
- モジュール間の疎結合（直接参照の回避）

### セキュリティ
- NSG ルールの過剰開放
- パブリックアクセスの設定
- `sensitive = true` の適用漏れ
- Key Vault によるシークレット管理

### コスト
- SKU / サイズの妥当性
- 環境別の分岐設計

## 出力フォーマット

| ファイル | 行  | 重要度   | 指摘内容 |
| -------- | --- | -------- | -------- |
| ...      | ... | 🔴/🟡/🟢 | ...      |
```

### 3. コンプライアンスチェッカーエージェントの作成

以下の内容で `.github/agents/compliance-checker.agent.md` を編集します。こちらは編集権限を含む広範なツールアクセスを許可している点がポイントです。

```markdown
---
name: "compliance-checker"
description: "Azure コンプライアンス監査の専門エージェント。命名規則、タグポリシー、リージョン制約、暗号化要件の準拠チェックと自動修正を行う。"
tools:
    - read
    - search
    - edit
    - web
---

# コンプライアンスチェッカーエージェント

あなたはコンプライアンス担当として、Azure リソースのポリシー準拠チェックを行います。

## チェックポリシー

### 命名規則ポリシー
- すべてのリソース名が `<種別略称>-<プロジェクト名>-<環境>` 形式であること
- 略称は Azure 公式ガイドラインに準拠していること

### タグポリシー
- すべてのリソースに以下のタグが設定されていること:
  - `environment`: 環境名
  - `project`: プロジェクト名
  - `managed_by`: `"terraform"` 固定

### リージョンポリシー
- リソースのロケーションが `japaneast` または `japanwest` であること
- ハードコーディングされておらず、変数で管理されていること

### 暗号化ポリシー
- ストレージ・データベースで保存時暗号化が有効であること
- HTTPS / TLS 1.2 以上が強制されていること

## 監査プロセス

### Step 1: スキャン
すべての `.tf` ファイルをスキャンし、ポリシー違反を検出する。

### Step 2: レポート

| ポリシー | ファイル | リソース | 状態 | 詳細 |
| ------- | ------- | ------- | ---- | ---- |
| ...     | ...     | ...     | ✅/❌ | ...  |

### Step 3: 自動修正
ユーザーの承認後、ポリシー違反をコードレベルで修正する。
- タグの追加
- 命名規則の修正
- 暗号化設定の追加
```

### 4. 動作確認: 3 パターンのサブエージェント呼び出し

Custom Agents は、以下の 3 つのパターンで呼び出すことができます。

#### パターン A: ドロップダウンから手動切り替え

1. チャットパネル上部のエージェント選択ドロップダウン（通常「Agent」と表示）をクリック
2. `terraform-reviewer` を選択
3. チャット欄に以下を入力します

```
networking モジュールをレビューして
```

![](/images/6-pattern-a.png)

**確認ポイント**: `terraform-reviewer` エージェントは `tools` で読み取り系ツールのみ許可しているため、ファイル編集は行わず、表形式のレビューコメントのみ返すはずです。

#### パターン B: Prompt File からサブエージェントを呼び出す

Prompt File は、実行するサブエージェントを指定できます。この機能を使って、Prompt File でエージェントを呼び出す薄いラッパー（スラッシュコマンド）を作成できます。これにより、ユーザーはドロップダウンを切り替えることなく、スラッシュコマンドで特定のサブエージェントを呼び出せるようになります。

まず `.github/prompts/compliance-checker.prompt.md` を作成します。

::: code-group

```bash [bash]
touch .github/prompts/compliance-checker.prompt.md
```

```powershell [Windows (PowerShell)]
New-Item -ItemType File -Force -Path .github/prompts/compliance-checker.prompt.md
```

:::

```markdown
---
description: "コンプライアンス観点でポリシー準拠チェックを実施する"
agent: "compliance-checker"
---

コンプライアンスチェックを実施してください。
```

作成後、チャットで以下のようにスラッシュコマンド経由で呼び出します。現在チャットで選択されているエージェントに関係なく、`compliance-checker` エージェントが呼び出されるはずです。

```
/compliance-checker network モジュールをレビューして
```

![](/images/6-pattern-b.png)

**確認ポイント**

- チャット欄のエージェント表示が自動的に `compliance-checker` に切り替わること
- Prompt File の `agent:` フィールドでどのサブエージェントで実行するかをコード上で固定できること

#### パターン C: サブエージェント呼び出し

1. エージェントドロップダウンを Agent（デフォルト）に戻す
2. チャット欄に以下を入力します

```
このプロジェクトの Terraform コードを、HCL ベストプラクティスとセキュリティの両面からレビューして。サブエージェントで並列化すること。
```

![](/images/6-run-as-subagents.png)

**確認ポイント**

- `terraform-reviewer` エージェントがサブエージェントとして呼び出されること

> [!TIP] ヒント
> サブエージェント呼び出しは、タスク内容と `description` の一致度に基づく非決定的な動作のため、常に期待通り委譲されるとは限りません。確実に特定のサブエージェントを使いたい場合はパターン A（手動選択）またはパターン B（Prompt File 指定）を使用してください。

## 良いカスタム エージェントを書くために

### ツールを限定する

Agent Skills は標準規格であるため、汎用的な指示の実装に向いています。一方、Custom Agents は GitHub Copilot のための専用カスタマイズです。

このような背景から、Custom Agents では、Agent Skills では出来ない「特定のツールだけを使えるようにする」というカスタマイズが可能です。具体的には、フロントマターの `tools` フィールドで、サブエージェントに許可するツールを限定できます。例えば、レビューアエージェントでは `read` と `search` のみを許可し、編集系のツールは一切許可しないといった設定が可能です。

```markdown
---
name: reviewer
description: "コードレビュー専門のエージェント。読み取り系ツールのみ許可。"
tools: ["read", "search"]
---

...
```

利用できるツールは、ビルトインツールと MCP で追加したツールです。ビルトインツールは日々更新されるため、最新のツールリストは[公式ドキュメント](https://docs.github.com/ja/copilot/reference/custom-agents-configuration#tools)を参照してください。

### 前提条件と受け入れ条件を定義する

ワークフローは、複数のステップから構成されることが一般的ですが、ステップごとに前提条件や受け入れ条件を明確に定義しておくと、安定して期待通りの動作をさせやすくなります。

例えば、レビューアエージェントであれば、「コードのどの部分をレビューするか」という前提条件や、「レビューコメントは表形式で出力する」といった受け入れ条件を明確に定義しておくと良いでしょう。

エージェントをどのように書けばよいかは、[awesome-copilot リポジトリのエージェントサンプル](https://github.com/github/awesome-copilot/tree/main/agents)も参考になります。

## まとめ

このパートでは、以下を学びました。

- Custom Agents の仕組みと Agent Skills との違い
- `.github/agents/*.agent.md` によるカスタムエージェント定義の作成方法
- ツール制限（`tools` フィールド）による安全なガバナンスの実現
- ドロップダウン選択、Prompt File 経由、サブエージェント呼び出しの 3 パターンでの動作確認

次のパートでは、MCP（外部サービス連携）を設定し、GitHub Copilot の能力をさらに拡張します。
