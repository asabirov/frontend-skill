# Raw run data (corrected 2026-12-15)

koin-box commit: `32c4db381d3361175926d55b473a5365d3cff2ea`.
Every run used `taskset -c 0-7 nice -n 10`. Playwright used the Chrome headless shell
(`bun x playwright-core install --only-shell chromium`). Bombadil used the **full** Chromium build
with `--headless --no-sandbox` (`CHROME=/home/orca/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome`);
the headless shell stops every run with `no actions available`. The standalone server
(`scripts/serve.ts`) seeded one family (Robin, kids Mia and Leo) and served on :3100.

The round-1 numbers were re-measured because the earlier Bombadil runs stopped before exploring
and the C/D walls summed component medians instead of timing three complete runs. Full evidence:
`evidence.md`.

## Device tests (sets A and B)

Set A runs the 13 files at the full per-file sizes. Set B runs the same 13 files at 3 sizes
(`three-sizes.patch`, which changes only the two matrix files).

| Set | Variant | Wall | rc | Pass | Fail | expect() |
| --- | --- | --- | --- | --- | --- | --- |
| A | clean c1 | 8:02.58 | 0 | 207 | 0 | 8800 |
| A | clean c2 | 8:17.28 | 0 | 207 | 0 | 8800 |
| A | clean c3 | 8:09.46 | 0 | 207 | 0 | 8800 |
| B | clean c1 | 6:18.88 | 0 | 167 | 0 | 2980 |
| B | clean c2 | 6:23.97 | 0 | 167 | 0 | 2980 |
| B | clean c3 | 6:34.37 | 0 | 167 | 0 | 2980 |

Medians of the clean runs: A **8:09.46**, B **6:23.97**.

Bug variants re-measured (the device tests fail on bugs 1–6 and pass on 7–8, the same at 16 and
3 sizes; each failure's measured value is in `evidence.md`): bug1 `focus on open` fails, bug2
stalls on `Escape`, bug3 fixed element moves 20 px, bug4 CLS 0.25, bug5 horizontal scroll 170 px,
bug6 deposit submit returns 500. bug7 and bug8 leave all device tests passing.

## Bombadil (set C exploration half)

One `bombadil browser test` run per variant, `--time-limit 3m`, full Chromium. The runs really
explore: the clean run performs 2750 actions and reaches the entry form.

| Variant | Wall | actions | has_title | noHttpErrorCodes | noUncaughtExceptions |
| --- | --- | --- | --- | --- | --- |
| clean c1 | 3:00 | 2750 | 2 | 168 | 0 |
| bug7 | 0:45 | — | 105 | 70 | 0 |
| bug8 | 0:45 | — | 0 | 103 | 0 |

The 3-minute clean run is the spec's cap. On clean, `noHttpErrorCodes` fires 168 times because the
entry form returns HTTP 422 to the random inputs Bombadil types (a false alarm), and `has_title`
fires twice on a transient empty title during the Back navigation. Bombadil adds bug 7 (empty
title, 105 violations) but **not** bug 8: it reports 0 `noUncaughtExceptions` for the uncaught
error thrown from a `setTimeout` on the home page. The agent catches bug 8 instead.

## Agent review (set D agent half)

One codex session driving agent-browser per variant, with a fixed prompt (`scripts/agent_prompt.txt`).
The agent checks the title and page errors, opens the deposit page and submits the form.

| Variant | Wall | Findings |
| --- | --- | --- |
| clean | 1:11.22 | no bugs (`errors` = [], `get title` = Home) |
| bug7 | — | empty home page title |
| bug8 | — | `Error: home page script error` from `agent-browser errors` |

## Complete runs (sets C and D, three complete runs each)

A complete run is one wall clock: the device tests, then the Bombadil run (C) or the agent-browser
session (D).

| Set | c1 | c2 | c3 | Median |
| --- | --- | --- | --- | --- |
| A | 8:02.58 | 8:17.28 | 8:09.46 | **8:09.46** |
| B | 6:18.88 | 6:23.97 | 6:34.37 | **6:23.97** |
| C | 9:27.41 | 9:32.85 | 9:25.52 | **9:27.41** |
| D | 9:18.95 | 9:26.38 | 9:23.90 | **9:23.90** |

C = B (6:23.97) + a 3-minute Bombadil run. D = A (8:09.46) + the ~1:11 agent session.

## Token sessions

One fresh codex session per set on the fixed model **gpt-6.3-astra**, pinned with
`codex exec -m gpt-6.3-astra`. Each session runs the set three times — on the clean copy, on
bug 1 and on bug 8 — reads the full output and lists the bugs. Set D's session also drives the
agent-browser review, so its usage includes the browser snapshots. Usage is read from each
session's own `turn.completed` usage record in `codex exec --json`.

| Set | Input tokens (cached + uncached) | Output tokens | Reasoning tokens |
| --- | --- | --- | --- |
| A | 403,014 | 1,028 | 8 |
| B | 378,443 | 812 | 0 |
| C | 899,534 | 1,565 | 8 |
| D | 1,191,779 | 2,324 | 60 |

The input column is the whole input the model read, cached and uncached together, as the approved
metric requires. A runs more device tests per run than B (207 vs 167), so A's session reads more
output and costs more input tokens. C reads the Bombadil log on top of B's output, and D's
agent-browser snapshots cost the most.

Each session ran the clean copy, bug 1 and bug 8 and listed what each variant showed. The
per-variant bug detection is verified separately in the found-bugs table of the study.
