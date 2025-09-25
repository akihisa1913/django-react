# コーディング規約

## 概要
このドキュメントでは、プロジェクト全体で統一すべきコーディング規約について定義します。

## 基本原則
- 読みやすさを重視
- 一貫性のあるスタイル
- 適切なコメント
- DRY原則（Don't Repeat Yourself）
- SOLID原則の適用

## 命名規約

### 変数・関数名
- **JavaScript/TypeScript**: camelCase
- **Python**: snake_case
- **SQL**: snake_case

```javascript
// 良い例
const userName = 'John';
function calculateTotalPrice() { }

// 悪い例
const user_name = 'John';
function CalculateTotalPrice() { }
```

### 定数
- **JavaScript/TypeScript**: UPPER_SNAKE_CASE
- **Python**: UPPER_SNAKE_CASE

```javascript
const MAX_RETRY_COUNT = 3;
const API_BASE_URL = 'https://api.example.com';
```

### クラス名
- **全言語**: PascalCase

```javascript
class UserService { }
class DatabaseConnection { }
```

## インデント・フォーマット
- **インデント**: スペース2文字（タブは使用しない）
- **行末**: セミコロンを付ける（JavaScript/TypeScript）
- **最大行長**: 80-100文字

## コメント規約

### 関数・メソッドコメント
```javascript
/**
 * ユーザー情報を取得する
 * @param {number} userId - ユーザーID
 * @returns {Promise<User>} ユーザー情報
 * @throws {Error} ユーザーが存在しない場合
 */
async function getUser(userId) {
  // 実装
}
```

### インラインコメント
```javascript
// 複雑な処理の場合のみ説明コメントを追加
const result = complexCalculation(); // 複雑な計算処理
```

## エラーハンドリング

### 適切なエラー処理
```javascript
try {
  const result = await apiCall();
  return result;
} catch (error) {
  logger.error('API呼び出しエラー:', error);
  throw new CustomError('API処理に失敗しました', error);
}
```

### バリデーション
```javascript
function processUser(user) {
  if (!user || !user.id) {
    throw new ValidationError('ユーザーIDが必要です');
  }
  // 処理続行
}
```

## ファイル・ディレクトリ構成

### ファイル命名
- **JavaScript/TypeScript**: kebab-case または camelCase
- **CSS**: kebab-case
- **その他**: kebab-case

```
src/
├── components/
│   ├── user-profile.js
│   └── user-list.js
├── services/
│   └── user-service.js
└── utils/
    └── date-formatter.js
```

## import/require文
```javascript
// 外部ライブラリを先に
import React from 'react';
import axios from 'axios';

// 内部モジュールを後に
import UserService from './services/user-service';
import { formatDate } from './utils/date-formatter';
```

## Git関連

### コミットメッセージ
```
type(scope): subject

body

footer
```

例:
```
feat(user): ユーザー登録機能を追加

新規ユーザーの登録フォームとバリデーション機能を実装
- メールアドレスの重複チェック
- パスワード強度チェック

Closes #123
```

## ツール設定

### ESLint設定例
```json
{
  "extends": ["eslint:recommended"],
  "rules": {
    "indent": ["error", 2],
    "quotes": ["error", "single"],
    "semi": ["error", "always"]
  }
}
```

### Prettier設定例
```json
{
  "printWidth": 80,
  "tabWidth": 2,
  "useTabs": false,
  "semi": true,
  "singleQuote": true
}
```

## パフォーマンス考慮事項
- 不要な再レンダリングを避ける
- 適切なキャッシュ戦略
- メモリリークの防止
- 効率的なアルゴリズムの選択

---
最終更新: [日付]