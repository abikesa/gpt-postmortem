#!/usr/bin/env bash
set -e

echo "=== Deploying Vite → GitHub Pages ==="

npm run build

npx gh-pages \
  -d dist \
  -b gh-pages \
  -m "deploy: $(date -u '+%Y-%m-%d %H:%M:%S')"

echo "✓ Deployment complete"