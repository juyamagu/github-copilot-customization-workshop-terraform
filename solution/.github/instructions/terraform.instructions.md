---
applyTo: "**/*.tf"
---

# Terraform コーディングルール

- `count` と `for_each` の使い分け:
  - リソースの ON/OFF には `count` を使用する
  - 複数の類似リソース生成には `for_each` を使用する
- 変数には必ず `validation` ブロックを追加し、不正な値を早期に検出する
- `locals` ブロックで中間値（リソース名の組み立て等）を管理する
- `lifecycle` ブロックの活用:
  - 本番環境リソースには `prevent_destroy = true` を検討する
  - タグ変更を無視する場合は `ignore_changes` を使用する
- `depends_on` は暗黙の依存関係で解決できない場合のみ使用する
- データソース(`data`)を活用し、既存リソースの参照にはハードコーディングしない
- `terraform fmt` に準拠したフォーマットを維持する
