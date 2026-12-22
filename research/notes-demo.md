# Notes on the business demo

Written by the agent that built `demo/`. Start: Tue Dec 22 11:24:49 AM EST 2026. End: Tue Dec 22 11:52:14 AM EST 2026. (Both from `date`. The work includes one break in which the agent's context was summarized.)

This is a research project, not tax advice. The demo runs an invented company for three months. Its decisions depend on proved rules; the decisions themselves are tested and not proved.

## The question behind the demo

The kernel answers "how much is this tax?". A business asks "should I do this now?". The demo is a test of what the proofs still give once ordinary code stands between the rule and the decision.
The short answer: the rules never failed, and every mistake found was in the choice of the question, in the numbers passed, or in the bookkeeping around it. This is one small program written by one agent, so it is an example and not a measurement.

## Mistakes in the use of rules that no proof could have caught

The theorems hold for all inputs. They say nothing about whether the caller asked the right rule about the right thing.

| Wrong use | What would have happened | What the demo does |
|---|---|---|
| Asking `MiamiDadeSalesTax` about a whole order as one single item. `tax.ComputeSale` makes this easy | The county surtax stops at $5,000 for one item. An order of 24 tables is not one item, so the customer would be charged too little tax | Asks per piece and multiplies |
| Taking the headcount of today for "50 employees" | The company would count as large this year. The law looks at the average of the year before | Adds up full-time months of the whole year. The page explains the difference |
| Using `tax.ComputeYear` for the whole company | It takes one headcount for both years, so a company that has just reached 50 would get the health coverage payment a year early | Uses `ComputeYear` only for the due dates |
| Offering the property tax instalment plan in November | The amounts are right, but the plan starts in June and can no longer be chosen | Shows the price and marks the plan as closed. The start in June is known to the engine, not to a rule |
| Adding up the unemployment tax of rounded monthly amounts | A few cents away from the tax on the total | Asks about the pay since January and takes the difference |
| Choosing the inputs of the estimated income tax payments | The rule accepts any "tax of last year". A wrong year gives a wrong payment without a warning | One function (`incomeTaxes`) chooses them. The tests would not notice a wrong year, because they take the payment from that same function |
| Using the 2026 payment for health coverage in 2027 | The amount for 2027 will differ | Said so on the page. **Correction (review 004): the 2027 amount was already in `law/`.** The rule now asks for the year, and the demo uses $3,780 |

The first four were seen while reading the rules' notes and the code of `tax/`, before they reached the engine. None was reported by a compiler, a theorem or a test.

## Bugs made and found here

| Bug | Found by | Fix |
|---|---|---|
| The sales tax bill for October also counted September: $47,530 against $23,660 in the reserve. The opening entries carried the number of the first month | The engine itself: it calculates each bill again before it pays and compares it with the reserve | Opening entries belong to the month before |
| Only the van was checked against the cash of the coming months. A job accepted after the van could push free cash below zero, because materials are paid before the customer pays | Reading the code and the result pages again. No test had tried the decisions in unusual orders | One check for hiring, jobs and the van. A new test takes the decisions in 400 random orders. The check refuses a job in 76 of them and a hire in 3 |
| The reserve for income tax could swing or become negative after "pay the rest of Florida's tax early" | Thinking through the reserve | That action was dropped. The late return is a question only |
| The explanation of an amount was calculated a second time when the reader opened it, with other inputs than the amount itself | Reading the output for income tax | The questions are recorded when the amount is booked, and those are shown |
| The van was never refused, so the demo did not show a refusal | Playing it | The invented opening cash went from $70,000 to $45,000. This number was chosen for the story |
| The page said that rules were "proved against the text of the law" | Reading it as a stranger | It now says that statements about the rules are proved, and that the reading of the law is not |
| "1 taxes were paid", "one cent less apiece" for one piece, a label that wrapped with a gap | Looking at the pages | Corrected |
| A new test rejected the label "Did $100,000 or more build up", which is a real amount from the law | The test failed | The test looks for the storage wording only |

## Decisions, and what was rejected

- **Three months of one company**, not a calculator with free inputs. A calculator shows the rules again; the portal already does that. A story has consequences. The price is that only one set of facts is seen.
- **Cliffs are found by asking the neighbouring case.** Rejected: warnings that contain the limit. A test reads the engine's source and fails on numbers that are not explained.
- **One door to the kernel** (`ask.go`) that records each question and its answer. Rejected: direct calls with a separate text for the explanation, because the two can drift apart.
- **Halving the range to find a price** in place of a formula turned around. The formula would be a tax formula written by hand. The search is allowed by the theorem `corporate_no_cliff`: more profit never leaves less after both income taxes.
- **`Consider...` plays the future on a copy.** Rejected: a forecast formula. A test compares the forecast for hiring with what then happens.
- **No proof for the engine.** It would need a model of the company in Lean, and the task was to show ordinary code over a proved kernel. "Free cash never falls below zero" and "the reserve equals the debts" would be good first theorems.
- **The first page is written while building**, so it can be read before the program arrives. Rejected: `--target github-pages`, which shows an empty page until 2.4 MB have loaded.
- **The colours of the portal are copied** into `demo/ui/theme.go`, because `web/ui` does not export them and was not to be changed. If the portal changes, the demo will not follow.

## Limits of the frameworks (GoWebFrameWerks v1.20.0, GoWebFrameWidgets v0.19.0)

Nothing in them was patched.

- `fw export --base /provenue/demo/ --ssr` stops with `[FW-EXPORT] --base is not supported with --ssr: server-rendered links are root-relative`. `demo/pack` therefore rewrites the addresses in the one exported page, and fails if the page has a form it does not know.
- `router.WithHashMode` cannot be combined with the page written while building.
- The router removes the slash at the end of the address once the program runs (`/provenue/demo/` becomes `/provenue/demo`). The demo therefore answers at any address. After a reload the host must send the reader back to the address with the slash; GitHub Pages is expected to do this for folders, but it was not tried here.
- `fw export` warns about the wildcard address and a missing 404 page. Both are harmless here.
- `fw build` warns that the program is 9.24 MiB, over its budget of 3 MiB. An empty Go program is already about 1.2 MB with gzip. `wasm-opt` was not installed on the machine, so its effect is unknown.

## What was measured

- Download: 9,834,221 bytes, 2,407,152 with gzip. The program alone is 2,377,483 with gzip.
- Browser: Chrome without a window, the files served under `/provenue/demo/` by a local file server. The main path was clicked at 1280 and 360 pixels, each in light and dark: hire, price (with a wrong entry), van refused, payroll, property tax, van bought, late return, end of year, start again. No sideways scrolling, no error in the console, no request to another host.
- Keyboard: every control on the way through October and November was reached with Tab and has a visible outline. The panel with the reasons closes with Escape and gives the focus back.
- Not checked: Firefox, Safari, a real phone, a screen reader, a slow connection, and GitHub Pages itself.

## Open points

- The van does not lower the taxable income in the demo, although equipment often can. The kernel has rules for this (`Section179Allowed`, `BonusDepreciation`), but the engine does not ask them.
- The recommendation to hire in December follows from the money alone. The law's limit is real, but advice to postpone hiring has other sides, which the demo does not weigh.

## Second round (December 22, 2026): what a person who played it found, and what else was wrong

One person played from October to the end and checked the sums by hand. The sums were right. The page around them was not.

| Problem | Why the tests missed it | What was changed |
|---|---|---|
| After a wrong entry such as `-500` in the price question, the error appeared, but the old price stayed below it with a working button "Send the offer for $8,028.99" | The tests read the page as it is first drawn. None typed into it. The browser check of the first round did enter a wrong amount, and only looked for the error message | The price and the button disappear as soon as the text is not the amount they belong to. The handler compares the text with the amount again. Hiring, van, payroll and property tax have no free entry |
| Leaving or reloading the page lost the game | Nobody had written down that it should not | The moves are saved in the browser and made again on loading. Amounts are never saved |
| A decision could not be taken back | Same | "Undo" for every kind of move, by making all the others again. "Start over" asks first, in the page |
| Running the payroll makes the profit fall from $312,000 to about $72,000 without a word | `TestBooks` checks that the books are right, and they are. Whether a reader understands them is not a thing it can see | A sentence beside the profit gives the orders not yet invoiced and the costs not yet booked. A test compares both with what the end of the month then books |
| The page said "the rules are those of 2026", but the health coverage payment uses the amount for 2027 | When review 004 changed the amount, only the number was changed. No test connected the sentence with the question that is asked | The page names the year at the hiring options, in the finding and at the end of the year, and has a paragraph on years. A test looks at the year that is asked and at the sentence |

Found while looking for more of the same kind:

| Problem | How it was found | What was changed |
|---|---|---|
| While another amount was being typed, the button still offered the price of the old one | Typing in the browser | Same as the first row above |
| A text that is not a number of months counted as "on time" in the question about the late return. No button on the page produces one | Looking for the first defect elsewhere | The engine is asked with a value that it refuses |
| The second click of a double click reached the page after it had moved, and could press another button | Reading the code: after each decision the page scrolls | Decisions within 0.4 seconds of the last one are ignored, and so is a button that was drawn before the last change |
| "Type an amount in dollars" was the answer to `-500`, to `1.005` and to a number with twenty digits | Typing them | A sentence for each case |
| The money put aside for property tax in October comes from the bill of 2025, and this was visible only after opening the reasons | Looking for amounts from other years | Said beside the bill |
| With the new saving, two tabs of one browser would have overwritten each other's game | Thinking about the saving | The page takes over the newer game, says so, and does not carry out the click |
| The new question "Start over?" did not get the keyboard focus, because it was not on the page yet when the focus was set | The browser check. The Go test had not looked at the focus | The question takes the focus when it appears, and the test looks at it |
| The words "at the 2027 amount", added in this round, made the page 9 pixels too wide on a phone of 360 pixels | The browser check | They stand on a line of their own |

The Go tests now play the page: they type, press buttons, reload with the same storage, block the storage, and use two tabs (`demo/ui/play_test.go`). They use the framework's copy of a
browser, which does not scroll and does not send the events of a real mouse, so a real browser is still needed.

A saved game follows the rules of the program that loads it. When a rule is corrected, an old game shows the corrected amounts and does not say that they changed.
