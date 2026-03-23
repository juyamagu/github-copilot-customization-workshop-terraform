# 付録: Spec-Driven Development（仕様駆動開発）と IaC

## 概要

**Specification-Driven Development（SDD）** は、仕様（Specification）を唯一の信頼できるソース（Single Source of Truth）とし、その仕様からコードを生成・検証・再生成する開発パラダイムです。

従来の IaC 開発では、開発者がドキュメントを読み、ベストプラクティスを記憶し、手動でコードを書くというプロセスを繰り返していました。SDD はこのプロセスを根本的に変え、**意図（Intent）を先に定義し、AI がその意図に沿った実装を生成する** というアプローチを取ります。

```
従来の開発:  要件 → 手動コーディング → テスト → ドキュメント
    ↕ 乖離が発生しがち
SDD:        仕様（Spec）→ AI が自動生成 → 検証 → 仕様に基づく再生成
    ↕ 仕様が常に正
```

## Azure Verified Modules（AVM）と GitHub Copilot

AVM は、Azure のベストプラクティスに準拠した **検証済みの Terraform / Bicep モジュール** を提供するプロジェクトです。GitHub Copilot と組み合わせることで、以下のような相乗効果が生まれます。

| コンポーネント | 役割 |
|-------------|------|
| **AVM** | 検証済みモジュール群（セキュリティ・コンプライアンス準拠） |
| **GitHub Copilot** | AI による仕様理解・コード生成・ガイダンス |
| **開発者** | ソリューションアーキテクチャの設計に集中 |

### AVM が提供するもの

- Azure リソースごとの標準化されたモジュール
- セキュリティ・コンプライアンスのベストプラクティスが組み込み済み
- Bicep / Terraform の両方に対応
- 継続的にテスト・更新される品質保証

### AI-Assisted 開発の効果

従来は「何時間ものドキュメント調査 → モジュール発見 → 手動コーディング」だったプロセスが、**自然言語で要件を伝えるだけで、AVM モジュールを活用した本番品質のコードが生成される** ようになります。

## Spec Kit: SDD を実現するツール

**Spec Kit** は、SDD のワークフローを GitHub Copilot 上で実現するためのツールです。GitHub Copilot の Prompt Files（本ハンズオンのパート 4 で学んだ仕組み）を活用して、構造化された開発フローを提供します。

### Spec Kit のワークフロー

Spec Kit は以下の 8 ステップで構成されています。各ステップは Copilot Chat のスラッシュコマンドとして実行します。

```
/speckit.constitution    ① 基本方針の定義
        ↓
/speckit.specify         ② 仕様の作成
        ↓
/speckit.clarify         ③ 仕様の明確化（オプション）
        ↓
/speckit.plan            ④ 実装計画の生成
        ↓
/speckit.checklist       ⑤ チェックリストの作成（オプション）
        ↓
/speckit.tasks           ⑥ タスクの分解
        ↓
/speckit.analyze         ⑦ 分析レポートの生成（オプション）
        ↓
/speckit.implement       ⑧ コードの生成
```

### 各ステップの詳細

#### ① Constitution（基本方針）

プロジェクトの基本方針を定義します。使用する技術スタック、セキュリティ要件、命名規則などを自然言語で記述します。

```
/speckit.constitution Azure Verified Modules（AVM）を使用した
Terraform プロジェクトの基本方針を定義して。
セキュリティとリライアビリティのベストプラクティスに従うこと。
命名規則は <種別>-<プロジェクト>-<環境> パターンを使用。
```

→ `constitution.md` が生成され、プロジェクト全体のガイドラインが定義されます。

#### ② Specify（仕様作成）

具体的なインフラ要件を仕様として記述します。

```
/speckit.specify Azure Web アプリケーション基盤の仕様を作成して。
VNet（10.0.0.0/16）、App Service（B1 プラン）、
Azure SQL Database（パブリックアクセス無効）、
Key Vault（ネットワーク制限付き）を含む構成。
```

→ `spec.md` が生成され、各リソースの詳細仕様が定義されます。

#### ③ Clarify（明確化・オプション）

AI が仕様のギャップや曖昧な点を検出し、質問を生成します。

```
/speckit.clarify
```

→ 「高可用性は必要ですか？」「バックアップポリシーの要件は？」など、仕様の不足点が指摘されます。

#### ④ Plan（実装計画）

仕様に基づいて詳細な実装計画を生成します。

```
/speckit.plan 仕様に基づいて Terraform の実装計画を作成して。
AVM モジュールの最新バージョンを使用すること。
```

