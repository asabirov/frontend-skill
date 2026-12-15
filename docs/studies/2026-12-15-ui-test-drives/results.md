# Raw run data

koin-box commit: `32c4db381d3361175926d55b473a5365d3cff2ea`.
Every run used `taskset -c 0-7 nice -n 10`. Playwright used the Chrome headless shell. Bombadil used the Chrome headless shell with `--chrome-variant headless-shell` and `CHROME` set to the Playwright cache. The standalone server seeded one family (Robin, kids Mia and Leo).

## Device tests (sets A and B)

Set A runs the 13 files at 16 sizes. Set B runs the same 13 files at 3 sizes (the `three-sizes.patch`).

| Set | Variant | Wall | rc | Pass | Fail | expect() |
| --- | --- | --- | --- | --- | --- | --- |
| B | clean c1 | 7:19.66 | 0 | 167 | 0 | 2980 |
| B | clean c2 | 7:13.18 | 0 | 167 | 0 | 2980 |
| B | clean c3 | 7:03.03 | 0 | 167 | 0 | 2980 |
| B | bug1 | 6:52.03 | 1 | 164 | 3 | 2350 |
| B | bug2 | 7:12.94 | 1 | 163 | 4 | 2374 |
| B | bug3 | 6:49.41 | 1 | 161 | 6 | 2252 |
| B | bug4 | 6:31.50 | 1 | 148 | 19 | 1708 |
| B | bug5 | 6:28.80 | 1 | 138 | 29 | 2167 |
| B | bug6 | 7:08.82 | 1 | 161 | 6 | 2746 |
| B | bug7 | 6:47.60 | 0 | 167 | 0 | 2980 |
| B | bug8 | 6:49.44 | 0 | 167 | 0 | 2980 |
| A | clean c1 | 9:01.04 | 0 | 207 | 0 | 8800 |
| A | clean c2 | 9:08.04 | 0 | 207 | 0 | 8800 |
| A | clean c3 | 9:02.13 | 0 | 207 | 0 | 8800 |
| A | bug1 | 7:43.51 | 1 | 190 | 17 | 5230 |
| A | bug2 | 9:15.26 | 1 | 189 | 18 | 5366 |
| A | bug3 | 7:44.09 | 1 | 187 | 20 | 4992 |
| A | bug4 | 7:41.83 | 1 | 162 | 45 | 4692 |
| A | bug5 | 7:53.29 | 1 | 160 | 47 | 5425 |
| A | bug6 | 10:26.27 | 1 | 188 | 19 | 7591 |
| A | bug7 | 9:25.96 | 0 | 207 | 0 | 8800 |
| A | bug8 | 9:12.13 | 0 | 207 | 0 | 8800 |

Medians of the clean runs: A 9:02.13, B 7:13.18.

## Bombadil (set C exploration half)

One `bombadil browser test` run per variant, `--time-limit 3m`. Violation counts by property. Every run stopped early with `no actions available`.

| Variant | Wall | has_title | no_junk_text | settles_to_one_root | noHttpErrorCodes | noUncaughtExceptions | noUnhandledPromiseRejections | noConsoleErrors |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| clean c1 | 0:01.59 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| clean c2 | 0:08.70 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| clean c3 | 0:01.08 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| bug1 | 0:10.87 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| bug2 | 0:01.67 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| bug3 | 0:03.46 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| bug4 | 0:46.50 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| bug5 | 0:00.87 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| bug6 | 0:00.94 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| bug7 | 0:07.26 | 79 | 0 | 0 | 0 | 0 | 0 | 0 |
| bug8 | 0:02.35 | 0 | 0 | 0 | 0 | 7 | 0 | 0 |

Median clean Bombadil wall: 0:01.59.

## Agent review (set D agent half)

One codex session per variant with agent-browser. Findings below are the agent's reported bug list.

| Variant | Wall | Findings |
| --- | --- | --- |
| clean | 0:35.03 | [] |
| bug1 | 0:35.79 | [] |
| bug2 | 0:34.02 | [] |
| bug3 | 1:40.23 | [] |
| bug4 | 0:47.66 | [] |
| bug5 | 0:36.44 | Horizontal scrolling on mobile |
| bug6 | 0:37.96 | [] |
| bug7 | 0:41.19 | Missing home page title |
| bug8 | 0:31.37 | Home page JavaScript error |

Median clean agent wall: 0:35.03 (from 0:35.03, 0:34.52, 0:39.64).

## Token sessions

One fresh codex session per set, running the set on clean, bug1 and bug8, on the default Codex model (ChatGPT account).

| Set | Input tokens | Output tokens | Reasoning tokens | Cached input |
| --- | --- | --- | --- | --- |
| A | 459,617 | 1,358 | 7 | 449,776 |
| B | 313,278 | 842 | 0 | 291,583 |
| C | 385,038 | 1,162 | 7 | 356,888 |
| D | 514,795 | 1,465 | 34 | 503,293 |

Each session listed the correct bugs: clean [], bug1 [focus leaves an open drawer], bug8 [] for A and B; bug8 [uncaught home page script error] for C and D.
