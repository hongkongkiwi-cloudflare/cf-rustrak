#!/usr/bin/env bash
# Run cf-rustrak with Apple Container (macOS 26+, Apple silicon).
set -euo pipefail
command -v container >/dev/null || { echo "Apple Container CLI not found (macOS 26+)" >&2; exit 1; }
IMAGE="${IMAGE:-rustrak/rustrak-server:latest}"
container image pull --arch arm64 "$IMAGE"
[ -n "${SESSION_SECRET_KEY:-}" ] || { echo "set SESSION_SECRET_KEY (openssl rand -hex 32)" >&2; exit 1; }
mkdir -p "${APPDATA:-$PWD/data}"
container delete --force cf-rustrak >/dev/null 2>&1 || true
container run --rm -d --name cf-rustrak --arch arm64 \
  -p "${PORT:-8080}:8080" \
  -e SESSION_SECRET_KEY="$SESSION_SECRET_KEY" \
  -e PUBLIC_URL="${PUBLIC_URL:-http://localhost:8080}" \
  -e CREATE_SUPERUSER="${CREATE_SUPERUSER:-}" \
  -e RUSTRAK_TELEMETRY=off -e RUSTRAK_METRICS=off \
  -v "${APPDATA:-$PWD/data}:/data" \
  "$IMAGE"
echo "started cf-rustrak on http://127.0.0.1:${PORT:-8080}"
