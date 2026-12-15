#!/usr/bin/env bash
# One complete run of one set variant on koin-box. Prints the full output of
# every step: the device tests and, for set C, the Bombadil exploration.
# Usage: run_variant.sh <A|B|C> <clean|bug1|bug8>
# The three-sizes patch for sets B and C must already be applied (or not) by
# the caller; this script only applies and reverts the seeded bug.
set -u
SET="${1:?}"; VARIANT="${2:?}"
BASE=/tmp/builder-hard-30-frontend-skill
KOIN="$BASE/koin-box"
PATCHES="$BASE/patches"
DB="postgres://postgres:postgres@127.0.0.1:55433/kids_bank"
FILES="test/connections-sheet.test.ts test/export-done.test.ts test/kid-page-cls.test.ts test/language-overlap.test.ts test/large-screen.test.ts test/layout-fit.test.ts test/profile-actions.matrix.test.ts test/report-draft.test.ts test/settings-pages-design.test.ts test/sheet-focus-ring.test.ts test/sheet-layout.test.ts test/swipe-back.test.ts test/swipe.matrix.test.ts"

cd "$KOIN"

PATCH=""
case "$VARIANT" in
  clean) ;;
  bug1) PATCH="$PATCHES/bug1-focus-leaves-drawer.patch" ;;
  bug8) PATCH="$PATCHES/bug8-script-error.patch" ;;
  *) echo "bad variant: $VARIANT" >&2; exit 1 ;;
esac

revert() {
  if [ -n "$PATCH" ]; then
    git apply -R "$PATCH" 2>/dev/null || true
  fi
}
trap revert EXIT

echo "=== run_variant $SET $VARIANT: git status before ==="
git status --porcelain

if [ -n "$PATCH" ]; then
  git apply "$PATCH"
  echo "applied $VARIANT"
fi

echo "=== device tests: set $SET variant $VARIANT ==="
DATABASE_URL="$DB" taskset -c 0-7 nice -n 10 bun test $FILES
echo "device tests exit=$?"

if [ "$SET" = "C" ]; then
  "$BASE/start_server.sh"
  "$BASE/run_bombadil.sh" "${SET}-${VARIANT}" 3m || true
  "$BASE/stop_server.sh"
fi

echo "=== run_variant $SET $VARIANT done (revert runs on exit) ==="
