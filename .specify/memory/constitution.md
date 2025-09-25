# [PROJECT_NAME] 憲章
<!-- 例: Spec憲章、TaskFlow憲章など -->

## コア原則

### [PRINCIPLE_1_NAME]
<!-- 例: I. ライブラリファースト -->
[PRINCIPLE_1_DESCRIPTION]
<!-- 例: すべての機能は独立したライブラリとして開始する；ライブラリは自己完結型で、独立してテスト可能、文書化される必要がある；明確な目的が必要 - 組織のためだけのライブラリは不可 -->

### [PRINCIPLE_2_NAME]
<!-- 例: II. CLIインターフェース -->
[PRINCIPLE_2_DESCRIPTION]
<!-- 例: すべてのライブラリはCLI経由で機能を公開する；テキスト入出力プロトコル: stdin/args → stdout、エラー → stderr；JSON + 人間が読める形式をサポート -->

### [PRINCIPLE_3_NAME]
<!-- 例: III. テストファースト（交渉不可） -->
[PRINCIPLE_3_DESCRIPTION]
<!-- 例: TDD必須：テスト記述 → ユーザー承認 → テスト失敗 → 実装；Red-Green-Refactorサイクルを厳格に実施 -->

### [PRINCIPLE_4_NAME]
<!-- 例: IV. 統合テスト -->
[PRINCIPLE_4_DESCRIPTION]
<!-- 例: 統合テストが必要な重点領域：新ライブラリ契約テスト、契約変更、サービス間通信、共有スキーマ -->

### [PRINCIPLE_5_NAME]
<!-- 例: V. 観測可能性、VI. バージョニング & 破壊的変更、VII. シンプルさ -->
[PRINCIPLE_5_DESCRIPTION]
<!-- 例: テキストI/Oでデバッグ可能性を確保；構造化ログが必要；または：MAJOR.MINOR.BUILD形式；または：シンプルに開始、YAGNI原則 -->

## [SECTION_2_NAME]
<!-- 例: 追加制約、セキュリティ要件、パフォーマンス基準など -->

[SECTION_2_CONTENT]
<!-- 例: 技術スタック要件、コンプライアンス基準、デプロイメントポリシーなど -->

## [SECTION_3_NAME]
<!-- 例: 開発ワークフロー、レビュープロセス、品質ゲートなど -->

[SECTION_3_CONTENT]
<!-- 例: コードレビュー要件、テストゲート、デプロイメント承認プロセスなど -->

## ガバナンス
<!-- 例: 憲章は他のすべての慣行に優先する；修正には文書化、承認、移行計画が必要 -->

[GOVERNANCE_RULES]
<!-- 例: すべてのPR/レビューはコンプライアンスを検証する必要がある；複雑さは正当化される必要がある；ランタイム開発ガイダンスには[GUIDANCE_FILE]を使用 -->

**バージョン**: [CONSTITUTION_VERSION] | **批准日**: [RATIFICATION_DATE] | **最終修正日**: [LAST_AMENDED_DATE]
<!-- 例: バージョン: 2.1.1 | 批准日: 2025-06-13 | 最終修正日: 2025-07-16 -->