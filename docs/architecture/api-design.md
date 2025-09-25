# API設計規約

## 概要
このドキュメントでは、APIの設計原則と規約について定義します。

## 基本原則
- RESTful設計に従う
- 一貫性のあるURL設計
- 適切なHTTPメソッドの使用
- わかりやすいレスポンス形式

## URL設計規約

### リソース命名
- 名詞を使用（動詞は避ける）
- 複数形を使用
- ケバブケースまたはスネークケースで統一

```
良い例:
GET /api/users
GET /api/users/123
POST /api/users
PUT /api/users/123
DELETE /api/users/123

悪い例:
GET /api/getUsers
POST /api/createUser
```

### バージョニング
```
/api/v1/users
/api/v2/users
```

## HTTPメソッド

| メソッド | 用途 | 例 |
|---------|------|-----|
| GET | リソース取得 | `GET /api/users` |
| POST | リソース作成 | `POST /api/users` |
| PUT | リソース全体更新 | `PUT /api/users/123` |
| PATCH | リソース部分更新 | `PATCH /api/users/123` |
| DELETE | リソース削除 | `DELETE /api/users/123` |

## レスポンス形式

### 成功レスポンス
```json
{
  "status": "success",
  "data": {
    // レスポンスデータ
  },
  "message": "操作が正常に完了しました"
}
```

### エラーレスポンス
```json
{
  "status": "error",
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "入力値が無効です",
    "details": {
      "field": "email",
      "message": "メールアドレスの形式が正しくありません"
    }
  }
}
```

## ステータスコード

| コード | 意味 | 使用場面 |
|--------|------|----------|
| 200 | OK | 正常取得・更新 |
| 201 | Created | リソース作成成功 |
| 204 | No Content | 削除成功 |
| 400 | Bad Request | 不正なリクエスト |
| 401 | Unauthorized | 認証エラー |
| 403 | Forbidden | 認可エラー |
| 404 | Not Found | リソースが存在しない |
| 422 | Unprocessable Entity | バリデーションエラー |
| 500 | Internal Server Error | サーバーエラー |

## 認証・認可
- Bearer Token認証
- JWTトークンの使用
- 適切な認可チェック

## ページネーション
```json
{
  "data": [...],
  "pagination": {
    "current_page": 1,
    "per_page": 20,
    "total_count": 100,
    "total_pages": 5
  }
}
```

## フィルタリング・ソート
```
GET /api/users?filter[name]=田中&sort=-created_at&limit=20&offset=0
```

---
最終更新: [日付]