# UI test drives on koin-box (issue #30)

Date: 2026-12-15. Repo under test: koin-box at commit `32c4db381d3361175926d55b473a5365d3cff2ea`.

This study measures three proposals from the UI testing video study (issue #30) against the frontend skill. It does not change SKILL.md. The result is data for the owner to decide.

## The three proposals

The source study (asabirov/personal, `docs/studies/2026-12-14-ui-testing-video.md`) made five proposed changes. The owner chose three to test-drive: proposals 1, 2 and 4.

| Rule | Proposal (the "with the rule" side) | With the rule | Without the rule |
| --- | --- | --- | --- |
| 1 | Add a Bombadil exploration step next to the Playwright matrix | C (B + Bombadil) | A |
| 2 | Keep the Playwright device matrix at 16 sizes | A | B (3 sizes) |
| 4 | Do not add agentic browser testing to CI | A | D (A + agent session) |

A rule passes a test only when the set with the rule is faster, spends fewer tokens and finds the same bugs or more than the set without it.

## The test sets

- **A** — the 13 device test files at their full per-file sizes. The current method.
- **B** — the same 13 files, with only the two matrix files cut to 3 sizes: phone 390×844, tablet 820×1180, desktop 1280×800.
- **C** — B, then one Bombadil run (3 minute cap).
- **D** — A, then one agent-browser review session.

Only two of the 13 files walk a device-size matrix: `profile-actions.matrix.test.ts` (17 sizes) and
`swipe.matrix.test.ts` (16 sizes). The other 11 files use one to ten fixed viewports. The plan's
"16 sizes" and "3 sizes" therefore name those two matrix files only: `three-sizes.patch` changes
just those two files and leaves the other 11 untouched, so set B is not "all 13 files at 3 sizes".
Set A and set B differ only in the two matrix files.

The 13 device test files: connections-sheet, export-done, kid-page-cls, language-overlap, large-screen, layout-fit, profile-actions.matrix, report-draft, settings-pages-design, sheet-focus-ring, sheet-layout, swipe-back, swipe.matrix.

The Bombadil spec checks three custom properties (`has_title`, `no_junk_text`, `settles_to_one_root`) and the four defaults (`noHttpErrorCodes`, `noUncaughtExceptions`, `noUnhandledPromiseRejections`, `noConsoleErrors`).

## The eight seeded bugs

Each bug is one patch on the clean copy. Every bug shows in the served page.

| # | Bug | Mechanism |
| --- | --- | --- |
| 1 | Focus leaves an open drawer | The sheet blurs its focused element after it opens |
| 2 | Escape does not close a drawer | The cancel handler no longer closes the sheet |
| 3 | A fixed element moves when a drawer opens | The sheet lock reserves 20 px always |
| 4 | Layout shift on load | A 25 vh block is inserted on load |
| 5 | Sideways scroll on a phone | Body min-width 560 px below 481 px |
| 6 | Form submit returns 500 | Every entry post returns 500 |
| 7 | Empty page title | The home title is empty |
| 8 | Uncaught script error | A timer throws on the home page |

## Method

Run each set on the clean copy and on each bug patch. A set finds a bug when the run fails on it. A false alarm is a failure on the clean copy. Speed is the median wall time of three complete runs (the device tests, then the Bombadil or agent step, all on one wall clock). Tokens are one fresh agent session per set on the fixed model gpt-6.3-astra (pinned with `codex exec -m gpt-6.3-astra`), each running the set three times — on the clean copy, on bug 1 and on bug 8 — reading the full output and listing the real bugs. Set D's session also drives the agent-browser review, so its usage includes the browser snapshots it read. The token metric is all input tokens (cached and uncached together), plus output and reasoning tokens.

Every run uses `taskset -c 0-7 nice -n 10` on the 8-core host, Playwright Chromium headless shell for the device tests, the full Chromium build (`CHROME=.../chromium-1254/chrome-linux64/chrome`) with `--headless --no-sandbox` for Bombadil, and a standalone server with a seeded database. Nothing was pushed to koin-box.

## Results

### Found bugs (clean + 8 bugs)

A dot means the set found the bug on that variant. Empty means it did not.

| Bug | A | B | C | D |
| --- | --- | --- | --- | --- |
| 1 focus | ✓ | ✓ | ✓ | ✓ |
| 2 escape | ✓ | ✓ | ✓ | ✓ |
| 3 fixed element | ✓ | ✓ | ✓ | ✓ |
| 4 layout shift | ✓ | ✓ | ✓ | ✓ |
| 5 sideways scroll | ✓ | ✓ | ✓ | ✓ |
| 6 form 500 | ✓ | ✓ | ✓ | ✓ |
| 7 empty title | — | — | ✓ | ✓ |
| 8 script error | — | — | — | ✓ |
| **Found (of 8)** | **6** | **6** | **7** | **8** |
| **False alarms (clean)** | 0 | 0 | 2 | 0 |

C's clean false alarms are the raw Bombadil spec: 168 `noHttpErrorCodes` (the entry form returns
HTTP 422 to the random inputs, a false alarm on clean) and 2 `has_title` (a transient empty title
during the Back navigation). These are not seeded bugs.

