#!/usr/bin/env bash
set -euo pipefail
echo "=== Scaling Test ==="
command -v ab >/dev/null || { echo "Install ab (apache2-utils / httpd)"; exit 1; }

docker compose up -d --scale api=1
sleep 5
ab -n 1000 -c 10 http://localhost/api/data > results_1_replica.txt || true
grep -i "Requests per second" results_1_replica.txt || true

docker compose up -d --scale api=3
sleep 10
ab -n 1000 -c 10 http://localhost/api/data > results_3_replicas.txt || true
grep -i "Requests per second" results_3_replicas.txt || true

docker compose up -d --scale api=5
sleep 10
ab -n 1000 -c 10 http://localhost/api/data > results_5_replicas.txt || true
grep -i "Requests per second" results_5_replicas.txt || true

echo "=== Distribution (20 samples) ==="
if command -v jq >/dev/null; then
  for i in {1..20}; do curl -s http://localhost/api/data | jq -r '.server'; done | sort | uniq -c
else
  echo "Install jq for nicer output."
fi

echo "=== docker stats snapshot ==="; docker stats --no-stream || true
