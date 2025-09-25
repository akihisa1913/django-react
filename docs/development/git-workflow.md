# Git運用規約

## 概要
このドキュメントでは、Gitを使用した開発フローとブランチ運用規約について定義します。

## ブランチ戦略

### ブランチ構成
```
main (master)
├── develop
│   ├── feature/feature-name
│   ├── feature/another-feature
│   └── bugfix/bug-description
├── release/version-number
└── hotfix/critical-fix
```

### ブランチ説明

| ブランチ | 役割 | 作成元 | マージ先 |
|----------|------|--------|----------|
| `main` | 本番環境用 | - | - |
| `develop` | 開発統合用 | `main` | `main` |
| `feature/*` | 機能開発用 | `develop` | `develop` |
| `bugfix/*` | バグ修正用 | `develop` | `develop` |
| `release/*` | リリース準備用 | `develop` | `main`, `develop` |
| `hotfix/*` | 緊急修正用 | `main` | `main`, `develop` |

## ブランチ命名規約

### Feature ブランチ
```
feature/[issue-number-]feature-name
feature/123-user-authentication
feature/user-profile-page
```

### Bugfix ブランチ
```
bugfix/[issue-number-]bug-description
bugfix/456-login-error
bugfix/memory-leak-fix
```

### Release ブランチ
```
release/version-number
release/1.2.0
release/2.0.0-beta.1
```

### Hotfix ブランチ
```
hotfix/[issue-number-]fix-description
hotfix/789-security-patch
hotfix/critical-data-loss
```

## 開発フロー

### 機能開発フロー
1. `develop`ブランチから`feature`ブランチを作成
2. 機能開発
3. テスト実行・コードレビュー
4. `develop`ブランチにマージ

```bash
# 1. developブランチに移動
git checkout develop
git pull origin develop

# 2. featureブランチ作成
git checkout -b feature/user-authentication

# 3. 開発作業
# ... コーディング ...

# 4. コミット
git add .
git commit -m "feat(auth): ユーザー認証機能を追加"

# 5. プッシュ
git push origin feature/user-authentication

# 6. プルリクエスト作成
# GitHubでプルリクエストを作成
```

### リリースフロー
1. `develop`から`release`ブランチ作成
2. リリース準備（バージョン更新、最終テスト）
3. `main`と`develop`にマージ
4. タグ作成

```bash
# 1. releaseブランチ作成
git checkout develop
git checkout -b release/1.2.0

# 2. バージョン更新
# package.jsonやバージョンファイルを更新

# 3. コミット
git commit -m "chore(release): version 1.2.0"

# 4. mainにマージ
git checkout main
git merge release/1.2.0

# 5. タグ作成
git tag -a v1.2.0 -m "Release version 1.2.0"

# 6. developにマージ
git checkout develop
git merge release/1.2.0

# 7. ブランチ削除
git branch -d release/1.2.0
```

## コミットメッセージ規約

### 基本形式
```
<type>(<scope>): <subject>

<body>

<footer>
```

### タイプ一覧
- `feat`: 新機能
- `fix`: バグ修正
- `docs`: ドキュメント変更
- `style`: コードスタイル変更（機能に影響なし）
- `refactor`: リファクタリング
- `test`: テスト追加・修正
- `chore`: ビルド・補助ツール変更

### 例
```
feat(user): ユーザープロフィール編集機能を追加

ユーザーが自分のプロフィール情報を編集できる機能を実装
- 名前、メール、プロフィール画像の変更
- バリデーション機能
- 変更履歴の保存

Closes #123
```

## プルリクエスト規約

### PR作成時のチェックリスト
- [ ] コードレビューが完了している
- [ ] テストが通っている
- [ ] ドキュメントが更新されている
- [ ] 破壊的変更がある場合は明記されている

### PRテンプレート
```markdown
## 概要
この変更の概要を記述

## 変更内容
- 変更点1
- 変更点2

## テスト方法
テスト手順を記述

## 関連Issue
Closes #123
```

## マージ規約

### マージ方式
- **Feature → Develop**: Squash and merge
- **Release → Main**: Merge commit
- **Hotfix → Main**: Merge commit

### マージ後の作業
```bash
# ローカルブランチの整理
git branch -d feature/completed-feature
git remote prune origin
```

## 緊急時対応

### Hotfixフロー
```bash
# 1. mainからhotfixブランチ作成
git checkout main
git checkout -b hotfix/critical-security-fix

# 2. 修正作業
# ... 修正 ...

# 3. テスト・確認

# 4. mainにマージ
git checkout main
git merge hotfix/critical-security-fix

# 5. developにもマージ
git checkout develop
git merge hotfix/critical-security-fix

# 6. タグ作成（必要に応じて）
git tag -a v1.2.1 -m "Hotfix version 1.2.1"
```

---
最終更新: [日付]