→ `plan.md` が生成され、モジュール構成、依存関係、実装順序が定義されます。

#### ⑤ Checklist（チェックリスト・オプション）

計画の妥当性を検証するチェックリストを生成します。

```
/speckit.checklist
```

#### ⑥ Tasks（タスク分解）

計画をアクション可能なタスクに分解します。

```
/speckit.tasks
```

→ `tasks.md` が生成され、具体的な実装タスクが一覧化されます。

#### ⑦ Analyze（分析・オプション）

仕様・計画・タスクを横断的に分析し、問題点を報告します。

```
/speckit.analyze
```

#### ⑧ Implement（実装）

すべての前段階の成果物に基づいて、実際のコードを生成します。

```
/speckit.implement
```

→ 仕様に沿った Terraform / Bicep コードが生成されます。

## 本ハンズオンとの関連

Spec Kit が使用する技術は、本ハンズオンで学んだ GitHub Copilot のカスタマイズ手法と密接に関連しています。

| Spec Kit の要素 | 本ハンズオンの対応手法 |
|---------------|-------------------|
| `/speckit.*` コマンド | Prompt Files（パート 4） |
| `constitution.md` | Custom Instructions（パート 2） |
| 仕様に基づくコード生成 | Agent Mode（パート 1） |
| AVM モジュールの参照 | MCP で外部ドキュメント検索（パート 7） |

本ハンズオンで学んだカスタマイズ手法を組み合わせれば、Spec Kit と同様のワークフローを独自に構築することも可能です。

## セットアップ

Spec Kit を使うには、以下のツールが必要です。

### インストール

```bash
# uv パッケージマネージャーのインストール（macOS / Linux）
curl -LsSf https://astral.sh/uv/install.sh | sh

# Windows の場合
# winget install astral-sh.uv

# Spec Kit CLI のインストール
uv tool install specify-cli --from git+https://github.com/github/spec-kit.git
```

### プロジェクトの初期化

```bash
# 新しいディレクトリを作成（既存の Git リポジトリでも可）
mkdir my-avm-project
cd my-avm-project

# Spec Kit プロジェクトの初期化
specify init . --ai copilot --script bash
```

初期化後、VS Code でフォルダを開き、GitHub Copilot Chat で `/speckit.*` コマンドを使って開発を進めます。

## SDD がもたらす変化

### コードファーストから仕様ファーストへ

| 観点 | 従来の IaC 開発 | SDD |
|------|---------------|-----|
| 起点 | コード | 仕様 |
| IaC コード | 手書き | 仕様から自動生成 |
| ドキュメント | コード後に作成（しばしば乖離） | 仕様そのものがドキュメント |
| 品質 | 開発者のスキルに依存 | 仕様に埋め込まれたベストプラクティス |
| リファクタリング | コードを書き直す | 仕様を更新し再生成 |

### 開発者の役割の変化

SDD では開発者の役割が「コードライター」から「ソリューションアーキテクト」にシフトします。

- **設計に集中**: ビジネス要件とアーキテクチャの意思決定に注力
- **品質の自動確保**: 仕様からの自動生成により、ベストプラクティスが自動適用
- **スケール**: 組織全体で一貫した高品質な実装を展開

> [!TIP] 参考リンク
> - [AI-Assisted IaC Solution Development](https://azure.github.io/Azure-Verified-Modules/experimental/ai-assisted-sol-dev/): 概要ページ
> - [Specification-Driven Development (SDD)](https://azure.github.io/Azure-Verified-Modules/experimental/ai-assisted-sol-dev/sdd/): SDD の概念解説
> - [AVM Example for Spec Kit](https://azure.github.io/Azure-Verified-Modules/experimental/ai-assisted-sol-dev/spec-kit/avm-example/): Spec Kit を使った AVM 実装例
> - [github/spec-kit](https://github.com/github/spec-kit): Spec Kit リポジトリ
> - [Azure Verified Modules](https://azure.github.io/Azure-Verified-Modules/): AVM 公式サイト

## まとめ

- **Spec-Driven Development（SDD）** は、仕様を信頼できるソースとして AI がコードを生成する開発パラダイムである
- **Azure Verified Modules（AVM）** の検証済みモジュールと GitHub Copilot を組み合わせることで、品質と効率が向上する
- **Spec Kit** は 8 ステップの構造化されたワークフローで SDD を実現するツールであり、Copilot の Prompt Files を基盤としている
- 本ハンズオンで学んだカスタマイズ手法（Instructions, Prompt Files, Skills, MCP）は、SDD ワークフローの基礎技術として活用されている
