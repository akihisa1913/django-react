# CI/CD設定

## 概要
このドキュメントでは、継続的インテグレーション・継続的デプロイメント（CI/CD）の設定と運用について定義します。

## CI/CDパイプライン概要

```
コミット → CI → テスト → ビルド → デプロイ → 監視
```

## ブランチ別CI/CD戦略

### プルリクエスト
- **トリガー**: PRの作成・更新
- **実行内容**:
  - リンター・フォーマッターチェック
  - ユニットテスト
  - 統合テスト
  - セキュリティスキャン
  - カバレッジレポート

### developブランチ
- **トリガー**: developへのマージ
- **実行内容**:
  - 全テスト実行
  - ビルド確認
  - ステージング環境へのデプロイ

### mainブランチ
- **トリガー**: mainへのマージ
- **実行内容**:
  - 全テスト実行
  - 本番ビルド
  - 本番環境へのデプロイ

## GitHub Actionsワークフロー

### CI ワークフロー
```yaml
# .github/workflows/ci.yml
name: CI

on:
  pull_request:
    branches: [main, develop]
  push:
    branches: [main, develop]

jobs:
  test:
    runs-on: ubuntu-latest

    services:
      postgres:
        image: postgres:15
        env:
          POSTGRES_PASSWORD: postgres
          POSTGRES_DB: test
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5

    steps:
      - name: Checkout code
        uses: actions/checkout@v3

      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: Run linter
        run: npm run lint

      - name: Run type check
        run: npm run type-check

      - name: Run unit tests
        run: npm run test:unit
        env:
          DATABASE_URL: postgresql://postgres:postgres@localhost:5432/test

      - name: Run integration tests
        run: npm run test:integration
        env:
          DATABASE_URL: postgresql://postgres:postgres@localhost:5432/test

      - name: Upload coverage reports
        uses: codecov/codecov-action@v3
        with:
          file: ./coverage/lcov.info

  security:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v3

      - name: Run security audit
        run: npm audit

      - name: Run dependency check
        uses: snyk/actions/node@master
        env:
          SNYK_TOKEN: ${{ secrets.SNYK_TOKEN }}
```

### デプロイワークフロー
```yaml
# .github/workflows/deploy.yml
name: Deploy

on:
  push:
    branches: [main]
  workflow_dispatch:
    inputs:
      environment:
        description: 'Deployment environment'
        required: true
        default: 'staging'
        type: choice
        options:
          - staging
          - production

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: ${{ github.event.inputs.environment || 'production' }}

    steps:
      - name: Checkout code
        uses: actions/checkout@v3

      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: Build application
        run: npm run build
        env:
          NODE_ENV: production

      - name: Run E2E tests
        run: npm run test:e2e

      - name: Build Docker image
        run: |
          docker build -t myapp:${{ github.sha }} .
          docker tag myapp:${{ github.sha }} myapp:latest

      - name: Deploy to staging
        if: github.ref == 'refs/heads/develop'
        run: |
          echo "Deploying to staging..."
          # デプロイスクリプト実行

      - name: Deploy to production
        if: github.ref == 'refs/heads/main'
        run: |
          echo "Deploying to production..."
          # デプロイスクリプト実行

      - name: Health check
        run: |
          curl -f ${{ secrets.HEALTH_CHECK_URL }} || exit 1

      - name: Notify Slack
        if: always()
        uses: 8398a7/action-slack@v3
        with:
          status: ${{ job.status }}
          webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```

## Docker設定

### Dockerfile
```dockerfile
# Dockerfile
FROM node:18-alpine AS builder

WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

FROM node:18-alpine AS runner

WORKDIR /app

# セキュリティ設定
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

COPY --from=builder /app/node_modules ./node_modules
COPY . .

USER nextjs

EXPOSE 3000

ENV PORT 3000

CMD ["npm", "start"]
```

### Docker Compose（開発用）
```yaml
# docker-compose.yml
version: '3.8'

services:
  app:
    build:
      context: .
      dockerfile: Dockerfile
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
      - DATABASE_URL=postgresql://postgres:password@db:5432/myapp
    depends_on:
      - db
      - redis
    volumes:
      - .:/app
      - /app/node_modules

  db:
    image: postgres:15
    environment:
      POSTGRES_DB: myapp
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  redis:
    image: redis:7
    ports:
      - "6379:6379"

volumes:
  postgres_data:
```

