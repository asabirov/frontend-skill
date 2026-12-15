#!/usr/bin/env bash
# Starts the standalone koin-box server on :3100 and waits until it prints COOKIE.
set -euo pipefail
cd /tmp/builder-hard-30-frontend-skill
rm -f serve.log serve.pid cookie.txt
DATABASE_URL=postgres://postgres:postgres@127.0.0.1:55433/kids_bank PORT=3100 \
  nohup bun run serve.ts > serve.log 2>&1 &
echo $! > serve.pid
for _ in $(seq 1 120); do
  if grep -q '^COOKIE=' serve.log 2>/dev/null; then break; fi
  if ! kill -0 "$(cat serve.pid)" 2>/dev/null; then
    echo "server exited early"; cat serve.log; exit 1
  fi
  sleep 0.5
done
grep '^COOKIE=' serve.log | head -1 | sed 's/^COOKIE=//' > cookie.txt
grep -E '^(PORT|COOKIE|DB)=' serve.log | head -3
