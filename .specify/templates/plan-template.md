
# 実装計画: [FEATURE]

**ブランチ**: `[###-feature-name]` | **日付**: [DATE] | **仕様**: [link]
**入力**: `/specs/[###-feature-name]/spec.md`からの機能仕様

## 実行フロー (/planコマンドスコープ)
```
1. Load feature spec from Input path
   → If not found: ERROR "No feature spec at {path}"
2. Fill Technical Context (scan for NEEDS CLARIFICATION)
   → Detect Project Type from context (web=frontend+backend, mobile=app+api)
   → Set Structure Decision based on project type
3. Fill the Constitution Check section based on the content of the constitution document.
4. Evaluate Constitution Check section below
   → If violations exist: Document in Complexity Tracking
   → If no justification possible: ERROR "Simplify approach first"
   → Update Progress Tracking: Initial Constitution Check
5. Execute Phase 0 → research.md
   → If NEEDS CLARIFICATION remain: ERROR "Resolve unknowns"
6. Execute Phase 1 → contracts, data-model.md, quickstart.md, agent-specific template file (e.g., `CLAUDE.md` for Claude Code, `.github/copilot-instructions.md` for GitHub Copilot, `GEMINI.md` for Gemini CLI, `QWEN.md` for Qwen Code or `AGENTS.md` for opencode).
7. Re-evaluate Constitution Check section
   → If new violations: Refactor design, return to Phase 1
   → Update Progress Tracking: Post-Design Constitution Check
8. Plan Phase 2 → Describe task generation approach (DO NOT create tasks.md)
9. STOP - Ready for /tasks command
```

**重要**: /planコマンドはステップ7で停止します。フェーズ2-4は他のコマンドによって実行されます：
- フェーズ2: /tasksコマンドがtasks.mdを作成
- フェーズ3-4: 実装実行（手動またはツール経由）

## 概要
[機能仕様から抽出: 主要要件 + 調査からの技術アプローチ]

## 技術コンテキスト
**ベース設計書**: `docs/architecture/tech-stack.md`を参照（システム全体の技術選択）

### この機能固有の技術要件
**機能タイプ**: [web-ui/api/batch/mobile-screen など、機能の種別]
**特別な依存関係**: [標準スタック以外に必要な特別なライブラリ、または「標準スタックのみ」]
**パフォーマンス要件**: [この機能固有の性能要件、または「標準要件に準拠」]
**セキュリティ要件**: [追加のセキュリティ考慮事項、または「標準セキュリティのみ」]
**外部統合**: [必要な外部API/サービス統合、または「なし」]

### 標準からの逸脱（ある場合のみ記載）
**言語/フレームワーク**: [標準と異なる場合のみ記載 + 理由]
**データストレージ**: [標準と異なる場合のみ記載 + 理由]  
**デプロイメント**: [標準と異なる場合のみ記載 + 理由]

## 憲章チェック
*ゲート: フェーズ0調査前に通過必要。フェーズ1デザイン後に再チェック。*

[憲章ファイルに基づいて決定されるゲート]

## プロジェクト構造

### 文書（この機能）
```
specs/[###-feature]/
├── plan.md              # This file (/plan command output)
├── research.md          # Phase 0 output (/plan command)
├── data-model.md        # Phase 1 output (/plan command)
├── quickstart.md        # Phase 1 output (/plan command)
├── contracts/           # Phase 1 output (/plan command)
└── tasks.md             # Phase 2 output (/tasks command - NOT created by /plan)
```

### ソースコード（リポジトリルート）
```
# Option 1: Single project (DEFAULT)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# Option 2: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# Option 3: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure]
```

**構造決定**: [技術コンテキストがweb/モバイルアプリを示す場合を除き、デフォルトはオプション1]

## フェーズ0: 概要 & 調査
1. **上記の技術コンテキストから未知を抽出**：
   - 各NEEDS CLARIFICATION → 調査タスク
   - 各依存関係 → ベストプラクティスタスク
   - 各統合 → パターンタスク

2. **調査エージェントを生成し送信**：
   ```
   For each unknown in Technical Context:
     Task: "Research {unknown} for {feature context}"
   For each technology choice:
     Task: "Find best practices for {tech} in {domain}"
   ```

