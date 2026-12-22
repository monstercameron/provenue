# Demo: a small company that asks proved tax rules before it decides

You run an invented company in Miami-Dade County, Florida, from October to December 2026. You hire, set prices, buy a van, run the payroll and pay the property tax. Before each decision
the software asks the tax rules of this project, then it recommends, warns or refuses, and shows which question it asked, the words of the law and the theorem it relies on.

This is a research project, not tax advice. The company, its staff, customers and prices are invented. No tax professional has reviewed this work.

![October in light colours](screenshots/october-desktop-light.png)

More pictures: [the property tax in November](screenshots/property-tax-desktop-dark.png), [the reasons on a phone](screenshots/reasons-phone-dark.png).

## What it shows

| Decision | What the software does | How it finds out |
|---|---|---|
| Hire one more person | Recommends December. A start in October or November makes the company a "large employer" next year, which may cost $79,380 | Raises the number of full-time months one by one until the rule's answer changes |
| Set a price | Finds the lowest price that leaves the wanted amount after sales tax and both income taxes | Tries prices by halving the range. That is allowed because a theorem says that earning more never leaves the company with less |
| Buy a van | Refuses in October although the bank balance looks high enough | Plays the next months on a copy of the company |
| Pay the property tax | Recommends November and shows that the instalment plan would have cost more | Asks for the price in each month, and lowers the bill percent by percent to find where the plan wins |
| File the Florida return late | With $1 of tax due the penalty is $0.50; with nothing due it is $300 | Asks about the neighbouring amounts |
| Run the payroll | Pays the staff, sets the taxes aside, says on which day the deposit is due | Asks each payroll rule once per group of staff |

Money for taxes goes into a reserve when the tax arises. When a bill falls due, the software calculates it again and refuses to pay if the reserve does not hold exactly that amount.

## What is proved and what is not

- **Proved in Lean 4, for all inputs:** statements about the rules in `kernel/`. The Go code of the rules is printed from the same Lean definitions. Whether the law was read correctly is
  not a thing a proof can show. See [`proofs/PROOF_NOTES.md`](../proofs/PROOF_NOTES.md).
- **Tested, not proved:** everything in `demo/`. That includes which rule is asked, with which numbers, and what follows from the answer. A wrong question to a proved rule gives a wrong
  answer. [`research/notes-demo.md`](../research/notes-demo.md) lists such mistakes that were avoided or made here.
- **Neither:** the due dates come from the project's research records through package `tax`.

## How it is built

| Folder | Content |
|---|---|
| `engine/` | The company, its ledger, the decisions and the list of moves (`replay.go`). Plain Go. It has no tax formula and no number from the law. `ask.go` is the only door to the kernel: it accepts the 26 rules in its list and records every question with its answer |
| `reasons/` | The words of the law and the explanations of the theorems for those 26 rules, taken from `explain/` by `gen/` |
| `ui/` | The page, made with GoWebFrameWerks and GoWebFrameWidgets. It shows what the engine returns |
| `client/`, `server/` | The program for the browser, and a server that is used only while building, to write the first page |
| `pack/` | Makes the exported files work in any folder of a site and prints their sizes |

The browser keeps the game in its local storage, under `provenue.demo.game`. Only the moves are saved, for example `{"version":1,"moves":[{"do":"hire","month":2}]}`, never an amount that a
rule gave. Loading a game and undoing a move both start a new company and make the moves again, so every rule is asked again. A saved game with another version, or with a move that is now
refused, is dropped, and the page says so. If the browser blocks storage, the page says that the game will be lost.

A method whose name starts with `Consider` only looks. The method beside it (`Hire`, `TakeJob`, `BuyVan`, ...) acts, and it checks again before it does.

## Build and look

```
mise x -- make demo
mise x -- go test ./demo/...
```

The finished files are in `demo/dist/` (not in git). Copy them to any folder of a static site, for example `/provenue/demo/`. There is no server and the program makes no request of its own;
the browser only loads the page's own files. They must come over HTTP: opening `index.html` directly from the disk does not work, because browsers do not load WebAssembly that way.

The download is about 10.1 MB, or 2.5 MB with gzip. Nearly all of it is the Go program. The text can be read before the program has arrived; the buttons work after that.

## Limits

- Three months of one year, one company, one new employee at a time.
- Rules of 2026, with two exceptions. The possible payment for health coverage uses the amount for 2027, the year in which it would be due. The property tax put aside before November, and the
  first two payments of the instalment plan, follow the bill of 2025. What would happen in 2027 (a late return, a late property tax payment) is worked out with the law as it stood in 2026.
- If a rule is corrected later, a saved game shows the corrected amounts, without a notice.
- Everyone works full time, and nobody leaves. No customer refuses an offer or pays late.
- The company's facts do not say whether it offers health coverage. The possible payment for 2027 is due only if it does not, and only if an employee gets subsidised insurance.
- The profit is the taxable income. The van does not lower this year's tax, although in reality it could. The kernel has rules for deducting equipment, but the demo does not use them.
- Taxes that the company would have paid before October are part of the invented past. Fees, licences and tangible personal property tax are left out.
- The recommendation compares money only. It does not know why else you may want to hire someone.
