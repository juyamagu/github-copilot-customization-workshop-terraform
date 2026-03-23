# Hooks: 自動処理

## 概要

Hooks は、エージェントのライフサイクルイベント（ファイル編集後、ツール実行前等）で特定のシェル コマンドを実行する仕組みです。AI の判断に依存しない決定論的な処理を挿入できるため、監査、コード整形、ドキュメント生成など、様々な用途に活用できます。

> [!NOTE] 参考リンク
> - [Using hooks with GitHub Copilot agents - GitHub Docs](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/use-hooks)
> - [Hooks configuration - GitHub Docs](https://docs.github.com/en/copilot/reference/hooks-configuration)
> - [Agent hooks in VS Code](https://code.visualstudio.com/docs/copilot/customization/hooks)

## 前提条件

- パート 6「Custom Agents」まで完了していること

## 仕組み

- **ファイル**: `.github/hooks/*.json`
- **適用タイミング**: エージェントのライフサイクルイベント時
- **互換性**: GitHub Copilot のみ

> [!WARNING] プレビュー機能
> 現在、GitHub Copilot の Hooks は Preview 機能です。組織のエンタープライズポリシーで無効化されている場合があります。動作しない場合は管理者に確認してください。

## イベント一覧

VS Code の Agent Hooks で使用できるイベントは以下の 8 種類です（PascalCase）

| イベント | タイミング |
|---------|----------|
| `SessionStart` | セッション開始時 |
| `UserPromptSubmit` | ユーザーがプロンプト送信時 |
| `PreToolUse` | ツール実行前 |
| `PostToolUse` | ツール実行後 |
| `PreCompact` | コンテキスト圧縮前 |
| `SubagentStart` | サブエージェント開始時 |
| `SubagentStop` | サブエージェント終了時 |
| `Stop` | エージェント停止時 |

## 手順

### 1. hooks ディレクトリの作成

::: code-group

```bash [bash]
mkdir -p .github/hooks
touch .github/hooks/terraform-fmt.json
```

```powershell [Windows (PowerShell)]
New-Item -ItemType Directory -Force -Path .github/hooks
New-Item -ItemType File -Force -Path .github/hooks/terraform-fmt.json
```

:::

### 2. terraform fmt 自動実行フックの作成

以下の内容で `.github/hooks/terraform-fmt.json` を編集します。エージェントの処理が終了した後に `terraform fmt` を自動実行する `Stop` フックを定義しています。

```json
{
    "hooks": {
        "Stop": [
            {
                "type": "command",
                "command": "terraform fmt -recursive",
                "timeout": 10
            }
        ]
    }
}
```

### 3. 動作確認

1. VS Code の自動フォーマットを一時的に無効化します。設定（`Ctrl+,`）を開き、`Editor: Format on Save` (`editor.formatOnSave`) をオフにします
2.  `.tf` ファイルのフォーマットを意図的に崩します（インデントを壊す等）

```hcl
# variables.tf に以下のような崩れたコードを追加
variable "hook_test" {
default     =       "test"
  type=string
}
```

3. エージェントモードで任意の指示をします（例: `このファイルの実装を説明して`）

```
このファイルの実装を説明して
```

4. エージェントが応答を完了するのを待つか、途中で Stop ボタンを押します
5. 先ほど崩したフォーマットが自動的に修正されていることを確認します

**確認ポイント**

- フックが動かない場合は `Chat: Configure Hooks`（コマンドパレット `Ctrl+Shift+P`）で読み込み状態を確認
- 組織のポリシーで Hooks が無効化されている場合は動作しません

## Hooks の活用例

上記ではフォーマットに特化した例を示しましたが、Hooks はあらゆるシェルコマンドを実行できるため、様々な用途に活用できます。

### TODO / FIXME 検出

AI が生成したコードに残った TODO や FIXME を自動で一覧表示します。

```json
{
    "hooks": {
        "Stop": [
            {
                "type": "command",
                "command": "grep -rn 'TODO\\|FIXME\\|HACK' --include='*.tf' . || true",
                "timeout": 10
            }
        ]
    }
}
```

### ドキュメント自動生成

[terraform-docs](https://terraform-docs.io/) を使ってモジュールの README を自動更新します。

```json
{
    "hooks": {
        "Stop": [
            {
                "type": "command",
                "command": "command -v terraform-docs > /dev/null 2>&1 && terraform-docs markdown . > README.md || true",
                "timeout": 10
            }
        ]
    }
}
```

## まとめ

- Hooks を使うことで、エージェントのライフサイクルイベントにシェルコマンドを自動挿入できることを学んだ
- `Stop` イベントに `terraform fmt` を設定し、フォーマットの自動修正を体験した
- フォーマット以外にも、TODO 検出やドキュメント自動生成など幅広い活用ができる

これですべてのカスタマイズ手法を体験しました。次のパートでは、全体のまとめと応用について説明します。
