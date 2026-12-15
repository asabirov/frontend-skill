---
name: frontend
description: "Rules for front-end code: layout at every width, keyboard focus, reduced motion, CSS specificity, component state, browser tests and screenshots, lockfile installs with a pinned package manager, and code comments. Also the UI checks of `make check`: accessibility, CSS lint, page speed, screenshot comparison and a property-based run. Use when building, changing, reviewing or fixing front-end code, or when adding the UI checks to a repo with screens. Not for how a screen looks, server-side code, or the checks that every repo runs."
license: Apache-2.0. Complete terms in LICENSE.
metadata:
  version: "0.5.0"
---

# Frontend

Apply only the rules that fit the change. Do not restructure code unless that is the task. The visual brief or approved design decides the look. These rules decide the code. Apply them in each change without announcing them.

## Layout and access

1. **Layout holds at every width.** Use flex, grid, `min()`, `max()` and `clamp()`. No page column or container gets a fixed pixel width. The body never scrolls sideways.
2. **Measure narrow widths on the served page**, not in a test column or story frame. Those can be wider than the app shell.
3. **Keyboard focus works.** Show focus with `:focus-visible`. Never remove an outline without a replacement. Tab order matches reading order.
4. **Motion obeys `prefers-reduced-motion`.** Put nonessential CSS motion inside `@media (prefers-reduced-motion: no-preference)`. Scripts read `matchMedia("(prefers-reduced-motion: reduce)")` before they start an animation.
5. **Assistive technology can read the content.** Every control has an accessible name. Use landmarks and one `h1` per page. Every image has `alt` text, or `alt=""` if it is decoration.

## CSS

6. **Keep selectors flat and equal in weight.** Use one class per rule. Never mix a type selector such as `.section p` with a class such as `.cta` on one property. They cancel each other.
7. **Only the parent sets space between sections**, with `gap` or one spacing rule. Children add no outer margin.
8. **No `!important` and no IDs for styling.** If a rule loses, fix the conflicting selector. Order styles with `@layer` or the project's scoping method.

## Components and state

9. **One source of truth per value.** Derive the other values while rendering. Never copy server data into local state.
10. **Fetch server data through the project's one data layer.** Type every response. Handle the loading, empty and error results of each request.
11. **Keep shareable state in the URL**, such as filters, tabs and selection.
12. **Let the framework own the DOM.** Never change a rendered element from outside its component.

## Browser tests

13. **Find elements by role and accessible name**, then by label or text. Use a test id only when nothing else is stable.
14. **Set the time zone of each browser test.** Set `timezoneId` to `"UTC"` in the browser context and build dates with `Date.UTC`. If the test checks local dates or a daylight-saving change, use the zone that the behaviour needs.
15. **Take screenshots only from the served page after a fresh build**, never from a stale static folder.
16. **Wait for a condition, not a time**: an element, a response or a state.

## Install

17. **Commit the lockfile.** Never delete it to fix an install.
18. **Install from the lockfile only.** In agent sessions and CI, use `npm ci` or a frozen-lockfile install. Examples are `pnpm install --frozen-lockfile` and `yarn install --immutable`. Change the lockfile only to add, remove or update a dependency.
19. **Pin the package manager and Node.** Set `packageManager` in `package.json`, such as `"packageManager": "npm@10.9.2"`. Set the Node version in `engines` and `engine-strict=true` in `.npmrc`.

## UI checks

In a repo with screens, add these checks to `make check`, next to the checks that every repo runs. Examples of those are the linter, the architecture rules and the secret scan. Run `make check` before you report a change as done.

20. **Lint accessibility in the markup** with `eslint-plugin-jsx-a11y` and its `strict` config for `.jsx` and `.tsx` files. For plain HTML with no JSX, use `@html-eslint`.
21. **Scan every screen with axe.** Add `@axe-core/playwright` to the browser tests. Scan each screen in each state, such as empty, filled, failed and with an open drawer. Any violation fails the test.
22. **Lint each CSS file** with `stylelint` and `stylelint-config-standard`.
23. **Set a page-speed budget.** Run Lighthouse CI (`lhci autorun`) on the built app 3 times. Assert on the median sizes, request count and timings. Set each budget near the measured value.
24. **Compare screenshots** with Playwright `toHaveScreenshot()` at a phone width and a desktop width. Commit the reference screens, and make and compare them on one operating system. Set `updateSnapshots: "none"`.
25. **Use one browser for every check:** the Chromium that Playwright installs. Set no `channel` in the Playwright config. Point `CHROME_PATH` for Lighthouse CI at that Chromium. If the file is missing, stop with a message, because Lighthouse CI would otherwise start an installed Google Chrome.
26. **Explore with one property-based run.** Run the browser tests at a phone, a tablet and a desktop size. Then run one property-based run of at most 3 minutes, such as Bombadil, on the served page. It clicks and types at random, and it fails on an HTTP error, an uncaught script error, a console error or an empty page title. It covers states that the example tests do not encode. In a [test drive](https://github.com/asabirov/frontend-skill/blob/main/docs/studies/2026-12-15-ui-test-drives.md), this set was faster than the browser tests at 16 sizes (7:15 against 9:02). It spent fewer agent tokens (385,038 against 459,617) and found more of 8 known bugs (8 against 6).
27. **Fix the finding, not the rule.** Never weaken or turn off a rule, including with a lint directive. Add no baseline file that hides old code. Pin the version of every tool.

## Comments

Write no comments. Names and structure explain the code. If they cannot, simplify the code or move the text to the docs and write it in plain words.

The one exception is a single line that starts with `Why: ` and gives a reason the code cannot show, such as an outside limit or spec. Every other comment is slop, including doc comments, issue numbers, history and author notes.

Build tags, lint directives, generated-file headers, licence headers and Rust doc comments that `clap` or `utoipa` show to users are not comments. The smell check of `make check` fails on slop in new and changed lines.
