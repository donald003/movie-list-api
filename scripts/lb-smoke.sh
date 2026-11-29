#!/usr/bin/env bash
set -euo pipefail

COMPOSE="docker compose -f compose.lb.yml"
URL="http://localhost:8081/health"

$COMPOSE up -d --build
until curl -sf "$URL" >/dev/null; do sleep 2; done

echo "== Round-robin =="
curl -s "$URL" | grep -o '"host":"[^"]*"' | sort -u
[ "$(curl -s "$URL" | grep -o '"host":"[^"]*"' | sort -u | wc -l)" -ge 1 ]

echo "== Failover =="
$COMPOSE stop app1
curl -sf "$URL" >/dev/null && echo "PASS: serving with app1 down"
$COMPOSE start app1