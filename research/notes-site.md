# Notes on the public site

Work of a sub-agent with its own checkout. Source: [`site/`](../site/README.md). Started 2026-12-22 11:25 (`date`). End time: see the last line.

## Decisions

| Decision | Why | Rejected |
|---|---|---|
| Render the pages in the build program itself: GoWebFrameWerks router and server-side rendering, called in process for each address | The framework's export cannot do a site under a path (below). This way needs no browser program and builds in about two seconds | `fw export`; a template engine without the framework |
| No Wasm in the site. One script of about 80 lines for light and dark, search and the filter of the diary | Pages must be readable without JavaScript. The portal's browser program is 12.9 MB before compression, for pages that only show text | The framework's browser program |
| Results are read from the Markdown and JSON files when the site is built, and a missing table, column, sentence or devlog entry stops the build | Numbers cannot go stale | A data file with copied numbers |
| `Rests(file, words)`: a page names the sentence of the repository on which its text depends | Prose goes stale too, and no number shows it | Numbers only |
| The first page begins with an account of cost and benefit that ends in "not shown yet" | That is the state of the project. The usual row of large figures would sell the number of rules | Rules and theorems first |
| The planted faults are shown as a table with a warning, without bars | `bench/mutation/RESULTS.md` says that its rows do not compare the methods. Bars side by side would compare them all the same | The bar chart of the first version of the site |
| The rerun with 0 missed faults is labelled "after repairs" and is not on the first page | The theorems were added because of the faults that got through | Showing only the latest run |
| Green for proved code and grey for the rest. Red and orange only for "nothing stops it" and "partly", always with words | The portal's three government colours are too alike for a chart | One colour for each series |
| The 20 rules that review 003 found wrong or misleading carry the reviewer's sentence on their own page | A reader who comes from a search engine sees only that page | Mentioning it only under Evidence |

## Limits of the frameworks

GoWebFrameWerks v1.20.0, GoWebFrameWidgets v0.19.0. Nothing was patched.

- `fw export --target static --ssr --base /provenue/` stops with `[FW-EXPORT] --base is not supported with --ssr: server-rendered links are root-relative`. The build program therefore writes links with the path itself.
- The same export also requires a browser build, although the pages need none.
- The navigation bar's folding menu for phones needs the browser program. We use its other mode, which wraps the links.
- The charts of the widgets library measure themselves in the browser. The bars, the timeline and the diagram of mistakes are plain SVG with lengths in percent.
- The theme sets its dark colours only through an attribute that a server or a program writes. The build adds the same colours for `prefers-color-scheme: dark`, and stops if it no longer finds them in the style sheet.
- Tables from Markdown have no names for cells on narrow screens. The build adds them, so that wide tables become lists on a phone.

## Problems

- The first complete version was written against commit `ad89d55`. While it was being checked, `main` got a repeated planted-fault run, a new experiment design and changed report columns. After the update the build stopped with 13 messages, each naming a file and what was missing. The pages were then written again where the claims had changed, not only repaired.
- **The build did not notice review 003** (half of a random sample of rules leaves out a condition). It was a new file, and no page rested on it. The site was still "correct" and left out the most important finding. A build can notice that something named has changed. It cannot notice that something new matters. Somebody has to read the first page after each new result.
- The first version drew the share of missed faults as bars, proofs against tests. Review 002 shows why that was misleading. It also said that proving had *found* the oddities in the law; most were noticed while reading and calculating.
- Numbers written as words ("two agents", "three comparisons") are not found by the test for typed numbers.
- The README says that the law-change experiment "decides". Its design says that nine pairs cannot settle the question. The site follows the design.
- The experiment's design counts 385 rules, other places 363. The difference is 22 internal helpers; the page says so.

## Checks

- `go test ./site/...`: the site is built with and without the demo and the report. Each page needs a title, a description, one first heading and the notice that this is not tax advice. No link inside the site may be broken, and no page may show a private path.
- Chrome without a window, served under `/provenue/`: all 12 kinds of page at 390 and 1280 px, light and dark. No page scrolls sideways, no script error, no missing file. The script measured widths at 360 px too, with all folded parts open. At 320 px one long line in an opened diary entry is 16 px too wide.
- By script: search on both lists, address with a search word, filter of the diary, link to a diary entry, light and dark with memory, order of the keyboard focus with a visible frame, skip link, and reading without JavaScript.
- Not checked: other browsers, a screen reader, a real phone, and the published site itself. The workflow was checked with actionlint 1.7.12 but has not run.

Ended 2026-12-22 11:50.
