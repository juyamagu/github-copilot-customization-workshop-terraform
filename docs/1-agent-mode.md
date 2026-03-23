# Agent Mode で Terraform プロジェクトの骨格を生成

## 概要

このパートでは、GitHub Copilot Chat（VS Code）の Agent Mode を使って、Azure Web アプリケーション基盤の Terraform プロジェクトを一気に生成します。まだカスタマイズを何も入れていない「素の状態」で GitHub Copilot がどのように動くかを確認し、後のパートで導入するカスタマイズのベースラインとします。

> [!NOTE] 参考リンク
> - [GitHub Copilot in VS Code](https://code.visualstudio.com/docs/copilot/overview)
> - [Asking GitHub Copilot questions in your IDE - GitHub Docs](https://docs.github.com/en/copilot/using-github-copilot/copilot-chat/asking-github-copilot-questions-in-your-ide)

## 手順

### 1. 環境準備

1. Visual Studio Code を起動します
2. GitHub Copilot Chat（VS Code）拡張機能がインストールされていることを確認します
3. 新しいフォルダを作成し、プロジェクト用のワークスペースを開きます

::: code-group

```bash [bash]
mkdir copilot-terraform-handson
cd copilot-terraform-handson
code .
```

```powershell [Windows (PowerShell)]
mkdir copilot-terraform-handson
cd copilot-terraform-handson
code .
```

:::

### 2. ワークスペース設定の追加

ユーザープロファイルのカスタム命令やスキルが読み込まれると、生成結果に影響を与える可能性があります。ワークショップではなるべく素の状態で GitHub Copilot を使うため、以下の設定を `.vscode/settings.json` に追加して、ユーザープロファイルの設定を無効化します。

```json [.vscode/settings.json]
{
    "chat.agentSkillsLocations": {
        "~/.copilot/skills": false,
        "~/.agents/skills": false,
        "~/.claude/skills": false
    },
    "chat.agentFilesLocations": {
        "~/.copilot/agents": false
    },
    "chat.instructionsFilesLocations": {
        "~/.copilot/instructions": false,
        "~/.claude/rules": false
    },
    "chat.hookFilesLocations": {
        "~/.copilot/hooks": false,
        "~/.claude/settings.json": false
    }
}
```

> [!WARNING] その他の設定の影響
> 上記ディレクトリへの配置以外でも、拡張機能経由でエージェント、プロンプト、Skills などの設定が追加される可能性があります。すべての影響を排除したい場合は、新しく VS Code のユーザープロファイルを作成して、クリーンな状態でワークスペースを開くことをおすすめします。
> - [Profiles in Visual Studio Code](https://code.visualstudio.com/docs/configure/profiles)

### 3. Agent Mode の起動

1. GitHub Copilot のアイコンをクリックし、チャットパネルを開きます
2. チャットパネル上部のセレクトボックスから `Agent` を選択します
3. ビルトインツールの選択画面が表示されたら、Built-in のツールのみを選択して有効化します

![ビルトインツールの選択](/images/1-select-built-in-tools.png)

> [!WARNING] ツール選択について
> Agent Mode では、ツールの使用が生成結果に大きく影響します。今回は「ビルトインツールのみ」を選択し、外部ツールは一切使わない状態で試してみましょう。

### 4. Terraform プロジェクトの骨格を生成


Agent Mode のチャットパネルで、次のように依頼します。

```
Azure 上に Web アプリケーション基盤を Terraform で構築してください。以下の構成でお願いします。

リソース:
- Resource Group
- VNet + 2 Subnets (app-subnet, data-subnet)
- Network Security Group（HTTP/HTTPS の受信許可）
- App Service Plan (Linux, B1)
- App Service (.NET 8)

ファイル構成:
- providers.tf: azurerm プロバイダー設定
- main.tf: ルートモジュール（RG + App Service Plan + App Service + networking モジュール呼び出し）
- variables.tf: ルート変数
- outputs.tf: ルート出力値
- terraform.tfvars.example: 変数のサンプル値
- modules/networking/: VNet, Subnets, NSG

App Service Plan と App Service はルートの main.tf に直接記述してください。
networking モジュールには main.tf, variables.tf, outputs.tf を含めてください。
```

GitHub Copilot が複数のファイルを自動で生成し、コードを提案してくれます。提案されたコードを確認し、Accept をクリックして承諾します。

> [!WARNING] 生成結果のばらつき
> Agent Mode が提案するコードの内容は毎回異なる場合があります。提案された内容を確認し、プロジェクトの要件に合っているかを判断してから承諾してください。

### 5. 生成結果の確認

生成されたファイルの構成を確認します。以下のようなファイルが作成されているはずです。

```
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── terraform.tfvars.example
└── modules/
    └── networking/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

### 6. コードの検証

ターミナルで以下を実行して、生成されたコードの構文を検証します。

```bash
terraform fmt -recursive
terraform init
terraform validate
```

## ベースラインの確認ポイント

ここで生成されたコードを観察し、以下の点をメモしておきましょう。後のパートでカスタマイズを導入した後に比較します。

- コメントは何語で書かれていますか？（日本語？英語？）
- リソース名の命名規則は一貫していますか？（例: `rg-myapp-prod` のような規約に沿っているか？）
- タグは設定されていますか？（`environment`, `project` 等の共通タグがあるか？）
- 変数に `description` は付いていますか？
- 変数に `validation` ブロックは付いていますか？
- `sensitive = true` は適切に設定されていますか？（パスワード等の変数）
- `locals` で中間値を管理していますか？

## まとめ

- GitHub Copilot Chat（VS Code）の Agent Mode を使い、Terraform プロジェクトの骨格を自動生成した
- カスタマイズなしの状態で生成されたコードの特徴を確認し、ベースラインとして記録した
- 次のパートでは、カスタマイズ手法を段階的に導入し、GitHub Copilot の出力がどう変わるかを体験する
