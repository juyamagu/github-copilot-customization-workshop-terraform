# MCP: 外部サービス連携

## 概要

MCP（Model Context Protocol）は、GitHub Copilot を外部サービス（API、データベース、ドキュメント検索等）と連携させるためのオープン標準プロトコルです。MCP サーバーを設定することで、GitHub Copilot が必要に応じてツールを自動選択・実行します。

> [!NOTE] 参考リンク
> - [Extending Copilot Chat with the Model Context Protocol (MCP) - GitHub Docs](https://docs.github.com/en/copilot/how-tos/context/model-context-protocol/extending-copilot-chat-with-mcp)
> - [Use MCP servers in VS Code](https://code.visualstudio.com/docs/copilot/chat/mcp-servers)

## 前提条件

- パート 6「Custom Agents」まで完了していること

## 仕組み

- **ファイル**: `.vscode/mcp.json`
- **適用タイミング**: ツール選択時
- **互換性**: オープン標準

## 手順

### 1. MCP 設定ファイルの作成

::: code-group

```bash [bash]
mkdir -p .vscode
touch .vscode/mcp.json
```

```powershell [Windows (PowerShell)]
New-Item -ItemType Directory -Force -Path .vscode
New-Item -ItemType File -Force -Path .vscode/mcp.json
```

:::

ここでは、[MS Learn MCP サーバー](https://learn.microsoft.com/ja-jp/training/support/mcp) を使用して、Microsoft の公式ドキュメントから信頼された最新情報を取得するツールを追加します。以下の内容で `.vscode/mcp.json` を編集します。

```json
{
    "servers": {
        "microsoft-docs-mcp": {
            "type": "http",
            "url": "https://learn.microsoft.com/api/mcp"
        }
    }
}
```

> [!TIP] ヒント
> リモート HTTP 型の MCP サーバーはローカルランタイム不要で最も手軽に利用できます。`stdio` 型（`npx` / `uvx` でローカルプロセスを起動する方式）の場合は Node.js / Python が必要です。

### 2. MCP サーバーの起動確認

1. `mcp.json` 上にて、MS Learn MCP サーバー上部の **Start** ボタンをクリック
2. サーバーの状態が **Running** になることを確認
3. VS Code のチャットパネルの **ツール アイコン** をクリックし、MS Learn MCP が利用可能なツールとして表示されていることを確認

![](/images/7-mcp-running.png)

### 3. 動作確認

チャット欄に以下を入力して、MCP ツールが使われる様子を確認します。

```
Azure App Service の VNet 統合について、Microsoft Learn から検索して教えて
```

![](/images/7-learn-mcp-ask.png)

**確認ポイント**

- `microsoft_docs_search` や `microsoft_docs_fetch` などの MCP ツールが呼び出されている
- Microsoft Learn の公式ドキュメントに基づいた回答が返る

もう一つ、Terraform に関連する質問も試してみましょう。

```
Terraform の azurerm_linux_web_app リソースの site_config で設定できる項目について、Microsoft Learn から検索して教えて
```

## カスタムエージェントの再定義

パート 6「Custom Agents」で作成した `compliance-checker` エージェントを、MCP ツールを活用するように再定義してみましょう。以下のように、`tools` に MCP ツールを追加し、エージェントの説明文に「Microsoft Learn から情報を検索する」旨を追記します。

````markdown
---
name: "compliance-checker"
description: "Azure コンプライアンス監査の専門エージェント。命名規則、タグポリシー、リージョン制約、暗号化要件の準拠チェックと自動修正を行う。"
tools:
    - read
    - search
    - edit
    - web
    - microsoft-docs-mcp/*
---

# コンプライアンスチェッカーエージェント

あなたはコンプライアンス担当として、Azure リソースのポリシー準拠チェックを行います。

## チェックポリシー

### 命名規則ポリシー
- すべてのリソース名が `<種別略称>-<プロジェクト名>-<環境>` 形式であること
- 略称は Azure 公式ガイドラインに準拠していること

### タグポリシー
- すべてのリソースに以下のタグが設定されていること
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

## ドキュメントの参照

`microsoft_docs_search` と `microsoft_code_sample_search` ツールを使用して、Azure の公式ドキュメントから Azure リソース管理のベストプラクティスと、Terraform コードのサンプルを検索することが出来ます。

参照した情報は、参照した箇所ごとに footnote で引用を示してください。

```
公式のベストプラクティスでは～です[^1]が、実際は...(省略)

[^1]: [Azure リソース管理のベストプラクティス](https://learn.microsoft.com/azure/architecture/best-practices/resource-management)
```
````

編集が完了したら、エージェントを呼び出して、MCP ツールが活用されていることを確認してみましょう。

```
/compliance-checker network モジュールをレビューして
```

![](/images/7-custom-agent-with-mcp.png)

**確認ポイント**

- `microsoft_docs_search` や `microsoft_code_sample_search` などの MCP ツールが呼び出されている
- Microsoft Learn の公式ドキュメントに基づいて、コードの修正提案やベストプラクティスの指摘が行われている

## まとめ


このパートでは以下を体験しました。

- MCP サーバーの設定と起動
- MCP ツールを活用した外部ドキュメント検索
- カスタムエージェントへの MCP ツール統合

MCP サーバーを導入すると、GitHub Copilot に与えるツールを増やすことが出来ます。効果的に外部サービスと連携することで、GitHub Copilot の回答の精度を向上させることが可能になります。

次のパートでは、Hooks（自動処理）を設定し、エージェントのアクションに対して自動的な後処理を挿入します。
