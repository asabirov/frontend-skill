# Changelog

## 0.5.0 — Unreleased

### Added

- **Property-based run.** In a repo with screens, the agent runs the browser tests at a phone, a tablet and a desktop size, then one property-based run, such as Bombadil, of at most 3 minutes. In a test drive on koin-box, this set was faster, spent fewer agent tokens and found more known bugs than the browser tests at 16 sizes. The two other proposals that the owner chose for a drive did not pass, so the skill does not get them. ([#30](https://github.com/asabirov/frontend-skill/issues/30))

### Changed

- **Shorter skill text.** The skill text is about a quarter shorter and uses plain words. Every rule and check stays the same. ([PR](https://github.com/asabirov/frontend-skill/pull/29))

## 0.4.0 — 2026-12-08

### Added

- **No comments in code.** The agent writes no comments. One comment line that starts with `Why: ` may give a reason that the code cannot show. The `strict-checks` smell check fails on other comments in new and changed lines. Rule 26 now also forbids a lint directive that turns a rule off. ([PR](https://github.com/asabirov/frontend-skill/pull/26))

## 0.3.0 — 2026-12-02

### Added

- **UI checks.** In a repo with screens, the agent adds five UI checks to `make check` and runs them. The checks are accessibility rules in the markup, an axe scan of each screen, a CSS lint, a page-speed budget and a screenshot comparison. The checks use the Chromium that Playwright installs. ([#21](https://github.com/asabirov/frontend-skill/pull/21))
- **Pointer to `strict-checks`.** The skill names the `strict-checks` skill for the checks of every repo. ([#21](https://github.com/asabirov/frontend-skill/pull/21))

## 0.2.2 — 2026-12-01

### Changed

- **Public install steps.** The README gives the public install command, the update command and the command that removes the skill. The install command installs the latest version and does not stop for a prompt. ([#9](https://github.com/asabirov/frontend-skill/pull/9), [#12](https://github.com/asabirov/frontend-skill/pull/12), [#14](https://github.com/asabirov/frontend-skill/pull/14))
- **How it works.** The README shows a diagram of how a front-end task reaches the agent and which rules apply. ([#9](https://github.com/asabirov/frontend-skill/pull/9))
- **Overlap table.** The overlap table in the README has no row for the back-end skill. ([#17](https://github.com/asabirov/frontend-skill/pull/17))

The rules in `SKILL.md` do not change.

## 0.2.1 — 2026-11-18

### Changed

- **New name of the back-end skill.** The overlap table in `README.md` names `backend` in place of `backend-architecture`. The rules of this skill do not change.

## 0.2.0 — 2026-11-12

### Added

- **Install rules.** The agent commits the lockfile and installs with `npm ci` or the frozen-lockfile form of the package manager. The agent pins the package manager in `packageManager`, pins Node in `engines` and sets `engine-strict=true` in `.npmrc`. These installs do not write the lockfile, so a different npm on the `PATH` cannot rewrite it.

## 0.1.1 — 2026-11-07

### Changed

- **The skill stands alone.** The description and the body name no other skill and link to no issue or pull request. The attribution of the adapted text moved to `NOTICE`.

## 0.1.0 — 2026-11-07

The frontend skill gives an agent rules for front-end code when it builds, changes, reviews or fixes a web front end.

### Added

- **Quality floor.** The agent writes layout code that holds at every width, keeps keyboard focus working, obeys the reduced-motion setting and gives controls accessible names.
- **CSS specificity rules.** The agent keeps selectors flat and puts section spacing in one place, so styles do not cancel each other out.
- **Component and state rules.** The agent keeps one source of truth for each value and fetches server data through one data layer.
- **Browser test rules.** The agent measures narrow widths on the served page, sets the time zone of each browser test, with UTC as the default, and takes screenshots only from a fresh build.
