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
`codex exec -m gpt-6.3-astra`. The session runs the set once on the clean copy, reads the full
output and lists the bugs. Set D's session also drives the agent-browser review, so its usage
includes the browser session tokens. Usage is read from each session's own `token_usage_record`.

| Set | Input tokens | Cached input | Fresh tokens | Output tokens | Reasoning tokens |
| --- | --- | --- | --- | --- | --- |
| A | 137,373 | 117,781 | 19,592 | 447 | 0 |
| B | 160,922 | 142,111 | 18,811 | 502 | 0 |
| C | 233,346 | 208,642 | 24,704 | 875 | 0 |
| D | 848,308 | 786,116 | 62,192 | 1,855 | 7 |

`input_tokens` includes the cached system prompt, which varies run-to-run (117,781 to 208,642)
independently of the set. The per-set cost is the fresh tokens (`input − cached`): the output the
agent actually reads for the set. C reads the Bombadil log on top of B's output (24,704 fresh), and
D's agent-browser snapshots cost far more (62,192 fresh).

Each session listed the bugs the set finds on clean: none for A, B and D; C's session read the
Bombadil log's transient `has_title` lines and called them bug 7 (a false alarm in the agent's
reading — the clean run's two transient empty titles are not a seeded bug). The per-variant bug
detection is verified separately in the found-bugs table of the study.
