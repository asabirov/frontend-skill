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

- **A** — the 13 device test files at all 16 sizes. The current method.
- **B** — the same 13 files at 3 sizes: phone 390×844, tablet 820×1180, desktop 1280×800.
- **C** — B, then one Bombadil run (3 minute cap).
- **D** — A, then one agent-browser review session.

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

Run each set on the clean copy and on each bug patch. A set finds a bug when the run fails on it. A false alarm is a failure on the clean copy. Speed is the median wall time of three complete runs (the device tests, then the Bombadil or agent step, all on one wall clock). Tokens are one fresh agent session per set on the fixed model gpt-6.3-astra (pinned with `codex exec -m gpt-6.3-astra`), each running the set once on the clean copy, reading the full output and listing the real bugs; set D's session also drives the agent-browser review, so its usage includes the browser session tokens.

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

Model: **gpt-6.3-astra** (pinned per session). Usage is each session's own `token_usage_record`.

| Set | Input tokens | Cached input | Fresh tokens | Output tokens | Reasoning tokens |
| --- | --- | --- | --- | --- | --- |
| A | 137,373 | 117,781 | 19,592 | 447 | 0 |
| B | 160,922 | 142,111 | 18,811 | 502 | 0 |
| C | 233,346 | 208,642 | 24,704 | 875 | 0 |
| D | 848,308 | 786,116 | 62,192 | 1,855 | 7 |

D's session drives agent-browser, so its usage includes the browser session tokens. `input_tokens`
includes a cached system prompt that varies run-to-run (117,781 to 208,642) independently of the
set; the per-set cost is the fresh tokens (`input − cached`), used for the decision comparison.

## Decision

Each rule passes a test only when its "with the rule" set is faster, spends fewer tokens and finds the same bugs or more than its "without the rule" set.

| Rule | Faster | Fewer tokens | Same or more bugs | Verdict |
| --- | --- | --- | --- | --- |
| 1 Add Bombadil (C vs A) | ✗ (9:27.41 vs 8:09.46) | ✗ (24,704 vs 19,592) | ✓ (7 vs 6) | Fails |
| 2 Keep 16 sizes (A vs B) | ✗ (8:09.46 vs 6:23.97) | ✗ (19,592 vs 18,811) | ✓ (6 vs 6) | Fails |
| 4 No agentic browser (A vs D) | ✓ (8:09.46 vs 9:23.90) | ✓ (19,592 vs 62,192) | ✗ (6 vs 8) | Fails |

Notes for the owner:

- Rule 1 fails on speed and tokens. Once Bombadil really explores for the 3-minute cap (full Chromium
  with `--headless`; the headless shell and a missing flag both stop with `no actions available`),
  C is 1:17.95 slower and 5,112 fresh tokens heavier than A, and it still misses bug 8 — Bombadil
  0.8.1 reports 0 `noUncaughtExceptions` for the uncaught `setTimeout` error. It does add bug 7 (7 vs 6),
  and its raw spec also raises 168 `noHttpErrorCodes` and 2 `has_title` false alarms on the clean copy.
- Rule 2 fails. The 16-size matrix is 1:45.49 slower than the 3-size matrix and 781 fresh tokens heavier,
  and both find the same six bugs. The 3-size matrix loses no bug.
- Rule 4 fails on bugs only. The agent session is slower and much costlier to add, but the agent found
  the two bugs the device matrix misses — the empty title and, unlike Bombadil, the home page script
  error. Adding the agent to CI costs ~1:14 and 42,600 fresh tokens per run.
