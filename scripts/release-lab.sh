#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

BASE="${1:-deployguard-360:security-patched}"
NAME="deployguard-release-lab-$$"
URL="http://127.0.0.1:8100"
REPORT="data/rollback-report.json"

mkdir -p data
rm -f "$REPORT"

CID=""

cleanup() {
    if [ -n "$CID" ]; then
        docker rm -f "$CID" >/dev/null 2>&1 || true
    fi
}

trap cleanup EXIT

docker image inspect "$BASE" >/dev/null

build_release() {
    local version="$1"
    local health="$2"

    printf 'FROM %s\nENV APP_VERSION=%s APP_HEALTH=%s\n' \
        "$BASE" "$version" "$health" |
    docker build -q \
        -t "deployguard-release:$version" -f - .
}

deploy() {
    local image="$1"

    cleanup
    CID=""

    CID=$(docker run -d \
        --name "$NAME" \
        --memory=128m \
        --cpus=0.5 \
        --read-only \
        --cap-drop=ALL \
        --security-opt=no-new-privileges:true \
        -p 127.0.0.1:8100:8080 \
        "$image")
}

echo "===== BUILD RELEASE IMAGES ====="

build_release 1.0.0 healthy
build_release 2.0.0 healthy
build_release 3.0.0 unhealthy

V1=$(docker image inspect \
    deployguard-release:1.0.0 --format '{{.Id}}')

V2=$(docker image inspect \
    deployguard-release:2.0.0 --format '{{.Id}}')

V3=$(docker image inspect \
    deployguard-release:3.0.0 --format '{{.Id}}')

echo "===== BATCH 62: STABLE V1 ====="

deploy "$V1"

./scripts/smoke-test.sh "$URL" 1.0.0

echo "===== DEPLOY HEALTHY V2 ====="

deploy "$V2"

./scripts/smoke-test.sh "$URL" 2.0.0

echo "Stable release: V2"
echo "Stable image: $V2"

echo "===== BATCH 63: FAULTY V3 ====="

deploy "$V3"

FAILURES=0

for attempt in $(seq 1 15); do
    CODE=$(curl -s --max-time 3 \
        -o data/faulty-health.json \
        -w '%{http_code}' \
        "$URL/health" || true)

    if [ "$CODE" = "503" ] &&
        python3 -c '
import json
d = json.load(open("data/faulty-health.json"))
assert d["version"] == "3.0.0"
assert d["status"] != "healthy"
' 2>/dev/null
    then
        FAILURES=$((FAILURES + 1))
        echo "Unhealthy observation: $FAILURES/3"
    else
        FAILURES=0
    fi

    if [ "$FAILURES" -ge 3 ]; then
        break
    fi

    sleep 2
done

test "$FAILURES" -eq 3

echo "===== BATCH 64: AUTOMATIC ROLLBACK ====="

START=$(date +%s%N)

deploy "$V2"

./scripts/smoke-test.sh "$URL" 2.0.0

ACTUAL=$(docker inspect "$CID" --format '{{.Image}}')

test "$ACTUAL" = "$V2"

END=$(date +%s%N)

python3 - "$START" "$END" "$V2" "$V3" <<'PY'
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

report = {
    "status": "Rollback Verified",
    "initial_release": "1.0.0",
    "stable_release": "2.0.0",
    "failed_release": "3.0.0",
    "restored_release": "2.0.0",
    "consecutive_failures": 3,
    "rollback_attempts": 1,
    "http_verified": True,
    "image_verified": True,
    "stable_image_id": sys.argv[3],
    "failed_image_id": sys.argv[4],
    "rollback_seconds": round(
        (int(sys.argv[2]) - int(sys.argv[1])) / 1e9, 2
    ),
    "environment": "Controlled Docker release lab",
    "timestamp": datetime.now(timezone.utc).isoformat()
}

Path("data/rollback-report.json").write_text(
    json.dumps(report, indent=2) + "\n"
)

print(json.dumps(report, indent=2))
PY

echo "===== AUTOMATIC ROLLBACK VERIFIED ====="
