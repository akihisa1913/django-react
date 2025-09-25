#!/usr/bin/env bash

# タスクブランチ作成スクリプト（新規）
set -e

JSON_MODE=false
ARGS=()
for arg in "$@"; do
    case "$arg" in
        --json) JSON_MODE=true ;;
        --help|-h) echo "Usage: $0 [--json] <task_id> <task_description>"; exit 0 ;;
        *) ARGS+=("$arg") ;;
    esac
done

if [ ${#ARGS[@]} -lt 2 ]; then
    echo "Usage: $0 [--json] <task_id> <task_description>" >&2
    echo "Example: $0 T001 'Create user model'" >&2
    exit 1
fi

TASK_ID="${ARGS[0]}"
TASK_DESCRIPTION="${ARGS[1]}"

# 共通関数の読み込み
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

eval $(get_feature_paths)
cd "$REPO_ROOT"

# 現在のフィーチャーブランチから情報を取得
if [ "$HAS_GIT" = true ]; then
    CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
    if [[ ! "$CURRENT_BRANCH" =~ ^feature/ ]]; then
        echo "ERROR: 現在のブランチがフィーチャーブランチではありません: $CURRENT_BRANCH" >&2
        echo "フィーチャーブランチに切り替えてから実行してください" >&2
        exit 1
    fi
    
    # フィーチャー番号を抽出
    FEATURE_NUM=$(echo "$CURRENT_BRANCH" | sed 's/^feature\/\([0-9]\{3\}\).*/\1/')
else
    # Git未使用の場合は環境変数から取得
    if [ -z "$SPECIFY_FEATURE" ]; then
        echo "ERROR: SPECIFY_FEATURE環境変数が設定されていません" >&2
        exit 1
    fi
    FEATURE_NUM=$(echo "$SPECIFY_FEATURE" | grep -o '^[0-9]\{3\}')
fi

# タスク番号の抽出（T001 -> 001）
TASK_NUM=$(echo "$TASK_ID" | sed 's/^T0*//')
TASK_NUM=$(printf "%03d" "$TASK_NUM")

# タスクブランチ名の生成
CLEAN_TASK_NAME=$(echo "$TASK_DESCRIPTION" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/-\+/-/g' | sed 's/^-//' | sed 's/-$//')
TASK_WORDS=$(echo "$CLEAN_TASK_NAME" | tr '-' '\n' | grep -v '^$' | head -3 | tr '\n' '-' | sed 's/-$//')
TASK_BRANCH="task/${FEATURE_NUM}-${TASK_NUM}-${TASK_WORDS}"

if [ "$HAS_GIT" = true ]; then
    git checkout -b "$TASK_BRANCH"
else
    >&2 echo "[specify] Warning: Git repository not detected; skipped branch creation for $TASK_BRANCH"
fi

# タスクの実行準備
export SPECIFY_TASK="$TASK_ID"
export SPECIFY_TASK_BRANCH="$TASK_BRANCH"

if $JSON_MODE; then
    printf '{"TASK_BRANCH":"%s","TASK_ID":"%s","FEATURE_NUM":"%s","TASK_NUM":"%s"}\n' "$TASK_BRANCH" "$TASK_ID" "$FEATURE_NUM" "$TASK_NUM"
else
    echo "TASK_BRANCH: $TASK_BRANCH"
    echo "TASK_ID: $TASK_ID"
    echo "FEATURE_NUM: $FEATURE_NUM"
    echo "TASK_NUM: $TASK_NUM"
    echo "Ready to execute task: $TASK_DESCRIPTION"
fi