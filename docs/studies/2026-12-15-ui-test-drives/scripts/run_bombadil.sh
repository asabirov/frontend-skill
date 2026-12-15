#!/usr/bin/env bash
# Runs one Bombadil exploration against the standalone server on :3100.
# Usage: run_bombadil.sh <label> [time-limit]
set -e
label="$1"; limit="${2:-3m}"
cd /tmp/bombadil
export CHROME=/home/orca/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome
COOKIE=$(grep '^COOKIE=' /tmp/builder-hard-30-frontend-skill/serve.log | cut -d= -f2-)
/usr/bin/time -v -o "/tmp/builder-hard-30-frontend-skill/runs/${label}.time" \
  timeout 220 taskset -c 0-7 nice -n 10 \
  ./node_modules/.bin/bombadil browser test \
    --headless --no-sandbox --time-limit "$limit" \
    --cookie "__Host-session=${COOKIE}; Path=/; Secure" \
    --header "Origin=https://kids-bank.sabirov.io" \
    http://localhost:3100 kidsbank.spec.ts \
  > "/tmp/builder-hard-30-frontend-skill/runs/${label}.log" 2>&1
echo "exit=$?"
