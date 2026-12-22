# Engine demo: a freelancer's federal tax for 2026

One page that works out a simplified 2026 federal return of a US freelancer in 30 rows, with the reason for each. It asks about the cases that it does not cover, refuses them,
says why and shows no amount. A case that no question asks about can still get a wrong amount.

This is an engine demo and not tax advice. Do not use it for a real return. No tax professional has reviewed it. Nothing that a visitor types leaves the browser.

## What it shows

1. **The case.** Five amounts (receipts, expenses, estimated tax, health insurance premiums and the contribution to a SEP), and the 66 questions of the engine in groups. The questions about the premiums and about the SEP are shown only if
   that amount is not zero; for an amount of zero the page says so and answers them with no. If such an amount changes, its questions are open again. Answers that came with an example are marked until the visitor gives their own. The visitor ticks what applies, or confirms for each group that nothing applies. A group without either is unanswered, and
   then there is no result. If something in a group is ticked, the other questions of that group count as no. Such a case is refused in any event.
2. **The result.** The total tax and the balance, then the rows of the calculation, by form. Lines of Form 1040 that only repeat an amount are left out. A line opens to show the lines it uses, how the amount follows from them, and, if a tax rule of its own stands behind it, the words of the law and what is proved.
3. **A refusal.** Every reason, with the passage of the law or the form behind it.
4. **For developers.** The exact JSON request and response of the calculation on the page.

![The result for the example with health insurance and a SEP](screenshots/result-desktop-light.png)

The pictures show version 4. More pictures: [a refusal on a phone](screenshots/refusal-phone-dark.png), [the questions on a phone](screenshots/questions-phone-light.png).

Five invented people can be filled in with one click. Two are in scope, one of them with health insurance and a SEP. The other three are refused: a married person, a solo 401(k), and a high income.

## What is proved and what is not

- **Proved in Lean 4:** statements about the tax rules in `kernel/`. The Go code of the rules is printed from the same Lean definitions. A proof shows that the code matches the written rule. It does not
  show that the rule reads the law correctly, so "proved" does not mean "correct". See [`proofs/PROOF_NOTES.md`](../proofs/PROOF_NOTES.md).
- **Tested, not proved:** everything in `freelancer/`: how amounts are read, which answers are sent to the engine, how the result is shown. This Go code is written by hand; only the code in `kernel/` is printed from Lean.
- **Tested with 240 invented people that its author did not know:** 177 of 180 refused as they should be, two wrong results, 59 of 60 ordinary people served ([round 4](../bench/return/reader/README.md)).
- **Not done:** a review by a tax professional, and a test with real people.

## How it is built

| Folder | Content |
|---|---|
| `ui/` | The page, made with GoWebFrameWerks and GoWebFrameWidgets. It has no tax formula and no number from the law. It calls `tax/freelancer` and shows the lines, labels, forms and reasons that come back |
| `reasons/` | The words of the law and the theorems for the rules behind the lines, passages for two rules that have no number of their own, and the public address of each quoted file. `gen/` takes them from `explain/explain.json` and `law/MANIFEST.tsv` |
| `gen/` | Writes `reasons/reasons.json`. It fails when a rule of the list in `reasons/reasons.go` has no theorem in `explain.json` |
| `client/`, `server/` | The program for the browser, and a server that is used only while building, to write the first page |

`demo/pack` makes the exported files work in any folder of a site.

## Build and look

```
mise x -- make freelancer
mise x -- go test ./freelancer/...
```

The finished files are in `freelancer/dist/` (not in git), for example for `/provenue/freelancer/`. They must come over HTTP: browsers do not load WebAssembly from a file on the disk.
The download is about 9 MB, or 2.2 MB with gzip. Nearly all of it is the Go program. The text can be read before the program has arrived; buttons and fields work after that.

## Limits

- One tax year, one business, one person who files as single. The questions on the page say what else is left out.
- The engine relies on the answers. It cannot see whether they are true.
- State and local taxes are left out.
- The page keeps nothing. Reloading it clears the form.
