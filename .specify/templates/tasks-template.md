# タスク: [FEATURE NAME]

**入力**: `/specs/[###-feature-name]/`からのデザイン文書
**前提条件**: plan.md（必須）、research.md、data-model.md、contracts/

## 実行フロー（メイン）
```
1. Load plan.md from feature directory
   → If not found: ERROR "No implementation plan found"
   → Extract: tech stack, libraries, structure
2. Load optional design documents:
   → data-model.md: Extract entities → model tasks
   → contracts/: Each file → contract test task
   → research.md: Extract decisions → setup tasks
3. Generate tasks by category:
   → Setup: project init, dependencies, linting
   → Tests: contract tests, integration tests
   → Core: models, services, CLI commands
   → Integration: DB, middleware, logging
   → Polish: unit tests, performance, docs
4. Apply task rules:
   → Different files = mark [P] for parallel
   → Same file = sequential (no [P])
   → Tests before implementation (TDD)
5. Number tasks sequentially (T001, T002...)
6. Generate dependency graph
7. Create parallel execution examples
8. Validate task completeness:
   → All contracts have tests?
   → All entities have models?
   → All endpoints implemented?
9. Return: SUCCESS (tasks ready for execution)
```

## 形式: `[ID] [P?] 説明`
- **[P]**: 並列実行可能（異なるファイル、依存関係なし）
- 説明に正確なファイルパスを含める

## パス規約
- **シングルプロジェクト**: リポジトリルートの`src/`、`tests/`
- **Webアプリ**: `backend/src/`、`frontend/src/`
- **モバイル**: `api/src/`、`ios/src/`または`android/src/`
- 以下に示すパスはシングルプロジェクトを想定 - plan.md構造に基づいて調整

## フェーズ3.1: セットアップ
- [ ] T001 実装計画に従ってプロジェクト構造を作成
- [ ] T002 [言語]プロジェクトを[フレームワーク]依存関係で初期化
- [ ] T003 [P] リントとフォーマットツールを設定

## フェーズ3.2: テストファースト（TDD） ⚠️ 3.3前に必須完了
**重要: これらのテストは何かの実装前に書かれ、失敗する必要がある**
- [ ] T004 [P] tests/contract/test_users_post.pyでPOST /api/usersのコントラクトテスト
- [ ] T005 [P] tests/contract/test_users_get.pyでGET /api/users/{id}のコントラクトテスト
- [ ] T006 [P] tests/integration/test_registration.pyでユーザー登録の統合テスト
- [ ] T007 [P] tests/integration/test_auth.pyで認証フローの統合テスト

## フェーズ3.3: コア実装（テストが失敗した後のみ）
- [ ] T008 [P] src/models/user.pyでUserモデル
- [ ] T009 [P] src/services/user_service.pyでUserService CRUD
- [ ] T010 [P] src/cli/user_commands.pyでCLI --create-user
- [ ] T011 POST /api/usersエンドポイント
- [ ] T012 GET /api/users/{id}エンドポイント
- [ ] T013 入力検証
- [ ] T014 エラー処理とログ出力

## フェーズ3.4: 統合
- [ ] T015 UserServiceをDBに接続
- [ ] T016 認証ミドルウェア
- [ ] T017 リクエスト/レスポンスログ出力
- [ ] T018 CORSとセキュリティヘッダー

## フェーズ3.5: 仕上げ
- [ ] T019 [P] tests/unit/test_validation.pyで検証の単体テスト
- [ ] T020 パフォーマンステスト（200ms未満）
- [ ] T021 [P] docs/api.mdを更新
- [ ] T022 重複を削除
- [ ] T023 manual-testing.mdを実行

## 依存関係
- 実装（T008-T014）前のテスト（T004-T007）
- T008がT009、T015をブロック
- T016がT018をブロック
- 仕上げ（T019-T023）前の実装

## 並列実行例
```
# T004-T007を一緒に起動：
Task: "tests/contract/test_users_post.pyでPOST /api/usersのコントラクトテスト"
Task: "tests/contract/test_users_get.pyでGET /api/users/{id}のコントラクトテスト"
Task: "tests/integration/test_registration.pyで登録の統合テスト"
Task: "tests/integration/test_auth.pyで認証の統合テスト"
```

## 注意事項
- [P]タスク = 異なるファイル、依存関係なし
- 実装前にテストが失敗することを確認
- 各タスク後にコミット
- 回避: 曖昧なタスク、同一ファイル競合

## タスク生成ルール
*main()実行中に適用*

1. **コントラクトから**：
   - 各コントラクトファイル → コントラクトテストタスク[P]
   - 各エンドポイント → 実装タスク
   
2. **データモデルから**：
   - 各エンティティ → モデル作成タスク[P]
   - 関係 → サービス層タスク
   
3. **ユーザーストーリーから**：
   - 各ストーリー → 統合テスト[P]
   - クイックスタートシナリオ → 検証タスク

4. **順序付け**：
   - セットアップ → テスト → モデル → サービス → エンドポイント → 仕上げ
   - 依存関係が並列実行をブロック

## 検証チェックリスト
*ゲート: 返却前にmain()によってチェック*

- [ ] すべてのコントラクトに対応するテストがある
- [ ] すべてのエンティティにモデルタスクがある
- [ ] すべてのテストが実装前に来る
- [ ] 並列タスクが真に独立している
- [ ] 各タスクが正確なファイルパスを指定している
- [ ] 他の[P]タスクと同じファイルを変更するタスクがない