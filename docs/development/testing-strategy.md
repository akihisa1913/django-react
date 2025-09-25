# テスト戦略

## 概要
このドキュメントでは、プロジェクトにおけるテスト戦略と実装方針について定義します。

## テストピラミッド
```
      E2E Tests
    ┌─────────────┐
   │   UI Tests   │
  ┌─────────────────┐
 │ Integration Tests│
┌───────────────────────┐
│    Unit Tests         │
└───────────────────────┘
```

## テストレベル

### ユニットテスト
- **目的**: 個別の関数・メソッドの動作確認
- **範囲**: 単一の関数・クラス
- **実行頻度**: 開発時・CI時
- **カバレッジ目標**: 80%以上

```javascript
// 例: ユニットテスト
describe('calculateTotal', () => {
  test('正常な計算結果を返すこと', () => {
    const items = [{ price: 100 }, { price: 200 }];
    const result = calculateTotal(items);
    expect(result).toBe(300);
  });

  test('空配列の場合は0を返すこと', () => {
    const result = calculateTotal([]);
    expect(result).toBe(0);
  });
});
```

### 統合テスト
- **目的**: モジュール間の連携確認
- **範囲**: 複数のコンポーネント・サービス
- **実行頻度**: CI時・リリース前

```javascript
// 例: API統合テスト
describe('User API', () => {
  test('ユーザー作成から取得まで', async () => {
    // ユーザー作成
    const createResponse = await api.post('/users', userData);
    expect(createResponse.status).toBe(201);

    // 作成したユーザーの取得
    const userId = createResponse.data.id;
    const getResponse = await api.get(`/users/${userId}`);
    expect(getResponse.data.email).toBe(userData.email);
  });
});
```

### E2Eテスト
- **目的**: ユーザーシナリオ全体の確認
- **範囲**: フロントエンドからバックエンドまで
- **実行頻度**: リリース前・重要機能変更時

```javascript
// 例: E2Eテスト
test('ユーザー登録フロー', async () => {
  await page.goto('/signup');

  // フォーム入力
  await page.fill('[data-testid="email"]', 'test@example.com');
  await page.fill('[data-testid="password"]', 'password123');

  // 登録ボタンクリック
  await page.click('[data-testid="submit"]');

  // 成功メッセージの確認
  await expect(page.locator('[data-testid="success-message"]')).toBeVisible();
});
```

## テストツール・フレームワーク

### JavaScript/TypeScript
- **ユニット・統合**: Jest, Vitest
- **E2E**: Playwright, Cypress
- **モック**: jest.mock(), MSW

### Python
- **ユニット・統合**: pytest
- **E2E**: Selenium, Playwright
- **モック**: unittest.mock, pytest-mock

### データベーステスト
- **テストDB**: 本番と同じDB種類
- **データセットアップ**: Fixtures, Factories
- **クリーンアップ**: テスト後のデータ削除

## テスト実装方針

### テストデータ管理
```javascript
// テストデータファクトリー
const userFactory = {
  build: (overrides = {}) => ({
    id: Math.random().toString(),
    email: 'test@example.com',
    name: 'Test User',
    ...overrides
  })
};

// 使用例
const user = userFactory.build({ email: 'specific@example.com' });
```

### モック・スタブ
```javascript
// 外部APIのモック
jest.mock('../services/external-api', () => ({
  fetchUserData: jest.fn().mockResolvedValue({
    id: '123',
    name: 'Mock User'
  })
}));

// データベースのモック
const mockDb = {
  users: {
    create: jest.fn(),
    findById: jest.fn()
  }
};
```

### テスト環境設定
```javascript
// setup.js
beforeEach(() => {
  // テストデータのセットアップ
  setupTestData();
});

afterEach(() => {
  // テストデータのクリーンアップ
  cleanupTestData();
});
```

## CI/CDでのテスト実行

### テスト実行順序
1. リンター・フォーマッター
2. ユニットテスト
3. 統合テスト
4. E2Eテスト（重要なシナリオのみ）

### GitHub Actions例
```yaml
name: Test
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: Setup Node.js
        uses: actions/setup-node@v2
        with:
          node-version: '18'

      - name: Install dependencies
        run: npm ci

      - name: Run unit tests
        run: npm run test:unit

      - name: Run integration tests
        run: npm run test:integration

      - name: Run E2E tests
        run: npm run test:e2e
```

## テストカバレッジ

### カバレッジ目標
- **ユニットテスト**: 80%以上
- **統合テスト**: 主要パス100%
- **E2Eテスト**: クリティカルパス100%

### カバレッジレポート
```json
{
  "scripts": {
    "test:coverage": "jest --coverage",
    "test:coverage:watch": "jest --coverage --watchAll"
  }
}
```

## パフォーマンステスト

### 負荷テスト
```javascript
// 例: APIパフォーマンステスト
test('API レスポンス時間', async () => {
  const startTime = Date.now();
  const response = await api.get('/users');
  const endTime = Date.now();

  expect(response.status).toBe(200);
  expect(endTime - startTime).toBeLessThan(1000); // 1秒以内
});
```

## セキュリティテスト

### 基本的なセキュリティチェック
- SQLインジェクション対策
- XSS対策
- CSRF対策
- 認証・認可のテスト

```javascript
test('SQLインジェクション対策', async () => {
  const maliciousInput = "'; DROP TABLE users; --";
  const response = await api.get(`/users?name=${maliciousInput}`);

  // エラーが適切に処理されることを確認
  expect(response.status).toBe(400);
});
```

## テスト実行コマンド

```bash
# 全テスト実行
npm run test

# ユニットテストのみ
npm run test:unit

# 統合テストのみ
npm run test:integration

# E2Eテストのみ
npm run test:e2e

# カバレッジ付きテスト
npm run test:coverage

# ウォッチモード
npm run test:watch
```

---
最終更新: [日付]