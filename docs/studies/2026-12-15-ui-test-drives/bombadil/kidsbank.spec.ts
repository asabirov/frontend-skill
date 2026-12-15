// Bombadil specification for the koin-box UI test drives.
// Recreated from the UI testing video study's `kidsbank.spec.ts`.
// It checks the three custom properties the study used, plus the
// Bombadil default properties (noHttpErrorCodes, noUncaughtExceptions,
// noUnhandledPromiseRejections, noConsoleErrors).
import { extract } from "@antithesishq/bombadil/browser";
import { always, eventually } from "@antithesishq/bombadil";
export * from "@antithesishq/bombadil/browser/defaults";

const title = extract((state) => state.document.querySelector("title")?.textContent ?? "");
const bodyText = extract((state) => state.document.body?.innerText ?? "");
const openDialogs = extract((state) => state.document.querySelectorAll("dialog[open]").length);

// Every page keeps a non-empty document title.
export const has_title = always(() => title.current.trim() !== "");

// No raw JavaScript placeholder text leaks into the page copy.
export const no_junk_text = always(
  () => !/\b(undefined|null|NaN|\[object Object\])\b/.test(bodyText.current),
);

// The page settles back to at most one open sheet.
export const settles_to_one_root = eventually(() => openDialogs.current <= 1);
