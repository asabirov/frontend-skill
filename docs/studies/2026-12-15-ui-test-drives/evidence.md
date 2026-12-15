# Evidence for the corrected UI test drives

Re-run on 2026-12-15 to fix the round-1 review findings on PR 31. koin-box commit
`32c4db381d3361175926d55b473a5365d3cff2ea`. Every run used `taskset -c 0-7 nice -n 10`.
The device tests use Playwright's Chrome headless shell (`bun x playwright-core install --only-shell chromium`).
Bombadil uses the full Chromium build, not the headless shell — the headless shell and a missing
`--headless` flag both stop the run with `no actions available` before it explores.

## Commands

Standalone server (seeds one family, Robin with kids Mia and Leo, serves on :3100):

```sh
cd /tmp/builder-hard-30-frontend-skill/koin-box
DATABASE_URL=postgres://postgres:postgres@127.0.0.1:55433/kids_bank \
  bun run /tmp/builder-hard-30-frontend-skill/serve.ts
# prints PORT=3100, COOKIE=..., DB=...
```

Set A (13 files, full sizes), one clean run:

```sh
cd /tmp/builder-hard-30-frontend-skill/koin-box
taskset -c 0-7 nice -n 10 bun test \
  test/connections-sheet.test.ts test/export-done.test.ts test/kid-page-cls.test.ts \
  test/language-overlap.test.ts test/large-screen.test.ts test/layout-fit.test.ts \
  test/profile-actions.matrix.test.ts test/report-draft.test.ts \
  test/settings-pages-design.test.ts test/sheet-focus-ring.test.ts test/sheet-layout.test.ts \
  test/swipe-back.test.ts test/swipe.matrix.test.ts
```

Set B is the same command with `three-sizes.patch` applied. Set C is B plus
`run_bombadil.sh <label> 3m`. Set D is A plus one agent-browser codex session
(`scripts/agent_prompt.txt`, cookie substituted).

Bombadil (full Chromium required):

```sh
cd /tmp/bombadil
export CHROME=/home/orca/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome
bombadil browser test --headless --no-sandbox --time-limit 3m \
  --cookie "__Host-session=$COOKIE; Path=/; Secure" \
  --header "Origin=https://kids-bank.sabirov.io" \
  http://localhost:3100 kidsbank.spec.ts
```

Token sessions (one fresh codex session per set, model pinned with `-m`):

```sh
codex exec --json -m gpt-6.3-astra -s danger-full-access \
  --config 'approval_policy="never"' --skip-git-repo-check \
  -o token_out.txt "$(cat token_prompt.txt)"
```

The prompt names the set command and the 8 bugs and asks the agent to run the command on the
clean copy, read the full output and list the bugs. Set D's prompt additionally drives the
agent-browser review, so D's session tokens include the browser session.

## Per-file size configuration

Only 2 of the 13 device test files walk a device-size matrix. The other 11 use one to four
fixed viewports.

| File | Sizes |
| --- | --- |
| profile-actions.matrix.test.ts | 17 — 11 plain (390×844, 844×390, 820×1180, 1280×800, 1920×1080, 360×800, 466×678, 984×1016, 1536×864, 2560×1440, 720×1024) + 4 foldable (Galaxy Z Fold 7, Fold 7 Cover, Flip 7, Flip 7 Cover) + 2 iPhone Duo (466×678, 890×626) |
| swipe.matrix.test.ts | 16 — the same minus 720×1024 (10 plain + 4 foldable + 2 iPhone Duo) |
| kid-page-cls.test.ts | 10 plain (390×844 … 2560×1440) |
| settings-pages-design.test.ts | 4 (1280×800, 305×568, 360×800, 390×844) |
| language-overlap.test.ts | 3 (360×800, 390×844, 844×390) |
| large-screen.test.ts | 3 (320×568, 1280×800, 390×844) |
| layout-fit.test.ts | 3 (1280×800, 360×800, 844×390) |
| sheet-focus-ring.test.ts | 3 (1920×1080, 390×844, 844×390) |
| connections-sheet.test.ts | 1 (844×390) |
| export-done.test.ts | 1 (390×844) |
| report-draft.test.ts | 1 (390×844) |
| sheet-layout.test.ts | 1 (390×844) |
| swipe-back.test.ts | 1 (390×844) |

`three-sizes.patch` changes only the two matrix files, to phone 390×844, tablet 820×1180 and
desktop 1280×800. So "16 sizes" was never right: the matrix files hold 17 and 16 entries, and
the other 11 files do not walk the matrix at all.

## Bug measurements (each bug is one patch on the clean copy)

| Bug | Device-test failure (actual measured value) |
| --- | --- |
| 1 focus leaves an open drawer | `expect(focusInSheet(page)).toBe(true)` fails: "focus on open" |
| 2 escape does not close | run stalls at `keyboard.press("Escape")`; sheet never closes |
| 3 fixed element moves | `expect(abs(box.width - before)).toBeLessThanOrEqual(1)` — Expected ≤ 1, Received 20 (px) |
| 4 layout shift | `expect(cls(page)).toBeLessThan(0.1)` — Expected < 0.1, Received 0.25 (390×844), 0.1155 (844×390) |
| 5 sideways scroll | `expect(scrollWidth - clientWidth).toBeLessThanOrEqual(0)` — Expected ≤ 0, Received 170 (px) |
| 6 form submit 500 | deposit test times out waiting for the response event (the post returns 500) |

The Bombadil measurements: on the clean copy one 3-minute run performs 2750 actions
(2081 clicks, 182 typing, 190 scrolls, 64 key presses, 204 go-back, 15 reloads, 14 waits),
reaches the deposit form and reports 170 violations — 168 `noHttpErrorCodes` (every entry post
returns HTTP 422 to a random input, a false alarm on clean) and 2 `has_title` (a transient empty
title during the Back navigation). On bug 7 it reports 105 `has_title` violations. On bug 8 it
reports 0 `noUncaughtExceptions` — Bombadil 0.8.1 does not flag an uncaught error thrown from a
`setTimeout`, so it misses bug 8. The agent review catches bug 8 with `agent-browser errors`,
which returns `Error: home page script error`, and bug 7 with `agent-browser get title` (empty).
On the clean copy `agent-browser errors` returns `[]` and `get title` returns `Home`.
