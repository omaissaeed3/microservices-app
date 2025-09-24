#!/usr/bin/env bash
set -euo pipefail
echo "=== Resilience Test ==="
docker compose up -d --scale api=3
sleep 5
if command -v ab >/dev/null; then
  ab -n 10000 -c 5 http://localhost/api/data > load_test.txt & LOAD_PID=$!
else
  LOAD_PID=""
fi
sleep 2
API_TO_KILL=$(docker ps -q --filter "name=api" | head -1 || true)
[ -n "$API_TO_KILL" ] && echo "Killing $API_TO_KILL" && docker kill "$API_TO_KILL" >/dev/null
echo "Probing recovery…"
for i in {1..10}; do curl -sf http://localhost/api/health >/dev/null && echo OK || echo FAIL; sleep 1; done
echo "API containers count:"; docker ps --filter "name=api" --format '{{.ID}}' | wc -l
[ -n "${LOAD_PID}" ] && kill "$LOAD_PID" 2>/dev/null || true
[ -f load_test.txt ] && grep -i "Failed requests" load_test.txt || true
