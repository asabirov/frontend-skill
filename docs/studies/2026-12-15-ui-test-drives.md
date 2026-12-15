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

Run each set on the clean copy and on each bug patch. A set finds a bug when the run fails on it. A false alarm is a failure on the clean copy. Speed is the median wall time of three clean runs. Tokens are one fresh agent session per set on one fixed model (the default Codex model on the ChatGPT account), each running the set on clean plus bug 1 and bug 8 and listing the real bugs.

Every run uses `taskset -c 0-7 nice -n 10` on the 8-core host, Playwright Chromium headless shell, and a standalone server with a seeded database. Nothing was pushed to koin-box.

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
| 8 script error | — | — | ✓ | ✓ |
| **Found (of 8)** | **6** | **6** | **8** | **8** |
| **False alarms (clean)** | 0 | 0 | 0 | 0 |

How each set found the bugs:

- **A** and **B** — the device tests fail on bugs 1 to 6. Both miss 7 and 8: no device test reads the home title, and Playwright does not fail on a page error.
- **C** — the device tests of B fail on bugs 1 to 6. Bombadil adds 7 (`has_title`, 79 violations) and 8 (`noUncaughtExceptions`, 7 violations). Bombadil does not reach the entry form, so it does not add 6.
- **D** — the device tests of A fail on bugs 1 to 6. The agent review adds 7 (missing home title) and 8 (home script error). The agent also saw 5.

### Speed (median of 3 clean runs)

| Set | Median wall time |
| --- | --- |
| A | 9:02.13 |
| B | 7:13.18 |
| C | 7:14.77 |
| D | 9:37.16 |

C adds the Bombadil run (median 0:01.59) to B. D adds the agent session (median 0:35.03) to A.

### Tokens (one fresh session per set)

| Set | Input tokens | Output tokens | Reasoning tokens |
| --- | --- | --- | --- |
| A | 459,617 | 1,358 | 7 |
| B | 313,278 | 842 | 0 |
| C | 385,038 | 1,162 | 7 |
| D | 514,795 | 1,465 | 34 |

## Decision

Each rule passes a test only when its "with the rule" set is faster, spends fewer tokens and finds the same bugs or more than its "without the rule" set.

| Rule | Faster | Fewer tokens | Same or more bugs | Verdict |
| --- | --- | --- | --- | --- |
| 1 Add Bombadil (C vs A) | ✓ (7:14.77 vs 9:02.13) | ✓ (385,038 vs 459,617) | ✓ (8 vs 6) | Passes |
| 2 Keep 16 sizes (A vs B) | ✗ (9:02.13 vs 7:13.18) | ✗ (459,617 vs 313,278) | ✓ (6 vs 6) | Fails |
| 4 No agentic browser (A vs D) | ✓ (9:02.13 vs 9:37.16) | ✓ (459,617 vs 514,795) | ✗ (6 vs 8) | Fails |

Notes for the owner:

- Rule 1 passes all three tests. The Bombadil run (median 1.59 s here) caught the two bugs the device matrix misses, the empty title and the uncaught script error. Caveat: Bombadil 0.8.1 stopped early on every run with "no actions available" once it exhausted the action space, so it did not reach the entry form. Its exploration is also random: the violation count varies between runs.
- Rule 2 fails. The 16-size matrix is 1:48.95 slower and 146,339 input tokens heavier than the 3-size matrix, and both find the same six bugs. The 3-size matrix loses no bug.
- Rule 4 fails on bugs only. The agent session is faster and cheaper than adding it, but the agent found two bugs the device matrix misses. Adding the agent to CI costs 0:35.03 and 55,178 input tokens per run.
