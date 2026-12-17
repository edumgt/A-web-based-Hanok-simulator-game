#!/usr/bin/env bash
set -euo pipefail

# Pure Static Deployment Script for AWS S3
# Usage:
#   ./scripts/deploy-s3.sh <s3-bucket-or-prefix>
#   S3_BUCKET=my-hanok-bucket npm run deploy:s3
#   S3_BUCKET=my-hanok-bucket S3_PREFIX=hanok-studio npm run deploy:s3

TARGET="${1:-${S3_BUCKET:-}}"
if [[ -z "${TARGET}" ]]; then
  echo "Usage: $0 <bucket-name | s3://bucket-name[/prefix]>"
  echo "   or: S3_BUCKET=my-bucket [S3_PREFIX=subdir] npm run deploy:s3"
  exit 1
fi

if ! command -v aws >/dev/null 2>&1; then
  echo "Error: AWS CLI ('aws') is not installed. Run 'npm run build:s3' and upload 'dist/' manually via the AWS S3 Console."
  exit 1
fi

# Normalize to s3://bucket[/prefix]
TARGET="${TARGET#s3://}"
TARGET="${TARGET%/}"
if [[ -n "${S3_PREFIX:-}" ]]; then
  PREFIX="${S3_PREFIX#/}"
  PREFIX="${PREFIX%/}"
  S3_URI="s3://${TARGET}/${PREFIX}"
else
  S3_URI="s3://${TARGET}"
fi

echo "==> Building static bundle for AWS S3 (relative base './')..."
npm run build:s3

echo "==> Syncing hashed static assets to ${S3_URI}/assets/ (immutable 1-year cache)..."
aws s3 sync dist/assets "${S3_URI}/assets" \
  --delete \
  --cache-control "public, max-age=31536000, immutable"

echo "==> Uploading dist/index.html to ${S3_URI}/index.html (no-cache)..."
aws s3 cp dist/index.html "${S3_URI}/index.html" \
  --content-type "text/html; charset=utf-8" \
  --cache-control "no-cache, no-store, must-revalidate"

echo "==> Done! Static site uploaded to ${S3_URI}/"