How each set found the bugs:

- **A** and **B** — the device tests fail on bugs 1 to 6. Both miss 7 and 8: no device test reads the home title, and Playwright does not fail on a page error.
- **C** — the device tests of B fail on bugs 1 to 6. Bombadil adds 7 (`has_title`, 105 violations) but not 8: it reports 0 `noUncaughtExceptions` for the uncaught error thrown from a `setTimeout` on the home page. The earlier `noUncaughtExceptions` reading was from a run that stopped with `no actions available` before exploring; when Bombadil actually explores the home page, the property does not flag that error.
- **D** — the device tests of A fail on bugs 1 to 6. The agent review adds 7 (missing home title, via `agent-browser get title`) and 8 (home script error, via `agent-browser errors`, which returns `Error: home page script error`). The agent also saw 5.

### Speed (median of 3 complete runs)

| Set | Median wall time |
| --- | --- |
| A | 8:09.46 |
| B | 6:23.97 |
| C | 9:27.41 |
| D | 9:23.90 |

C adds a 3-minute Bombadil run to B; D adds the ~1:11 agent session to A. The earlier Bombadil
median of 0:01.59 was a run that stopped with `no actions available` before exploring; a real
Bombadil run explores for the full 3-minute cap, so C is slower than A.

### Tokens (one fresh session per set)

Model: **gpt-6.3-astra** (pinned per session). Each session ran the set three times: on the clean
copy, on bug 1 and on bug 8, then listed the bugs. Usage is each session's own `turn.completed`
usage record from `codex exec --json`.

| Set | Input tokens (cached + uncached) | Output tokens | Reasoning tokens | Total tokens |
| --- | --- | --- | --- | --- |
| A | 403,014 | 1,028 | 8 | 404,050 |
| B | 378,443 | 812 | 0 | 379,255 |
| C | 899,534 | 1,565 | 8 | 901,107 (incomplete, not used) |
| D | 1,191,779 | 2,324 | 60 | 1,194,163 |

D's session drives agent-browser, so its usage includes the browser snapshots it read. The input
column is the whole input the model read: cached and uncached tokens together, as the approved
metric requires. A runs more device tests per run than B (207 vs 167), so A's session reads more
output and costs more input tokens. The decision below compares the total tokens: input plus output plus reasoning.

C's token measurement is incomplete. `run_bombadil.sh` writes the Bombadil output to `runs/<label>.log`, and `token_prompt.txt` asks the agent to read only the command output. So C's session did not read the three Bombadil logs. A fresh session that reads them can take another path, so C's real total is not known. The table keeps the measured fields only as a record.

## Decision

Each rule passes a test only when its "with the rule" set is faster, spends fewer tokens and finds the same bugs or more than its "without the rule" set.

Quality is the count of bugs a set finds, minus its false alarms on the clean copy. A false alarm
is one distinct check property that fires on the clean copy; its many repeated events still count
as one false alarm. So C's clean run (168 `noHttpErrorCodes` events plus 2 `has_title` events, two
categories) counts 2 against it: C is 7 − 2 = 5, A is 6 − 0 = 6.

| Rule | Faster | Fewer tokens | Same or more bugs (quality) | Verdict |
| --- | --- | --- | --- | --- |
| 1 Add Bombadil (C vs A) | ✗ (9:27.41 vs 8:09.46) | Unknown (C not measured) | ✗ (5 vs 6) | Fails |
| 2 Keep 16 sizes (A vs B) | ✗ (8:09.46 vs 6:23.97) | ✗ (404,050 vs 379,255) | ✓ (6 vs 6) | Fails |
| 4 No agentic browser (A vs D) | ✓ (8:09.46 vs 9:23.90) | ✓ (404,050 vs 1,194,163) | ✗ (6 vs 8) | Fails |

Notes for the owner:

- Rule 1 fails on speed and quality. Its token test is unknown, because C's token session is incomplete. Once Bombadil really explores for the 3-minute cap (full
  Chromium with `--headless`; the headless shell and a missing flag both stop with `no actions
  available`), C is 1:17.95 slower than A, and it still misses
  bug 8 — Bombadil 0.8.1 reports 0 `noUncaughtExceptions` for the uncaught `setTimeout` error. It
  adds bug 7 (7 vs 6), but its clean-copy false alarms count against it: 168 `noHttpErrorCodes` and
  2 `has_title` events, two categories, so C's quality is 7 − 2 = 5 against A's 6.
- Rule 2 fails on speed and tokens. The two matrix files at their full sizes are 1:45.49 slower
  than their 3-size form, and A's session is 24,795 total tokens heavier, while both find the same
  six bugs. The 3-size matrix loses no bug.
- Rule 4 fails on bugs only. The agent session is slower and much costlier to add (790,113 more total
  tokens), but the agent found the two bugs the device matrix misses — the empty title and, unlike
  Bombadil, the home page script error. Adding the agent to CI costs ~1:14 and ~790,000 total tokens
  per run.
