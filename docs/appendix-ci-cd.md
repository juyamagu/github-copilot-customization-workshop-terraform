# 付録: GitHub Copilot を活用した Terraform CI/CD ワークフロー

## シナリオ設定

本記事では、Terraform でインフラストラクチャを管理するチームが **database モジュールを追加する** タスクを、GitHub Issue 起点で進める様子を追体験します。

### チーム

| メンバー | 役割 |
|---------|------|
| リーダー👔 | Issue の起票、最終承認 |
| 開発者👨‍💻 | 実装担当。VS Code + GitHub Copilot Chat を使用 |
| レビューア👀 | コードレビュー担当 |

### 環境

チームは [azure-samples/terraform-github-actions](https://github.com/Azure-Samples/terraform-github-actions) をベースに、以下の CI/CD パイプラインを構築済みです。

| ワークフロー | トリガー | 内容 |
|------------|---------|------|
| [Terraform Unit Tests](https://github.com/Azure-Samples/terraform-github-actions/blob/main/.github/workflows/tf-unit-tests.yml) | 全 push | `fmt` → `validate` → セキュリティスキャン |
| [Terraform Plan / Apply](https://github.com/Azure-Samples/terraform-github-actions/blob/main/.github/workflows/tf-plan-apply.yml) | PR / main push | `plan` → PR コメント投稿 → 承認後 `apply` |
| [Terraform Drift Detection](https://github.com/Azure-Samples/terraform-github-actions/blob/main/.github/workflows/tf-drift.yml) | cron（毎晩） | `plan` で差分検出 → Issue 自動作成 |

認証は OIDC（Federated Credentials）、Terraform State は Azure Storage Account に保管、`production` 環境に protection rule（承認者設定）を構成しています。

> [!TIP] ベースラインの詳細
> - [Deploy to Azure infrastructure with GitHub Actions - Microsoft Learn](https://learn.microsoft.com/en-us/devops/deliver/iac-github-actions): アーキテクチャ解説
> - [azure-samples/terraform-github-actions](https://github.com/Azure-Samples/terraform-github-actions): リファレンス実装

### GitHub Copilot によるエンハンス

このベースラインに GitHub Copilot を組み合わせることで、開発フロー全体を強化します。以下が各フェーズのエンハンスポイントです。

| # | フェーズ | 作業者 | ベースライン | + GitHub Copilot |
|---|---------|-------|------------|------------------|
| ① | Issue 作成 | リーダー | 手動で起票 | GitHub Copilot Chat で要件を構造化 |
| ② | Issue 確認 & 計画 | 開発者 | Issue を読み手動で設計 | GitHub MCP / `gh` で Issue 取得 → Plan エージェント |
| ③ | ブランチ作成 & 実装 | 開発者 | 手動コーディング | Agent Mode + カスタマイズで自動生成 |
| ④ | ローカルレビュー | 開発者 | 手動 CLI 実行 | `/terraform-review` + レビューエージェントでセルフレビュー |
| ⑤ | PR 作成 | 開発者 | 手動で PR 作成 | GitHub MCP / `gh pr create` + 説明文自動生成 |
| ⑥ | CI | 自動 | fmt + validate + scan + plan | GitHub Advanced Security でのセキュリティチェック |
| ⑦ | Code Review | レビューア | 人間のみ | GitHub Copilot Code Review + 人間 |
| ⑧ | 差し戻し修正 | Coding Agent | 人間が手動修正 | Coding Agent が自動修正 |
| ⑨ | Drift Detection | 自動 | Issue 自動作成のみ | Coding Agent で自動修正 → PR |

## 全体像

![GitHub Flow × GitHub Copilot ワークフロー全体像](/images/appendix-ci-cd-workflow.drawio.png)

## 起票フェーズ

### ① リーダー👔が Issue を作成する

リーダー👔は、次のスプリントで database モジュールを追加するタスクを Issue として起票します。VS Code の GitHub Copilot Chat で要件を整理してから Issue に記載します。

```
/plan 既存の networking モジュールと同じ設計パターンで、
Azure SQL Database と Key Vault を含む database モジュールを追加したい。
必要なリソースと変数の一覧を整理して、Issue に起票して。
```

GitHub Copilot はリポジトリの構造と既存コードを分析し、以下のような情報を構造化してくれます。

- 必要な Terraform リソースの一覧
- 変数定義と出力定義の案
- 既存モジュールとの接続点
- セキュリティ要件（パブリックアクセス無効化、TLS 強制など）

![](/images/appendix-ci-cd-create-issue.png)

## 実装フェーズ

### ② 開発者👨‍💻が Issue を確認し、計画を立てる

先ほどの Issue #1 が開発者👨‍💻にアサインされました。

開発者👨‍💻は、GitHub MCP よりも普段使っている[GitHub CLI](https://cli.github.com/) (`gh`) のほうが使いやすいため、`gh` コマンドを GitHub Copilot に操作させています。これは、自分のユーザープロファイル（`~/.copilot/skills/`）に以下のような Skill を実装して実現しています。

```markdown:~/.copilot/skills/github/SKILL.md
---
name: github
description: GitHub を操作するスキル (when to use: GitHub Issue や PR を操作したいとき)
---

`gh` コマンドを使用して、GitHub の Issue や PR を操作するためのスキルです。Chat 内で `@github` と呼び出すことで、GitHub 上のリソースを取得・操作できます。

...(省略)...

```

このような Skill があれば、以下のようなシンプルな指示で、GitHub Copilot に Issue の内容を取得させることができます。この操作は何度も繰り返すのでプロンプトファイル化して `/list-issues` コマンドで呼び出せるようにしています。


```
今対応しないといけない issue をリストアップして

or 

/list-issues
```

一覧の中から Issue #1 を対応すると決定したら、Plan モードに切り替えて実装前の計画を立てます。

```
/plan Issue #1 を実装したい。
```

Plan エージェントは以下のことを行います。

1. リポジトリの既存コードを調査し、設計パターンを把握
2. 不足している要件や曖昧な点を質問（「Key Vault のネットワーク制限は必要ですか？」など）
3. 実装ステップ・検証ステップを含む計画を生成
4. 計画を `plan.md`（セッションメモリ）に自動保存

![](/images/appendix-ci-cd-plan.png)

> [!TIP] Spec-Driven Development（SDD）との違い
> Plan エージェントの計画はセッション単位で消えるライトな計画です。設計仕様をドキュメントとして永続化し、仕様からコードを生成する本格的なアプローチには [Spec-Driven Development（SDD）](./appendix-spec-driven-dev.md) を参照してください。

### ③ 開発者👨‍💻がブランチを切り、実装する

計画ができたので、Issue からブランチを切ります。開発者👨‍💻は `gh` を使い慣れているので、ターミナルからブランチを作成します。

```bash
gh issue develop 1 --checkout
# → feature/1-add-database-module ブランチが作成される
```

ブランチに切り替えたら、② で作成した計画を Agent Mode に実装させます。

```
実装をお願いします
```

あとは、本ハンズオンで作成したようなカスタマイズが自動的に適用されるため、命名規則やセキュリティ要件を毎回指示しなくても規約に沿ったコードが生成されます。

| カスタマイズ | 役割 |
|------------|------|
| `copilot-instructions.md` | 命名規則・タグ・日本語コメントの強制 |
| `terraform.instructions.md` | `.tf` ファイル固有のルール |
| `module.instructions.md` | モジュール設計ルール |
| `/add-module` プロンプト | モジュール雛形の生成 |
| `security-auditor` スキル | セキュリティ要件の自動適用 |

> [!TIP] Test-Driven Development（TDD）
> 仕様駆動の計画を立てた後、テストコードから先に書く TDD スタイルで実装することも AI エージェント開発で非常に有効です。`copilot-instructions.md` に TDD を促すルールを追加しておけば、テストコードの雛形も自動生成されるため、TDD の習慣がない開発者でも自然に TDD スタイルで実装できるようになります。

### ④ 開発者👨‍💻が CI に送る前にローカルでレビューする

実装が終わったら、PR を出す前にローカルでセルフレビューをかけます。CI で失敗してからやり直すより、ローカルで事前にキャッチする（シフトレフト）ほうが効率的です。

パート 6 で作成した `terraform-reviewer` エージェントを使って、GitHub Copilot にレビューを依頼し、指摘された点を修正します。

```
/terraform-review
```

> [!TIP] ローカルレビューのポイント
> 本ハンズオンで紹介したエージェントでは静的解析ツールの実行は最小限でしたが、実際のプロジェクトでは `terraform fmt`, `terraform validate`, `tflint`, `checkov`, `trivy` などを組み合わせて、コード品質とセキュリティ要件の両方をレビューすることが重要です。これらのツールをエージェントに組み込むことで、レビューの自動化と品質向上が同時に実現できます。
>
> 一連のコマンドを Makefile やタスクランナーにまとめておき、エージェントからはそのコマンドを呼び出す形にすると、ツールの追加・変更があってもエージェントのプロンプトを変える必要がなくなり、メンテナンスが楽になります。

### ⑤ 開発者👨‍💻が PR を作成する

ローカルレビューをパスしたら、PR を作成します。ここでも、提携作業を減らすためにプロンプトファイル化して `/create-pr` で呼び出せるようにしています。プロンプトファイルの中身は、例えば次のようなものです。

```
---
name: create-pr
description: ブランチの変更で PR を作成するプロンプト
---

GitHub MCP Server の `create_pull_request` ツールを呼び出して、現在のブランチの変更で PR を作成してください。

利用するテンプレートは `pr_template.md` で、テンプレートに沿って変更内容の要約と、関連する Issue へのリンクを自動生成してください。

## 前提条件

PR を作成するために、以下を満たしている必要があります。

- Git ワークフローが GitHub Flow に従っている
- ブランチがリモートにプッシュされている
- pr_template の内容で指示されている情報がそろっている
- ローカルでのテストにパスしている
```

![](/images/appendix-ci-cd-create-pr.png)

> [!TIP] PR 品質の担保
> PR 作成までのプロセスと品質ゲートをチームで標準化することが重要です。これにより、作業者とレビューアの両方の作業負荷を減らし、レビュー疲れを防止できます。例えば、以下のようなルールを設けると良いでしょう。
> - PR 作成前にローカルレビューを必須化
> - PR テンプレートの利用を必須化（変更内容の要約、関連 Issue へのリンクなど）
> - PR タイトルに変更の種類を含める（例: `[Feature] Add database module`）
> - PR サイズの上限を設ける（例: 変更行数 300 行以下）

## レビューフェーズ

### ⑥ CI が自動で回る

PR が作成されると、GitHub Actions のワークフローが自動的にトリガーされます。

GitHub Actions では、`terraform fmt`, `terraform validate`, `tflint`, `checkov`, `trivy` などのツールを組み合わせて、コード品質とセキュリティ要件の両方をチェックしています。これらのツールの結果は GitHub Advanced Security の Security タブにアップロードされ、PR 上にもアラートが表示されます。

::: details GitHub Actions ワークフロー構成例

全 push で実行される静的解析ワークフローです。

```yaml
# .github/workflows/tf-unit-tests.yml
name: Terraform Unit Tests

on:
  push:

permissions:
  security-events: write
  contents: read

jobs:
  terraform-unit-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3

      - name: Terraform Init
        run: terraform init -backend=false

      - name: Terraform Validate
        run: terraform validate

      - name: Terraform Format
        run: terraform fmt -check -recursive

      - name: Trivy IaC Scan
        uses: aquasecurity/trivy-action@0.28.0
        with:
          scan-type: 'config'
          scan-ref: '.'
          severity: 'HIGH,CRITICAL'
          exit-code: '1'
          format: 'sarif'
          output: 'trivy-results.sarif'

      # GHAS の Security タブに結果をアップロード
      - name: Upload SARIF to GitHub Advanced Security
        if: success() || failure()
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: trivy-results.sarif
          category: trivy
```

:::

[GitHub Advanced Security（GHAS）](https://docs.github.com/en/get-started/learning-about-github/about-github-advanced-security)は、GitHub が提供するセキュリティ機能群（Code Scanning、Secret Scanning、Dependabot など）です。GHAS が有効なリポジトリでは、Trivy のスキャン結果が SARIF 形式で **Security タブ** にアップロードされます。リファレンス実装では checkov の結果を同様に GHAS に送っています。これにより、セキュリティアラートをリポジトリの Security タブで一元管理でき、PR 上にもアラートが表示されます。

![](/images/appendix-ci-cd-ghas.png)

また、`terraform plan` を実行し、その結果を PR コメントに投稿するワークフローも定義します。main マージ後に `apply` が自動で実行され、ターゲットの環境に変更が反映されます。ただし、対象環境に protection rule が設定されていれば、承認者による承認が必要になります（例: production 環境）。

::: details Terraform Plan / Apply ワークフロー構成例

```yaml
# .github/workflows/tf-plan-apply.yml（抜粋）
name: Terraform Plan/Apply

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

permissions:
  id-token: write      # OIDC 認証
  contents: read
  pull-requests: write  # plan 結果を PR コメントに投稿

env:
  ARM_CLIENT_ID: "${{ secrets.AZURE_CLIENT_ID }}"
  ARM_SUBSCRIPTION_ID: "${{ secrets.AZURE_SUBSCRIPTION_ID }}"
  ARM_TENANT_ID: "${{ secrets.AZURE_TENANT_ID }}"

jobs:
  terraform-plan:
    runs-on: ubuntu-latest
    env:
      ARM_SKIP_PROVIDER_REGISTRATION: true  # read-only ID
    outputs:
      tfplanExitCode: ${{ steps.tf-plan.outputs.exitcode }}
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_wrapper: false
      - run: terraform init
      - name: Terraform Plan
        id: tf-plan
        run: |
          export exitcode=0
          terraform plan -detailed-exitcode -no-color -out tfplan || export exitcode=$?
          echo "exitcode=$exitcode" >> $GITHUB_OUTPUT
          if [ $exitcode -eq 1 ]; then exit 1; else exit 0; fi

      # plan 結果を PR コメントに投稿
      - name: Push Terraform Output to PR
        if: github.ref != 'refs/heads/main'
        uses: actions/github-script@v7
        env:
          SUMMARY: "${{ steps.tf-plan-string.outputs.summary }}"
        with:
          github-token: ${{ secrets.GITHUB_TOKEN }}
          script: |
            const body = `${process.env.SUMMARY}`;
            github.rest.issues.createComment({
                issue_number: context.issue.number,
                owner: context.repo.owner,
                repo: context.repo.repo,
                body: body
            })

  terraform-apply:
    if: github.ref == 'refs/heads/main' && needs.terraform-plan.outputs.tfplanExitCode == 2
    runs-on: ubuntu-latest
    environment: production  # 承認が必要
    needs: [terraform-plan]
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init
      - uses: actions/download-artifact@v4
        with:
          name: tfplan
      - run: terraform apply -auto-approve tfplan
```

:::

### ⑦ レビューア👀がレビューする（GHAS + GitHub Copilot Code Review + 人間）

CI をパスした PR に対して、複数のレビューが重なります。

まず、[GHAS](https://docs.github.com/en/get-started/learning-about-github/about-github-advanced-security) が有効であれば、CI でアップロードされた Trivy の SARIF 結果が PR の **Security** タブにアラートとして表示されます。レビューア👀はコードを見る前に、セキュリティ上の問題がないかをここで確認できます。

次に、リポジトリの **Settings → GitHub Copilot → Code Review** を[有効化](https://docs.github.com/en/copilot/using-github-copilot/code-review/using-copilot-code-review)していれば、PR 作成時に GitHub Copilot が自動的にレビューを実施します。レビューでは `.github/copilot-instructions.md` に定義したルールが適用されます。

GitHub Copilot Code Review が付けるコメントの例を示します。

```
💡 Suggestion: `azurerm_mssql_server.main` のリソース名が命名規則に沿っていません。
   copilot-instructions.md で定義された `<種別>-<プロジェクト>-<環境>` パターンの
   使用を推奨します。

🔒 Security: Key Vault の `network_acls` で `default_action = "Allow"` が設定されて
   います。セキュリティベストプラクティスとして `"Deny"` への変更を検討してください。
```

GitHub Copilot Code Review は人間レビューアを置き換えるものではなく、補完するものです。レビューア👀は以下の観点で最終判断を行います。

- アーキテクチャの妥当性（モジュール分割は適切か？）
- ビジネス要件との整合性（Issue #1 の要件を満たしているか？）
- GitHub Copilot の指摘に対する最終判断（修正が必要か、無視してよいか？）

![レビューワークフロー](/images/appendix-ci-cd-review.drawio.png)

レビューア👀は GitHub Copilot の指摘のうちセキュリティ関連の指摘を修正すべきと判断し、PR を差し戻しました。

### ⑧ 差し戻しを Coding Agent が自動修正する

レビューア👀からの差し戻しを受けて、開発者👨‍💻は自分で直すのではなく、[GitHub Copilot Coding Agent](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/about-github-copilot-coding-agent) に修正を任せます。Coding Agent は GitHub.com 上のリモート環境で動作する自律型エージェントで、PR コメントで指示を与えるとコードを修正して新しいコミットをプッシュしてくれます。

| 比較項目 | GitHub Copilot Chat（VS Code） | Coding Agent（GitHub） |
|---------|-------------------------------|----------------------|
| 実行環境 | ローカル | リモート（GitHub サーバー） |
| 操作方法 | チャット入力 | PR コメント |
| 成果物 | ローカルファイル編集 | コミットを PR にプッシュ |
| 実行時間 | リアルタイム | 非同期（数分〜数十分） |
| カスタマイズ | ✅ VS Code 設定 | ✅ `.github/` 設定 |

開発者👨‍💻が PR コメントで修正を依頼します。

```
@copilot レビュー指摘を修正して。
```

Coding Agent がリポジトリをクローンし、`copilot-instructions.md` と `security-auditor` スキルを参照しながら修正を実施します。修正コミットが PR にプッシュされ、CI が再実行されます。

![Coding Agent による差し戻し修正フロー](/images/appendix-ci-cd-coding-agent.drawio.png)

レビューア👀が再レビューし、問題なしと判断。PR を承認し、main ブランチにマージしました。先ほどの Action 定義により環境へのデプロイ（`terraform apply`）がキックされると同時に、`Close #1` コメントにより PR/Issue が自動クローズされ一連の作業が完了します。

## 運用フェーズ

### ⑨ Drift Detection が構成ドリフトを検出する

マージから数週間後。誰かが Azure Portal から手動で NSG ルールを変更しました。毎晩実行される Drift Detection ワークフローがこの差分を検出し、Issue を自動作成します。

::: details Drift Detection ワークフロー構成例

```yaml
# .github/workflows/tf-drift.yml（抜粋）
name: Terraform Drift Detection

on:
  workflow_dispatch:
  schedule:
    - cron: '41 3 * * *'  # 毎日 03:41 UTC

permissions:
  id-token: write
  contents: read
  issues: write

jobs:
  terraform-plan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_wrapper: false
      - run: terraform init

      - name: Terraform Plan
        id: tf-plan
        run: |
          export exitcode=0
          terraform plan -detailed-exitcode -no-color -out tfplan || export exitcode=$?
          echo "exitcode=$exitcode" >> $GITHUB_OUTPUT
          if [ $exitcode -eq 1 ]; then exit 1; else exit 0; fi

      # ドリフト検出時に Issue を作成/更新
      - name: Create/Update Drift Issue
        if: steps.tf-plan.outputs.exitcode == 2
        uses: actions/github-script@v7
        with:
          script: |
            const title = 'Terraform Configuration Drift Detected';
            const issues = await github.rest.issues.listForRepo({
              owner: context.repo.owner, repo: context.repo.repo,
              state: 'open', creator: 'github-actions[bot]', title: title
            });
            if (issues.data.length > 0) {
              github.rest.issues.update({
                owner: context.repo.owner, repo: context.repo.repo,
                issue_number: issues.data[0].number, body: body
              });
            } else {
              github.rest.issues.create({
                owner: context.repo.owner, repo: context.repo.repo,
                title: title, body: body
              });
            }

      # ドリフト解消時に Issue を自動クローズ
      - name: Close Drift Issue
        if: steps.tf-plan.outputs.exitcode == 0
        uses: actions/github-script@v7
        with:
          script: |
            const title = 'Terraform Configuration Drift Detected';
            const issues = await github.rest.issues.listForRepo({
              owner: context.repo.owner, repo: context.repo.repo,
              state: 'open', creator: 'github-actions[bot]', title: title
            });
            if (issues.data.length > 0) {
              github.rest.issues.update({
                owner: context.repo.owner, repo: context.repo.repo,
                issue_number: issues.data[0].number, state: 'closed'
              });
            }
```

:::

Drift Detection は Issue を作成するだけですが、GitHub Copilot Coding Agent を組み合わせれば、検出から修正までを自動化できます。

Issue に Coding Agent をアサインすると、Coding Agent は `terraform plan` の出力を分析します。手動変更を Terraform コードに反映するか、不要な手動変更を元に戻す修正を行い、PR を自動作成します。

PR はレビューア👀が確認し、問題なければ承認してマージします。マージ後のワークフローで `terraform apply` が実行され、ドリフトが解消されます。

![Drift Detection → Coding Agent 自動修正フロー](/images/appendix-ci-cd-drift.drawio.png)

## 注意事項

このワークフローを本番運用する際に、特に注意すべきポイントを挙げます。

- **Coding Agent の出力は必ず人間がレビューする**: AI が生成・修正したコードをそのままマージしない。`terraform plan` の出力を確認し、`production` 環境には protection rule で承認を必須にする
- **`terraform plan` ファイルには機密情報が含まれうる**: plan ファイルをアーティファクトとして保存する場合は暗号化を検討する。Terraform 1.10+ の [Ephemeral Values](https://developer.hashicorp.com/terraform/language/values/ephemeral) も有効（[hashicorp/terraform#29535](https://github.com/hashicorp/terraform/issues/29535)）
- **GitHub Actions は SHA ピンニングで固定する**: タグ参照（`@v4`）はサプライチェーン攻撃のリスクがある。[pinact](https://github.com/suzuki-shunsuke/pinact) で一括変換し、Dependabot で更新を管理する（[GitHub Well-Architected](https://wellarchitected.github.com/library/application-security/recommendations/actions-security/)）
- **OIDC の `subject` フィルターは最小スコープにする**: `repo:org/repo:environment:production` のように環境単位で制限し、plan 用と apply 用で Service Principal を分離する（[OIDC in Azure - GitHub Docs](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-azure)）
- **Terraform CLI・プロバイダーのバージョンを固定する**: `terraform_version` を明示し、`.terraform.lock.hcl` をコミットして全環境で同一バージョンを使用する（[Provider Versioning - HashiCorp Developer](https://developer.hashicorp.com/terraform/tutorials/configuration-language/provider-versioning)）

## このシナリオで使ったツール・設定

| ツール / 設定 | 用途 |
|-------------|------|
| GitHub MCP Server | Agent Mode から GitHub API を直接操作（Issue / PR / ブランチ作成） |
| GitHub CLI (`gh`) | ターミナルから GitHub 操作 |
| Plan エージェント（`/plan`） | 実装計画の生成 |
| `/terraform-review` プロンプト | ローカルでのセルフレビュー |
| `security-auditor` スキル | セキュリティ監査 |
| GitHub Copilot Code Review | PR の自動レビュー |
| GitHub Copilot Coding Agent | PR コメントからの自動修正 |

## まとめ

このシナリオを通じて、Issue 起点の GitHub Flow に GitHub Copilot を組み合わせることで、Terraform プロジェクトの開発サイクル全体を効率化できることを確認しました。

ただし、Terraform コードはインフラに直接影響するため、AI エージェントの活用にあたっては以下の点に注意してください。

- Coding Agent が作成・修正したコードは、**必ず人間がレビューして承認**する
- Terraform コードは実インフラに影響するため、**`terraform plan` の出力を必ず確認**する
- ブランチ保護ルールで**レビュー必須**を設定し、自動マージを防止する
- `production` 環境に **protection rule** を設定し、apply 前の承認を必須にする

## 参考リンク

- [azure-samples/terraform-github-actions](https://github.com/Azure-Samples/terraform-github-actions): 本記事のベースとなるリファレンス実装
- [Deploy to Azure infrastructure with GitHub Actions - Microsoft Learn](https://learn.microsoft.com/en-us/devops/deliver/iac-github-actions): アーキテクチャ解説
- [Planning with agents in VS Code](https://code.visualstudio.com/docs/copilot/agents/planning): Plan エージェント
- [GitHub MCP Server セットアップガイド](https://docs.github.com/en/copilot/how-tos/provide-context/use-mcp/set-up-the-github-mcp-server?tool=vscode) / [リポジトリ](https://github.com/github/github-mcp-server)
- [GitHub Flow - GitHub Docs](https://docs.github.com/en/get-started/using-github/github-flow)
- [About GitHub Copilot coding agent - GitHub Docs](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/about-github-copilot-coding-agent)
- [GitHub Copilot Code Review - GitHub Docs](https://docs.github.com/en/copilot/using-github-copilot/code-review/using-copilot-code-review)