3. **発見を統合**し、`research.md`で以下の形式を使用：
   - 決定: [選択されたもの]
   - 根拠: [選択した理由]
   - 検討した代替案: [他に評価したもの]

**出力**: すべてのNEEDS CLARIFICATIONが解決されたresearch.md

## フェーズ1: デザイン & コントラクト
*前提条件: research.md完了*

1. **機能仕様からエンティティを抽出** → `data-model.md`：
   - エンティティ名、フィールド、関係
   - 要件からの検証ルール
   - 該当する場合の状態遷移

2. **機能要件からAPIコントラクトを生成**：
   - 各ユーザーアクション → エンドポイント
   - 標準REST/GraphQLパターンを使用
   - OpenAPI/GraphQLスキーマを`/contracts/`に出力

3. **コントラクトからコントラクトテストを生成**：
   - エンドポイントごとに1つのテストファイル
   - リクエスト/レスポンススキーマをアサート
   - テストは失敗する必要がある（まだ実装なし）

4. **ユーザーストーリーからテストシナリオを抽出**：
   - 各ストーリー → 統合テストシナリオ
   - クイックスタートテスト = ストーリー検証ステップ

5. **エージェントファイルを漸進的に更新** (O(1)操作)：
   - `.specify/scripts/bash/update-agent-context.sh claude`を実行
     **重要**: 上記の通り正確に実行。引数を追加または削除しない。
   - 存在する場合: 現在の計画からの新しい技術のみ追加
   - マーカー間の手動追加を保持
   - 最近の変更を更新（最後の3つを保持）
   - トークン効率のため150行未満に保つ
   - リポジトリルートに出力

**出力**: data-model.md, /contracts/*, 失敗テスト, quickstart.md, エージェント固有ファイル

## フェーズ2: タスク計画アプローチ
*このセクションは/tasksコマンドが行うことを説明 - /plan中は実行しない*

**タスク生成戦略**：
- ベースとして`.specify/templates/tasks-template.md`を読み込み
- フェーズ1デザイン文書（コントラクト、データモデル、クイックスタート）からタスクを生成
- 各コントラクト → コントラクトテストタスク[P]
- 各エンティティ → モデル作成タスク[P]
- 各ユーザーストーリー → 統合テストタスク
- テストを成功させるための実装タスク

**順序戦略**：
- TDD順序: 実装前のテスト
- 依存関係順序: UIの前のサービスの前のモデル
- 並列実行のために[P]でマーク（独立ファイル）

**予想出力**: tasks.mdに25-30の番号付き、順序付きタスク

**重要**: このフェーズは/tasksコマンドによって実行され、/planではない

## フェーズ3+: 将来の実装
*これらのフェーズは/planコマンドの範囲を超えている*

**フェーズ3**: タスク実行（/tasksコマンドがtasks.mdを作成）
**フェーズ4**: 実装（憲章原則に従ってtasks.mdを実行）
**フェーズ5**: 検証（テスト実行、quickstart.md実行、パフォーマンス検証）

## 複雑さ追跡
*憲章チェックに正当化すべき違反がある場合のみ記入*

| 違反 | 必要な理由 | シンプルな代替案を拒否した理由 |
|-----------|------------|-------------------------------------|
| [例: 4番目のプロジェクト] | [現在のニーズ] | [3プロジェクトで不十分な理由] |
| [例: Repositoryパターン] | [特定の問題] | [直接DBアクセスが不十分な理由] |


## 進捗追跡
*このチェックリストは実行フロー中に更新される*

**フェーズステータス**：
- [ ] フェーズ0: 調査完了（/planコマンド）
- [ ] フェーズ1: デザイン完了（/planコマンド）
- [ ] フェーズ2: タスク計画完了（/planコマンド - アプローチ記述のみ）
- [ ] フェーズ3: タスク生成（/tasksコマンド）
- [ ] フェーズ4: 実装完了
- [ ] フェーズ5: 検証合格

**ゲートステータス**：
- [ ] 初期憲章チェック: 合格
- [ ] デザイン後憲章チェック: 合格
- [ ] すべてのNEEDS CLARIFICATION解決
- [ ] 複雑さ逸脱文書化

---
*憲章v2.1.1に基づく - `/memory/constitution.md`を参照*
