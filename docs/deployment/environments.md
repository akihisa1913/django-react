# 環境構成

## 概要
このドキュメントでは、開発・ステージング・本番環境の構成と設定について定義します。

## 環境一覧

### 開発環境 (Development)
- **目的**: 開発者のローカル開発
- **URL**: `http://localhost:3000`
- **データベース**: ローカルDB or Docker
- **ログレベル**: DEBUG
- **外部サービス**: モック・サンドボックス

### ステージング環境 (Staging)
- **目的**: 本番環境での動作確認・テスト
- **URL**: `https://staging.example.com`
- **データベース**: 本番同等構成
- **ログレベル**: INFO
- **外部サービス**: テスト環境

### 本番環境 (Production)
- **目的**: 実際のサービス提供
- **URL**: `https://example.com`
- **データベース**: 冗長化構成
- **ログレベル**: WARN/ERROR
- **外部サービス**: 本番環境

## 環境変数管理

### 共通環境変数
```bash
# アプリケーション設定
NODE_ENV=development|staging|production
PORT=3000
APP_NAME=my-application

# データベース
DATABASE_URL=postgresql://user:pass@host:port/db
DATABASE_POOL_SIZE=10

# Redis
REDIS_URL=redis://localhost:6379

# ログ設定
LOG_LEVEL=debug|info|warn|error
LOG_FORMAT=json|text
```

### 開発環境
```bash
# .env.development
NODE_ENV=development
DATABASE_URL=postgresql://localhost:5432/myapp_dev
REDIS_URL=redis://localhost:6379
LOG_LEVEL=debug
API_BASE_URL=http://localhost:3001
ENABLE_MOCK=true
```

### ステージング環境
```bash
# .env.staging
NODE_ENV=staging
DATABASE_URL=postgresql://staging-db:5432/myapp_staging
REDIS_URL=redis://staging-redis:6379
LOG_LEVEL=info
API_BASE_URL=https://api-staging.example.com
ENABLE_MOCK=false
```

### 本番環境
```bash
# .env.production
NODE_ENV=production
DATABASE_URL=postgresql://prod-db:5432/myapp_prod
REDIS_URL=redis://prod-redis:6379
LOG_LEVEL=warn
API_BASE_URL=https://api.example.com
ENABLE_MOCK=false
```

## インフラ構成

### 開発環境
```yaml
# docker-compose.yml
version: '3.8'
services:
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
    depends_on:
      - db
      - redis

  db:
    image: postgres:15
    environment:
      POSTGRES_DB: myapp_dev
      POSTGRES_USER: dev_user
      POSTGRES_PASSWORD: dev_pass
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7
    ports:
      - "6379:6379"

volumes:
  postgres_data:
```

### ステージング・本番環境
```yaml
# Kubernetes設定例
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp-deployment
spec:
  replicas: 3
  selector:
    matchLabels:
      app: myapp
  template:
    metadata:
      labels:
        app: myapp
    spec:
      containers:
      - name: myapp
        image: myapp:latest
        ports:
        - containerPort: 3000
        env:
        - name: NODE_ENV
          value: "production"
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: app-secrets
              key: database-url
```

## データベース構成

### 開発環境
- **種類**: PostgreSQL（Docker）
- **バックアップ**: なし
- **レプリケーション**: なし

### ステージング環境
- **種類**: PostgreSQL（RDS等）
- **バックアップ**: 日次
- **レプリケーション**: リードレプリカ

### 本番環境
- **種類**: PostgreSQL（RDS等）
- **バックアップ**: 時間ごと + 日次
- **レプリケーション**: Multi-AZ + リードレプリカ
- **監視**: CloudWatch, DataDog等

## セキュリティ設定

### 開発環境
- HTTPS: 不要
- 認証: 簡易設定
- ファイアウォール: なし

### ステージング環境
- HTTPS: 必須
- 認証: 本番同等
- ファイアウォール: 必要最小限

### 本番環境
- HTTPS: 必須（証明書管理）
- 認証: 多要素認証
- ファイアウォール: 厳格な設定
- WAF: 有効
- 脆弱性スキャン: 定期実行

## 監視・ログ

### 監視項目
```yaml
# アプリケーション監視
metrics:
  - cpu_usage
  - memory_usage
  - response_time
  - error_rate
  - throughput

# インフラ監視
infrastructure:
  - disk_usage
  - network_io
  - database_connections
  - cache_hit_rate
```

### ログ設定
```javascript
// 環境別ログ設定
const logConfig = {
  development: {
    level: 'debug',
    format: 'text',
    output: 'console'
  },
  staging: {
    level: 'info',
    format: 'json',
    output: 'file'
  },
  production: {
    level: 'warn',
    format: 'json',
    output: 'centralized-logging'
  }
};
```

## 環境切り替え手順

### 開発環境セットアップ
```bash
# 1. リポジトリクローン
git clone <repository-url>
cd project

# 2. 依存関係インストール
npm install

# 3. 環境変数設定
cp .env.example .env.development

# 4. データベースセットアップ
docker-compose up -d db redis

# 5. マイグレーション実行
npm run migrate

# 6. アプリケーション起動
npm run dev
```

### ステージング環境デプロイ
```bash
# 1. ビルド
npm run build

# 2. テスト実行
npm run test

# 3. デプロイ
npm run deploy:staging
```

### 本番環境デプロイ
```bash
# 1. タグ作成
git tag v1.0.0

# 2. CI/CDパイプライン実行
# GitHub Actions等で自動実行

# 3. 確認
npm run healthcheck:production
```

## 環境固有の注意事項

### 開発環境
- ホットリロード有効
- デバッグモード有効
- テストデータの利用

### ステージング環境
- 本番同等データでテスト
- パフォーマンステスト実行
- セキュリティテスト実行

### 本番環境
- ゼロダウンタイムデプロイ
- ロールバック手順の確認
- 監視アラートの設定

---
最終更新: [日付]