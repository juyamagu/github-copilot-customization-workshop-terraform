# 付録: GitHub Copilot Coding Agent

## 概要

GitHub Copilot Coding Agent は、GitHub の Issue や PR に割り当てることで、コーディングタスクを自律的に実行する AI エージェントです。VS Code で使う GitHub Copilot Chat とは異なり、GitHub.com 上のリモート環境で動作し、リポジトリのコードを読み書きして Pull Request を作成します。

## VS Code の GitHub Copilot Chat との違い

| 比較項目 | GitHub Copilot Chat（VS Code） | GitHub Copilot Coding Agent |
|---------|-------------------------------|------------------------------|
| 実行環境 | ローカル（開発者のマシン） | リモート（GitHub のサーバー） |
| 操作方法 | チャットパネルへのメッセージ入力 | Issue / PR へのアサイン or コメント |
| 成果物 | チャットでの提案・コード生成 | Pull Request の自動作成 |
| 実行時間 | リアルタイム（数秒〜数分） | バックグラウンド（数分〜数十分） |
| 人間の介入 | 随時（ステップごとに確認可能） | 非同期（PR 作成後にレビュー） |
| カスタマイズの反映 | ✅（VS Code で設定したカスタマイズ） | ✅（リポジトリの `.github/` 設定） |

## 動作の仕組み

```
開発者が Issue を作成
    ↓
GitHub Copilot Coding Agent に Issue をアサイン
    ↓
エージェントがリポジトリをクローンし、タスクを分析
    ↓
コードを生成・修正（Agent Skills、Custom Agents も活用）
    ↓
Pull Request を自動作成
    ↓
開発者がレビューして承認 / フィードバック
```

## カスタマイズとの連携

本ハンズオンで作成したカスタマイズの多くは、GitHub Copilot Coding Agent でも活用されます。

| カスタマイズ | Coding Agent での利用 | 備考 |
|------------|----------------------|------|
| Custom Instructions（`copilot-instructions.md`） | ✅ | 命名規則・タグ等のルールが自動適用される |
| File-based Instructions | ✅ | `applyTo` のパターンで対象ファイルに適用 |
| Agent Skills | ✅ | エージェントが自動選択して使用 |
| Custom Agents | ✅ | サブエージェントとして呼び出し可能 |
| Prompt Files | ❌ | VS Code ローカルのみ |
| MCP | 場合による | リモートサーバーへの接続設定が必要 |
| Hooks | ❌ | VS Code ローカルのみ |

> [!TIP] 参考リンク
> - [About GitHub Copilot coding agent - GitHub Docs](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/about-github-copilot-coding-agent)
> - [Using Copilot to work on a task - GitHub Docs](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/using-copilot-to-work-on-a-task)

## Terraform プロジェクトでの活用例

GitHub Copilot Coding Agent を Terraform プロジェクトに活用する具体的なシナリオを紹介します。

### シナリオ 1: 新しいモジュールの追加

```markdown
# Issue: database モジュールの追加

Azure SQL Server と Key Vault を含む database モジュールを追加してください。

## 要件
- Azure SQL Server（パブリックアクセス無効、TLS 1.2）
- SQL Database
- Key Vault（ネットワーク制限付き）
- Key Vault Secret（SQL パスワードを保存）
```

→ Issue に GitHub Copilot Coding Agent をアサインすると、`modules/database/` を作成して PR を自動提出します。

### シナリオ 2: コンプライアンス違反の自動修正

```markdown
# Issue: タグポリシー違反の一括修正

全リソースに `managed_by = "terraform"` タグが設定されていないリソースを修正してください。
```

→ エージェントが全 `.tf` ファイルをスキャンし、タグが欠落しているリソースを自動修正します。

### シナリオ 3: セキュリティ監査と修正

```markdown
# Issue: NSG ルールのセキュリティ強化

security-auditor スキルを使い、NSG の過剰なポート開放を検出して修正してください。
```

→ `security-auditor` スキルを活用し、セキュリティ問題を検出・修正した PR を作成します。

## 運用上の注意事項

> [!WARNING] 自動修正の承認プロセス
> GitHub Copilot Coding Agent が作成した PR は、必ず人間がレビューして承認する必要があります。Terraform コードは実インフラに影響するため、自動生成されたコードをそのままマージしないよう、ブランチ保護ルールの設定を推奨します。

- **ブランチ保護**: Coding Agent の PR を自動マージしないよう設定する
- **レビュー必須**: 少なくとも 1 名の人間レビューアの承認を必須にする
- **terraform plan の確認**: `terraform plan` の出力をレビューし、予期しない変更がないか確認する
- **スコープの明確化**: Issue に具体的な要件を記述し、エージェントの作業範囲を明確にする

## まとめ

- GitHub Copilot Coding Agent は、GitHub の Issue・PR を通じてコーディングタスクを非同期で自律実行する
- VS Code の GitHub Copilot Chat とは実行環境・操作方法が異なるが、リポジトリのカスタマイズ（Skills、Custom Agents 等）は共通して活用できる
- Terraform プロジェクトでは、モジュール追加・コンプライアンス修正・セキュリティ強化などのタスクに活用できる
- 自動生成されたコードは必ず人間がレビューし、`terraform plan` で変更内容を確認してからマージする
