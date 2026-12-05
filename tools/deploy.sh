#!/usr/bin/env bash
set -euo pipefail

SERVER_HOST="${1:-}"
SERVER_USER="${SERVER_USER:-}"
TARGET_DIR="${TARGET_DIR:-/opt/big-e-inventory}"
COMMIT_MESSAGE="${2:-}"

if [[ -z "$SERVER_HOST" ]]; then
  for cand in "familybrain-lan" "familybrain" "192.168.1.10" "100.64.115.12" "familybrain.tail847443.ts.net"; do
    target="${SERVER_USER:+${SERVER_USER}@}${cand}"
    if ssh -o BatchMode=yes -o ConnectTimeout=2 "$target" "echo ok" >/dev/null 2>&1; then
      SERVER_HOST="$cand"
      break
    fi
  done
  SERVER_HOST="${SERVER_HOST:-familybrain}"
fi

SSH_TARGET="${SERVER_USER:+${SERVER_USER}@}${SERVER_HOST}"

if [[ -n "$(git status --porcelain)" ]]; then
  COMMIT_MESSAGE="${COMMIT_MESSAGE:-deploy: auto-sync updates ($(date '+%Y-%m-%d %H:%M:%S'))}"
  git add -A
  git commit -m "$COMMIT_MESSAGE"
fi

git push origin main
ssh -o BatchMode=yes -o ConnectTimeout=5 "$SSH_TARGET" "cd ${TARGET_DIR} && git fetch origin main --quiet && git reset --hard origin/main && sudo systemctl restart big-e-inventory.service"
echo "Deployed big-e-inventory to ${SSH_TARGET}."
