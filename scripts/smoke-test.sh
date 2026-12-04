#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://127.0.0.1:8099}"
VERSION="${2:-1.0.0}"

for i in $(seq 1 15); do
    if curl -fsS --max-time 3 "$URL/health" \
        > /dev/null 2>&1; then
        break
    fi
    sleep 2
done

curl -fsS --max-time 5 "$URL/health" |
python3 -c '
import json
import sys

data = json.load(sys.stdin)

assert data["status"] == "healthy"
assert data["version"] == sys.argv[1]

print("PASS: Application health")
print("PASS: Release version")
' "$VERSION"

curl -fsS --max-time 5 "$URL/" |
grep -Fq "DeployGuard 360"

echo "PASS: Dashboard availability"

CODE=$(curl -sS --max-time 5 \
-o /dev/null -w '%{http_code}' \
"$URL/nonexistent")

test "$CODE" = "404"

echo "PASS: Unknown endpoint handling"
echo "ALL SMOKE TESTS PASSED"
