---
description: プロジェクトの設計文書ディレクトリとテンプレートファイルを初期化する。
---

ユーザー入力はエージェントから直接または命令引数として提供される可能性があります - プロンプトを実行する前に（空でない場合）**必ず**考慮してください。

ユーザー入力:

$ARGUMENTS

このコマンドは、プロジェクト全体の設計文書を管理するための`docs/`ディレクトリ構造を作成し、基本的なテンプレートファイルを配置します。

実行手順:

1. プロジェクトルートに`docs/`ディレクトリ構造を作成する：
   ```
   docs/
   ├── architecture/
   ├── development/
   └── deployment/
   ```

2. 各ディレクトリに基本テンプレートファイルを作成する：

   **architecture/**
   - `tech-stack.md` - 技術スタック定義
   - `system-overview.md` - システム全体概要
   - `api-design.md` - API設計規約
   - `database-design.md` - データベース設計方針

   **development/**
   - `coding-standards.md` - コーディング規約
   - `git-workflow.md` - Git運用規約
   - `testing-strategy.md` - テスト戦略

   **deployment/**
   - `environments.md` - 環境構成
   - `ci-cd.md` - CI/CD設定

3. 各ファイルに基本的なテンプレート内容を記載する（プロジェクトに応じてカスタマイズ可能）

4. `.gitignore`に必要な除外設定があれば追加する

5. README.mdがあれば、docs/ディレクトリへの参照を追加する

このコマンドはプロジェクトの初期セットアップ時に一度だけ実行することを想定しています。

使用方法:
- `/init-docs` - 標準的なテンプレートで初期化
- `/init-docs web` - Webアプリケーション向けテンプレート
- `/init-docs mobile` - モバイルアプリ向けテンプレート
- `/init-docs api` - API専用プロジェクト向けテンプレート

注意事項:
- 既存のdocs/ディレクトリがある場合は、既存ファイルを上書きしない
- 作成後は各ファイルの内容をプロジェクトに合わせて更新する必要がある
- 特に`tech-stack.md`は全ての機能開発で参照されるため、正確に記載する