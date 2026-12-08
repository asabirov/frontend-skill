---
name: frontend
description: "Rules for front-end code: layout code that holds at every width, keyboard focus and reduced motion in CSS and scripts, CSS specificity, component state, browser tests and screenshots, installs from a frozen lockfile with a pinned package manager, and code comments. Also the UI checks of `make check`: accessibility, CSS lint, page speed and screenshot comparison. Use when building, changing, reviewing or fixing front-end code. Use when adding the UI checks to a repo with screens. Not for how a screen looks, and not for server-side code. Not for the checks of every repo. The `strict-checks` skill gives those checks."
license: Apache-2.0. Complete terms in LICENSE.
metadata:
  version: "0.4.0"
---

# Frontend

Use only the rules that fit the change. Keep existing code in place unless restructuring is the task. A visual brief or an approved design decides how the screen looks. These rules decide how the code delivers it.

## Quality floor

Build to this floor in each change without announcing it.

1. **Layout holds at every width.** Use flex, grid, `min()`, `max()` and `clamp()`. Do not give a page column or a container a fixed pixel width. The page body never scrolls sideways.
2. **Measure narrow widths on the real served page.** A test column or a story frame can be wider than the app shell, so the page can still overflow.
3. **Keyboard focus works.** Show focus with `:focus-visible`. Never remove an outline without a replacement. Keep the tab order the same as the reading order.
4. **Motion obeys `prefers-reduced-motion`.** Put nonessential CSS motion inside `@media (prefers-reduced-motion: no-preference)`. A script reads `matchMedia("(prefers-reduced-motion: reduce)")` before it starts an animation.
5. **Content is accessible to assistive technology.** Give each control an accessible name. Use landmarks and one `h1` for each page. Give an image an `alt` text, or `alt=""` when it is decoration.

## CSS specificity

6. **Keep selectors flat and of equal weight.** Use one class for each rule. Do not mix a type selector such as `.section p` with a class such as `.cta` on the same property. They cancel each other out. This often happens with padding and margin between sections.
7. **Put spacing between sections in one place.** The parent sets the gap with `gap` or one spacing rule. A child does not add outer margin.
8. **Do not use `!important` or IDs for styling.** If a rule loses, find the conflicting selector and fix it. Use `@layer` or the project's scoping method to order styles.

## Components and state

9. **Keep one source of truth for each value.** Derive other values from it while rendering. Do not copy server data into local state.
10. **Fetch server data through the project's one data layer.** Give each response a type. Handle the loading, empty and error results of each request in code.
11. **Keep the URL as the state of the page.** Filters, tabs and selection that a person can share go in the URL.
12. **Let the framework own the DOM.** Do not change elements that a component renders from outside that component.

## Browser tests and screenshots

13. **Find elements as a person does.** Use the role and the accessible name, then the label or text. Use a test id only when nothing else is stable.
14. **Set the time zone of each browser test.** Set `timezoneId` in the browser context and build dates with `Date.UTC`. Use `"UTC"` by default. If the test checks local dates or a daylight-saving change, use the zone that the behaviour needs. A test without a set zone uses the developer's zone, so its result changes.
15. **Take screenshots only from the served page after a fresh build.** Never take them from a stale static folder. Old files show a screen that the code no longer makes.
16. **Wait for a condition, not a time.** Wait for an element, a response or a state. Do not sleep for a fixed time.

## Install

17. **Commit the lockfile.** Keep the lockfile of the package manager in the repository. Never delete it to fix an install.
18. **Install from the lockfile only.** In an agent session and in CI, install with `npm ci`, or with the frozen-lockfile form of the package manager, such as `pnpm install --frozen-lockfile` or `yarn install --immutable`. These commands stop when the lockfile and `package.json` disagree. Change the lockfile only in a change that adds, removes or updates a dependency.
19. **Pin the package manager and Node.** Set the package manager and its version in the `packageManager` field of `package.json`, such as `"packageManager": "npm@10.9.2"`. Set the Node version in `engines`. Set `engine-strict=true` in `.npmrc`, so that an install with a wrong Node version stops.

## UI checks

`make check` is the one command that runs every check of a repo. The `strict-checks` skill gives the checks of every repo, such as the linter, the architecture rules and the secret scan. Use it for those checks. In a repo with screens, add the UI checks below to `make check`. Run `make check` before you report a change as done.

20. **Lint accessibility in the markup.** Add `eslint-plugin-jsx-a11y` with its `strict` config to the ESLint config, for each `.jsx` and `.tsx` file. In a repo with plain HTML and no JSX, use `@html-eslint`.
21. **Scan each screen with axe.** Add `@axe-core/playwright` to the browser tests. Scan each screen in each of its states, such as empty, filled, failed and with an open drawer. The test fails on each violation. axe finds what a static rule cannot see, such as low colour contrast.
22. **Lint the CSS.** Run `stylelint` with `stylelint-config-standard` on each CSS file.
23. **Set a page-speed budget.** Run Lighthouse CI (`lhci autorun`) on the built app. Assert on budgets for the sizes, the request count and the timings. Run it 3 times. Assert on the median, because one run changes with the load of the machine. Set each budget near the measured value.
24. **Compare screenshots.** Use Playwright `toHaveScreenshot()` at a phone width and a desktop width. Commit the reference screens. Make and compare them on one operating system, because they differ between systems. Set `updateSnapshots: "none"`, so that a test never writes a missing reference.
25. **Use one browser for every check.** Use the Chromium that Playwright installs. Set no `channel` in the Playwright config. Set `CHROME_PATH` for Lighthouse CI to that Chromium. If that file is missing, stop with a message, because Lighthouse CI then starts an installed Google Chrome.
26. **Fix the finding, not the rule.** Fix each finding in the code. Do not weaken a rule. Do not turn a rule off, also not with a lint directive. Add no baseline file that hides old code. Pin the version of each tool.

## Comments

Write no comments. Names and structure explain the code. If they cannot, first try to simplify the code, or move the text to the docs and humanize it.
One exception: one comment line that starts with `Why: ` and gives a reason that the code cannot show, such as an outside limit or an outside spec.
Every other comment is slop, also a doc comment, an issue number, history or an author note.
Build tags, lint directives, generated-file headers, licence headers and Rust doc comments that `clap` or `utoipa` shows to users are not comments.
The `strict-checks` smell check fails on slop in new and changed lines.
