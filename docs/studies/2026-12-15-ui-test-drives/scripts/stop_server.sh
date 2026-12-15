#!/usr/bin/env bash
# Stops the standalone koin-box server started by start_server.sh.
set -euo pipefail
cd /tmp/builder-hard-30-frontend-skill
if [ -f serve.pid ]; then
  kill -- "$(cat serve.pid)" 2>/dev/null || true
  rm -f serve.pid
fi
