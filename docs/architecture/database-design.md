# データベース設計方針

## 概要
このドキュメントでは、データベース設計における方針と規約について定義します。

## 基本方針
- 正規化を適切に行う（通常は第3正規形まで）
- パフォーマンスを考慮した非正規化も検討
- 一貫性のある命名規約
- 適切なインデックス設計

## 命名規約

### テーブル名
- 小文字とアンダースコアを使用
- 複数形を使用
- 分かりやすい名前を付ける

```sql
-- 良い例
users
user_profiles
order_items

-- 悪い例
User
user_profile
orderitem
```

### カラム名
- 小文字とアンダースコアを使用
- 省略しすぎない
- 型を示すサフィックスは避ける

```sql
-- 良い例
user_id
email_address
created_at

-- 悪い例
uid
email_str
create_date
```

## データ型選択指針

### 文字列
- `VARCHAR(n)`: 可変長文字列
- `TEXT`: 長いテキスト
- `CHAR(n)`: 固定長文字列（固定長の場合のみ）

### 数値
- `INTEGER`: 整数
- `BIGINT`: 大きな整数
- `DECIMAL(p,s)`: 精密な小数
- `FLOAT`/`DOUBLE`: 浮動小数点（近似値）

### 日時
- `TIMESTAMP`: タイムスタンプ（推奨）
- `DATE`: 日付のみ
- `TIME`: 時刻のみ

## 共通カラム
すべてのテーブルに以下のカラムを含める：

```sql
CREATE TABLE example_table (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    -- その他のカラム
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

## インデックス設計

### 基本方針
- 主キーには自動的にインデックスが作成される
- 外部キーにはインデックスを作成
- WHERE句でよく使用されるカラムにインデックス作成
- 複合インデックスでは選択性の高いカラムを先頭に

### 例
```sql
-- 単一カラムインデックス
CREATE INDEX idx_users_email ON users(email);

-- 複合インデックス
CREATE INDEX idx_orders_user_status ON orders(user_id, status);
```

## 外部キー制約
- 参照整合性を保つため外部キー制約を設定
- 適切なON DELETE/ON UPDATEオプションを選択

```sql
ALTER TABLE orders
ADD CONSTRAINT fk_orders_user_id
FOREIGN KEY (user_id) REFERENCES users(id)
ON DELETE RESTRICT ON UPDATE CASCADE;
```

## パーティショニング
大量データの場合、以下を検討：
- 日付による範囲パーティショニング
- ハッシュパーティショニング
- リストパーティショニング

## バックアップ・復旧戦略
- 定期的な完全バックアップ
- トランザクションログバックアップ
- 復旧手順の文書化とテスト

## セキュリティ考慮事項
- 最小権限の原則
- 機密データの暗号化
- アクセスログの監視

---
最終更新: [日付]