## デプロイ戦略

### ブルーグリーンデプロイ
```bash
#!/bin/bash
# deploy-blue-green.sh

ENVIRONMENT=${1:-production}
NEW_VERSION=${2:-latest}

echo "Starting blue-green deployment..."

# 新バージョンをグリーン環境にデプロイ
kubectl set image deployment/myapp-green myapp=myapp:${NEW_VERSION}

# ヘルスチェック
kubectl rollout status deployment/myapp-green

# トラフィックを切り替え
kubectl patch service myapp-service -p '{"spec":{"selector":{"version":"green"}}}'

echo "Deployment completed successfully"
```

### カナリアデプロイ
```yaml
# canary-deployment.yaml
apiVersion: argoproj.io/v1alpha1
kind: Rollout
metadata:
  name: myapp-rollout
spec:
  replicas: 5
  strategy:
    canary:
      steps:
      - setWeight: 20
      - pause: {}
      - setWeight: 40
      - pause: {duration: 10}
      - setWeight: 60
      - pause: {duration: 10}
      - setWeight: 80
      - pause: {duration: 10}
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
```

## データベースマイグレーション

### マイグレーション戦略
```bash
#!/bin/bash
# migrate.sh

echo "Running database migrations..."

# バックアップ作成
pg_dump $DATABASE_URL > backup_$(date +%Y%m%d_%H%M%S).sql

# マイグレーション実行
npm run migrate

# ヘルスチェック
npm run healthcheck

if [ $? -eq 0 ]; then
  echo "Migration completed successfully"
else
  echo "Migration failed, rolling back..."
  # ロールバック処理
  npm run migrate:rollback
  exit 1
fi
```

### CI/CDでのマイグレーション
```yaml
# マイグレーションジョブ
migration:
  runs-on: ubuntu-latest
  steps:
    - name: Run migrations
      run: |
        kubectl create job migration-$(date +%s) \
          --from=cronjob/migration-job
        kubectl wait --for=condition=complete job/migration-$(date +%s)
```

## 監視・アラート設定

### ヘルスチェック
```javascript
// health-check.js
app.get('/health', async (req, res) => {
  try {
    // データベース接続確認
    await db.query('SELECT 1');

    // Redis接続確認
    await redis.ping();

    res.status(200).json({
      status: 'healthy',
      timestamp: new Date().toISOString(),
      version: process.env.APP_VERSION
    });
  } catch (error) {
    res.status(503).json({
      status: 'unhealthy',
      error: error.message
    });
  }
});
```

### アラート設定
```yaml
# alerts.yaml
groups:
  - name: application
    rules:
      - alert: HighErrorRate
        expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.1
        for: 5m
        annotations:
          summary: "High error rate detected"

      - alert: DeploymentFailed
        expr: kube_deployment_status_replicas_unavailable > 0
        for: 2m
        annotations:
          summary: "Deployment has unavailable replicas"
```

## ロールバック手順

### 自動ロールバック
```bash
#!/bin/bash
# rollback.sh

PREVIOUS_VERSION=$(kubectl rollout history deployment/myapp --revision=2 -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}')

echo "Rolling back to version: $PREVIOUS_VERSION"

kubectl rollout undo deployment/myapp
kubectl rollout status deployment/myapp

# ヘルスチェック
if ! curl -f $HEALTH_CHECK_URL; then
  echo "Rollback failed, manual intervention required"
  exit 1
fi

echo "Rollback completed successfully"
```

## 環境変数・シークレット管理

### GitHub Secrets
```bash
# 設定必要なシークレット
DOCKER_REGISTRY_URL
DOCKER_USERNAME
DOCKER_PASSWORD
KUBECONFIG_DATA
DATABASE_URL
REDIS_URL
SLACK_WEBHOOK
SNYK_TOKEN
```

### Kubernetes Secrets
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: app-secrets
type: Opaque
data:
  database-url: <base64-encoded-url>
  redis-url: <base64-encoded-url>
  jwt-secret: <base64-encoded-secret>
```

---
最終更新: [日付]