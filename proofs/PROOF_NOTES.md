<!-- Written by tools/proofnotes.py from proofs/STRATEGY.md and the comments in the Lean files. Do not edit. -->
# Notes on the proofs

This document explains what is proved about the tax rules, why those properties were chosen, how each one follows from the law, and what the proofs do not say.

## What a proof can and cannot do for tax software

A proof compares a program with a statement. It cannot compare a program with the law, because the law is English. So "proved correct" always means "proved equal to this formal reading of the law". The work
therefore has two halves, and they need different kinds of checking.

| Question | Who answers it | How it can fail |
|---|---|---|
| Does the Go code compute the formal rule, for every accepted input? | Lean, by proof | An error in Lean's kernel, in our model of Go arithmetic, in the printer or in the Go compiler |
| Is the formal rule the law? | People, helped by checks | A misread statute, a wrong number, a missing exception, an outdated source |

For the first half, Lean proves equality between two meanings of a rule's *data*: exact arithmetic, and our model of Go's arithmetic. It does not reason about Go source text. The printer that writes the Go, the checked wrapper around each function and the compiler are trusted and tested.

For the second half we use these aids. Each legal constant that the kernel exports carries a quote that a script finds in the archived law (spaces, quotation marks and soft hyphens are normalised first). Theorems name the passage they formalise. Some properties that we expect of the law are proved, which can expose a misreading. Some separately published government documents are proved to agree with each other. Some results are
compared with outside calculations, collected by an agent that reports not having read our code, and twenty of the hardest rules with programs written by an agent of another provider ([bench/hard20](../bench/hard20/README.md)).

## Why these properties

The headline theorems are of six kinds. We chose them by asking what a business loses money over; we did not measure how often each kind of error happens.

1. **Meaning.** The result is the statutory formula in exact fractions, rounded the way the law says. "To the nearest cent" is written as `Nearest t n d`: twice the amount lies within one unit of twice the
   result, with halves going up. Only one whole number satisfies that (`Nearest.unique`), so such a theorem fixes the result for the stated fraction. Whether that fraction, and that moment of rounding, are the law's is a matter of reading. Where possible the formula in the theorem is written differently from the
   program. The withholding tables, for example, are programmed as the IRS prints them (base amount plus a rate on the excess) and proved equal to a sum of slices taxed at their own rates, which is how
   Congress wrote them.
2. **Edges.** Thresholds are easy to get wrong: "over" versus "not over", a cap applied before or after a rate, an exemption used twice. For many thresholds a theorem says what happens on it and next to it. We have no list that shows all are covered.
3. **Sanity.** For many rules: the tax is not negative, does not exceed its base, or does not fall when the base grows. Published research on testing tax software (metamorphic testing) uses relations of this sort, because
   nobody has a list of right answers. Testing tries some inputs; a theorem holds for all that meet its conditions. When a property turned out to be false, the counterexample is proved instead, because it shows something about our reading of the law, or about an official table: withholding for single filers with the Step 2 box, for example, falls slightly at one point of the printed table.
4. **Conservation.** Parts add up to the whole: take-home pay plus withholding equals wages (when withholding is not larger than the wages), state part plus county part equals the tax collected, taxable amount plus tax equals the cash in the till.
   This is what bookkeeping reconciles.
5. **Agreement over time and between parts.** Payroll taxes are yearly but collected per paycheck. For Social Security and Additional Medicare withholding, year-long theorems show that any sequence of paychecks from one employer adds up to the annual amount within half a cent per
   paycheck.
6. **Agreement between documents.** Two official publications that describe the same tax must give the same number. The strongest example: the annual tables behind withholding in IRS Publication 15-T, for the standard case of one job, equal the income tax
   schedules of Revenue Procedure 2025-32 after the standard deduction, before any rounding. The statement writes the deductions as plain numbers, so it does not check every constant that the withholding rule uses.

And one property holds for every rule at once: **the calculation, done as Go does it with 64-bit numbers, neither overflows, nor divides by zero, nor differs from the mathematics**, for every input in its declared range (`go_computes_spec`).

## How a rule becomes Go

A rule is not Go code with a proof next to it. It is a piece of data in a small language defined in Lean (`Lang.lean`). That language has two meanings, both defined in Lean: exact integer arithmetic, and
arithmetic as Go performs it (64-bit numbers that wrap around, division that drops the remainder and crashes on zero). One theorem, `range_sound`, shows that whenever a simple interval check succeeds the two
meanings agree. The check is run by Lean's kernel for every rule. The tax theorems are proved about the exact meaning and therefore hold for the modelled Go meaning.

The same data is then printed as Go. The printer is not proved. A test parses the printed Go with Go's own parser and compares the calculation and the range checks with the rule, node by node, and also replays about 100,000
values computed inside Lean. The test does not look at everything: error texts, for example, are not compared.

## From rules to answers: plans

A rule says how much a tax is on an amount. Someone still has to decide which rules apply, for which period, for which place, on which amount, and how the rounded results are added. That used to be hand-written
Go, and the later bugs were all there. It is now data in Lean too (`TaxKernel/Business`), with its own theorems:

- **Periods.** Each tax used in a plan carries the period over which the law or the return settles it (one payment of wages, a quarter, a year, one sale, one document, one tax bill), with a quoted passage. An
  amount worked out for another period is marked as an estimate, and a check rejects every plan that uses an estimate for a longer period than its own.
- **Plans.** A plan lists its inputs and its steps: a value, the condition under which it applies, who pays, to whom, on which form. Its arithmetic may only add, subtract and compare; every rate and every
  rounding is inside a rule. The interval check of the rules covers plans as well, so a plan never calls a rule outside the range for which the rule was proved. Go methods are printed from the plans, and a test
  reads them back.
- **Dates.** For each return, the day that the law names and the passage that moves it off a weekend or holiday. The weekday formula is proved against counting day by day. The results are compared with tax calendars
  that the IRS and Florida publish.
- **Places.** One list of places holds every spelling that the tables use. A label belongs to one place, and an unknown label is an error.

What stays outside: whether the user's answers are true, whether the conditions of a plan are a correct reading of the law (they are written next to the citations, and some are proved equal to an independent table),
and which returns exist that no tax line of a plan points to.

## Rounding

The law often does not say how to round. Where it does, the theorem uses its words (Florida sales tax: "carried to the third decimal place", up "when the third decimal is greater than four"; proved equal to
ordinary half-up rounding of the exact amount). Where it is silent, this project rounds half a cent up, once, at the end. That is **our convention**. It follows 26 U.S.C. 6313, which binds only federal internal revenue payments and not state or county taxes. Some rules round more than once: where a form or table does so
(the Florida apportionment form), and in places by our assumption (each levy on a property tax bill, each part of a local penalty). The note of the rule says which.

## What is trusted

- Lean 4's kernel and its three standard axioms. `sorry`, extra axioms and `native_decide` are rejected by `make verify`.
- The model of Go's integer arithmetic (about 60 lines in `Lang.lean`, taken from the Go specification).
- The printer and the generated wrappers and registry, apart from what the tests check, and the Go compiler.
- The conversion of official PDF and HTML documents to text.
- The code around the kernel (`tax/`, `server/`, `web/`): what people type in and what the labels say.
- The reading of the law. The errors we found after a proof was complete were here or in the code around the kernel.

## What is not covered

Eligibility and classification questions (is this worker an employee, is this item exempt), facts (what the income is), deadlines, elections and filing procedure. The kernel takes amounts and yes/no answers as
inputs. Each record in `research/` states when a tax applies; a tax professional decides whether it does.

---

# The theorems

603 headline theorems with notes, 313 supporting lemmas, 400 shipped rules.

## The rule language and its two meanings

Source: [`proofs/TaxKernel/Lang.lean`](TaxKernel/Lang.lean)

A tax rule is a value of type `Expr`. It has two meanings:

* `eval`   : exact integer mathematics (what the law means, once rounding is spelled out);
* `evalGo` : what the Go program does, following the Go language specification: 64-bit two's-complement
             addition, subtraction and multiplication that wrap on overflow, and division that truncates
             toward zero and panics on a zero divisor.

`range_sound` proves that whenever the interval check `range` succeeds, the two meanings agree for every input
in the declared ranges. So a theorem proved about `eval` is a theorem about the Go code.

Supporting lemmas: `same_eq`, `sameL_eq`, `wrap_id`.


## Soundness: the Go program computes the mathematical rule

Source: [`proofs/TaxKernel/Sound.lean`](TaxKernel/Sound.lean)

`range_sound` is the bridge between proof and source code. It is proved once, for every possible rule.

Supporting lemmas: `fit_some`, `mul_corners`, `mul_corners'`, `mulIval_sound`, `div_sound`, `InRange.snoc`, `InRange.nil`, `InRange.cons`, `FitsAll.snoc`, `sum_bounds`, `sumGo_sound`, `range_sound`, `rangeArgs_sound`.


## Rules, statutory constants and the checks every rule must pass

Source: [`proofs/TaxKernel/Rule.lean`](TaxKernel/Rule.lean)

Supporting lemmas: `Rule.go_correct`, `Nearest.unique`.


## Shared arithmetic: rates and rounding

Source: [`proofs/TaxKernel/Common.lean`](TaxKernel/Common.lean)

Supporting lemmas: `halfUp_nearest`, `halfUp_mono`, `ceilDiv_ceil`.


## Rule families

Source: [`proofs/TaxKernel/Families.lean`](TaxKernel/Families.lean)

Many taxes have the same shape: a percentage of an amount, or so much per gallon. Each family has one constructor and one set of theorems, proved for every
possible member. They are about the arithmetic. That a member stores the rate of the law is a statement of its own, with the rate as a number (`FlatRates.lean` and next to the rules).

### Arithmetic of flat-rate taxes: the stored rate times the amount, to the nearest cent

- **Law:** none. This is a lemma about arithmetic; the citation of each member supports its rate, not this theorem.
- **Says:** for every amount, the result is the unique whole number of cents nearest to amount times the rate that the member stores, halves up.
- **Why:** one proof of the rounding covers every present and future member.
- **Limits:** it does not say that the stored rate is the legal one. A member that stores 10% where the law says 20% satisfies it too. Each member needs a statement with its own rate as a number; most are in `FlatRates.lean`.

```lean
theorem Flat.correct (f : Flat) (x : Int) : Nearest (f.rule.run [x]) (x * f.rate.value) 100000
```

### Flat-rate taxes are never negative and grow with the amount

- **Law:** none; a sanity property of any percentage tax.
- **Says:** a non-negative amount gives a non-negative tax, and a larger amount never gives a smaller tax.
- **Why:** these are the two properties published studies of tax software test for ("metamorphic" properties); here they are proved for all inputs.

```lean
theorem Flat.nonneg_mono (f : Flat) (hr : 0 ≤ f.rate.value) (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    0 ≤ f.rule.run [x] ∧ f.rule.run [x] ≤ f.rule.run [y]
```

### Splitting an invoice moves a flat-rate tax by at most one cent

- **Law:** Florida s. 212.12(10)(b) lets a dealer round per item or per invoice; other flat taxes are silent.
- **Says:** tax on a + b differs from tax on a plus tax on b by no more than one cent.
- **Why:** shows that splitting transactions is not a way to avoid (or be overcharged) tax, and quantifies the choice that Florida law leaves open.

```lean
theorem Flat.split (f : Flat) (a b : Int) :
    f.rule.run [a] + f.rule.run [b] - 1 ≤ f.rule.run [a + b] ∧ f.rule.run [a + b] ≤ f.rule.run [a] + f.rule.run [b] + 1
```

### Every per-unit tax is its rate times the quantity, to the nearest cent

- **Law:** the citation carried by each member.
- **Says:** quantity times unit rate, rounded once, halves up. Rates are held in millionths of a dollar, so rates like 18.4 cents or $1.0725 are exact.
- **Why:** rounding the unit rate itself to cents (for example 18 cents for 18.4) is a real source of error in fuel and excise software.

```lean
theorem PerUnit.correct (f : PerUnit) (x : Int) : Nearest (f.rule.run [x]) (x * f.rate.value) 10000
```

### Per-unit taxes are never negative and grow with the quantity

- **Law:** none; sanity property.
- **Says:** as for flat-rate taxes.
- **Why:** as for flat-rate taxes.

```lean
theorem PerUnit.nonneg_mono (f : PerUnit) (hr : 0 ≤ f.rate.value) (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    0 ≤ f.rule.run [x] ∧ f.rule.run [x] ≤ f.rule.run [y]
```

### "On each $100 or fraction thereof": a started hundred counts in full

- **Law:** Florida ss. 201.02(1)(a), 201.08(1) and Rule 12B-4.012(1)(a), "on each $100 or fractional part thereof".
- **Says:** the tax is the rate times the number of hundreds, where that number is the amount divided by $100 rounded up.
- **Why:** multiplying by a percentage instead (0.7% rather than 70 cents per started $100) is the standard mistake with stamp taxes; it undercharges by up to one unit rate.

```lean
theorem PerHundred.correct (f : PerHundred) (x : Int) :
    ∃ k, Ceil k x 10000 ∧ f.rule.run [x] = k * f.rate.value
```

Supporting lemmas: `Flat.eval`, `PerUnit.eval`, `PerHundred.eval`, `PerHundred.bounds`.


## Rule families with a choice

Source: [`proofs/TaxKernel/Tables.lean`](TaxKernel/Tables.lean)

Three more shapes that cover most excise taxes, local rate tables and late penalties. As in `Families.lean`, each has one set of theorems for all members.

* `Rated`: amount or quantity times a rate picked from a table by category. A rate may have several statutory parts (state part + county part + ...).
* `Late`: a percentage of the tax for each started period of lateness, up to a maximum number of periods.
* `Included`: the tax hidden in a price that includes it.

### Table-rate taxes: the chosen line's rate times the amount, to the nearest cent

- **Law:** the citations carried by each line of the table.
- **Says:** for category number n, the tax is the unique whole number of cents nearest to amount times the rate of line n, where that rate is the sum of its cited parts.
- **Why:** the two things that can go wrong with a rate table are reading the wrong line and rounding the parts separately. Both are excluded for every table at once.
- **Limits:** that the business picked the right category is outside the kernel.

```lean
theorem Rated.correct (f : Rated) (hp : 0 < f.per.value) (x : Int) (n : Nat) (h : n < f.items.length) :
    Nearest (f.rule.run [x, n]) (x * (f.items[n]).value) f.per.value
```

### Table-rate taxes are never negative and grow with the amount

- **Law:** none; sanity property.
- **Says:** in any category, a non-negative amount gives a non-negative tax and a larger amount never gives a smaller one.
- **Why:** as for flat-rate taxes.

```lean
theorem Rated.nonneg_mono (f : Rated) (hp : 0 < f.per.value) (hr : ∀ i ∈ f.items, 0 ≤ i.value) (x y s : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    0 ≤ f.rule.run [x, s] ∧ f.rule.run [x, s] ≤ f.rule.run [y, s]
```

### Late penalties: so much per started period, up to the ceiling, to the nearest cent

- **Law:** the citation carried by each member.
- **Says:** the penalty is the nearest cent to tax times the smaller of (periods × rate) and the ceiling; it is zero with no lateness, never negative, never above the ceiling, and never falls as lateness grows.
- **Why:** computing the capped percentage first and rounding once is the literal reading; adding up rounded monthly penalties would drift by up to a cent a month.

```lean
theorem Late.correct (f : Late) (hr : 0 ≤ f.rate.value) (hc : 0 ≤ f.ceiling.value) (x n m : Int) (hx : 0 ≤ x) (hn : 0 ≤ n) (hm : n ≤ m) :
    Nearest (f.rule.run [x, n]) (x * min (n * f.rate.value) f.ceiling.value) 100000 ∧ f.rule.run [x, 0] = 0 ∧ 0 ≤ f.rule.run [x, n] ∧
    2 * 100000 * f.rule.run [x, n] ≤ 2 * (x * f.ceiling.value) + 100000 ∧ f.rule.run [x, n] ≤ f.rule.run [x, m]
```

### Tax inside a price: the price less the nearest cent of price ÷ divisor

- **Law:** the citation carried by each member.
- **Says:** price minus tax is the nearest cent to price ÷ (1 + rate), so taxable amount and tax always add up to the price exactly; the tax is never negative.
- **Why:** conservation. If tax were computed as a separately rounded percentage, the two parts could miss the cash in the till by a cent.

```lean
theorem Included.correct (f : Included) (hd : 100000 ≤ f.divisor.value) (x : Int) (hx : 0 ≤ x) :
    Nearest (x - f.rule.run [x]) (x * 100000) f.divisor.value ∧ 0 ≤ f.rule.run [x]
```

### Percentage with a minimum

- **Law:** the citation carried by each member.
- **Says:** the result is the larger of the minimum and the nearest cent to amount times rate.
- **Why:** the minimum applies to the penalty, not to the base.

```lean
theorem AtLeast.correct (f : AtLeast) (x : Int) :
    ∃ t, Nearest t (x * f.rate.value) 100000 ∧ f.rule.run [x] = max f.least.value t ∧ f.least.value ≤ f.rule.run [x]
```

Supporting lemmas: `eval_sum`, `Item.eval`, `eval_pick`, `pickV_get`, `pickV_bounds`, `Rated.eval`, `Late.eval`.


## The library: every rule and constant that is shipped, and the checks that hold for all of them

Source: [`proofs/TaxKernel/Library.lean`](TaxKernel/Library.lean)

### No rule can overflow, divide by zero or leave its declared range

- **Law:** none; this is about the machine.
- **Says:** the interval check succeeds for every shipped rule on its whole input range.
- **Why:** it is the hypothesis of `Rule.go_correct`.

```lean
theorem all_safe : ∀ r ∈ Rules, r.safe = true
```

### For every shipped rule and every accepted input, the Go code computes the specified number

- **Law:** none; this is the bridge from mathematics to the program.
- **Says:** running the rule with Go's int64 semantics neither panics nor wraps, and returns the exact mathematical value.
- **Why:** every other theorem is about mathematics. This one carries them over to the source code.
- **Limits:** relies on the model of Go arithmetic in `Lang.lean`, on the printer (checked by parsing its output back) and on the Go compiler.

```lean
theorem go_computes_spec : ∀ r ∈ Rules, ∀ ρ, r.Dom ρ → evalGo ρ r.body = some (r.run ρ)
```

### Calls and constants mean what their names say

- **Law:** none.
- **Says:** whenever a rule calls another by name, the body it was proved with is the body shipped under that name; every named constant has the one value listed in `Params`; no variable is out of scope; exported functions, internal functions and constants all have different names.
- **Why:** the Go code refers to functions and constants by name, while the proofs refer to their contents. This closes the gap between the two.

```lean
theorem all_consistent :
    (∀ r ∈ Rules, r.body.scoped r.inputs.length = true ∧ (∀ c ∈ r.body.calls, ∃ q ∈ Rules, q.fn = c.1 ∧ q.body = c.2) ∧
      (∀ c ∈ r.body.csts, ∃ p ∈ Params, p.name = c.1 ∧ p.value = c.2)) ∧
    (Rules.map (·.fn)).Nodup ∧ (Rules.map (lowerFirst ·.fn) ++ Params.map (·.name)).Nodup
```

Supporting lemmas: `rules_scoped`, `calls_covered`, `constants_covered`, `names_distinct`, `all_names_distinct`.


## Federal alcohol and tobacco taxes, 2026

Source: [`proofs/TaxKernel/Federal/Alcohol.lean`](TaxKernel/Federal/Alcohol.lean)

Law: IRC 5001 (distilled spirits), 5041 (wine and hard cider), 5051 (beer), 5701 (tobacco products), 5731 and 4901(b) (tobacco occupational tax); regulations 27 CFR parts 19, 24, 25 and 40.

Spirits, beer and the wine credit have rates that depend on how much was already removed in the calendar year. The rules take the whole year's quantity. The tax for one return period is the
rule at the year-to-date quantity after the period minus the rule at the quantity before it, so that the returns of a year add up to the year's tax exactly.
The limits belong to a controlled group as a whole and must be divided among its members. For spirits the member's share is an input. The wine credit has one progression for all wine of the
producer, cider included, so the gallons removed earlier in the year are an input.

### Spirits: every proof gallon bears the rate of its place in the year, and bottling alone earns no reduced rate

- **Law:** IRC 5001(c)(1): "$2.70 per proof gallon on the first 100,000 proof gallons", "$13.34 per proof gallon on the first 22,130,000 of" (the next words are garbled in the Code itself) "proof gallons of distilled spirits to which subparagraph (A) does not apply", "which have been distilled or processed by such operation"; (c)(2) controlled groups; (c)(4) imports; (c)(5) spirits are not treated as processed "unless a process described in section 5002(a)(5)(A) (other than bottling) is performed".
- **Says:** for a business that may use a proof gallons at $2.70 and b at $13.34, the tax is the nearest cent to the sum over all hundredths of a proof gallon, each charged $2.70, $13.34 or $13.50 a gallon according to its number. For spirits that were only bottled or were imported it is the nearest cent to $13.50 × quantity, whatever the shares.
- **Why:** the sum is a literal reading of "on the first"; the formula with minimums and maximums in the program is proved equal to it for every quantity and every division of the limits in a group.
- **Limits:** how a group divides the limits, and an importer's refund, are outside the rule.

```lean
theorem spirits_correct (q a b : Nat) : Nearest (spirits.run [q, 0, a, b]) (pile (spiritsRateAt a b) q) 1000000 ∧
    (∀ k, k ≠ 0 → Nearest (spirits.run [q, k, a, b]) (q * 13500000) 1000000)
```

### Spirits thresholds: no jump at 100,000 or 22,230,000 proof gallons, only a new rate for the next gallon

- **Law:** IRC 5001(c)(1), (2), (5).
- **Says:** with the whole limits, 100,000 proof gallons cost $270,000.00 and the next one $13.34; 22,230,000 cost $295,484,200.00 and the next one $13.50. 10,000 proof gallons cost $27,000 if distilled, $135,000 if only bottled, and $133,400 for a member of a group that has used up the lowest rate elsewhere.
- **Why:** a program that applies the new rate to the whole quantity would raise the bill by about a million dollars at the first threshold, and one that gives a mere bottler the low rate collects a fifth of the tax.

```lean
theorem spirits_edges :
    spirits.run [10000000, 0, 100000, 22130000] = 27000000 ∧ spirits.run [10000100, 0, 100000, 22130000] = 27000000 + 1334 ∧ spirits.run [2223000000, 0, 100000, 22130000] = 29548420000 ∧
    spirits.run [2223000100, 0, 100000, 22130000] = 29548420000 + 1350 ∧
    spirits.run [1000000, 0, 100000, 22130000] = 2700000 ∧ spirits.run [1000000, 1, 100000, 22130000] = 13500000 ∧ spirits.run [1000000, 0, 0, 22130000] = 13340000
```

### Spirits: more is never cheaper, and the reduced rates save at most $4,620,800 a year

- **Law:** IRC 5001(c); the amount follows from it.
- **Says:** for every permitted share of the limits, the tax is never negative and never falls as quantity grows; the reduced schedule never costs more than the full rate; the saving never exceeds $4,620,800.00 and is exactly that from 22,230,000 proof gallons on for a business with the whole limits.
- **Why:** the maximum saving is what is at stake when a controlled group divides the limits, or an importer is assigned part of them.

```lean
theorem spirits_bounds (q r a b : Int) (h0 : 0 ≤ q) (h : q ≤ r) (ha : 0 ≤ a ∧ a ≤ 100000) (hb : 0 ≤ b ∧ b ≤ 22130000) :
    0 ≤ spirits.run [q, 0, a, b] ∧ spirits.run [q, 0, a, b] ≤ spirits.run [r, 0, a, b] ∧ spirits.run [q, 1, a, b] ≤ spirits.run [r, 1, a, b] ∧ spirits.run [q, 0, a, b] ≤ spirits.run [q, 1, a, b] ∧
    spirits.run [q, 1, a, b] - spirits.run [q, 0, a, b] ≤ 462080000 ∧ (2223000000 ≤ q → spirits.run [q, 1, 100000, 22130000] - spirits.run [q, 0, 100000, 22130000] = 462080000)
```

### Wine: gallons to the nearest tenth first, then the class rate, then the nearest cent

- **Law:** IRC 5041(b); 5041(d): "fractions of less than one-tenth gallon being converted to the nearest one-tenth gallon, and five-hundredths gallon being converted to the next full one-tenth gallon".
- **Says:** with T the quantity in tenths rounded that way, the tax for each of the six classes is the nearest cent to T/10 × the rate of the class; 100.05 gallons are taxed as 100.1.
- **Why:** the Code itself fixes how the quantity is rounded here; skipping that step changes the tax by up to 17 cents a removal.

```lean
theorem wine_correct (g : Int) (n : Nat) (h : n < wineItems.length) :
    (∃ T, Nearest T g 10 ∧ Nearest (wine.run [g, n]) (T * (wineItems[n]).value) 100000) ∧ wine.run [10005, n] = wine.run [10010, n] ∧ wine.run [10004, n] = wine.run [10000, n]
```

### Wine credit: every tenth of a gallon earns the credit of its place in the year, whatever kind of wine came before it

- **Law:** IRC 5041(c)(1)(A): "on the first 30,000 wine gallons of wine", which are all "produced by the producer and removed during the calendar year"; (B) replaces only the three amounts for hard cider, not the quantities.
- **Says:** let E be the tenths of a gallon already counted this year and T the tenths now, both rounded as the law requires. The credit is the nearest cent to the sum over the tenths number E to E + T - 1, each earning $1.00, 90 cents, 53.5 cents or nothing (cider: 6.2, 5.6, 3.3 cents or nothing) according to its number.
- **Why:** the literal reading of "on the first", proved equal to the program's formula for every quantity. A producer of wine and cider has one set of limits, not two.

```lean
theorem wineCredit_correct (g y : Nat) :
    ∃ T E : Nat, Nearest T g 10 ∧ Nearest E y 10 ∧ Nearest (wineCredit.run [g, 0, y]) (pile wineCreditAt (E + T) - pile wineCreditAt E) 100000 ∧
      Nearest (wineCredit.run [g, 1, y]) (pile ciderCreditAt (E + T) - pile ciderCreditAt E) 100000
```

### Wine credit thresholds: $30,000, $120,000, and a maximum of $451,700 a year

- **Law:** IRC 5041(c)(1); the totals follow from it.
- **Says:** at the start of the year the credit is $30,000 at 30,000 gallons, $120,000 at 130,000, $451,700 at 750,000 and stays there; for hard cider $1,860, $7,460 and $27,920. It never falls as quantity grows, never grows with the gallons that came before, and is zero once 750,000 gallons came before.
- **Why:** these are the largest amounts a winery can claim, so they catch a credit that keeps growing, or one that starts again for each class of wine.

```lean
theorem wineCredit_edges :
    wineCredit.run [3000000, 0, 0] = 3000000 ∧ wineCredit.run [13000000, 0, 0] = 12000000 ∧ wineCredit.run [3000000, 1, 0] = 186000 ∧ wineCredit.run [13000000, 1, 0] = 746000 ∧
    (∀ g : Int, 75000000 ≤ g → wineCredit.run [g, 0, 0] = 45170000 ∧ wineCredit.run [g, 1, 0] = 2792000) ∧
    (∀ g y : Int, 0 ≤ g → 75000000 ≤ y → wineCredit.run [g, 0, y] = 0 ∧ wineCredit.run [g, 1, y] = 0) ∧
    (∀ g j y : Int, 0 ≤ g → g ≤ j → 0 ≤ y → 0 ≤ wineCredit.run [g, 0, y] ∧ wineCredit.run [g, 0, y] ≤ wineCredit.run [j, 0, y] ∧ 0 ≤ wineCredit.run [g, 1, y] ∧ wineCredit.run [g, 1, y] ≤ wineCredit.run [j, 1, y]) ∧
    (∀ g y z : Int, 0 ≤ g → 0 ≤ y → y ≤ z → wineCredit.run [g, 0, z] ≤ wineCredit.run [g, 0, y] ∧ wineCredit.run [g, 1, z] ≤ wineCredit.run [g, 1, y])
```

### Wine after credit is never negative, never falls with quantity by more than a cent, and rounding twice costs at most a cent

- **Law:** IRC 5041(c)(2)(B): the credit works "as if the credit allowable by this subsection constituted a reduction in the rate of such tax".
- **Says:** for every class, the credit is at most the tax; the net amount is within one cent of the exact net (tax minus credit before rounding); a larger quantity costs at least as much, less one cent.
- **Why:** the tax and the credit are separate entries on the return, each rounded. This shows that the two roundings cannot turn a small tax into a refund and cannot drift.

```lean
theorem wineAfter_bounds (g j y : Int) (n : Nat) (h : n < wineItems.length) (h0 : 0 ≤ g) (hj : g ≤ j) (hy : 0 ≤ y) :
    0 ≤ wineAfter.run [g, n, y] ∧ wineAfter.run [g, n, y] ≤ wineAfter.run [j, n, y] + 1 ∧
    ∃ a b c : Int, (n < 5 → (a, b, c) = (1000000, 900000, 535000)) ∧ (n = 5 → (a, b, c) = (62000, 56000, 33000)) ∧
      let exact := halfUp.run [g, 10] * (wineItems[n]).value - creditPart (halfUp.run [y, 10]) (halfUp.run [g, 10]) a b c
      exact - 100000 ≤ 100000 * wineAfter.run [g, n, y] ∧ 100000 * wineAfter.run [g, n, y] ≤ exact + 100000
```

### What a small winery really pays: 7 cents a gallon on ordinary table wine, but only once for all its wine

- **Law:** IRC 5041(b)(1), (6) and (c)(1).
- **Says:** 30,000 gallons of still wine up to 16% cost $2,100.00 after the credit (7 cents a gallon), 30,000 gallons of hard cider $4,920.00 (16.4 cents); without the credit they cost $32,100 and $6,780. A producer that removed the cider first pays $5,100 on the still wine, because the cider has used up the first 30,000 gallons.
- **Why:** a sense check of size. The credit is 93% of the tax on table wine, so forgetting it is by far the largest possible error here. The last case shows what is lost if each class is given its own limits: $3,000.

```lean
theorem wineAfter_small : wineAfter.run [3000000, 0, 0] = 210000 ∧ wineAfter.run [3000000, 5, 0] = 492000 ∧ wine.run [3000000, 0] = 3210000 ∧ wine.run [3000000, 5] = 678000 ∧
    wineAfter.run [3000000, 0, 3000000] = 510000
```

### Beer: every barrel bears the rate of its place in the year

- **Law:** IRC 5051(a)(1)(A) and (2)(A); 27 CFR 25.163: "a fractional part of a cent will be disregarded unless it amounts to one-half cent or more".
- **Says:** the tax is the nearest cent, halves up, to the sum over all hundredths of a barrel, each charged at $3.50, $16 or $18 a barrel according to its number and the size of the brewer; an importer pays $18 throughout.
- **Why:** hundredths of a barrel are the unit in which 27 CFR 25.156(c) and 25.157 require the quantity, so no rounding of quantity is hidden here.
- **Limits:** the first 60,000 barrels of a small brewer are read as part of the first 6,000,000. A brewer below 2,000,000 barrels cannot normally reach the point where this matters.

```lean
theorem beer_correct (q : Nat) : Nearest (beer.run [q, 0]) (pile beerSmallAt q) 1000000 ∧ Nearest (beer.run [q, 1]) (pile beerLargeAt q) 1000000 ∧
    Nearest (beer.run [q, 2]) (q * 18000000) 1000000
```

### Beer thresholds: $210,000 at 60,000 barrels for a small brewer, $96,000,000 at 6,000,000 for a large one, and no jump at either

- **Law:** IRC 5051(a).
- **Says:** the tax at each limit, and the price of the next barrel: $16 after 60,000, $18 after 6,000,000. The tax is never negative and never falls as quantity grows; small ≤ large ≤ importer.
- **Why:** checks that a new rate applies only to barrels beyond the limit.

```lean
theorem beer_edges :
    beer.run [6000000, 0] = 21000000 ∧ beer.run [6000100, 0] = 21000000 + 1600 ∧ beer.run [600000000, 1] = 9600000000 ∧ beer.run [600000100, 1] = 9600000000 + 1800 ∧
    ∀ q r : Int, 0 ≤ q → q ≤ r → 0 ≤ beer.run [q, 0] ∧ beer.run [q, 0] ≤ beer.run [r, 0] ∧ beer.run [q, 1] ≤ beer.run [r, 1] ∧ beer.run [q, 2] ≤ beer.run [r, 2] ∧
      beer.run [q, 0] ≤ beer.run [q, 1] ∧ beer.run [q, 1] ≤ beer.run [q, 2]
```

### Brewing the 2,000,001st barrel costs $750,000

- **Law:** IRC 5051(a)(2)(A): the $3.50 rate is only for "a brewer who produces not more than 2,000,000 barrels of beer during the calendar year".
- **Says:** for any quantity removed of 60,000 barrels or more, the tax of a brewer above the production limit is exactly $750,000.00 higher than that of a brewer at or below it.
- **Why:** this is a true cliff in the law: the limit is on production for the whole year, and passing it takes the low rate away from barrels already taxed. A brewery near the limit needs to know the amount.

```lean
theorem beer_cliff (q : Int) (h : 6000000 ≤ q) : beer.run [q, 1] - beer.run [q, 0] = 75000000
```

### Cigarettes and small cigars: the rate per thousand, prorated to the single piece

- **Law:** IRC 5701(a)(1), (b).
- **Says:** for ordinary lengths the tax is the nearest cent to pieces × rate ÷ 1,000; exactly $50.33 for a thousand small cigarettes, $105.69 for a thousand large ones, and $10.07 for a carton of 200.
- **Why:** a pack of 20 bears $1.0066. Rounding per pack and multiplying would overcharge a truckload of 500,000 packs by $1,700, so the rule takes the total count.

```lean
theorem sticks_correct (x : Int) (n : Nat) (h : n < (stickFirst :: stickRest).length) :
    Nearest (sticks.run [x, n, 0]) (x * ((stickFirst :: stickRest)[n]).value) 10000000 ∧ sticks.run [1000, 1, 0] = 5033 ∧ sticks.run [1000, 2, 0] = 10569 ∧ sticks.run [200, 1, 0] = 1007 ∧
    500000 * sticks.run [20, 1, 0] - sticks.run [500000 * 20, 1, 0] = 170000
```

### Large cigars: 52.75% of the price, capped per cigar; the cap starts just above $763.222 per thousand

- **Law:** IRC 5701(a)(2); 27 CFR 40.21: "the percentage tax rate applies when the sale price is $763.222 or less per thousand cigars, and the flat tax rate applies when the sale price is more than $763.222".
- **Says:** the tax is the nearest cent to cigars × the smaller of 52.75% of one cigar's price and 40.26 cents; at a price of $763.22 per thousand the percentage is the smaller, from $763.23 on the cap; a thousand expensive cigars bear $402.60.
- **Why:** the regulation prints the break-even price, the statute does not. Deriving it checks the rate, the cap and the units at once.

```lean
theorem cigars_correct (n p : Int) :
    Nearest (cigars.run [n, p]) (n * min (p * 52750) (402600 * 10000)) 100000000 ∧ (p * 52750 ≤ 402600 * 10000 ↔ p ≤ 76322) ∧ cigars.run [1000, 100000] = 40260
```

### Papers and tubes: a started fifty counts in full

- **Law:** IRC 5701(c), (d): "for each 50 papers or fractional part thereof"; 27 CFR 40.351: "Tax rate for less than 50 papers is the same. The tax is not prorated."
- **Says:** the tax is the nearest cent to k × 3.15 cents (tubes 6.30), where k is the number of ordinary-length pieces divided by 50, rounded up; one paper costs as much as fifty.
- **Why:** the other tobacco taxes are prorated, this one is not.

```lean
theorem papers_correct (x : Int) :
    ∃ k, Ceil k x 50 ∧ Nearest (papers.run [x, 0, 0]) (k * 31500) 10000 ∧ Nearest (papers.run [x, 1, 0]) (k * 63000) 10000 ∧ papers.run [1, 0, 0] = papers.run [50, 0, 0]
```

### Long cigarettes, papers and tubes count by started lengths

- **Law:** IRC 5701(b)(2), (c), (d). Above 6½ inches count “each 2¾ inches, or fraction thereof” of the full length.
- **Says:** long large cigarettes use the small rate on the expanded count. Expand papers and tubes before rounding to packs of fifty.
- **Why:** crossing 6½ inches triples the count. Only large cigarettes change rate.
- **Limits:** each entry contains pieces of one length measured in hundredths of an inch. The guarded divisor is 275. The long cigarette rate converts exactly to 5033 cents per thousand.

```lean
theorem length_tax (q k length : Int) :
    sticks.run [q,k,length] =
      (let regular := (q * (if k = 0 then 50330000 else if k = 1 then 50330000 else 105690000) + 5000000) / 10000000
       if length ≤ 650 then regular else if k = 2 then (q * ((length + 274) / 275) * 5033 + 500) / 1000 else regular) ∧
    papers.run [q,k,length] =
      (let pieces := if length ≤ 650 then q else q * ((length + 274) / 275)
       ((if k = 0 then (pieces + 49) / 50 * 31500 else (pieces + 49) / 50 * 63000) + 5000) / 10000)
```

### Tobacco occupational tax: per premises, prorated by the month in the first year

- **Law:** IRC 5731(a); IRC 4901(b): "it shall be reckoned proportionately, from the first day of the month in which the liability to a special tax commenced"; 27 CFR 40.31(a).
- **Says:** the tax is the nearest cent to premises × annual amount × months ÷ 12; a full year is exactly $1,000 (or $500) per premises.
- **Why:** the firearms occupational tax in the same family of special taxes is not prorated (27 CFR 479.31), so the difference has to be explicit.
- **Limits:** no official table shows how a fraction of a cent is treated here. The rule uses the general rule of IRC 6313. Form 11-C, for wagers, drops the fraction instead.

```lean
theorem tobaccoYear_correct (n m : Int) :
    Nearest (tobaccoYear.run [n, m, 0]) (n * 100000 * m) 12 ∧ Nearest (tobaccoYear.run [n, m, 1]) (n * 50000 * m) 12 ∧
    tobaccoYear.run [n, 12, 0] = 100000 * n ∧ tobaccoYear.run [n, 12, 1] = 50000 * n
```

Supporting lemmas: `spirits_eval`, `spirits_pile`, `wine_eval`, `wineCredit_eval`, `wineCredit_pile`, `creditSum_caps`, `cap_less`, `cap_mono`, `creditPart_order`, `round_bounds`, `creditSum_step`, `netWine_bounds`, `beer_eval`, `beer_pile`, `length_examples`.


## Federal taxes on owners, corporations and payments, 2026: the second group

Source: [`proofs/TaxKernel/Federal/Business.lean`](TaxKernel/Federal/Business.lean)

Law: IRC 1(h) and 1(j)(5) (capital gains), 1411 (net investment income tax), 3101(b)(2) and 1401(b)(2) (Additional Medicare Tax liability), 55 (alternative minimum taxes),
59A (base erosion), 168(k) (bonus depreciation), 199A (business income deduction with its wage limit), 461(l) (excess business losses), 512 (exempt organizations), 1374 and 1375
(S corporations), 45B (tip credit), 3302 (unemployment credit), 3402(q) (gambling), 3509 (misclassified workers), 1441 to 1446 (payments to foreign persons), 4375 and 4376 (health plan fee),
26 CFR 31.6302-1 (deposits).

Many of these taxes start from an amount that a formula cannot find (adjusted financial statement income, recognized built-in gain, adjusted net capital gain). Such an amount is an input,
and the note of each theorem says so.

### Additional Medicare Tax for the year: 0.9% of wages and self-employment income together above one threshold, and of railroad pay above its own

- **Law:** IRC 3101(b)(2) and 1401(b)(2)(A); 1401(b)(2)(B): the self-employment threshold is "reduced (but not below zero) by the amount of wages taken into account"; Form 8959 (2026), Parts I, II and IV, for railroad pay; 1402(b)(2): self-employment income does not include net earnings of "less than $400".
- **Says:** net earnings under $400 count as zero. The statute's two separate taxes, one on wages and one on self-employment income with a threshold lowered by wages, always add up to 0.9% of (wages + self-employment income - threshold), and railroad pay adds 0.9% of what it exceeds the full threshold by; the total is to the nearest cent. The threshold is $250,000 for a joint return, $125,000 for married filing separately and $200,000 for all others. On wages of $300,000 and net earnings of $399.99 the tax is $900.00.
- **Why:** people with both a job and a business are the ones who get this wrong, by using the full threshold twice or by letting a business loss reduce wages. The floor of $400 was missing here until the fourth check of theorems against the law.
- **Limits:** the floor belongs to each person, so on a joint return the earnings of a spouse under $400 are left out before they are added. Pay from a church that opted out has a floor of its own ($100). A surviving spouse uses $200,000 here (but $250,000 for the net investment income tax). Form 8959 rounds each part; this rule rounds once.

```lean
theorem additionalMedicareLiability_correct (w s st r : Int) :
    Nearest (additionalMedicareLiability.run [w, s, st, r]) ((max 0 (w + (if s < 40000 then 0 else s) - addMedThreshold st) + max 0 (r - addMedThreshold st)) * 900) 100000 ∧
    additionalMedicareLiability.run [30000000, 39999, 0, 0] = 90000
```

### Railroad pay and wages each use the full threshold

- **Law:** Form 8959 (2026), lines 5 and 9.
- **Says:** a single person with $150,000 of ordinary wages and $150,000 of railroad pay owes nothing; with $210,000 of railroad pay alone the tax is $90.
- **Why:** adding both kinds of pay together would charge $900 in the first case.

```lean
theorem additionalMedicare_railroad : additionalMedicareLiability.run [15000000, 0, 0, 15000000] = 0 ∧ additionalMedicareLiability.run [0, 0, 0, 21000000] = 9000
```

### Two earners can owe Additional Medicare Tax although no employer withheld any

- **Law:** IRC 3102(f)(1): each employer withholds only on its own wages above $200,000; 3101(b)(2)(A): the joint threshold is $250,000.
- **Says:** a couple with two jobs paying exactly $200,000 each has nothing withheld by either employer and owes $1,350 on the joint return; a single person with one job at $200,000 owes nothing.
- **Why:** a counterexample to "it is covered by withholding". An owner who pays themselves and a spouse needs this amount in the estimated tax.

```lean
theorem additionalMedicare_two_earners : additionalMedicare.run [20000000, 0] = 0 ∧ additionalMedicareLiability.run [40000000, 0, 1, 0] = 135000 ∧
    additionalMedicareLiability.run [20000000, 0, 0, 0] = 0
```

### Net investment income tax: 3.8% of the smaller of investment income and income above the threshold

- **Law:** IRC 1411(a)(1), (a)(2), (b): "3.8 percent of the lesser of" the two amounts.
- **Says:** exactly that, to the nearest cent; the tax is never more than 3.8% of investment income (plus half a cent), and zero at or below the threshold: $250,000 joint and surviving spouse, $125,000 married separately, $200,000 other, $16,000 estates and trusts.
- **Why:** the threshold does not grow with inflation for people but does for estates and trusts, so a yearly update must change one number and not the others.
- **Limits:** which income is investment income is decided outside the kernel.

```lean
theorem netInvestment_correct (n a st : Int) :
    Nearest (netInvestment.run [n, a, st]) (min n (max 0 (a - niitThreshold st)) * 3800) 100000 ∧
    100000 * netInvestment.run [n, a, st] ≤ n * 3800 + 50000 ∧ (0 ≤ n → a ≤ niitThreshold st → netInvestment.run [n, a, st] = 0)
```

### Tax with long-term gains: ordinary income fills the brackets first, gain is stacked on top at 0%, 15% and 20%, and the ordinary tables are the ceiling

- **Law:** IRC 1(h)(1): the tax "shall not exceed the sum of" the ordinary tax on the rest and 0, 15 and 20 percent of the gain in each layer; limits from 1(j)(5) and Rev. Proc. 2025-32, sec. 4.03.
- **Says:** for taxable income t with gain g inside it, the tax is the nearest cent to the smaller of (a) the rate tables on t and (b) the rate tables on t - g plus the gain rates on the slice from t - g to t.
- **Why:** the formula here is written as a slice of income; the rule follows the subtraction steps of the statute. Their equality for every income, gain and status catches a wrong stacking order, the usual error (gain does not get the 0% rate merely because the gain itself is small).
- **Limits:** no gain from depreciated real estate (25%), collectibles or small business stock (28%); no credits.

```lean
theorem withGains_correct (t g st : Int) (hg : 0 ≤ g) (h : g ≤ t) : Nearest (withGains.run [t, g, st]) (gainsSpec t g st) 100000
```

### The gain rates never cost more than the ordinary rates, and without gain the two rules agree

- **Law:** IRC 1(h)(1), opening words: "the tax imposed by this section for such taxable year shall not exceed".
- **Says:** for every income, gain and status the tax with gains is at most the ordinary tax on the same income, and equal to it when the gain is zero.
- **Why:** gives a business owner a safe upper estimate, and ties this rule to `IndividualIncomeTax`.

```lean
theorem withGains_le_ordinary (t g st : Int) (ht : 0 ≤ t) (hg : 0 ≤ g) :
    0 ≤ withGains.run [t, g, st] ∧ withGains.run [t, g, st] ≤ individual.run [t, st] ∧ withGains.run [t, 0, st] = individual.run [t, st]
```

### More gain on top of the same other income never lowers the tax

- **Law:** IRC 1(h)(1).
- **Says:** hold ordinary taxable income fixed; if the gain grows, the tax stays equal or grows, for every status.
- **Why:** the sanity property a seller relies on when deciding how much stock to sell this year. The next theorem shows how it fails when total income is held fixed instead.

```lean
theorem withGains_mono (o g g' st : Int) (ho : 0 ≤ o) (hg : 0 ≤ g) (h : g ≤ g') : withGains.run [o + g, g, st] ≤ withGains.run [o + g', g', st]
```

### Counterexample: turning ordinary income into long-term gain can raise the tax

- **Law:** IRC 1(j)(5)(B): the 0% rate stops at $98,900 for a joint return in 2026, but the 12% bracket runs to $100,800 (Rev. Proc. 2025-32, secs. 4.01 and 4.03).
- **Says:** a couple with $200,000 of taxable income pays $26,480 when $99,200 of it is gain, and $26,537 when $101,100 is gain: $57 more because $1,900 more of the income is long-term gain.
- **Why:** "gain is always taxed no worse than ordinary income" is false in a band of $1,900 since the 2017 law cut the two limits loose from each other. The 15% rate meets the 12% bracket there.

```lean
theorem gain_can_cost_more : withGains.run [20000000, 9920000, 1] = 2648000 ∧ withGains.run [20000000, 10110000, 1] = 2653700
```

### The ceiling at the ordinary tax is not a formality: it binds in the same band

- **Law:** IRC 1(h)(1), "shall not exceed".
- **Says:** a couple with $100,800 of taxable income, $1,900 of it gain, would pay 15% ($285) on the gain by the layers alone; the ceiling holds the tax at the 12% result of the tables, $11,600.
- **Why:** software that drops the final comparison (the last line of the Qualified Dividends and Capital Gain Tax Worksheet) overcharges here by $57.

```lean
theorem gain_ceiling_binds : withGains.run [10080000, 190000, 1] = 1160000 ∧ individual.run [10080000, 1] = 1160000 ∧
    individual.run [9890000, 1] + 28500 = 1165700
```

### AMT base: income less an exemption that shrinks by 50 cents per dollar, plus the add-back for separate filers

- **Law:** IRC 55(d)(1), (d)(2) and (d)(4)(A)(ii)(IV) ("50 percent" for "25 percent"); Rev. Proc. 2025-32, sec. 4.10.
- **Says:** in half cents, the taxable excess is twice the income less max(0, 2 x exemption - income above the phase-out start), never below zero. For married filing separately, income is first increased by half of what exceeds the point where the exemption is gone, at most by the exemption.
- **Why:** the published ends of the phase-out ($1,280,400, $680,200, $640,200) are not used in the rule. The next theorem derives them.

```lean
theorem amtExcess_correct (m st : Int) : amtExcess.run [m, st] =
    max 0 (2 * m + (if st = 3 then min (2 * amtExemption 3) (max 0 (m - 64020000)) else 0) - max 0 (2 * amtExemption st - max 0 (m - amtPhaseFrom st)))
```

### The exemption disappears exactly at the income the IRS publishes

- **Law:** Rev. Proc. 2025-32, sec. 4.10, "Complete Phaseout Amount": $1,280,400 joint, $680,200 unmarried, $640,200 separate.
- **Says:** start of the phase-out plus twice the exemption equals the published end for each status.
- **Why:** checks nine published amounts and the new 50% rate against each other. At the old 25% rate the ends would be far higher, so software with last year's rate fails this.

```lean
theorem amt_phaseout_ends : amtPhaseFrom 1 + 2 * amtExemption 1 = 128040000 ∧ amtPhaseFrom 0 + 2 * amtExemption 0 = 68020000 ∧ amtPhaseFrom 2 + 2 * amtExemption 2 = 68020000 ∧
    amtPhaseFrom 3 + 2 * amtExemption 3 = 64020000
```

### Individual AMT: 26% and 28% of the base, less the regular tax, never below zero

- **Law:** IRC 55(a) and (b)(1).
- **Says:** the tax is the nearest cent to 26% of the base up to $244,500 ($122,250 separate) plus 28% of the rest, less the AMT foreign tax credit and the regular tax; it is zero whenever the regular tax is at least the minimum tax, and it never falls as income rises with the regular tax held fixed.
- **Why:** "zero when the regular tax is higher" is what makes this an alternative tax and not an extra one.
- **Limits:** no long-term gain or qualified dividends (IRC 55(b)(3) keeps their lower rates; with them this rule gives an upper bound). Refundable minimum tax credits are not covered.

```lean
theorem individualAmt_correct (m m' r c st : Int) (h : m ≤ m') :
    Nearest (individualAmt.run [m, r, c, st]) (max 0 (amtTentative m st - (r + c) * 200000)) 200000 ∧
    (amtTentative m st ≤ (r + c) * 200000 → individualAmt.run [m, r, c, st] = 0) ∧ 0 ≤ individualAmt.run [m, r, c, st] ∧
    individualAmt.run [m, r, c, st] ≤ individualAmt.run [m', r, c, st]
```

### A $10,000 increase adds $4,200 of tentative minimum tax in this joint example

- **Law:** IRC 55(b)(1)(A)(ii) and 55(d)(4)(A)(ii)(IV): 28% on a base that grows by $1.50 for each extra dollar.
- **Says:** on a 2026 joint return with zero regular tax and foreign tax credit, increasing alternative minimum taxable income from $1,100,000 to $1,110,000 adds $4,200 of tentative minimum tax.
- **Why:** the exemption drops $5,000, so the 28% rate applies to $15,000 of additional base. Actual additional tax also depends on regular tax and credits.

```lean
theorem amt_marginal_42 : individualAmt.run [111000000, 0, 0, 1] = individualAmt.run [110000000, 0, 0, 1] + 420000
```

### Up to the threshold the deduction is the simple one: wages, property and the kind of business do not matter

- **Law:** IRC 199A(a), (b)(1), (b)(2)(A), (i); (b)(3)(A): when taxable income "does not exceed the threshold amount", the deduction is computed "without regard to" the wage and property limit; (d)(3)(A): nor are service businesses excluded; (c)(2): a net loss counts in the next year.
- **Says:** when taxable income is at or below the threshold for the filing status, `QbiDeduction` equals the simple formula for every amount of wages and property and every kind of business. The formula: 20% of business income plus 20% of real estate trust and partnership income, a loss in either counting as zero, at most 20% of taxable income less capital gain, and at least $400 ($415 in 2027) if the owner takes part and the business income is $1,000 or more ($1,030 in 2027).
- **Why:** the simple formula used to be an exported rule with the threshold as a sentence beside it. With $200,000 of business income and $300,000 of taxable income it gave $40,000, although without wages and property the law allows $400. It is now only a specification, and this theorem says exactly where it holds.
- **Limits:** the statute's minimum can exceed taxable income; the caller must not let the deduction create a loss.

```lean
theorem qbi_at_threshold (q w p t g st svc act r y : Int) (h : t ≤ qbiThreshold.run [st, y]) : qbiFull.run [q, w, p, t, g, st, svc, act, r, y] = qbiSimple q t g act r y
```

### Business income deduction at any income, for a business that is not a service business: the statute's formula in one fraction

- **Law:** IRC 199A(b)(2)(B) and (b)(3)(B).
- **Says:** let L be the larger of 50% of wages and 25% of wages plus 2.5% of property, and f the fraction of the phase-in range ($150,000 joint, $75,000 other) that taxable income has passed. Before the overall limit of 20% of taxable income less gain and the 20% of real estate trust and partnership income that comes on top, the deduction is the nearest cent to 20% of business income less f times the excess of that 20% over L. All in one rounding.
- **Why:** the statute describes a reduction of a reduction. Rounding f to a few decimals first, as some worksheets do, moves the deduction by up to several dollars.
- **Limits:** one business; several businesses are combined first under 26 CFR 1.199A-1(d)(2). A loss gives nothing this year.

```lean
theorem qbi_phase_in (q w p t g st r y : Int) :
    ∃ part, Nearest part (max 0 (max 0 q * 8 * qbiW st - qbiOver t st y * max 0 (max 0 q * 8 - max (w * 20) (w * 10 + p)))) (qbiW st * 40) ∧
      qbiFull.run [q, w, p, t, g, st, 0, 0, r, y] = min (part + qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g)))
```

### Inside the range a service business counts only the part of its income, wages and property that is left, and then the same formula applies

- **Law:** IRC 199A(d)(3)(B); 26 CFR 1.199A-1(d)(2)(i): the "applicable percentage" of each item is used first.
- **Says:** with k the part of the range not yet passed, income, wages and property are each multiplied by k / range and rounded to the cent; the formula of `qbi_phase_in` is then used on the three results.
- **Why:** the reduction works twice for a service business. Applying it only once overstates the deduction of a doctor or consultant inside the range.
- **Limits:** rounding the three items to the cent first follows the order of the regulation, but is a choice of this kernel: neither source fixes the rounding. It can move the result by about one cent.

```lean
theorem qbi_service (q w p t g st r y : Int) :
    ∃ i a b part, Nearest i (max 0 q * max 0 (qbiW st - qbiOver t st y)) (qbiW st) ∧ Nearest a (w * max 0 (qbiW st - qbiOver t st y)) (qbiW st) ∧ Nearest b (p * max 0 (qbiW st - qbiOver t st y)) (qbiW st) ∧
      Nearest part (max 0 (i * 8 * qbiW st - qbiOver t st y * max 0 (i * 8 - max (a * 20) (a * 10 + b)))) (qbiW st * 40) ∧
      qbiFull.run [q, w, p, t, g, st, 1, 0, r, y] = min (part + qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g)))
```

### At the top of the range the full wage and property limit applies, and a service business gets nothing

- **Law:** IRC 199A(b)(2), (d)(3); Rev. Proc. 2025-32 with the $75,000 and $150,000 range: $553,500 joint, $276,775 separate, $276,750 other in 2026; Rev. Proc. 2026-35 prints $566,600, $283,325 and $283,300 for 2027.
- **Says:** from threshold plus range on, the deduction of an ordinary business is the nearest cent to the smaller of 20% of income and the wage and property limit (before the overall limit); the deduction for a service business is zero, so that only the part for real estate trust and partnership income is left.
- **Why:** this is the second edge of the phase-in, and agreement there shows that the fraction is not off by one dollar. The range was widened from $50,000 and $100,000 in 2026; the widths are fixed in the statute.

```lean
theorem qbi_at_top (q w p t g st r y : Int) (hq : 0 ≤ q) (hw : 0 ≤ w) (hp : 0 ≤ p) (h : qbiThreshold.run [st, y] + qbiW st ≤ t) :
    (∃ part, Nearest part (min (q * 8) (max (w * 20) (w * 10 + p))) 40 ∧ qbiFull.run [q, w, p, t, g, st, 0, 0, r, y] = min (part + qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g)))) ∧
    (∀ act, qbiFull.run [q, w, p, t, g, st, 1, act, r, y] = min (qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g))))
```

### The limits only ever reduce the deduction

- **Law:** IRC 199A(b)(2), (b)(3), (d)(3).
- **Says:** at any income, for any wages, property and kind of business, the deduction is between zero and the simple formula for the same owner, which ignores the limits.
- **Why:** gives a safe upper estimate, and shows that no combination of inputs turns the phase-in into a bonus.

```lean
theorem qbi_le_simple (q w p t g st svc act r y : Int) :
    0 ≤ qbiFull.run [q, w, p, t, g, st, svc, act, r, y] ∧ qbiFull.run [q, w, p, t, g, st, svc, act, r, y] ≤ qbiSimple q t g act r y
```

### Three amounts that a rule of this project had wrong or did not ask about

- **Law:** IRC 199A(b)(2)(B), (b)(3) (limits above the threshold); (i)(2) (the minimum needs "active" businesses); (b)(1)(B) (real estate trust dividends) with (c)(2) (a loss waits for the next year).
- **Says:** a single owner with $200,000 of business income, $300,000 of taxable income, no wages and no property gets $400, not $40,000. $1,500 of business income gives $400 if the owner takes part and $300 if not. A business loss of $5,000 beside $1,000 of real estate trust dividends gives $200.
- **Why:** the first case came from an outside check, the other two from the comparison with the blind lists of facts.

```lean
theorem qbi_examples : qbiFull.run [20000000, 0, 0, 30000000, 0, 0, 0, 1, 0, 0] = 40000 ∧ qbiSimple 20000000 30000000 0 1 0 0 = 4000000 ∧
    qbiFull.run [150000, 0, 0, 5000000, 0, 0, 0, 1, 0, 0] = 40000 ∧ qbiFull.run [150000, 0, 0, 5000000, 0, 0, 0, 0, 0, 0] = 30000 ∧
    qbiFull.run [-500000, 0, 0, 5000000, 0, 0, 0, 1, 100000, 0] = 20000
```

### The year decides the threshold: an income that is above it in 2026 is below it in 2027

- **Law:** IRC 199A(e)(2), (i)(3); Rev. Proc. 2025-32, sec. 4.26; Rev. Proc. 2026-35, sec. 3.28.
- **Says:** a single owner with $50,000 of business income, $205,000 of taxable income, no wages and no property may deduct $9,566.67 in 2026 ($9,152.11 for a service business) and $10,000 in 2027 for either kind. The smallest deduction of an active business rises from $400 to $415, and the income it needs from $1,000 to $1,030.
- **Why:** the rule once used the amounts of 2026 for every year without saying so. The third check of theorems against the law found these cases.

```lean
theorem qbi_year_examples : qbiFull.run [5000000, 0, 0, 20500000, 0, 0, 0, 0, 0, 0] = 956667 ∧ qbiFull.run [5000000, 0, 0, 20500000, 0, 0, 1, 0, 0, 0] = 915211 ∧
    qbiFull.run [5000000, 0, 0, 20500000, 0, 0, 0, 0, 0, 1] = 1000000 ∧ qbiFull.run [5000000, 0, 0, 20500000, 0, 0, 1, 0, 0, 1] = 1000000 ∧
    qbiFull.run [103000, 0, 0, 5000000, 0, 0, 0, 1, 0, 1] = 41500 ∧ qbiFull.run [102900, 0, 0, 5000000, 0, 0, 0, 1, 0, 1] = 20580
```

### The regulation's own examples come out to the dollar

- **Law:** 26 CFR 1.199A-1(c)(3), examples 1 to 3, and 1.199A-1(d)(4), examples 1 to 6.
- **Says:** income below the threshold: $16,200, $13,400 (with $7,000 of gain) and $20,000. Above the range: zero without wages or property, $250,000 from property alone, $150,000 from wages, and $376,000 where the overall limit binds. Inside the range, 60% of the way: $36,000 for an ordinary business, $14,400 for a service business.
- **Why:** official worked examples, computed with this kernel.
- **Limits:** the examples use thresholds and the $100,000 joint range of earlier years; for examples 5 and 6 taxable income was moved to the point 60% into the 2026 range. The $400 minimum did not exist then and is switched off.

```lean
theorem qbiFull_examples : qbiFull.run [10000000, 0, 0, 8100000, 0, 0, 0, 0, 0, 0] = 1620000 ∧ qbiFull.run [10000000, 0, 0, 7400000, 700000, 0, 0, 0, 0, 0] = 1340000 ∧
    qbiFull.run [10000000, 15000000, 0, 27000000, 0, 1, 0, 0, 0, 0] = 2000000 ∧ qbiFull.run [100000000, 0, 0, 98000000, 0, 0, 0, 0, 0, 0] = 0 ∧
    qbiFull.run [400000000, 0, 1000000000, 398000000, 0, 0, 0, 0, 0, 0] = 25000000 ∧ qbiFull.run [90000000, 30000000, 3000000, 88000000, 0, 0, 0, 0, 0, 0] = 15000000 ∧
    qbiFull.run [300000000, 100000000, 10000000, 188000000, 0, 0, 0, 0, 0, 0] = 37600000 ∧
    qbiFull.run [30000000, 4000000, 0, 49350000, 0, 1, 0, 0, 0, 0] = 3600000 ∧ qbiFull.run [30000000, 4000000, 0, 49350000, 0, 1, 1, 0, 0, 0] = 1440000
```

### Built-in gain is taxed once, never beyond the gain that was built in, and what low income postpones is carried forward

- **Law:** IRC 1374(c)(2) and (d)(2)(A), (B); 26 CFR 1.1374-2(a), (c): a carryover arises if the net recognized built-in gain "is equal to its taxable income limitation".
- **Says:** gain taxed so far plus this year's amount never exceeds the gain built in at conversion; the year's amount never exceeds the net gain recognized or the taxable income, and is never negative. If the amount taxed equals taxable income (zero for a loss), the rest of the gain recognized is carried to next year; if not, nothing is.
- **Why:** the carryforward in (d)(2)(B) is easy to drop, and then gain that should be taxed next year disappears. The statute alone reads as if there were always a carryover; the regulation limits it.
- **Limits:** which gains are built in, and the five-year recognition period, are for the caller.

```lean
theorem builtIn_correct (u p n t : Int) (hp : p ≤ u) :
    0 ≤ builtInRecognized.run [u, p, n, t] ∧ p + builtInRecognized.run [u, p, n, t] ≤ u ∧ builtInRecognized.run [u, p, n, t] ≤ max 0 n ∧ builtInRecognized.run [u, p, n, t] ≤ max 0 t ∧
    (builtInRecognized.run [u, p, n, t] = max 0 t → builtInRecognized.run [u, p, n, t] + builtInCarry.run [u, p, n, t] = max 0 n) ∧
    (builtInRecognized.run [u, p, n, t] ≠ max 0 t → builtInCarry.run [u, p, n, t] = 0)
```

### No carryover when the built-in gain itself runs out first

- **Law:** 26 CFR 1.1374-2(c).
- **Says:** $10,000 recognized, $7,000 of taxable income and $5,000 of built-in gain left: $5,000 is taxed and nothing is carried forward. With $9,000 left, $7,000 is taxed and $3,000 carried.
- **Why:** this rule once carried $3,000 in the first case.

```lean
theorem builtInCarry_example : builtInRecognized.run [500000, 0, 1000000, 700000] = 500000 ∧ builtInCarry.run [500000, 0, 1000000, 700000] = 0 ∧
    builtInRecognized.run [900000, 0, 1000000, 700000] = 700000 ∧ builtInCarry.run [900000, 0, 1000000, 700000] = 300000
```

### Built-in gains tax: 21% after old losses, less old credits

- **Law:** IRC 1374(b)(1) to (3), 11(b).
- **Says:** the tax is the nearest cent to 21% of the taxed gain less loss carryforward, reduced by credits but not below zero; it is zero when there is no taxed gain.
- **Why:** losses reduce the base and credits reduce the tax. Mixing the two up changes the answer almost fivefold.

```lean
theorem builtInTax_correct (u p n t l c : Int) (hl : 0 ≤ l) (hc : 0 ≤ c) :
    ∃ x, Nearest x (max 0 (builtInRecognized.run [u, p, n, t] - l) * 21000) 100000 ∧ builtInTax.run [u, p, n, t, l, c] = max 0 (x - c) ∧
      (n ≤ 0 ∨ t ≤ 0 ∨ u ≤ p → builtInTax.run [u, p, n, t, l, c] = 0)
```

### Excess passive income: nothing up to 25% of receipts, then the statute's fraction

- **Law:** IRC 1375(b)(1)(A): net passive income times (passive income over 25 percent of gross receipts) over passive income; (b)(1)(B): at most taxable income; (b)(4): passive income is determined "by not taking into account any recognized built-in gain or loss".
- **Says:** let P be the passive income less the part that is recognized built-in gain, with P > 0, R the receipts and N the net passive income. The amount before the income limit is the nearest cent to N x (P - R/4) / P, and at most N; it is zero when P is at most a quarter of R.
- **Why:** only the excess share is taxed. Taxing all passive income once the 25% line is crossed is the usual misreading.
- **Limits:** passive amounts up to $10 million, so that the product fits. The fraction is computed exactly; Form 1120-S instructions let it be rounded.

```lean
theorem excessPassive_correct (r q n t b p : Int) (hb : p = q - b) (hr : 0 ≤ r) (hp : 0 < p) (hn : 0 ≤ n) :
    ∃ x, Nearest x (n * max 0 (4 * p - r)) (4 * p) ∧ 0 ≤ x ∧ x ≤ n ∧ excessPassive.run [r, q, n, t, b] = min (max 0 t) x ∧ (4 * p ≤ r → excessPassive.run [r, q, n, t, b] = 0)
```

### The passive income tax is 21% of the excess, and only for a company with old C corporation earnings

- **Law:** IRC 1375(a)(1): the tax applies if the S corporation has "accumulated earnings and profits at the close of such taxable year".
- **Says:** without such earnings the tax is zero whatever the income; with them it is the corporate rate on the excess.
- **Why:** most S corporations never were C corporations and owe nothing; the flag makes that explicit.
- **Limits:** the IRS may waive the tax when the old earnings are paid out soon after the mistake is found (1375(d)), and then nothing is owed. That there is no waiver is a condition of the rule.

```lean
theorem passiveTax_correct (r p n t b : Int) : passiveTax.run [r, p, n, t, b, 0] = 0 ∧ passiveTax.run [r, p, n, t, b, 1] = corporate.run [excessPassive.run [r, p, n, t, b]]
```

### Built-in gain is not taxed a second time as passive income

- **Law:** IRC 1375(b)(4): passive income is determined "by not taking into account any recognized built-in gain or loss of the S corporation for any taxable year in the recognition period". Gross receipts have no such exception.
- **Says:** receipts of $600,000, passive income of $300,000 without connected deductions, high taxable income. If $100,000 of it is recognized built-in gain, the excess is $50,000 and the tax $10,500. If none of it is, the excess is $150,000 and the tax $31,500.
- **Why:** the rule gave the second answer in both cases. The built-in gain already bears the 21% tax of `BuiltInGainsTax`, so $21,000 would have been charged twice.
- **Covers:** ExcessNetPassiveIncome, ExcessPassiveIncomeTax

```lean
theorem passive_without_builtIn : excessPassive.run [60000000, 30000000, 20000000, 90000000, 10000000] = 5000000 ∧ passiveTax.run [60000000, 30000000, 20000000, 90000000, 10000000, 1] = 1050000 ∧
    excessPassive.run [60000000, 30000000, 30000000, 90000000, 0] = 15000000 ∧ passiveTax.run [60000000, 30000000, 30000000, 90000000, 0, 1] = 3150000
```

### The $1 billion test: "exceeds" for the group, "or more" for the $100 million foreign-parent test

- **Law:** IRC 59(k)(1)(B)(i) and (ii).
- **Says:** on three-year totals, a domestic group is in when its income is above $3,000,000,000; a corporation with a foreign parent also needs $300,000,000 or more of its own.
- **Why:** the two thresholds use different words, so exactly $1 billion is out and exactly $100 million is in. Three-year totals avoid rounding an average.
- **Limits:** one test year. A corporation that met the test for any earlier year ending after 2021 stays in (59(k)(1)(A)); short years are not covered.

```lean
theorem camtTest_iff (g o : Int) : (camtTest.run [g, 0, o] = 1 ↔ 300000000000 < g) ∧ (camtTest.run [g, 1, o] = 1 ↔ 300000000000 < g ∧ 30000000000 ≤ o)
```

### Corporate minimum tax: 15% of statement income, less regular tax, never below zero

- **Law:** IRC 55(a), (b)(2)(A).
- **Says:** the tax is max(0, X - foreign credit - regular tax - base erosion tax), with X the nearest cent to 15% of positive statement income. It is zero in a loss year.
- **Why:** like the individual tax, it only fills the gap up to a minimum.
- **Limits:** only an "applicable corporation" has a tentative minimum tax at all (55(b)(2)(B)). A corporation that never met the test of `MeetsCorporateAmtIncomeTest` owes nothing; that it met the test is a condition of this rule.

```lean
theorem camt_correct (a f r b : Int) (hf : 0 ≤ f) (hr : 0 ≤ r) (hb : 0 ≤ b) :
    ∃ x, Nearest x (max 0 a * 15000) 100000 ∧ camt.run [a, f, r, b] = max 0 (x - f - r - b) ∧ (a ≤ 0 → camt.run [a, f, r, b] = 0)
```

### No corporate minimum tax unless book income is more than 1.4 times taxable income

- **Law:** IRC 11(b) and 55(b)(2)(A): 21% against 15%.
- **Says:** if 15 x statement income is at most 21 x taxable income, and no foreign credit is claimed, the minimum tax is zero.
- **Why:** a quick screen for whether the tax can matter, proved including both roundings.
- **Limits:** the regular tax is the tax before general business credits. Those credits are not subtracted first: section 38(c) limits them by the regular tax and the minimum tax together.

```lean
theorem camt_zero_when (a i : Int) (h : 15 * a ≤ 21 * i) : camt.run [a, 0, corporate.run [i], 0] = 0
```

### Base erosion tax tests: receipts of at least $500 million on average and a share of at least 3% (2% with a bank)

- **Law:** IRC 59A(e)(1)(B), (C): "at least $500,000,000" and "3 percent ... or higher".
- **Says:** the rule answers yes exactly when three-year receipts are at least $1.5 billion and benefits x 100 is at least 3 (or 2) times deductions.
- **Why:** both edges are inclusive. The share is compared by cross-multiplication, so no percentage is rounded.
- **Limits:** stated for a group with some deductions; without any, the answer is no.

```lean
theorem beatTest_iff (r b d k : Int) (hd : 0 < d) : beatTest.run [r, b, d, k] = 1 ↔ 150000000000 ≤ r ∧ d * (if k = 1 then 2 else 3) ≤ b * 100
```

### Base erosion tax: between zero and 10.5% of modified income, larger for bank groups, and blind to the research credit

- **Law:** IRC 59A(b)(1), (b)(2)(A), (b)(1)(B)(ii).
- **Says:** the tax is never negative and never above the 10.5% (11.5%) floor amount; the bank rate never gives less; if every credit is a research credit the tax is the same as with no credits.
- **Why:** the research credit is added back by the statute, so a company does not lose it through this tax. The other listed credits are protected only at 80%.
- **Limits:** modified taxable income and the credit classes are inputs. The regular tax after credits is held at zero or more, as the statute says ("but not below zero").

```lean
theorem beat_bounds (m r c re o k : Int) (hr : 0 ≤ r) (ho : 0 ≤ o) :
    0 ≤ beat.run [m, r, c, re, o, k] ∧ 100000 * beat.run [m, r, c, re, o, k] ≤ max 0 m * 11500 + 50000 ∧ beat.run [m, r, c, re, o, 0] ≤ beat.run [m, r, c, re, o, 1] ∧
    beat.run [m, r, c, c, 0, k] = beat.run [m, r, 0, 0, 0, k]
```

### At the ordinary 10.5% rate, twice taxable income is a zero-tax boundary without credits

- **Law:** IRC 59A(b)(1)(A) (10.5 percent) and 11(b) (21 percent).
- **Says:** for a group with no section 581 bank or registered securities dealer, no credits and regular tax of 21%, modified taxable income at most twice taxable income gives zero base erosion tax.
- **Why:** 10.5% is exactly half of 21%. The additional percentage point in section 59A(b)(2) changes that comparison.

```lean
theorem beat_zero_when (m i : Int) (h : m ≤ 2 * i) : beat.run [m, corporate.run [i], 0, 0, 0, 0] = 0
```

### Bonus depreciation at 100%: section 179 and bonus together are exactly the basis

- **Law:** IRC 168(k)(1)(A) "100 percent of the adjusted basis of the qualified property" for "the taxable year in which such property is placed in service"; (k)(7); Pub. L. 119-21, sec. 70301(c).
- **Says:** the bonus deduction plus the section 179 part equals the basis placed in service, so nothing is left to depreciate and nothing is deducted twice.
- **Why:** the basis must be reduced by section 179 first. Taking both on the full cost deducts up to twice the price.
- **Limits:** the year in service, the date of the contract, the kind of property and an election out are conditions of the rule. The 40% election for the first year ending after January 19, 2025 cannot apply to calendar 2026 and is left out.

```lean
theorem bonus_correct (c s : Int) (h : s ≤ c) : bonus.run [c, s] + s = c
```

### Excess business loss: at most $256,000 ($512,000 joint) of business loss offsets other income

- **Law:** IRC 461(l)(3); Rev. Proc. 2025-32, sec. 4.31.
- **Says:** the loss allowed plus the loss set aside is the whole loss, the loss allowed never exceeds the yearly amount, and a profitable year or a smaller loss sets nothing aside.
- **Why:** an owner with a bad year who still has salary or investment income owes tax that a plain subtraction would miss. The 2026 amounts are lower than those for 2025.

```lean
theorem excessLoss_correct (d i j : Int) :
    0 ≤ excessLoss.run [d, i, j] ∧ (i ≤ d → d - i - excessLoss.run [d, i, j] ≤ lossLimit j) ∧ (d - i ≤ lossLimit j → excessLoss.run [d, i, j] = 0) ∧
    (lossLimit j ≤ d - i → excessLoss.run [d, i, j] = d - i - lossLimit j)
```

### Nonprofit business tax: each business counted separately, one $1,000 deduction, 21%

- **Law:** IRC 512(a)(6)(A) (income "computed separately with respect to each such trade or business"), 512(a)(6)(C) (never less than zero for one of them), 512(b)(12), 511(a)(1).
- **Says:** the tax is the nearest cent to 21% of the sum of the positive incomes less $1,000, and zero if that sum is at most $1,000. It is never less than the tax on the combined result.
- **Why:** since 2018 a loss in one unrelated business may not shelter another. Netting them is the old rule and underpays.
- **Limits:** corporations with up to three businesses. A trust pays at trust rates. The $1,000 is taken once, after adding the businesses.

```lean
theorem ubit_correct (a b c : Int) :
    Nearest (ubit.run [a, b, c]) (max 0 (max 0 a + max 0 b + max 0 c - 100000) * 21000) 100000 ∧ (max 0 a + max 0 b + max 0 c ≤ 100000 → ubit.run [a, b, c] = 0) ∧
    corporate.run [a + b + c - 100000] ≤ ubit.run [a, b, c]
```

### Netting a loss against another business is worth real money, and is not allowed

- **Law:** IRC 512(a)(6).
- **Says:** a nonprofit with a $50,000 profit in one business and a $50,000 loss in another owes $10,290, not zero.
- **Why:** the concrete size of the error in software written before 2018.

```lean
theorem ubit_silo : ubit.run [5000000, -5000000, 0] = 1029000
```

### Tip credit: 1.45% of the tips that were not needed to reach the minimum wage, and 6.2% of the part under the wage base

- **Law:** IRC 45B(b)(1): "any tax paid by an employer under section 3111 with respect to tips", "without regard to whether such tips are reported under section 6053", to the extent the tips exceed the shortfall of wages against pay at $5.15 an hour (food and drink) or the rate in force (beauty: $7.25); IRC 3111(a), (b).
- **Says:** let C be the tips less the shortfall of wages against that hourly rate, not below zero. The credit is the nearest cent to 1.45% of C plus 6.2% of the smaller of C and u, the tips under the wage base. If all tips are under it, this is 7.65% of C. If none are, it is 1.45% of C. If wages alone reach the hourly rate, C is all the tips.
- **Why:** two rates that look wrong are right: food service uses the 2007 minimum wage by statute, and 7.65% is the line printed on Form 8846. The month in which an employee crosses the wage base needs both rates, which a yes or no question cannot give.
- **Limits:** one employee and one month. If wages are short of the hourly rate in the very month in which the wage base is crossed, the law does not say which tips fill the gap; the rule fills it with tips over the base first, so the credit is the larger of the possible readings.

```lean
theorem tipCredit_correct (t w h s u : Int) :
    Nearest (tipCredit.run [t, w, h, s, u]) (creditableTips t w h s * 1450 + min (creditableTips t w h s) (u * 100) * 6200) 10000000 ∧
    (creditableTips t w h s ≤ u * 100 → Nearest (tipCredit.run [t, w, h, s, u]) (creditableTips t w h s * 7650) 10000000) ∧
    Nearest (tipCredit.run [t, w, h, s, 0]) (creditableTips t w h s * 1450) 10000000 ∧
    ((if s = 0 then 515 else 725) * h ≤ w * 100 → 0 ≤ t → creditableTips t w h s = t * 100)
```

### The month in which the wage base is crossed: $3.93 on $100 of tips

- **Law:** IRC 45B(b)(1), 3111(a), (b).
- **Says:** an employee with 100 hours at $5.15 and $100 of tips earns the employer $7.65 if all tips are under the wage base, $3.93 if $40 are, and $1.45 if none are. With 100 hours at $2.13 and $500 of tips, $302 of tips fill the gap and the credit is $15.15.
- **Why:** the middle case can only be right if both rates are used, each on its own part.

```lean
theorem tipCredit_split : tipCredit.run [10000, 51500, 10000, 0, 10000] = 765 ∧ tipCredit.run [10000, 51500, 10000, 0, 4000] = 393 ∧ tipCredit.run [10000, 51500, 10000, 0, 0] = 145 ∧
    tipCredit.run [50000, 21300, 10000, 0, 50000] = 1515
```

### Health plan fee: average lives times the dollar rate of the plan year's end date

- **Law:** IRC 4376; Notice 2025-61 ($3.47, $3.84) and the notice in Internal Revenue Bulletin 2026-48 ($4.05).
- **Says:** the fee is the nearest cent to lives times rate for the chosen period; the rate rises from each period to the next; 100 lives in a plan year ending December 31, 2025 cost $384.
- **Why:** the fee for calendar 2025 plans is due in July 2026, so two rates are in use at any time.
- **Limits:** how the average is counted (three methods in the regulations) is outside the kernel.

```lean
theorem pcori_correct (x : Int) (n : Nat) (h : n < pcoriFee.items.length) :
    Nearest (pcoriFee.rule.run [x, n]) (x * (pcoriFee.items[n]).value) 1000000 ∧ pcoriFee.items.map Item.value = [3470000, 3840000, 4050000] ∧ pcoriFee.rule.run [10000, 1] = 38400
```

### Misclassified worker: the rates printed in Publication 15 follow from the statute, and an excused missing form does not raise them

- **Law:** IRC 3509(a) and (b) with 3101, 3102(f) and 3111; 3509(b)(1): the higher rates apply "unless such failure is due to reasonable cause and not willful neglect"; IRS Pub. 15 (2026), sec. 2: 7.44%, 1.74% and 0.18%, or 8.68%, 2.03% and 0.36%.
- **Says:** if the Forms 1099 were filed or their absence is excused, the total is the nearest cent to 1.5% of pay, plus 7.44% up to the Social Security wage base, plus 1.74% of all pay, plus 0.18% of pay above $200,000. Otherwise the four rates are 3%, 8.68%, 2.03%, 0.36%. The second total is never lower than the first, and never more than twice the first plus one cent, which rounding can add (at 4 cents of pay the totals are 0 and 1 cent).
- **Why:** the statute gives only fractions of other taxes; deriving the printed rates checks both documents. Filing a Form 1099 on time is worth the difference.
- **Limits:** one worker, one year, pay up to $100 million.

```lean
theorem misclassified_correct (w f x : Int) (hw : 0 ≤ w) :
    (f = 1 ∨ x = 1 → Nearest (misclassified.run [w, f, x]) (w * 1500 + min w 18450000 * 7440 + w * 1740 + max 0 (w - 20000000) * 180) 100000) ∧
    (¬(f = 1 ∨ x = 1) → Nearest (misclassified.run [w, f, x]) (w * 3000 + min w 18450000 * 8680 + w * 2030 + max 0 (w - 20000000) * 360) 100000) ∧
    misclassified.run [w, 1, 0] ≤ misclassified.run [w, f, x] ∧ misclassified.run [w, f, x] ≤ 2 * misclassified.run [w, 1, 0] + 1
```

### A missing Form 1099 with a good excuse: $1,068 on $10,000, not $1,371

- **Law:** IRC 3509(b)(1).
- **Says:** for pay of $10,000 the amounts are $1,068 with the forms, $1,068 without them but excused, and $1,371 otherwise.
- **Why:** this rule once raised the rates whenever the forms were missing; a check of its theorem against the law found it.

```lean
theorem misclassified_excused : misclassified.run [1000000, 1, 0] = 106800 ∧ misclassified.run [1000000, 0, 1] = 106800 ∧ misclassified.run [1000000, 0, 0] = 137100
```

### The add-on tables are the yearly standard deduction divided by the pay periods, to the nearest ten cents

- **Law:** Pub. 15-T (2026), Tables 1 and 2; Rev. Proc. 2025-32, sec. 4.14 ($16,100); Pub. 15-T Worksheet 1A line 1k ($4,300 for one old allowance).
- **Says:** for 52, 26, 24, 12, 4, 2, 1 and 260 periods, all eight amounts of Table 2 are $16,100 / periods, and all eight of Table 1 are ($16,100 - $4,300) / periods, rounded to the nearest $0.10.
- **Why:** sixteen printed amounts are explained by one number published elsewhere, so a typing error in any of them would fail the proof.

```lean
theorem alien_tables : ([52, 26, 24, 12, 4, 2, 1, 260].map fun n => 10 * halfUp.run [sdSingle.value, 10 * n]) = ([0, 1, 2, 3, 4, 5, 6, 7].map fun p => alienAddOn.run [p, 1, 1]) ∧
    ([52, 26, 24, 12, 4, 2, 1, 260].map fun n => 10 * halfUp.run [sdSingle.value - 430000, 10 * n]) = ([0, 1, 2, 3, 4, 5, 6, 7].map fun p => alienAddOn.run [p, 0, 1])
```

### What the add-on does: it cancels the standard deduction exactly

- **Law:** Pub. 15-T (2026), section 1 schedules and line 1g ($8,600); IRC 63(c)(6)(B): no standard deduction for a nonresident alien.
- **Says:** for an employee paid once a year who is single, the yearly schedule on wages plus the add-on less $8,600 is the income tax on the wages with no deduction at all.
- **Why:** shows that the odd step of adding money that was never paid is the right amount, neither more nor less.
- **Limits:** for shorter pay periods the add-on is rounded to ten cents, so equality holds to within that rounding.

```lean
theorem alien_cancels_deduction (w : Int) (hw : 0 ≤ w) : whStdSingle.run [w + alienAddOn.run [6, 1, 1] - 860000] = incomeSingle.run [w]
```

### Only daily pay multiplies the add-on by the number of days

- **Law:** Pub. 15-T (2026), Tables 1 and 2, last row: "each day of the payroll period".
- **Says:** for the seven regular periods the days input has no effect; for daily or irregular pay the amount is the daily figure times the days.
- **Why:** a leftover value in an unused field must not change a paycheck.

```lean
theorem alien_days (p f d d' : Int) : (p ≠ 7 → alienAddOn.run [p, f, d] = alienAddOn.run [p, f, d']) ∧ alienAddOn.run [7, 1, d] = 6190 * d ∧ alienAddOn.run [7, 0, d] = 4540 * d
```

### Gambling winnings: 24% of everything once winnings less the bet pass $5,000

- **Law:** IRC 3402(q)(1), (q)(3): "proceeds of more than $5,000"; 1(j)(2)(F).
- **Says:** for a lottery ticket, the tax is the nearest cent to 24% of winnings less the bet if that is above $5,000, else zero. Any other bet also needs winnings of at least 300 times the bet.
- **Why:** this is a cliff, not a bracket: one cent above $5,000 costs $1,200 of withholding on the whole amount.
- **Limits:** slot machines, keno, bingo and winners under the withholding tax for foreign persons are conditions of the rule. Whether backup withholding applies instead is not decided here.

```lean
theorem gambling_correct (w b k : Int) (_ : 0 ≤ b) :
    Nearest (gambling.run [w, b, k]) (if 500000 < w - b ∧ (k = 0 ∨ 300 * b ≤ w - b) then (w - b) * 24000 else 0) 100000
```

### Identical bets are one bet: two tickets for $3,000 each are withheld on, two bets at 100 to 1 are not

- **Law:** IRC 3402(q)(3); 26 CFR 31.3402(q)-1(c)(1)(iii)(A) "Amounts paid with respect to identical wagers are treated as paid with respect to a single wager"; example 10 of that regulation.
- **Says:** two identical $10 lottery tickets that pay $3,000.01 each give $1,435.20 of withholding, and none if each is entered alone. The regulation's $15 and $40 bets on one horse, which pay $5,500 together, give none: $5,445 is less than 300 times $55.
- **Why:** the two directions of the same trap. Entering one ticket at a time hides the first case; the second shows that adding bets also raises the odds test.

```lean
theorem gambling_identical : gambling.run [600002, 2000, 0] = 143520 ∧ gambling.run [300001, 1000, 0] = 0 ∧ gambling.run [550000, 5500, 1] = 0
```

### The gambling cliff at $5,000, and the bet rate is the fourth lowest rate in the tables

- **Law:** IRC 3402(q)(3)(A); 1(j)(2)(F): "the fourth lowest rate of tax" is read into 3402(q)(1) in place of the third.
- **Says:** $5,002 won on a $2 ticket: nothing withheld; one cent more: $1,200. The fourth rate in the 2026 single table is 24%, equal to the rate printed in Publication 505 and to the backup withholding rate.
- **Why:** section 3402(q)(1) itself still says "third lowest", which would be 22%. The archived law and the publication are tied together here.

```lean
theorem gambling_edges : gambling.run [500200, 200, 0] = 0 ∧ gambling.run [500201, 200, 0] = 120000 ∧
    (inSingle.map (·.rate.value)).reverse[3]? = some gambRate.value ∧ gambRate.value = backupRate.value
```

### FUTA line 10: the state credit shrinks by tax not paid, and by only a tenth of tax paid late

- **Law:** IRC 3302(a)(1), (a)(3) ("90 percent"), (b), (c)(1).
- **Says:** let R be 5.4% of FUTA wages less state tax paid on time and less the credit for a low state rate, not below zero. The amount added to the tax is the nearest cent to R less 90% of the state tax paid late (counted up to R). It is never negative, never more than 5.4% of wages, zero when the credit is earned in full, and smaller the more was paid.
- **Why:** paying the state late costs a tenth, not paying at all costs everything; employers often assume the reverse.
- **Limits:** one state; employers in several states add a Schedule A computation that is not covered. A bankruptcy trustee who paid late without fault gets 100% instead of 90% (3302(a)(5)); a condition of the rule excludes that case.

```lean
theorem futaAdjust_correct (w s r p l : Int) (hw : 0 ≤ w) (hs : 0 ≤ s) (hp : 0 ≤ p) (hl : 0 ≤ l) :
    Nearest (futaAdjust.run [w, s, r, p, l]) (futaMissing w s r p * 10 - min (futaMissing w s r p) (l * 100000) * 9) 1000000 ∧ 0 ≤ futaAdjust.run [w, s, r, p, l] ∧
    futaAdjust.run [w, s, r, p, l] ≤ halfUp.run [w * 5400, 100000] ∧ (futaMissing w s r p = 0 → futaAdjust.run [w, s, r, p, l] = 0) ∧
    futaAdjust.run [w, s, r, p + l, 0] ≤ futaAdjust.run [w, s, r, p, l] ∧ futaAdjust.run [w, s, r, p, l] ≤ futaAdjust.run [w, s, r, p, 0]
```

### The IRS worksheet example for line 10 comes out to the cent

- **Law:** Instructions for Form 940 (2026), Worksheet for line 10, example.
- **Says:** $21,000 of FUTA wages, $8,000 of state wages at a 4.1% rate, $100 paid on time and $78 paid late give an adjustment of $859.80.
- **Why:** official worked example.

```lean
theorem futa_irs_example : futaAdjust.run [2100000, 800000, 4100, 10000, 7800] = 85980
```

### Yearly FUTA tax lies between 0.6% and 6% of wages, and one worker at the wage base costs $42

- **Law:** IRC 3301, 3302; Form 940 lines 8 to 12.
- **Says:** whatever the state tax history, the tax is at least the nearest cent to 0.6% of FUTA wages and at most 6% (plus a cent of rounding, because the form rounds two lines). When all state tax was paid on time it equals the paycheck rule `FutaTax` for the first $7,000 of one employee.
- **Why:** gives the range of what a missed state payment can cost: ten times the normal tax.
- **Limits:** no credit reduction state (Florida is none for 2026).

```lean
theorem futaYear_bounds (w s r p l k : Int) (hw : 0 ≤ w) (hs : 0 ≤ s) (hp : 0 ≤ p) (hl : 0 ≤ l) :
    Nearest (futaYear.run [w, s, r, p, l, 0]) (w * 600) 100000 ∧ futaYear.run [w, s, r, p, l, 0] ≤ futaYear.run [w, s, r, p, l, k] ∧
    100000 * futaYear.run [w, s, r, p, l, k] ≤ w * 6000 + 100000 ∧ (w ≤ 700000 → futaYear.run [w, s, r, p, l, 0] = futa.run [w, 0, 0])
```

### Farm wages: $150 to the worker, or $2,500 for the farm, but not for the owner's child under 18

- **Law:** IRC 3121(a)(8)(B)(i) ("$150 or more") and (ii) ("equal or exceed $2,500", with the hand-harvest exception), 3121(b)(3)(A); IRS Pub. 15 (2026), section 9: wages of "a child under 18 working on a farm that is a sole proprietorship or a partnership in which each partner is a parent".
- **Says:** wages count exactly when the worker is not such a child and either got at least $150, or the farm spent at least $2,500 and the worker is not an excepted hand-harvest worker.
- **Why:** both edges are inclusive, and the hand-harvest exception switches off only the second test.
- **Limits:** the child's wages still belong in the farm's total for the $2,500 test of other workers.

```lean
theorem farmTest_iff (w f h c : Int) : farmTest.run [w, f, h, c] = 1 ↔ c ≠ 1 ∧ (15000 ≤ w ∨ (h ≠ 1 ∧ 250000 ≤ f))
```

### A child paid $200 on its parent's own farm is not covered

- **Law:** IRC 3121(b)(3)(A).
- **Says:** the flag is 0 for the child and 1 for anyone else with the same pay.
- **Why:** this rule once answered 1, because it did not ask.

```lean
theorem farmTest_child : farmTest.run [20000, 20000, 0, 1] = 0 ∧ farmTest.run [20000, 20000, 0, 0] = 1
```

### Deposit schedule: above $50,000 in the lookback period, or $100,000 on any day

- **Law:** 26 CFR 31.6302-1(b)(2), (b)(3), (c)(3); Pub. 15 (2026), sec. 11.
- **Says:** an employer is semiweekly exactly when the lookback tax is above $50,000 or a $100,000 day occurred this year or last. The publication's Rose Co. example: $51,000 is semiweekly, $48,000 is monthly.
- **Why:** $50,000.00 exactly is still monthly, while $100,000.00 exactly already triggers the other rule: the two edges go opposite ways.

```lean
theorem semiweekly_iff (l d : Int) : (semiweekly.run [l, d] = 1 ↔ 5000000 < l ∨ 10000000 ≤ d) ∧ semiweekly.run [5100000, 0] = 1 ∧ semiweekly.run [4800000, 0] = 0
```

### Next-day deposits and small quarters

- **Law:** 26 CFR 31.6302-1(c)(3) and (d), example 4; (f)(4); IRS Pub. 15 (2026), sec. 11: after a day on which $100,000 is reached, tax will "stop accumulating at the end of that day and begin to accumulate anew on the next day".
- **Says:** a next-day deposit is due exactly from $100,000 of tax built up since the deposit period began or, if later, since the day after the last day on which $100,000 was reached. The regulation's example: $115,000 on Monday is due the next business day; $30,000 more on Tuesday is not, even if Monday's tax is still unpaid. Tax may be paid with the return exactly when this quarter's or last quarter's tax is under $2,500 and no next-day deposit arose.
- **Why:** the $2,500 test looks at either of two quarters, so one good quarter protects the next. The first input used to ask for all undeposited tax of the period, which made Tuesday's $30,000 due at once; the third check of theorems against the law found that.

```lean
theorem deposit_edges (a q p f : Int) : (nextDay.run [a] = 1 ↔ 10000000 ≤ a) ∧ (withReturn.run [q, p, f] = 1 ↔ f ≠ 1 ∧ (q < 250000 ∨ p < 250000)) ∧
    nextDay.run [11500000] = 1 ∧ nextDay.run [3000000] = 0
```

### Allowed shortfall: $100 up to a $5,000 deposit, 2% above it

- **Law:** 26 CFR 31.6302-1(f)(1)(i): "the greater of $100 or 2 percent".
- **Says:** for a non-negative deposit the allowance is the larger of $100 and 2% to the nearest cent, and exactly $100 up to $5,000.
- **Why:** finds the crossover that the regulation does not state.

```lean
theorem shortfall_correct (d : Int) : (∃ t, Nearest t (d * 2000) 100000 ∧ shortfall.rule.run [d] = max 10000 t) ∧ (d ≤ 500000 → shortfall.rule.run [d] = 10000)
```

### Payments abroad: 30%, or the treaty rate if lower, 14% of a scholarship, or 4% for a foreign foundation

- **Law:** IRC 1441(a), (b), 1442(a), 1443(b).
- **Says:** the tax is the nearest cent to the payment times the rate that applies, and never more than 30%; a treaty rate typed too high has no effect, and a treaty rate has no effect unless a claim is on file.
- **Why:** the payer is liable for tax not withheld, so the default must be the full 30%.
- **Limits:** the source of the income and the exceptions of 1441(c), such as portfolio interest and income of a U.S. business, are conditions of the rule. Whether a treaty claim is valid is decided outside the kernel. The 14% for a scholarship depends on who pays it (1441(b)(2)); a business that gives one to a student who is not working for a degree withholds 30%. That is a condition too.

```lean
theorem fdap_correct (p k r : Int) (hp : 0 ≤ p) :
    Nearest (fdap.run [p, k, r]) (p * (if k = 1 then min r 30000 else if k = 2 then 4000 else if k = 3 then 14000 else 30000)) 100000 ∧ 100000 * fdap.run [p, k, r] ≤ p * 30000 + 50000
```

### Real estate bought from a foreign seller: 15%, with two cliffs for a home

- **Law:** IRC 1445(a), (b)(5), (c)(4); 26 CFR 1.1445-1(b)(3) (sellers of whom only some are foreign).
- **Says:** in an ordinary sale the tax is the nearest cent to 15% of the price, less the part of sellers who are not foreign; for the buyer's own home it is zero up to $300,000 and 10% up to $1,000,000. One cent above $300,000 costs $30,000, one cent above $1,000,000 raises the tax from $100,000 to $150,000. Which rate applies depends on the whole price, also when only a part is taxed.
- **Why:** the lower rates apply to the whole price, not to a slice, and the buyer is liable for a shortfall. The theorem once covered every sale, although a foreclosure follows its own rule; see `firpta_foreclosure`.

```lean
theorem firpta_correct (p h d o : Int) :
    Nearest (firpta.run [p, h, d, 0, o]) (max 0 (p - d) * (if h = 1 then (if p ≤ 30000000 then 0 else if p ≤ 100000000 then 10000 else 15000) else 15000)) 100000 ∧
    firpta.run [30000000, 1, 0, 0, 0] = 0 ∧ firpta.run [30000001, 1, 0, 0, 0] = 3000000 ∧ firpta.run [100000000, 1, 0, 0, 0] = 10000000 ∧ firpta.run [100000001, 1, 0, 0, 0] = 15000000
```

### In a foreclosure the buyer withholds at most what the former owner gets

- **Law:** 26 CFR 1.1445-2(d)(3)(i)(A): "the lesser of" the ordinary amount and "the entire amount, if any, determined by a court or trustee with jurisdiction over the matter, that accrues to the debtor/transferor"; "If the alternative amount is zero, no withholding is required"; (B): a deed in lieu of foreclosure.
- **Says:** in a foreclosure sale the tax is the smaller of the ordinary tax and the amount for the former owner, and for a deed in lieu of foreclosure it is zero. A property sold for $500,000 in a foreclosure: nothing is withheld if the former owner gets nothing, $20,000 if they get $20,000, and $75,000 if they get $90,000. The same price in an ordinary sale: $75,000. If a foreign and a domestic seller own half each: $37,500.
- **Why:** the rule gave $75,000 in every one of these cases. After a foreclosure the money goes to the lender, and the buyer would have paid the tax twice, once to the lender and once to the IRS.
- **Limits:** the notices to the court and the IRS, that the lender is the only secured one, that nobody gets money, and that the sale is not a way around the tax are conditions of the rule.

```lean
theorem firpta_foreclosure (p h d o : Int) :
    firpta.run [p, h, d, 1, o] = min (firpta.run [p, h, d, 0, 0]) o ∧ firpta.run [p, h, d, 2, o] = 0 ∧
    firpta.run [50000000, 0, 0, 1, 0] = 0 ∧ firpta.run [50000000, 0, 0, 1, 2000000] = 2000000 ∧ firpta.run [50000000, 0, 0, 1, 9000000] = 7500000 ∧
    firpta.run [50000000, 0, 0, 0, 0] = 7500000 ∧ firpta.run [50000000, 0, 25000000, 0, 0] = 3750000
```

### Foreign partners: 37% or 21% of income, 10% of a sale price, and the 37% is the top rate of the tables

- **Law:** IRC 1446(b)(2) ("the highest rate of tax specified in section 1" or in section 11), 1446(f)(1); Pub. 515 (2026).
- **Says:** the tax on income is the nearest cent to the partner's share times the rate for the kind of partner, and the tax on a sale the nearest cent to 10% of the amount realized. The published 37% equals the first (highest) row of all four 2026 rate tables, and the corporate rate is the constant used for corporations themselves.
- **Why:** the statute names a rate only by reference, so the proof connects the publication to the tables. Income and a sale are two rules because different people withhold, on different amounts, under different conditions.
- **Limits:** a lower rate for documented types of income, and the exceptions for a sale (affidavit, no U.S. business gain, reduced amount), are conditions of the two rules.

```lean
theorem partner_correct (x : Int) (n : Nat) (h : n < partner.items.length) :
    Nearest (partner.rule.run [x, n]) (x * (partner.items[n]).value) 100000 ∧ partner.items.map Item.value = [37000, 21000] ∧ Nearest (interestSale.rule.run [x]) (x * 10000) 100000 ∧
    ([inSingle, inMfj, inHoh, inMfs].all fun t => (t.map (·.rate.value)).foldl max 0 = partnerHigh.value) = true
```

Supporting lemmas: `ordinaryScaled_eval`, `withGains_eval`, `individualAmt_eval`, `qbiTwenty_nearest`, `qbiFrom_pos`, `qbiLeast_pos`, `qbiFull_eval`, `halfUp_exact`, `qbiW_pos`, `qbiPart_full`, `halfUp_le_part`, `beat_eval`, `futaAdjust_eval`.


## Federal excise taxes, 2026 (all except alcohol and tobacco, which are in `Alcohol.lean`)

Source: [`proofs/TaxKernel/Federal/Excise.lean`](TaxKernel/Federal/Excise.lean)

Law: chapters 31 to 39, 49, 50A and 53 of the Internal Revenue Code: fuels (4041, 4042, 4043, 4081), heavy vehicles (4051, 4071, 4481), gas guzzlers (4064), air travel and
freight (4261, 4271), telephone (4251), tanning (5000B), coal (4121), vaccines (4131), petroleum and chemicals (4611, 4661, 4681), sporting goods (4161, 4181), firearms
(5801, 5811, 5821), ships and ports (4461, 4471), foreign insurance (4371), bearer bonds (4701), cash remittances (4475) and wagers (4401, 4411).

Most of these taxes are members of the families in `Families.lean` and `Tables.lean`; the theorems written out here are about the shapes that are special to one tax, and about
agreement with figures the IRS prints. Rounding, where the statute is silent, is the general rule of IRC 6313: once, to the nearest cent, halves up.

### Fuel rates built from the Code equal the rates printed on Form 720

- **Law:** IRC 4081(a)(2)(B): the rates "shall each be increased by 0.1 cent per gallon"; Form 720 (Rev. June 2026) prints the totals.
- **Says:** for every fuel with its own line on the form, the sum of the statutory parts used by the rules is exactly the printed rate; on inland waterways the two printed lines are the two parts.
- **Why:** the 0.1 cent sits in another paragraph than the main rate, and is easily lost or added twice. Here two official sources, read separately, agree line by line.
- **Limits:** buses (IRC 4041(a)(1)(C)(iii)) and alcohol fuel made from natural gas (IRC 4041(m)) have no separate printed rate lines. The bus rate rests on the statute. Methanol and ethanol are compared with the instructions for line 79, Other fuels.

```lean
theorem fuel_rates_match_form :
    (highwayFuel.items.take 4).map Item.value = formHighway.map (·.value) ∧ (aviationFuel.items.take 5).map Item.value = formAviation.map (·.value) ∧
    (alternativeFuel.items.take 5).map Item.value = formAlternative.map (·.value) ∧
    (let road := highwayFuel.items.map Item.value
     let alt := alternativeFuel.items.map Item.value
     [road.getD 1 0, road.getD 3 0, road.getD 3 0, alt.getD 3 0, alt.getD 4 0] = formSharedFuel.map (·.value)) ∧
    (aviationFuel.items.map Item.value).getD 5 0 = formKerosene.value ∧
    (alternativeFuel.items.drop 5).map Item.value = formOtherFuel.map (·.value) ∧
    waterway.items.map Item.value = [290000, 290000 + 1000] ∧ formWaterway.map (·.value) = [290000, 1000]
```

### Gas fuels are converted to the nearest whole gallon equivalent

- **Law:** Instructions for Form 720: "10,000 gallons of LNG ÷ 1.71 = 5,848 DGE".
- **Says:** for each fuel and unit, the result is the whole number nearest to quantity ÷ (units per equivalent), halves up.
- **Why:** the tax is per equivalent, not per gallon pumped; skipping the conversion overcharges LNG by 71 percent.
- **Limits:** no rule states the rounding to whole equivalents. It is taken from the example.

```lean
theorem equivalents_nearest (q : Int) (n : Nat) (h : n < (equivFirst :: equivRest).length) :
    Nearest (equivalents.run [q, n]) (q * 100000) ((equivFirst :: equivRest)[n]).value
```

### The IRS example for liquefied natural gas, and why the order of rounding matters

- **Law:** Instructions for Form 720 (Rev. June 2026): "10,000 gallons of LNG ÷ 1.71 = 5,848 DGE x $.243 = $1,421.06 tax".
- **Says:** the two rules reproduce 5,848 and $1,421.06; multiplying first and rounding once would give $1,421.05.
- **Why:** an official example settles a rounding question that the statute leaves open.

```lean
theorem lng_example : equivalents.run [10000, 4] = 5848 ∧ alternativeTax.run [5848, 2, 0] = 142106 ∧ halfUp.run [10000 * 243000 * 100000, 171000 * 10000] = 142105
```

### Annual heavy vehicle tax: $100 plus $22 per started 1,000 pounds over 55,000, and $550 above 75,000

- **Law:** IRC 4481(a): "$100 per year plus $22 for each 1,000 pounds (or fraction thereof) in excess of 55,000 pounds", "Over 75,000 pounds | $550".
- **Says:** from 55,000 to 75,000 pounds the tax is $100 + $22 × k, where k is the excess divided by 1,000 rounded up; below 55,000 it is zero, above 75,000 it is $550.
- **Why:** "or fraction thereof" makes the 55,001st pound cost $22. Rounding down instead would undercharge almost every truck by one step.
- **Limits:** how the taxable gross weight is put together (26 CFR 41.4482(b)-1) is outside the kernel.

```lean
theorem heavyAnnual_correct (w : Int) :
    (55000 ≤ w → w ≤ 75000 → ∃ k, Ceil k (w - 55000) 1000 ∧ heavyAnnual.run [w] = 10000 + 2200 * k) ∧
    (w < 55000 → heavyAnnual.run [w] = 0) ∧ (75000 < w → heavyAnnual.run [w] = 55000)
```

### Heavy vehicle thresholds: one pound at 55,000 costs $100, the last step is $10

- **Law:** IRC 4481(a).
- **Says:** 54,999 lb pays nothing, 55,000 lb pays $100.00, 55,001 lb $122.00, 75,000 lb $540.00, 75,001 lb and everything heavier $550.00. A heavier vehicle never pays less, and nobody pays more than $550.
- **Why:** the table in the Code has two edges with different "at least / not over" wording; both are checked on the exact pound.

```lean
theorem heavyAnnual_edges :
    heavyAnnual.run [54999] = 0 ∧ heavyAnnual.run [55000] = 10000 ∧ heavyAnnual.run [55001] = 12200 ∧ heavyAnnual.run [75000] = 54000 ∧ heavyAnnual.run [75001] = 55000 ∧
    ∀ w z : Int, w ≤ z → 0 ≤ heavyAnnual.run [w] ∧ heavyAnnual.run [w] ≤ heavyAnnual.run [z] ∧ heavyAnnual.run [z] ≤ 55000
```

### Part-year heavy vehicle tax: nearest cent of twelfths; logging vehicles 75% of that with the fraction of a cent dropped

- **Law:** IRC 4481(c)(1): "the tax shall be reckoned proportionately from the first day of the month in which such use occurs"; IRC 4483(e)(1): "shall be reduced by 25 percent".
- **Says:** for m months the regular tax R is the unique whole cent nearest to annual tax × m / 12, and the logging tax is 75% of R rounded down.
- **Why:** the two roundings differ and happen in this order. See `form2290_tables` for the evidence.
- **Limits:** neither the Code nor the instructions state the rounding; it is inferred from the printed tables.

```lean
theorem heavyUse_correct (w m : Int) :
    Nearest (heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0]) (heavyAnnual.run [w] * m) 12 ∧ Floor (heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0]) (heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0] * 75000) 100000
```

### More months, or more weight, never means less heavy vehicle tax; logging never costs more

- **Law:** none; sanity property.
- **Says:** the tax is never negative, grows with the months and with the weight, and the logging tax is at most the regular tax.
- **Why:** two rounding steps in a row could in principle break the order. They do not.

```lean
theorem heavyUse_mono (w z m k : Int) (hw : w ≤ z) (h0 : 0 ≤ m) (hm : m ≤ k) :
    0 ≤ heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0] ∧ heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0] ≤ heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0] ∧ heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0] ≤ heavyUse.run [z, k, 0, 0, 0, 0, 0, 0, 0] ∧ heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0] ≤ heavyUse.run [z, k, 1, 0, 0, 0, 0, 0, 0]
```

### All 528 amounts printed by the IRS for Form 2290 are reproduced to the cent

- **Law:** Form 2290 (Rev. July 2026), page 2, and its instructions, Partial-Period Tax Tables I and II.
- **Says:** for each of the 22 weight categories, both kinds of vehicle and each of the 12 starting months, the rule gives the printed amount.
- **Why:** this is the evidence for the rounding rule. The tables were extracted from the archived text by a script, and Lean's kernel does the comparison.
- **Limits:** each category is tested at its top weight; `heavyAnnual_correct` shows that all weights of a category pay the same.

```lean
theorem form2290_tables : hvCells 0 = hvRegularTable ∧ hvCells 1 = hvLoggingTable
```

### Only one of four plausible roundings reproduces the logging table; the ordinary one misses 110 of 242 cells

- **Law:** Instructions for Form 2290, Table II; the general rule is IRC 6313.
- **Says:** of the 242 printed part-year logging amounts, rounding the exact 75% once, half up, misses 110; rounding the regular tax and then its 75%, both half up, misses 94; dropping the fraction of the exact 75% misses 44; rounding the regular tax to the cent and then dropping the fraction of its 75% misses none.
- **Why:** a program that uses the general rounding rule here is one cent off in almost half of all cases, and electronic filing compares with the table.

```lean
theorem logging_rounding_evidence :
    hvMisses (fun a m => halfUp.run [a * m * 75000, 1200000]) = 110 ∧ hvMisses (fun a m => halfUp.run [halfUp.run [a * m, 12] * 75000, 100000]) = 94 ∧
    hvMisses (fun a m => a * m * 75000 / 1200000) = 44 ∧ hvMisses (fun a m => halfUp.run [a * m, 12] * 75000 / 100000) = 0
```

### Worked examples of the highway use tax regulation

- **Law:** 26 CFR 41.4481-1(d), Examples 1 to 4; Instructions for Form 2290 (over 75,000 pounds, first used in October).
- **Says:** 56,000 lb for a year is $122; 60,000 lb from August $192.50; 70,000 lb for 3, 9 and 2 months $107.50, $322.50 and $71.67; over 75,000 lb for 9 months $412.50.
- **Why:** these are the only worked examples the government publishes for this tax. Months of ownership before a sale use the same fraction.

```lean
theorem heavy_examples : heavyUse.run [56000, 12, 0, 0, 0, 0, 0, 0, 0] = 12200 ∧ heavyUse.run [60000, 11, 0, 0, 0, 0, 0, 0, 0] = 19250 ∧ heavyUse.run [70000, 3, 0, 0, 0, 0, 0, 0, 0] = 10750 ∧ heavyUse.run [70000, 9, 0, 0, 0, 0, 0, 0, 0] = 32250 ∧
    heavyUse.run [70000, 2, 0, 0, 0, 0, 0, 0, 0] = 7167 ∧ heavyUse.run [80000, 9, 0, 0, 0, 0, 0, 0, 0] = 41250
```

### Heavy truck tax: 12% of the price, or of the price plus 4%, less the tire tax, never below zero

- **Law:** IRC 4051(a)(1): "12 percent of the amount for which the article is so sold"; 4051(d): the tire tax is "allowed as a credit". IRC 4052(b) and Publication 510, Presumptive retail sales price: "The presumed markup percentage to be used for trucks and truck-tractors is 4%."
- **Says:** let t be the nearest cent to 12% of the price, and m the nearest cent to 12.48%, which is 12% of the price plus 4%. Without the markup the tax is t minus the tire tax, with the markup m minus the tire tax, or zero if the tire tax is larger. In both cases a dollar of tire tax never saves more than a dollar. A price of $100,000 with the markup and no tire tax costs $12,480.
- **Why:** the credit is taken off the tax, not off the price. Deducting it from the price would lose 88% of it. The markup applies to some sales by a maker or importer and is easy to forget; without it the example would come out at $12,000.
- **Limits:** whether the markup applies is an input.

```lean
theorem truckSale_correct (p c : Int) (hp : 0 ≤ p) (hc : 0 ≤ c) :
    ∃ t m, Nearest t (p * 12000) 100000 ∧ Nearest m (p * 12480) 100000 ∧ truckSale.run [p, c, 0] = max 0 (t - c) ∧ truckSale.run [p, c, 1] = max 0 (m - c) ∧
      truckSale.run [p, 0, 0] = t ∧ truckSale.run [p, 0, 1] = m ∧ truckSale.run [p, 0, 0] - c ≤ truckSale.run [p, c, 0] ∧ truckSale.run [p, 0, 1] - c ≤ truckSale.run [p, c, 1] ∧
      truckSale.run [10000000, 0, 1] = 1248000
```

### Truck parts: the $1,000 allowance is a cliff, not a deduction

- **Law:** IRC 4051(b)(2)(B): no tax if the total "does not exceed $1,000"; Publication 510 example: $850 and $300 of parts, "Tax of $138 (12% of $1,150)".
- **Says:** at $1,000.00 nothing is due; at $1,000.01 the tax is $120.00; above the limit the tax is the nearest cent to 12% of the whole total; the IRS example comes out at $138.00.
- **Why:** treating the $1,000 as a deduction would charge $18 instead of $138 in the example.

```lean
theorem truckParts_correct (x : Int) :
    (x ≤ 100000 → truckParts.run [x] = 0) ∧ (100000 < x → Nearest (truckParts.run [x]) (x * 12000) 100000) ∧
    truckParts.run [100001] = 12000 ∧ truckParts.run [85000 + 30000] = 13800
```

### Tire tax: 9.45 cents (4.725) per 10 pounds of rated load above 3,500, for all tires together, to the nearest cent

- **Law:** IRC 4071(a).
- **Says:** the tax is the nearest cent to tires × (rated load − 3,500) × rate ÷ 10; a tire rated 3,500 pounds or less is free.
- **Why:** one tire's tax is usually not a whole number of cents, so rounding per tire and then multiplying would be off by up to half a cent for every tire in the shipment.
- **Limits:** proportional treatment of a partial ten is an assumption. See `tires_part_step` and `proofs/AMBIGUITIES.md`.

```lean
theorem tires_correct (n p : Int) :
    Nearest (tires.run [n, p, 0]) (n * max 0 (p - 3500) * 94500) 100000 ∧ Nearest (tires.run [n, p, 1]) (n * max 0 (p - 3500) * 47250) 100000 ∧
    (p ≤ 3500 → tires.run [n, p, 0] = 0 ∧ tires.run [n, p, 1] = 0)
```

### The open question about a part of 10 pounds is worth less than 9.45 cents a tire

- **Law:** IRC 4071(a) says "for each 10 pounds" without "or fraction thereof", unlike IRC 4481(a).
- **Says:** before rounding, taxing in proportion (this kernel) is at least the tax on completed tens of pounds and exceeds it by less than one unit rate per tire; if the load above 3,500 is a multiple of 10 the two are equal.
- **Why:** the law is silent, so the kernel shows how much the choice can matter instead of hiding it.

```lean
theorem tires_part_step (n p : Int) (hn : 0 ≤ n) (hp : 3500 ≤ p) :
    n * (10 * ((p - 3500) / 10)) * 94500 ≤ n * max 0 (p - 3500) * 94500 ∧ n * max 0 (p - 3500) * 94500 ≤ n * (10 * ((p - 3500) / 10)) * 94500 + n * 9 * 94500 ∧
    ((p - 3500) % 10 = 0 → n * (10 * ((p - 3500) / 10)) = n * max 0 (p - 3500))
```

### Gas guzzler tax: the table of the Code, at every tenth of a mile per gallon

- **Law:** IRC 4064(a); 26 CFR 48.4064-1(b)(6): fuel economy is "rounded to the nearest .1 mile per gallon".
- **Says:** the tax equals the table amount for every fuel economy; at 22.5 it is zero, at 22.4 it is $1,000; better economy never costs more; the tax is never above $7,700.
- **Why:** every line of the table begins with "at least", so each boundary value belongs to the cheaper line. Off-by-one-tenth errors cost $300 to $1,300 per car.

```lean
theorem guzzler_correct :
    (∀ t : Int, 0 ≤ t → guzzler.run [t] = guzzlerSpec t) ∧ guzzler.run [225] = 0 ∧ guzzler.run [224] = 100000 ∧ guzzler.run [125] = 640000 ∧ guzzler.run [124] = 770000 ∧
    (∀ t u : Int, 0 ≤ t → t ≤ u → 0 ≤ guzzler.run [u] ∧ guzzler.run [u] ≤ guzzler.run [t] ∧ guzzler.run [t] ≤ 770000)
```

### Domestic flights paid for and begun in 2026 cost 7.5% of the fare plus $5.30 per taxable passenger segment

- **Law:** IRC 4261(a) and (b)(1); Rev. Proc. 2025-32, sec. 4.44.
- **Says:** after taking off the exact segment tax, what is left is the nearest cent to 7.5% of the fare; the tax is never negative.
- **Why:** the segment tax is a fixed amount and is not part of the 7.5% base.

```lean
theorem airTicket_correct (fare n : Int) (hf : 0 ≤ fare) (hn : 0 ≤ n) :
    Nearest (airTicket.run [fare, n, 0, 0] - 530 * n) (fare * 7500) 100000 ∧ 0 ≤ airTicket.run [fare, n, 0, 0]
```

### The two air travel examples of the Form 720 instructions

- **Law:** Instructions for Form 720 (Rev. June 2026): "$28.60 excise tax [($240 × 7.5%) + (2 × $5.30)]"; "$149.20 excise tax [($1,000 × 7.5%) + (2 × $5.30 × 7 passengers)]".
- **Says:** the rule gives $28.60 for a $240 fare with two segments, and $149.20 for a $1,000 charter with seven passengers on two segments.
- **Why:** the charter example shows that segments are counted per passenger, not per aircraft.

```lean
theorem airTicket_examples : airTicket.run [24000, 2, 0, 0] = 2860 ∧ airTicket.run [100000, 2 * 7, 0, 0] = 14920
```

### Tanning tax inside a price: price and tax always add up

- **Law:** 26 CFR 49.5000B-1(d)(1)(i): "The total amount paid is presumed to include the tax if the tax is not separately stated"; Example 1(ii): "$1.36 ($15.00 × 10%/110%)".
- **Says:** the price less the tax is the nearest cent to price ÷ 1.10, the tax is never negative, and the regulation's example comes out at $1.36; with the tax added on top of $15.00 it is $1.50 (Example 1(i)).
- **Why:** taking 10% of the total instead would overpay the tax by a tenth.

```lean
theorem tanningIncluded_correct (x : Int) (hx : 0 ≤ x) :
    Nearest (x - tanningIncluded.run [x]) (x * 100000) 110000 ∧ 0 ≤ tanningIncluded.run [x] ∧ tanningIncluded.run [1500] = 136 ∧ tanning.rule.run [1500] = 150
```

### Coal tax: the lower of the tonnage rate and 4.4% of the price, to the nearest cent; the break is at $25.00 and $12.50 a ton

- **Law:** IRC 4121(a)(2): the tax on a ton "shall not exceed the applicable percentage" of its price; Publication 510: "Coal will be taxed at the 4.4% rate if the selling price is less than $25 a ton for underground-mined coal and less than $12.50 a ton for surface-mined coal."
- **Says:** the tax is the nearest cent to the smaller of the two exact amounts (written over the common divisor 1,000,000), and the percentage is the smaller one exactly when the price is below $25.00 (underground) or $12.50 (surface) a ton.
- **Why:** the statute does not mention $25 or $12.50. They follow from it, and the IRS states them, so this checks both the rates and the comparison.

```lean
theorem coal_correct (q p : Int) :
    Nearest (coal.run [q, p, 0]) (min (q * 1100000) (p * 44000)) 1000000 ∧ Nearest (coal.run [q, p, 1]) (min (q * 550000) (p * 44000)) 1000000 ∧
    (p * 44000 < q * 1100000 ↔ 100 * p < 2500 * q) ∧ (p * 44000 < q * 550000 ↔ 100 * p < 1250 * q)
```

### The coal example of Publication 510

- **Law:** Publication 510: "If you sell 21,000 pounds (10.5 tons) of coal from an underground mine for $525, the price per ton is $50. The tax is $1.10 × 10.5 tons ($11.55)."
- **Says:** the rule gives $11.55.
- **Why:** official example; it also shows that part tons are taxed in proportion.

```lean
theorem coal_example : coal.run [1050, 52500, 0] = 1155
```

### Vaccine tax: 75 cents per dose for each vaccine in it, with nothing to round

- **Law:** IRC 4131(b)(2): the tax on a combination "shall be the sum of the amounts for the vaccines which are so included"; Instructions for Form 720: MMR "is $2.25 (3 x $.75)".
- **Says:** the tax is 75 cents × doses × vaccines, is additive in both, and gives $2.25 for one dose of MMR.
- **Why:** charging a combination as one dose would undercharge MMR by two thirds.

```lean
theorem vaccine_correct (d e k l : Int) : vaccine.run [d, k] = 75 * (d * k) ∧ vaccine.run [d + e, k] = vaccine.run [d, k] + vaccine.run [e, k] ∧
    vaccine.run [d, k + l] = vaccine.run [d, k] + vaccine.run [d, l] ∧ vaccine.run [1, 3] = 225
```

### Petroleum tax: 18 cents a barrel, part barrels by the gallon

- **Law:** Form 6627 instructions for 2026 and Rev. Proc. 2026-35, sec. 3.49 for 2027 both give $0.18 per barrel. IRC 4612(b) bars double taxation. Under IRC 4612(a)(9) a fraction of a barrel bears "the same fraction" of the tax.
- **Says:** documented prior tax means zero additional tax. Otherwise the tax is the nearest cent to 18 cents × gallons ÷ 42, whole barrels cost exactly 18 cents each, and one more gallon never lowers the tax.
- **Why:** a gallon bears 0.43 cents, so rounding part barrels separately, or rounding barrels to two decimals, would drift.
- **Limits:** first taxable event only. Documented prior section 4611 tax removes that volume under section 4612(b). Rev. Proc. 2025-32, sec. 4.45 prints $0.27 for 2026. That figure still contains the expired 9-cent oil spill rate (IRC 4611(f)(2)); see `research/notes-excise.md`.

```lean
theorem petroleum_correct (b g prior year : Int) :
    petroleum.run [b, g, prior, year] = (if prior = 1 then 0 else ((42 * b + g) * 180000 + 210000) / 420000) ∧
    Nearest (petroleum.run [b, g, 0, year]) ((42 * b + g) * 180000) 420000 ∧ petroleum.run [b, 0, 0, year] = 18 * b ∧
    petroleum.run [b, g, 0, year] ≤ petroleum.run [b, g + 1, 0, year]
```

### Chemical exemptions depend on both the substance and its use

- **Law:** IRC 4661(b) and 4662(b), (c), (e).
- **Says:** only the listed chemicals get relief for the selected use. Otherwise apply that chemical’s per-ton rate and round once.
- **Why:** cadmium has no fuel exemption and chromite is distinct from recycled chromium.
- **Limits:** the user checks the facts of the use, proof of export, registration, corrective actions and any later diversion.
- **Covers:** SuperfundChemicalTax

```lean
theorem chemicalTax_all (q use : Int) (n : Nat) (hn : n < chemicals.items.length) :
    chemicalTax.run [q,n,use] =
      (if chemicalRelief n use = 1 then 0 else (q * (chemicals.items[n]).value + 500000) / 1000000) ∧
    chemicals.items.map Item.value =
      [9740000,9740000,9740000,9740000,9740000,9740000,6880000,9740000,9740000,9740000,9740000,5280000,
       8900000,7500000,8900000,6820000,4600000,8900000,8900000,5400000,8900000,3040000,3380000,3740000,
       8900000,3740000,7180000,7940000,580000,8460000,8280000,8900000,8900000,8900000,5700000,4240000,
       4440000,3800000,440000,560000,520000,480000]
```

### The chemicals table has 42 lines, from 44 cents to $9.74 a ton, and every line rounds correctly

- **Law:** IRC 4661(b); 4662(a)(5): a fraction of a ton bears "the same fraction" of the tax.
- **Says:** for each of the 42 chemicals the tax is the nearest cent to tons × the rate on its own line; all rates lie between $0.44 and $9.74; one ton costs exactly the printed rate.
- **Why:** a table this long invites a shifted line. Each constant is quoted together with the name of its chemical, and the same rates are printed on Form 6627.

```lean
theorem chemicals_correct (q : Int) (n : Nat) (h : n < chemicals.items.length) :
    Nearest (chemicals.rule.run [q, n]) (q * (chemicals.items[n]).value) 1000000 ∧ 440000 ≤ (chemicals.items[n]).value ∧ (chemicals.items[n]).value ≤ 9740000 ∧
    chemicals.items.length = 42 ∧ 10000 * chemicals.rule.run [100, n] = (chemicals.items[n]).value
```

### Ozone tax: pounds × ($5.35 + 45 cents for each year after 1995) × factor, rounded once

- **Law:** IRC 4681(b)(1); 4682(b).
- **Says:** for every listed chemical and every year from 1996, the tax is the nearest cent to that product (pounds in hundredths, factor in 1/100,000); in 2026 a pound of CFC-11 bears $19.30 and a pound of Halon-1301 $193.00.
- **Why:** the rate rises every year without any announcement; computing it from the statute avoids a table that goes stale.

```lean
theorem ozone_correct (p y : Int) (n : Nat) (h : n < (odcFirst :: odcRest).length) :
    Nearest (ozone.run [p, n, y]) (p * (535 + 45 * (y - 1995)) * ((odcFirst :: odcRest)[n]).value) 10000000 ∧ ozone.run [100, 0, 2026] = 1930 ∧ ozone.run [100, 6, 2026] = 19300
```

### For two chemicals the IRS prints a rate half a cent below the statute

- **Law:** IRC 4681(b)(1) against Instructions for Form 6627 (Rev. January 2026), Part IV.
- **Says:** for nine of the eleven lines, statutory base × factor for 2026 is exactly the printed rate (in millionths of a dollar); for carbon tetrachloride the statute gives $21.23 and the IRS prints $21.225, for methyl chloroform $1.93 against $1.925. On 100 pounds the difference is 50 cents.
- **Why:** the kernel follows the statute. This theorem records exactly where, and by how much, that differs from the form.

```lean
theorem ozone_printed_rates :
    (List.zipWith (fun (i : Item) (p : Param) => 1930 * i.value / 10 - p.value) (odcFirst :: odcRest) printedOzone) = [0, 0, 0, 0, 0, 0, 0, 0, 5000, 5000, 0] ∧
    ozone.run [10000, 8, 2026] = 212300 ∧ ozone.run [10000, 9, 2026] = 19300
```

### Fishing rods carry a $10 cap each. Round the sale once

- **Law:** IRC 4161(a)(1)(A) and (B) impose 10 percent up to $10 per rod or pole. Under 26 CFR 301.6313-1, "Fractional parts of a cent shall not be disregarded in the computation of taxes."
- **Says:** cap each exact tax at $10, multiply by the count and take the nearest cent, halves up. One rod reaches a rounded $10 at $99.95, but two at that price cost $19.99 in tax.
- **Why:** rounding each $90.04 rod to $9 loses 40 cents on a sale of 100.
- **Limits:** one taxable price throughout the sale. Averaging different prices can move individual rods across the cap. The rule gives a standalone sale amount, without combining sales on a return.

```lean
theorem rod_correct (p n : Int) :
    Nearest (rod.run [p, n]) (min (p * 10000) (1000 * 100000) * n) 100000 ∧
    (rod.run [p, 1] = 1000 ↔ 9995 ≤ p)
```

### Taxes per piece in whole cents are exact: air trips, arrow shafts, firearms

- **Law:** IRC 4261(c), 4161(b)(2), 4471, 5801, 5811, 5821.
- **Says:** for n pieces the tax is n times the printed amount, with no rounding: $23.40 and $11.70 a trip, $0.65 a shaft, $200 or $0 a firearm, $1,000 or $500 a place of business.
- **Why:** these rates are stored in millionths of a dollar like all unit rates; this shows that the shared machinery adds no rounding error.

```lean
theorem piece_taxes_exact (n : Int) :
    airInternational.run [n, 0, 0] = 2340 * n ∧ airInternational.run [n, 1, 0] = 1170 * n ∧ arrowShaft.run [n, 0] = 65 * n ∧
    nfa.rule.run [n, 0] = 20000 * n ∧ nfa.rule.run [n, 1] = 0 ∧ nfa.rule.run [n, 2] = 20000 * n ∧ nfa.rule.run [n, 3] = 0 ∧
    nfaYear.rule.run [n, 0] = 100000 * n ∧ nfaYear.rule.run [n, 1] = 50000 * n ∧ nfaYear.rule.run [n, 2] = 50000 * n
```

### Passenger tax on either kind of voyage

- **Law:** IRC 4471(a),(c), 4472(1).
- **Says:** each passenger counted once costs $3, independently of the voyage branch.
- **Why:** capacity changes which trips count but never the rate.
- **Limits:** the itinerary, manifest and offshore games are conditions.

```lean
theorem ship_all (n k : Int) : ship.run [n,k] = shipBase.rule.run [n]
```

### Foreign insurance: a started dollar of premium counts in full

- **Law:** IRC 4371: "on each dollar, or fractional part thereof, of the premium paid".
- **Says:** the tax is the rate (4 cents or 1 cent) times the number of dollars, where that number is the premium rounded up; it reproduces both examples of Publication 510: on $10.10, $0.44 for casualty and $0.11 for life insurance.
- **Why:** the Instructions for Form 720 only say "Multiply the premiums paid by the rates listed on Form 720". A plain 4% of $10.10 would be $0.40.
- **Limits:** the rounding applies to each premium payment; feed payments one by one, not as a quarterly total.

```lean
theorem foreignInsurance_correct (x : Int) (n : Nat) (h : n < (insFirst :: insRest).length) :
    (∃ k, Ceil k x 100 ∧ foreignInsurance.run [x, n] = k * ((insFirst :: insRest)[n]).value) ∧ foreignInsurance.run [1010, 0] = 44 ∧ foreignInsurance.run [1010, 1] = 11
```

### Bearer obligations: 1% of principal times years, rounded once

- **Law:** IRC 4701(a): the product of 1 percent of principal and "the number of calendar years (or portions thereof)".
- **Says:** the tax is the nearest cent to principal × years × 1%, grows with the years, and a 30-year $1,000,000 bond costs $300,000.
- **Why:** a tax that grows with the term is unusual; reading the 1% as a single charge would miss most of it.
- **Limits:** counting the years is left to the caller, because "calendar years (or portions thereof)" is a matter of dates.

```lean
theorem bearer_correct (p n m : Int) (hp : 0 ≤ p) (h : n ≤ m) :
    Nearest (bearer.run [p, n]) (p * n * 1000) 100000 ∧ bearer.run [p, n] ≤ bearer.run [p, m] ∧ bearer.run [100000000, 30] = 30000000
```

### Form 11-C prorates by the month and drops the fraction of a cent

- **Law:** IRC 4901(b): "it shall be reckoned proportionately, from the first day of the month in which the liability to a special tax commenced, to and including the 30th day of June following"; Form 11-C (Rev. December 2017), table for line 2.
- **Says:** the tax per person is annual amount × months / 12 rounded down, times the number of persons; for one person it equals all 24 amounts printed on Form 11-C.
- **Why:** Form 2290 prorates in the same way but rounds to the nearest cent. The two forms really differ: for ten months the form prints $416.66, not $416.67.
- **Limits:** truncation contradicts the general rule of IRC 6313 (half a cent or more goes up). The kernel follows the printed table, as a filer would.

```lean
theorem betting_correct (n m : Int) :
    (∃ t, Floor t (5000 * m) 12 ∧ betting.run [n, m, 0] = t * n) ∧ (∃ t, Floor t (50000 * m) 12 ∧ betting.run [n, m, 1] = t * n) ∧
    (List.range 12).map (fun (j : Nat) => betting.run [1, 12 - (j : Int), 1]) = [50000, 45833, 41666, 37500, 33333, 29166, 25000, 20833, 16666, 12500, 8333, 4166] ∧
    (List.range 12).map (fun (j : Nat) => betting.run [1, 12 - (j : Int), 0]) = [5000, 4583, 4166, 3750, 3333, 2916, 2500, 2083, 1666, 1250, 833, 416]
```

### Each single-rate excise uses the rate of its own law

- **Law:** IRC 4161(a), (b)(1), 4181, 4251(b)(2), 4261(c), 4271(a), 4371, 4401(a), 4461(b), 4471(a), 4475(a), 4681(b)(2), 5000B(a), quoted at the constants.
- **Says:** worked amounts, written from the words of the law and not from the constants: on $1,000.00 the tax is $62.50 for air freight, $30 for local telephone, $100 for tanning, $10 for imported ozone products and for cash remittances, $1.25 for cargo in a harbor; $100, $30, $30, $110 and $110 for fishing equipment, electric outboard motors, tackle boxes, bows and archery parts; $100 for pistols and $110 for other firearms and ammunition; $2.50 for lawful and $20 for unlawful wagers; $40, $10 and $10 for foreign casualty insurance, life insurance and reinsurance. 100 ship passengers owe $300.
- **Why:** these rules share proofs that hold for any rate. Those proofs would accept the ship tax with the rate of crude oil. These amounts tie each tax to its own rate. The need was found by planting such faults (bench/mutation).

```lean
theorem excise_rates :
    airCargo.rule.run [100000] = 6250 ∧ phone.rule.run [100000] = 3000 ∧ tanning.rule.run [100000] = 10000 ∧ ozoneProduct.rule.run [100000] = 1000 ∧
    remittance.run [100000, 0] = 1000 ∧ harbor.rule.run [100000] = 125 ∧ ship.run [100,0] = 30000 ∧
    ([0, 1, 2, 3, 4].map fun k => sport.rule.run [100000, k]) = [10000, 3000, 3000, 11000, 11000] ∧
    ([0, 1].map fun k => guns.run [100000, k, 50, 0]) = [10000, 11000] ∧ ([0, 1].map fun k => wager.rule.run [100000, k]) = [250, 2000] ∧
    ([0, 1, 2].map fun k => foreignInsurance.run [100000, k]) = [4000, 1000, 1000]
```

### Mileage suspension, proration and prior tax for heavy vehicles

- **Law:** IRC 4481(c) and (d), 4483(d), Form 2290 instructions for July 2026.
- **Says:** a claimed suspension lasts through the applicable mileage limit. When lost, start again at first use. Exclude months after qualifying disposition or covered by a private seller, then credit prior payments.
- **Why:** exceeding the limit in May does not turn a July vehicle into a two-month liability.
- **Limits:** use the inclusive mileage test in the form instructions. Tax here is the unpaid balance, not a refund claim.

```lean
theorem heavyUse_all (w m log expected actual farm filed excluded paid : Int) :
    heavyUse.run [w,m,log,expected,actual,farm,filed,excluded,paid] =
      (let annual := if 55000 ≤ w then (if w ≤ 75000 then 10000 + (max 0 (w - 55000) + 999) / 1000 * 2200 else 55000) else 0
       let months := if excluded = 0 then m else max 0 (m - excluded)
       let regular := (annual * months + 6) / 12
       let tax := if log = 1 then regular * 75000 / 100000 else regular
       let balance := if paid = 0 then tax else max 0 (tax - paid)
       if filed = 1 then (if max expected actual ≤ (if farm = 1 then 7500 else 5000) then 0 else balance) else balance)
```

### Aviation, alternative fuels and the tank charge

- **Law:** IRC 4081(a), 4043, 4041(a), (d) and (m).
- **Says:** the sixth aviation option charges the full kerosene rate. Alternative fuels have seven basic rates including two natural gas alcohol rates. Farm use still pays the tank charge on the four covered liquids. The bus exemption alone covers only CNG.
- **Why:** adding a blanket tank charge would overtax LPG, CNG and LNG.
- **Covers:** AlternativeFuelTax

```lean
theorem fuel_all (q k use : Int) :
    aviationFuel.rule.run [q,k] =
      (q * (if k = 0 then 194000 else if k = 1 then 219000 else if k = 2 then 44000 else if k = 3 then 1000 else if k = 4 then 141000 else 244000) + 5000) / 10000 ∧
    alternativeTax.run [q,k,use] =
      (let standard := if k = 0 then 183000 else if k = 1 then 183000 else if k = 2 then 243000 else if k = 3 then 184000 else if k = 4 then 244000 else if k = 5 then 92500 else 114000
       let rate := if use = 1 then (if k ≤ 2 then 0 else 1000) else if use = 3 then 0 else if use = 2 then (if k = 1 then 0 else standard) else standard
       (q * rate + 5000) / 10000)
```

### Indexed travel and arrow taxes

- **Law:** IRC 4261(b), (c), (e)(4)(C)–(D) and 4161(b), Rev. Procs. 2025-32 and 2026-35.
- **Says:** use $5.30 per taxable domestic passenger segment if either payment or segment start is in 2026, $5.50 when both are in 2027. The international charges rise from $23.40 or $11.70 to $24.10 or $12.10 and the shaft tax rises from 65 to 67 cents.
- **Why:** segment start controls unless payment came in an earlier year. A later payment cannot raise the segment charge.
- **Limits:** the rule uses payment year for international facilities and sale year for shafts. Section 4261(e)(4)(C)–(D) specifically addresses subsection (b), leaving the cross-year choice for subsection (c) open.

```lean
theorem excise_years (p n route yr start : Int) :
    airTicket.run [p,n,yr,start] = (p * 7500 + 50000) / 100000 + n * (if min yr start = 0 then 530 else 550) ∧
    airInternational.run [n,route,yr] =
      (n * (if yr = 0 then (if route = 0 then 23400000 else 11700000) else if route = 0 then 24100000 else 12100000) + 5000) / 10000 ∧
    arrowShaft.run [n,yr] = (n * (if yr = 0 then 650000 else 670000) + 5000) / 10000
```

### Retail markup, military purchases, small firearm producers and cash remittances

- **Law:** IRC 4051, 4052, 4182, 4475 and IRS Publication 510.
- **Says:** the presumptive markup produces a combined 12.48% before the tire credit. The annual production test excludes ammunition. A qualifying military purchase exempts both. Only physical funding incurs remittance tax.
- **Why:** a small gun maker can still owe tax on cartridges.

```lean
theorem excise_eligibility (p credit markup k produced military funding : Int) :
    truckSale.run [p,credit,markup] = max 0 ((p * (if markup = 1 then 12480 else 12000) + 50000) / 100000 - credit) ∧
    guns.run [p,k,produced,military] =
      (if military = 1 then 0 else if k = 2 then (p * 11000 + 50000) / 100000 else
       if 50 ≤ produced then (p * (if k = 0 then 10000 else 11000) + 50000) / 100000 else 0) ∧
    remittance.run [p,funding] = (if funding = 0 then (p * 1000 + 50000) / 100000 else 0)
```

### Official example: a $9 prepaid telephone card bears 27 cents of tax

- **Law:** 26 CFR 49.4251-4(e), Example 3 (federal/cfr/t26/part49.txt): "The amount of the tax is $0.27 (3% × the $9 face amount). Thus, the total paid by P is $9.27".
- **Says:** the rule gives $0.27 on $9.00, and price and tax together are $9.27.
- **Why:** the inputs and the result are copied from the regulation. The card is taxed when it is sold, on its face value.

```lean
theorem phone_official : phone.rule.run [900] = 27 ∧ 900 + phone.rule.run [900] = 927
```

### Official example: 75 pistols, 300 shotguns and a lot of cartridges

- **Law:** 27 CFR 53.159(k), Examples 2, 3 and 4 (federal/cfr/t27/part53.txt): "B sells 75 pistols which have a taxable sale price of $500 each" and the tax "is $3,750, 10 percent"; "D sold 300 shotguns which had a taxable sales price of $210 each" and the tax "is $6,930, 11 percent"; taxable sales of shells or cartridges "amounting to $25,500.00, incurring a tax liability of $2805".
- **Says:** the rule gives $3,750, $6,930 and $2,805.
- **Why:** one published amount for each of the three kinds of article, with its rate.
- **Limits:** Example 1 of the same regulation is not reproduced. There one imported rifle worth $20,000 bears $2,200. The example is from 1995; since then IRC 4182(c) frees makers and importers of fewer than 50 firearms a year, and the rule gives nothing for a single rifle. With 50 or more it gives the $2,200.

```lean
theorem guns_official :
    guns.run [75 * 50000, 0, 75, 0] = 375000 ∧ guns.run [300 * 21000, 1, 300, 0] = 693000 ∧ guns.run [2550000, 2, 0, 0] = 280500 ∧
    guns.run [2000000, 1, 1, 0] = 0 ∧ guns.run [2000000, 1, 50, 0] = 220000
```

Supporting lemmas: `pick_line`, `heavyAnnual_eval`, `heavyUse_eval`, `tires_eval`, `coal_eval`, `petroleum_prior_tax`, `chemicalTax_eval`, `ozone_eval`, `rod_sale_examples`, `betting_eval`, `heavyUse_suspension`, `airTicket_cross_year`, `excise_examples`.


## Federal income taxes on a business and its owner, 2026

Source: [`proofs/TaxKernel/Federal/Income.lean`](TaxKernel/Federal/Income.lean)

Law: IRC 11(b) (corporations), 1(j) with Rev. Proc. 2025-32 (owners of sole proprietorships, partnerships and S corporations), 172(a) (net operating losses), 163(j) (interest),
170(b)(2)(A) (corporate gifts), 179 (expensing), 199A (qualified business income), 531, 541, 4501, 4980H (health coverage), 6656 (late deposits).

### Corporate income tax: 21% of taxable income, nothing on a loss

- **Law:** IRC 11(b).
- **Says:** the tax is 21% of taxable income when positive and zero otherwise, to the nearest cent.
- **Why:** correctness statement. A negative tax on a loss would be a refund the law does not give.

```lean
theorem corporate_correct (i : Int) : Nearest (corporate.run [i]) (max 0 i * 21000) 100000 ∧ (i ≤ 0 → corporate.run [i] = 0)
```

### The published rate tables are exactly marginal-rate taxes, for all four filing statuses

- **Law:** IRC 1(j)(2) as adjusted by Rev. Proc. 2025-32, section 4.01, Tables 1 to 4.
- **Says:** each table's "base plus percent of the excess" form is non-decreasing and has no gap: a dollar above any threshold is taxed at the new rate and nothing else changes.
- **Why:** these tables carry redundant base amounts, so the proof cross-checks every number in them.

```lean
theorem income_mfj (x : Int) (h : 0 ≤ x) : incomeMfj.run [x] = x * 10000 + max 0 (x - 2480000) * 2000 + max 0 (x - 10080000) * 10000 +
    max 0 (x - 21140000) * 2000 + max 0 (x - 40355000) * 8000 + max 0 (x - 51245000) * 3000 + max 0 (x - 76870000) * 2000
```

### A year of withholding equals the tax of the rate schedules on wages less the basic standard deduction

- **Law:** Pub. 15-T (2026) schedules and line 1g, against the Rev. Proc. 2025-32 rate tables (section 4.01) and basic standard deduction (section 4.14(1)).
- **Says:** for joint filers, single filers and heads of household, the annual tentative withholding on wages W (Step 2 box not checked) is exactly the tax of the rate schedule on W minus the basic standard deduction.
- **Why:** this is the purpose of the withholding system, and it links two independently published IRS documents. Any wrong number in either (about 50 of them) would break it.
- **Limits:** it compares two sets of tables and does not say what an employee owes. An employee who is 65 or older or blind has a larger deduction (a blind single employee $2,050 more), a dependent may have a smaller one, some people itemize, and at lower incomes the return uses the IRS Tax Table. One job all year, no other income and no credits; before per-paycheck rounding.

```lean
theorem withholding_equals_tax (w : Int) (h : 0 ≤ w) :
    whStdMfj.run [max 0 (w - 1290000)] = incomeMfj.run [max 0 (w - 3220000)] ∧
    whStdSingle.run [max 0 (w - 860000)] = incomeSingle.run [max 0 (w - 1610000)] ∧
    whStdHoh.run [max 0 (w - 860000)] = incomeHoh.run [max 0 (w - 2415000)]
```

### Owner's income tax: the table amount to the nearest cent, never negative, never above 37%, never falling as income rises

- **Law:** IRC 1(j)(2); Rev. Proc. 2025-32.
- **Says:** all four statements, for every income and filing status.
- **Why:** correctness plus the sanity properties used in published tests of tax software.
- **Limits:** ordinary income only. Capital gains rates, credits, the alternative minimum tax and the net investment income tax are separate.

```lean
theorem individual_correct (x st : Int) (hx : 0 ≤ x) : Nearest (individual.run [x, st]) (tableSpec x st) 100000
```

### Loss deduction: the smaller of the carryforward and 80% of income

- **Law:** IRC 172(a)(2)(B).
- **Says:** the deduction never exceeds the carryforward, never exceeds 80% of positive income (to the nearest cent), and is zero in a loss year. So at least 20% of income stays taxable.
- **Why:** treating old losses as a full offset is the classic error after the 2017 change.
- **Limits:** losses from years before 2018 follow the older 100% rule and are not covered.

```lean
theorem nol_correct (i c : Int) (hc : 0 ≤ c) :
    ∃ cap, Nearest cap (max 0 i * 80000) 100000 ∧ nol.run [i, c] = min c cap ∧ 0 ≤ nol.run [i, c] ∧ (i ≤ 0 → nol.run [i, c] = 0)
```

### Interest limit: interest income, plus 30% of positive adjusted income, plus floor plan interest; no limit for a small business

- **Law:** IRC 163(j)(1), last sentence: "The amount determined under subparagraph (B) shall not be less than zero."; 163(j)(3): the limit "shall not apply" to a taxpayer that meets the gross receipts test of 448(c), "other than a tax shelter"; Rev. Proc. 2025-32, section 4.30.
- **Says:** with average receipts of at most $32,000,000 and no tax shelter, all the interest is deductible. Otherwise the deduction is the lesser of interest paid and the three-part sum; a loss does not reduce it below interest income.
- **Why:** the last sentence of the statute is easy to miss, and it only matters for loss years. Most small firms are outside the limit altogether.

```lean
theorem interest_correct (p inc a f r s : Int) :
    ∃ cap, Nearest cap (max 0 a * 30000) 100000 ∧ interest.run [p, inc, a, f, r, s] = if s ≠ 1 ∧ r ≤ 3200000000 then p else min p (inc + cap + f)
```

### Corporate gifts: exactly the part between 1% and 10% of income counts

- **Law:** IRC 170(b)(2)(A) as amended for 2026: deductible "only to the extent that the aggregate of such contributions exceeds 1 percent of the taxpayer's taxable income for the taxable year and does not exceed 10 percent".
- **Says:** the deduction is the gifts, but not more than 10% of income, less 1% of income, and never below zero; a loss counts as an income of zero, and each percentage is taken to the nearest cent. On an income of $1,000,000, gifts of $5,000 give nothing, $50,000 give $40,000 and $500,000 give $90,000.
- **Why:** the 1% floor is new in 2026, so older software does not have it. An earlier version of this theorem gave only bounds, which a rule that always answers zero would also satisfy; the second check of theorems against the law found that.
- **Limits:** gifts of land for conservation by a farm or Native Corporation, and gifts of food from inventory, have limits of their own; that they are absent is a condition of the rule. What is carried to later years is not computed.

```lean
theorem gifts_correct (g i : Int) :
    gifts.run [g, i] = max 0 (min g ((max 0 i * 10 + 50) / 100) - (max 0 i + 50) / 100) ∧
    gifts.run [500000, 100000000] = 0 ∧ gifts.run [5000000, 100000000] = 4000000 ∧ gifts.run [50000000, 100000000] = 9000000
```

### Corporate gifts: the deduction never exceeds the gifts or 9% of income

- **Law:** IRC 170(b)(2)(A), the difference between the ceiling of 10 percent and the floor of 1 percent.
- **Says:** the deduction is between zero and the gifts, at most 9% of income plus a cent of rounding, and zero when the gifts are 1% of income or less.
- **Why:** quick checks that need no computation. The theorem before this one fixes the amount.

```lean
theorem gifts_bounds (g i : Int) (hg : 0 ≤ g) :
    0 ≤ gifts.run [g, i] ∧ gifts.run [g, i] ≤ g ∧ 100000 * gifts.run [g, i] ≤ 9000 * max 0 i + 100000 ∧ (100 * g ≤ i → gifts.run [g, i] = 0)
```

### Section 179: capped at $2,560,000, reduced dollar for dollar above $4,090,000, gone at $6,650,000

- **Law:** IRC 179(b)(1) to (3); Rev. Proc. 2025-32, section 4.24.
- **Says:** the allowance never exceeds the income or the reduced limit; without a carryover it never exceeds the cost; it is the whole cost when that is within every limit and there is no sport utility vehicle; and it is zero once purchases reach $6,650,000.
- **Why:** $6,650,000 is not in the source; deriving the end of the phase-out checks both amounts together.

```lean
theorem s179_bounds (c b n s1 s2 s3 k : Int) (hc : 0 ≤ c) (hn : 0 ≤ n) (hk : 0 ≤ k) :
    0 ≤ s179.run [c, b, n, s1, s2, s3, k] ∧ s179.run [c, b, n, s1, s2, s3, k] ≤ c + k ∧ (0 ≤ b → s179.run [c, b, n, s1, s2, s3, k] ≤ b) ∧ s179.run [c, b, n, s1, s2, s3, k] ≤ 256000000 ∧
    (c ≤ 256000000 → c ≤ b → s179.run [c, b, 0, 0, 0, 0, 0] = c) ∧ (665000000 ≤ c → s179.run [c, b, n, s1, s2, s3, k] = 0)
```

### Section 179 in the order of the statute: elect, cap, limit to income, then add old amounts

- **Law:** IRC 179(b)(1), (2), (3)(A), (3)(B) and (5)(A); Rev. Proc. 2025-32, section 4.24.
- **Says:** take the elected cost, with at most $32,000 of each sport utility vehicle. The amount allowed on it is the least of that, the yearly limit after the reduction for purchases above $4,090,000, and business income (nothing in a loss year). An amount held back in earlier years is added up to what the smaller of yearly limit and income leaves free.
- **Why:** the rule uses one short formula; this is the text of the law step by step, and the proof shows that both always agree.
- **Limits:** at most three sport utility vehicles. The full cost of such a vehicle counts towards the $4,090,000; the law does not say so in so many words.

```lean
theorem s179_correct (c b n s1 s2 s3 k : Int) (hk : 0 ≤ k) :
    s179.run [c, b, n, s1, s2, s3, k] = min (s179Elected c n s1 s2 s3) (s179Free c b) + min k (s179Free c b - min (s179Elected c n s1 s2 s3) (s179Free c b))
```

### One sport utility vehicle for $50,000 gives $32,000 at once

- **Law:** IRC 179(b)(5)(A); Rev. Proc. 2025-32, section 4.24: "the cost of any sport utility vehicle that may be taken into account under § 179 cannot exceed $32,000."
- **Says:** with $100,000 of business income the deduction is $32,000 for the vehicle and $50,000 for a machine of the same price. A machine for $10,000 with $30,000 held back in earlier years and $25,000 of income gives $25,000.
- **Why:** this rule once allowed the full $50,000 for the vehicle.

```lean
theorem s179_examples : s179.run [5000000, 10000000, 0, 5000000, 0, 0, 0] = 3200000 ∧ s179.run [5000000, 10000000, 0, 0, 0, 0, 0] = 5000000 ∧
    s179.run [1000000, 2500000, 0, 0, 0, 0, 3000000] = 2500000
```

### Standard deduction: basic amount, a lower one for a dependent, additions for age and blindness, nothing if a separate spouse itemizes

- **Law:** IRC 63(c)(2), (3), (5), (6)(A) and (f); Rev. Proc. 2025-32, section 4.14.
- **Says:** on separate returns with itemizing by either spouse the deduction is zero. Otherwise it is $32,200 (joint), $24,150 (head of household) or $16,100; for a dependent at most the greater of $1,350 and earned income plus $450; plus, for each addition, $1,650 for a married person or surviving spouse and $2,050 for anyone else.
- **Why:** the amounts are written out here a second time, straight from the revenue procedure.
- **Limits:** the rule does not check how many additions a person can have.

```lean
theorem standardDeduction_correct (st sp n dep e : Int) :
    standardDeduction.run [st, sp, n, dep, e] =
      if st = 3 ∧ sp = 1 then 0 else
        (let basic := if st = 1 then 3220000 else if st = 2 then 2415000 else 1610000
         if dep = 1 then min basic (max 135000 (e + 45000)) else basic) + n * (if st = 1 ∨ st = 3 then 165000 else 205000)
```

### Worked standard deductions

- **Law:** IRC 63(c)(5), (6)(A), (f); Rev. Proc. 2025-32, section 4.14.
- **Says:** married filing separately with a spouse who itemizes: $0. A blind single person: $18,150. A dependent with $5,000 of wages: $5,450; without wages: $1,350.
- **Why:** this rule once gave $16,100 in the first case.

```lean
theorem standardDeduction_examples : standardDeduction.run [3, 1, 0, 0, 0] = 0 ∧ standardDeduction.run [0, 0, 1, 0, 0] = 1815000 ∧
    standardDeduction.run [0, 0, 0, 1, 500000] = 545000 ∧ standardDeduction.run [0, 0, 0, 1, 0] = 135000
```

### The income up to which the business income deduction has no wage limit, for 2026 and 2027

- **Law:** IRC 199A(e)(2); Rev. Proc. 2025-32, sec. 4.26 (2026); Rev. Proc. 2026-35, sec. 3.28 (2027).
- **Says:** 2026: $201,750 for single persons and heads of household, $403,500 for a joint return, $201,775 for a married person filing separately. 2027: $208,300, $416,600 and $208,325.
- **Why:** the odd $25 for separate filers is easily lost by "halving the joint amount".

```lean
theorem qbiThreshold_values : ([0, 1, 2, 3].map fun s => qbiThreshold.run [s, 0]) = [20175000, 40350000, 20175000, 20177500] ∧
    ([0, 1, 2, 3].map fun s => qbiThreshold.run [s, 1]) = [20830000, 41660000, 20830000, 20832500]
```

### The ACA amounts of 2026 and 2027 follow from the statute's formula

- **Law:** IRC 4980H(c)(5): amounts grow by the premium adjustment percentage and are rounded down to a multiple of $10; Rev. Proc. 2025-26: factor 1.6726771319; Rev. Proc. 2026-22: factor 1.8916224814.
- **Says:** the four constants that the payment rules use equal $2,000 and $3,000 times the factor of the year, rounded down to a multiple of $10: $3,340 and $5,010 for 2026, $3,780 and $5,670 for 2027. One month without coverage costs the first amount for 42 full-time employees (twelve above the first 30, one-twelfth each); one month with twelve employees who got a tax credit costs the second.
- **Why:** checks the four published amounts against their legal derivation, and that the rules charge them in the right year. An earlier version compared only written numbers with each other.

```lean
theorem aca_amounts : acaA.value = 2000 * 16726771319 / 10000000000 / 10 * 10 * 100 ∧ acaB.value = 3000 * 16726771319 / 10000000000 / 10 * 10 * 100 ∧
    acaA27.value = 2000 * 18916224814 / 10000000000 / 10 * 10 * 100 ∧ acaB27.value = 3000 * 18916224814 / 10000000000 / 10 * 10 * 100 ∧
    acaNoOffer.run [42, 0] = 334000 ∧ acaNoOffer.run [42, 1] = 378000 ∧ acaOffer.run [1000, 12, 0] = 501000 ∧ acaOffer.run [1000, 12, 1] = 567000
```

### An employer is "large" exactly when the 12-month average reaches 50

- **Law:** IRC 4980H(c)(2)(A) and (E); 26 CFR 54.4980H-2(b)(1): "rounded to the next lowest whole number"; (c)(2): "an employer may round the number of FTEs for each calendar month to the nearest one hundredth".
- **Says:** without rounding by month, the rule returns 50 or more if and only if full-time months times 120 plus part-time hours is at least 72,000 (50 x 12 x 120). With rounding, it does so if and only if full-time months plus the sum of the rounded months is at least 600.00. That sum is taken as entered when it is within 0.06 of the unrounded one, and twelve roundings cannot differ by more.
- **Why:** this is a cliff: one hour can decide whether the whole regime applies. Dropping the fraction at the end never moves the line, but the employer's rounding of each month can.
- **Limits:** this is the average alone; `aleTest_iff` has the exception for seasonal workers.

```lean
theorem ale_cliff (ft h r : Int) : (50 ≤ aleSize.run [ft, h, 0, r] ↔ 72000 ≤ ft * 120 + h) ∧
    (h * 100 - 720 ≤ r * 120 → r * 120 ≤ h * 100 + 720 → (50 ≤ aleSize.run [ft, h, 1, r] ↔ 60000 ≤ ft * 100 + r))
```

### Rounding each month to hundredths can keep an employer below 50

- **Law:** 26 CFR 54.4980H-2(c)(2): "fractions are taken into account; an employer may round the number of FTEs for each calendar month to the nearest one hundredth".
- **Says:** 40 full-time employees all year, and other employees with 1,174 hours in each of eight months and 1,252 hours in each of four, together 14,400 hours. Without rounding the average is exactly 50 and the employer is large. Rounded, the months are 9.78 and 10.43, together 119.96; the average is 49.9967, which counts as 49, and the employer is not large.
- **Why:** the rule gave 50 in both cases, and its theorem said that rounding never moves the line.
- **Covers:** AcaAverageEmployees, AcaIsLargeEmployer

```lean
theorem ale_rounding_choice : 8 * halfUp.run [1174 * 100, 120] + 4 * halfUp.run [1252 * 100, 120] = 11996 ∧ 8 * 1174 + 4 * 1252 = 14400 ∧
    aleSize.run [480, 14400, 1, 11996] = 49 ∧ aleTest.run [480, 14400, 1, 11996, 0] = 0 ∧ aleSize.run [480, 14400, 0, 0] = 50 ∧ aleTest.run [480, 14400, 0, 0, 0] = 1
```

### ACA payments: the first 30 employees are free, each year has its own amount, and partial coverage never costs more than none

- **Law:** IRC 4980H(a), (b)(1), (b)(2), (c)(2)(D); Rev. Proc. 2025-26 (2026) and 2026-22 (2027).
- **Says:** the no-coverage payment is one-twelfth of $3,340 (2026) or $3,780 (2027) for each full-time employee above 30, to the nearest cent, and zero at 30 or fewer. The other payment is one-twelfth of $5,010 or $5,670 per credited employee and is never larger.
- **Why:** the overall limit in (b)(2) is what makes offering some coverage never worse than offering none; the proof confirms the rule respects it for every headcount. The year is an input because a caller once asked this rule, then fixed to 2026, about 2027 and got an answer that was $9,240 too low.

```lean
theorem aca_correct (n c y : Int) :
    Nearest (acaNoOffer.run [n, y]) (max 0 (n - 30) * (if y = 1 then 378000 else 334000)) 12 ∧ (n ≤ 30 → acaNoOffer.run [n, y] = 0) ∧
    acaOffer.run [n, c, y] ≤ acaNoOffer.run [n, y] ∧
    ∃ b, Nearest b (c * (if y = 1 then 567000 else 501000)) 12 ∧ acaOffer.run [n, c, y] = min b (acaNoOffer.run [n, y])
```

### Late deposit penalty: 2%, 5% or 10%, by days late; 10% for paying without a deposit; 15% after an IRS notice

- **Law:** IRC 6656(b)(1)(A)(i) to (iii), (b)(1)(B); IRS Pub. 15 (2026), section 11, "Deposit Penalties".
- **Says:** 15% if the tax was still unpaid more than 10 days after the first notice or at a demand for immediate payment. Otherwise 10% if it was paid to the IRS directly instead of deposited. Otherwise nothing when on time; 2% for 1 to 5 days, 5% for 6 to 15 days, 10% from day 16; to the nearest cent. The tiers replace each other and do not add up.
- **Why:** the boundary days (5/6 and 15/16) are where such code is usually off by one.

```lean
theorem lateDeposit_correct (d n a p : Int) :
    Nearest (lateDeposit.run [d, n, a, p]) (d * (if a = 1 then 15000 else if p = 1 then 10000 else if n ≤ 0 then 0 else if n ≤ 5 then 2000 else if n ≤ 15 then 5000 else 10000)) 100000
```

### An employer is "large" exactly when full-time months plus part-time hours over 120 reach 600 for the year, unless seasonal workers explain it

- **Law:** IRC 4980H(c)(2)(A) ("at least 50 full-time employees"), (B) (seasonal workers), (E) (hours divided by 120); 26 CFR 54.4980H-2(b)(1) (average over twelve months, fractions dropped) and (b)(2).
- **Says:** for an employer that does not round each month to hundredths, the flag is 1 if and only if 120 x full-time months + part-time hours is at least 72,000 hours, which is 50 x 12 x 120, and the workforce did not exceed 50 only through seasonal workers for 120 days or less.
- **Why:** the test decides whether a payment of six figures is possible. Because fractions are dropped at the end, 49.99 is not large; the theorem gives the cut-off without any rounding.
- **Limits:** whether a worker is seasonal is for the caller. An employer may round each month; `ale_cliff` has the cut-off for that.

```lean
theorem aleTest_iff (f h r s : Int) : aleTest.run [f, h, 0, r, s] = 1 ↔ 72000 ≤ f * 120 + h ∧ s ≠ 1
```

### Employer V of the regulation is not large

- **Law:** 26 CFR 54.4980H-2(d), Example 3: 40 full-time employees all year and 80 seasonal workers from September through December.
- **Says:** 40 x 12 + 80 x 4 = 800 full-time months, an average of 66. With the seasonal exception the answer is 0, without it 1.
- **Why:** this rule once gave 1, because it did not ask about seasonal workers.

```lean
theorem aleTest_seasonal_example : aleTest.run [800, 0, 0, 0, 1] = 0 ∧ aleTest.run [800, 0, 0, 0, 0] = 1 ∧ aleSize.run [800, 0, 0, 0] = 66
```

### Stock buybacks: 1% of what was bought back less what was issued, and nothing up to $1,000,000

- **Law:** IRC 4501(a) "1 percent of the fair market value of any stock of the corporation which is repurchased"; (c)(3) reduced by the value of any stock issued in the year; (e)(3) no tax "in any case in which the total value of the stock repurchased during the taxable year does not exceed $1,000,000".
- **Says:** with more than $1,000,000 bought back the tax is the nearest cent to 1% of the excess of repurchases over issues; otherwise it is zero. The limit looks at repurchases before issues are subtracted: $1,500,000 bought back and $900,000 issued cost $6,000, and $1,000,000 bought back costs nothing.
- **Why:** the limit was only a sentence beside the rule, which charged $10,000 on $1,000,000. The rule now tests it.

```lean
theorem buyback_correct (x i : Int) :
    (100000000 < x → Nearest (buyback.run [x, i]) (max 0 (x - i) * 1000) 100000) ∧ (x ≤ 100000000 → buyback.run [x, i] = 0) ∧
    buyback.run [150000000, 90000000] = 600000 ∧ buyback.run [100000000, 0] = 0 ∧ buyback.run [100000001, 0] = 1000000
```

### Both flat corporate penalty taxes use the rate of their own law

- **Law:** IRC 531 ("20 percent"), 541 ("20 percent"), quoted at the constants.
- **Says:** worked amounts, written from the words of the law and not from the constants: on $1,000.00 the tax is $200.00 on accumulated earnings and $200.00 on undistributed personal holding company income.
- **Why:** these rules share a proof that holds for any rate. These amounts tie each tax to its own rate. The need was found by planting such faults (bench/mutation).

```lean
theorem flat_income_rates : accumulated.rule.run [100000] = 20000 ∧ holding.rule.run [100000] = 20000
```

### Official example: $10,000 of equipment, but only $6,000 of income, so $6,000 is deducted

- **Law:** 26 CFR 1.179-3(g)(4) (federal/cfr/t26/part1.txt): "a cash register costing $4,000 and office furniture costing $6,000", "ABC has $6,000 of taxable income derived from the active conduct of its restaurant business. Therefore, ABC may deduct only $6,000 of section 179 expenses and must carry forward the remaining $4,000".
- **Says:** with $10,000 of property and $6,000 of income the rule allows $6,000, and $4,000 is left to carry forward.
- **Why:** the inputs and results are copied from the regulation. The example is from 1992, when the dollar limits were far lower. It can be compared because the income limit decides, and that limit has not changed.

```lean
theorem s179_official : s179.run [400000 + 600000, 600000] = 600000 ∧ (400000 + 600000) - s179.run [400000 + 600000, 600000] = 400000
```

Supporting lemmas: `income_hoh`, `income_single`, `income_mfs`, `table_bounds`, `individual_bounds`.


## Federal payroll taxes, 2026: Social Security, Medicare, Additional Medicare, FUTA, supplemental wages, backup withholding,

Source: [`proofs/TaxKernel/Federal/Payroll.lean`](TaxKernel/Federal/Payroll.lean)

self-employment tax

Law: IRC 3101, 3102, 3111, 3121(a)(1) (employee and employer FICA), 3301, 3302, 3306(b)(1) (FUTA), 3402(g) and 3406 (flat-rate withholding),
1401 and 1402 (self-employment). The Social Security wage base is announced each year in the Federal Register.

Every per-paycheck rule takes the wages already paid this year to the same employee by the same employer ("ytd"), because each limit in the
statute is a calendar-year limit per employer.

### Social Security (employee): correct for each paycheck

- **Law:** IRC 3101(a) "6.2 percent of the wages"; 3121(a)(1) excludes pay after the wage base has been paid; 26 CFR 31.3102-1(d) "disregard any fractional part of a cent of such tax unless it amounts to one-half cent or more, in which case it shall be increased to 1 cent".
- **Says:** the tax is 6.2% of the increase in "year-to-date pay below $184,500" caused by this paycheck, to the nearest cent with halves up.
- **Why:** the specification measures the year before and after the paycheck, as the statute does. The code instead computes `min(wages, max(0, base - ytd))`. Proving the two equal covers the paycheck that crosses the limit, where payroll code usually breaks.
- **Limits:** "wages" must already exclude items such as section 125 premiums.

```lean
theorem ssEmployee_correct (w y : Int) (hw : 0 ≤ w) :
    Nearest (ssEmployee.run [w, y]) ((below 18450000 (y + w) - below 18450000 y) * 6200) 100000
```

### Social Security: on one paycheck the employer's share is computed as the same amount as the employee's

- **Law:** IRC 3101(a) and 3111(a), both 6.2 percent on the same wages.
- **Says:** the two rules return the same amount for every single paycheck.
- **Why:** a difference between the two rates or the two wage bases would be a mistake in one of the rules.
- **Limits:** it says nothing about a quarter. The amounts withheld are rounded on each paycheck, and the employer's tax is settled on Form 941 from the wages of the whole quarter, so the two sums can differ by cents. Line 7 of Form 941 (fractions of cents) is there for that difference. The theorem `estimates_listed` calls the employer amount of a paycheck an estimate for the same reason.

```lean
theorem ss_shares_equal (w y : Int) : ssEmployer.run [w, y] = ssEmployee.run [w, y]
```

### Medicare: on one paycheck the employer's share is computed as the same amount as the employee's, before Additional Medicare Tax

- **Law:** IRC 3101(b)(1) and 3111(b), both 1.45 percent.
- **Says:** the two rules agree for every single paycheck.
- **Why:** as for Social Security, a difference would be a mistake in one of the rules.
- **Limits:** sums over a quarter can differ by cents, which line 7 of Form 941 (fractions of cents) takes up.

```lean
theorem medicare_shares_equal (w : Int) : medicareEmployer.run [w] = medicareEmployee.run [w]
```

### Medicare: 1.45% of all wages, to the nearest cent

- **Law:** IRC 3101(b)(1); 26 CFR 31.3102-1(d) for rounding.
- **Says:** the tax is 1.45% of the paycheck, rounded half up.
- **Why:** correctness statement.

```lean
theorem medicare_correct (w : Int) : Nearest (medicareEmployee.run [w]) (w * 1450) 100000
```

### Additional Medicare Tax: 0.9% of pay above $200,000 for the year

- **Law:** IRC 3101(b)(2) "0.9 percent of wages"; 3102(f)(1) the employer withholds on wages "in excess of $200,000", ignoring filing status and the spouse's wages.
- **Says:** the amount withheld is 0.9% of the increase in "year-to-date pay above $200,000" caused by this paycheck, to the nearest cent.
- **Why:** as for Social Security, the crossing paycheck is the hard case.
- **Limits:** this is what the employer withholds. The employee's own liability depends on filing status and is settled on Form 8959. Tax on tips is withheld only as far as the employer holds money of the employee (3102(c)(1)); that is a condition of the rule.

```lean
theorem additionalMedicare_correct (w y : Int) (hw : 0 ≤ w) :
    Nearest (additionalMedicare.run [w, y]) ((above 20000000 (y + w) - above 20000000 y) * 900) 100000
```

### FUTA: 6% less the state credit, on the first $7,000

- **Law:** IRC 3301 "6 percent"; 3306(b)(1) "$7,000"; 3302(b) credit at 5.4 percent; 3302(c)(2) reduces the credit for states with federal loans.
- **Says:** the tax is (6% - 5.4% + reduction) of the increase in "year-to-date pay below $7,000", to the nearest cent.
- **Why:** correctness statement, with the credit reduction as an input because it is set state by state each November.
- **Limits:** assumes state tax was paid in full and on time on all the same wages; otherwise the credit is smaller (Form 940 worksheet).

```lean
theorem futa_correct (w y r : Int) (hw : 0 ≤ w) :
    Nearest (futa.run [w, y, r]) ((below 700000 (y + w) - below 700000 y) * (6000 - (5400 - r))) 100000
```

### FUTA: at most $42 per employee per year in a state without credit reduction

- **Law:** 0.6% of $7,000 (IRC 3301, 3302, 3306(b)(1)).
- **Says:** no single paycheck can produce more than 4,200 cents, and pay after the first $7,000 produces nothing.
- **Why:** the $42 figure is well known to payroll staff, so it is an easy independent check of three constants at once.

```lean
theorem futa_max (w y : Int) (hw : 0 ≤ w) (hy : 0 ≤ y) :
    futa.run [w, y, 0] ≤ 4200 ∧ (700000 ≤ y → futa.run [w, y, 0] = 0)
```

### Supplemental wages: 22% below $1 million for the year, 37% above

- **Law:** 26 CFR 31.3402(g)-1(a)(2), (4)(iv) and (7); Pub. 15 (2026), section 7. The flat 22% is figured "without regard to any entries on the Form W-4 other than the entry claiming exempt status". For the payment that passes $1 million, "an employer may subject the entire amount of such supplemental wage payment" to the 37%.
- **Says:** withholding is 22% of the part of this payment that keeps the year at or below $1 million, or nothing on that part for an exempt employee, plus 37% of the part above, rounded once to the nearest cent. If the payment passes $1 million and the employer chooses so, it is 37% of the whole payment.
- **Why:** the payment that crosses $1 million must be split unless the employer chooses otherwise; applying 22% to all of it is the usual mistake.
- **Limits:** the flat rate is allowed only under the conditions listed with the rule; otherwise the payment is added to regular wages.

```lean
theorem supplemental_correct (p y x h : Int) (hp : 0 ≤ p) :
    Nearest (supplemental.run [p, y, x, h])
      (if h = 1 ∧ 100000000 < y + p then p * 37000 else
        (below 100000000 (y + p) - below 100000000 y) * (if x = 1 then 0 else 22000) + (above 100000000 (y + p) - above 100000000 y) * 37000) 100000
```

### A $300,000 bonus after $900,000: three answers

- **Law:** as above.
- **Says:** of the bonus, $100,000 is still under $1 million for the year and $200,000 is above it. Normally $96,000 is withheld (22% and 37%), for an exempt employee $74,000, and $111,000 if the employer takes 37% of the whole bonus.
- **Why:** small enough to check by hand, and each answer the employer gives changes the amount.

```lean
theorem supplemental_example : supplemental.run [30000000, 90000000, 0, 0] = 9600000 ∧ supplemental.run [30000000, 90000000, 1, 0] = 7400000 ∧
    supplemental.run [30000000, 90000000, 0, 1] = 11100000 ∧ supplemental.run [1000000, 0, 1, 1] = 0
```

### Backup withholding: 24% to the nearest cent

- **Law:** IRC 3406(a)(1): the fourth lowest rate under section 1(c), stated as 24% in Pub. 15 (2026).
- **Says:** exactly that.
- **Why:** correctness statement.
- **Limits:** whether anything must be withheld is decided by the conditions of the rule: a missing or wrong taxpayer number, a payment that must be reported, a payee that is not exempt, and no payee who has applied for a number and still has time to give it (26 CFR 31.3406(g)-3).

```lean
theorem backup_correct (p : Int) : Nearest (backup.run [p]) (p * 24000) 100000
```

### Social Security over a year: right in total, however pay is split

- **Law:** IRC 3121(a)(1) sets a yearly limit; Form 941 line 7 exists for "fractions of cents".
- **Says:** for any sequence of paychecks, the sum withheld differs from 6.2% of min(year's wages, $184,500) by at most half a cent per paycheck.
- **Why:** the tax is annual but is collected per paycheck. This shows that carrying year-to-date wages loses nothing, whether pay comes in 12, 26 or 52 parts, and it bounds the rounding difference that Form 941 line 7 asks employers to report.
- **Limits:** one employer. An employee with two employers can overpay and claims the excess on Form 1040.

```lean
theorem ss_year (ws : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) :
    2 * (100000 * overYear (fun w y => ssEmployee.run [w, y]) 0 ws - below 18450000 ws.sum * 6200) ≤ 100000 * ws.length ∧
    -(100000 * ws.length) ≤ 2 * (100000 * overYear (fun w y => ssEmployee.run [w, y]) 0 ws - below 18450000 ws.sum * 6200)
```

### Additional Medicare Tax over a year: right in total, however pay is split

- **Law:** IRC 3102(f)(1), a yearly $200,000 threshold per employer.
- **Says:** the sum withheld differs from 0.9% of the year's wages above $200,000 by at most half a cent per paycheck.
- **Why:** same reason as Social Security, for a threshold that starts the tax instead of ending it.

```lean
theorem additionalMedicare_year (ws : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) :
    2 * (100000 * overYear (fun w y => additionalMedicare.run [w, y]) 0 ws - above 20000000 ws.sum * 900) ≤ 100000 * ws.length ∧
    -(100000 * ws.length) ≤ 2 * (100000 * overYear (fun w y => additionalMedicare.run [w, y]) 0 ws - above 20000000 ws.sum * 900)
```

### FICA taxes are never negative and never exceed the wages

- **Law:** rates of 6.2%, 1.45% and 0.9%.
- **Says:** each employee deduction lies between zero and the paycheck, and all three together stay below 9% of it (plus rounding).
- **Why:** rules out sign errors and unit errors (dollars for cents, percent for fraction).

```lean
theorem fica_bounds (w y : Int) (hw : 0 ≤ w) :
    0 ≤ ssEmployee.run [w, y] ∧ 0 ≤ medicareEmployee.run [w] ∧ 0 ≤ additionalMedicare.run [w, y] ∧
    100 * (ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y]) ≤ 9 * w + 150
```

### Net earnings from self-employment are 92.35% of profit, with a $400 floor

- **Law:** IRC 1402(a)(12) deducts "one-half of the sum of the rates" (one-half of 15.3%); 1402(b)(2) excludes net earnings that "are less than $400"; 26 CFR 301.6313-1: "Fractional parts of a cent shall not be disregarded in the computation of taxes."
- **Says:** the result is profit times (1 - 15.3%/2) to the nearest cent, or zero when the exact product, before rounding, is below $400.
- **Why:** 92.35% never appears in the statute. Deriving it from the two rates in section 1401 proves the Schedule SE factor instead of copying it. The proof also fixes where the $400 test applies: after the 92.35% step and before rounding. An earlier version of this rule tested the rounded amount; the control group's independent reading exposed it (see the devlog).
- **Limits:** optional methods and church employee income are not covered.

```lean
theorem seNet_correct (p : Int) :
    ∃ n, Nearest n (p * 9235) 10000 ∧ seNet.run [p] = if p * 9235 < 40000 * 10000 then 0 else n
```

### Self-employment tax begins at a profit of $433.14, not $400

- **Law:** IRC 1402(a)(12) with 1402(b)(2); 26 CFR 301.6313-1.
- **Says:** a profit of $433.13 gives no net earnings, although 92.35% of it rounds to $400.00 (the exact product is $399.9956); $433.14 gives $400.00.
- **Why:** a concrete consequence that can be checked by hand.
- **Limits:** a filer who enters $400.00 on Schedule SE line 4c would pay $61.20 on a profit of $433.13; the statute does not require it.

```lean
theorem se_floor_edge : seNet.run [43313] = 0 ∧ halfUp.run [43313 * 9235, 10000] = 40000 ∧ seNet.run [43314] = 40000
```

### Social Security part of self-employment tax for 2026: wages use up the base first, and nothing is owed on less than $400

- **Law:** IRC 1401(a) 12.4 percent; 1402(b)(1) limits self-employment income to the wage base "minus the amount of the wages paid to such individual"; 1402(b)(2) leaves out net earnings that "are less than $400".
- **Says:** for net earnings of $400 or more, the tax is 12.4% of the part of net earnings that fits under $184,500 after counting wages, to the nearest cent; below $400 it is zero.
- **Why:** owners who also hold a job are the case most often computed wrong.
- **Limits:** $184,500 is the base for tax years that begin in 2026, which is a condition of the rule; for 2027 the Social Security Administration has announced $192,300. An earlier version charged $12.40 on earnings of $100; the second check of theorems against the law found that.

```lean
theorem seSs_correct (n w : Int) :
    (40000 ≤ n → Nearest (seSs.run [n, w]) ((below 18450000 (w + n) - below 18450000 w) * 12400) 100000) ∧ (n < 40000 → seSs.run [n, w] = 0)
```

### Medicare part of self-employment tax: 2.9% of all net earnings, and nothing on less than $400

- **Law:** IRC 1401(b)(1), 1402(b)(2).
- **Says:** exactly that, to the nearest cent.
- **Why:** correctness statement.

```lean
theorem seMed_correct (n : Int) : (40000 ≤ n → Nearest (seMed.run [n]) (n * 2900) 100000) ∧ (n < 40000 → seMed.run [n] = 0)
```

### Net earnings of $100 bear neither part of the tax; $400 bear both

- **Law:** IRC 1402(b)(2).
- **Says:** on $100 both parts are zero. On $400 they are $49.60 and $11.60.
- **Why:** the first version of these two rules tested the $400 only when it computed net earnings, so a user who entered $100 of net earnings got $12.40 and $2.90.

```lean
theorem se_parts_floor : seSs.run [10000, 0] = 0 ∧ seMed.run [10000] = 0 ∧ seSs.run [40000, 0] = 4960 ∧ seMed.run [40000] = 1160
```

### A self-employed person pays both halves of FICA

- **Law:** IRC 1401 compared with 3101 and 3111.
- **Says:** on the same base of $400 or more, the 12.4% and 2.9% taxes equal the employee and employer shares added together, to within one cent.
- **Why:** ties two separate chapters of the Code together; a wrong rate in either would break it.
- **Limits:** below $400 a self-employed person owes nothing, while an employee and an employer do.

```lean
theorem se_equals_both_halves (n y : Int) (hn : 40000 ≤ n) :
    let both := ssEmployee.run [n, y] + ssEmployer.run [n, y]
    seSs.run [n, y] - 1 ≤ both ∧ both ≤ seSs.run [n, y] + 1 ∧
    seMed.run [n] - 1 ≤ medicareEmployee.run [n] + medicareEmployer.run [n] ∧
    medicareEmployee.run [n] + medicareEmployer.run [n] ≤ seMed.run [n] + 1
```

Supporting lemmas: `overYear_drift`, `seNet_eval`.


## Federal penalties, estimated tax and interest, 2026

Source: [`proofs/TaxKernel/Federal/Penalties.lean`](TaxKernel/Federal/Penalties.lean)

Law: IRC 6651 (late return, late payment), 6654 and 6655 (estimated tax), 6698 and 6699 (late partnership and S corporation returns), 6721 and 6722 (information returns), 6621 and 6622
(interest rates and compounding), with the 2026 and 2027 amounts of Rev. Proc. 2025-32 and the quarterly revenue rulings. The late deposit penalty (IRC 6656) is in `Income.lean`.

What is left out, and why: interest on unpaid tax is "compounded daily" (IRC 6622(a)). The rule language has no loops, and the size of the daily rounding step is set by factor tables
(Rev. Proc. 95-17) that are not in the archive, so no rule here claims to give that amount. The additions for estimated tax are simple interest by law (IRC 6622(b)) and are covered.
`compound_ge_simple` and `year_at_seven` say how far simple interest falls short.

### An owner's installment is the nearest cent to a quarter of the safe amount for the year

- **Law:** IRC 6654(d)(1)(A): "the amount of any required installment shall be 25 percent of the required annual payment"; (c)(1): four installments.
- **Says:** whatever the seven answers are, the installment is the nearest cent to 25% of the result of the annual rule for the same answers. Of an annual amount of $4,321.01 it is $1,080.25, not $1,080.26.
- **Why:** without this only two worked examples covered the rule, both free of cents. A planted fault that always rounded up passed them (bench/mutation). It would ask for up to three cents too much a year.
- **Limits:** four rounded installments can differ from the annual amount by up to two cents. The quarter is not the rule for everyone: a farmer or fisherman has one installment, due the next January 15 (6654(i)(1)), and an owner whose income comes late in the year may pay less at first under the annualized method (6654(d)(2)). That neither applies are conditions of the rule.

```lean
theorem ownerInstallment_correct (t p a w s y z : Int) :
    Nearest (ownerInstallment.run [t, p, a, w, s, y, z]) (ownerAnnual.run [t, p, a, w, s, y, z] * 25000) 100000 ∧
    ownerAnnual.run [1000000, 432101, 0, 0, 1, 1, 0] = 432101 ∧ ownerInstallment.run [1000000, 432101, 0, 0, 1, 1, 0] = 108025
```

### Late return: 5% a month up to 25%, less the late payment penalty of the same months, with a floor after 60 days

- **Law:** IRC 6651(a)(1); (c)(1): the addition "shall be reduced by the amount of the addition under paragraph (2) ... for any month ... to which an addition to tax applies under both", but not below the minimum.
- **Says:** before the minimum, the penalty is the nearest cent to unpaid tax times 5% per started month (at most 25%) less 0.5% of the unpaid tax shown on the return for each of the first five months in which both penalties run. For an income tax return over 60 days late it is at least the smaller of $535 and the unpaid tax. It is never negative and never more than 25% of the unpaid tax or that minimum.
- **Why:** the two penalties overlap only while the late return penalty is still running, which is five months; subtracting all months of late payment gives too little.
- **Limits:** no fraud (15% a month), no reasonable cause. The overlap assumes the normal 0.5% rate, since a levy notice within five months of the due date is not realistic. The statute writes the minimum against the tax on the return; the unpaid part is used here, as subsection (b)(1) provides for paragraph (1).

```lean
theorem lateReturn_correct (x s m u f : Int) (hx : 0 ≤ x) (hs : 0 ≤ s) (hm : 0 ≤ m) (hu : 0 ≤ u) :
    ∃ p, Nearest p (lateReturnScaled x s m u) 100000 ∧ 0 ≤ p ∧ 100000 * p ≤ x * 25000 + 50000 ∧ lateReturn.run [x, s, m, u, f] = (if f = 1 then max p (min 53500 x) else p)
```

### The regulation's two examples come out to the cent

- **Law:** 26 CFR 301.6651-1(f), examples 1 and 2.
- **Says:** example 1 ($300 unpaid, $100 of it shown on the return, four months late, paid in the fifth month): $58 for the late return and $2.50 for the late payment. Example 2 ($500, eight months): $112.50 and $20.
- **Why:** official worked examples for the overlap.
- **Limits:** the archived text of example 1 prints $50 in its table, but its words say "$58" and $60 less $2 is $58, so the table has a misprint.

```lean
theorem late_examples : lateReturn.run [30000, 10000, 4, 5, 0] = 5800 ∧ latePayment.run [10000, 5, 0, 0, 0] = 250 ∧ lateReturn.run [50000, 50000, 8, 8, 0] = 11250 ∧ latePayment.run [50000, 8, 0, 0, 0] = 2000
```

### Late filing costs ten times as much as late payment, and both together cost 5% a month at first

- **Law:** IRC 6651(a)(1), (a)(2), (c)(1).
- **Says:** when a return and its payment are both m months late (m up to 5), the two penalties add up to 5% of the tax per month, to within one cent of separate rounding. However long it lasts, the two together stay at or below 47.5% of the tax (plus a cent), unless the $535 minimum applies.
- **Why:** the practical advice that follows is to file on time even without money. 47.5% is not in the statute; it is 22.5% plus 25%.

```lean
theorem late_both (x m : Int) (hx : 0 ≤ x) (hm : 0 ≤ m) :
    (m ≤ 5 → 100000 * (lateReturn.run [x, x, m, m, 0] + latePayment.run [x, m, 0, 0, 0]) ≤ x * (m * 5000) + 100000 ∧ x * (m * 5000) - 100000 ≤ 100000 * (lateReturn.run [x, x, m, m, 0] + latePayment.run [x, m, 0, 0, 0])) ∧
    100000 * (lateReturn.run [x, x, m, m, 0] + latePayment.run [x, m, 0, 0, 0]) ≤ x * 47500 + 100000
```

### A longer delay never lowers the late return penalty

- **Law:** IRC 6651(a)(1), (c)(1).
- **Says:** with everything else fixed, the penalty does not fall as the number of months late grows; crossing the 60-day line never lowers it either.
- **Why:** the subtraction of the other penalty grows with time too, so this is not obvious; it holds because 5% per month always outweighs 0.5%.

```lean
theorem lateReturn_mono (x s m m' u f : Int) (hx : 0 ≤ x) (h : m ≤ m') :
    lateReturn.run [x, s, m, u, f] ≤ lateReturn.run [x, s, m', u, f] ∧ lateReturn.run [x, s, m, u, 0] ≤ lateReturn.run [x, s, m, u, 1]
```

### Late payment: 0.5%, 1% or 0.25% per month of the smaller of the tax shown and the correct tax, 25% at most

- **Law:** IRC 6651(a)(2), (b)(2), (d)(1), (h); (c)(2): "If the amount required to be shown as tax on a return is less than the amount shown as tax on such return, subsections (a)(2) and (b)(2) shall be applied by substituting such lower amount."
- **Says:** take the smaller of the tax shown and the tax required, less what was paid. The penalty is the nearest cent to that amount times the sum of the monthly rates, capped at 25%; it is never negative, never above the cap, and the cap is reached after 50 months at the normal rate and not before.
- **Why:** the cap applies to the total over all three rates, not to each. An overstated return does not raise the penalty.
- **Limits:** the unpaid amount is the same in all months. If part was paid earlier, use the rule once for each part.

```lean
theorem latePayment_correct (shown required paid a b c : Int) (hp : paid ≤ min shown required) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    let owed := min shown required - paid
    let penalty := latePayment.run [shown - paid, a, b, c, max 0 (shown - required)]
    Nearest penalty (owed * min (a * 500 + b * 1000 + c * 250) 25000) 100000 ∧ 0 ≤ penalty ∧ 100000 * penalty ≤ owed * 25000 + 50000 ∧ (min (a * 500) 25000 = 25000 ↔ 50 ≤ a)
```

### A return that shows too much tax: the penalty runs on the correct tax

- **Law:** IRC 6651(c)(2).
- **Says:** a return shows $10,000, nothing is paid for one month, and only $8,000 was required. The penalty is $40, and $50 if the return was right.
- **Why:** this rule once gave $50 in both cases; a check of its theorem against the law found it.

```lean
theorem latePayment_overstated : latePayment.run [1000000, 1, 0, 0, 200000] = 4000 ∧ latePayment.run [1000000, 1, 0, 0, 0] = 5000
```

### Corporate estimated tax: the four installments add up to the required annual payment, also when the first is lowered

- **Law:** IRC 6655(d)(1), (d)(2)(B): the reduction of the first installment "shall be recaptured by increasing the amount of the next required installment".
- **Says:** for tax of $500 or more, the four installments together are the required annual payment to within two cents of quarter rounding. That payment is this year's tax for a large corporation, and the smaller of this year's and last year's tax for others. For a large corporation the first two installments together are always two quarters of this year's tax.
- **Why:** the catch-up in June is what large corporations miss. A rule that only lowers the first installment would leave a penalty from June on.
- **Limits:** the annualized and seasonal methods (6655(e)) can lower installments and are not covered; the grouping of related corporations for the $1,000,000 test is for the caller.

```lean
theorem corpInstallment_sum (c p u i : Int) (h : 50000 ≤ c) :
    corpAnnual c p u i - 2 ≤ corpTotal c p u i ∧ corpTotal c p u i ≤ corpAnnual c p u i + 2 ∧
    (100000000 ≤ i → corpInstallment.run [c, p, u, i, 1] + corpInstallment.run [c, p, u, i, 2] = 2 * quarter c)
```

### Corporate estimated tax edges: $500, and a year without tax gives no shelter

- **Law:** IRC 6655(f); (d)(1)(B), last sentence: last year counts only if its return showed "a liability for tax".
- **Says:** tax of $499.99 needs no installment; at $500 the first is $125. A corporation with $100,000 of tax now and zero last year must pay $25,000 each time, not zero.
- **Why:** the last case is the trap in the first profitable year of a start-up. For individuals the law is the opposite; see `owner_zero_prior`.
- **Limits:** the ordinary method. A corporation whose income comes late in the year may pay less at first under the annualized income method of 6655(e), even nothing in April; that it does not use this method is a condition of the rule.

```lean
theorem corpInstallment_edges : corpInstallment.run [49999, 0, 1, 0, 1] = 0 ∧ corpInstallment.run [50000, 0, 1, 0, 1] = 12500 ∧ corpInstallment.run [10000000, 0, 1, 0, 1] = 2500000 ∧
    corpInstallment.run [10000000, 1, 1, 0, 1] = 0
```

### Owner's safe amount: 90% of this year or 100% (110%) of last year, whichever is less

- **Law:** IRC 6654(d)(1)(B), (C), (e)(1).
- **Says:** if tax less withholding is $1,000 or more and last year is usable, the amount is the smaller of the two, each to the nearest cent; it is never more than 90% of this year's tax (plus half a cent), and paying either amount is enough. Below $1,000 nothing is required. This is for a person who owed some tax for last year; `owner_zero_prior` has the other case.
- **Why:** the last-year figure is known on January 1, so an owner with rising income can be safe without forecasting. The 110% step is a cliff at $150,000 ($75,000 separate) of last year's income, not of this year's.
- **Limits:** farmers and fishermen (66 2/3 percent, one installment) and the annualized method are not covered.

```lean
theorem ownerAnnual_correct (c p a w st : Int) (hc : 0 ≤ c) :
    (100000 ≤ c - w → ∃ x y, Nearest x (c * 90000) 100000 ∧ Nearest y (p * ownerPriorShare a st) 100000 ∧ ownerAnnual.run [c, p, a, w, st, 1, 0] = min x y ∧ ownerAnnual.run [c, p, a, w, st, 0, 0] = x) ∧
    (c - w < 100000 → ∀ u z, ownerAnnual.run [c, p, a, w, st, u, z] = 0) ∧ (∀ u z, 100000 * ownerAnnual.run [c, p, a, w, st, u, z] ≤ c * 90000 + 50000)
```

### An individual who owed nothing last year needs no estimated tax this year

- **Law:** IRC 6654(e)(2): no addition if "the preceding taxable year was a taxable year of 12 months", "the individual did not have any liability for tax for the preceding taxable year" and was "a citizen or resident of the United States throughout" it.
- **Says:** with that answer the required amount is zero, whatever this year brings and whether or not a return was filed. It is also zero if last year's return, for a full year, shows no tax.
- **Why:** the same facts give a corporation full installments (`corpInstallment_edges`). A business that changes form changes sides here.

```lean
theorem owner_zero_prior (c a w st : Int) (hc : 0 ≤ c) : (∀ p u, ownerAnnual.run [c, p, a, w, st, u, 1] = 0) ∧ ownerAnnual.run [c, 0, a, w, st, 1, 0] = 0
```

### No return filed last year because nothing was owed: no estimated tax

- **Law:** IRC 6654(e)(2).
- **Says:** $5,000 of tax this year needs $4,500 in advance if last year's return is missing, and nothing if there was no tax for last year.
- **Why:** this rule once asked only about the return and gave $4,500 in both cases.

```lean
theorem owner_not_filed : ownerAnnual.run [500000, 0, 0, 0, 0, 0, 1] = 0 ∧ ownerAnnual.run [500000, 0, 0, 0, 0, 0, 0] = 450000
```

### One dollar of last year's income can raise the safe amount by a tenth

- **Law:** IRC 6654(d)(1)(C)(i): income that "exceeds $150,000".
- **Says:** with $50,000 of tax last year and $100,000 this year, the safe amount is $50,000 at an income of exactly $150,000 and $55,000 one cent above; the quarterly installments are $12,500 and $13,750.
- **Why:** shows the cliff and that the limit itself is still on the good side.

```lean
theorem owner_cliff : ownerAnnual.run [10000000, 5000000, 15000000, 0, 1, 1, 0] = 5000000 ∧ ownerAnnual.run [10000000, 5000000, 15000001, 0, 1, 1, 0] = 5500000 ∧
    ownerInstallment.run [10000000, 5000000, 15000000, 0, 1, 1, 0] = 1250000 ∧ ownerInstallment.run [10000000, 5000000, 15000001, 0, 1, 1, 0] = 1375000
```

### All 25 published interest rates follow from one federal short-term rate per quarter

- **Law:** IRC 6621(a)(1), (a)(2), (c)(1); Rev. Ruls. 2025-22, 2026-5, 2026-10, 2026-15 and 2026-25; the IRS table of quarterly rates.
- **Says:** the rule takes only the published underpayment rate of each quarter and the statute's points. It returns 7, 6, 7, 7 and 8% for unpaid tax; 9, 8, 9, 9 and 10% for large corporations; the first series again for refunds to persons; 6, 5, 6, 6 and 7% for refunds to corporations; and 4.5, 3.5, 4.5, 4.5 and 5.5% above $10,000.
- **Why:** the last four series are printed in the rulings and were not used as inputs, so their agreement checks the rulings against the statute.

```lean
theorem irsRate_published : ([0, 1, 2, 3, 4].map fun k => [0, 1, 2, 3, 4].map fun q => irsRate.run [q, k]) =
    [[7000, 6000, 7000, 7000, 8000], [9000, 8000, 9000, 9000, 10000], [7000, 6000, 7000, 7000, 8000], [6000, 5000, 6000, 6000, 7000], [4500, 3500, 4500, 4500, 5500]]
```

### Addition for a short installment: simple interest by days, each quarter at its own rate, up to the last day the law counts, rounded once

- **Law:** IRC 6654(a), (b)(2)(A), 6655(a), (b)(2)(A): "the 15th day of the 4th month following the close of the taxable year"; 6655(g)(4)(E) "3rd month" for S corporations; 6655(g)(3) "5th month" for exempt organizations and private foundations; 6621(b)(2)(B): under section 6654 the rate of the third month "shall also apply during the first 15 days of the 4th month"; 6622(b): daily compounding "shall not apply" here.
- **Says:** the addition is the nearest cent to the shortfall times the sum over quarters of days times rate, divided by 365. Of the days from January 1, 2027, an S corporation (2) counts 74, to March 15. Of the days from April 1, a person or a C corporation counts 15, an exempt organization (3) 45, an S corporation none. These April days bear the first-quarter rate of 8% for persons and the rate of the second quarter for all others. The addition is never negative, grows with every number of days, and is zero without days.
- **Why:** rounding each quarter separately, or applying one rate to the whole period, gives a different amount; the 2026 rate changes three times. The extension of the March rate to April 15 is written for section 6654 only.
- **Limits:** installments for calendar year 2026. The rate for April to June 2027 was not published when this was written, so it is an input. Payments are applied to the oldest installment first; the caller does that.

```lean
theorem estAddition_correct (x k a b c d e r a' b' c' d' e' : Int) (hx : 0 ≤ x) (hr : 0 ≤ r) (h : 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ 0 ≤ d ∧ 0 ≤ e) (h' : a ≤ a' ∧ b ≤ b' ∧ c ≤ c' ∧ d ≤ d' ∧ e ≤ e') :
    Nearest (estAddition.run [x, k, a, b, c, d, e, r]) (x * (a * 6000 + b * 7000 + c * 7000 + winterDays k d * 8000 + springDays k e * (if k = 0 then 8000 else r))) 36500000 ∧ 0 ≤ estAddition.run [x, k, a, b, c, d, e, r] ∧
    estAddition.run [x, k, a, b, c, d, e, r] ≤ estAddition.run [x, k, a', b', c', d', e', r] ∧ estAddition.run [x, k, 0, 0, 0, 0, 0, r] = 0
```

### Skipping all of 2026's first installment costs about 7%, and the last day depends on who owes it

- **Law:** as above; April 15, 2026 to April 15, 2027 is 365 days (76 + 92 + 92 + 90 + 15).
- **Says:** $10,000 due April 15, 2026 and not paid by May 15, 2027 costs a person $707.95, whatever the rate from April 2027 is. If that rate were 7%, it would cost a C corporation $703.84, an S corporation $640.00 and an exempt organization $761.37.
- **Why:** a concrete figure for the price of not paying estimated tax, to compare with a loan, and one case for each last day. The 7% is an assumption of this example, not a published rate.

```lean
theorem estAddition_year : (76 + 92 + 92 + 90 + 15 : Int) = 365 ∧ (∀ r, estAddition.run [1000000, 0, 76, 92, 92, 90, 45, r] = 70795) ∧
    estAddition.run [1000000, 1, 76, 92, 92, 90, 45, 7000] = 70384 ∧ estAddition.run [1000000, 2, 76, 92, 92, 90, 45, 7000] = 64000 ∧ estAddition.run [1000000, 3, 76, 92, 92, 90, 45, 7000] = 76137
```

### Simple interest never overstates compound interest

- **Law:** IRC 6622(a): interest on unpaid tax is "compounded daily".
- **Says:** for a daily rate of r/D, growth over n days with daily compounding, ((D + r)/D)^n, is at least 1 + n x r/D. Written without fractions.
- **Why:** this is why the kernel offers no rule for interest on unpaid tax: a simple-interest figure would always be too low or equal, never too high, and must not be shown as the amount due.
- **Limits:** exact arithmetic; the official daily rounding is not archived.

```lean
theorem compound_ge_simple (D r : Int) (hD : 0 ≤ D) (hr : 0 ≤ r) (n : Nat) : (D + n * r) * D ^ n ≤ (D + r) ^ n * D
```

### One year at 7% compounded daily is 7.25%, not 7%

- **Law:** IRC 6622(a).
- **Says:** (1 + 0.07/365)^365 lies between 1.0725 and 1.0726.
- **Why:** puts a number on the gap: about $25 a year on $10,000 of unpaid tax.

```lean
theorem year_at_seven : 10725 * (36500000 : Nat) ^ 365 < 10000 * (36500000 + 7000) ^ 365 ∧ 10000 * (36500000 + 7000) ^ 365 < 10726 * (36500000 : Nat) ^ 365
```

### Late partnership or S corporation return: $260 per owner and month, twelve months at most, tax or no tax

- **Law:** IRC 6698, 6699; Rev. Proc. 2025-32, secs. 4.55 and 4.56.
- **Says:** the penalty is exactly 260 dollars x owners x months, the same for both kinds of business, and stays at $3,120 per owner from month 12 on.
- **Why:** owners expect no penalty when the business itself owes no tax. A two-member company one day late owes $520.
- **Limits:** nothing is owed if the business shows reasonable cause for the delay (6698(a), 6699(a)); that it did not is a condition of the rule.

```lean
theorem passThrough_correct (n m k : Int) : passThroughLate.run [n, m, k] = n * min m 12 * 26000 ∧ (12 ≤ m → passThroughLate.run [n, m, k] = n * 312000) ∧ passThroughLate.run [2, 1, 0] = 52000
```

### Information returns: three prices, three caps, and one cap over everything

- **Law:** IRC 6721(a)(1), (b), (d); Rev. Proc. 2025-32, sec. 4.57.
- **Says:** the total never exceeds $4,191,500 ($1,397,000 for a small business), never exceeds $340 per return, never falls when there are more bad returns, and is never higher for a small business. Below the caps it is exactly $340, $130 and $60 per return.
- **Why:** the overall cap in (a)(1) covers "all such failures during any calendar year", so it also limits returns corrected in time.
- **Limits:** before the exception for a few small errors, see `infoReturns_correct`. Covers returns to the government; run it again for the copies to payees (6722). The ruling prints "August 1, 2026" for returns due in 2027, which looks like a slip for 2027.

```lean
theorem infoCounted_correct (a b c a' b' c' s : Int) (h : 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c) (h' : a ≤ a' ∧ b ≤ b' ∧ c ≤ c') :
    infoCounted.run [a, b, c, s] ≤ (if s = 1 then 139700000 else 419150000) ∧ infoCounted.run [a, b, c, s] ≤ 34000 * (a + b + c) ∧ infoCounted.run [a, b, c, s] ≤ infoCounted.run [a', b', c', s] ∧
    infoCounted.run [a, b, c, 1] ≤ infoCounted.run [a, b, c, 0] ∧ (a ≤ 1000 → b ≤ 5000 → c ≤ 4000 → infoCounted.run [a, b, c, 1] = 34000 * a + 13000 * b + 6000 * c)
```

### Small errors: up to ten returns, or half a percent, are free, and the rule picks the ones that save the most

- **Law:** IRC 6721(c)(1), (2), 6722(c)(1), (2); 26 CFR 301.6721-1(d)(2): if there are more than the allowed number, the exception "applies to those returns that will afford the filer the greatest reduction in penalty."
- **Says:** let x of the returns fixed by August 1 and y of those fixed within 30 days be free, each at most the number that was on time and only had wrong content, and together at most the greater of 10 and half a percent of all returns. The rule's amount is the penalty for some such choice, and no such choice gives less.
- **Why:** this is the regulation's own wording. Because each price group has a cap, taking the $130 returns first is not always best; the rule compares both orders and the proof shows that nothing in between is better.
- **Limits:** returns that stay wrong after August 1 are never free.

```lean
theorem infoReturns_correct (a b c s e f n : Int) (h : 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c) (he : 0 ≤ e ∧ 0 ≤ f) :
    (∃ x y, 0 ≤ x ∧ x ≤ min e b ∧ 0 ≤ y ∧ y ≤ min f c ∧ x + y ≤ infoAllowance n ∧ infoReturns.run [a, b, c, s, e, f, n] = infoCounted.run [a, b - x, c - y, s]) ∧
    (∀ x y, 0 ≤ x → x ≤ min e b → 0 ≤ y → y ≤ min f c → x + y ≤ infoAllowance n → infoReturns.run [a, b, c, s, e, f, n] ≤ infoCounted.run [a, b - x, c - y, s])
```

### Eleven small errors: ten are free

- **Law:** IRC 6721(c).
- **Says:** one return filed on time and corrected in July costs nothing. Of eleven such returns one costs $130. A business with 10,000 returns that corrects 70 in July pays for 20 of them (50 are half a percent), $2,600. A late return is never free.
- **Why:** this rule once charged $130 for the first case. The third case has the facts of Example 1 of 26 CFR 301.6721-1(d)(3), at the amount for 2027.

```lean
theorem infoReturns_small_errors : infoReturns.run [0, 1, 0, 1, 1, 0, 1] = 0 ∧ infoReturns.run [0, 11, 0, 1, 11, 0, 100] = 13000 ∧
    infoReturns.run [0, 70, 0, 0, 70, 0, 10000] = 260000 ∧ infoReturns.run [0, 1, 0, 1, 0, 0, 1] = 13000
```

### Counterexample: correcting a return sooner can raise the total penalty

- **Law:** IRC 6721(b)(1)(B), (b)(2)(B): each correction period has its own cap.
- **Says:** 17,000 returns all corrected by August 1 cost $2,095,500, the cap. If one of them had been corrected within 30 days, the total would be $2,095,560.
- **Why:** "earlier is never worse" is false once a cap is reached, because the early return moves to a period whose cap still has room. The effect is $60 per return and matters only to very large filers.

```lean
theorem infoReturns_sooner_costs_more : infoReturns.run [0, 17000, 0, 0, 0, 0, 17000] = 209550000 ∧ infoReturns.run [0, 16999, 1, 0, 0, 0, 17000] = 209556000
```

### Ignoring a return on purpose: 10% of the amount, at least $690

- **Law:** IRC 6721(e)(2)(A), 6722(e)(2)(A); Rev. Proc. 2025-32, sec. 4.57(3).
- **Says:** the penalty is the larger of $690 and the nearest cent to 10% of the unreported amount; it is $690 up to an amount of $6,900.
- **Why:** for a contractor paid $50,000 without a Form 1099 this is $5,000, against $340 for a mere oversight.
- **Limits:** returns required to be filed in 2027, and only kinds of return for which the law takes 10%. Broker, partnership interest and donated property returns have 5%, cash reports a floor of $25,000, and mortgage interest returns no percentage at all (6721(e)(2)(A) to (C)). Both are conditions of the rule.

```lean
theorem infoIntentional_correct (x : Int) : (∃ t, Nearest t (x * 10000) 100000 ∧ infoIntentional.rule.run [x] = max 69000 t) ∧ (x ≤ 690000 → infoIntentional.rule.run [x] = 69000) ∧ infoIntentional.rule.run [5000000] = 500000
```

Supporting lemmas: `lateReturn_eval`, `corpInstallment_eval`, `ownerAnnual_eval`, `two_orders`.


## Lines of a 2026 individual return in whole dollars

Source: [`proofs/TaxKernel/Federal/Return.lean`](TaxKernel/Federal/Return.lean)

The other rules answer to the cent. A filed return is different in two ways. Filers and tax software round every line to whole dollars (Instructions for Form 1040, "Rounding Off to Whole Dollars";
IRC 6102(a)(2)), so an amount that a later line uses is already rounded. And a person who does not itemize and has less than $100,000 of taxable income must take the tax from the official Tax Table (IRC 3(a)),
which taxes the middle of a row, not the exact income.

Every rule here is one such line. Amounts stay in cents, as everywhere in the kernel; the results are multiples of 100. The forms and the Tax Table quoted are final, with one exception: Form 8995 for 2026 exists only as an IRS draft
(November 2026). Pub. 560 and the instructions for Form 1040, from which the SEP worksheet and the notes on rounding come, are drafts as well.

### A line in whole dollars is the nearest whole dollar, and 50 cents go up

- **Law:** IRC 6102(a)(2): the fraction "shall be disregarded unless it amounts to one-half dollar or more"; Instructions for Form 1040: "$1.39 becomes $1 and $2.50 becomes $3."
- **Says:** the result is a multiple of a dollar, at most half a dollar away, with halves going up; the two examples of the instructions come out; and an amount already in whole dollars does not change.
- **Why:** every line of the return passes through this rounding, and a rule that dropped cents would lose up to a dollar on every line.

```lean
theorem lineWhole_correct (a : Int) : WholeOf (lineWhole.run [a]) a 1 ∧ lineWhole.run [139] = 100 ∧ lineWhole.run [250] = 300 ∧ lineWhole.run [100 * a] = 100 * a
```

### Schedule SE in whole dollars: each line is the nearest dollar to what the law says of the line before

- **Law:** IRC 1402(a)(12), (b)(1), (b)(2); 1401(a), (b)(1); 164(f)(1); Schedule SE (2026), lines 4a to 13.
- **Says:** for the profit on line 3, which adds all businesses and farms, net earnings are the nearest dollar to 92.35% of it, and zero exactly when 92.35% is less than $400 before rounding; the Social Security part is 12.4% of the smaller of net earnings and $184,500 less wages; the Medicare part is 2.9% of net earnings; the deduction is half of the tax. Each to the nearest dollar, halves up.
- **Why:** this is how a return is filed. It fixes all four results for every input.
- **Limits:** the wage base of $184,500 is that of 2026. The farm and nonfarm optional methods and church employee income are not here. The conditions of the rules say so. At a profit of $433 the printed form, rounded line by line, would call $400 of net earnings taxable; the statute does not.

```lean
theorem lineSe_correct (p n w t : Int) :
    (40000 * 10000 ≤ p * 9235 → WholeOf (lineSeNet.run [p]) (p * 9235) 10000) ∧ (p * 9235 < 40000 * 10000 → lineSeNet.run [p] = 0) ∧
    WholeOf (lineSeSs.run [n, w]) (min n (max 0 (18450000 - w)) * 124) 1000 ∧ WholeOf (lineSeMed.run [n]) (n * 29) 1000 ∧ WholeOf (lineSeHalf.run [t]) t 2
```

### Additional Medicare Tax of a single business owner: 0.9% of net earnings above $200,000, to the nearest dollar

- **Law:** IRC 1401(b)(2)(A)(iii); Form 8959 (2026), lines 8 to 13.
- **Says:** exactly that, for every amount; so nothing is due up to $200,000.
- **Why:** an owner whose taxable income is still low enough for the simple business deduction can be above this limit, so the return needs the line.
- **Limits:** not married and no wages. Wages use up part of the $200,000.

```lean
theorem lineAddMed_correct (n : Int) : WholeOf (lineAddMed.run [n]) (max 0 (n - 20000000) * 9) 1000 ∧ (n ≤ 20000000 → lineAddMed.run [n] = 0)
```

### The lines of Form 8995: 20% to the nearest dollar, $400 at least from $1,000 of business income, and only up to the income limit

- **Law:** IRC 199A(a), (b)(3)(A), (i); Form 8995 (2026): "at or below $201,750 ($201,775 if married filing separately; $403,500 if married filing jointly)".
- **Says:** lines 5 and 14 are the nearest dollar to a fifth; line 16 is $400 exactly when business income is at least $1,000 and zero otherwise; the form may be used exactly when taxable income does not exceed the limit of the filing status.
- **Why:** one dollar over the limit starts another computation, with wages and property. The answer must change there and nowhere else.
- **Limits:** the theorem fixes the test of the amounts. Two other facts decide as well and are conditions of the rules: a patron of an agricultural or horticultural cooperative may not use Form 8995 at any income, and the $400 need a business in which the person materially participates.

```lean
theorem line8995_correct (a s : Int) :
    WholeOf (lineTwenty.run [a]) a 5 ∧ lineQbiMin.run [a] = (if 100000 ≤ a then 40000 else 0) ∧
    (lineQbiSimple.run [a, s] = 1 ↔ a ≤ if s = 1 then 40350000 else if s = 3 then 20177500 else 20175000) ∧ (lineQbiSimple.run [a, s] = 1 ∨ lineQbiSimple.run [a, s] = 0)
```

### For 2026 and without children, the earned income credit is phased out completely once adjusted gross income or earned income reaches $19,540

- **Law:** IRC 32(a)(2)(B): the credit falls with "the adjusted gross income (or, if greater, the earned income)"; Rev. Proc. 2025-32, sec. 4.06: completed phaseout amount without children, not a joint return, $19,540.
- **Says:** the answer is 1 when both amounts are below $19,540 and 0 as soon as one of them is not.
- **Why:** a calculator that does not compute this credit must notice when it could be due. Below the limit it refuses. Health insurance and a SEP lower adjusted gross income but not earned income, so looking at adjusted gross income alone would refuse people who cannot get the credit.
- **Limits:** this is the test of the completed phase-out and nothing more. An answer of 1 does not say that a credit is due: a person below 25 or without earned income gets none at any income, and the rule does not ask. The amount is that of 2026, for a person without a qualifying child who does not file a joint return. The conditions of the rule say so.

```lean
theorem lineEic_correct (a e : Int) : lineEic.run [a, e] = if a < 1954000 ∧ e < 1954000 then 1 else 0
```

### The SEP limit is 25% of what is left after the contribution, at most $72,000, to the nearest dollar

- **Law:** IRC 404(h)(1)(C): "shall not exceed 25 percent of the compensation"; 404(a)(8)(D) and 401(c)(2)(A)(v): the compensation of an owner is earned income after this very deduction; 415(c)(1)(A) and Notice 2025-67: $72,000; Pub. 560 (2026), ch. 5: the worksheet, whose example rounds to whole dollars.
- **Says:** for n cents of net profit less half of self-employment tax the limit is n/5 to the nearest dollar, or $72,000 if that is less. Every contribution in whole dollars that keeps to the words of the statute, that is c ≤ 25% of (n - c) and c ≤ $72,000, is within the limit. In the other direction, a contribution within the limit is at most 62.5 cents above 25% of (n - c), which is the rounding.
- **Why:** the statute defines the limit through itself. The theorem shows that the 20% of the IRS worksheet is that limit and not another one.
- **Limits:** this bounds the rounded line of the worksheet, up to half a dollar beside the exact limit. Whether the money really paid in keeps to the exact limit is `lineSepExcess_correct`. One plan, for the owner only, at the full rate of 25%; an agreement can set less. The $360,000 of compensation that may be counted is in the rule and never decides, because 25% of it is $90,000.

```lean
theorem lineSep_correct (n : Int) :
    (∃ m, WholeOf m n 5 ∧ lineSepLimit.run [n] = min m 7200000) ∧
    (∀ k, 100 * (100 * k) ≤ 25 * (n - 100 * k) → 100 * k ≤ 7200000 → 100 * k ≤ lineSepLimit.run [n]) ∧
    (∀ c, c ≤ lineSepLimit.run [n] → 1000 * c ≤ 250 * (n - c) + 62500 ∧ c ≤ 7200000)
```

### A SEP contribution has a part above the limit unless it keeps to the words of the statute, to the cent

- **Law:** IRC 404(h)(1)(C): "shall not exceed 25 percent of the compensation", which for an owner is earned income after the contribution (404(a)(8)(D), 401(c)(2)(A)(v)); 415(c)(1)(A) and Notice 2025-67: $72,000.
- **Says:** for a contribution of c cents and n cents of net profit less half of self-employment tax, the part above the limit is zero exactly when c is at most 25% of (n - c) and at most $72,000. Otherwise, taking the part away leaves the largest number of cents that satisfies both.
- **Why:** a review paid in $72,000.49. The rounded line showed $72,000, and nobody was told that 49 cents were too much.
- **Limits:** n is made of whole-dollar lines of the return, so the percentage is that of the return and not of the unrounded books. One plan, for the owner only, at the full rate of 25%.

```lean
theorem lineSepExcess_correct (c n : Int) :
    (lineSepExcess.run [c, n] = 0 ↔ 100 * c ≤ 25 * (n - c) ∧ c ≤ 7200000) ∧
    (0 < lineSepExcess.run [c, n] → ∀ k, k ≤ c - lineSepExcess.run [c, n] ↔ 100 * k ≤ 25 * (n - k) ∧ k ≤ 7200000)
```

### The health insurance deduction is the largest amount that neither the premiums nor the earned income is below

- **Law:** IRC 162(l)(1), (l)(2)(A): no deduction "to the extent that the amount of such deduction exceeds the taxpayer's earned income"; 401(c)(2)(A)(v), (vi); Form 7206 (2026), lines 8 to 14.
- **Says:** if the SEP deduction is at most the net profit less half of self-employment tax, the deduction is at most the premiums and at most what is left after the SEP, and no larger amount has both properties. If the SEP deduction were more than that, nothing would be deducted.
- **Why:** a deduction above earned income is the usual mistake in a year with a small profit.
- **Limits:** premiums for long-term care and policies with a premium tax credit follow other limits. The conditions of the rule name them.

```lean
theorem lineHealth_correct (p e s : Int) (hp : 0 ≤ p) :
    (s ≤ e → lineHealth.run [p, e, s] ≤ p ∧ lineHealth.run [p, e, s] ≤ e - s ∧ ∀ c, c ≤ p → c ≤ e - s → c ≤ lineHealth.run [p, e, s]) ∧ (e < s → lineHealth.run [p, e, s] = 0)
```

### Qualified business income falls by each of the three deductions of the owner, dollar for dollar

- **Law:** 26 CFR 1.199A-3(b)(1)(vi): the deductible part of self-employment tax, "the self-employed health insurance deduction under section 162(l), and the deduction for contributions to qualified retirement plans under section 404" belong to the business.
- **Says:** business income plus the three deductions is the net profit, as long as the profit covers them; otherwise business income is zero.
- **Why:** the deduction is a fifth of the smaller of business income and taxable income. Where business income decides, leaving one of the three out makes the deduction too large by a fifth of it. In a return with one business and nothing else taxable income usually decides, so the mistake would not show in the tax; the line itself would still be wrong.
- **Limits:** one business, so nothing has to be divided.

```lean
theorem lineQbiIncome_correct (p h s x : Int) :
    (h + s + x ≤ p → lineQbiIncome.run [p, h, s, x] + h + s + x = p) ∧ (p < h + s + x → lineQbiIncome.run [p, h, s, x] = 0)
```

### Income tax on Form 1040, line 16: below $100,000 the tax on the middle of the table row, from there on the exact tax, to the nearest dollar

- **Law:** IRC 3(a)(1) ("In lieu of the tax imposed by section 1 ... a tax determined under tables"); Tax Table and Tax Computation Worksheet (Pub. 1040, 2026).
- **Says:** a taxable income below $100,000 lies in its row, and the tax is the rate schedule applied to the middle of that row, to the nearest dollar with halves up; from $100,000 on it is the schedule applied to the income itself. The example printed in the table comes out: $2,543 for a couple with $25,300, and $2,791 for a single person.
- **Why:** a filer without itemized deductions must use the table, so an exact computation gives a wrong line 16, by up to $6 at 24%.
- **Limits:** that the official table is computed this way is confirmed by comparing the first and the last whole dollar of every row and status (bench/return), not by the statute, which leaves the form of the table to the Secretary. Ordinary income only, and no foreign income excluded on Form 2555: these are conditions of the rule, see `lineTax_foreign_income`.

```lean
theorem lineTax_correct (t s : Int) (h : 0 ≤ t) :
    (t < 10000000 → (tableRowOf t).1 ≤ t ∧ t < (tableRowOf t).2 ∧ WholeOf (lineTax.run [t, s]) (tableSpec (((tableRowOf t).1 + (tableRowOf t).2) / 2) s) 100000) ∧
    (10000000 ≤ t → WholeOf (lineTax.run [t, s]) (tableSpec t s) 100000) ∧ lineTax.run [2530000, 1] = 254300 ∧ lineTax.run [2530000, 0] = 279100
```

### With excluded foreign income the table alone gives too little

- **Law:** IRC 911(f); Instructions for Form 1040 (2026 draft), line 16, Foreign Earned Income Tax Worksheet: the tax on taxable income plus the excluded amount, less the tax on the excluded amount.
- **Says:** a single person with $25,300 of taxable income pays $2,791. If that person had also excluded $100,000 of foreign earned income, the worksheet gives the tax on $125,300 less the tax on $100,000, which is $5,958.
- **Why:** the rule gave $2,791 in both cases. It does not compute the worksheet; a condition now asks about Form 2555.
- **Covers:** Form1040Tax

```lean
theorem lineTax_foreign_income : lineTax.run [2530000, 0] = 279100 ∧ lineTax.run [2530000 + 10000000, 0] - lineTax.run [10000000, 0] = 595800
```


## Federal taxes, penalties and credits that only special cases meet, 2026

Source: [`proofs/TaxKernel/Federal/Special.lean`](TaxKernel/Federal/Special.lean)

Law: IRC 6662, 6663, 6657, 6672, 6676 (penalties); 4971, 4972, 4975, 4979, 4980 (retirement plans); 280G, 4999 (golden parachutes); 4911, 4912, 4940 to 4945, 4955, 4958, 4960, 4966 to 4968 (exempt organizations);
4985, 5891, 4980B, 4980D, 5000 (stock of expatriated companies, structured settlements, health plans); 3405 (pension withholding); 3201, 3221, 3241 (railroads); 3121(a)(7), 3306(c)(2) as stated in IRS Pub. 15
(household workers); 831(b), 6225, 7519, 884, 887, 4981, 4982, 4671, 5000C (businesses of special kinds); 19 CFR 24.23 (customs processing fees); 41, 45E, 45F, 45P, 45R, 45S (credits); 170(b)(1)(I).

Facts that need judgement (was it fraud, who was responsible, does a treaty apply, is an entry formal) are inputs. A rule answers only: given that fact, how much?

What is left out, and why: customs duties themselves (the tariff schedule is a set of tables by product and origin that is not archived); tier 1 railroad taxes for years after 2026; periodic pension payments, which use the wage
tables in `Withholding.lean`; the overall limit on business credits (IRC 38(c)); the indexed pay limit of 45S. `research/notes-federal-special.md` has the details.

### Personal penalty for unpaid payroll tax: everything withheld, nothing of the employer's own share

- **Law:** IRC 6672(a): "a penalty equal to the total amount of the tax evaded, or not collected, or not accounted for and paid over."
- **Says:** for a responsible person the penalty is withheld income tax plus the employees' share less what was paid over, never below zero; for anyone else it is zero. For one paycheck on which nothing was paid over, the penalty and the employer's own 6.2% and 1.45% together are exactly the whole payroll tax.
- **Why:** owners who pay suppliers first often do not know that this debt follows them personally, even when the company is gone. The second part shows which half of Form 941 is at stake.
- **Limits:** who was responsible and willful is a question of fact and an input. Several people can each be liable for the full amount, but the IRS collects it once.

```lean
theorem trustFund_correct (a b p w y t : Int) (h : 0 ≤ t ∧ 0 ≤ ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y]) :
    trustFund.run [a, b, p, 1] = max 0 (a + b - p) ∧ trustFund.run [a, b, p, 0] = 0 ∧
    trustFund.run [t, ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y], 0, 1] + (ssEmployer.run [w, y] + medicareEmployer.run [w]) =
      t + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y] + ssEmployer.run [w, y] + medicareEmployer.run [w]
```

### Accuracy and fraud penalties: six causes, one rate each, fraud always the highest

- **Law:** IRC 6662(a), (h), (i), (j), (l); 6663(a); 6662(b): the accuracy penalty "shall not apply to any portion of an underpayment on which a penalty is imposed under section 6663."
- **Says:** once the annual threshold applies, the rate table gives the nearest cent to the underpayment times 20, 40, 40, 40, 50 or 75% in the order of the table, and no cause costs more than fraud.
- **Why:** the cause is chosen once for each part of the underpayment, so rates cannot be added up by mistake.
- **Limits:** use the separate understatement rule for the energy credit percentage. Check transfer pricing and the section 6676 overlap separately.

```lean
theorem accuracy_rates_correct (x : Int) (n : Nat) (h : n < 6) :
    Nearest (accuracyRates.rule.run [x, n]) (x * (accuracyRates.items[n]).value) 100000 ∧ accuracyRates.items.map Item.value = [20000, 40000, 40000, 40000, 50000, 75000] ∧
    (0 ≤ x → accuracyRates.rule.run [x, n] ≤ accuracyRates.rule.run [x, 5])
```

### When an understatement is "substantial": both limits must be passed, and passed strictly

- **Law:** IRC 6662(d)(1)(A), (B), (C): "exceeds the greater of ... 10 percent of the tax required to be shown ... or $5,000"; for corporations "exceeds the lesser of" 10 percent (or, if greater, $10,000) and $10,000,000.
- **Says:** the flag is 1 exactly when the understatement is above the larger of 10% (5% with a QBI deduction) of the correct tax and $5,000. For a corporation it is 1 exactly when the understatement is above the smaller of $10,000,000 and the larger of 10% and $10,000. The comparison is exact, without rounding.
- **Why:** the QBI line matters most here: nearly every profitable small business owner claims that deduction and so has half the margin of an employee.
- **Limits:** these three comparisons use zero reductions. The general theorem handles supported reductions.

```lean
theorem substantial_correct (u t : Int) :
    (substantial.run [u, t, 0, 0,0,0] = 1 ↔ max (t * 10000) (500000 * 100000) < u * 100000) ∧ (substantial.run [u, t, 1, 0,0,0] = 1 ↔ max (t * 5000) (500000 * 100000) < u * 100000) ∧
    (substantial.run [u, t, 2, 0,0,0] = 1 ↔ min (max (t * 10000) (1000000 * 100000)) (1000000000 * 100000) < u * 100000)
```

### The QBI deduction halves the room for error

- **Law:** IRC 6662(d)(1)(A), (C).
- **Says:** on a correct tax of $100,000, an understatement of $6,000 is not substantial for most people, is substantial for someone who claims the QBI deduction, and is not for a corporation. Exactly $5,000 is not substantial for anybody.
- **Why:** a concrete case for the difference between the three tests.

```lean
theorem substantial_examples : [0, 1, 2].map (fun k => substantial.run [600000, 10000000, k, 0,0,0]) = [0, 1, 0] ∧ [0, 1, 2].map (fun k => substantial.run [500000, 10000000, k, 0,0,0]) = [0, 0, 0]
```

### Bounced payment: never more than the payment, and no jump at $1,250

- **Law:** IRC 6657: 2 percent, "except that if the amount of such instrument is less than $1,250, the penalty under this section shall be $25 or the amount of such instrument, whichever is the lesser."
- **Says:** from $1,250 the penalty is the nearest cent to 2%; below, it is the smaller of $25 and the payment. It is never negative, never above the payment, never falls as the payment grows, and is $25 on both sides of $1,250.
- **Why:** 2% of $1,250 is $25, so Congress chose the two numbers to meet; a wrong pair would show up here.
- **Limits:** the regulation in the archive (26 CFR 301.6657-1) still has the older figures of 1%, $500 and $5. The statute controls.

```lean
theorem badCheck_correct (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    (125000 ≤ x → Nearest (badCheck.run [x]) (x * 2000) 100000) ∧ (x < 125000 → badCheck.run [x] = min 2500 x) ∧ 0 ≤ badCheck.run [x] ∧ badCheck.run [x] ≤ x ∧ badCheck.run [x] ≤ badCheck.run [y] ∧
    badCheck.run [124999] = 2500 ∧ badCheck.run [125000] = 2500
```

### Eight more percentage taxes: rate times amount, to the nearest cent

- **Law:** IRC 6676(a), 4940(a), 4985(a) with 1(h)(1)(D), 5000(a), 887(a), 4671(b)(2), 5000C(a).
- **Says:** the penalty for an excessive refund claim is 20%; a foundation's tax on investment income 1.39%; the tax on insider stock pay in an expatriation 20%; the tax on a health plan that shifts costs to Medicare 25%; the tax on foreign carriers 4%; the fallback tax on imported substances 10%; the tax on foreign federal contractors 2%. Each is the nearest cent, halves up.
- **Why:** these taxes have no brackets, caps or thresholds, so the family theorem `Flat.correct` says all there is to say. `Flat.nonneg_mono` and `Flat.split` hold for them too.
- **Limits:** whether the tax applies at all (reasonable cause, a treaty or reciprocal exemption, a qualified order, a country with a procurement agreement) is for the caller.

```lean
theorem special_flat_correct (x : Int) :
    Nearest (excessRefund.rule.run [x]) (x * 20000) 100000 ∧ Nearest (foundation.rule.run [x]) (x * 1390) 100000 ∧ Nearest (insider.rule.run [x]) (x * 20000) 100000 ∧
    Nearest (nonconform.rule.run [x]) (x * 25000) 100000 ∧ Nearest (shipping.rule.run [x]) (x * 4000) 100000 ∧ Nearest (importedSubstance.rule.run [x]) (x * 10000) 100000 ∧
    Nearest (procurement.rule.run [x]) (x * 2000) 100000
```

### Prohibited transactions: 15% of the value on the day for each started year, plus the whole highest value if it is not undone

- **Law:** IRC 4975(a) "15 percent of the amount involved ... for each year (or part thereof) in the taxable period"; (b) "100 percent of the amount involved" if not corrected; (f)(4): for (a) the value "as of the date on which the prohibited transaction occurs", for (b) "the highest fair market value during the taxable period".
- **Says:** with x the value on the day and h the highest value in the period, the tax is the nearest cent to x × 15% × years, plus max(x, h) if uncorrected. h has no effect on a corrected transaction. $1,000 that rose to $1,500, two started years, not corrected: $1,800. $10,000 without a change in value, three started years, not corrected: $14,500.
- **Why:** the two levels use two values of the same thing. With one value the second tax is too low whenever the property gained value.
- **Limits:** a loan or a lease counts as a new transaction each year, so its tax is the sum of several runs of this rule.

```lean
theorem prohibited_correct (x n h : Int) :
    Nearest (prohibited.run [x, n, 0, h]) (x * (n * 15000)) 100000 ∧ Nearest (prohibited.run [x, n, 1, h]) (x * (n * 15000) + max x h * 100000) 100000 ∧
    prohibited.run [100000, 2, 1, 150000] = 180000 ∧ prohibited.run [1000000, 3, 1, 1000000] = 1450000 ∧ prohibited.run [1000000, 7, 0, 0] = 1050000
```

### Retirement plan excise taxes: eight failures, eight rates

- **Law:** IRC 4972(a), 4979(a), 4971(a)(1) to (3), 4971(b), 4980(a), (d)(1).
- **Says:** the tax is the nearest cent to the amount times 10, 10, 10, 5, 10, 100, 20 or 50% in the order of the table.
- **Why:** a multiemployer plan pays half the rate of a single-employer plan for the same shortfall, and taking surplus back without a replacement plan costs two and a half times as much as with one. A single "10 percent" would be wrong in four of the eight cases.
- **Limits:** excess 401(k) contributions returned within 2 1/2 months (6 for plans with automatic enrollment) bear no tax.

```lean
theorem planExcise_correct (x : Int) (n : Nat) (h : n < 8) :
    Nearest (planExcise.rule.run [x, n]) (x * (planExcise.items[n]).value) 100000 ∧ planExcise.items.map Item.value = [10000, 10000, 10000, 5000, 10000, 100000, 20000, 50000]
```

### Golden parachute: nothing below three times base pay, everything above one times base pay from there

- **Law:** IRC 280G(b)(2)(A)(ii): payments whose present value "equals or exceeds an amount equal to 3 times the base amount"; (b)(1): the excess is measured from the base amount; (b)(4)(B): reduced by reasonable compensation; 4999(a) 20 percent.
- **Says:** if the value is below three times the base, or the company is exempt, there is no excess and no tax. Otherwise the excess is the payments less the larger of the base amount and the reasonable pay for past work, and the tax is the nearest cent to 20% of it.
- **Why:** the test uses 3, the tax uses 1. Mixing them up (taxing only what is above three times) understates the tax most when it matters.
- **Limits:** one payment with no other contingent payments. See golden_correct for multiple payments.

```lean
theorem golden_single_correct (p q b r : Int) :
    (q < b * 3 → parachute.run [p, q, b, r, 0, 0] = 0 ∧ golden.run [p, q, b, r, 0, 0] = 0) ∧
    (b * 3 ≤ q → parachute.run [p, q, b, r, 0, 0] = max 0 (p - max b r) ∧ Nearest (golden.run [p, q, b, r, 0, 0]) (max 0 (p - max b r) * 20000) 100000) ∧
    parachute.run [p, q, b, r, 1, 0] = 0 ∧ golden.run [p, q, b, r, 1, 0] = 0
```

### The regulation's parachute examples come out to the dollar

- **Law:** 26 CFR 1.280G-1, Q&A 30 (examples 1 and 2), Q&A 38 (example) and Q&A 39 (examples 1 and 2).
- **Says:** with a base of $100,000, payments of $400,000 are parachute payments (excess $300,000) and $290,000 are not. Payments of $200,000 now and $400,000 later, worth $500,000 on the day of the change, have an excess of $160,000 + $340,000. A $600,000 payment with $300,000 of proven reasonable pay has an excess of $300,000; with $600,000 of it, none.
- **Why:** official worked examples, including the order in which base amount and reasonable pay are used.

```lean
theorem parachute_examples : parachute.run [40000000, 40000000, 10000000, 0, 0, 0] = 30000000 ∧ parachute.run [29000000, 29000000, 10000000, 0, 0, 0] = 0 ∧ parachute.run [20000000, 20000000, 10000000, 0, 0, 30000000] = 16000000 ∧ parachute.run [40000000, 30000000, 10000000, 0, 0, 20000000] = 34000000 ∧
    parachute.run [60000000, 60000000, 10000000, 30000000, 0, 0] = 50000000 - 20000000 ∧ parachute.run [60000000, 60000000, 10000000, 60000000, 0, 0] = 0
```

### Counterexample: one more cent of severance can cost $40,000

- **Law:** IRC 280G(b)(2)(A)(ii), 4999(a).
- **Says:** with a base of $100,000, a payment of $299,999.99 bears no tax and a payment of $300,000 bears $40,000. In general, for any payment from three times to three and a half times the base, the executive keeps no more after this tax than three times the base.
- **Why:** "a higher payment leaves the executive better off" is false in that range, before income tax is even counted. This is why contracts cut payments back to just under three times the base.

```lean
theorem golden_cliff : golden.run [29999999, 29999999, 10000000, 0, 0, 0] = 0 ∧ golden.run [30000000, 30000000, 10000000, 0, 0, 0] = 4000000 ∧
    ∀ p b : Int, 0 ≤ b → b * 3 ≤ p → 2 * p ≤ 7 * b → p - golden.run [p, p, b, 0, 0, 0] ≤ 3 * b
```

### Self-dealing and excess benefits: the insider's tax has no limit, the manager's stops at $20,000

- **Law:** IRC 4941(a), (b), (c), (e)(2); 4958(a), (b), (d)(2).
- **Says:** with x the value on the day of the act and h the highest value in the taxable period, the self-dealer pays the nearest cent to x × 10% × started years, plus 200% of max(x, h) if uncorrected; the person who got an excess benefit 25%, plus 200% if uncorrected. Foundation managers pay 5% of x per started year, at most $20,000, and nothing of it if the participation was not willful and had reasonable cause; for refusing to correct they pay 50% of max(x, h), again at most $20,000, whether or not the first tax was excused. So one act costs them at most $40,000. A public charity's managers pay 10%, at most $20,000.
- **Why:** the two sets of rules look alike but differ in the first rate, in whether time counts and in who is taxed for refusing. The excuse in 4941(a)(2) is "not willful and is due to reasonable cause": both, not one of them.
- **Limits:** knowledge is a condition of the rule. All managers together share one limit for an act (4941(c)(1), (2)).

```lean
theorem dealing_correct (x n h : Int) :
    Nearest (selfDeal.run [x, n, 1, h]) (x * (n * 10000) + max x h * 200000) 100000 ∧ Nearest (selfDeal.run [x, n, 0, h]) (x * (n * 10000)) 100000 ∧
    Nearest (excessBenefit.run [x, 0]) (x * 25000) 100000 ∧ Nearest (excessBenefit.run [x, 1]) (x * 225000) 100000 ∧
    (∃ a b, Nearest a (x * (n * 5000)) 100000 ∧ Nearest b (max x h * 50000) 100000 ∧
      selfDealManager.run [x, n, 0, 0, h] = min a 2000000 ∧ selfDealManager.run [x, n, 0, 1, h] = min a 2000000 + min b 2000000 ∧
      selfDealManager.run [x, n, 1, 0, h] = 0 ∧ selfDealManager.run [x, n, 1, 1, h] = min b 2000000 ∧ selfDealManager.run [x, n, 0, 1, h] ≤ 4000000) ∧
    (∃ a, Nearest a (x * 10000) 100000 ∧ excessBenefitManager.run [x, 0] = min a 2000000)
```

### The later value counts only for the second tax: $1,000 that rose to $1,500

- **Law:** IRC 4941(e)(2)(A), (B).
- **Says:** two started years: the self-dealer owes $200 if the act was undone and $3,200 if not; a manager who refused to undo it owes $100 plus $750.
- **Why:** small cases that can be checked by hand, in which every value of the two bases gives a different answer.

```lean
theorem dealing_values : selfDeal.run [100000, 2, 0, 150000] = 20000 ∧ selfDeal.run [100000, 2, 1, 150000] = 320000 ∧ selfDealManager.run [100000, 2, 0, 1, 150000] = 85000
```

### Pay over $1 million costs a charity what it costs a public company

- **Law:** IRC 4960(a): "the rate of tax under section 11" on pay "in excess of $1,000,000" plus any excess parachute payment. Compare 162(m), which denies public companies the deduction.
- **Says:** the tax is the nearest cent to 21% of pay above $1,000,000 plus the parachute part; it is zero at exactly $1,000,000 without a parachute; and it equals the corporate income tax on an additional income of the same amount.
- **Why:** section 4960 names no rate of its own. If Congress changes section 11, this tax changes with it, and so does the code, because both use the same constant.
- **Limits:** one covered employee and one year; pay counts when it is no longer at risk of forfeiture. Pay for medical services is left out.

```lean
theorem execPay_correct (p e : Int) (he : 0 ≤ e) :
    Nearest (execPay.run [p, e]) ((max 0 (p - 100000000) + e) * 21000) 100000 ∧ execPay.run [100000000, 0] = 0 ∧ execPay.run [p, e] = corporate.run [max 0 (p - 100000000) + e]
```

### University endowment tax: the rate follows the endowment per student and applies to all income

- **Law:** IRC 4968(b)(1) to (3), (c)(1), (c)(2) "more than 50 percent of the tuition-paying students of which are located in the United States", (d), (e).
- **Says:** the tax is the nearest cent to investment income times 0, 1.4, 4 or 8%, where the rate depends on whether the endowment is at least $500,000, above $750,000 or above $2,000,000 for each student. It is zero below 3,000 tuition-paying students, and zero when no more than half of these are in the United States. With the same endowment and students the tax never falls as income grows.
- **Why:** the limits are compared without dividing, so there is no rounding of the endowment per student or of the share of students that could move a school across a line.
- **Limits:** assets and income of related organizations must be included. That the institution is private and eligible for student aid is a condition of the rule.

```lean
theorem endowment_correct (x y a s t u : Int) (h : x ≤ y) :
    Nearest (endowment.run [x, a, s, t, u]) (x * endowmentRate a s t u) 100000 ∧ endowment.run [x, a, s, t, u] ≤ endowment.run [y, a, s, t, u] ∧
    (2 * u ≤ t → endowment.run [x, a, s, t, u] = 0)
```

### Counterexample: one more cent of endowment, or one more student, can change the tax by millions

- **Law:** IRC 4968(b), (c)(1), (c)(2).
- **Says:** a university with 3,000 students, all in the United States, and $100 million of investment income pays $1.4 million with an endowment of exactly $2.25 billion and $4 million with one cent more. With $6 billion it pays $4 million, with one cent more $8 million. With 2,999 tuition-paying students it pays nothing. With 1,500 of its 3,000 tuition-paying students in the United States it pays nothing either, and with 1,501 the full $1.4 million.
- **Why:** "a slightly larger endowment means a slightly larger tax" is false: the higher rate applies to all of the income, not to a slice of it. "More than 50 percent" excludes exactly half.

```lean
theorem endowment_cliffs : endowment.run [10000000000, 225000000000, 3000, 3000, 3000] = 140000000 ∧ endowment.run [10000000000, 225000000001, 3000, 3000, 3000] = 400000000 ∧
    endowment.run [10000000000, 600000000000, 3000, 3000, 3000] = 400000000 ∧ endowment.run [10000000000, 600000000001, 3000, 3000, 3000] = 800000000 ∧ endowment.run [10000000000, 600000000001, 3000, 2999, 2999] = 0 ∧
    endowment.run [10000000000, 225000000000, 3000, 3000, 1500] = 0 ∧ endowment.run [10000000000, 225000000000, 3000, 3000, 1501] = 140000000
```

### First-level excise taxes on charities: nine acts, one table

- **Law:** IRC 4942(a), 4943(a)(1), 4944(a)(1), 4945(a)(1), 4911(a)(1), 4912(a), 4955(a)(1), 4966(a)(1), 4967(a)(1).
- **Says:** the tax is the nearest cent to the amount times 30, 10, 10, 20, 25, 5, 10, 20 or 125% in the order of the table.
- **Why:** the last rate is above 100%: a donor who gets a $1,000 dinner from a donor-advised fund owes $1,250.
- **Limits:** the second-level taxes for acts that are not corrected (25% to 200%) and the taxes on managers are not covered here.

```lean
theorem exemptExcise_correct (x : Int) (n : Nat) (h : n < 9) :
    Nearest (exemptExcise.rule.run [x, n]) (x * (exemptExcise.items[n]).value) 100000 ∧ exemptExcise.items.map Item.value = [30000, 10000, 10000, 20000, 25000, 5000, 10000, 20000, 125000] ∧ exemptExcise.rule.run [100000, 8] = 125000
```

### Structured settlements: 40% of the discount, or nothing with a court order

- **Law:** IRC 5891(a), (b)(1), (c)(4).
- **Says:** without an order the tax is the nearest cent to 40% of the payments bought less the price, and zero when the price is at least as high. With an order it is zero.
- **Why:** buying $100,000 of future payments for $40,000 without approval costs $24,000, which takes 40% of the buyer's whole margin before any time value. That is the point of the tax.
- **Limits:** the discount is measured on undiscounted payments, as the statute says, not on present value.

```lean
theorem factoring_correct (a p : Int) :
    Nearest (factoring.run [a, p, 0]) (max 0 (a - p) * 40000) 100000 ∧ (a ≤ p → factoring.run [a, p, 0] = 0) ∧ factoring.run [a, p, 1] = 0 ∧ factoring.run [10000000, 4000000, 0] = 2400000
```

### COBRA and group health plan failures: $100 a day, a family limit for COBRA only, and a minimum once the IRS has called

- **Law:** IRC 4980B(b)(1)–(3), (c)(1) to (c)(3); 4980D(b)(1), (b)(3), (c)(1), (c)(2).
- **Says:** for COBRA the day count already stops at the statutory cutoff. With no excused days the tax is $100 for each person and day; for COBRA $100 a day for one person and $200 a day for two or more from the same event. Excused days lower it, but never below zero, and if the IRS announced an examination first not below the smaller of the full amount and $2,500 ($15,000) for each person. It is never above the full amount.
- **Why:** the per-person tax of 4980D has no family limit, so a plan defect that touches 50 people for 30 days costs $150,000, where one missed COBRA notice for a family costs $6,000.
- **Limits:** the yearly limits for honest mistakes are in `failureCap`. The statute states the minimum for each person; for a COBRA family the $200 a day is shared equally here to apply it. Church plans and insured small employers have exceptions.

```lean
theorem healthFailure_correct (n d x k : Int) (hn : 0 ≤ n) (hd : 0 ≤ d) (hx : 0 ≤ x) :
    planFailure.run [n, d, 0, k, 0, 0,0,0,0,0] = d * (n * 10000) ∧ cobra.run [1, d, 0, k, 0, 0, d] = d * 10000 ∧ (2 ≤ n → cobra.run [n, d, 0, k, 0, 0, d] = d * 20000) ∧
    planFailure.run [n, d, x, 0, 0, 0,0,0,0,0] = max 0 (d - x) * (n * 10000) ∧ planFailure.run [n, d, x, k, 0, 0,0,0,0,0] ≤ d * (n * 10000) ∧ cobra.run [n, d, x, k, 0, 0, d] ≤ d * min (n * 10000) 20000 ∧
    (d ≤ x → planFailure.run [n, d, x, 1, 0, 0,0,0,0,0] = min (n * 250000) (d * (n * 10000)) ∧ planFailure.run [n, d, x, 2, 0, 0,0,0,0,0] = min (n * 1500000) (d * (n * 10000))) ∧
    planFailure.run [50, 30, 0, 0, 0, 0,0,0,0,0] = 15000000 ∧ cobra.run [4, 30, 0, 0, 0, 0, 30] = 600000
```

### Honest mistakes: at most 10% of last year's health plan cost, and at most $500,000

- **Law:** IRC 4980B(c)(4)(A)(i), 4980D(c)(3)(A)(i): the lesser of 10 percent of the amount paid or incurred during the preceding taxable year for group health plans, or $500,000.
- **Says:** the result is the smallest of the taxes, the nearest cent to 10% of last year's cost, and $500,000. Both laws give the same result. It never falls when the taxes or last year's cost grow.
- **Why:** for a small employer the 10% limit decides: with $60,000 of premiums last year, $150,000 of tax becomes $6,000.
- **Limits:** reasonable cause and no willful neglect are for the caller; multiemployer plans and administrators have other limits.

```lean
theorem failureCap_correct (t t' c c' : Int) (h : t ≤ t') (h' : c ≤ c') :
    (∃ s, Nearest s (c * 10000) 100000 ∧ failureCap.run [t, c, 0] = min t (min s 50000000)) ∧ failureCap.run [t, c, 1] = failureCap.run [t, c, 0] ∧ failureCap.run [t, c, 0] ≤ failureCap.run [t', c', 0] ∧
    failureCap.run [15000000, 6000000, 1] = 600000
```

### Counterexample: the "minimum" tax is not always a minimum

- **Law:** IRC 4980D(b)(3)(A) sets aside only paragraphs (1) and (2) of subsection (c); the yearly limit is in paragraph (3).
- **Says:** one person, 100 days, all excused, found by the IRS: the minimum is $2,500. An employer that spent $10,000 on health plans last year still pays only $1,000, because the yearly limit applies after the minimum.
- **Why:** reading "shall not be less than" as final would overcharge the smallest employers.

```lean
theorem healthFailure_minimum_capped : planFailure.run [1, 100, 100, 1, 0, 0,0,0,0,0] = 250000 ∧ failureCap.run [250000, 1000000, 1] = 100000
```

### Retirement plan payouts: 10% unless refused, 20% without a choice, nothing on a direct transfer

- **Law:** IRC 3405(b)(1), (b)(2), (c)(1)(B), (c)(2).
- **Says:** withholding is the nearest cent to 10% of a one-time payment, zero if the person chose none, the nearest cent to 20% of an eligible rollover distribution paid to the person, and zero if it goes straight to another plan.
- **Why:** someone who takes $100,000 in hand to roll it over within 60 days receives $80,000 and must find the other $20,000 elsewhere, or the missing part is taxed. The direct transfer avoids that.
- **Limits:** a person can ask for any higher rate on Form W-4R, and payments abroad cannot go below 10%. Regular pension payments use the wage tables.

```lean
theorem pension_correct (x : Int) :
    Nearest (pension.run [x, 0, 0, 0]) (x * 10000) 100000 ∧ pension.run [x, 1, 0, 0] = 0 ∧ Nearest (pension.run [x, 2, 0, 0]) (x * 20000) 100000 ∧ pension.run [x, 3, 0, 0] = 0 ∧ 10000000 - pension.run [10000000, 2, 0, 0] = 8000000
```

### Tier 1 uses the Social Security base for the year of payment

- **Law:** IRC 3231(e)(2)(A)–(C), 3201(a), 3221(a) and the 2026 and 2027 Social Security notices.
- **Says:** apply the 6.2% component until $184,500 in 2026 or $192,300 in 2027. Neither Medicare component uses that limit.
- **Why:** the railroad uses two different annual limits and neither limits the Medicare tax.
- **Limits:** the caller combines covered compensation from qualifying predecessors and common paymasters.

```lean
theorem railTier1_years (w y yr : Int) :
    let basic := min w (max 0 ((if yr = 0 then 18450000 else 19230000) - y)) * 6200 + w * 1450
    rail1Employee.run [w, y, yr] = (basic + min w (max 0 (w + y - 20000000)) * 900 + 50000) / 100000 ∧
    rail1Employer.run [w, y, yr] = (basic + 50000) / 100000
```

### Railroad tier 1 is Social Security and Medicare under another name, to within a cent

- **Law:** IRC 3201(a): "the sum of the rates of tax in effect under subsections (a) and (b) of section 3101"; 3221(a) the same for 3111; 26 CFR 31.3201-2 for the bases.
- **Says:** for every paycheck, the employee's tier 1 tax differs by at most one cent from the sum of the three separately rounded FICA amounts, and the railroad's from the sum of its two. Each is the nearest cent to the exact sum.
- **Why:** tier 1 is one tax with one rate, so it is rounded once; FICA is two or three taxes, each rounded. Payroll software that reuses its FICA code can therefore be a cent off per paycheck.
- **Limits:** the comparison is for 2026 pay as defined by section 3231(e), which is not quite the same as FICA wages.

```lean
theorem railTier1_correct (w y : Int) (hw : 0 ≤ w) :
    Nearest (rail1Employee.run [w, y, 0]) ((below 18450000 (y + w) - below 18450000 y) * 6200 + w * 1450 + (above 20000000 (y + w) - above 20000000 y) * 900) 100000 ∧
    Nearest (rail1Employer.run [w, y, 0]) ((below 18450000 (y + w) - below 18450000 y) * 6200 + w * 1450) 100000 ∧
    (let f := ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y]; f - 1 ≤ rail1Employee.run [w, y, 0] ∧ rail1Employee.run [w, y, 0] ≤ f + 1) ∧
    (let g := ssEmployer.run [w, y] + medicareEmployer.run [w]; g - 1 ≤ rail1Employer.run [w, y, 0] ∧ rail1Employer.run [w, y, 0] ≤ g + 1)
```

### Railroad tier 2: 4.9% and 13.1% on pay up to $137,100, a lower limit than for tier 1

- **Law:** IRC 3201(b), 3211(b), 3221(b), 3241; the Treasury notice of 2026 rates (90 FR 53444); the 2026 base of $137,100 in the Social Security notice.
- **Says:** the tax is the rate times the increase in "year-to-date pay below $137,100", to the nearest cent. In a full year it comes to $6,717.90 for the employee and $17,960.10 for the railroad, and pay above the limit adds nothing.
- **Why:** two limits run side by side in a railroad payroll: tier 2 stops at $137,100 while tier 1 goes on to $184,500.
- **Limits:** this comparison is for 2026. For 2027 the published rates are the same and the limit is $142,800 (Social Security notice for 2027).

```lean
theorem railTier2_correct (w y : Int) (hw : 0 ≤ w) :
    Nearest (rail2.run [w, y, 0, 0]) ((below 13710000 (y + w) - below 13710000 y) * 4900) 100000 ∧ Nearest (rail2.run [w, y, 1, 0]) ((below 13710000 (y + w) - below 13710000 y) * 13100) 100000 ∧
    rail2.run [w, y, 2, 0] = rail2.run [w, y, 1, 0] ∧ (13710000 ≤ y → rail2.run [w, y, 1, 0] = 0) ∧ rail2.run [20000000, 0, 0, 0] = 671790 ∧ rail2.run [20000000, 0, 1, 0] = 1796010
```

### Household workers: $2,999.99 costs nothing, $3,000 costs $459

- **Law:** IRC 3121(a)(7)(B); IRS Pub. 15 (2026): "household workers you pay $3,000 or more in cash wages in 2026"; FUTA: "cash wages of $1,000 or more to household employees in any calendar quarter in 2025 or 2026."
- **Says:** below $3,000 no wages are taxable; from $3,000 all of them are, from the first dollar. At $3,000 the Social Security and Medicare taxes of both sides are $459 together. FUTA applies exactly when the highest quarter of this year or last year reaches $1,000.
- **Why:** a threshold like this is a cliff, not an exemption: the last cent of wages brings $459 of tax. A household that hires near the line should know before December.
- **Limits:** pay to a spouse, a child under 21 and, in most cases, a parent or a worker under 18 is left out by law. The $3,000 is for each worker, the $1,000 for all workers together.

```lean
theorem household_correct (x a b : Int) :
    houseWages.run [x, 0] = (if x < 300000 then 0 else x) ∧ (houseFuta.run [a, b] = 1 ↔ 100000 ≤ a ∨ 100000 ≤ b) ∧ houseWages.run [299999, 0] = 0 ∧
    (let w := houseWages.run [300000, 0]; ssEmployee.run [w, 0] + medicareEmployee.run [w] + ssEmployer.run [w, 0] + medicareEmployer.run [w] = 45900)
```

### FUTA credit reduction: the extra tax is the reduction rate times the same first $7,000

- **Law:** IRC 3302(c)(2)(A): the credits are reduced "by 5 percent of the tax imposed by section 3301" for each year a state's federal loan stays unpaid; IRS Schedule A (Form 940).
- **Says:** `FutaTax` with a reduction r differs from `FutaTax` without one by the nearest cent to r times the wages below $7,000, give or take one cent of rounding, and never falls as r grows. One yearly step is 5% of 6%, or 0.3 percentage points, and five steps are California's 1.5% for 2026.
- **Why:** this proves that the existing rule already charges the credit reduction as the form does, on the same wages and with no second limit, so no separate rule is needed.
- **Limits:** the further additions of 3302(c)(2)(B) and (C) are part of the rate the Labor Department publishes. The reduction applies only to wages that were also subject to state unemployment tax; a condition of `FutaTax` says that these wages were.

```lean
theorem futa_creditReduction (w y r s : Int) (hw : 0 ≤ w) (hrs : r ≤ s) :
    (∃ e, Nearest e ((below 700000 (y + w) - below 700000 y) * r) 100000 ∧ futa.run [w, y, 0] + e - 1 ≤ futa.run [w, y, r] ∧ futa.run [w, y, r] ≤ futa.run [w, y, 0] + e + 1) ∧
    futa.run [w, y, r] ≤ futa.run [w, y, s] ∧ futaStep.value * futaRate.value = 300 * 100000 ∧ futaCalifornia.value = 5 * 300
```

### The IRS example for California comes out to the cent

- **Law:** IRS Schedule A (Form 940) for 2026, example 1.
- **Says:** three employees paid $20,000 each in a state with a 1.5% reduction: $315.00 of credit reduction on FUTA wages of $21,000. The FUTA tax rises from $42 to $147 for each employee.
- **Why:** official worked example for the rate of 0.015.

```lean
theorem futa_california : 3 * (futa.run [2000000, 0, 1500] - futa.run [2000000, 0, 0]) = 31500 ∧ futa.run [2000000, 0, 0] = 4200 ∧ futa.run [2000000, 0, 1500] = 14700
```

### Small insurers: premiums leave the tax base up to $2,900,000, and all of them come back one cent later

- **Law:** IRC 831(b)(1), (b)(2)(A)(i); Rev. Proc. 2025-32, sec. 4.37.
- **Says:** with the election and premiums of at most $2,900,000 the tax is the corporate tax on investment income; in every other case it is the corporate tax on taxable income. A captive with $1.6 million of taxable income, $100,000 of it from investments, pays $21,000 at the limit and $336,000 one cent above.
- **Why:** the limit is a cliff of up to 21% of the whole underwriting profit. The statute prints $2,200,000; the 2026 figure is indexed, so code that copies the statute shuts out companies that qualify.
- **Limits:** diversification and the abuse rules for captives are for the caller. An underwriting loss is lost under the election.

```lean
theorem smallInsurer_correct (i j p : Int) :
    (p ≤ 290000000 → smallInsurer.run [i, j, p, 1, 0] = corporate.run [j]) ∧ (290000000 < p → smallInsurer.run [i, j, p, 1, 0] = corporate.run [i]) ∧ smallInsurer.run [i, j, p, 0, 0] = corporate.run [i] ∧
    smallInsurer.run [160000000, 10000000, 290000000, 1, 0] = 2100000 ∧ smallInsurer.run [160000000, 10000000, 290000001, 1, 0] = 33600000
```

### Partnership audits: 37% of the net increase plus lost credits, never a refund

- **Law:** IRC 6225(b)(1)(B): "the highest rate of tax in effect for the reviewed year under section 1 or 11"; 26 CFR 301.6225-1(b)(1), (h) examples 1, 3, 4, 5 and 14.
- **Says:** the amount is the nearest cent to 37% of the net positive adjustments plus the change in credits, or zero if that is negative. 37% is the top rate of all four individual schedules and is higher than the corporate rate. The same formula at the 40% that the regulation assumes gives its results: $5 to $2, $355 with $2 of credits to $144, $125 to $50, $25 to $10, and $100 with $50 of extra credits to nothing.
- **Why:** the partnership pays the top rate even if its partners were in the 12% bracket. That is why partnerships elect to push the adjustments out to the partners instead.
- **Limits:** netting within groups, and lower rates for corporate or tax-exempt partners after a request for modification, are for the caller.

```lean
theorem imputed_correct (n c : Int) :
    imputed.run [n, c] = imputedAt 37000 n c ∧ Nearest (imputed.run [n, c]) (max 0 (n * 37000 + c * 100000)) 100000 ∧ highestRate.value = partnerHigh.value ∧ corpRate.value < highestRate.value ∧
    imputedAt 40000 500 0 = 200 ∧ imputedAt 40000 35500 200 = 14400 ∧ imputedAt 40000 12500 0 = 5000 ∧ imputedAt 40000 2500 0 = 1000 ∧ imputedAt 40000 10000 (-5000) = 0
```

### Fiscal-year deposit: the balance always ends at 38% of the deferred income

- **Law:** IRC 7519(b): "the highest rate of tax in effect under section 1 ... plus 1 percentage point" times net base year income, less "the net required payment balance"; (c)(1) refund of any excess; (a)(2) nothing until the amount "exceeds $500".
- **Says:** once the $500 test has been met in any year, the old balance plus this year's payment (or less this year's refund) is exactly the nearest cent to 38% of the deferred income. Before that, a payment of $500 or less is not due, and $500.01 is due in full.
- **Why:** the payments of many years therefore never add up to more than the last year's amount. It is a deposit without interest, not a yearly tax; booking it as an expense is the usual mistake.
- **Limits:** elections that end, and the 10% penalty for paying late, are not covered.

```lean
theorem electPay_correct (n b : Int) :
    Nearest (b + electPay.run [n, b, 1]) (n * 38000) 100000 ∧ (∀ a, a = halfUp.run [n * 38000, 100000] → (0 ≤ a - b → a - b ≤ 50000 → electPay.run [n, b, 0] = 0) ∧ (50000 < a - b → electPay.run [n, b, 0] = a - b))
```

### Income deferred by a fiscal year: months over twelve, plus owner pay that was held back

- **Law:** IRC 7519(d)(1); 26 CFR 1.7519-1T(a)(4) examples 1 to 3 and (b)(5) examples 1 and 2.
- **Says:** the result is the nearest cent to income x months / 12 plus the excess of owner payments x months / 12 over those paid in the deferral months. $200,000 with three months gives $50,000; $140,000 with $60,000 of owner pay, $15,000 of it in the three months, gives $35,000. Required amounts of $400, $800 and $1,200 in three years lead to payments of nothing, $800 and $400.
- **Why:** the second part stops a company from paying its owner only after December 31. Owner pay spread evenly over the year adds nothing, as the second example shows.
- **Limits:** the base year is taken as twelve months.

```lean
theorem baseIncome_correct (n m a d : Int) :
    Nearest (baseIncome.run [n, m, a, d]) (n * m + max 0 (a * m - d * 12)) 12 ∧ baseIncome.run [20000000, 3, 0, 0] = 5000000 ∧ baseIncome.run [14000000, 3, 6000000, 1500000] = 3500000 ∧
    halfUp.run [105263 * 38000, 100000] = 40000 ∧ electPay.run [105263, 0, 0] = 0 ∧ electPay.run [210526, 0, 0] = 80000 ∧ electPay.run [315789, 80000, 1] = 40000
```

### Branch profits: the regulation's six examples

- **Law:** IRC 884(b); 26 CFR 1.884-1(b)(3)(ii) "Accumulated ECEP may be less than zero"; 1.884-1(b)(4), examples 1 to 6.
- **Says:** earnings of 100 with equity up by 100 give 0, with equity up by 40 give 60; no earnings and equity down by 40 give 40; earnings of 125 and equity down by 50 with only 40 of earlier profit give 165; a loss of 90 and equity down by 100 give 10; earnings of 90 with unchanged equity give 90 although earlier years left a deficit of 200. If equity also falls by 50 after such a deficit, the amount is still 90.
- **Why:** official worked examples for growth, partial growth, withdrawal, the limit on withdrawals, a loss in the year and a deficit from earlier years. The last case is not in the regulation. It follows from 884(b)(2): the amount is "increased", and a negative limit leaves nothing to add; it cannot turn an increase into a reduction.

```lean
theorem branch_examples : branchAmount.run [100, 1000, 1100, 0] = 0 ∧ branchAmount.run [100, 1000, 1040, 0] = 60 ∧ branchAmount.run [0, 1100, 1060, 100] = 40 ∧ branchAmount.run [125, 1040, 990, 40] = 165 ∧
    branchAmount.run [-90, 450, 350, 150] = 10 ∧ branchAmount.run [90, 2000, 2000, -200] = 90 ∧ branchAmount.run [90, 2000, 1950, -200] = 90
```

### Branch profits tax: 30% of what leaves the branch, and leaving profit in only postpones it

- **Law:** IRC 884(a) "30 percent of the dividend equivalent amount"; (b)(1), (b)(2); (e) treaties.
- **Says:** the tax is the nearest cent to the amount times the smaller of 30% and the treaty rate; the amount is never negative. If a branch earns E and leaves g of it in the business (0 up to E), and takes g out in a later year without earnings, the two amounts add up to E exactly.
- **Why:** the tax stands in for the 30% on dividends that a subsidiary would pay. Together with the 21% corporate tax it takes 44.7% of profit that is taken out at once.
- **Limits:** ordinary continuing branches only. Section 351 transfers of part or all of a branch, section 381 transfers and complete termination require separate computations. Use the corporate return for equity, earnings and any treaty rate.

```lean
theorem branch_correct (e s t a r g : Int) (hg : 0 ≤ g) (hge : g ≤ e) :
    Nearest (branch.run [e, s, t, a, r]) (branchAmount.run [e, s, t, a] * min r 30000) 100000 ∧ 0 ≤ branchAmount.run [e, s, t, a] ∧
    branchAmount.run [e, s, s + g, 0] + branchAmount.run [0, s + g, s, e - branchAmount.run [e, s, s + g, 0]] = e ∧ 21000 + (100000 - 21000) * 30000 / 100000 = (44700 : Int)
```

### REITs and mutual funds: 4% of the shortfall, measured against different shares

- **Law:** IRC 4981(a), (b)(1): 85 percent of ordinary income and 95 percent of capital gain; 4982(a), (b)(1): 98 percent and 98.2 percent; both add last year's shortfall.
- **Says:** the tax is the nearest cent to 4% of (the share of ordinary income + the share of gains + last year's shortfall - distributions), or zero if enough was distributed. Whenever a REIT and a fund have the same figures, the fund's tax is at least the REIT's.
- **Why:** a REIT must pay out 90% to keep its status but only 85% to avoid this tax, and a fund 98%. Using one set of shares for both is wrong by up to 13 points of income.
- **Limits:** which dividends count as distributed (some paid in January do) is for the caller.

```lean
theorem payout_correct (o g p d loss excess : Int) (ho : 0 ≤ o) :
    Nearest (reit.run [o, g, p, d, loss, excess]) (payoutShort 85000 95000 o (max 0 (g - loss)) p (d + excess) * 4000) 10000000000 ∧ Nearest (fund.run [o, g, p, d, loss, excess, 0]) (payoutShort 98000 98200 o (max 0 (g - loss)) p (d + excess) * 4000) 10000000000 ∧ reit.run [o, g, p, d, loss, excess] ≤ fund.run [o, g, p, d, loss, excess, 0]
```

### Merchandise processing fee: 0.3464% of value, held between a minimum and a maximum

- **Law:** 19 CFR 24.23(b)(1)(i)(A) "an ad valorem fee of 0.3464 percent"; (B) minimum and maximum; (ii) the surcharge "in addition to any ad valorem fee"; CBP Dec. 25-10 and 26-14.
- **Says:** the fee is the nearest cent to 0.3464% of the value, raised to the minimum or cut to the maximum of the fiscal year, with the paper surcharge added afterwards. It never falls when the value grows and never leaves the limits (plus surcharge).
- **Why:** in fiscal year 2026 the minimum applies to every formal entry worth up to $9,695.43 and the maximum from $188,075.93, so for most small shipments the percentage does not matter at all.
- **Limits:** exemptions under trade agreements, monthly pipeline entries and express carriers are not covered. The rate is held as $0.3464 per $100 because 0.3464% is not a whole number per 100,000.

```lean
theorem mpf_correct (x y fy : Int) (h : x ≤ y) :
    (∃ t, Nearest t (x * 346400) 100000000 ∧ mpf.run [x, fy, 0, 0] = min (mpfLimits fy).2.1 (max (mpfLimits fy).1 t)) ∧ mpf.run [x, fy, 1, 0] = mpf.run [x, fy, 0, 0] + (mpfLimits fy).2.2 ∧
    mpf.run [x, fy, 0, 0] ≤ mpf.run [y, fy, 0, 0] ∧ (mpfLimits fy).1 ≤ mpf.run [x, fy, 0, 0] ∧ mpf.run [x, fy, 0, 0] ≤ (mpfLimits fy).2.1
```

### Where the customs minimum ends and the maximum begins

- **Law:** as above, fiscal year 2026.
- **Says:** a value of $9,695.43 pays the minimum of $33.58 and $9,695.44 one cent more; $188,075.92 pays $651.49 and $188,075.93 the maximum of $651.50. The six informal fees are $2.69, $8.06, $12.09 and $2.77, $8.30, $12.45.
- **Why:** the break points are not printed anywhere; they tell an importer when splitting or combining shipments changes the fee.

```lean
theorem customs_edges : mpf.run [969543, 0, 0, 0] = 3358 ∧ mpf.run [969544, 0, 0, 0] = 3359 ∧ mpf.run [18807592, 0, 0, 0] = 65149 ∧ mpf.run [18807593, 0, 0, 0] = 65150 ∧
    ([0, 1].map fun y => [0, 1, 2].map fun k => informal.run [y, k, 0]) = [[269, 806, 1209], [277, 830, 1245]]
```

### Finding: the 2027 customs notice misprints its own inflation factor

- **Law:** 19 CFR 24.22(k) and part 24, appendix B: base amounts $25, $485, $3, $2, $6 and $9; CBP Dec. 26-14, which prints the factor once as 38.222 percent and twice as 38.322 percent.
- **Says:** all six published fees for fiscal year 2027 are the base amounts raised by 38.322% to the nearest cent. With 38.222% the maximum would be $670.38 and not the published $670.86.
- **Why:** the fees are what an importer pays, so they had to be checked against something. The check also shows which of the two printed factors is right. For fiscal year 2026 (34.331%) five of the six agree; the maximum of $651.50 is one cent below the product, which fits a factor that was rounded for printing.

```lean
theorem customs_factor :
    [2500, 48500, 300, 200, 600, 900].map (fun b => halfUp.run [b * 138322, 100000]) = [mpfLeast27, mpfMost27, mpfManual27, informalAuto27, informalManual27, informalCbp27].map (·.value) ∧ halfUp.run [48500 * 138222, 100000] = 67038 ∧
    [2500, 300, 200, 600, 900].map (fun b => halfUp.run [b * 134331, 100000]) = [mpfLeast26, mpfManual26, informalAuto26, informalManual26, informalCbp26].map (·.value) ∧ halfUp.run [48500 * 134331, 100000] = mpfMost26.value + 1
```

### The understatement threshold follows the filer and the disallowed credit

- **Law:** IRC 6662(d)(1), (m). Personal holding companies are excluded from the corporate test. The material assistance rule substitutes “1 percent” and disregards the QBI substitution.
- **Says:** compare without rounding, using the ordinary floor for personal holding companies and overriding either percentage for a qualifying energy disallowance.
- **Why:** the corporate floor alone would protect a personal holding company with a $7,500 understatement on $30,000 of tax.
- **Limits:** a prepared penalty worksheet must support any reduction, including both disclosure and reasonable basis for the disclosure route.

```lean
theorem substantial_all (u t k energy reduction basis : Int) :
    substantial.run [u,t,k,energy,reduction,basis] =
      (let r := if energy = 1 then 1000 else if k = 1 then 5000 else 10000
       let floor := if k = 2 then 1000000 else 500000
       let bound := max (t * r) (floor * 100000)
       let adjusted := if basis = 0 then u else u - reduction
       if adjusted * 100000 ≤ (if k = 2 then min bound (1000000000 * 100000) else bound) then 0 else 1)
```

### Defenses and exceptions to manager and health plan taxes

- **Law:** IRC 4958(a)(2), 4980B(b)(2), (d), 4980D(b)(3)(C), (c)(4), (d).
- **Says:** COBRA days stop at correction or six months after required continuation ends, whichever comes first, ignoring premium default. The same cutoff limits the examination minimum. The manager defense and COBRA exclusions cancel the tax. Church plans keep the daily charge but have no examination minimum. A fully insured small employer owes nothing for insurer-only failures outside section 9811. Deduct only the waiver granted.
- **Why:** the minimum otherwise reinstates $2,500 even where every day was excused.
- **Limits:** the workforce test is for the event year, preserving earlier rights. A waiver here is the amount allocated to this failure.

```lean
theorem special_defenses (a n d x k deadline defense small exempt church waiver insured issuer staff newborn : Int) :
    excessBenefitManager.run [a,defense] = (if defense = 1 then 0 else min ((a * 10000 + 50000) / 100000) 2000000) ∧
    cobra.run [n,d,x,k,small,exempt,deadline] =
      (let d := min d deadline
       if small = 1 then 0 else if exempt = 1 then 0 else
       max (max 0 (d - x) * min (n * 10000) 20000)
         (min (n * (if k = 0 then 0 else if k = 1 then 250000 else 1500000)) (d * min (n * 10000) 20000))) ∧
    planFailure.run [n,d,x,k,church,waiver,insured,issuer,staff,newborn] =
      (let floor := if church = 1 then 0 else if k = 0 then 0 else if k = 1 then 250000 else 1500000
       let charge := max (max 0 (d - x) * (n * 10000)) (min (n * floor) (d * (n * 10000)))
       let net := if waiver = 0 then charge else max 0 (charge - waiver)
       if insured = 1 then (if issuer = 1 then (if staff = 1 then (if newborn = 1 then net else 0) else net) else net) else net)
```

### Nonperiodic withholding elections and identification

- **Law:** IRC 3405(b), (c), (e)(12) and (13), IRS Publication 15-A on Form W-4R.
- **Says:** pay direct rollovers gross. Enforce the 20% minimum for eligible cash rollovers and the 10% minimum when the election is barred. Otherwise honor the chosen whole percentage.
- **Why:** an absent or rejected taxpayer number defeats a request for zero withholding.
- **Limits:** only designated cash distributions, after any foreign withholding exclusions.

```lean
theorem pension_all (x k barred pct : Int) :
    pension.run [x,k,barred,pct] =
      (let rate := if k = 3 then 0 else if k = 2 then max 20000 (pct * 1000)
                   else if k = 0 then 10000 else if barred = 1 then max 10000 (pct * 1000) else pct * 1000
       (x * rate + 50000) / 100000)
```

### Year-specific thresholds and credit limits

- **Law:** IRC 3201, 3221, 3121, 831, 45E and 45F. SSA old-law base, IRS Publication 926, Notice 2025-67 and Rev. Proc. 2026-35.
- **Says:** year index zero selects 2026 and one selects 2027. The pension contribution credit ends above $110,000 of wages. Setup costs require at least one eligible lower-paid employee.
- **Why:** a wage or premium between consecutive years’ thresholds changes which dollars qualify.
- **Limits:** contribution amounts are for one employee. Child care limits apply to the group. Section 45F(c)(4) applies the section 448(c) receipts limit to a five-year average.

```lean
theorem special_years (x y k yr i j p e c r n : Int) :
    rail2.run [x,y,k,yr] =
      (min x (max 0 ((if yr = 0 then 13710000 else 14280000) - y)) *
        (if k = 0 then 4900 else if k = 1 then 13100 else 13100) + 50000) / 100000 ∧
    houseWages.run [x,yr] = (if (if yr = 0 then 300000 else 310000) ≤ x then x else 0) ∧
    smallInsurer.run [i,j,p,e,yr] =
      (let tax := fun a : Int => (max 0 a * 21000 + 50000) / 100000
       if e = 1 then (if p ≤ (if yr = 0 then 290000000 else 300000000) then tax j else tax i) else tax i) ∧
    careCredit.run [c,r,k,yr] =
      (let threshold := if yr = 0 then 3200000000 else 3300000000
       min ((c * (if k ≤ threshold then 50000 else 40000) + r * 10000 + 50000) / 100000)
         (if yr = 0 then (if k ≤ threshold then 60000000 else 50000000) else if k ≤ threshold then 61913240 else 51594367)) ∧
    startupCredit.run [c,e,n,e,0,0,0] = (if n = 0 then 0 else min ((c * (if max e e ≤ 50 then 100000 else if max e e ≤ 100 then 50000 else 0) + 50000) / 100000) (max 50000 (min (n * 25000) 500000))) ∧
    contribCredit.run [x,y,e,p,50] =
      (if p ≤ 11000000 then
         (let rate := if y ≤ 2 then 100000 else if y = 3 then 75000 else if y = 4 then 50000 else if y = 5 then 25000 else 0
          (min (x * (rate / 1000)) (100000 * 100) * max 0 (100 - max 0 (e - 50) * 2) + 5000) / 10000)
       else 0)
```

### Customs exemptions remove the minimum and any manual surcharge too

- **Law:** 19 CFR 24.23(b), (c) and the fiscal year fee notices.
- **Says:** the fee is zero on an exempt entry, otherwise use the fiscal year's bounds or flat fee.
- **Why:** entering a value of zero would still incur the minimum.
- **Limits:** for mixed entries only nonexempt value is entered.

```lean
theorem customs_all (x fy m exempt : Int) :
    mpf.run [x,fy,m,exempt] =
      (if exempt = 1 then 0 else
        min (if fy = 0 then 65150 else 67086) (max (if fy = 0 then 3358 else 3458) ((x * 346400 + 50000000) / 100000000)) +
        (if m = 1 then (if fy = 0 then 403 else 415) else 0)) ∧
    informal.run [fy,m,exempt] =
      (if exempt = 1 then 0 else if fy = 0 then (if m = 0 then 269 else if m = 1 then 806 else 1209)
       else if m = 0 then 277 else if m = 1 then 830 else 1245)
```

### The small employer credit after subsidies and the payroll tax limit

- **Law:** IRC 45R(b), (c), (f), 26 CFR 1.45R-3 and Rev. Proc. 2026-35.
- **Says:** use the exact annual benchmark, then limit the result to net premiums and, for exempt employers, payroll taxes.
- **Why:** rounding the 2027 benchmark to whole hundreds loses the published cents.
- **Limits:** the 2027 calculation measures wages in four-cent units and rates in twentieths. Both conversions are exact. The positive divisor guards return the unchanged values 20 and 879051.

```lean
theorem healthCredit_all (p q f w x yr net payroll : Int) :
    healthCredit.run [p,q,f,w,x,yr,net,payroll] =
      (let base := min p q
       let raw := if yr = 0 then
          (if f ≤ 25 then (if w * 10 ≤ 682 then
            (healthCreditScaled base (if x = 1 then 35000 else 50000) 341 f (w * 10) + 255750000) / 511500000 else 0) else 0)
         else (healthCreditScaled base ((if x = 1 then 35000 else 50000) / 5000) 879051 f (w * 25000) + 131857650) / 263715300
       min raw (if x = 1 then min net payroll else net))
```

### Distribution shortfalls after losses and earlier excess distributions

- **Law:** IRC 4981 and 4982, subsections (b) to (e).
- **Says:** ordinary losses offset gains before the percentage applies. Prior excess distributions increase distributions, dollar for dollar.
- **Why:** both adjustments can remove a shortfall entirely.
- **Limits:** the caller prepares the statutory income periods and election adjustments.

```lean
theorem payout_all (o g p d loss excess floor : Int) :
    reit.run [o,g,p,d,loss,excess] =
      (max 0 (o * 85000 + max 0 (g - loss) * 95000 + p * 100000 - (d + excess) * 100000) + 1250000) / 2500000 ∧
    fund.run [o,g,p,d,loss,excess,floor] =
      (max 0 (o * 98000 + max floor (g - loss) * 98200 + p * 100000 - (d + excess) * 100000) + 1250000) / 2500000
```

### Both section 45R reductions apply to the same premium base

- **Law:** IRC 45R(b), (c), (f), Rev. Proc. 2025-32.
- **Says:** for 2026 the gross award rounds once, before the net premium and payroll caps. Outside the workforce or pay limits the final credit vanishes.
- **Why:** reducing an already reduced credit overstates the result.

```lean
theorem healthCredit_correct (p q f w x net payroll : Int) (hn : 0 ≤ net) (hp : 0 ≤ payroll) :
    (f ≤ 25 → w * 10 ≤ 682 →
      ∃ gross, Nearest gross (healthCreditScaled (min p q) (if x = 1 then 35000 else 50000) 341 f (w * 10)) 511500000 ∧
        healthCredit.run [p,q,f,w,x,0,net,payroll] = min gross (if x = 1 then min net payroll else net)) ∧
    (f ≤ 10 → w ≤ 34 → ∃ gross, Nearest gross (min p q * 50000) 100000 ∧ healthCredit.run [p,q,f,w,0,0,net,payroll] = min gross net) ∧
    (25 < f ∨ 682 < w * 10 → healthCredit.run [p,q,f,w,x,0,net,payroll] = 0)
```

### The regulation's credit examples, and a company inside both limits that gets nothing

- **Law:** 26 CFR 1.45R-3, the two examples on the phase-out (with the older wage amount of $25,000) and the example for a tax-exempt employer; IRC 45R(c).
- **Says:** with $25,000 as the wage amount the formula gives $36,000 on $72,000 of premiums (9 employees, wages of $23,000) and $32,000 on $96,000 (12 employees, wages of $30,000). The 2026 rule itself gives the $28,000 of the third example ($80,000, 10 employees, $21,000, tax-exempt). In 2026, 18 employees with average wages of $51,000 are inside both limits (25 and $68,200), but the two reductions add up to more than the whole credit.
- **Why:** "at most 25 employees and at most twice the wage amount means some credit" is false. The two limits are necessary, not sufficient.

```lean
theorem healthCredit_examples : halfUp.run [healthCreditScaled 7200000 50000 250 9 230, 100000 * (15 * 250)] = 3600000 ∧ halfUp.run [healthCreditScaled 9600000 50000 250 12 300, 100000 * (15 * 250)] = 3200000 ∧ healthCredit.run [8000000, 8000000, 10, 21, 1, 0, 10000000, 10000000] = 2800000 ∧
    healthCredit.run [9600000, 9600000, 18, 51, 0, 0, 10000000, 10000000] = 0 ∧ 0 < healthCredit.run [9600000, 9600000, 17, 51, 0, 0, 10000000, 10000000]
```

### Credit for starting a retirement plan: all of the cost up to 50 employees, half up to 100, within a band

- **Law:** IRC 45E(a), (b)(1), (e)(4), 408(p)(2)(C)(i) and Notice 2024-2 B-4.
- **Says:** the first and current credit years must both meet each size test. Within the three credit years, an earlier year with the plan established and maintained can preserve its size band for organic growth. An election to start the credit early does not by itself preserve that band. With no eligible lower-paid employee the credit is zero. Otherwise the credit is the smaller of the cost share (100%, 50% or nothing, to the nearest cent) and a limit that is $250 for each eligible lower-paid employee, but at least $500 and at most $5,000. The limit is $500 up to two such employees and $5,000 from twenty.
- **Why:** the band has a floor and a ceiling for the limit, not for the credit: costs of $300 give $300, not $500.
- **Limits:** first credit year and the two after it. An owner alone, without other employees, does not qualify.

```lean
theorem startupCredit_correct (c current n initial transaction maintained prior : Int) :
    let e := max initial (if transaction = 1 then current else if maintained = 1 then min current prior else current)
    (∃ s, Nearest s (c * (if e ≤ 50 then 100000 else if e ≤ 100 then 50000 else 0)) 100000 ∧ startupCredit.run [c, current, n, initial, transaction, maintained, prior] = (if n = 0 then 0 else min s (max 50000 (min (n * 25000) 500000)))) ∧
    (n ≤ 2 → max 50000 (min (n * 25000) 500000) = 50000) ∧ (20 ≤ n → max 50000 (min (n * 25000) 500000) = 500000) ∧ startupCredit.run [30000, 5, 1, 5, 0, 0, 0] = 30000 ∧ startupCredit.run [1000000, 51, 30, 51, 0, 0, 0] = 500000 ∧ startupCredit.run [600000, 51, 30, 51, 0, 0, 0] = 300000
```

### The $1,000 ceiling limits the credit after applying the plan-year percentage

- **Law:** IRC 45E(f)(1)–(3), Notice 2024-2 B-3 and Form 8881 instructions, line 6c. The limit applies to "The amount determined under paragraph (1)" before the reduction for employee count.
- **Says:** no credit if more than 100 employees met the pay threshold before the first plan year. Otherwise for an employee within the wage limit, take 100%, 100%, 75%, 50% or 25% of contributions by year, cap at $1,000 and reduce that credit by 2% per employee above 50. Round once. At 100 employees or from year six on the result is zero.
- **Why:** $2,000 in year three gives a capped $1,000 at 50 employees and $980 at 51. Limiting the contribution itself would give only $750 at 50.
- **Limits:** a single employee’s share, before adding across employees. The third-year shortcut in the instructions allows $1,334 of contributions, which at 75% exceeds the statutory ceiling by 50 cents.

```lean
theorem contribCredit_correct (x y e w initial : Int) :
    (initial ≤ 100 →
    (w ≤ 11000000 → Nearest (contribCredit.run [x, y, e, w, initial])
      (min (x * (contribShare y / 1000)) 10000000 * max 0 (100 - max 0 (e - 50) * 2)) 10000) ∧
    (11000000 < w ∨ 100 ≤ e ∨ 6 ≤ y → contribCredit.run [x, y, e, w, initial] = 0)) ∧
    (100 < initial → contribCredit.run [x, y, e, w, initial] = 0)
```

### Paid leave credit: 12.5% at half pay, 25% at full pay, a straight line between

- **Law:** IRC 45S(a)(2): "12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point by which the rate of payment ... exceeds 50 percent"; (c)(1)(B) at least 50 percent.
- **Says:** from 50% to 100% of normal wages the credit rate is a quarter of the pay rate, so the credit is the nearest cent to eligible wages capped at normal pay (or elected premiums) x pay percent / 400; above 100% it stays at 25%; below 50% there is none.
- **Why:** "a quarter of the pay rate" is not in the statute but follows from its three numbers, and it shows a cliff: a policy that pays 49% earns nothing.
- **Limits:** pay percent in whole points. Leave required by state law, highly paid employees and more than 12 weeks are for the caller.

```lean
theorem leaveCredit_correct (w p normal premium : Int) :
    let base := if premium = 1 then w else min w normal
    (50 ≤ p → p ≤ 100 → Nearest (leaveCredit.run [w, p, normal, premium]) (base * p) 400) ∧ (100 ≤ p → Nearest (leaveCredit.run [w, p, normal, premium]) (base * 25000) 100000) ∧ (p < 50 → leaveCredit.run [w, p, normal, premium] = 0)
```

### Child care and military pay credits: a percentage up to a limit

- **Law:** IRC 45F(a), (b)(1); 45P(a), (b)(1).
- **Says:** the child care credit is the nearest cent to 40% (small business 50%) of care costs plus 10% of referral costs, at most $500,000 ($600,000). The limit is reached at $1,250,000 of care costs, or $1,200,000 for a small business. The military pay credit is the nearest cent to 20% of at most $20,000 for each employee, so at most $4,000.
- **Why:** a small business reaches its higher limit at a lower cost, because its rate is higher too.
- **Limits:** child care limits for 2026; they are indexed later. Costs used for the credit reduce the deduction or the basis.

```lean
theorem careDuty_correct (c r x : Int) :
    (∃ t, Nearest t (c * 40000 + r * 10000) 100000 ∧ careCredit.run [c, r, 3200000001, 0] = min t 50000000) ∧ (∃ t, Nearest t (c * 50000 + r * 10000) 100000 ∧ careCredit.run [c, r, 3200000000, 0] = min t 60000000) ∧
    careCredit.run [124999900, 0, 3200000001, 0] < 50000000 ∧ careCredit.run [125000000, 0, 3200000001, 0] = 50000000 ∧ careCredit.run [120000000, 0, 3200000000, 0] = 60000000 ∧ Nearest (dutyCredit.run [x]) (min x 2000000 * 20000) 100000 ∧ dutyCredit.run [x] ≤ 400000
```

### Research credit: at most 10% of expenses, because the base is never less than half

- **Law:** IRC 41(a)(1) "20 percent of the excess"; (c)(1), (c)(2) "In no event shall the base amount be less than 50 percent of the qualified research expenses for the credit year."
- **Says:** the regular credit is the nearest cent to 20% of expenses above the larger of (fixed percentage x average receipts) and half of the expenses. It is never negative and never above 10% of expenses (plus half a cent). The simplified credit is the nearest cent to 14% of expenses above half of the three-year average, which is a sixth of the three years' sum; or to 6% of expenses if one of the three years had none.
- **Why:** advertised as "20 percent", the credit is really 10% or less.
- **Limits:** before the choice between a smaller deduction and a credit reduced by 21% (280C(c)). Basic research payments and energy consortia are not covered.

```lean
theorem research_correct (q f r a b c : Int) (hq : 0 ≤ q) :
    Nearest (research.run [q, f, r]) (max 0 (q * 100000 - max (r * f) (q * 50000)) * 20000) 10000000000 ∧ 0 ≤ research.run [q, f, r] ∧ 10 * research.run [q, f, r] ≤ q + 5 ∧
    (0 < a → 0 < b → 0 < c → Nearest (researchSimple.run [q, a, b, c]) (max 0 (q * 6 - (a + b + c)) * 14000) 600000) ∧ (min a (min b c) ≤ 0 → Nearest (researchSimple.run [q, a, b, c]) (q * 6000) 100000)
```

### Counterexample: having done a little research before more than doubles the simplified credit

- **Law:** IRC 41(c)(4)(A), (B): 6 percent applies if there were no expenses "in any one of the 3 taxable years preceding".
- **Says:** with $100,000 of research expenses this year, a company with none in the last three years gets $6,000. One with a single dollar in each of them gets $13,999.93.
- **Why:** "more past spending means a smaller credit" is false at zero. A start-up that missed the paperwork for small early expenses loses more than half of the credit.

```lean
theorem research_newcomer : researchSimple.run [10000000, 0, 0, 0] = 600000 ∧ researchSimple.run [10000000, 100, 100, 100] = 1399993
```

### Gifts of business owners: only what is above half a percent of income counts

- **Law:** IRC 170(b)(1)(I): "only to the extent that the aggregate of such contributions exceeds 0.5 percent of the taxpayer's contribution base"; (H): the base is adjusted gross income without loss carrybacks.
- **Says:** the deduction is the nearest cent to gifts less 0.5% of income, zero if gifts are at or below that, never more than the gifts, and it rises dollar for dollar above the floor. An owner with $200,000 of income who gives $5,000 deducts $4,000.
- **Why:** from 2026 an S corporation or partnership that passes a small gift through to its owners usually passes through nothing deductible.
- **Limits:** itemizers only. The percentage limits come first, and the order in which kinds of gifts use up the floor matters for what is carried forward.

```lean
theorem giftAfterFloor_correct (g a k : Int) (ha : 0 ≤ a) (hg : 0 ≤ g) :
    Nearest (giftAfterFloor.run [g, a]) (max 0 (g * 100000 - a * 500)) 100000 ∧ (g * 200 ≤ a → giftAfterFloor.run [g, a] = 0) ∧ giftAfterFloor.run [g, a] ≤ g ∧ (0 ≤ k → a ≤ g * 200 → giftAfterFloor.run [g + k, a] = giftAfterFloor.run [g, a] + k) ∧
    giftAfterFloor.run [500000, 20000000] = 400000
```

### What each percentage in this file comes to on $1,000

- **Law:** IRC 6662(a) "20 percent", (h), (i), (j) "40 percent", (l) "50 percent", 6663(a) "75 percent"; 4972, 4979, 4971(a)(1) and (3) "10 percent", 4971(a)(2) "5 percent", 4971(b) "100 percent", 4980 "20 percent" and "50 percent"; 4942 "30 percent", 4943, 4944, 4955 "10 percent", 4945, 4966 "20 percent", 4911 "25 percent", 4912 "5 percent", 4967 "125 percent"; 6676 "20 percent", 4940 "1.39 percent", 4985 with 1(h)(1)(D) "20 percent", 5000 "25 percent", 887 "4 percent", 4671(b)(2) "10 percent", 5000C "2 percent".
- **Says:** on $1,000 the six accuracy and fraud penalties are $200, $400, $400, $400, $500 and $750. The eight retirement plan taxes are $100, $100, $100, $50, $100, $1,000, $200 and $500. The nine taxes on charities are $300, $100, $100, $200, $250, $50, $100, $200 and $1,250. The seven single-rate taxes, in the order listed above, are $200, $13.90, $200, $250, $40, $100 and $20.
- **Why:** the family theorems hold for any rate, so they would still pass with a wrong one. These amounts were worked out from the statute's words and not from the constants, so a wrong rate, or two table lines in the wrong order, fails here.

```lean
theorem special_rates :
    [0, 1, 2, 3, 4, 5].map (fun k => accuracy.run [100000, k, 600000, 0]) = [20000, 40000, 40000, 40000, 50000, 75000] ∧
    [0, 1, 2, 3, 4, 5, 6, 7].map (fun k => planExcise.rule.run [100000, k]) = [10000, 10000, 10000, 5000, 10000, 100000, 20000, 50000] ∧
    [0, 1, 2, 3, 4, 5, 6, 7, 8].map (fun k => exemptExcise.rule.run [100000, k]) = [30000, 10000, 10000, 20000, 25000, 5000, 10000, 20000, 125000] ∧
    [excessRefund, foundation, insider, nonconform, shipping, importedSubstance, procurement].map (fun f => f.rule.run [100000]) = [20000, 1390, 20000, 25000, 4000, 10000, 2000]
```

### The bounded allocation computes the rounded present-value ratio

- **Law:** 26 CFR 1.280G-1 Q&A 38 allocates in proportion to present values.
- **Says:** with other payments present, the result equals the nearest cent to the annual base times this present value divided by the total present value.
- **Why:** multiplying first could overflow on large awards. Splitting the numerator must preserve the allocation down to the cent.
- **Limits:** half cents round up. The single-payment case receives the full base by definition.

```lean
theorem allocatedShare_ratio (b q other : Int) (hb : 0 ≤ b) (hq : 0 ≤ q)
    (ho : 0 < other) (ht : q + other ≤ 2000000000000) :
    allocatedShare b q other = (b * q + (q + other) / 2) / (q + other)
```

### Apply the parachute test jointly and the compensation offset separately

- **Law:** IRC 280G(b)(1)–(4), 4999 and 26 CFR 1.280G-1 Q&A 38–39.
- **Says:** for each payment above the joint trigger, subtract its allocated share or its proven past pay, whichever is larger, before applying 20%.
- **Why:** two equal $150,000 payments with $100,000 of past pay in just one yield $30,000 tax.
- **Limits:** enter each payment separately. The allocation rounds to cents. The high and low parts of the base are split at one million cents. Because the payment value is at most the total, the quotient cannot exceed the high part, the carry is below the total and the low part is below one million. The range guards therefore leave the amounts unchanged.

```lean
theorem golden_correct (p q b r e other : Int) :
    let excess := if e = 1 then 0 else if b * 3 ≤ q + other then max 0 (p - max (allocatedShare b q other) r) else 0
    parachute.run [p,q,b,r,e,other] = excess ∧ golden.run [p,q,b,r,e,other] = (excess * 20000 + 50000) / 100000
```

### Gross valuation penalties require an annual underpayment above the applicable limit

- **Law:** IRC 6662(e)(2) and (h). Gross valuation changes the percentage but retains the strict dollar test.
- **Says:** the gross income tax valuation rate is zero through $5,000 or $10,000 for a corporation other than an S corporation or personal holding company.
- **Why:** a claim of twice the correct basis alone does not establish the dollar test.
- **Limits:** the annual total includes all substantial chapter 1 valuation misstatements.
- **Covers:** AccuracyOrFraudPenalty

```lean
theorem accuracy_correct (x k total corp : Int) :
    accuracy.run [x,k,total,corp] =
      (let rate := if k = 0 then 20000 else if k = 1 then 40000 else if k = 2 then 40000 else if k = 3 then 40000 else if k = 4 then 50000 else 75000
       let amount := (x * rate + 50000) / 100000
       if k = 1 then (if total ≤ (if corp = 1 then 1000000 else 500000) then 0 else amount) else amount)
```

### Normal pay caps wages independently of the percentage cap

- **Law:** IRC 45S(a)(1) and (b)(1).
- **Says:** cap each employee's wages at normal wages for the leave hours. The insurance election instead uses premiums.
- **Why:** 120% pay for 40 hours at $25 gives a $250 credit rather than $300.

```lean
theorem leaveCredit_all (w p normal premium : Int) :
    leaveCredit.run [w,p,normal,premium] =
      ((if premium = 1 then w else min w normal) * (if 50 ≤ p then min (12500 + (p - 50) * 250) 25000 else 0) + 50000) / 100000
```

### Official example: understatements of $8,163 and $5,775 are substantial

- **Law:** 26 CFR 1.6662-4(b)(6), Example 1, and (c)(5), Example 3 (federal/cfr/t26/part1.txt): a return with "tax liability of $2,734" and a correct tax of "$12,339"; because of an item with substantial authority "the amount of tax that is treated as shown on A's return is $4,176"; "Because the $8,163 understatement exceeds the greater of 10 percent of the tax required to be shown on the return for the year, i.e., $1,234 ($12,339 × .10) or $5,000, A has a substantial understatement"; an understatement of "$5,775" with a correct tax of "$7,279" is substantial too.
- **Says:** in the first example the understatement before the reduction is $9,605 ($12,339 less $2,734), the reduction for substantial authority is $1,442 ($4,176 less $2,734), and $8,163 remain. The rule answers yes for both individuals.
- **Why:** the inputs and answers are copied from the regulation, and the two differences are taken from its figures. In both cases the $5,000 floor decides and not the 10 percent.
- **Limits:** the regulation prints no example with the answer no, so the examples alone would accept a rule that always says yes. The theorems above fix the limit from both sides.

```lean
theorem substantial_official :
    1233900 - 273400 = (960500 : Int) ∧ 417600 - 273400 = (144200 : Int) ∧ 960500 - 144200 = (816300 : Int) ∧
    substantial.run [960500, 1233900, 0, 0, 144200, 1] = 1 ∧ substantial.run [577500, 727900, 0, 0, 0, 0] = 1
```

### Official example: 2% of a $50 million federal purchase, and of the taxed part of two payments of $5 million

- **Law:** 26 CFR 1.5000C-6, Examples 3, 4 and 5 (federal/cfr/t26/part1.txt): "Agency M must withhold $1 million (2 percent of $50 million) on the payment"; with a contract price of $10 million of which $3 million is not exempt, "Agency N withholds $30,000 on each payment"; the tax on both payments together "is $60,000".
- **Says:** the rule gives $1,000,000 on $50,000,000. Of each payment of $5,000,000 the part 3/10 is taxed, which is $1,500,000, and gives $30,000; the $3,000,000 of both payments give $60,000.
- **Why:** the inputs and results are copied from the regulation. The second example shows what the input means: the part of the payment that is not exempt, and not the whole payment.

```lean
theorem procurement_official :
    procurement.rule.run [5000000000] = 100000000 ∧ procurement.rule.run [500000000 * 3 / 10] = 3000000 ∧ procurement.rule.run [300000000] = 6000000
```

### Official example: income deferred by a fiscal year, $40,000, $137,500 and $150,000

- **Law:** 26 CFR 1.7519-1T(b)(5)(vi), Examples 3 and 4, and (d), Example 1 (federal/cfr/t26/part1.txt): "D has net base year income of $40,000"; "E's net base year income is $137,500"; "G's net base year income is $150,000 ($300,000 × 6/12)".
- **Says:** income of $140,000 with $60,000 of owner pay, $10,000 of it in the three deferral months, gives $40,000. Income of $120,000 with $90,000 of owner pay, $55,000 of it in eleven deferral months, gives $137,500. Income of $300,000 with six months and no owner pay gives $150,000.
- **Why:** these are the examples of the regulation that the theorem on this rule above does not use. The second has a bonus paid after the deferral months, which makes the deferred income larger than the income itself.
- **Limits:** the deposit printed in the last example ($13,500) uses the rates of 1987. Another example has a base year of two months; the rule is for twelve months and does not cover it.

```lean
theorem baseIncome_official :
    baseIncome.run [14000000, 3, 6000000, 1000000] = 4000000 ∧ baseIncome.run [12000000, 11, 9000000, 5500000] = 13750000 ∧
    baseIncome.run [30000000, 6, 0, 0] = 15000000
```

Supporting lemmas: `nearCent`, `parachute_eval`, `golden_eval`, `endowment_eval`, `cobra_period`, `cobra_eval`, `planFailure_eval`, `railTier1_year_example`, `electPay_eval`, `branchAmount_eval`, `payout_nearest`, `substantial_reduction_example`, `holdingCompany_example`, `planFailure_insurer_example`, `managerDefense_example`, `cobraCutoff_example`, `smallEmployerCobra_example`, `churchPlan_example`, `missingTin_example`, `careReceipt_limit`, `noParticipant_example`, `startupGrace_example`, `contribCredit_examples`, `golden_split_example`, `valuation_example`, `leaveCredit_example`.


## Federal income tax withholding, 2026

Source: [`proofs/TaxKernel/Federal/Withholding.lean`](TaxKernel/Federal/Withholding.lean)

Law: IRC 3402(a) tells employers to withhold under tables or procedures prescribed by the Secretary; IRS Publication 15-T (2026),
section 1, is that procedure for automated payroll ("percentage method", Worksheet 1A).

The worksheet divides twice and multiplies by a percentage, and only allows (does not require) rounding. We compute the exact value of the
worksheet as one fraction and round once, at the end, to the nearest cent. Annual amounts inside the calculation are therefore carried in
units of 1/100,000 cent ("scaled").

### Married filing jointly, standard: the printed table is the marginal-rate tax

- **Law:** Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
- **Says:** for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages falling in that bracket.
- **Why:** column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof cross-checks all 21 numbers of the schedule against each other.
- **Limits:** a consistent misprint in the source (or the same slip in two places) would not be caught.

```lean
theorem stdMfj_marginal (x : Int) : whStdMfj.run [x] =
    slice x 1930000 4410000 10000 + slice x 4410000 12010000 12000 + slice x 12010000 23070000 22000 +
    slice x 23070000 42285000 24000 + slice x 42285000 53175000 32000 + slice x 53175000 78800000 35000 +
    (x - min x 78800000) * 37000
```

### Married filing jointly, standard: earning more never lowers withholding

- **Law:** Pub. 15-T (2026), section 1.
- **Says:** the annual tentative amount is non-decreasing in the annual wage.
- **Why:** employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
- **Limits:** concerns the annual amount before credits; the paycheck version is `withholding_mono`.

```lean
theorem stdMfj_mono (x y : Int) (h : x ≤ y) : whStdMfj.run [x] ≤ whStdMfj.run [y]
```

### Single, standard: the printed table is the marginal-rate tax

- **Law:** Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
- **Says:** for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages falling in that bracket.
- **Why:** column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof cross-checks all 21 numbers of the schedule against each other.
- **Limits:** a consistent misprint in the source (or the same slip in two places) would not be caught.

```lean
theorem stdSingle_marginal (x : Int) : whStdSingle.run [x] =
    slice x 750000 1990000 10000 + slice x 1990000 5790000 12000 + slice x 5790000 11320000 22000 +
    slice x 11320000 20927500 24000 + slice x 20927500 26372500 32000 + slice x 26372500 64810000 35000 +
    (x - min x 64810000) * 37000
```

### Single, standard: earning more never lowers withholding

- **Law:** Pub. 15-T (2026), section 1.
- **Says:** the annual tentative amount is non-decreasing in the annual wage.
- **Why:** employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
- **Limits:** concerns the annual amount before credits; the paycheck version is `withholding_mono`.

```lean
theorem stdSingle_mono (x y : Int) (h : x ≤ y) : whStdSingle.run [x] ≤ whStdSingle.run [y]
```

### Head of household, standard: the printed table is the marginal-rate tax

- **Law:** Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
- **Says:** for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages falling in that bracket.
- **Why:** column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof cross-checks all 21 numbers of the schedule against each other.
- **Limits:** a consistent misprint in the source (or the same slip in two places) would not be caught.

```lean
theorem stdHoh_marginal (x : Int) : whStdHoh.run [x] =
    slice x 1555000 3325000 10000 + slice x 3325000 8300000 12000 + slice x 8300000 12125000 22000 +
    slice x 12125000 21730000 24000 + slice x 21730000 27175000 32000 + slice x 27175000 65615000 35000 +
    (x - min x 65615000) * 37000
```

### Head of household, standard: earning more never lowers withholding

- **Law:** Pub. 15-T (2026), section 1.
- **Says:** the annual tentative amount is non-decreasing in the annual wage.
- **Why:** employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
- **Limits:** concerns the annual amount before credits; the paycheck version is `withholding_mono`.

```lean
theorem stdHoh_mono (x y : Int) (h : x ≤ y) : whStdHoh.run [x] ≤ whStdHoh.run [y]
```

### Married filing jointly, Step 2 checkbox: the printed table is the marginal-rate tax

- **Law:** Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
- **Says:** for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages falling in that bracket.
- **Why:** column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof cross-checks all 21 numbers of the schedule against each other.
- **Limits:** a consistent misprint in the source (or the same slip in two places) would not be caught.

```lean
theorem boxMfj_marginal (x : Int) : whBoxMfj.run [x] =
    slice x 1610000 2850000 10000 + slice x 2850000 6650000 12000 + slice x 6650000 12180000 22000 +
    slice x 12180000 21787500 24000 + slice x 21787500 27232500 32000 + slice x 27232500 40045000 35000 +
    (x - min x 40045000) * 37000
```

### Married filing jointly, Step 2 checkbox: earning more never lowers withholding

- **Law:** Pub. 15-T (2026), section 1.
- **Says:** the annual tentative amount is non-decreasing in the annual wage.
- **Why:** employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
- **Limits:** concerns the annual amount before credits; the paycheck version is `withholding_mono`.

```lean
theorem boxMfj_mono (x y : Int) (h : x ≤ y) : whBoxMfj.run [x] ≤ whBoxMfj.run [y]
```

### Head of household, Step 2 checkbox: the printed table is the marginal-rate tax

- **Law:** Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
- **Says:** for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages falling in that bracket.
- **Why:** column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof cross-checks all 21 numbers of the schedule against each other.
- **Limits:** a consistent misprint in the source (or the same slip in two places) would not be caught.

```lean
theorem boxHoh_marginal (x : Int) : whBoxHoh.run [x] =
    slice x 1207500 2092500 10000 + slice x 2092500 4580000 12000 + slice x 4580000 6492500 22000 +
    slice x 6492500 11295000 24000 + slice x 11295000 14017500 32000 + slice x 14017500 33237500 35000 +
    (x - min x 33237500) * 37000
```

### Head of household, Step 2 checkbox: earning more never lowers withholding

- **Law:** Pub. 15-T (2026), section 1.
- **Says:** the annual tentative amount is non-decreasing in the annual wage.
- **Why:** employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
- **Limits:** concerns the annual amount before credits; the paycheck version is `withholding_mono`.

```lean
theorem boxHoh_mono (x y : Int) (h : x ≤ y) : whBoxHoh.run [x] ≤ whBoxHoh.run [y]
```

### Single, Step 2 checkbox: the printed table is the marginal-rate tax except for two small steps

- **Law:** Pub. 15-T (2026), section 1, Step 2 checkbox schedule, Single or Married Filing Separately.
- **Says:** the printed schedule is 12 cents a year below the marginal-rate tax from $108,938 and 6 cents a year above it from $328,350.
- **Why:** the other five schedules are exactly continuous. This one is not, because the IRS halves the standard thresholds and rounds them to whole dollars. Proving the exact difference shows that the discrepancy is in the source and not a transcription error.
- **Limits:** we implement the table as printed, since the publication is the authority.

```lean
theorem boxSingle_marginal (x : Int) : whBoxSingle.run [x] =
    slice x 805000 1425000 10000 + slice x 1425000 3325000 12000 + slice x 3325000 6090000 22000 +
    slice x 6090000 10893800 24000 + slice x 10893800 13616300 32000 + slice x 13616300 32835000 35000 +
    (x - min x 32835000) * 37000 +
    (if 32835000 ≤ x then 600000 else if 10893800 ≤ x then -1200000 else 0)
```

### Single, Step 2 checkbox: earning one cent more can lower annual withholding

- **Law:** same schedule.
- **Says:** at an annual wage of $108,937.99 the printed table withholds more than at $108,938.00.
- **Why:** records that monotonicity is false for this official table. We state the counterexample instead of quietly weakening the claim.

```lean
theorem boxSingle_not_mono : whBoxSingle.run [10893800] < whBoxSingle.run [10893799]
```

### Single, Step 2 checkbox: the drop is never more than 12 cents a year

- **Law:** same schedule.
- **Says:** if annual wages rise, annual tentative withholding falls by at most 12 cents. The second part shows a biweekly paycheck: with the box checked and $11 of other yearly income, pay of $4,189.49 has $788.93 withheld and pay of $4,189.50 has $788.92.
- **Why:** bounds the practical effect of the irregularity. Before rounding, 12 cents a year are under half a cent on a biweekly paycheck. After rounding to the cent this can still show as one whole cent less, as in the example.

```lean
theorem boxSingle_almost_mono (x y : Int) (h : x ≤ y) : whBoxSingle.run [x] ≤ whBoxSingle.run [y] + 12 * 100000 ∧
    federalWithholding.run [418949, 26, 0, 1, 1100, 0, 0, 0] = 78893 ∧ federalWithholding.run [418950, 26, 0, 1, 1100, 0, 0, 0] = 78892
```

### Checking the Step 2 box never lowers withholding (joint filers)

- **Law:** Form W-4 Step 2(c); Pub. 15-T (2026), Worksheet 1A line 1g and both schedules.
- **Says:** for the same annual wage, the checkbox schedule on the full wage is at least the standard schedule on the wage less the line 1g amount.
- **Why:** the box exists to withhold more for two-job households. If this failed, either a schedule or a line 1g amount would be wrong. It ties together the two halves of the published page.

```lean
theorem box_ge_std_mfj (x : Int) (h : 0 ≤ x) : whStdMfj.run [max 0 (x - 1290000)] ≤ whBoxMfj.run [x]
```

### Checking the Step 2 box never lowers withholding (single filers)

- **Law:** Form W-4 Step 2(c); Pub. 15-T (2026), Worksheet 1A line 1g and both schedules.
- **Says:** for the same annual wage, the checkbox schedule on the full wage is at least the standard schedule on the wage less the line 1g amount.
- **Why:** the box exists to withhold more for two-job households. If this failed, either a schedule or a line 1g amount would be wrong. It ties together the two halves of the published page.

```lean
theorem box_ge_std_single (x : Int) (h : 0 ≤ x) : whStdSingle.run [max 0 (x - 860000)] ≤ whBoxSingle.run [x]
```

### Checking the Step 2 box never lowers withholding (heads of household)

- **Law:** Form W-4 Step 2(c); Pub. 15-T (2026), Worksheet 1A line 1g and both schedules.
- **Says:** for the same annual wage, the checkbox schedule on the full wage is at least the standard schedule on the wage less the line 1g amount.
- **Why:** the box exists to withhold more for two-job households. If this failed, either a schedule or a line 1g amount would be wrong. It ties together the two halves of the published page.

```lean
theorem box_ge_std_hoh (x : Int) (h : 0 ≤ x) : whStdHoh.run [max 0 (x - 860000)] ≤ whBoxHoh.run [x]
```

### Withholding is the exact worksheet result to the nearest cent, and zero for an exempt employee

- **Law:** IRC 3402(a), (n); Pub. 15-T (2026), Worksheet 1A, lines 1a to 4b; the same, Form W-4 and exemption: employees who check the box "shall have no federal income tax withheld from their paychecks except in the case of certain supplemental wages".
- **Says:** without a claim to be exempt, the amount withheld, less any extra the employee asked for, is the exact annual amount after credits divided by the number of pay periods, rounded to the nearest cent with halves up. With the claim it is zero, whatever the other answers are.
- **Why:** this is the correctness statement. `Nearest.unique` shows only one number satisfies it.
- **Limits:** the publication permits, but does not define, rounding to cents. Rounding at every worksheet line instead of once can differ by a cent. Whether the employee may claim to be exempt is not tested.

```lean
theorem withholding_correct (w p st bx o d c e x : Int) (hp : 1 ≤ p) :
    (x = 1 → federalWithholding.run [w, p, st, bx, o, d, c, e, x] = 0) ∧
    (x ≠ 1 → Nearest (federalWithholding.run [w, p, st, bx, o, d, c, e, x] - e) (dueSpec w p st bx o d c) (p * 100000))
```

### An exempt employee: $1,000 a week, single, nothing withheld instead of $78.08

- **Law:** IRC 3402(n); Pub. 15-T (2026): an employee who checks the box for exemption "shall have no federal income tax withheld".
- **Says:** the same weekly paycheck of $1,000 gives $78.08 without the claim and nothing with it, even if extra withholding is entered.
- **Why:** the first version of this rule did not ask; the comparison with a list of facts made from the law alone found it.

```lean
theorem withholding_exempt_example : federalWithholding.run [100000, 52, 0, 0, 0, 0, 0, 0, 0] = 7808 ∧ federalWithholding.run [100000, 52, 0, 0, 0, 0, 0, 0, 1] = 0 ∧
    federalWithholding.run [100000, 52, 0, 0, 0, 0, 0, 500, 1] = 0
```

### A bigger paycheck never has less withheld

- **Law:** Pub. 15-T (2026), Worksheet 1A.
- **Says:** with the same Form W-4 and pay frequency, raising taxable wages cannot reduce federal withholding, for every schedule except Single with the Step 2 box.
- **Why:** the first thing an employee notices. The exception is real and comes from the printed table (`boxSingle_not_mono`).

```lean
theorem withholding_mono (w w' p st bx o d c e x : Int) (hp : 1 ≤ p) (h : w ≤ w') (hx : ¬(st ≠ 1 ∧ st ≠ 2 ∧ bx = 1)) :
    federalWithholding.run [w, p, st, bx, o, d, c, e, x] ≤ federalWithholding.run [w', p, st, bx, o, d, c, e, x]
```

### Claiming more credits never raises withholding

- **Law:** Form W-4 Step 3; Pub. 15-T (2026), Worksheet 1A, lines 3a to 3c.
- **Says:** withholding is non-increasing in the Step 3 amount.
- **Why:** guards the sign and position of the credit in the calculation, a classic transcription error.

```lean
theorem withholding_credit_antitone (w p st bx o d c c' e x : Int) (hp : 1 ≤ p) (h : c ≤ c') :
    federalWithholding.run [w, p, st, bx, o, d, c', e, x] ≤ federalWithholding.run [w, p, st, bx, o, d, c, e, x]
```

### Withholding is never negative and never more than 37% of the wage

- **Law:** Pub. 15-T (2026): 37% is the highest rate in every schedule.
- **Says:** with no Step 4(a) other income and no Step 4(c) extra amount, withholding is between zero and 37% of taxable wages (plus half a cent of rounding).
- **Why:** withholding that could exceed pay would be a payroll incident. It also shows no rounding or bracket path leaks above the top rate.
- **Limits:** other income or an extra amount can push withholding above this bound, and can even exceed the paycheck; that is what the employee asked for.

```lean
theorem withholding_bounds (w p st bx d c x : Int) (hw : 0 ≤ w) (hp : 1 ≤ p) (hd : 0 ≤ d) (hc : 0 ≤ c) :
    0 ≤ federalWithholding.run [w, p, st, bx, 0, d, c, 0, x] ∧
    100000 * federalWithholding.run [w, p, st, bx, 0, d, c, 0, x] ≤ 37000 * w + 50000
```

### The whole-dollar option is the exact worksheet result, extra amount included, to the nearest dollar

- **Law:** Pub. 15-T (2026), Rounding: "You may also round the tax for the pay period to the nearest dollar", by "dropping amounts under 50 cents and increasing amounts from 50 to 99 cents to the next dollar"; exempt employees: IRC 3402(n).
- **Says:** without a claim to be exempt, the result is 100 cents times the exact amount for the pay period plus the extra amount, rounded to the nearest dollar, halves up. With the claim it is zero.
- **Why:** the IRS wage-bracket tables use whole dollars, so this version is the one compared with thousands of official table entries. The first version rounded before it added the extra amount of Step 4(c), so the money withheld was not always a whole dollar.
- **Limits:** rounds the exact amount once. Rounding to cents first and then to dollars could differ when the exact amount is just under 50 cents.

```lean
theorem withholdingDollars_correct (w p st bx o d c e x : Int) (hp : 1 ≤ p) :
    (x = 1 → federalWithholdingDollars.run [w, p, st, bx, o, d, c, e, x] = 0) ∧
    (x ≠ 1 → ∃ t, federalWithholdingDollars.run [w, p, st, bx, o, d, c, e, x] = 100 * t ∧
      Nearest t (dueSpec w p st bx o d c + e * (p * 100000)) (p * 100000 * 100))
```

### Whole dollars: 75 cents of extra withholding on a paycheck too small for tax becomes one dollar

- **Law:** as above.
- **Says:** $100 a week, single, with $0.75 extra gives $1.00; a weekly paycheck of $1,000 gives $78 and, with a claim to be exempt, nothing.
- **Why:** the case in which the first version answered $0.75, which is not a whole dollar.

```lean
theorem withholdingDollars_example : federalWithholdingDollars.run [10000, 52, 0, 0, 0, 0, 0, 75, 0] = 100 ∧
    federalWithholdingDollars.run [100000, 52, 0, 0, 0, 0, 0, 0, 0] = 7800 ∧ federalWithholdingDollars.run [100000, 52, 0, 0, 0, 0, 0, 0, 1] = 0
```

### Old Form W-4: the exact worksheet result to the nearest cent

- **Law:** Pub. 15-T (2026), Worksheet 1A, lines 1j to 1l ("Multiply line 1j by $4,300") and Step 2, which sends these employees to the standard schedule.
- **Says:** the result less the extra amount is the nearest cent to the standard-schedule tax on annual wages less $4,300 per allowance, divided by the number of pay periods.
- **Why:** employees who never filed a new Form W-4 are still paid this way. It also opens 13,145 official table entries to comparison.

```lean
theorem oldForm_correct (w p m a e : Int) (hp : 1 ≤ p) :
    Nearest (federalWithholdingOldForm.run [w, p, m, a, e] - e) (tentativeSpec (max 0 (w * p - a * 430000)) m 0) (p * 100000)
```

### An old form with two allowances withholds the same as a new blank form, for single employees; three allowances match a joint filer's new form

- **Law:** Pub. 15-T (2026): line 1g subtracts $8,600 or $12,900, and each allowance is worth $4,300.
- **Says:** for the same pay, the two worksheets give the same cent.
- **Why:** 2 x $4,300 = $8,600 and 3 x $4,300 = $12,900. The equality explains the IRS "computational bridge" between the two forms and cross-checks three constants.

```lean
theorem oldForm_bridge (w p e : Int) :
    federalWithholdingOldForm.run [w, p, 0, 2, e] = federalWithholding.run [w, p, 0, 0, 0, 0, 0, e, 0] ∧
    federalWithholdingOldForm.run [w, p, 1, 3, e] = federalWithholding.run [w, p, 1, 0, 0, 0, 0, e, 0]
```

Supporting lemmas: `eval_schedule`, `run_schedule`, `withholding_eval`, `tentative_mono`, `tentative_bounds`.


## Florida corporate income tax

Source: [`proofs/TaxKernel/Florida/Corporate.lean`](TaxKernel/Florida/Corporate.lean)

Law: s. 220.11(2)(a) and 220.1105(5) (5.5%), s. 220.14 ($50,000 exemption), s. 220.15 (three-factor apportionment, sales counted twice),
s. 220.13(1)(a)1. (Florida's own tax is added back, so it is not deducted from its own base). Form F-1120 instructions fix the rounding of the fraction: six decimal places. A group shares one exemption (s. 220.14(3), (4)), a short year has a part of it (s. 220.14(2)), and nonbusiness income allocated to Florida is added (s. 220.12).
S corporations, partnerships, LLCs taxed as such and sole proprietors do not owe this tax on ordinary business income.

### A Florida apportionment factor rounds to the nearest millionth

- **Law:** s. 220.15(2), (4), (5), Florida numerator over the corresponding amount everywhere.
- **Says:** when the denominator is positive and the Florida amount does not exceed it, the result differs from the exact share by at most half a millionth.
- **Why:** one third gives 333,333 millionths. Staying between zero and one alone would also allow zero for that share.
- **Limits:** the separate factor_bounds lemma bounds all nonnegative inputs, including an empty denominator.

```lean
theorem factor_correct (a b : Int) (h : a ≤ b) (hb : 0 < b) : Nearest (factor.run [a, b]) (a * 1000000) b
```

### The apportionment fraction uses the statutory weights, including the special cases

- **Law:** s. 220.15(1): sales 50 percent, property 25, payroll 25; paragraph (a): a single existing factor counts 100 percent; (b): without sales, property and payroll 50 percent each; (c): without property or payroll, the other counts 33 1/3 percent and sales 66 2/3 percent. A factor is missing if its denominator "is zero or is determined by the department to be insignificant". Rule 12C-1.015(2): a taxpayer not doing business inside and outside Florida has "all of its adjusted federal income" taxed. F-1120 instructions: round each weighted factor to six decimals.
- **Says:** for all eight combinations of missing factors, the rule gives the sum of the weighted factors, each rounded half up. A factor that the Department has set aside is treated like one that does not exist, whatever its amounts.
- **Why:** the reweighting cases are rarely tested in practice because few taxpayers hit them; a proof covers them at no extra cost. The one-third weights are used exactly, not as 0.33. An earlier version knew only denominators of zero and was false about the law: with $1 of property that the Department ignores it gave 0.500000 instead of 0.666667.
- **Limits:** with no factor left the rule answers 100%. The law says so only for a business that is not taxed outside Florida; for another one it is silent.

```lean
theorem apportionment_correct (a b' c d' e f' i j k : Int) :
    apportionment.run [a, b', c, d', e, f', i, j, k] =
      fractionSpec (factor.run [a, b']) (factor.run [c, d']) (factor.run [e, f']) (if i = 0 then b' else 0) (if j = 0 then d' else 0) (if k = 0 then f' else 0)
```

### A property factor that the Department ignores leaves two thirds for sales

- **Law:** s. 220.15(1)(c): if the denominator for property "is zero or is insignificant", payroll counts "33 1/3 percent" and sales "66 2/3 percent".
- **Says:** with $1 million of sales, all in Florida, and $1 of property and $100,000 of payroll, all elsewhere, the fraction is 0.666667 if the Department has found the property insignificant, and 0.500000 if it has not.
- **Why:** a worked case from the standing check of theorems against the law. It was wrong in the earlier version.

```lean
theorem apportionment_set_aside : apportionment.run [100000000, 100000000, 0, 100, 0, 10000000, 0, 1, 0] = 666667 ∧
    apportionment.run [100000000, 100000000, 0, 100, 0, 10000000, 0, 0, 0] = 500000
```

### The fraction is never below 0 and never above 100%

- **Law:** s. 220.15(1).
- **Says:** for amounts that are not negative, the fraction is between 0 and 1,000,000 millionths, whatever the Department has set aside.
- **Why:** weights of 1/3 and 2/3 with rounding could in principle add up to 1,000,001. They do not. The bounds alone do not say that the fraction is right; `apportionment_correct` does, and `apportionment_all_florida` has the upper end.

```lean
theorem apportionment_bounds (a b c d e f i j k : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) (he : 0 ≤ e) (hf : 0 ≤ f) :
    0 ≤ apportionment.run [a, b, c, d, e, f, i, j, k] ∧ apportionment.run [a, b, c, d, e, f, i, j, k] ≤ 1000000
```

### A business entirely in Florida gets exactly 100%

- **Law:** s. 220.15(1).
- **Says:** if the Florida amount equals the total for sales, for property and for payroll, the fraction is 1,000,000 millionths, despite the rounding of each part, whichever factors exist and whichever the Department has set aside.
- **Why:** weights of 1/3 and 2/3 with rounding could in principle add up to 999,999, and the business would then pay tax on a little less than all its income.
- **Limits:** a business with no sales, property or payroll anywhere also gets 100%. That is our choice, listed in proofs/AMBIGUITIES.md.

```lean
theorem apportionment_all_florida (b d f i j k : Int) (hb : 0 ≤ b) (hd : 0 ≤ d) (hf : 0 ≤ f) :
    apportionment.run [b, b, d, d, f, f, i, j, k] = 1000000
```

### Florida corporate tax: 5.5% of Florida income above the exemption this corporation may use

- **Law:** s. 220.12 (net income is the apportioned share "plus nonbusiness income allocated to this state ... less the exemption allowed by s. 220.14"), s. 220.14(1) ($50,000), (2) (a short year: "prorated on the basis of the number of days in such year to 365"), (4) (a controlled group: "divided equally among such Florida members of the group, unless all of such members consent" to another split), s. 220.1105(5) (5.5 percent).
- **Says:** if other members of a controlled group have the part o of the $50,000 exemption, there is one allowed exemption E, the nearest cent to ($50,000 - o) x days / 365 (a full year counts as 365 days), and the tax is the nearest cent to 5.5% of (income x fraction + nonbusiness income - E), computed on exact fractions of a cent; zero when that is negative. A loss on either side reduces the other.
- **Why:** the order matters. The exemption comes off after apportionment, so a multistate taxpayer keeps the full $50,000. An earlier version rounded the apportioned income first; comparison with the control group showed one-cent differences in about 1 of 700 random cases, so the rule now follows the round-once policy. An earlier version always took off $50,000 and was false about the law for a group and for a short year.
- **Limits:** the law does not say how to round a short year's exemption; the rule rounds it to the cent. Losses carried forward and credits are not covered.

```lean
theorem corporateTax_correct (i a o d m : Int) :
    ∃ E, Nearest E ((5000000 - o) * (if d = 0 then 365 else d)) 365 ∧ Nearest (corporateTax.run [i, a, o, d, m]) (max 0 (i * a + m * 1000000 - E * 1000000) * 5500) 100000000000
```

### A group shares one exemption, a short year has part of it, and nonbusiness income is added

- **Law:** s. 220.14(2) and (4), s. 220.12.
- **Says:** two members of a controlled group with $50,000 of income each and half of the exemption owe $1,375.00 each, not zero. A tax year of 73 days has an exemption of $10,000, so $50,000 of income owes $2,200.00. A loss of $100,000 of which half belongs to Florida, with $120,000 of nonbusiness income allocated to Florida, leaves $20,000 after the exemption and owes $1,100.00.
- **Why:** one worked case for each input that the earlier version did not have. The first comes from the standing check of theorems against the law.

```lean
theorem corporateTax_cases : corporateTax.run [5000000, 1000000, 2500000, 0, 0] = 137500 ∧ corporateTax.run [5000000, 1000000, 0, 73, 0] = 220000 ∧
    corporateTax.run [-10000000, 500000, 0, 0, 12000000] = 110000
```

### A Florida-only corporation with the whole exemption and $50,000 or less owes nothing; above that, the tax starts from zero

- **Law:** s. 220.14(1).
- **Says:** with fraction 100%, the whole exemption, a full year and no nonbusiness income, tax is zero up to $50,000 (and for losses), and 5.5% of the excess beyond, to the nearest cent. There is no jump at $50,000.
- **Why:** an exemption (first $50,000 free) is often confused with a threshold (everything taxed once you pass it). This settles which one was coded.

```lean
theorem corporateTax_exemption (i : Int) :
    (i ≤ 5000000 → corporateTax.run [i, 1000000, 0, 0, 0] = 0) ∧
    (5000000 ≤ i → Nearest (corporateTax.run [i, 1000000, 0, 0, 0]) ((i - 5000000) * 5500) 100000)
```

Supporting lemmas: `factor_eval`, `factor_bounds`, `factor_whole`, `corporateTax_eval`.


## Florida documentary stamp and intangible taxes

Source: [`proofs/TaxKernel/Florida/Documents.lean`](TaxKernel/Florida/Documents.lean)

Law: s. 201.02(1)(a) (deeds), s. 201.08(1) (notes and mortgages), s. 199.133 (nonrecurring intangible tax on mortgages), s. 199.145(4) (refinancing). The Miami-Dade deed rate and surtax are in
`MiamiDade/Documents.lean`.

### A recorded mortgage: 35 cents per started $100 of debt that was not taxed before, without a maximum

- **Law:** s. 201.08(1)(b): the tax is due on the amount that "exceeds the aggregate amount upon which tax was previously paid"; (1)(a): "35 cents on each $100 or fraction thereof".
- **Says:** the tax is 35 cents times the number of started hundreds of the untaxed part, and zero if everything was taxed before. A mortgage of $100,000 that renews $60,000 of taxed debt owes $140.00, not $350.00.
- **Why:** a business that renews or increases a loan would otherwise pay twice on the old part.
- **Limits:** ordinary recorded loans under section 201.08. The caller supplies the prior stamped principal. The schedule does not settle special modifications, warehouse collateral, international financing, other-state credits or public and disaster loans.

```lean
theorem mortgage_correct (x t : Int) :
    (∃ k, Ceil k (max 0 (x - t)) 10000 ∧ mortgage.run [x, t] = k * 35) ∧ (x ≤ t → mortgage.run [x, t] = 0) ∧ mortgage.run [10000000, 6000000] = 14000
```

### Only the final intangible tax is rounded

- **Law:** s. 199.133(1)–(2) taxes at 2 mills in the “same ratio” as the Florida real property bears to all security, up to its value. Section 199.145(4) taxes the excess in a qualifying refinancing.
- **Says:** if new debt is at most all security, multiply it by the Florida value and divide by 500 times all security. Above that point divide the Florida value by 500. Round to the nearest cent, halves up.
- **Why:** the Department’s three examples all have simple fractions. A third of $100 million gives $66,666.67. At half of $4.99 the tax is still below a half cent.
- **Limits:** ordinary apportionment, without the optional first-collateral election. The value limit applies to the new part of the debt.

```lean
theorem intangible_correct (x t f o : Int) (hf : 0 < f) (ho : 0 ≤ o) (hm : f + o ≤ 2000000000000) :
    (if max 0 (x - t) ≤ f + o then Nearest (intangible.run [x, t, f, o]) (max 0 (x - t) * f) ((f + o) * 500)
      else Nearest (intangible.run [x, t, f, o]) f 500) ∧
    intangible.run [15125000, 0, 15000000, 0] = 30000 ∧ intangible.run [15125000, 0, 15125000, 15125000] = 15125 ∧ intangible.run [100000000, 0, 25000000, 75000000] = 50000 ∧
    intangible.run [10000000, 0, 8000000, 0] = 16000 ∧ intangible.run [10000000, 6000000, 20000000, 0] = 8000 ∧
    intangible.run [10000000000, 0, 100000000000, 200000000000] = 6666667 ∧ intangible.run [499, 0, 500, 500] = 0 ∧
    intangible.run [500, 0, 500, 500] = 1 ∧ intangible.run [1000000000000, 0, 1000000000000, 1000000000000] = 1000000000
```

### Unsecured notes: 35 cents per started $100, capped at $2,450

- **Law:** s. 201.08(1)(a).
- **Says:** the tax is the lesser of $2,450 and 35 cents times the number of started hundreds; the cap is first reached for a debt just over $699,900.
- **Why:** the cap exists only for unsecured notes. The rule for recorded mortgages is separate and has none, so the two cannot be confused by a flag.

```lean
theorem note_correct (x : Int) :
    (∃ k, Ceil k x 10000 ∧ note.run [x] = min (k * 35) 245000) ∧ note.run [x] ≤ 245000 ∧ (note.run [x] = 245000 ↔ 69990000 < x)
```

### A note never costs more than a mortgage for the same amount

- **Law:** s. 201.08(1)(a) and (b).
- **Says:** capped tax is at most uncapped tax, and equal up to $700,000.
- **Why:** relates the two rules, which share a rate but differ in the cap.

```lean
theorem note_le_mortgage (x : Int) (hx : 0 ≤ x) : note.run [x] ≤ mortgage.run [x, 0] ∧ (x ≤ 70000000 → note.run [x] = mortgage.run [x, 0])
```

### Each document tax uses the rate of its own law

- **Law:** ss. 201.02(1)(a) (70 cents per $100 on deeds), 201.08(1)(b) (35 cents per $100 on mortgages), 199.133(1) (2 mills on secured debt), quoted at the constants.
- **Says:** worked amounts, written from the words of the law and not from the constants: a $100,000.00 deed owes $700.00, and one cent more of price owes $700.70; a new $100,000.00 mortgage owes $350.00 stamp tax, and $200.00 intangible tax if it is secured only by Florida real property worth at least as much. If that property is worth $80,000, the intangible tax is $160.00.
- **Why:** deed and mortgage share a proof that holds for any rate per $100. It would accept a deed taxed at the mortgage rate, half of what is owed. The need was found by planting that fault (bench/mutation).
- **Limits:** the whole price is taxable consideration, and the debt was not taxed before.

```lean
theorem document_rates :
    deedOther.rule.run [10000000] = 70000 ∧ deedOther.rule.run [10000001] = 70070 ∧ mortgage.run [10000000, 0] = 35000 ∧
    intangible.run [10000000, 0, 10000000, 0] = 20000 ∧ intangible.run [10000000, 0, 8000000, 0] = 16000
```

### Official example: the note, the bond and the deeds of Form DR-228

- **Law:** worksheet of Form DR-228 (florida/pubs/dr228.txt): "A note of $252,150 is executed" with "2,522 (taxable $100 units) x $.35 = $882.70"; "A corporate bond in the amount of $100,000" with "1,000 (taxable $100 units) x $.35 = $350.00"; a deed to property in any other county than Miami-Dade "is delivered for consideration of $404,105" with "4,042 (taxable $100 units) x $.70 = $2,829.40"; a transfer for "$535,750" with "5,358 (taxable $100 units) x $.70 = $3,750.60".
- **Says:** the rules give $882.70, $350.00, $2,829.40 and $3,750.60.
- **Why:** all inputs and results are copied from the form. Three of the four amounts are not whole hundreds, so they test that a started $100 counts in full.
- **Limits:** the last amount is the form's example for the sale of an interest in a conduit entity, a company that received the real property without full payment. Such a sale is taxed at 70 cents also in Miami-Dade (s. 201.02(1)(b)2., Fla. Stat.). Our Miami-Dade deed rules are about deeds and do not cover it.

```lean
theorem documents_official :
    note.run [25215000] = 88270 ∧ note.run [10000000] = 35000 ∧ deedOther.rule.run [40410500] = 282940 ∧ deedOther.rule.run [53575000] = 375060
```

Supporting lemmas: `apportioned`, `intangible_eval`.


## Florida reemployment tax

Source: [`proofs/TaxKernel/Florida/Employment.lean`](TaxKernel/Florida/Employment.lean)

Law: s. 443.1217(2)(b)2. ($7,000 wage base), s. 443.131(2)(a) (2.7% initial rate), s. 443.131(1) (fractions of a cent), s. 443.131(3) (experience rates up to 5.4%).
Florida has no tax on wages paid by the employee and no personal income tax withholding.

### Reemployment tax: the assigned rate on the first $7,000 per employee

- **Law:** s. 443.1217(2)(b)2. ("in excess of the first $7,000"), s. 443.131(1) ("A fractional part of a cent less than one-half cent shall be disregarded ... at least one-half cent shall be increased to 1 cent").
- **Says:** the tax is the rate times the increase in "year-to-date pay below $7,000", rounded half up.
- **Why:** same shape as FUTA, with the statute itself supplying the rounding rule. The rate is an input because it is assigned to each employer.
- **Limits:** the state return is quarterly; computing per paycheck can differ from the quarterly return by rounding only, at most half a cent per paycheck.

```lean
theorem reemployment_correct (w y r : Int) (hw : 0 ≤ w) :
    Nearest (reemployment.run [w, y, r]) ((min (y + w) 700000 - min y 700000) * r) 100000
```

### The official yearly maximums per employee: $7 at the lowest rate, $189 for a new employer, $378 at the highest standard rate

- **Law:** Department of Revenue rate page for 2026: "$7 per employee" and "$378 per employee".
- **Says:** pay of $7,000 or more in one go produces exactly 700, 18,900 and 37,800 cents.
- **Why:** these are published by the state, so they check wage base, rate scale and units against an outside number.

```lean
theorem reemployment_official (w : Int) (h : 700000 ≤ w) :
    reemployment.run [w, 0, 100] = 700 ∧ reemploymentNew.run [w, 0] = 18900 ∧ reemployment.run [w, 0, 5400] = 37800
```

### Official example: $5,000 paid before the business changed hands leaves $2,000 to tax

- **Law:** Department of Revenue, Reemployment Tax Employer Handbook, RT-800002 (florida/pubs/rt800002.txt): "One of the employees has been paid $5,000 in the first quarter and will earn $5,000 in the second quarter", "the successor will only have to pay reemployment tax on $2,000 for the second quarter"; and for an employee who moved from New York and "earns $4,000 in the second quarter": "the tax payment to Florida would be based on wages of $2,000".
- **Says:** at every rate, the tax on $5,000 after $5,000, and the tax on $4,000 after $5,000, is the tax on $2,000 with nothing before.
- **Why:** the handbook prints the taxable wages and not the tax, so the statement compares two runs of the rule and holds for every assigned rate.
- **Limits:** that wages paid by the previous owner or reported to another state count as earlier wages is a matter for the caller; the input asks for wages of this employer and of the previous owner only.

```lean
theorem reemployment_handbook (r : Int) :
    reemployment.run [500000, 500000, r] = reemployment.run [200000, 0, r] ∧ reemployment.run [400000, 500000, r] = reemployment.run [200000, 0, r]
```


## Florida: paying late, paying early, property tax under state law, and yearly filing fees

Source: [`proofs/TaxKernel/Florida/Filing.lean`](TaxKernel/Florida/Filing.lean)

Law: s. 213.235 with Rule 12-3.0015 and TIPs 26ADM-02 and 26ADM-06 (interest), s. 213.24(3) (collection fee), ss. 220.24 to 220.34 and 220.801 (corporate estimates and late penalties), s. 443.141
(reemployment reports), s. 201.17 (stamp tax), s. 203.01(2) (gross receipts), s. 192.001(6), 193.072, 193.1554, 193.1555, 196.183, 197.162, 197.172 and 197.222 (property tax), art. VII s. 4 of the
Florida Constitution as amended in November 2026, and ss. 605.0213, 607.0122, 607.193, 617.0122, 620.1109 (annual reports). Millage rates are inputs; the Miami-Dade ones belong to `MiamiDade/`.

### Reemployment interest cannot exceed one percent for a calendar month

- **Law:** s. 443.141(1)(a), TIP 26ADM-06.
- **Says:** use the daily factor for the chosen period, capping the accumulated factor at 0.01 only for reemployment. Round to cents after applying the factor.
- **Why:** 31 days at the 2025 rate exceed the ceiling. In January 2026 the daily product is lower.
- **Limits:** treats each calendar month independently, including rounding.

```lean
theorem interest_by_tax (x d k t : Int) :
    interest.run [x,d,k,t] = halfUp.run [x * lateFactor d k t, 1000000000]
```

### The kernel derives every daily interest factor the Department publishes

- **Law:** Rule 12-3.0015(3): a year "based on 365 days, and 366 days in a leap year"; the daily rate "will be carried out to nine decimal places"; factors printed in TIP 26ADM-06.
- **Says:** rate ÷ days, rounded half up at the ninth decimal, reproduces all nine different factors printed for 7%, 8%, 9%, 11% and 12% in ordinary and leap years. Cutting off after nine decimals would not: 11% would give 0.000301369 instead of the published 0.000301370.
- **Why:** "carried out to nine decimal places" sounds like cutting off. The published tables settle that it means rounding, and deriving the factor means a new rate needs one number, not two.

```lean
theorem interestFactor_published :
    interestFactor.run [11000, 365] = 301370 ∧ interestFactor.run [12000, 365] = 328767 ∧ interestFactor.run [12000, 366] = 327869 ∧ interestFactor.run [11000, 366] = 300546 ∧
    interestFactor.run [9000, 365] = 246575 ∧ interestFactor.run [9000, 366] = 245902 ∧ interestFactor.run [8000, 365] = 219178 ∧ interestFactor.run [7000, 365] = 191781 ∧
    interestFactor.run [7000, 366] = 191257 ∧ (11000 * 1000000000 / (100000 * 365) : Int) = 301369
```

### Interest: tax × days × published factor, to the nearest cent per period

- **Law:** s. 213.235; TIP 26ADM-06: "Multiply the amount of tax due by the number of days late and then by the appropriate daily interest rate factor(s)".
- **Says:** the interest is the nearest cent to tax × days × 0.000328767 for 2025 and × 0.000301370 from January 2026 to June 2027; it is zero for zero days and never falls with more days.
- **Why:** correctness against the published factors, which are not constants of the rule but are computed inside it.
- **Limits:** the law does not state the rounding of each period's product; the Department's examples round it to the cent.

```lean
theorem interest_correct (x d e : Int) (hx : 0 ≤ x) (hd : d ≤ e) :
    Nearest (interest.run [x, d, 0, 0]) (x * d * 328767) 1000000000 ∧ (∀ k, k ≠ 0 → Nearest (interest.run [x, d, k, 0]) (x * d * 301370) 1000000000) ∧
    (∀ k, interest.run [x, 0, k, 0] = 0) ∧ (∀ k, interest.run [x, d, k, 0] ≤ interest.run [x, e, k, 0])
```

### All four official interest examples

- **Law:** TIP 26ADM-06, Examples 1 and 2; TIP 26ADM-02, Examples 1 and 2.
- **Says:** $2,000 for 21 days is $12.66; $4,000 for 11 days in 2025 and 97 days in 2026 is $14.47 + $116.93 = $131.40; $2,000 for 47 days is $28.33; $5,000 for 72 and 43 days is $118.36 + $64.79 = $183.15.
- **Why:** checks the day count, the factor, the change of rate at New Year and the per-period rounding against the state's own arithmetic.

```lean
theorem interest_official :
    interest.run [200000, 21, 2, 0] = 1266 ∧ interest.run [400000, 11, 0, 0] = 1447 ∧ interest.run [400000, 97, 1, 0] = 11693 ∧ interest.run [400000, 11, 0, 0] + interest.run [400000, 97, 1, 0] = 13140 ∧
    interest.run [200000, 47, 1, 0] = 2833 ∧ interest.run [500000, 72, 0, 0] = 11836 ∧ interest.run [500000, 43, 1, 0] = 6479 ∧ interest.run [500000, 72, 0, 0] + interest.run [500000, 43, 1, 0] = 18315
```

### Splitting a period at a date where the rate does not change moves the interest by at most a cent

- **Law:** Rule 12-3.0015(4): the rate can change on January 1 and July 1; it stayed at 11% on July 1, 2026 and will stay on January 1, 2027.
- **Says:** interest for d + e days differs from interest for d days plus interest for e days by no more than one cent.
- **Why:** software may or may not split at July 1, 2026, since both halves have the same rate. Either is within a cent, so a one-cent difference from a Department bill is not an error.

```lean
theorem interest_split (x d e k : Int) :
    interest.run [x, d, k, 0] + interest.run [x, e, k, 0] - 1 ≤ interest.run [x, d + e, k, 0] ∧ interest.run [x, d + e, k, 0] ≤ interest.run [x, d, k, 0] + interest.run [x, e, k, 0] + 1
```

### Reemployment tax: the 1% a month ceiling does not matter at 11%, but it did at 12% in every 31-day month

- **Law:** s. 443.141(1)(a): interest "calculated in accordance with s. 213.235, except that the rate of interest may not exceed 1 percent per month".
- **Says:** at the 2026 factor, a month of 28 to 31 days costs less than 1%. At the 2025 factor a 31-day month costs 1.0191777%, above the ceiling, while 30 days cost 0.986301%.
- **Why:** a finding. The Department prints one factor table and lists reemployment tax among the taxes it covers, without mentioning the ceiling. The reemployment branch now caps that factor.
- **Limits:** reads "per month" as each calendar month taken alone.

```lean
theorem reemployment_interest_ceiling :
    (∀ d : Int, d ≤ 31 → d * interestFactor.run [11000, 365] < nineDecimals.value / 100) ∧
    nineDecimals.value / 100 < 31 * interestFactor.run [12000, 365] ∧ 31 * interestFactor.run [12000, 365] = 10191777 ∧ 30 * interestFactor.run [12000, 365] = 9863010
```

### The collection fee is $10 up to a debt of $100.04 and 10% above

- **Law:** s. 213.24(3)(c): "10 percent ... or $10 for each collection event, whichever is greater".
- **Says:** the fee equals $10.00 exactly when the unpaid amount is $100.04 or less.
- **Why:** the fee is charged on penalty and interest too, so it compounds the cost of ignoring a bill. A $5 balance costs $10 more.

```lean
theorem collectionFee_edge (x : Int) : (∃ t, Nearest t (x * 10000) 100000 ∧ collectionFee.rule.run [x] = max 1000 t) ∧ (collectionFee.rule.run [x] = 1000 ↔ x ≤ 10004)
```

### Four, three, two or one instalment, equal to within a cent, that add up to the estimate

- **Law:** s. 220.33(1) to (4): "four equal installments", "three equal installments", "two equal installments", "paid in full"; s. 220.241(1): the filing date depends on when the requirement "is first met": after the 3rd and before the 6th month, after the 5th and before the 9th, after the 8th and before the 12th; s. 220.24(1): only if "more than $2,500".
- **Says:** above $2,500 the instalments that exist sum to the estimate exactly, each is within one cent of its equal share, and an instalment beyond the last is zero. At $2,500.00 or below, all are zero.
- **Why:** a company whose profit comes late in the year pays larger instalments, not more of them; four quarters would leave it short on the first date. Rounding each share by itself can also miss the total by a cent or two.
- **Limits:** the law gives no date if the requirement is first met in the 12th month.

```lean
theorem installment_sum (x k : Int) :
    (250000 < x → installment.run [x, 1, k] + installment.run [x, 2, k] + installment.run [x, 3, k] + installment.run [x, 4, k] = x ∧
      (∀ n ∈ [(1 : Int), 2, 3, 4], (n ≤ partsFrom k → x - partsFrom k ≤ partsFrom k * installment.run [x, n, k] ∧ partsFrom k * installment.run [x, n, k] ≤ x + partsFrom k) ∧
        (partsFrom k < n → installment.run [x, n, k] = 0))) ∧ (x ≤ 250000 → ∀ n, installment.run [x, n, k] = 0)
```

### An estimate of $3,600 is $900, $1,200, $1,800 or $3,600 a time

- **Law:** ss. 220.241(1), 220.33(1) to (4).
- **Says:** the first instalment for each of the four starting periods, and no third instalment for a company that starts in month 6 to 8.
- **Why:** figures that can be checked in the head. With a calendar year, a company that first expects the tax in August pays $1,800 before October 1 and $1,800 before January 1.

```lean
theorem installment_starts : ([0, 1, 2, 3].map fun k => installment.run [360000, 1, k]) = [90000, 120000, 180000, 360000] ∧ installment.run [360000, 2, 2] = 180000 ∧ installment.run [360000, 3, 2] = 0 ∧
    installment.run [360000, 2, 3] = 0
```

### Paying an equal part of 90% of the final tax by each date is always enough

- **Law:** s. 220.34(2)(b)1.: "the amount of the installment which would be required to be paid if the estimated tax were equal to 90 percent of the tax shown on the return ... or, if no return were filed, 90 percent of the tax for such year"; s. 220.33(1) to (4): four, three, two or one instalment.
- **Says:** the shortfall is zero exactly when the payment reaches the nearest cent to 90% of the tax divided by the number of instalments, and otherwise payment plus shortfall equals that amount. On $10,000 of tax an instalment must reach $2,250, $3,000, $4,500 or $9,000 for a company that first expects the tax in month 1 to 3, 4 or 5, 6 to 8, or later.
- **Why:** the safe share is 90%, not 100%, so a business that estimates 10% too low owes nothing extra. An earlier version always divided by four and found no shortfall where a company that started late had paid too little.
- **Limits:** the other escape, paying what last year's income would give at this year's rates, is a condition of the penalty and interest rules.

```lean
theorem underpayment_correct (x p k : Int) : (∃ q, Nearest q (x * 90000) (partsFrom k * 100000) ∧ underpayment.run [x, p, k] = max 0 (q - p) ∧ (underpayment.run [x, p, k] = 0 ↔ q ≤ p)) ∧
    ([0, 1, 2, 3].map fun k => underpayment.run [1000000, 0, k]) = [225000, 300000, 450000, 900000]
```

### Underpaid estimates draw a fixed penalty and floating interest

- **Law:** Rule 12C-1.034(9)(i) directs interest to s. 220.807 and the 12% penalty to s. 220.34(2)(a). Rule 12C-1.343(5) specifies nine decimals for the daily interest rate. See Form F-2220 lines 12–13.
- **Says:** the penalty is 12% a year. Interest uses 0.000328767 a day in 2025 and 0.000301370 from January 2026 through June 2027. Round each charge to cents.
- **Why:** on $10,000 for 100 days in 2026 the penalty is $328.77 and interest $301.37. The two charges differ even though s. 220.34(2)(a) names 12% for both.
- **Limits:** one rate period per calculation. All listed years have 365 days.

```lean
theorem estimate_charges (x d k : Int) :
    Nearest (estimatePenalty.run [x, d]) (x * d * 12000) (100000 * 365) ∧
    Nearest (estimateInterest.run [x, d, k]) (x * d * (if k = 0 then 328767 else 301370)) 1000000000 ∧
    estimatePenalty.run [1000000, 100] = 32877 ∧ estimateInterest.run [1000000, 100, 1] = 30137 ∧
    estimateInterest.run [1000000000000, 100, 1] = 30137000000
```

### A late corporate return with $1 of tax due is penalised less than one with none

- **Law:** s. 220.801(1) (percentage of the tax), (2) ("notwithstanding that no tax is shown to be due", $50 a month up to $300), (3) (never both).
- **Says:** with no tax due the penalty is $50 per started month, $300 from the sixth. With tax due it is the capped percentage. Six months late, no tax costs $300.00 and $1.00 of tax costs 50 cents; the percentage reaches $300 only when the tax is $599.99 or more.
- **Why:** a counterexample to "owing more never costs less". An S corporation or a loss-making company that files late pays more than one owing a few hundred dollars. The rule follows the text.
- **Limits:** subsection (2) applies only to a corporation that also has to file a federal return.

```lean
theorem corpLate_not_monotone (x n : Int) (hx : 0 < x) (hn : 0 ≤ n) :
    corpLate.run [0, n] = min (n * 5000) 30000 ∧ Nearest (corpLate.run [x, n]) (x * min (n * 10000) 50000) 100000 ∧ corpLate.run [0, 6] = 30000 ∧ corpLate.run [100, 6] = 50 ∧
    (6 ≤ n → (corpLate.run [0, n] ≤ corpLate.run [x, n] ↔ 59999 ≤ x))
```

### A late reemployment report costs $25 for every started 30 days, with no maximum

- **Law:** s. 443.141(1)(b)1.: "$25 for each 30 days or fraction thereof".
- **Says:** the penalty is $25 times days ÷ 30 rounded up: nothing when on time, $25 for 1 to 30 days, $50 from day 31, and $325 for a full year.
- **Why:** the penalty is owed even when no wages were paid, and unlike the other Florida late penalties it has no ceiling. Four forgotten quarterly reports, one year late each, cost $1,300.

```lean
theorem rtLate_correct (d : Int) : (∃ k, Ceil k d 30 ∧ rtLate.run [d] = 2500 * k) ∧ (rtLate.run [d] = 2500 ↔ 1 ≤ d ∧ d ≤ 30) ∧ rtLate.run [0] = 0 ∧ rtLate.run [31] = 5000 ∧ rtLate.run [365] = 32500
```

### Leased workers bear the ordinary tax, and the client method is cheaper exactly when the client's rate is lower

- **Law:** s. 443.1216(1)(a)2.: "one-time election to report and pay contributions under the tax identification number and contribution rate for each client".
- **Says:** each method gives the ordinary reemployment tax at the rate it selects; a client without history pays the new employer's 2.7%; and if the client's rate is not above the leasing company's, the client method never costs more.
- **Why:** the election "is binding on all current and future clients", so its cost should be known before it is made.
- **Limits:** does not treat a worker who moves between methods or companies in mid-year. What happens to the $7,000 wage base then is an open question in the research notes.

```lean
theorem leased_correct (w y a b : Int) (hw : 0 ≤ w) (hab : b ≤ a) :
    leased.run [w, y, a, b, 0] = reemployment.run [w, y, a] ∧ leased.run [w, y, a, b, 1] = reemployment.run [w, y, b] ∧ leased.run [w, y, a, leasingInitial.value, 1] = reemploymentNew.run [w, y] ∧
    leased.run [w, y, a, b, 1] ≤ leased.run [w, y, a, b, 0]
```

### Late by days, with a ceiling and a floor

- **Law:** s. 201.17(2)(b) and s. 203.01(2)(a): 10 percent, an additional 10 percent "for each additional 30 days, or fraction thereof", at most 50 percent, at least $10 for a late return.
- **Says:** for any member with positive period: on time, nothing. Late, the larger of the minimum and the nearest cent to tax × min(k × rate, ceiling), where k is days ÷ period rounded up. More days never cost less.
- **Why:** three limits interact (started periods, ceiling, minimum); one proof fixes their order for both taxes.

```lean
theorem LateLeast.correct (f : LateLeast) (hp : 0 < f.periodDays.value) (hr : 0 ≤ f.rate.value) (x d e : Int) (hx : 0 ≤ x) (hd : 0 < d) (hde : d ≤ e) :
    f.rule.run [x, 0] = 0 ∧ (∃ k t, Ceil k d f.periodDays.value ∧ Nearest t (x * min (k * f.rate.value) f.ceiling.value) 100000 ∧ f.rule.run [x, d] = max f.least.value t) ∧
    f.rule.run [x, d] ≤ f.rule.run [x, e]
```

### Only a late required return turns on the $10 stamp penalty minimum

- **Law:** s. 201.17(2)(b), "for failure to timely file a tax return required".
- **Says:** for a positive delay the percentage is 10% per started 30 days up to 50%. A shortfall found at recording or audit alone has no $10 floor.
- **Why:** on $5 unpaid for ten days the filing failure changes 50 cents to $10.
- **Covers:** FloridaStampTaxLatePenalty

```lean
theorem stampPenalty_correct (x d f : Int) :
    stampPenalty.run [x, d, f] = if d ≤ 0 then 0 else
      max (if f = 1 then 1000 else 0) (halfUp.run [x * min (ceilDiv.run [d, 30] * 10000) 50000, 100000])
```

### For tax under $20 the $10 minimum and the 50% maximum cannot both hold

- **Law:** s. 203.01(2)(a): "such penalty may not be less than $10 or exceed a total of 50 percent in the aggregate of any unpaid tax"; s. 201.17(2)(b) has the same two limits for a late required return.
- **Says:** the penalty is above half of the tax exactly when the tax is below $19.99. On $5 of late tax the rule charges $10.00, although 50% is $2.50. From $19.99 up both limits are met.
- **Why:** a finding: the statute contradicts itself for very small amounts. The rule lets the minimum win, because s. 201.17 says "In no event" about it.
- **Limits:** "above half" is measured against 50% rounded to the nearest cent.

```lean
theorem lateLeast_conflict (x d : Int) (hx : 0 ≤ x) (hd : 0 < d) :
    (x < 19999 / 10 → (x * 50000 + 50000) / 100000 < grossLate.rule.run [x, d]) ∧ (1999 ≤ x → grossLate.rule.run [x, d] ≤ (x * 50000 + 50000) / 100000) ∧
    grossLate.rule.run [500, 10] = 1000 ∧ stampPenalty.run [x, d, 1] = grossLate.rule.run [x, d]
```

### One levy: value times millage per $1,000, to the nearest cent

- **Law:** s. 192.001(6): "the millage is converted to a decimal number representing one one-thousandth of a dollar and then multiplied by the taxable value".
- **Says:** the tax is the nearest cent to value × mills ÷ 1,000, and grows with the value. One mill on $1,000.00 is $1.00; 4.5740 mills on $250,000 is $1,143.50.
- **Why:** a millage has four decimals, and one misplaced decimal is a factor of ten on the largest local tax a business pays.
- **Limits:** no statute or rule says how to round. The kernel rounds each authority's line to the nearest cent, as a tax bill lists them.

```lean
theorem levy_correct (x y m : Int) (hm : 0 ≤ m) (h : x ≤ y) :
    Nearest (levy.run [x, m]) (x * m) (1000 * 10000) ∧ levy.run [x, m] ≤ levy.run [y, m] ∧ levy.run [100000, 10000] = 100 ∧ levy.run [25000000, 45740] = 114350
```

### Rounding every authority's line, instead of the total, moves the bill by at most a cent per extra line

- **Law:** none on rounding; s. 192.001(6) defines only the product.
- **Says:** for two authorities on the same value, the sum of the two rounded levies differs from the levy at the combined millage by at most one cent. It can differ: $150 at 0.5 and 0.5 mills gives 8 + 8 = 16 cents, but 1 mill gives 15.
- **Why:** bounds the only open question about the arithmetic of the bill. With ten authorities the two methods can be apart by a few cents, not more.

```lean
theorem levy_split (x a b : Int) :
    levy.run [x, a] + levy.run [x, b] - 1 ≤ levy.run [x, a + b] ∧ levy.run [x, a + b] ≤ levy.run [x, a] + levy.run [x, b] + 1 ∧
    levy.run [15000, 5000] + levy.run [15000, 5000] = 16 ∧ levy.run [15000, 10000] = 15
```

### Business property: assessed value never exceeds market value, nor last year's plus 10% (5% from 2027)

- **Law:** s. 193.1555(3) ("may not exceed 10 percent of the assessed value of the property for the prior year"), (4) (never above just value), (5) ("shall be assessed at just value" in the year after "a qualifying improvement or change of ownership or control"), (6)(a) ("changes, additions, or improvements ... shall be assessed at just value"); HJR 1-F: "Beginning January 1, 2027, five percent (5%)".
- **Says:** for a prior value in whole dollars and no change of ownership, the assessed value is exactly the smaller of market value and 110% (2026) or 105% (2027) of the prior value plus the value of additions. The 2027 result is never above the 2026 one. After a change of ownership or control it is the market value.
- **Why:** the voters halved the cap in November 2026, but the 2026 bills now being paid still use 10%, and the statute book still says 10%. The roll year must be an input.
- **Limits:** school levies use market value. A Department bulletin treats the amendment as adopted; certified vote totals were not archived.

```lean
theorem nonHomestead_correct (j d k a r : Int) (hd : 0 ≤ d) :
    10 * nonHomestead.run [j, 100 * d, 0, a, 0] = min (10 * j) (11 * (100 * d) + 10 * a) ∧ 20 * nonHomestead.run [j, 100 * d, 1, a, 0] = min (20 * j) (21 * (100 * d) + 20 * a) ∧
    nonHomestead.run [j, 100 * d, k, a, r] ≤ j ∧ nonHomestead.run [j, 100 * d, 1, a, r] ≤ nonHomestead.run [j, 100 * d, 0, a, r] ∧ nonHomestead.run [j, 100 * d, k, a, 1] = j
```

### The assessed value can rise in a year when the market value falls

- **Law:** s. 193.1555(3) and (4), Fla. Stat.: the assessed value may rise by up to 10 percent a year and may not exceed just value; HJR 1-F (2026), art. VII, s. 4(g)(1) and (h)(1), Fla. Const.: "Beginning January 1, 2027, five percent (5%)."
- **Says:** for all levies except school levies, a building assessed at $500,000 last year whose market value drops from $1,000,000 to $900,000 is assessed at $550,000 in 2026. On the 2027 roll, with the 5% limit of the amendment, it would be $525,000.
- **Why:** a counterexample to "my value went down, so my tax goes down". The cap defers increases; it does not cancel them. Owners who budget from market trends are caught by this.
- **Limits:** the limit does not protect against school levies. For them the building is assessed at its market value, $900,000.

```lean
theorem nonHomestead_recapture : nonHomestead.run [90000000, 50000000, 0, 0, 0] = 55000000 ∧ nonHomestead.run [90000000, 50000000, 1, 0, 0] = 52500000
```

### A sale lifts the cap, and an extension comes on top of it

- **Law:** s. 193.1555(5) and (6)(a).
- **Says:** a building assessed at $500,000 with a market value of $900,000 is assessed at $900,000 after a sale. If it was not sold and got an extension worth $80,000, it is assessed at $630,000 on the 2026 roll and at $605,000 on the 2027 roll.
- **Why:** a buyer who budgets with the seller's tax bill is surprised in the next year. Both facts were only sentences in the description of the rule before.

```lean
theorem nonHomestead_reset : nonHomestead.run [90000000, 50000000, 0, 0, 1] = 90000000 ∧ nonHomestead.run [90000000, 50000000, 0, 8000000, 0] = 63000000 ∧
    nonHomestead.run [90000000, 50000000, 1, 8000000, 0] = 60500000
```

### Equipment worth $25,000 or less bears no tax, and the exemption counts once per site

- **Law:** s. 196.183(1): "Each tangible personal property tax return is eligible for an exemption ... of up to $25,000"; "A single return must be filed for each site"; (5): the exemption "does not apply in any year a taxpayer fails to timely file a return that is not waived".
- **Says:** with a return on time or waived, the tax is zero up to $25,000.00 and otherwise is the levy on the excess only. Without it, the tax is the levy on the whole value: at 10 mills, equipment worth $50,000 owes $500.00 instead of $250.00. Two sites filed separately never have a larger taxable value than one return for both, and at most $25,000 less.
- **Why:** a business with several shops loses up to $25,000 of exemption per shop if it files one return for all of them. The theorem prices the mistake.
- **Limits:** vending machines, leased equipment and similar items spread over many places share one exemption. The rule assumes that the return claimed it.

```lean
theorem tpp_exemption (a b m : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    (a ≤ 2500000 → tppTax.run [a, m, 1] = 0) ∧ (2500000 ≤ a → tppTax.run [a, m, 1] = levy.run [a - 2500000, m]) ∧ tppTax.run [a, m, 0] = levy.run [a, m] ∧
    tppTax.run [5000000, 100000, 0] = 50000 ∧ tppTax.run [5000000, 100000, 1] = 25000 ∧
    Composite.tangibleTaxable.run [a] + Composite.tangibleTaxable.run [b] ≤ Composite.tangibleTaxable.run [a + b] ∧ Composite.tangibleTaxable.run [a + b] ≤ Composite.tangibleTaxable.run [a] + Composite.tangibleTaxable.run [b] + 2500000
```

### Filing an equipment return late is never worse than not filing, and equals it from the fifth month

- **Law:** s. 193.072(1)(a) (25 percent, no return) and (b) (5 percent a month, "not to exceed 25 percent").
- **Says:** for every number of months the late penalty is at most the no-return penalty, and from month five on they are the same amount to the cent.
- **Why:** answers the practical question whether a forgotten return is still worth filing. For the first four months it saves money; afterwards it costs nothing extra.

```lean
theorem tppLate_vs_none (x n : Int) (hx : 0 ≤ x) : tppLate.rule.run [x, n] ≤ tppNoReturn.rule.run [x] ∧ (5 ≤ n → tppLate.rule.run [x, n] = tppNoReturn.rule.run [x])
```

### The discount calendar matches both official examples

- **Law:** Rule 12D-13.002(4)(c)1.b.: notices sent November 6 give "a four-percent discount through December 5", then three percent "(December 6 through 31)"; 2.b.: notices sent January 6 give four percent until February 4, then "the one-percent discount" for the rest of February.
- **Says:** with the notice on day 6 the rate is 4% through day 35 and 3% on days 36 to 61; with the notice on day 67 it is 4% through day 96 and 1% on days 97 to 120, never 3% or 2%.
- **Why:** "within 30 days after the sending" could mean 30 or 31 days. The examples count the day of sending as the first of the thirty, and the rule follows them.

```lean
theorem discount_official :
    (∀ p : Int, p ≤ 35 → discountRate.run [6, p, 0] = 4000) ∧ (∀ p : Int, 36 ≤ p → p ≤ 61 → discountRate.run [6, p, 0] = 3000) ∧
    (∀ p : Int, p ≤ 96 → discountRate.run [67, p, 0] = 4000) ∧ (∀ p : Int, 97 ≤ p → p ≤ 120 → discountRate.run [67, p, 0] = 1000)
```

### A discount period that ends on a weekend runs to the next working day

- **Law:** s. 197.162(4): "If the discount period ends on a Saturday, Sunday, or legal holiday, the discount period, including the zero percent period, extends to the next working day, if payment is delivered to the designated collection office of the tax collector."
- **Says:** paying c days after a period that ended on a closed day gives the rate of that last day. January 31, 2027 is a Sunday: on a bill of $1,000.00 the owner who pays at the office on Monday, February 1 (day 93) pays $980.00. By mail on that day it is $990.00.
- **Why:** the earlier version took the discount away a day too early. One day is worth 1% of the bill.
- **Limits:** whether the last day was a legal holiday, and which day was the next working day, is for the user to say.

```lean
theorem discount_weekend (x n p c : Int) : discountRate.run [n, p, c] = discountRate.run [n, p - c, 0] ∧ discounted.run [x, n, p, c] = discounted.run [x, n, p - c, 0] ∧
    discountRate.run [1, 93, 1] = 2000 ∧ discounted.run [100000, 1, 93, 1] = 98000 ∧ discounted.run [100000, 1, 93, 0] = 99000
```

### Waiting never lowers a property tax bill, and a late notice never costs the taxpayer discount

- **Law:** s. 197.162(1).
- **Says:** the amount to pay is the tax less the nearest cent to rate × tax; it never falls as the payment day moves later, and never rises when the notice was sent later. With notices sent by November 1 the rates at the ends of the five months are 4, 3, 2, 1 and 0 percent.
- **Why:** lets a cash-flow plan treat the discount as a simple step function: each month of delay from November to March costs 1% of the bill.

```lean
theorem discounted_correct (x n m p q c : Int) (hx : 0 ≤ x) (hn : n ≤ m) (hp : p ≤ q) :
    Nearest (x - discounted.run [x, n, p, c]) (x * discountRate.run [n, p, c]) 100000 ∧ discounted.run [x, n, p, c] ≤ discounted.run [x, n, q, c] ∧ discounted.run [x, m, p, c] ≤ discounted.run [x, n, p, c] ∧
    [30, 61, 92, 120, 151].map (fun d => discountRate.run [1, d, 0]) = [4000, 3000, 2000, 1000, 0]
```

### A missed instalment is added to the next one at its full amount

- **Law:** s. 197.222(2): "an amount equal to the current installment amount plus any installment amount due but unpaid. Delinquent payments shall be computed without allowance for any discount."
- **Says:** for every payment, what is due is the ordinary instalment plus the arrears, unchanged. If last year's and this year's tax are $4,000 and the September payment was missed, December costs $970.00 + $1,000.00 = $1,970.00.
- **Why:** the discount of the missed payment is lost, but no interest is added before April 1.

```lean
theorem plan_arrears (p a n r : Int) : plan.run [p, a, n, r] = plan.run [p, a, n, 0] + r ∧ plan.run [400000, 400000, 3, 100000] = 197000
```

### The four instalments of the plan add up to 98.5% of this year's tax less 1.875% of last year's

- **Law:** s. 197.222(1)(a)-(d): quarters of the prior year's tax, "one-half of any adjustment" in the third and fourth payments, discounts of 6, 4.5, 3 and no percent.
- **Says:** if this year's tax is at least half of last year's, each payment is its statutory formula to the nearest cent and the total is within two cents of 0.985 × this year's tax - 0.01875 × last year's tax. If the tax did not change, that is 96.625%, a saving of 3.375%.
- **Why:** the statute gives four formulas and no total. The total is what a business compares with paying once.
- **Limits:** if this year's tax is below half of last year's, the last two formulas turn negative; the rule returns zero and a refund is due, which is not modelled.

```lean
theorem plan_total (p a : Int) (h : p ≤ 2 * a) :
    Nearest (plan.run [p, a, 1, 0]) (p * 94000) 400000 ∧ Nearest (plan.run [p, a, 2, 0]) (p * 95500) 400000 ∧ Nearest (plan.run [p, a, 3, 0]) ((p + 2 * (a - p)) * 97000) 400000 ∧
    Nearest (plan.run [p, a, 4, 0]) (p + 2 * (a - p)) 4 ∧
    394000 * a - 7500 * p - 800000 ≤ 400000 * planTotal p a ∧ 400000 * planTotal p a ≤ 394000 * a - 7500 * p + 800000
```

### The instalment plan costs more than one payment in November, unless the tax falls by more than a quarter

- **Law:** s. 197.222(1) against s. 197.162(1) (4 percent in November).
- **Says:** if this year's tax is at least 75% of last year's, the four instalments together are never less than the single November payment, except for up to two cents of rounding. For an unchanged tax of $4,000 the plan costs $3,865.00 and November costs $3,840.00. If the tax falls to $2,000, the plan costs $1,895.00 against $1,920.00.
- **Why:** a finding. The plan advertises discounts of up to 6%, but half of the money is paid with 3% or nothing off, so it averages 3.375% against 4%, although two of the four payments are due before November. It helps cash flow only through the December and March payments.
- **Limits:** compares amounts, not the time value of money. A taxpayer in the plan cannot use the November discount.

```lean
theorem plan_vs_november (p a : Int) (h0 : 0 ≤ a) (h : 3 * p ≤ 4 * a) :
    discounted.run [a, 1, 30, 0] ≤ planTotal p a + 2 ∧ planTotal 400000 400000 = 386500 ∧ discounted.run [400000, 1, 30, 0] = 384000 ∧
    planTotal 400000 200000 = 189500 ∧ discounted.run [200000, 1, 30, 0] = 192000
```

### Interest starts with delinquency. The first month costs 3% on real property and 1.5% on equipment

- **Law:** ss. 197.162(4), 197.333 and Rule 12D-13.002 govern timely payment. Section 197.172(1), (3) and (4) charges 18 percent a year from delinquency, calculated "from the first day of each month", with a 3 percent minimum for real property before sale.
- **Says:** zero months gives zero interest. For each positive count the personal property charge is 1.5% times months times unpaid tax, rounded once to cents. Real property costs 3% for one or two months and matches personal property thereafter.
- **Why:** delivery to the designated office on Monday, April 2, 2029 still counts as timely after Saturday, March 31. The calendar month alone cannot decide the charge.
- **Limits:** the caller counts the months and checks payment dates. The actual certificate sale ends this calculation even if the sale deadline moved under s. 197.402(3). Advertising costs and fees are separate.

```lean
theorem delinquency_correct (x n k : Int) (hx : 0 ≤ x) (hn : 1 ≤ n) :
    Nearest (delinquency.run [x, n, 1]) (x * n * 1500) 100000 ∧ (2 ≤ n → delinquency.run [x, n, 0] = delinquency.run [x, n, 1]) ∧ Nearest (delinquency.run [x, 1, 0]) (x * 3000) 100000 ∧
    delinquency.run [x, 1, 0] = delinquency.run [x, 2, 0] ∧ delinquency.run [x, 0, k] = 0
```

### Annual report fees: seven totals on the state's price list equal the sums of the statutory parts

- **Law:** s. 605.0213(5) $50, s. 607.0122(17) $61.25, s. 620.1109(7) $411.25, s. 617.0122(17) $61.25, s. 607.193(1) $88.75, s. 607.193(2)(b) $400; the Division of Corporations fee schedule.
- **Says:** on time $138.75 (LLC), $150.00 (corporation), $500.00 (limited partnership), $61.25 (nonprofit); received after May 1, and not by a check with a postmark of May 1 or earlier, $538.75, $550.00 and $900.00, and still $61.25 for a nonprofit.
- **Why:** the late charge is about three times the fee and falls on every LLC that forgets, with or without income. The parts come from four chapters; the printed totals confirm that they were combined correctly.
- **Limits:** reinstatement is excluded by a condition of the rule; its fees are not covered.

```lean
theorem annualReport_printed :
    [0, 1, 2, 3].map (fun k => annualReport.run [k, 0]) = [printedLlc.value, printedCorp.value, printedLp.value, printedNonprofit.value] ∧
    [0, 1, 2, 3].map (fun k => annualReport.run [k, 1]) = [printedLlcLate.value, printedCorpLate.value, printedLpLate.value, printedNonprofit.value]
```

### A check posted by May 1 is on time, even if it arrives later

- **Law:** ss. 605.0118(3) and 607.05032(3): "the check shall be deemed to have been received by the department as of the postmark date appearing on the envelope or package transmitting the check".
- **Says:** for each kind of business the fee with such a check equals the fee by May 1: $138.75 for a limited liability company, not $538.75.
- **Why:** the earlier version looked only at the day of arrival, which costs $400.
- **Limits:** the envelope must arrive; the rule is only for checks.

```lean
theorem annualReport_postmark : (∀ k : Int, annualReport.run [k, 2] = annualReport.run [k, 0]) ∧ annualReport.run [0, 2] = 13875
```

### Official stamp, intangible, sales, surtax, apportionment and reemployment examples

- **Law:** Department of Revenue pages on documentary stamp tax and nonrecurring intangible tax; GT-300015, Tax Calculation; Form DR-15N, line 15(a); Rule 12A-15.004(2)(c); Rule 12C-1.015(4), Corporation W; Form RT-89.
- **Says:** deeds of $180,000, $40,675, $5,000 and $2,500,000 outside Miami-Dade bear $1,260.00, $284.90, $35.00 and $17,500.00. Mortgages: $151,250 bears $302.50; with Florida property worth only $150,000, $300.00; with half of the value in Florida, $151.25. Sales tax on $50.45 at 6% is $3.03. Of a $7,000 item $2,000 escapes the surtax, and of a $12,000 vehicle $7,000. Corporation W's fraction is 0.462500. Two employees paid $3,000 four times, or $9,000, $9,000 and $6,000, have taxable wages of $3,000, $3,000, $1,000 and 0, or $7,000, 0 and 0.
- **Why:** checks rules proved in other files against numbers computed by the state. The proofs show that code and formula agree; examples like these are evidence that the formula is the law's.

```lean
theorem florida_official_examples :
    [18000000, 4067500, 500000, 250000000].map (fun x => deedOther.rule.run [x]) = [126000, 28490, 3500, 1750000] ∧
    intangible.run [15125000, 0, 15125000, 0] = 30250 ∧ intangible.run [15125000, 0, 15000000, 0] = 30000 ∧ intangible.run [15125000, 0, 15125000, 15125000] = 15125 ∧
    salesTaxState.run [5045] = 303 ∧ 700000 - min 700000 surtaxItemLimit.value = 200000 ∧ 1200000 - min 1200000 surtaxItemLimit.value = 700000 ∧
    apportionment.run [500000000, 800000000, 0, 27500000, 7500000, 12500000, 0, 0, 0] = 462500 ∧
    [0, 300000, 600000, 900000].map (fun y => reemployment.run [300000, y, 2700]) = [300000, 300000, 100000, 0].map (fun w => halfUp.run [w * 2700, 100000]) ∧
    [reemployment.run [900000, 0, 2700], reemployment.run [900000, 900000, 2700], reemployment.run [600000, 1800000, 2700]] = [halfUp.run [700000 * 2700, 100000], 0, 0]
```

### Each Florida late penalty uses the percentage, ceiling and minimum of its own law

- **Law:** ss. 213.24(3)(c), 220.801(1), 201.17(2)(b), 203.01(2)(a), 193.072(1)(a) to (c), quoted at the constants.
- **Says:** worked amounts on $1,000.00, written from the words of the law and not from the constants. Collection fee: $100. Corporate return with tax due: $100 one month late, $500 at seven months. Stamp tax and gross receipts tax: $100 up to 30 days late, $200 on day 31, $500 at 200 days; on $1.00 of tax, $10 with a late return and 10 cents for late payment alone. Equipment tax: $250 with no return, $50 one month late, $250 at seven months, $150 for property left off the return.
- **Why:** these rules share proofs that hold for any percentage. They would accept 25% for property left off, where the law says 15%. The need was found by planting such faults (bench/mutation).

```lean
theorem filing_rates :
    collectionFee.rule.run [100000] = 10000 ∧ ([1, 7].map fun m => corpLateTax.rule.run [100000, m]) = [10000, 50000] ∧
    ([1, 30, 31, 200].map fun d => stampPenalty.run [100000, d, 1]) = [10000, 10000, 20000, 50000] ∧ stampPenalty.run [100, 1, 1] = 1000 ∧ stampPenalty.run [100, 1, 0] = 10 ∧
    ([1, 30, 31, 200].map fun d => grossLate.rule.run [100000, d]) = [10000, 10000, 20000, 50000] ∧ grossLate.rule.run [100, 1] = 1000 ∧
    tppNoReturn.rule.run [100000] = 25000 ∧ ([1, 7].map fun m => tppLate.rule.run [100000, m]) = [5000, 25000] ∧ tppOmitted.rule.run [100000] = 15000
```

Supporting lemmas: `interest_reemployment_boundary`, `interest_eval`, `estimated_interest_eval`, `nonHomestead_eval`, `discountRate_eval`, `plan_now`, `planTotal_eval`, `delinquency_extension`.


## Florida taxes that only one industry pays

Source: [`proofs/TaxKernel/Florida/Industry.lean`](TaxKernel/Florida/Industry.lean)

Law: ch. 206 part IV and s. 376.75 (pollutants), ch. 211 (oil, gas, sulfur, solid minerals), ss. 373.41492 and 373.4592 (Lake Belt mining, Everglades farm land), s. 601.15 (citrus),
ss. 624.509, 624.515, 175.101 and 185.08 (insurers), ss. 440.49 and 440.51 (workers' compensation funds), ch. 210 (cigarettes and tobacco), ss. 563.05, 564.06, 565.12 and 561.50 (beer, wine,
liquor), ss. 551.106 and 849.086 (slot machines and cardrooms), ss. 212.06, 212.0597, 212.0601 and 681.117 (asphalt, shared aircraft, vehicle dealers), s. 202.28 (communications dealers),
s. 376.303 (storage tanks) and s. 166.271, Florida Statutes (city parking surcharge).

What an agency or a court has to decide first is an input: the balance of a trust fund, which credit was approved, how a product is classified. The tobacco and alcohol taxes here are owed on top of
the federal ones in `Federal/Alcohol.lean`. Where the law does not say how to round, the exact amount is rounded once, to the nearest cent, halves up.

### Pollutants: the parts add up to 87 cents a barrel of petroleum and $5.059 a gallon of dry-cleaning fluid

- **Law:** s. 206.9935(1)(b), (2)(b)2., (3)(b)1.c.; s. 206.9941(1), (5): solvents, motor oil and lubricants "are exempt from the taxes imposed by s. 206.9935(1) and (3)"; s. 376.75(1); Form DR-904, Schedules A to E.
- **Says:** the rates of the seven product lines are 87, 7 and 4 cents a barrel and 5.9 cents, 2.5 cents and $5.059 a gallon, plus a coastal-only category at 2 cents per barrel for qualifying exports and bunkering under s. 206.9941(2), (6), (7). The tax is the nearest cent to quantity times that rate.
- **Why:** which of the four taxes a product bears is the hard part of the return. Adding the wrong ones is the error this rules out: solvents do not bear the barrel taxes, and dry-cleaning fluid is taxed twice.
- **Limits:** the rates are those the Department of Revenue lists as in force; they move with the balances of three trust funds. Form DR-904 lines 33–34 add separate columns without specifying their precision. Rounding each first can change the result.

```lean
theorem pollutants_correct (q : Int) :
    pollutants.items.map Item.value = [870000, 70000, 40000, 59000, 25000, 5059000, 20000] ∧
    Nearest (pollutants.rule.run [q, 0]) (q * 870000) 1000000 ∧ Nearest (pollutants.rule.run [q, 1]) (q * 70000) 1000000 ∧ Nearest (pollutants.rule.run [q, 2]) (q * 40000) 1000000 ∧
    Nearest (pollutants.rule.run [q, 3]) (q * 59000) 1000000 ∧ Nearest (pollutants.rule.run [q, 4]) (q * 25000) 1000000 ∧ Nearest (pollutants.rule.run [q, 5]) (q * 5059000) 1000000 ∧
    pollutants.rule.run [q, 6] = (q * 2 + 50) / 100
```

### Dry-cleaning fluid: exactly five cents for each hundredth of a gallon, and the return's two columns agree with one calculation to a cent

- **Law:** s. 376.75(1): "a tax of $5 per gallon"; Form DR-904: "Perchloroethylene sold to or imported into Florida by a dry-cleaning business is taxed at 5.9¢ per gallon for water quality tax as a solvent" and $5.00.
- **Says:** the $5 tax is never rounded; adding it to the separately rounded 5.9 cent tax gives exactly the amount for both taxes together.
- **Why:** the return keeps the two taxes in separate columns; this shows that nothing is lost between the columns and the total.

```lean
theorem perchloroethylene_correct (q : Int) :
    perchloroethylene.run [q] = 5 * q ∧ perchloroethylene.run [q] + waterQuality.run [q, 0, 0] = pollutants.rule.run [q, 5]
```

### Water quality tax: three levels, and the higher one is exactly two and a half times the lower, except for ammonia

- **Law:** s. 206.9935(2)(b): the rates of "subparagraph 1." and "subparagraph 2.", and "the levy of the tax shall be discontinued" above $12 million.
- **Says:** at the higher level the rates are 5.9 and 2.5 cents a gallon, 5 and 2 cents a barrel; at the lower level 2.36, 1, 2 and 2 cents; when discontinued the tax is zero. For the first three products 2 × higher = 5 × lower; ammonia pays the same at both levels.
- **Why:** the constant ratio is a check on six numbers copied from the statute, and the exception for ammonia looks like a misprint until one sees it in both subparagraphs.

```lean
theorem waterQuality_levels (q : Int) :
    (highFirst :: highRest).map Item.value = [59000, 25000, 50000, 20000] ∧ (lowFirst :: lowRest).map Item.value = [23600, 10000, 20000, 20000] ∧
    Nearest (waterQuality.run [q, 0, 1]) (q * 23600) 1000000 ∧ Nearest (waterQuality.run [q, 1, 1]) (q * 10000) 1000000 ∧ Nearest (waterQuality.run [q, 2, 0]) (q * 50000) 1000000 ∧
    Nearest (waterQuality.run [q, 2, 1]) (q * 20000) 1000000 ∧ waterQuality.run [q, 3, 0] = waterQuality.run [q, 3, 1] ∧ (∀ p, waterQuality.run [q, p, 2] = 0) ∧
    (∀ i : Fin 3, 2 * ((highFirst :: highRest)[i.val]'(Nat.lt_trans i.isLt (by decide))).value = 5 * ((lowFirst :: lowRest)[i.val]'(Nat.lt_trans i.isLt (by decide))).value)
```

### Inland protection tax: 80, 60, 30 cents or nothing, with the edges where the statute puts them

- **Law:** s. 206.9935(3)(b)1.: "Thirty cents if the unobligated balance of the fund is between $100 million and $150 million", "Sixty cents if the unobligated balance of the fund is above $50 million, but below $100 million", "Eighty cents if the unobligated balance of the fund is $50 million or less"; 3.: above $150 million "the tax shall be discontinued until such time as the unobligated balance of the fund reaches $100 million".
- **Says:** the tax is the nearest cent to barrels times the statutory rate for the balance; at $50,000,000.00 it is still 80 cents and one cent above it 60; at exactly $100,000,000 it is 30 cents, even after a pause.
- **Why:** after a pause the tax stays off between $100 and $150 million although the same balance on the way up is taxed at 30 cents, so the balance alone does not determine the tax. That is why the pause is an input.
- **Limits:** subparagraph 2. (a new rate lasts at least 6 months) is not modelled; the state announces the level.

```lean
theorem inland_correct (q b s : Int) :
    Nearest (inland.run [q, b, s]) (q * inlandRate b s) 1000000 ∧
    inland.run [100, 5000000000, 0] = 80 ∧ inland.run [100, 5000000001, 0] = 60 ∧ inland.run [100, 9999999999, 0] = 60 ∧ inland.run [100, 10000000000, 1] = 30 ∧
    inland.run [100, 15000000000, 0] = 30 ∧ inland.run [100, 15000000000, 1] = 0 ∧ inland.run [100, 15000000001, 0] = 0
```

### A richer fund never means a higher inland tax, and the three fund columns add up to the combined tax within a cent

- **Law:** s. 206.9935(1), (2), (3); Form DR-904, line 33 (one total per column) and line 34 (their sum).
- **Says:** for the same barrels the inland tax does not rise when the fund balance rises; with the fund at $50 million or less, coastal, water and inland tax on petroleum, each rounded, differ from the combined tax by at most one cent.
- **Why:** the kernel rounds the sum once, the return rounds each column; this bounds the difference.

```lean
theorem inland_monotone_and_columns (q b c s : Int) (hq : 0 ≤ q) (hb : b ≤ c) :
    inland.run [q, c, s] ≤ inland.run [q, b, s] ∧
    (b ≤ 5000000000 → pollutants.rule.run [q, 0] - 1 ≤ halfUp.run [q * 20000, 1000000] + waterQuality.run [q, 2, 0] + inland.run [q, b, s] ∧
      halfUp.run [q * 20000, 1000000] + waterQuality.run [q, 2, 0] + inland.run [q, b, s] ≤ pollutants.rule.run [q, 0] + 1)
```

### Tiered oil: every cent of the price bears the rate of its place, and the official example comes out at $580.04

- **Law:** s. 211.02(1)(b): "One percent ... on the value of oil $60 and below", "Seven percent ... above $60 and below $80", "Nine percent ... $80 and above"; Rule 12B-7.004(1)(c)4. and Form DR-145, Examples 1 and 2.
- **Says:** the tax is the nearest cent to barrels times the sum over the cents of the price, each charged 1%, 7% or 9% by its number. 200 barrels at $90 cost $120.00 + $279.86 + $180.18 = $580.04, and at $50 they cost $100.
- **Why:** "below $80" makes the second tier end at $79.99. The usual split 60 + 20 + 10 gives $580.00 for the same oil, which is not what the Department computes.
- **Limits:** the price is in whole cents, as Form DR-145 requires.

```lean
theorem tieredOil_correct (b : Int) (p : Nat) :
    Nearest (tieredOil.run [b, p]) (b * heap oilRateAt p) 10000000 ∧ tieredOil.run [20000, 9000] = 58004 ∧ 12000 + 27986 + 18018 = (58004 : Int) ∧ tieredOil.run [20000, 5000] = 10000 ∧
    200 * (6000 * 1000 + 2000 * 7000 + 1000 * 9000) = (58000 : Int) * 100000
```

### Tiered oil never gets cheaper with more barrels or a higher price, and no tier edge makes a jump

- **Law:** s. 211.02(1)(b).
- **Says:** the tax is never negative and never falls when quantity or price rises; 1,000 barrels bear $600.00 at $60.00, $1,999.30 at $79.99 and $2,000.20 at $80.00.
- **Why:** a program that applies the new rate to the whole price would jump from $1,999.30 to $7,200.00 at $80.

```lean
theorem tieredOil_monotone (b c p r : Int) (hb : 0 ≤ b) (hc : b ≤ c) (hp : 0 ≤ p) (hr : p ≤ r) :
    0 ≤ tieredOil.run [b, p] ∧ tieredOil.run [b, p] ≤ tieredOil.run [c, r] ∧ tieredOil.run [100000, 6000] = 60000 ∧ tieredOil.run [100000, 7999] = 199930 ∧ tieredOil.run [100000, 8000] = 200020
```

### Being classed as tertiary oil helps up to $519.98 a barrel against ordinary oil, but only up to $129.99 against small well oil

- **Law:** s. 211.02(1); the break-even prices follow from it.
- **Says:** per barrel, the tiered tax before rounding is at most 8% of the price exactly when the price is at most $519.98, and at most 5% of it exactly when the price is at most $129.99; the rounded tax on one barrel follows the first comparison.
- **Why:** oil from a small well in a mature field meets both descriptions, and the statute does not say which rate wins. The theorem gives the price at which the question changes sign.

```lean
theorem tieredOil_versus (p : Int) (hp : 0 ≤ p) :
    (oilSum p ≤ p * 8000 ↔ p ≤ 51998) ∧ (oilSum p ≤ p * 5000 ↔ p ≤ 12999) ∧ (p ≤ 51998 → tieredOil.run [100, p] ≤ oilValue.rule.run [p, 0])
```

### Oil by value: 8%, 5% for small wells, 12.5% on top for escaped oil; the hundredth barrel a day costs 62% more tax

- **Law:** s. 211.02(1)(a), (c); s. 211.01: a small well is one "from which less than 100 barrels of oil per day are severed"; s. 211.04(1).
- **Says:** the tax is the nearest cent to value times 8%, 5% or 12.5%. Thirty days at 99 barrels and $70 cost $10,395; at 100 barrels, $16,800.
- **Why:** the limit works on the whole production of the well, not on the barrels above it: about 1% more oil brings 62% more tax.

```lean
theorem oilValue_correct (x : Int) :
    Nearest (oilValue.rule.run [x, 0]) (x * 8000) 100000 ∧ Nearest (oilValue.rule.run [x, 1]) (x * 5000) 100000 ∧ Nearest (oilValue.rule.run [x, 2]) (x * 12500) 100000 ∧
    oilValue.rule.run [30 * 99 * 7000, 1] = 1039500 ∧ oilValue.rule.run [30 * 100 * 7000, 0] = 1680000
```

### Gas and sulfur: quantity times the published rate, and each published rate follows from the base and index printed beside it

- **Law:** ss. 211.025(1), 211.026(1): the base rate "times" the adjustment; TIP 26B07-02: "$0.171 (Base Rate)" x "1.18627", "$2.43 (Base Rate)" x "2.59475"; TIP 25B07-02: "1.00247" and "2.62712".
- **Says:** the tax is the nearest cent to quantity times the rate; $0.203 and $0.171 are the base times the adjustment to a tenth of a cent, $6.31 and $6.38 to the nearest cent.
- **Why:** recomputing the four rates catches a misread digit, and shows that gas is rounded to a tenth of a cent and sulfur to a whole one.
- **Limits:** the published sulfur base of $2.43 differs from the $2.71 in s. 211.026(2). Section 211.026(4) and the Florida Tax Handbook (2026), pp. 196–197, use long tons.

```lean
theorem gas_sulfur_correct (q : Int) :
    Nearest (gasProduction.rule.run [q, 0]) (q * 203000) 1000000 ∧ Nearest (gasProduction.rule.run [q, 1]) (q * 171000) 1000000 ∧
    Nearest (sulfurProduction.rule.run [q, 0]) (q * 6310000) 1000000 ∧ Nearest (sulfurProduction.rule.run [q, 1]) (q * 6380000) 1000000 ∧
    Nearest 203 (171 * 118627) 100000 ∧ Nearest 171 (171 * 100247) 100000 ∧ Nearest 631 (243 * 259475) 100000 ∧ Nearest 638 (243 * 262712) 100000
```

### The published sulfur rate differs from the indexed statutory base by 72 cents per long ton

- **Law:** s. 211.026(2): "The sulfur base rate shall be $2.71 per long ton."; TIP 26B07-02 starts from "$2.43 (Base Rate)" and publishes $6.31 per ton.
- **Says:** with the 2026 index, $2.71 gives $7.03 per long ton, or $6.28 per ton of 2,000 pounds; the base $2.71 per long ton is $2.42 per 2,000 pounds, not $2.43. None of these is the published figure.
- **Why:** the Florida Tax Handbook (2026) identifies $6.31 as a rate per long ton. Even a hypothetical conversion to short tons would not explain the different bases. The rule uses the published rate.

```lean
theorem sulfur_base_conflict :
    Nearest 703 (271 * 259475) 100000 ∧ Nearest 628 (271 * 259475 * 2000) (100000 * 2240) ∧ Nearest 242 (271 * 2000) 2240 ∧ sulfurProduction.rule.run [100, 0] = 631
```

### Mining: value or tons times the rate in force, to the nearest cent, and the heavy minerals rate follows from its index

- **Law:** s. 211.31(1): "8 percent of the value at the point of severance"; s. 211.3103(2): "$1.61 per ton severed"; TIP 26B07-01: "$1.34 per ton (Base Rate)" times "2.83490"; s. 373.41492(2): "5 cents per ton".
- **Says:** each of the four amounts is the nearest cent to quantity times rate; $3.80 is $1.34 × 2.83490 to the cent; 20 tons of limerock carry exactly $1.00 of Lake Belt fee.
- **Why:** a quarry in the Lake Belt owes both the 8% tax on value and the fee per ton, on two returns with two bases; each must be right by itself.
- **Limits:** whether sales tax was paid on the stone, which removes the 8% tax, is for the business to determine.

```lean
theorem mining_correct (x : Int) :
    Nearest (solidMinerals.rule.run [x]) (x * 8000) 100000 ∧ Nearest (mineralTons.rule.run [x, 0]) (x * 1610000) 1000000 ∧ Nearest (mineralTons.rule.run [x, 1]) (x * 3800000) 1000000 ∧
    Nearest (lakeBelt.run [x]) (x * 50000) 1000000 ∧ lakeBelt.run [2000 * x] = 100 * x ∧ Nearest 380 (134 * 283490) 100000
```

### Everglades farm tax: a started acre counts in full, and the rate steps down from $25 to $10

- **Law:** s. 373.4592(6)(c)1.: the tax is charged "on each acre of real property or portion thereof"; (c)6.: "$25 per acre", "$20", "$15" and "$10"; (7)(c)3.: "$1.80 per acre".
- **Says:** the tax is the number of started acres times $25, $20, $15 or $10; 40.01 acres cost as much as 41 ($1,025.00) and not $1,000.25. The C-139 tax, whose text has no such words, is the nearest cent to acres times $1.80.
- **Why:** multiplying the surveyed area by the rate undercharges every parcel that is not a whole number of acres. The words that decide this are far from the rate in the statute.
- **Limits:** "or portion thereof" was written for the first schedule of the tax; it is read as applying to the later one, which has no rule of its own.

```lean
theorem evergladesFarm_correct (x : Int) :
    (∃ k, Ceil k x 100 ∧ evergladesFarm.run [x, 0] = k * 2500 ∧ evergladesFarm.run [x, 1] = k * 2000 ∧ evergladesFarm.run [x, 2] = k * 1500 ∧ evergladesFarm.run [x, 3] = k * 1000) ∧
    evergladesFarm.run [4001, 0] = evergladesFarm.run [4100, 0] ∧ evergladesFarm.run [4001, 0] = 102500 ∧ Nearest (basinFarm.run [x]) (x * 1800000) 1000000
```

### Citrus: whole boxes cost whole cents, by box or by weight, and no rate passes the statutory maximum

- **Law:** s. 601.15(3)(a): "may not exceed 36 cents per box" (grapefruit), "7 cents" and "25 cents" (oranges, fresh and processed), "16 cents" and "25 cents" (tangerines and hybrids, fresh and processed); (3)(b): the weights "deemed the equivalent of one standard-packed box".
- **Says:** n boxes of processed oranges cost 12n cents, fresh ones 5n, and grapefruit, tangerines and hybrids 7n, fresh or processed; the same fruit by weight (90, 85, 95 or 90 pounds a box) costs the same. Both rules are checked for all eight combinations of fruit and use. Each set rate is at or below its maximum.
- **Why:** a packer may count boxes and a processor weighs trucks; the two routes must agree. The comparison with the maximum checks figures that come from a budget table against the statute.
- **Limits:** the 2026-27 column is headed "Proposed"; the order that sets the rates was not found, so the rates are a condition of both rules. Under s. 601.15(3)(e) last year's equal rates continue if none is made. Imported citrus products (s. 601.155) are not covered.

```lean
theorem citrus_correct (n : Int) :
    citrus.run [100 * n, 0, 0] = 5 * n ∧ citrus.run [100 * n, 0, 1] = 12 * n ∧ (∀ use, use = 0 ∨ use = 1 → citrus.run [100 * n, 1, use] = 7 * n ∧ citrus.run [100 * n, 2, use] = 7 * n ∧ citrus.run [100 * n, 3, use] = 7 * n) ∧
    citrusWeight.run [90 * n, 0, 0] = 5 * n ∧ citrusWeight.run [90 * n, 0, 1] = 12 * n ∧
    (∀ use, use = 0 ∨ use = 1 → citrusWeight.run [85 * n, 1, use] = 7 * n ∧ citrusWeight.run [95 * n, 2, use] = 7 * n ∧ citrusWeight.run [90 * n, 3, use] = 7 * n) ∧
    orangeFresh.value ≤ 7 ∧ orangeProcessed.value ≤ 25 ∧ grapefruitFresh.value ≤ 36 ∧ grapefruitProcessed.value ≤ 36 ∧ specialtyFresh.value ≤ 16 ∧ specialtyProcessed.value ≤ 25
```

### Premium tax: 1.75%, 1% on annuities, 1.6% for self-insurance funds, to the nearest cent

- **Law:** s. 624.509(1): "1.75 percent of the gross amount of such receipts", "1 percent of the gross receipts on annuity policies", "1.75 percent of the direct written premiums for bail bonds"; Form DR-908, Schedule I, lines 5 to 10: "1.60%".
- **Says:** the tax on each kind of premium is the nearest cent to premiums times its rate; $1,000,000 of premiums cost $17,500, $10,000, $17,500 and $16,000.
- **Why:** the four kinds are separate lines of the return, each with its own rate.
- **Limits:** the annuity tax is not due where the saving is passed on to the holders (s. 624.509(8)(b)); that this is not so is a condition of the rule.

```lean
theorem premiumTax_correct (x : Int) :
    Nearest (premiumTax.rule.run [x, 0]) (x * 1750) 100000 ∧ Nearest (premiumTax.rule.run [x, 1]) (x * 1000) 100000 ∧ Nearest (premiumTax.rule.run [x, 2]) (x * 1750) 100000 ∧ Nearest (premiumTax.rule.run [x, 3]) (x * 1600) 100000 ∧
    premiumTax.rule.run [100000000, 0] = 1750000 ∧ premiumTax.rule.run [100000000, 1] = 1000000 ∧ premiumTax.rule.run [100000000, 3] = 1600000
```

### Income tax and salary credits can never take more than 65% of the premium tax that remains

- **Law:** s. 624.509(6)(a): the two credits together "may not exceed 65 percent of the tax due under subsection (1) after deducting therefrom the taxes paid by the insurer under ss. 175.101 and 185.08 and any assessments pursuant to s. 440.51"; s. 624.510(3): income tax also counts against the wet marine and transportation tax; Form DR-908, Schedule V, lines 1 to 3: "Less: Corporate Income Tax Credit Taken against Wet Marine and Transportation Insurance Tax".
- **Says:** let C be the income tax paid less the part already used against the wet marine tax. With R the tax left after assessments and city taxes, the result is between 35% of R (to half a cent) and R, and is never negative; when the credits fit under the limit they count in full; the result is the same as on Form DR-908, Schedule V, which takes the income tax credit first (line 11) and gives the salary credit what is left (line 12).
- **Why:** the limit applies to the sum of two credits and to the reduced tax. Applying 65% to each credit, or to the tax before deductions, gives away money the insurer owes.

```lean
theorem premiumNet_correct (t w m c s u : Int) (hs : 0 ≤ s) :
    let line3 := max 0 (c - u)
    let remaining := max 0 (t - w - m)
    let line10 := halfUp.run [remaining * 65000, 100000]
    let line11 := min line3 line10
    let line12 := min s (line10 - line11)
    premiumNet.run [t, w, m, c, s, u] = remaining - line11 - line12 ∧ 0 ≤ premiumNet.run [t, w, m, c, s, u] ∧ premiumNet.run [t, w, m, c, s, u] ≤ remaining ∧
    remaining * 35000 - 50000 ≤ 100000 * premiumNet.run [t, w, m, c, s, u] ∧ (100000 * (line3 + s) ≤ remaining * 65000 → premiumNet.run [t, w, m, c, s, u] = remaining - line3 - s)
```

### Income tax counts once, against the wet marine tax or against the premium tax

- **Law:** s. 624.510(3), Fla. Stat.; Form DR-908, Schedule V, lines 1 to 3; Form DR-908N, Schedule XI: "Total excise tax credits available for the insurance premium tax levied under s. 624.509, F.S., must be reduced by credits that are applied against the wet marine and transportation tax."
- **Says:** premium tax of $10,000 and income tax paid of $3,000. If $1,000 of the income tax was already used against the wet marine tax, $8,000 is left. If none was, $7,000.
- **Why:** the rule gave $7,000 in both cases, so the same $1,000 was credited twice.
- **Covers:** FloridaPremiumTaxAfterCredits

```lean
theorem premiumNet_marine : premiumNet.run [1000000, 0, 0, 300000, 0, 100000] = 800000 ∧ premiumNet.run [1000000, 0, 0, 300000, 0, 0] = 700000
```

### The salary credit is 15% of salaries but never more than the tax it is set against

- **Law:** s. 624.509(5)(a)1.: "a credit against the net tax imposed by this section equal to 15 percent of the amount paid by an insurer in salaries"; (5)(b)3.: "net tax" is the tax after the credits of subsection (4); Form DR-908, Schedule IV, line 8.
- **Says:** the credit is the smaller of the nearest cent to 15% of salaries and the tax left after city taxes and income tax, and never negative.
- **Why:** the 65% limit is a second, separate limit. An insurer with many employees and little premium meets this one first.
- **Limits:** an election under s. 624.509(5)(a)2. can reduce the credit further; it is not modelled, and that there is none is a condition of the rule.

```lean
theorem salaryCredit_correct (x t m c : Int) (hx : 0 ≤ x) :
    ∃ a, Nearest a (x * 15000) 100000 ∧ salaryCredit.run [x, t, m, c] = min a (max 0 (t - m - c)) ∧ 0 ≤ salaryCredit.run [x, t, m, c]
```

### Fire Marshal: 1% of the fire part of a premium, 0.1% of the whole premium on commercial property

- **Law:** s. 624.515(1)(a): "1 percent of the gross amount of premiums collected ... on policies of fire insurance"; (1)(b): the Department "may establish by rule such percentages for the industry"; (2): ".1 percent on the gross direct premium".
- **Says:** the fire part is the nearest cent to premium times the printed percentage and never exceeds the premium; assessment and surcharge are the nearest cent to 1% and 0.1%. $10,000 of commercial multiperil premium has a fire part of $1,500, an assessment of $15.00 and a surcharge of $10.00.
- **Why:** the two charges have different bases. Taking 1% of the full multiperil premium would charge $100 instead of $15.
- **Limits:** the percentages are those of the form for calendar year 2025, the latest archived.

```lean
theorem fireMarshal_correct (x : Int) (n : Nat) (h : n < firePart.items.length) (hx : 0 ≤ x) :
    Nearest (firePart.rule.run [x, n]) (x * (firePart.items[n]).value) 100000 ∧ firePart.rule.run [x, n] ≤ x ∧ Nearest (fireMarshal.rule.run [x]) (x * 1000) 100000 ∧ Nearest (fireCommercial.rule.run [x]) (x * 100) 100000 ∧
    firePart.rule.run [1000000, 2] = 150000 ∧ fireMarshal.rule.run [150000] = 1500 ∧ fireCommercial.rule.run [1000000] = 1000
```

### City premium taxes: a combined policy is split 70 to 30, so it costs 1.55% in all, less than the 1.75% state tax it is credited against

- **Law:** s. 175.101(1), (2): "1.85 percent", "70 percent of such premium shall be used as the basis for the 1.85-percent tax"; s. 185.08(1)(a), (2): ".85 percent", "30 percent of such premium".
- **Says:** each tax is the nearest cent to the exact sum of its parts (70% of 1.85% is 1.295%, 30% of 0.85% is 0.255%); together a combined premium bears 1.55%, to within a cent. On property premium alone the city tax, 1.85%, is higher than the state tax.
- **Why:** the split is an exact share, so nothing of the premium is taxed twice or left out. The last fact is a finding: for a pure property insurer in participating cities the credit exceeds the state tax on the same premium.

```lean
theorem cityPremium_correct (p m : Int) (hm : 0 ≤ m) :
    Nearest (cityFireTax.run [p, m]) (p * 1850 + m * 1295) 100000 ∧ Nearest (cityPoliceTax.run [p, m]) (p * 850 + m * 255) 100000 ∧
    halfUp.run [m * 1550, 100000] - 1 ≤ cityFireTax.run [0, m] + cityPoliceTax.run [0, m] ∧ cityFireTax.run [0, m] + cityPoliceTax.run [0, m] ≤ halfUp.run [m * 1550, 100000] + 1 ∧
    premiumTax.rule.run [m, 0] ≤ cityFireTax.run [m, 0]
```

### Workers' compensation funds: 1.20% of premium in 2026 and 1.15% in 2027 where both bases are the same

- **Law:** orders DWC-02-2025 and DWC-02-2026 ("0.90%"), DWC-01-2025 ("0.30%") and DWC-01-2026 ("0.25%"); s. 440.51(1)(b): "shall not exceed 2.75 percent"; s. 440.49(9)(c): "may not exceed 2.50 percent".
- **Says:** each assessment is the nearest cent to premium times its rate; on equal bases the two together are within a cent of 1.20% (2026) and 1.15% (2027); all four rates are below their statutory ceilings.
- **Why:** the two funds have different bases (premiums collected with deductible credits added back, and premiums written), so one combined rate would be wrong for deductible policies. The kernel keeps them apart.

```lean
theorem comp_correct (x : Int) :
    Nearest (compAdministration.rule.run [x, 0]) (x * 900) 100000 ∧ Nearest (compAdministration.rule.run [x, 1]) (x * 900) 100000 ∧
    Nearest (compDisability.rule.run [x, 0]) (x * 300) 100000 ∧ Nearest (compDisability.rule.run [x, 1]) (x * 250) 100000 ∧
    halfUp.run [x * 1200, 100000] - 1 ≤ compAdministration.rule.run [x, 0] + compDisability.rule.run [x, 0] ∧ compAdministration.rule.run [x, 0] + compDisability.rule.run [x, 0] ≤ halfUp.run [x * 1200, 100000] + 1 ∧
    halfUp.run [x * 1150, 100000] - 1 ≤ compAdministration.rule.run [x, 1] + compDisability.rule.run [x, 1] ∧ compAdministration.rule.run [x, 1] + compDisability.rule.run [x, 1] ≤ halfUp.run [x * 1150, 100000] + 1 ∧
    (∀ i ∈ compAdministration.items, i.value ≤ 2750) ∧ (∀ i ∈ compDisability.items, i.value ≤ 2500)
```

### Cigarettes: $1.339 for an ordinary pack of 20, and the statute's rates per cigarette agree with its rates per pack

- **Law:** s. 210.02(1), (3) to (5): "16.95 mills on each cigarette", "Packages containing more than 10 but not more than 20 cigarettes require a 33.9-cent tax", up to "a 135.6-cent tax"; s. 210.011(1), (3) to (5): "5 cents on each cigarette", "require a surcharge of $1", up to "a surcharge of $4".
- **Says:** for each class the total is the nearest cent to packs × cigarettes counted × (tax + surcharge); a carton of ten ordinary packs costs $13.39; ten and twenty times the rate per cigarette are exactly the twelve amounts the statute prints per pack (in hundred-thousandths of a cent).
- **Why:** the statute states every rate twice. Agreement of the two versions is a check on all the constants, and rounding on the total avoids losing a tenth of a cent on every pack.

```lean
theorem cigarettes_correct (p n : Int) :
    Nearest (cigarettes.run [p, n, 0]) (p * countedAs n * 669500) 100000 ∧ Nearest (cigarettes.run [p, n, 1]) (p * countedAs n * 1339000) 100000 ∧
    Nearest (cigarettes.run [p, n, 2]) (p * countedAs n * 2678000) 100000 ∧ Nearest (cigarettes.run [p, n, 3]) (p * n * 561000) 100000 ∧ cigarettes.run [10, 20, 0] = 1339 ∧
    [10 * cigSmall.value, 20 * cigSmall.value, 10 * cigLarge.value, 20 * cigLarge.value, 10 * cigLong.value, 20 * cigLong.value] = [1695000, 3390000, 3390000, 6780000, 6780000, 13560000] ∧
    [10 * surSmall.value, 20 * surSmall.value, 10 * surLarge.value, 20 * surLarge.value, 10 * surLong.value, 20 * surLong.value] = [500000, 1000000, 1000000, 2000000, 2000000, 4000000]
```

### A pack of 11 is taxed like a pack of 20, and "other" sizes are taxed less than ordinary ones

- **Law:** s. 210.02(3): "more than 10 but not more than 20 cigarettes require a 33.9-cent tax"; s. 210.02(2): "1.41 cents on each such cigarette"; s. 210.011(2): "4.2 cents on each cigarette".
- **Says:** 100 packs of 11 cost $133.90, the same as 100 packs of 20 and twice as much as 100 packs of 10; adding cigarettes to a pack never lowers the tax; 100 packs of 20 in the "other" class cost $112.20.
- **Why:** tax per cigarette is therefore not constant and not even falling with pack size: it doubles between 10 and 11. The lower rate for non-standard sizes is a finding: the three standard classes already cover every weight and length, so read literally the last class is empty, and claiming it to save 21.7 cents a pack would be a mistake.

```lean
theorem cigarettes_packs (p n m : Int) (hp : 0 ≤ p) (h : n ≤ m) :
    cigarettes.run [p, n, 0] ≤ cigarettes.run [p, m, 0] ∧ cigarettes.run [100, 11, 0] = 13390 ∧ cigarettes.run [100, 20, 0] = 13390 ∧ cigarettes.run [100, 10, 0] = 6695 ∧ cigarettes.run [100, 21, 0] = 14060 ∧
    cigarettes.run [100, 20, 3] = 11220
```

### The stamp discount is 0.48 cents a pack, not 2% of the stamp

- **Law:** s. 210.05(3)(a): "2 percent of the par value", "provided the discount shall be computed on the basis of 24 cents per pack".
- **Says:** the discount is the nearest cent to packs × 0.48 cents. On 100,000 packs it is $480.00, where 2% of the full $133,900 would be $2,678.00.
- **Why:** the basis is an old tax rate that stayed in the law when the tax rose. Using the present rate overstates the discount more than five times.

```lean
theorem stampDiscount_correct (p : Int) :
    Nearest (stampDiscount.run [p]) (p * 48) 100 ∧ stampDiscount.run [100000] = 48000 ∧ cigarettes.run [100000, 20, 0] = 13390000 ∧ halfUp.run [13390000 * 2000, 100000] = 267800
```

### Other tobacco: 85% of the wholesale price, whether tax and surcharge are rounded together or apart, to a cent

- **Law:** ss. 210.30(3) and 210.276(3) prohibit repeat charges. Section 210.30(1): "25 percent of the wholesale sales price"; s. 210.276(1): "60 percent of the wholesale sales price"; s. 210.25: that price includes "the federal excise tax".
- **Says:** on first taxable distribution the total is the nearest cent to 85% of the price; tax and surcharge rounded separately differ from it by at most one cent; it never falls as the price rises.
- **Why:** the federal tax is part of the base, so a rise of $1 in federal tax raises the Florida bill by 85 cents. Leaving it out of the price is the expensive mistake here.

```lean
theorem tobaccoProducts_correct (x y : Int) (h : x ≤ y) :
    Nearest (tobaccoProducts.run [x]) (x * 85000) 100000 ∧ tobaccoProducts.run [x] - 1 ≤ halfUp.run [x * 25000, 100000] + halfUp.run [x * 60000, 100000] ∧
    halfUp.run [x * 25000, 100000] + halfUp.run [x * 60000, 100000] ≤ tobaccoProducts.run [x] + 1 ∧ tobaccoProducts.run [x] ≤ tobaccoProducts.run [y] ∧ tobaccoProducts.run [x + 100] = tobaccoProducts.run [x] + 85
```

### Florida drinks tax: gallons times the rate for kind and strength, with each strength limit on the side the statute puts it

- **Law:** s. 563.05 sets 48 cents per gallon on bulk beer. Section 564.06(1) to (4): "$2.25", "17.259 percent or more" "$3.00", "$3.50", cider "not more than 7 percent" "$.89"; s. 565.12: "$6.50", and "more than 55.780 percent" "$9.53"; s. 561.50(2): "1 liter being the equivalent of 0.26417 gallons".
- **Says:** the tax is the nearest cent to quantity × rate, in gallons or in litres × 0.26417. 100 gallons of liquor cost $225.00 at 17.258%, $650.00 at 17.259%, still $650.00 at 55.780% and $953.00 at 55.781%. A nine-litre case of 40% liquor costs $15.45 and a case of table wine $5.35.
- **Why:** three limits, two of them inclusive on opposite sides. The Florida Tax Handbook prints the last one as "55.780% or more", which the statute does not say; the theorem follows the statute.
- **Limits:** rounding happens once on taxable volume. Section 565.12(3) excludes qualifying military exchange sales, so those gallons do not enter the calculation.

```lean
theorem beverages_correct (q k s : Int) :
    Nearest (beverages.run [q, 0, k, s]) (q * drinkRate k s * 100000) 10000000 ∧ Nearest (beverages.run [q, 1, k, s]) (q * drinkRate k s * 26417) 10000000 ∧
    beverages.run [10000, 0, 3, 17258] = 22500 ∧ beverages.run [10000, 0, 3, 17259] = 65000 ∧ beverages.run [10000, 0, 3, 55780] = 65000 ∧ beverages.run [10000, 0, 3, 55781] = 95300 ∧
    beverages.run [10000, 0, 2, 7000] = 8900 ∧ beverages.run [10000, 0, 2, 7001] = 22500 ∧ beverages.run [900, 1, 3, 40000] = 1545 ∧ beverages.run [900, 1, 0, 13000] = 535
```

### A stronger drink of the same kind, or more of it, never costs less Florida tax

- **Law:** ss. 564.06 and 565.12.
- **Says:** for each kind, in gallons or litres, the tax does not fall when quantity or strength rises.
- **Why:** a limit coded the wrong way round, or two rates exchanged, would show up as a drop.

```lean
theorem beverages_monotone (q r m k s t : Int) (hq : 0 ≤ q) (hr : q ≤ r) (hs : s ≤ t) : beverages.run [q, m, k, s] ≤ beverages.run [r, m, k, t]
```

### Beer in cans and bottles: every started pint of every container counts, so a case of 24 twelve-ounce cans costs $1.44, not $1.08

- **Law:** s. 563.05: "48 cents per gallon" in bulk; in containers of less than one gallon "6 cents on each pint or fraction thereof in the container".
- **Says:** the tax is containers × started pints × 6 cents. It is never below the bulk rate for the same beer and equals it when every container holds whole pints. A half-litre bottle has 1.06 pints and pays for two.
- **Why:** 6 cents a pint is 48 cents a gallon, so the two rates look like one. They differ by a third for the most common can size, because a part of a pint is charged in full.
- **Limits:** the federal beer tax works on barrels and has no such rounding; it is a separate rule.

```lean
theorem beerContainer_correct (n oz k ml : Int) (hn : 0 ≤ n) :
    (∃ p, Ceil p oz 1600 ∧ beerContainer.run [n, oz] = n * p * 6) ∧ (∃ p, Ceil p (ml * 8 * 26417) 100000000 ∧ beerMetric.run [n, ml] = n * p * 6) ∧
    n * oz * 48 ≤ 12800 * beerContainer.run [n, oz] ∧ 12800 * beerContainer.run [n, 1600 * k] = n * (1600 * k) * 48 ∧
    beerContainer.run [24, 1200] = 144 ∧ halfUp.run [24 * 1200 * 48, 12800] = 108 ∧ beerMetric.run [24, 355] = 144 ∧ beerMetric.run [1, 473] = 6 ∧ beerMetric.run [1, 500] = 12
```

### What a distributor may keep: a small percentage by product, never more than the tax itself

- **Law:** s. 563.07 "2.5 percent", s. 564.06(7) "1.9 percent", s. 565.13 "1.0 percent", s. 210.55(7) "1 percent" of the tax due; s. 561.1215(1)(a): "0.49 percent", "0.15 percent" and "0.20 percent" of gross tax.
- **Says:** each amount is the nearest cent to tax × rate for its product, and allowance and breakage deduction together never exceed the tax.
- **Why:** seven percentages that differ by product are easily exchanged, and the rates run in the opposite order to the tax: liquor, taxed most, earns least.
- **Limits:** whether the allowance is computed on the tax before or after the breakage deduction is not stated in the text read; the caller chooses the amount.

```lean
theorem distributor_correct (t : Int) (ht : 0 ≤ t) :
    Nearest (distributorAllowance.rule.run [t, 0]) (t * 2500) 100000 ∧ Nearest (distributorAllowance.rule.run [t, 1]) (t * 1900) 100000 ∧ Nearest (distributorAllowance.rule.run [t, 2]) (t * 1000) 100000 ∧
    Nearest (distributorAllowance.rule.run [t, 3]) (t * 1000) 100000 ∧ Nearest (breakage.rule.run [t, 0]) (t * 490) 100000 ∧ Nearest (breakage.rule.run [t, 1]) (t * 150) 100000 ∧ Nearest (breakage.rule.run [t, 2]) (t * 200) 100000 ∧
    distributorAllowance.rule.run [t, 1] + breakage.rule.run [t, 0] ≤ t ∧ distributorAllowance.rule.run [t, 2] + breakage.rule.run [t, 1] ≤ t ∧ distributorAllowance.rule.run [t, 0] + breakage.rule.run [t, 2] ≤ t
```

### Slot machines 34% and cardrooms 5% since July 1, 2026, down from 35% and 8%

- **Law:** s. 551.106(2)(a): "shall be 34 percent"; s. 849.086(13)(a): "a tax to the state of 5 percent of the cardroom operation’s monthly gross receipts"; ch. 2026-239, ss. 36, 40 and 45.
- **Says:** each tax is the nearest cent to the month's amount times the rate of its period, and the new rates never give a higher tax. On $1,000,000 the slot tax fell from $350,000 to $340,000 and the cardroom tax from $80,000 to $50,000.
- **Why:** in the plain text of the act the new and the struck number stand side by side, "34 35 percent" and "5 8 percent", without marks. Read as a rise, the rates would be exchanged. The act's title ("revising downward"), the codified text and the Florida Tax Handbook settle the direction.

```lean
theorem gaming_correct (x : Int) (hx : 0 ≤ x) :
    Nearest (slotTax.rule.run [x, 0]) (x * 34000) 100000 ∧ Nearest (slotTax.rule.run [x, 1]) (x * 35000) 100000 ∧ Nearest (cardroomTax.rule.run [x, 0]) (x * 5000) 100000 ∧ Nearest (cardroomTax.rule.run [x, 1]) (x * 8000) 100000 ∧
    slotTax.rule.run [x, 0] ≤ slotTax.rule.run [x, 1] ∧ cardroomTax.rule.run [x, 0] ≤ cardroomTax.rule.run [x, 1] ∧
    slotTax.rule.run [100000000, 0] = 34000000 ∧ slotTax.rule.run [100000000, 1] = 35000000 ∧ cardroomTax.rule.run [100000000, 0] = 5000000 ∧ cardroomTax.rule.run [100000000, 1] = 8000000
```

### Gaming fees: $2,250,000 a year for slots, $1,000 a card table, and equal shares of any shortfall

- **Law:** s. 551.106(1)(a): "a nonrefundable license fee of $2 million"; s. 551.118(3): "an annual nonrefundable regulatory fee of $250,000"; s. 849.086(5)(e); s. 551.106(2)(a): the share is found "by dividing the number 1 by the number of facilities".
- **Says:** the yearly slot fees are $2,250,000, or $250,000 when the licence fee is waived. The shortfall share is the nearest cent to shortfall ÷ facilities and zero when there is no shortfall; all shares together differ from the shortfall by at most half a cent per facility.
- **Why:** a share is by head and not by revenue, so a small casino pays as much of the surcharge as a large one.
- **Limits:** the statute also prints "$3 million" in the preceding sentence about both initial applications and renewals; the $2 million follows the Florida Tax Handbook. The amount for 2008-2009 is not in the archive and is an input.

```lean
theorem gamingFees_correct (b y n : Int) (hn : 0 < n) :
    slotFees.run [0] = 225000000 ∧ slotFees.run [1] = 25000000 ∧ cardroomTables.run [n] = 100000 * n ∧ Nearest (slotShare.run [b, y, n]) (max 0 (b - y)) n ∧ (b ≤ y → slotShare.run [b, y, n] = 0) ∧
    2 * (slotShare.run [b, y, n] * n) ≤ 2 * max 0 (b - y) + n ∧ 2 * max 0 (b - y) ≤ 2 * (slotShare.run [b, y, n] * n) + n
```

### Cardroom admission tax has a 10-cent minimum per taxable admission

- **Law:** s. 849.086(13)(b) imposes "15 percent of the admission charge ... or 10 cents, whichever is greater" per entrant. Paragraph (c) requires monthly remittance.
- **Says:** zero charge gives zero. For a positive charge, multiply the greater of 15% and a dime by the number of admissions, then round once to cents. At 66 cents the minimum applies. At 67 cents the exact tax is 10.05 cents each.
- **Why:** two 70-cent admissions total 21 cents of tax. Rounding each to 11 cents would add a cent.
- **Limits:** one price for the group. The statute leaves the precision of collections open. This calculates a monthly amount, without rounding each collection separately. A joint ticket falls under chapter 550.

```lean
theorem cardroomAdmission_correct (n c : Int) :
    cardroomAdmission.run [n, 0] = 0 ∧
    (0 < c → Nearest (cardroomAdmission.run [n, c]) (n * max (c * 15) 1000) 100) ∧
    (0 < c → c ≤ 66 → cardroomAdmission.run [n, c] = n * 10) ∧
    cardroomAdmission.run [1, 70] = 11 ∧ cardroomAdmission.run [2, 70] = 21
```

### Vehicle dealers: $2 a vehicle and $27 a plate, exactly

- **Law:** s. 681.102(4), (10) defines consumers and qualifying lessees. Section 681.117(1): "A $2 fee shall be collected by a motor vehicle dealer"; s. 681.102(14): "a new vehicle ... but does not include vehicles run only upon tracks, off-road vehicles, trucks over 10,000 pounds gross vehicle weight, motorcycles, mopeds, electric bicycles, or the living facilities of recreational vehicles"; s. 212.0601(1): "an annual use tax of $27 for each dealer license plate purchased".
- **Says:** 500 vehicles cost $1,000 and 10 plates $270; counts of two periods can be added before or after the calculation.
- **Why:** both are plain counts, so what matters is the unit and that returns for parts of a year add up.
- **Limits:** the counts include only covered consumers and dealer plates purchased under s. 320.08(12). An ordinary six-month lease with repair liability alone does not qualify. A lease-purchase agreement qualifies without the one-year test.

```lean
theorem vehicleDealer_correct (n m : Int) :
    vehicleWarranty.run [n] = 200 * n ∧ dealerPlates.run [n] = 2700 * n ∧ vehicleWarranty.run [500] = 100000 ∧ dealerPlates.run [10] = 27000 ∧
    vehicleWarranty.run [n + m] = vehicleWarranty.run [n] + vehicleWarranty.run [m] ∧ dealerPlates.run [n + m] = dealerPlates.run [n] + dealerPlates.run [m]
```

### A share in an aircraft never bears more than $300, and the $5,000 surtax limit cannot matter

- **Law:** s. 212.0597: the tax "including any discretionary sales surtax under s. 212.055, is limited to $300".
- **Says:** the tax is the smaller of $300 and the ordinary sales tax. It is the same whether or not the county surtax stops at $5,000, because 6% of $5,000 is already $300. From $5,000 on it is exactly $300.
- **Why:** it is not clear whether a share in an aircraft is a single item of tangible property, on which the surtax limit depends. The theorem shows that the question has no effect, so the rule does not ask it.

```lean
theorem fractionalAircraft_correct (p r : Int) (hp : 0 ≤ p) (hr : 0 ≤ r) :
    fractionalAircraft.run [p, r] ≤ 30000 ∧ fractionalAircraft.run [p, r] = min (salesTax.run [p, r, 0]) 30000 ∧ fractionalAircraft.run [p, r] = min (salesTax.run [p, r, 1]) 30000 ∧
    (500000 ≤ p → fractionalAircraft.run [p, r] = 30000)
```

### Asphalt: 6% and surtax on what goes in, $1.19 a ton on what comes out, rounded once

- **Law:** s. 212.06(1)(c)1.: "an indexed tax of 38 cents per ton", adjusted each July 1 and "rounded to the nearest cent"; 2.: public works are "exempt from the indexed tax"; TIP 26A01-02: "from $1.16 per ton to $1.19 per ton".
- **Says:** the tax is the nearest cent to (ingredients + transport) × (6% + surtax) + tons × $1.19, or × $1.16 before July 2026, without the last part for public works. In Miami-Dade, $20,000 of ingredients, $1,000 of transport and 500 tons cost $1,470 + $595 = $2,065.
- **Why:** the exemption for public works covers only the amount per ton. Treating the whole tax as exempt is the natural misreading.
- **Limits:** no $5,000 surtax limit is applied, because the Department's instruction applies the surtax to the whole cost.

```lean
theorem asphalt_correct (a b r t : Int) :
    Nearest (asphalt.run [a, b, r, t, 0, 0]) ((a + b) * (6000 + r) + t * 119 * 1000) 100000 ∧ Nearest (asphalt.run [a, b, r, t, 1, 0]) ((a + b) * (6000 + r) + t * 116 * 1000) 100000 ∧
    Nearest (asphalt.run [a, b, r, t, 0, 1]) ((a + b) * (6000 + r)) 100000 ∧ asphalt.run [2000000, 100000, 1000, 50000, 0, 0] = 206500 ∧ asphalt.run [2000000, 100000, 1000, 50000, 0, 1] = 147000
```

### Communications dealers keep 0.75% of the tax, or a third of that without an approved address method

- **Law:** s. 202.28(1): "0.75 percent of the amount of the tax due"; s. 202.22(6)(b)1.: "0.25 percent of that portion of the tax due" attributable to another method.
- **Says:** each allowance is the nearest cent to tax × rate, and the full rate is exactly three times the reduced one. On $100,000 of tax they are $750 and $250.
- **Why:** a dealer who uses both methods applies each rate to its part, so the rule takes one part at a time.
- **Limits:** unlike the sales tax allowance it has no $30 ceiling; a late or incomplete return can lose it.

```lean
theorem dealerAllowance_correct (t : Int) :
    Nearest (dealerAllowance.rule.run [t, 0]) (t * 750) 100000 ∧ Nearest (dealerAllowance.rule.run [t, 1]) (t * 250) 100000 ∧ commAllowance.value = 3 * commReduced.value ∧
    dealerAllowance.rule.run [10000000, 0] = 75000 ∧ dealerAllowance.rule.run [10000000, 1] = 25000
```

### Petroleum storage tanks: $50 new, $25 replaced, $25 a year and $20 more when late

- **Law:** s. 376.303(1)(b)2.: "$50 per tank", "$25 per tank", "An annual renewal fee of $25 per tank", "an additional fee of $20 for each tank with respect to which any payment is delinquent".
- **Says:** the total is the exact sum of the four; a station with four tanks pays $200 to register and $100 a year, or $180 if the renewal is late.
- **Why:** being late costs 80% of the yearly fee, a flat sum per tank and not interest.
- **Limits:** petroleum only. The facility ceilings in ss. 376.303(1)(c) and 376.323 concern separate schedules.

```lean
theorem storageTanks_correct (a b c d : Int) :
    storageTanks.run [a, b, c, d] = 5000 * a + 2500 * b + 2500 * c + 2000 * d ∧ storageTanks.run [4, 0, 0, 0] = 20000 ∧ storageTanks.run [0, 0, 4, 0] = 10000 ∧ storageTanks.run [0, 0, 4, 4] = 18000
```

### City parking surcharge: the city's rate, but never more than the state's 15%

- **Law:** s. 166.271(1): "a discretionary per vehicle surcharge of up to 15 percent of the amount charged".
- **Says:** up to 15% the surcharge is the nearest cent to charge × city rate; above, it is what 15% gives. A $20 space at 15% bears $3.00.
- **Why:** the archive holds the state ceiling but not the city ordinance, so the rate is an input and only the ceiling is a constant. A wrong entry cannot produce an unlawful surcharge.
- **Limits:** that Miami levies the surcharge, and at which rate, must be read in the city code; airports, seaports and county buildings are outside it.

```lean
theorem miamiParking_correct (x r : Int) (hx : 0 ≤ x) :
    (r ≤ 15000 → Nearest (miamiParking.run [x, r]) (x * r) 100000) ∧ (15000 ≤ r → miamiParking.run [x, r] = miamiParking.run [x, 15000]) ∧ miamiParking.run [x, r] ≤ miamiParking.run [x, 15000] ∧ miamiParking.run [2000, 15000] = 300
```

Supporting lemmas: `halfUp_def`, `near`, `inland_eval`, `tieredOil_eval`, `oilSum_heap`, `premiumNet_eval`, `cigarettes_eval`, `beverages_eval`, `half_at_most`, `cardroomAdmission_examples`, `industry_safe`.


## Florida sales and use tax with the county surtax

Source: [`proofs/TaxKernel/Florida/Sales.lean`](TaxKernel/Florida/Sales.lean)

Law: s. 212.05 (6% state tax), s. 212.054 and 212.055 (discretionary county surtax, $5,000 limit per item), s. 212.12(1) (collection allowance), s. 212.12(10) (rounding algorithm
and, once cents are no longer minted, rounding of cash to the nickel).

### Florida's rounding algorithm is rounding half up

- **Law:** s. 212.12(10)(a): "carried to the third decimal place" and "rounds up to the next cent whenever the third decimal place is greater than four".
- **Says:** cutting the tax off after the third decimal and then looking at that digit gives the same cent as rounding the exact tax half up, for every amount and rate.
- **Why:** the statute describes a procedure on digits; the kernel uses one integer division. Without this theorem the claim that they agree would be an assumption, and the cut-off step looks as if it could lose something.

```lean
theorem statutory_rounding (n : Int) :
    (let tenths := n * 10 / 100000
     if 4 < tenths % 10 then tenths / 10 + 1 else tenths / 10) = halfUp.run [n, 100000]
```

### Sales tax: 6% on everything, county surtax on the first $5,000 of an item

- **Law:** s. 212.05(1)(a)1.a. (6 percent); s. 212.054(2)(b)1. ("The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax").
- **Says:** the tax is 6% of the price plus the surtax rate times the surtaxed amount, rounded once. The surtaxed amount is capped at $5,000 only for a single item of tangible property.
- **Why:** correctness statement. Three things go wrong in practice: capping the state tax too, capping services, and rounding the two taxes separately.
- **Limits:** whether goods count as "a single item" (sets, bulk sales) is a legal judgement made before calling the rule.

```lean
theorem salesTax_correct (p r s : Int) :
    Nearest (salesTax.run [p, r, s]) (p * 6000 + (if s = 1 then min p 500000 else p) * r) 100000
```

### State part plus county part equals what the customer paid

- **Law:** s. 212.054(4) requires the surtax to be accounted for separately.
- **Says:** the two parts sum to the collected tax, to the cent, and the county part is never negative.
- **Why:** two separately rounded taxes can add up to a cent more or less than the combined tax. Defining the county part as the remainder makes the books balance by construction; this proves it.

```lean
theorem salesTax_split (p r s : Int) (hp : 0 ≤ p) (hr : 0 ≤ r) :
    salesTaxState.run [p] + salesTaxCounty.run [p, r, s] = salesTax.run [p, r, s] ∧ 0 ≤ salesTaxCounty.run [p, r, s]
```

### The surtax on one item never exceeds the surtax on $5,000

- **Law:** s. 212.054(2)(b)1.
- **Says:** for a single item, the county part is at most $5,000 times the rate, plus one cent from rounding. In Miami-Dade (1%) that is $50.01.
- **Why:** the limit is the reason the rule has a flag, and a car or machine sale is where getting it wrong costs real money.

```lean
theorem surtax_cap (p r : Int) (hr : 0 ≤ r) :
    100000 * salesTaxCounty.run [p, r, 1] ≤ 500000 * r + 100000
```

### A higher price never means less tax

- **Law:** none; sanity property.
- **Says:** sales tax is non-decreasing in the price, including across the $5,000 limit.
- **Why:** the limit changes the slope of the tax; a coding error there would show up as a drop.

```lean
theorem salesTax_mono (p q r s : Int) (hr : 0 ≤ r) (h : p ≤ q) : salesTax.run [p, r, s] ≤ salesTax.run [q, r, s]
```

### Collection allowance: 2.5% of the first $1,200, so never more than $30

- **Law:** s. 212.12(1)(a).
- **Says:** the allowance is 2.5% of min(tax due, $1,200) to the nearest cent, and is at most $30.
- **Why:** the statute never states $30; Department of Revenue forms do. Deriving it checks both constants.
- **Limits:** conditional on electronic filing and payment on time, which the caller must know.

```lean
theorem allowance_correct (t : Int) :
    Nearest (collectionAllowance.run [t]) (min t 120000 * 2500) 100000 ∧ collectionAllowance.run [t] ≤ 3000
```

Supporting lemmas: `salesTax_eval`.


## Florida sales tax: use tax, cash rounding, special rates, receipts with tax included, and small fees

Source: [`proofs/TaxKernel/Florida/SalesMore.lean`](TaxKernel/Florida/SalesMore.lean)

Law: ch. 212, Fla. Stat. (use tax s. 212.05(1)(b) and 212.06(7); electricity s. 212.05(1)(e)1.c. and 203.01(1)(b)4.; machines s. 212.05(1)(h); mobile homes s. 212.05(1)(n); boats
s. 212.05(5); warranties s. 212.0506; remote sellers s. 212.0596; car surcharge s. 212.0606; late penalty and cash rounding s. 212.12), Rules 12A-15.010 to 12A-15.012 and 12A-16.002, F.A.C.
(divisors and surcharge), s. 403.718 and 403.7185 (tires, batteries), s. 376.70 (dry cleaning), s. 365.172 (prepaid wireless), and Rule 12C-2.005 with TIP 26C02-01 (leases of government land).
The ordinary sales tax, the surtax limit and the statutory rounding theorem are in `Sales.lean` and are reused here.

### Six different sections of the statute charge the same 6%, so one rule serves all of them

- **Law:** ss. 212.03(1)(a), 212.03(6)(a), 212.04(1)(b), 212.05(1)(b), 212.05(1)(i), 212.0506(2): "6 percent" in each.
- **Says:** for each of the five kinds of charge, the tax equals the ordinary sales tax with no $5,000 limit; and the use tax rate equals the sales tax rate.
- **Why:** each rate is cited on its own, so if the Legislature changes one of them (as it did for commercial rent) this theorem stops checking and shows which business is affected.
- **Limits:** whether a service is one of the taxable ones is decided before calling the rule.

```lean
theorem serviceTax_is_salesTax (p r k : Int) : serviceTax.run [p, r, k] = salesTax.run [p, r, 0] ∧ useRate.value = salesRate.value
```

### Services: 6% plus the surtax on every dollar

- **Law:** Rule 12A-15.004(2)(a): the surtax applies "without limitation" to services, warranties, transient accommodations, parking, docking and admissions.
- **Says:** the tax is the nearest cent to charge times (6% + surtax rate). The official example, a security service of $8,000 a month, bears surtax on all $8,000: in Miami-Dade $560.00, not the $530.00 that a $5,000 limit would give.
- **Why:** billing systems often apply the $5,000 limit to every invoice line. On an $8,000 service that loses $30 a month, which the seller then owes.

```lean
theorem serviceTax_correct (p r k : Int) : Nearest (serviceTax.run [p, r, k]) (p * (6000 + r)) 100000 ∧
    serviceTax.run [800000, 1000, 1] = 56000 ∧ salesTax.run [800000, 1000, 1] = 53000
```

### Use tax tops up the tax paid elsewhere to the Florida amount, and never refunds

- **Law:** s. 212.06(7): the dealer pays "an amount sufficient to make the tax paid in the other state ... and in this state equal to the amount imposed by this chapter"; no tax if the other tax is "equal to or greater".
- **Says:** tax paid elsewhere plus Florida use tax equals the larger of the two taxes. With nothing paid elsewhere, use tax equals sales tax.
- **Why:** crediting the rate instead of the amount, or refunding the excess of a higher-taxed state, are the two usual errors. Buying from an out-of-state seller never costs less tax than buying at home.
- **Limits:** the credit is set against state tax and surtax together, because both are "imposed by this chapter". No official example confirms this for the surtax part.

```lean
theorem useTax_tops_up (p r s c : Int) (hp : 0 ≤ p) (hr : 0 ≤ r) :
    c + useTax.run [p, r, s, c] = max c (salesTax.run [p, r, s]) ∧ useTax.run [p, r, s, 0] = salesTax.run [p, r, s] ∧ 0 ≤ useTax.run [p, r, s, c]
```

### Nickel rounding follows the statute's table digit by digit, for every amount

- **Law:** s. 212.12(10)(c)2.: "ends in 1 or 2 cents, it must be rounded down to zero"; "3 or 4 cents ... up to 5 cents"; "6 or 7 cents ... down to 5 cents"; "8 or 9 cents ... up to 10 cents"; "0 or 5 cents are not rounded".
- **Says:** the rule gives the statute's result for every amount, so in particular for all 100 endings of two digits (90 cents to $1.00 included); the result is a multiple of 5 and is never more than 2 cents away.
- **Why:** the kernel rounds with one division. This shows that it is the same as the five printed cases, and bounds what a till can be out per sale.

```lean
theorem cashTotal_table (t : Int) :
    cashTotal.run [t] = nickelSpec t ∧ cashTotal.run [t] % 5 = 0 ∧ t - 2 ≤ cashTotal.run [t] ∧ cashTotal.run [t] ≤ t + 2
```

### Rounding the change instead of the total comes to the same thing

- **Law:** s. 212.12(10)(c)5.: rounding "may apply to the amount of the transaction or to the amount of change tendered to the purchaser".
- **Says:** if the customer hands over an amount that is a multiple of 5 cents and covers the total, then what the seller keeps is the same under both methods.
- **Why:** the statute offers two methods and says nothing about them agreeing. They do, so the choice is not a way to gain a cent.
- **Limits:** false when the customer still pays with pennies; see `cashChange_pennies`.

```lean
theorem cashChange_agrees (t c : Int) (h5 : c % 5 = 0) (h : t ≤ c) : c - cashChange.run [t, c] = cashTotal.run [t]
```

### With pennies on the counter the two methods can differ by up to 4 cents

- **Law:** same.
- **Says:** for a total of $10.53, a customer who hands over $10.56 pays $10.51 if the change is rounded (3 cents become 5) but $10.55 if the total is rounded.
- **Why:** a counterexample to the general form of the previous theorem. A till should round the total whenever it accepts pennies. The gap is 4 cents here, and the theorem also shows that it is never more.

```lean
theorem cashChange_pennies (t c : Int) (h : t ≤ c) : (1056 - cashChange.run [1053, 1056] = 1051 ∧ cashTotal.run [1053] = 1055) ∧
    c - cashChange.run [t, c] - 4 ≤ cashTotal.run [t] ∧ cashTotal.run [t] ≤ c - cashChange.run [t, c] + 4
```

### Rounding favours neither side over the ten possible last digits

- **Law:** same table.
- **Says:** summed over ten totals that differ only in the last digit, the gains and losses cancel exactly.
- **Why:** a seller that rounds every sale should expect its cash to agree with its books on average, if last digits are evenly spread. The tax return uses the unrounded tax in any case.
- **Limits:** real prices are not evenly spread (prices ending in 99 cents are common).

```lean
theorem cashTotal_fair (t : Int) :
    ((List.range 10).map fun (i : Nat) => cashTotal.run [t * 10 + i] - (t * 10 + i)).sum = 0
```

### Both official examples of cash rounding

- **Law:** TIP 26A01-03, Examples 1 and 2.
- **Says:** $9.84 at 7% gives tax $0.69, total $10.53, cash $10.55; $7.55 at 7.5% gives tax $0.57, total $8.12, cash $8.10.
- **Why:** checks tax and rounding together against numbers printed by the Department of Revenue.

```lean
theorem cash_official : salesTax.run [984, 1000, 1] = 69 ∧ cashTotal.run [984 + 69] = 1055 ∧
    salesTax.run [755, 1500, 1] = 57 ∧ cashTotal.run [755 + 57] = 810
```

### A late sales tax return costs $50 or 10%, whichever is more; the $50 governs up to $500.04 of tax

- **Law:** s. 212.12(2)(a): "10 percent"; "may not be less than $50"; "only one penalty".
- **Says:** the penalty is the larger of $50 and the nearest cent to 10% of the tax, and it is exactly $50 when the tax is $500.04 or less.
- **Why:** the minimum can apply even when a late return shows no tax.
- **Limits:** after excluding mandatory settlements under s. 213.21(10) and any other reduction.
- **Covers:** FloridaSalesTaxLatePenalty

```lean
theorem salesLate_edge (x history : Int) : (∃ t, Nearest t (x * 10000) 100000 ∧ lateSalesPenalty.run [x, history] = max 5000 t) ∧
    (lateSalesPenalty.run [x, history] = 5000 ↔ x ≤ 50004) ∧ lateSalesPenalty.run [0, history] = 5000
```

### Hiding tax costs up to five times as much as paying it late

- **Law:** s. 212.12(2)(a) and (b).
- **Says:** for undisclosed tax the penalty reaches its 50% ceiling in the fifth 30-day period and stays there; for tax of $500 or more shown on a return it stays at 10% however late it is.
- **Why:** the two paragraphs are often merged. The month count matters only for tax that the return did not show.

```lean
theorem salesHidden_edge (x n history : Int) (hx : 0 ≤ x) (hn : 5 ≤ n) :
    Nearest (salesHidden.rule.run [x, n]) (x * 50000) 100000 ∧ salesHidden.rule.run [x, 1] ≤ lateSalesPenalty.run [x, history] ∧ salesHidden.rule.run [x, 1] ≤ salesHidden.rule.run [x, n]
```

### Receipts that include tax: taxable sales plus tax equals the receipts, exactly

- **Law:** Rules 12A-15.010(1)(a), 12A-15.011(1)(a), 12A-15.011(2)(a), 12A-15.012(2)(b) and (3)(b): "Divide the total gross receipts by the divisors"; "Subtract taxable sales from the total gross receipts".
- **Says:** for every row n of the table, receipts minus tax is the nearest cent to receipts ÷ divisor n. So taxable sales and tax always add up to the cash counted. Tax is never negative, never more than the receipts, and never falls when receipts grow.
- **Why:** conservation. Computing the tax as its own rounded percentage can leave the return a cent away from the till.
- **Limits:** one rounding per return. The rules do not say how to round; the official examples round taxable sales to the nearest cent.

```lean
theorem IncludedBy.correct (f : IncludedBy) (hd : ∀ i ∈ headItem f.items :: f.items.tail, 100000 ≤ i.value) (x y : Int) (hx : 0 ≤ x) (hy : x ≤ y) (n : Nat)
    (h : n < (headItem f.items :: f.items.tail).length) :
    Nearest (x - f.rule.run [x, n]) (x * 100000) ((headItem f.items :: f.items.tail)[n]).value ∧
    0 ≤ f.rule.run [x, n] ∧ f.rule.run [x, n] ≤ x ∧ f.rule.run [x, n] ≤ f.rule.run [y, n]
```

### The general theorem applies to all six kinds of receipts

- **Law:** Rules 12A-15.010, 12A-15.011 and 12A-15.012.
- **Says:** every table has nine rows and every divisor is above 1, so `IncludedBy.correct` holds for each of the six rules without further conditions.
- **Why:** a proof about "every table with divisors above 1" would be empty if the printed tables did not qualify.

```lean
theorem included_tables : ∀ f ∈ includedAll, (headItem f.items :: f.items.tail).length = 9 ∧ ∀ i ∈ headItem f.items :: f.items.tail, 100000 < i.value
```

### Amusement machine divisors are 1 + 4% + surtax; the alcohol divisors are 1 + the printed effective rate

- **Law:** s. 212.05(1)(h)1. (4 percent, and the rule that further divisors keep "the same mathematical relationship"); Rule 12A-15.012(2) and (3), which print a rate table and a divisor table.
- **Says:** in all nine rows the amusement divisor is 104% plus the surtax rate, and in all eighteen rows for alcohol the divisor equals one plus the effective rate printed elsewhere in the same rule. Bars and concession stands have the same divisors.
- **Why:** 54 printed numbers checked against each other. A misprint in the rule or a typing error here would show.

```lean
theorem divisor_tables :
    amusementDivisors.map (·.value) = [0, 250, 500, 750, 1000, 1250, 1500, 1750, 2000].map (100000 + amusementRate.value + ·) ∧
    packageDivisors.map (·.value) = packageRates.map (100000 + ·.value) ∧ mixedDivisors.map (·.value) = mixedRates.map (100000 + ·.value) ∧
    concessionDivisors.map (·.value) = mixedDivisors.map (·.value)
```

### "Highest divisor" for a mixed vending machine always means the one for other goods

- **Law:** Rule 12A-15.011(2)(c): "the highest divisor rate must be used" when an operator cannot account for each type of item.
- **Says:** in every county the divisor for other goods is above the one for food, so the tax computed with it is never lower.
- **Why:** lets the portal turn the rule into one plain instruction instead of a comparison.

```lean
theorem vending_highest (x : Int) (hx : 0 ≤ x) (n : Nat) (h : n < 9) : vendingFood.rule.run [x, n] ≤ vendingOther.rule.run [x, n]
```

### All seven official examples of tax included in receipts and of effective rates

- **Law:** GT-300015 (vending and amusement machines); Rule 12A-15.012(2)(a)2., (2)(b)2., (3)(a)2. and (3)(b)2.
- **Says:** $100 of vending receipts in a 1/2% county hold $6.42 of tax, and $95 (after $5 of exempt sales) hold $6.10; $100 of amusement receipts hold $4.31, of which $0.48 is surtax. On $2,000 the package store at 1 1/2% owes $155.20 if tax is not included and $144.02 if it is; the bar at 1% owes $150.20 or $139.71.
- **Why:** outside numbers, printed by the state, for four of the eight tables.

```lean
theorem included_official :
    vendingFood.rule.run [10000, 2] = 642 ∧ vendingFood.rule.run [10000 - 500, 2] = 610 ∧
    amusement.rule.run [10000, 2] = 431 ∧ halfUp.run [(10000 - 431) * 500, 100000] = 48 ∧
    packageTax.rule.run [200000, 6] = 15520 ∧ packageIncluded.rule.run [200000, 6] = 14402 ∧
    mixedTax.rule.run [200000, 4] = 15020 ∧ mixedIncluded.rule.run [200000, 4] = 13971
```

### Commercial electricity: 6.95% on the bill plus surtax, with the two published parts adding up

- **Law:** s. 203.0011: "a combined rate of 6.95 percent, which consists of the 4.35 percent and 2.6 percent"; Rule 12A-15.004(2)(c)2.: on a $6,700 bill "the first $5,000 ... is subject to the surtax".
- **Says:** 4.35% + 2.6% = 6.95% as printed; the tax is the nearest cent to 6.95% of the bill plus surtax on the surtaxed part; in the official $6,700 example the surtaxed part is $5,000 and $1,700 is not surtaxed.
- **Why:** rounding the two taxes separately, or taking 6% as for goods, are the likely errors on a utility bill.

```lean
theorem electricity_correct (p r : Int) : powerSales.value + powerGross.value = powerCombined.value ∧
    Nearest (electricity.run [p, r, 0]) (p * powerCombined.value + min p 500000 * r) 100000 ∧ min 670000 surtaxItemLimit.value = 500000 ∧ 670000 - min 670000 surtaxItemLimit.value = 170000
```

### What the conflict between statute and rule about electricity is worth

- **Law:** Rule 12A-15.004(2)(a) and (c)2. (limit applies to "electric power or energy") against s. 212.054(2)(b)2. ("the entire amount of the charge for utility services shall be subject to the surtax").
- **Says:** the two readings give the same tax up to a $5,000 bill. Above it, the statute's words cost more by the surtax on the excess, within a cent. On the official $6,700 bill in Miami-Dade that is $17.00.
- **Why:** the sources disagree, so the rule takes the reading as an input and this puts a price on the question.
- **Limits:** does not decide which reading is right. The passage in the statute is about bills that straddle a rate change.

```lean
theorem electricity_conflict (p r : Int) :
    (p ≤ 500000 → electricity.run [p, r, 1] = electricity.run [p, r, 0]) ∧
    (500000 ≤ p → (p - 500000) * r - 100000 < 100000 * (electricity.run [p, r, 1] - electricity.run [p, r, 0]) ∧
      100000 * (electricity.run [p, r, 1] - electricity.run [p, r, 0]) < (p - 500000) * r + 100000) ∧
    electricity.run [670000, 1000, 1] - electricity.run [670000, 1000, 0] = 1700
```

### A new mobile home bears half the state tax of other goods and the same surtax

- **Law:** s. 212.05(1)(n): "3 percent of the sales price"; s. 212.054(2)(b)1. ($5,000 limit).
- **Says:** the tax is the nearest cent to 3% of the price plus surtax on at most $5,000. Compared with the ordinary tax on one item of the same price it is lower by 3% of the price, within a cent.
- **Why:** only the state rate is halved. Halving the whole tax would lose half of the surtax.

```lean
theorem mobileHome_correct (p r : Int) : Nearest (mobileHome.run [p, r]) (p * 3000 + min p 500000 * r) 100000 ∧
    p * 3000 - 100000 < 100000 * (salesTax.run [p, r, 1] - mobileHome.run [p, r]) ∧ 100000 * (salesTax.run [p, r, 1] - mobileHome.run [p, r]) < p * 3000 + 100000
```

### The boat limits: tax follows the ordinary rule until it reaches $18,000 (sale) or $60,000 (repair)

- **Law:** s. 212.05(5): "the maximum amount of tax imposed under this chapter and collected on each sale or use of a boat in this state may not exceed $18,000 and on each repair ... $60,000".
- **Says:** the tax is the smaller of the ordinary tax on one item and the limit, and it never falls when the price rises.
- **Why:** the limit covers "tax imposed under this chapter", which includes the county surtax, so the surtax is not added on top of $18,000.
- **Limits:** the sale or use amount assumes no like tax was paid elsewhere under s. 212.06(7). For a repair the surtax is taken on the first $5,000, as the research record reads the law; no official example was found. The two readings differ only below the limit.

```lean
theorem boatTax_correct (p q r k : Int) (hr : 0 ≤ r) (h : p ≤ q) :
    (∃ t, Nearest t (p * 6000 + min p 500000 * r) 100000 ∧ boatTax.run [p, r, k] = min t (if k = 0 then 1800000 else 6000000)) ∧ boatTax.run [p, r, k] ≤ boatTax.run [q, r, k]
```

### Where the boat limits start for a full-price base: $299,166.59 in Miami-Dade, $299,999.92 without surtax

- **Law:** same.
- **Says:** on sales and repairs without mileage proration, with a 1% surtax the sale limit is reached at a price of $299,166.59 and the repair limit at $999,166.59; with no surtax the sale limit is reached at $299,999.92.
- **Why:** the often quoted "$300,000" is right only where there is no surtax. In Miami-Dade the $50 of surtax uses up part of the limit, so it binds $833.33 earlier.

```lean
theorem boatTax_binds (p : Int) :
    (boatTax.run [p, 1000, 0] = 1800000 ↔ 29916659 ≤ p) ∧ (boatTax.run [p, 1000, 1] = 6000000 ↔ 99916659 ≤ p) ∧ (boatTax.run [p, 0, 0] = 1800000 ↔ 29999992 ≤ p)
```

### Commercial rent is free of state sales tax and surtax from October 1, 2025

- **Law:** TIP 25A01-04: "no state sales tax or discretionary sales surtax applies to rent or license fees for rental or occupancy periods beginning on or after October 1, 2025".
- **Says:** for occupancy from that date the tax is zero for every rent and every surtax rate. For the months just before, it is the nearest cent to rent times (2% + surtax): $300.00 on $10,000 in Miami-Dade.
- **Why:** the Department's own guide GT-300015, still online, describes the 2% tax as current, and many calculators charge it. A landlord who collects it now is charging a tax that does not exist.
- **Limits:** the period is an input; the portal must ask for the occupancy month, not the payment date.

```lean
theorem commercialRent_zero (x r : Int) : commercialRent.run [x, r, 0] = 0 ∧ Nearest (commercialRent.run [x, r, 1]) (x * (2000 + r)) 100000 ∧ commercialRent.run [1000000, 1000, 1] = 30000
```

### Remote sellers must register with physical presence or qualifying sales above $100,000

- **Law:** s. 212.0596(1)(b): taxable remote sales in the previous calendar year "exceeded $100,000"; s. 212.05965(4)(b)1.: "A marketplace seller who has a physical presence in this state shall register", 2.: only "sales made outside of a marketplace" count.
- **Says:** the answer is 1 exactly when the seller has a physical presence or its prior calendar year’s taxable remote sales outside the marketplace are above $100,000.00, and 0 otherwise. With a warehouse in Florida and $50,000 of sales the answer is 1.
- **Why:** "exceeded" and "at least" differ by one cent, and a threshold test is the easiest place to write the wrong comparison. The earlier version told a seller with a Florida warehouse that it need not register.
- **Limits:** the user determines physical presence. Provider certification affects collection under s. 212.05965(4)(a). Actual collection does not decide which sales count toward registration.

```lean
theorem remoteSeller_correct (x p : Int) : (remoteSeller.run [x, p] = 1 ↔ p = 1 ∨ 10000000 < x) ∧ (remoteSeller.run [x, p] = 0 ↔ p ≠ 1 ∧ x ≤ 10000000) ∧ remoteSeller.run [5000000, 1] = 1
```

### Where the car is rented and evidence of the first thirty days

- **Law:** Rule 12A-16.002(5)(a)-(b), F.A.C.
- **Says:** outside Florida the normal amount applies only for a term of at least twelve months with Florida papers and no documentary rebuttal. Otherwise it is zero.
- **Why:** bringing a short rental into Florida is insufficient, and collecting on all long rentals misses documented continuous use elsewhere.
- **Limits:** the rental record supplies calendar months separately from elapsed minutes. That the paragraph also covers shared cars and members of a car-sharing service is our reading; proofs/AMBIGUITIES.md has the other one.

```lean
theorem carSurcharge_location (m k a o y f e : Int) :
    carSurcharge.run [m,k,a,o,y,f,e] =
      if o = 1 then (if y = 1 then (if f = 1 then (if e = 1 then 0 else carSurcharge.run [m,k,a,0,0,0,0]) else 0) else 0)
      else carSurcharge.run [m,k,a,0,0,0,0]
```

### Rental car surcharge: so much per started 24 hours, for at most 30 days

- **Law:** s. 212.0606(2) ("$2 per day or any part of a day", "only the first 30 days"), (3) ($1, same limit); Rule 12A-16.002(1)(b) ("day" means 24 consecutive hours).
- **Says:** with d the number of started 24-hour days, a rental company charges $2 × min(d, 30) and a peer-to-peer program half of that; so at most $60.00 and $30.00. The statute's special $1 for a peer-to-peer use under 24 hours is what the daily formula gives anyway.
- **Why:** counting calendar dates instead of 24-hour periods overcharges overnight rentals: 6 p.m. to 9 a.m. is one day, not two.

```lean
theorem carSurcharge_correct (m a : Int) (hm : 1 ≤ m) :
    ∃ d, Ceil d m 1440 ∧ carSurcharge.run [m, 0, a, 0, 0, 0, 0] = 200 * min d 30 ∧ carSurcharge.run [m, 1, a, 0, 0, 0, 0] = 100 * min d 30 ∧ carSurcharge.run [m, 0, a, 0, 0, 0, 0] = 2 * carSurcharge.run [m, 1, a, 0, 0, 0, 0] ∧
      carSurcharge.run [m, 0, a, 0, 0, 0, 0] ≤ 6000 ∧ (m < 1440 → carSurcharge.run [m, 1, a, 0, 0, 0, 0] = 100)
```

### A car-sharing member pays $1 for 23 hours 59 minutes, $2 for 24 hours and $4 one minute later

- **Law:** s. 212.0606(4): under 24 hours "$1 per usage"; "24 hours or more" "$2 per day or any part of a day".
- **Says:** under 24 hours the surcharge is $1; from 24 hours it is $2 for each started day, and it is always at least what a peer-to-peer rental would pay. The 30-day limit is not in subsection (4), so a member's 31-day use costs $62.00 where a rental company's customer pays $60.00.
- **Why:** the step at 24 hours doubles or quadruples the charge, and the missing limit is easy to add by habit.
- **Limits:** subsection (4) says "as provided in subsection (2)", which could be read to bring in the 30-day limit. The rule follows Rule 12A-16.002(4)(b), which states no limit.

```lean
theorem carSurcharge_member (m : Int) (hm : 1 ≤ m) :
    (m < 1440 → carSurcharge.run [m, 2, 0, 0, 0, 0, 0] = 100) ∧ (1440 ≤ m → ∃ d, Ceil d m 1440 ∧ carSurcharge.run [m, 2, 0, 0, 0, 0, 0] = 200 * d) ∧ carSurcharge.run [m, 1, 0, 0, 0, 0, 0] ≤ carSurcharge.run [m, 2, 0, 0, 0, 0, 0] ∧
    carSurcharge.run [1439, 2, 0, 0, 0, 0, 0] = 100 ∧ carSurcharge.run [1440, 2, 0, 0, 0, 0, 0] = 200 ∧ carSurcharge.run [1441, 2, 0, 0, 0, 0, 0] = 400 ∧ carSurcharge.run [31 * 1440, 2, 0, 0, 0, 0, 0] = 6200 ∧ carSurcharge.run [31 * 1440, 0, 0, 0, 0, 0, 0] = 6000
```

### Airport pickup cancels the member surcharge and leaves the other two schedules unchanged

- **Law:** s. 212.0606(4): "The surcharge imposed under this subsection does not apply to the lease, rental, or use of a motor vehicle from a location owned, operated, or leased by or for the benefit of an airport or airport authority."
- **Says:** for a member the surcharge at an airport location is zero for every length of use, for example two hours. For in-state rentals with consideration, airport pickup leaves the rental-company and peer-to-peer calculations unchanged.
- **Why:** the exception says "under this subsection", which is the one about car-sharing members. The earlier version charged the member $1.00.

```lean
theorem carSurcharge_airport (m a : Int) : carSurcharge.run [m, 2, 1, 0, 0, 0, 0] = 0 ∧ carSurcharge.run [120, 2, 1, 0, 0, 0, 0] = 0 ∧ carSurcharge.run [m, 0, a, 0, 0, 0, 0] = carSurcharge.run [m, 0, 0, 0, 0, 0, 0] ∧
    carSurcharge.run [m, 1, a, 0, 0, 0, 0] = carSurcharge.run [m, 1, 0, 0, 0, 0, 0]
```

### The three per-item fees are exact: $1.00 a tire, $1.50 a battery, 40 cents a prepaid sale

- **Law:** ss. 403.718(1), 403.7185(1), 365.172(8)(f) and (9)(a).
- **Says:** for every count the fee is the count times 100, 150 or 40 cents, with no rounding, so charging per sale or per month gives the same total. A battery that bore the pollutants tax before is not counted: s. 403.7185(1), "the fee shall not be imposed on any battery which has previously been taxed pursuant to s. 206.9935(2)". One such battery owes nothing.
- **Why:** the general per-unit theorem only promises the nearest cent. Here nothing is ever rounded. The earlier version charged $1.50 again on a battery taxed before.

```lean
theorem itemFees_exact (n t : Int) : tires.rule.run [n] = 100 * n ∧ batteries.run [n, t] = 150 * max 0 (n - t) ∧ wireless.rule.run [n] = 40 * n ∧ batteries.run [1, 1] = 0
```

### Paying the lease tax early saves 4, 3, 2, 1 or 0 percent, and waiting never saves money

- **Law:** Rule 12C-2.005(1)(a)3.: "4% during January and February; 3% during March; 2% during April; 1% during May; No discount during June", each "when the return and payment are postmarked or delivered to the Department on or before the last day of the month".
- **Says:** the amount to pay is the tax less the nearest cent to 4, 3, 2, 1 or 0 percent of it, by the later of the two months, and it never falls from one period to the next. $100.00 paid in May with a return filed in June has no discount.
- **Why:** the discount comes off the tax after the $60 test, which the rule makes "before discount". A tax of $60.00 paid in January is $57.60 and still due.

```lean
theorem leaseholdPayment_correct (x : Int) (hx : 0 ≤ x) (p r : Int) (n : Nat) (h : n < 5) (hn : max p r = n) :
    Nearest (x - leaseholdPayment.run [x, p, r]) (x * ((4 - n) * 1000)) 100000 ∧ (n < 4 → leaseholdPayment.run [x, p, r] ≤ leaseholdPayment.run [x, n + 1, n + 1]) ∧
    leaseholdPayment.run [6000, 0, 0] = 5760 ∧ leaseholdPayment.run [10000, 3, 4] = 10000 ∧ leaseholdPayment.run [10000, 3, 3] = 9900
```

### All 100 published lease factors are the present value of $1 a year at 4.75%

- **Law:** Rule 12C-2.010(1)(a)4.: factors "are based on the Federal Reserve discount rate - Atlanta - on the last business day of the preceding year, plus one percent"; TIP 26C02-01 prints 100 of them for 2026.
- **Says:** for every n from 1 to 100, the printed factor equals 1/1.0475 + 1/1.0475² + ... + 1/1.0475ⁿ, rounded half up to four decimals. The arithmetic is exact, with whole numbers of up to 260 digits.
- **Why:** the table is copied by hand into this file. Recomputing all of it from the one interest rate in its heading rules out both a copying error and a printing error.

```lean
theorem leaseFactors_present_value :
    valuationRate.value = 4750 ∧ 419 * 100000 = 400 * (100000 + valuationRate.value) ∧ leaseFactors.length = 100 ∧
    leaseFactors.map (·.value) = (annuityRows 100 0 1 1).map fourDecimals
```

### Lease value: rent times the factor for the years remaining

- **Law:** Rule 12C-2.010(1)(a): value is found "by valuing the lease payments for the remaining term of the lease".
- **Says:** for a lease with n + 1 years left (n from 0 to 99), the value is the nearest cent to yearly rent times printed factor number n + 1.
- **Why:** reading a table of 100 lines one line off is the likely error; the theorem ties the years to the line.

```lean
theorem leaseholdValue_correct (x : Int) (n : Nat) (h : n < (headItem leaseFactors :: leaseFactors.tail).length) :
    Nearest (leaseholdValue.run [x, 1 + n]) (x * ((headItem leaseFactors :: leaseFactors.tail)[n]).value) 100000
```

### The $60 minimum is a cliff: $59.99 of tax is forgiven, $60.00 is due in full

- **Law:** Rule 12C-2.005(1)(b): "When the tax due, before discount, is less than $60 ... no tax is due."; Rule 12C-2.010(1)(a)6.: in a final period of less than a year "the tax apportioned based on the number of months during the year that the lease is in effect".
- **Says:** let k be the months of the lease in the year if this is its last one, and 12 otherwise. The tax is the nearest cent to 0.5 mill of the value times k / 12 if that reaches $60.00, and otherwise zero. For a whole year that happens at a value of $119,990.00. A rent of $400,000 with six months left bears $95.47, not $190.94; a rent of $200,000 with six months left would bear $47.74, so nothing is due.
- **Why:** it is a threshold, not an exemption. One more dollar of rent can turn a zero bill into $60. The earlier version charged a whole year for a lease that ends in June.
- **Limits:** two readings are assumptions. The $60 test is applied to the tax for the months, and to the tax rounded to the cent: at a value of $119,990.43 the exact tax is $59.9952, and the rule charges $60.00. The text says only "the tax due".

```lean
theorem leaseholdTax_cliff (x y m k : Int) (hk : k = if y = 1 then m else 12) :
    (leaseholdTax.run [x, y, m] = 0 ∨ 6000 ≤ leaseholdTax.run [x, y, m]) ∧
    (12 * 11999000 ≤ leaseholdValue.run [x, y] * k → Nearest (leaseholdTax.run [x, y, m]) (leaseholdValue.run [x, y] * k * 50) (12 * 100000)) ∧
    (leaseholdValue.run [x, y] * k < 12 * 11999000 → leaseholdTax.run [x, y, m] = 0) ∧ leaseholdTax.run [20000000, 1, 6] = 0 ∧ leaseholdTax.run [40000000, 1, 6] = 9547 ∧ leaseholdTax.run [40000000, 1, 12] = 19094
```

### Each table of divisors and rates belongs to its own kind of business, and dry-cleaning is taxed at 2%

- **Law:** Rules 12A-15.010(1)(b), 12A-15.011(1)(b) and (2)(b), 12A-15.012(2) and (3), F.A.C., rows "1%"; s. 212.12(2)(b); s. 376.70(1) ("2 percent").
- **Says:** worked amounts on $1,000.00, written from the printed 1% rows and not from the constants. Tax contained in the receipts: $47.62 for amusement machines (divisor 1.050), $67.69 for vended food (1.0726), $69.68 for other vended goods (1.0749), $69.85 for concession stands (1.0751), $68.03 for package stores (1.0730) and $69.85 for bars (1.0751). Tax added to the receipts: $73.00 for package stores and $75.10 for bars. Dry-cleaning tax: $20.00. Undisclosed sales tax: $100 for one period, $500 for seven.
- **Why:** these rules share proofs that hold for any table. They would accept a snack machine computed with the divisor of a slot machine. The need was found by planting such faults (bench/mutation).

```lean
theorem salesMore_rates :
    amusement.rule.run [100000, 4] = 4762 ∧ vendingFood.rule.run [100000, 4] = 6769 ∧ vendingOther.rule.run [100000, 4] = 6968 ∧ concession.rule.run [100000, 4] = 6985 ∧
    packageIncluded.rule.run [100000, 4] = 6803 ∧ mixedIncluded.rule.run [100000, 4] = 6985 ∧ packageTax.rule.run [100000, 4] = 7300 ∧ mixedTax.rule.run [100000, 4] = 7510 ∧ dryCleaning.rule.run [100000] = 2000 ∧
    ([1, 7].map fun p => salesHidden.rule.run [100000, p]) = [10000, 50000]
```

### Official example: a $7,500 vehicle bought in Alabama and brought to Florida owes $250

- **Law:** Rule 12A-15.0035(5)(d)2., Fla. Admin. Code (florida/rules/12A-15.0035.txt): "The amount of tax due prior to deducting the like tax paid in Alabama is $475 [($7,500 x .06) + ($5,000 x .005)]", "A credit of $225 tax paid in Alabama will be allowed", "The purchaser is required to pay $250 in tax and surtax due".
- **Says:** with a price of $7,500, a county surtax of one half percent and $225 paid to Alabama, the tax before the credit is $475 and the use tax is $250.
- **Why:** the inputs and both results are copied from the rule. The example shows two things at once: the surtax stops at $5,000, and Alabama's local tax counts toward the credit although it is larger than the Florida surtax.
- **Limits:** the vehicle came to Florida within 6 months. After 6 months the rule presumes that it was not bought for use here.

```lean
theorem useTax_official : salesTax.run [750000, 500, 1] = 47500 ∧ useTax.run [750000, 500, 1, 22500] = 25000
```

Supporting lemmas: `serviceTax_eval`, `IncludedBy.eval`, `included_le`, `electricity_eval`, `boatTax_eval`, `carSurcharge_outside_examples`, `leaseholdValue_eval`.


## Florida taxes on communications, utilities, fuel and surplus lines insurance

Source: [`proofs/TaxKernel/Florida/Utilities.lean`](TaxKernel/Florida/Utilities.lean)

Law: ss. 202.12, 202.16(3) and 203.01, Fla. Stat. (communications services and gross receipts), TIPs 25B06-01 and 26B06-01 (gas index prices), ch. 206 with the Department of Revenue's fuel rate
charts for 2026 and 2027, and s. 626.932 (surplus lines insurance). The local communications rate is an input; the Miami-Dade table belongs to `MiamiDade/`.

### The published communications rates, 7.44% and 11.44%, are the sums of their statutory parts

- **Law:** s. 202.12(1)(a) 4.92 percent, s. 203.01(1)(b)3. 0.15 percent, s. 203.01(1)(b)2. 2.37 percent; s. 202.12(1)(b) 9.07 percent.
- **Says:** 4.92 + 0.15 + 2.37 = 7.44, as printed in guide GT-300015; 9.07 + 2.37 = 11.44, as printed in form DR-700019; and a home landline bears 2.37% only.
- **Why:** the parts sit in two chapters. The 0.15% does not apply to satellite, which is easy to miss because the 2.37% does.

```lean
theorem communications_rates :
    communications.items.map Item.value = [cstPrinted.value, cstGross.value, cstSatellitePrinted.value] ∧ (∀ i ∈ communications.items, 0 ≤ i.value)
```

### State communications tax: the printed total rate times the charge, to the nearest cent

- **Law:** s. 202.12(1), s. 203.01(1)(b); s. 202.16(3)(a) ("rounds up to the next cent whenever the third decimal place is greater than four").
- **Says:** for the three kinds of service the tax is the nearest cent to 7.44%, 2.37% and 11.44% of the charge.
- **Why:** correctness against the published totals. The statute's rounding wording is the sales tax one, already proved equal to half-up rounding (`statutory_rounding`).

```lean
theorem communications_correct (x : Int) : Nearest (communications.rule.run [x, 0]) (x * 7440) 100000 ∧ Nearest (communications.rule.run [x, 1]) (x * 2370) 100000 ∧
    Nearest (communications.rule.run [x, 2]) (x * 11440) 100000
```

### The three allowed ways of rounding the state part can differ by one cent, never more

- **Law:** s. 202.16(3)(c): a dealer may round (1) the combined taxes, (2) the s. 202.12 tax and the gross receipts taxes separately, or (3) the 5.07% and the 2.37% separately.
- **Says:** methods 2 and 3 are each within one cent of method 1, which the kernel uses. Both directions occur: on a charge of $0.31 the methods give 2, 3 and 3 cents, on $0.48 they give 4, 3 and 3.
- **Why:** two correct phone bills for the same service can differ by a cent. An auditor comparing a carrier's bill with this kernel must allow for that.

```lean
theorem communications_methods (x : Int) :
    let m1 := communications.rule.run [x, 0]
    let m2 := halfUp.run [x * 4920, 100000] + halfUp.run [x * (150 + 2370), 100000]
    let m3 := halfUp.run [x * (4920 + 150), 100000] + halfUp.run [x * 2370, 100000]
    (m1 - 1 ≤ m2 ∧ m2 ≤ m1 + 1) ∧ (m1 - 1 ≤ m3 ∧ m3 ≤ m1 + 1) ∧ (x = 31 → m1 = 2 ∧ m2 = 3 ∧ m3 = 3) ∧ (x = 48 → m1 = 4 ∧ m2 = 3 ∧ m3 = 3)
```

### Local tax: its own rate, its own rounding

- **Law:** s. 202.16(3)(b): the algorithm "must be applied to the local communications services tax ... separately".
- **Says:** the local tax is the nearest cent to charge times local rate, never negative. Rounding one combined rate would be wrong: at a local rate of 5.72%, a charge of $0.48 bears 4 cents of state tax and 3 cents of local tax, but one combined rate of 13.16% gives 6 cents.
- **Why:** a single combined percentage is what most invoicing software stores. The law forbids it here.
- **Limits:** a seller may round item by item, but then the invoice must show at least the tax on its total; see `localCommunications_invoice`.

```lean
theorem localCommunications_correct (x r : Int) (hx : 0 ≤ x) (hr : 0 ≤ r) : Nearest (localCommunications.run [x, r]) (x * r) 100000 ∧ 0 ≤ localCommunications.run [x, r] ∧
    communications.rule.run [48, 0] + localCommunications.run [48, 5720] = 7 ∧ halfUp.run [48 * (7440 + 5720), 100000] = 6
```

### Ten small charges cannot escape the tax by rounding each one down

- **Law:** s. 202.16(3)(d): "The aggregate tax amount for all items on the invoice must equal at least the result that would have been obtained if the rounding algorithm had been applied to the aggregate tax amount computed on all taxable items on the invoice."
- **Says:** at a local rate of 5.72%, one charge of $0.08 gives no tax, so ten of them rounded one by one give nothing. The invoice of $0.80 bears 5 cents. Ten charges of $0.10 give 10 cents one by one, and 6 cents on the total of $1.00; there the higher amount is allowed.
- **Why:** the rule spoke of one charge only. A seller who adds up its answers for the items would bill less than the law's minimum.
- **Covers:** FloridaLocalCommunicationsTax

```lean
theorem localCommunications_invoice : 10 * localCommunications.run [8, 5720] = 0 ∧ localCommunications.run [80, 5720] = 5 ∧ 10 * localCommunications.run [10, 5720] = 10 ∧ localCommunications.run [100, 5720] = 6
```

### Gas: thousands of cubic feet times index price times 2.5%, rounded once

- **Law:** s. 203.01(1)(e)1.: "dividing the number of cubic feet delivered by 1,000, multiplying the resulting number by the index price, and applying the rate"; prices in TIPs 25B06-01 and 26B06-01R.
- **Says:** the tax is the nearest cent to cubic feet × index price × 2.5% ÷ 1,000, with the price of the customer's class and the period of the bill. 250,000 cubic feet for a shop cost $73.81 of tax before July 1, 2026 and $76.19 from then on.
- **Why:** dividing by 1,000 first in whole numbers would drop up to 999 cubic feet per bill. The law does not say how to round; the kernel rounds once, to the nearest cent.
- **Limits:** covers bills dated July 2025 to June 2027. The first notice for 2026-27 had a mislabelled table and was replaced by the revised one used here.

```lean
theorem gasIndex_correct (q : Int) :
    Nearest (gasIndex.run [q, 1, 0]) (q * 1181 * 2500) (1000 * 100000) ∧ Nearest (gasIndex.run [q, 1, 1]) (q * 1219 * 2500) (1000 * 100000) ∧
    Nearest (gasIndex.run [q, 0, 1]) (q * 2548 * 2500) (1000 * 100000) ∧ Nearest (gasIndex.run [q, 2, 1]) (q * 694 * 2500) (1000 * 100000) ∧
    gasIndex.run [250000, 1, 0] = 7381 ∧ gasIndex.run [250000, 1, 1] = 7619
```

### On July 1, 2026 the gas tax rose for business customers and fell for households

- **Law:** TIPs 25B06-01 and 26B06-01R.
- **Says:** for the same volume, commercial and industrial customers never bear less tax in the new period, and residential customers never more.
- **Why:** the direction of a yearly update is a cheap check against swapping two columns or two years. The Department itself had to reissue the 2026 notice because of a mislabelled table.

```lean
theorem gasIndex_change (q : Int) (hq : 0 ≤ q) :
    gasIndex.run [q, 1, 0] ≤ gasIndex.run [q, 1, 1] ∧ gasIndex.run [q, 2, 0] ≤ gasIndex.run [q, 2, 1] ∧ gasIndex.run [q, 0, 1] ≤ gasIndex.run [q, 0, 0]
```

### The parts of the fuel tax add up to every printed total

- **Law:** Department of Revenue, 2026 Fuel Tax Rates, Exhibits A and B; TIP 26B05-04 for 2027; ss. 206.41 and 206.87.
- **Says:** for gasoline in Miami-Dade the seven parts sum to $0.42025 a gallon in 2026 and $0.43025 in 2027; for diesel the five parts sum to $0.389 and $0.399. The parts are taken from two different exhibits: the state's 4 and 18 cents from one, the county items from the other.
- **Why:** twenty-four printed components against four printed totals. An error in any one of them, or in the unit (0.125 cents is $0.00125), breaks the sum.

```lean
theorem fuel_totals : fuel.items.map Item.value = [gasolineTotal26.value, dieselTotal26.value, gasolineTotal27.value, dieselTotal27.value] ∧ (∀ i ∈ fuel.items, 0 ≤ i.value)
```

### Fuel tax: gallons times the printed total rate, to the nearest cent

- **Law:** same; the law does not say how to round the final amount.
- **Says:** with gallons counted in hundredths, the tax is the nearest cent to gallons × $0.42025, $0.389, $0.43025 or $0.399. For 1,000 gallons that is $420.25, $389.00, $430.25 and $399.00.
- **Why:** rates with five decimals are the reason for holding unit rates in millionths of a dollar. Rounding the gasoline rate to 42 cents would lose $2.50 on every 10,000 gallons.

```lean
theorem fuel_correct (g : Int) :
    Nearest (fuel.rule.run [g, 0]) (g * 420250) 1000000 ∧ Nearest (fuel.rule.run [g, 1]) (g * 389000) 1000000 ∧
    Nearest (fuel.rule.run [g, 2]) (g * 430250) 1000000 ∧ Nearest (fuel.rule.run [g, 3]) (g * 399000) 1000000 ∧
    [0, 1, 2, 3].map (fun k => fuel.rule.run [100000, k]) = [42025, 38900, 43025, 39900]
```

### Both fuels go up by exactly one cent a gallon on January 1, 2027

- **Law:** TIP 26B05-04: state rate "from 22 cents per gallon to 22.6 cents", SCETS "from 9.9 cents per gallon to 10.3 cents", diesel total "from 38.9 cents per gallon to 39.9 cents".
- **Says:** the 2027 rate is the 2026 rate plus $0.01 for gasoline and for diesel, and gasoline in Miami-Dade costs 3.125 cents a gallon more in tax than diesel in both years.
- **Why:** compares two yearly charts through the text of the notice between them. The 3.125 cents are the county's extra 3 cents and the inspection fee, neither of which applies to diesel.

```lean
theorem fuel_change : gasoline27.value = gasoline26.value + 10000 ∧ diesel27.value = diesel26.value + 10000 ∧
    gasoline26.value - diesel26.value = 31250 ∧ gasoline27.value - diesel27.value = 31250
```

### The surplus lines service fee follows the set rate and stops at 0.3%

- **Law:** s. 626.921(3)(f): "a service fee of up to 0.3 percent, as determined by the office, of the total gross premium".
- **Says:** up to 0.3% the fee is the nearest cent to premium times rate; above that it is the fee at 0.3%. Tax and fee together never exceed 5.24% of the premium by more than a cent.
- **Why:** gives a business a ceiling to check its broker's invoice against. On a $50,000 policy the two charges cannot exceed $2,620.00.
- **Limits:** the fee rate in force in 2026 was not confirmed from an official source, so it is an input.

```lean
theorem surplusFee_correct (x r : Int) (hx : 0 ≤ x) :
    (r ≤ 300 → Nearest (surplusFee.run [x, r]) (x * r) 100000) ∧ (300 ≤ r → surplusFee.run [x, r] = surplusFee.run [x, 300]) ∧
    100000 * (surplusLines.rule.run [x] + surplusFee.run [x, r]) ≤ x * 5240 + 100000 ∧ surplusLines.rule.run [5000000] + surplusFee.run [5000000, 300] = 262000
```

### The gross receipts tax is 2.5% and the surplus lines tax 4.94%

- **Law:** s. 203.01(1)(b)1. ("2.5 percent"); s. 626.932(1) ("4.94 percent"), quoted at the constants.
- **Says:** worked amounts, written from the words of the law and not from the constants: on $1,000.00 the taxes are $25.00 and $49.40.
- **Why:** both rules share a proof that holds for any rate. It would accept the electricity tax at 9.07%, the state rate for satellite television. The need was found by planting that fault (bench/mutation).

```lean
theorem utility_flat_rates : grossReceipts.rule.run [100000] = 2500 ∧ surplusLines.rule.run [100000] = 4940
```

### Fuel tax on 50,000 gallons in 2026 and 2027: printed state amount plus county parts we added

- **Law:** Department of Revenue, 2026 Fuel Tax Rates, Exhibit I (florida/pubs/fuel_2026_chart.txt), and the same exhibit for 2027 in TIP 26B05-04 (florida/pubs/TIP_26B05-04.txt): "Gallons 50,000 50,000", "State Fuel Tax Rate $0.38025 $0.220", "Fuel Tax Paid $19,012.50 $11,000.00"; for 2027 "$0.39025 $0.226" and "$19,512.50 $11,300.00".
- **Says:** for 50,000 gallons our tax is the printed amount plus exactly the parts that the printed rate leaves out. For gasoline in Miami-Dade those are the ninth cent and the additional local option tax, 1 + 3 cents a gallon. For diesel they are the ninth cent, the local option tax and the enhanced transportation tax: 16.9 cents in 2026 and 17.3 cents in 2027.
- **Why:** the state prints the product of gallons and rate for a large delivery, so this checks the unit (hundredths of a gallon, millionths of a dollar) against an outside amount.
- **Limits:** the example is about the state's part and says so ("Total does not include local option taxes above the statewide minimum"). The county parts come from Exhibits A and B. The published example checks the state amount. A shared error in the rule’s county rate and the added county amount would pass.

```lean
theorem fuel_official :
    fuel.rule.run [5000000, 0] = 1901250 + 50000 * (1 + 3) ∧ fuel.rule.run [5000000, 1] = 1100000 + 50000 * (10 + 60 + 99) / 10 ∧
    fuel.rule.run [5000000, 2] = 1951250 + 50000 * (1 + 3) ∧ fuel.rule.run [5000000, 3] = 1130000 + 50000 * (10 + 60 + 103) / 10
```

### Official example: $1,113.09 of local communications tax at 1.10% and at 2.10%

- **Law:** Instructions for Form DR-700016 (miami-dade/pubs/DR-700016N_2027.txt), Examples 1 and 2: "$1,113.09 divided by 0.0110 = $101,190.00" and "$1,113.09 divided by 0.0210 = $53,004.29".
- **Says:** the rule gives $1,113.09 on sales of $101,190.00 at 1.10%, and the same $1,113.09 on sales of $53,004.29 at 2.10%.
- **Why:** the state computes the sales from the tax. Running the rule on these sales must lead back to the tax, to the cent.

```lean
theorem localCommunications_official : localCommunications.run [10119000, 1100] = 111309 ∧ localCommunications.run [5300429, 2100] = 111309
```

Supporting lemmas: `gasIndex_eval`.


## Miami-Dade County Local Business Tax receipt

Source: [`proofs/TaxKernel/MiamiDade/BusinessTax.lean`](TaxKernel/MiamiDade/BusinessTax.lean)

Law: Miami-Dade County Code ch. 8A (not readable, bot challenge); ch. 205, Fla. Stat. for penalties and the transfer fee.

**The only complete fee schedule that could be opened is from 2012**: "Current Business Fees", appendix E of a draft report to the Citizens' Independent Transportation Trust, February 2012.
Search excerpts of the current Tax Collector pages show the same amounts for about ten categories, and the report says the rates had not changed since 1996, but the current schedule itself was not
read. Every amount below must be confirmed before use.

The schedule prints two prices, "City" and "Unincorp.": the first for a business inside a municipality (which needs that municipality's own receipt as well), the second in the unincorporated area.
The printed amounts already contain the 50% additional tax. Six headings have no amount in the archived copy (coin operated machines, communications, entertainment / fitness, finance /
investment / holding companies, liquefied petroleum gas, professionals) and are left out rather than guessed.

The 91 categories use only twelve different tariffs. The tariffs carry the quotes. The table that assigns a tariff to each category was read from the archived text by a script and compared with the
research record, which had been typed in separately; the two agreed on all 91.

### The receipt costs a fixed amount up to the printed size, then exactly the printed step for each further unit, for all 91 categories

- **Law:** 2012 schedule, for example "$45.00 $75.00 1 to 10 emp." and "$4.50 $7.50 Each add'l emp."; for contractors "$3.00 $5.00 Each add'l emp."
- **Says:** the receipt depends on one count, which `receiptSize` picks: rooms or spaces for lodging and mobile home parks, additional employees for dealers in intangible property, and otherwise the general count. `printedSteps` is a copy of the size column of the schedule. For each category one more unit changes nothing while the size is below the printed number. From there on it adds the printed city amount inside a municipality and the printed amount for the unincorporated area elsewhere.
- **Why:** the edge is the tenth employee, not the eleventh or the ninth. The steps are compared with the print by the name of the category: a contractor in a city who hires an eleventh employee pays $3.00 more and not the $4.50 of an office. An earlier form of this theorem took the step from the rule's own table and would have accepted the office tariff for contractors; a check of theorems against the law found that.
- **Limits:** the amounts are from 2012. The 2012 lodging and mobile home rows start at five. For dealers in intangible property the county must confirm how many employees are chargeable. The first amounts are compared in `receipt_examples` and `receipt_ratio` only; the separate specification in `Agreement/MiamiDade/BusinessTax.lean` has all of them.
- **Covers:** LocalBusinessTax

```lean
theorem receipt_steps (c : Fin 91) (u : Int) :
    (∀ a rooms extra, receipt.run [(c.val : Int), a, u, rooms, extra] = receiptAt (c.val : Int) a (receiptSize (c.val : Int) u rooms extra)) ∧
    (u < (printedStep (categoryName c)).1 → ∀ a, receiptAt (c.val : Int) a (u + 1) = receiptAt (c.val : Int) a u) ∧
    ((printedStep (categoryName c)).1 ≤ u →
      receiptAt (c.val : Int) 0 (u + 1) = receiptAt (c.val : Int) 0 u + (printedStep (categoryName c)).2.1 ∧
      receiptAt (c.val : Int) 1 (u + 1) = receiptAt (c.val : Int) 1 u + (printedStep (categoryName c)).2.2)
```

### Four receipts worked out by hand from the schedule

- **Law:** 2012 schedule.
- **Says:** a shop with 10 employees pays $45.00 in a city and $75.00 in the unincorporated area; with 11 it pays $49.50 and $82.50. A contractor with 25 employees in the unincorporated area pays $150.00. A 100-room hotel in a city pays $330.00. A dinner cruise line with 3 ships in a city pays $360.00.
- **Why:** pins the category positions and the area switch to concrete cases a reader can check against the printed page.

```lean
theorem receipt_examples :
    receipt.run [76, 0, 10, 5, 0] = 4500 ∧ receipt.run [76, 1, 10, 5, 0] = 7500 ∧ receipt.run [76, 0, 11, 5, 0] = 4950 ∧ receipt.run [76, 1, 11, 5, 0] = 8250 ∧ (categories[76]?.getD default).1 = "Sales (Retail)" ∧
    receipt.run [29, 1, 25, 5, 0] = 15000 ∧ (categories[29]?.getD default).1 = "Contractors / Construction Industry" ∧ receipt.run [4, 0, 1, 100, 0] = 33000 ∧ receipt.run [32, 0, 3, 5, 0] = 36000
```

### Finding: the city price is exactly three fifths of the unincorporated price for every category except attorneys

- **Law:** 2012 schedule, columns "City" and "Unincorp."
- **Says:** for 90 of the 91 categories and every size, five times the city price equals three times the unincorporated price. Attorneys pay $70 and $110, which is not in that ratio ($66 would be).
- **Why:** the relation covers all prices and steps at once, so a mistyped amount would show. The single exception is either a deliberate rate or a misprint in the 2012 report.
- **Limits:** the ratio is an observation about the table, not a rule of law that was found.
- **Covers:** LocalBusinessTax

```lean
theorem receipt_ratio (c : Fin 91) (u : Int) :
    (c.val ≠ 6 → 5 * receiptAt (c.val : Int) 0 u = 3 * receiptAt (c.val : Int) 1 u) ∧ receiptAt 6 0 u = 7000 ∧ receiptAt 6 1 u = 11000
```

### No receipt costs less than $37.50, and a larger business never pays less

- **Law:** none; sanity property of the schedule.
- **Says:** for every category, area and size of at least one unit, the tax is at least $37.50 and does not fall when the size grows; the unincorporated price is never below the city price.
- **Why:** excludes a blank or negative entry in any of the 91 rows.
- **Covers:** LocalBusinessTax

```lean
theorem receipt_bounds (c : Fin 91) (u w : Int) (hu : 1 ≤ u) (h : u ≤ w) :
    3750 ≤ receiptAt (c.val : Int) 0 u ∧ receiptAt (c.val : Int) 0 u ≤ receiptAt (c.val : Int) 1 u ∧
    receiptAt (c.val : Int) 0 u ≤ receiptAt (c.val : Int) 0 w ∧ receiptAt (c.val : Int) 1 u ≤ receiptAt (c.val : Int) 1 w
```

### Restaurants and parking: one price per size band, with jumps at 31, 75 and 150

- **Law:** 2012 schedule: "1 to 30 seats", "31 to 74 seats", "75 to 149 seats", "150 & over"; the same prices for parking spaces.
- **Says:** the city prices are $45, $90, $135 and $180, exactly on those bands; the unincorporated prices are five thirds of them; the price never falls as seats are added; and a parking facility pays the same as a restaurant with as many seats.
- **Why:** this is a cliff, not a step per seat: the 31st seat doubles the tax. The band, not the number of employees, decides for these two categories.
- **Limits:** the amounts are from 2012. The first parking band is printed as "30-Jan", read as 1 to 30.

```lean
theorem bands_correct (s t a : Int) (h : s ≤ t) :
    (s ≤ 30 → eatingReceipt.run [s, 0] = 4500) ∧ (31 ≤ s → s ≤ 74 → eatingReceipt.run [s, 0] = 9000) ∧ (75 ≤ s → s ≤ 149 → eatingReceipt.run [s, 0] = 13500) ∧
    (150 ≤ s → eatingReceipt.run [s, 0] = 18000) ∧ 5 * eatingReceipt.run [s, 0] = 3 * eatingReceipt.run [s, 1] ∧ eatingReceipt.run [s, a] ≤ eatingReceipt.run [t, a] ∧
    parkingReceipt.run [s, a] = eatingReceipt.run [s, a]
```

### Commercial space: the price triples above 250,000 square feet

- **Law:** 2012 schedule: "1 - 250,000 aggregate sq. ft." and "250,001 & up".
- **Says:** $75 in a city and $125 in the unincorporated area up to and including 250,000 square feet; $225 and $375 above.
- **Why:** the area is the total of all space the owner rents out, so the edge matters when a building is added.
- **Limits:** the amounts are from 2012.

```lean
theorem office_correct (f : Int) :
    (f ≤ 250000 → officeReceipt.run [f, 0] = 7500 ∧ officeReceipt.run [f, 1] = 12500) ∧ (250000 < f → officeReceipt.run [f, 0] = 22500 ∧ officeReceipt.run [f, 1] = 37500)
```

### Late renewal: 10, 15, 20, then 25 percent and no more

- **Law:** s. 205.053(1): "10 percent for the month of October, plus an additional 5 percent penalty for each subsequent month of delinquency until paid", at most "25 percent of the business tax".
- **Says:** nothing by September 30; the nearest cent to 10% in October, 15% in November, 20% in December and 25% from January on. From January it equals the penalty for having no receipt at all.
- **Why:** the ceiling is reached in the fourth month. A formula that charges 5% per month from the start, or forgets the ceiling, is wrong in most months.
- **Limits:** rounding to the nearest cent is an assumption; the statute is silent.

```lean
theorem lbtLate_correct (t m : Int) :
    lbtLate.run [t, 0] = 0 ∧ Nearest (lbtLate.run [t, 1]) (t * 10000) 100000 ∧ Nearest (lbtLate.run [t, 2]) (t * 15000) 100000 ∧ Nearest (lbtLate.run [t, 3]) (t * 20000) 100000 ∧
    (4 ≤ m → Nearest (lbtLate.run [t, m]) (t * 25000) 100000 ∧ lbtLate.run [t, m] = lbtNoReceipt.rule.run [t])
```

### A lower local transfer fee applies within the statutory bounds

- **Law:** s. 205.033(2)–(3), “up to 10 percent” with a $3 minimum and $25 maximum.
- **Says:** the local charge is bounded below by $3 and above by the greater of $3 and the lesser of $25 and a tenth of the tax rounded to cents.
- **Why:** applying the maximum automatically would overcharge a transfer where the county sets a smaller fee. The next two theorems cover the maximum.

```lean
theorem transfer_amount (t fee : Int) :
    lbtTransfer.run [t, fee] = max 300 (min fee (min 2500 ((t + 5) / 10)))
```

### Maximum transfer fee: 10% of the tax, held between $3 and $25

- **Law:** s. 205.033(2), (3): "up to 10 percent of the annual business tax, but not less than $3 nor more than $25".
- **Says:** the fee is the nearest cent to 10% of the tax, raised to $3 or cut to $25. The minimum matters only for a tax below $29.95 and the maximum from $249.95 on. A $20 tax still pays $3, which is 15% of it.
- **Why:** the minimum overrides the 10% limit in the same sentence of the statute; the reading matters only for very small municipal receipts.
- **Limits:** the county may charge less than 10%.

```lean
theorem transfer_correct (t : Int) :
    (∃ k, Nearest k (t * 10000) 100000 ∧ lbtTransfer.run [t, 2500] = min (max k 300) 2500) ∧ 300 ≤ lbtTransfer.run [t, 2500] ∧ (2995 ≤ t → t < 24995 → lbtTransfer.run [t, 2500] = (t + 5) / 10) ∧
    (lbtTransfer.run [t, 2500] = 2500 ↔ 24995 ≤ t) ∧ lbtTransfer.run [2000, 2500] = 300
```

### The maximum county transfer fee clears the $3 floor

- **Law:** s. 205.033(2) against the county schedule.
- **Says:** for every category, area and size of at least one in the schedule, the maximum transfer fee is the smaller of $25 and 10% of the tax rounded to cents.
- **Why:** the county schedule already puts the maximum charge above the floor. A lower local charge can still trigger the floor.
- **Limits:** relies on the 2012 amounts.
- **Covers:** LocalBusinessTax

```lean
theorem transfer_county (c : Fin 91) (u : Int) (hu : 1 ≤ u) :
    lbtTransfer.run [receiptAt (c.val : Int) 0 u, 2500] = min ((receiptAt (c.val : Int) 0 u + 5) / 10) 2500 ∧
    lbtTransfer.run [receiptAt (c.val : Int) 1 u, 2500] = min ((receiptAt (c.val : Int) 1 u + 5) / 10) 2500
```

### Starting business without a receipt costs 25% of the tax

- **Law:** s. 205.053(2): "a penalty of 25 percent of the tax due".
- **Says:** a worked amount, written from the words of the law: on $45.00 of tax the penalty is $11.25.
- **Why:** the shared proof holds for any rate; this ties the penalty to its own.

```lean
theorem noReceipt_rate : lbtNoReceipt.rule.run [4500] = 1125
```

Supporting lemmas: `receipt_run`, `receipt_eval`, `tariff_facts`, `steps_printed`, `eating_eval`.


## Miami-Dade results that need both state and county rules

Source: [`proofs/TaxKernel/MiamiDade/Combined.lean`](TaxKernel/MiamiDade/Combined.lean)

The state collects the county's sales surtax on its own return, but the money is the county's. These rules split the tax without losing a cent.

### The state's part and the county's part add up to the tax on the receipt, and the county's part is never negative

- **Law:** ss. 212.05(1)(a), 212.054, 212.12(10), Fla. Stat.: one rounding for the whole tax.
- **Says:** for every price, state part + county part = tax collected; the county part is within half a cent of 1% of the price (at most $50 for a single item), plus the half cent of the state part.
- **Why:** rounding the two parts separately can differ from the tax on the receipt by a cent, and the difference would sit in the books unexplained.

```lean
theorem salesTax_split (p s : Int) (hp : 0 ≤ p) :
    Florida.salesTaxState.run [p] + salesTaxCountyPart.run [p, s] = salesTaxHere.run [p, s] ∧ 0 ≤ salesTaxCountyPart.run [p, s] ∧
    100 * salesTaxCountyPart.run [p, s] ≤ (if s = 1 then min p 500000 else p) + 100
```

### A boat in Miami-Dade reaches the $18,000 limit at $299,166.59

- **Law:** ss. 212.05(5), 212.054(2)(b)1., Fla. Stat.
- **Says:** the tax is the smaller of $18,000 and the ordinary tax on one item, and it is $18,000 exactly from a price of $299,166.59.
- **Why:** sellers often quote $300,000, which is the point for the state's 6% alone.

```lean
theorem boatHere_limit (p : Int) (hp : 0 ≤ p) :
    boatHere.run [p] = min (salesTaxHere.run [p, 1]) 1800000 ∧ (boatHere.run [p] = 1800000 ↔ 29916659 ≤ p)
```

### The state's and the county's description of a property levy are the same function

- **Law:** s. 192.001(6), (10), Fla. Stat.
- **Says:** `FloridaPropertyLevy` and `PropertyLevy` give the same tax for every value and millage.
- **Why:** two authors wrote this rule separately, one from the state statutes and one from the county's chart. The theorem shows that they read the law alike.

```lean
theorem levies_agree (x m : Int) : Florida.levy.run [x, m] = levy.run [x, m]
```


## Miami-Dade local taxes and charges, except property tax and the business tax receipt

Source: [`proofs/TaxKernel/MiamiDade/Local.lean`](TaxKernel/MiamiDade/Local.lean)

Room taxes, food and beverage taxes, municipal resort taxes with their credits and penalties, the deed tax, local fuel taxes, utility taxes, the local communications services tax, the
stormwater fee and the water and sewer connection charge.

Three points of law decide most of these numbers:
* s. 125.0104(3)(b) and s. 212.0306(2)(d), Fla. Stat.: the county's tourist and food taxes do not apply in the cities with their own resort tax (Miami Beach, Bal Harbour, Surfside), while the 3%
  convention tax does apply in Miami Beach;
* s. 166.231(2): the 4-cent fuel oil ceiling falls proportionately when the electricity rate is below 10%;
* s. 202.16(3)(b): the local communications tax is rounded on its own.

The county code itself is behind a bot challenge and was not read, except where budget ordinances reprint it. Rates come from the statutes, the adopted 2026-27 budget and state rate tables.

### The minimum applies to each transaction before cent rounding

- **Law:** Miami Beach resort tax exemptions, Bal Harbour packet item 4(a), Surfside Code s. 70-110.
- **Says:** each of the three cities charges zero below 50 cents, then 4% on rent or 2% on food rounded to the nearest cent.
- **Why:** at 49 cents the old rules charged two cents or one cent. The tests also guard the first taxable price.
- **Covers:** MiamiBeachResortTaxRooms, MiamiBeachResortTaxFood, BalHarbourResortTaxRooms, BalHarbourResortTaxFood, SurfsideResortTaxRooms, SurfsideResortTaxFood

```lean
theorem resort_amount (x : Int) :
    let rooms := if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0
    let food := if 50 ≤ x then (x * 2000 + 100000 / 2) / 100000 else 0
    beachRooms.rule.run [x] = rooms ∧ balRooms.rule.run [x] = rooms ∧ surfRooms.rule.run [x] = rooms ∧
    beachFood.rule.run [x] = food ∧ balFood.rule.run [x] = food ∧ surfFood.rule.run [x] = food
```

### Each county room tax applies exactly where the law puts it

- **Law:** s. 125.0104(3)(b) (no county tourist levy in cities that impose a chapter 67-930 resort tax); Appendix N of the 2026-27 budget: "Geographic area includes Miami-Dade County except Miami Beach, Bal Harbour and Surfside" for the 2% and 1% taxes and "except Bal Harbour and Surfside" for the 3% tax.
- **Says:** outside the three cities the taxes are the nearest cent to 2%, 1% and 3% of the rent; in Miami Beach only the 3% tax is due; in Bal Harbour and Surfside none is.
- **Why:** Miami Beach is the trap: it is outside two of the taxes and inside the third.
- **Limits:** whether a rental is exempt, or longer than six months, is decided before calling the rule.

```lean
theorem room_tax_areas (x : Int) :
    (Nearest (touristTax.run [x, 0]) (x * 2000) 100000 ∧ Nearest (sportsTax.run [x, 0]) (x * 1000) 100000 ∧ Nearest (conventionTax.run [x, 0]) (x * 3000) 100000) ∧
    (touristTax.run [x, 1] = 0 ∧ sportsTax.run [x, 1] = 0 ∧ Nearest (conventionTax.run [x, 1]) (x * 3000) 100000) ∧
    (∀ p, 2 ≤ p → touristTax.run [x, p] = 0 ∧ sportsTax.run [x, p] = 0 ∧ conventionTax.run [x, p] = 0)
```

### All taxes on a room: 13% in most of the county, 14% in Miami Beach, 11% in Bal Harbour and Surfside

- **Law:** 6% state tax (s. 212.03), 1% surtax (s. 212.054), and the local taxes above.
- **Says:** the sum of the separately rounded taxes is within two cents of 13% of the rent in most of the county, one and a half cents of 14% in Miami Beach and one cent of 11% in Bal Harbour and Surfside. Below 50 cents the city rates drop out, leaving 10% and 7% respectively.
- **Why:** these are the rates a hotel quotes. Two of the three differ from the usual 13%.
- **Limits:** the state tax and surtax are rounded together here, as in the state's rule for one sale.

```lean
theorem room_total_rates (x : Int) :
    (100 * roomTaxesAll.run [x, 0] ≤ 13 * x + 200 ∧ 13 * x ≤ 100 * roomTaxesAll.run [x, 0] + 200) ∧
    (100 * roomTaxesAll.run [x, 1] ≤ (10 * x + (if 50 ≤ x then 4 * x else 0)) + 150 ∧ (10 * x + (if 50 ≤ x then 4 * x else 0)) ≤ 100 * roomTaxesAll.run [x, 1] + 150) ∧
    (100 * roomTaxesAll.run [x, 2] ≤ (7 * x + (if 50 ≤ x then 4 * x else 0)) + 100 ∧ (7 * x + (if 50 ≤ x then 4 * x else 0)) ≤ 100 * roomTaxesAll.run [x, 2] + 100) ∧ roomTaxesAll.run [x, 3] = roomTaxesAll.run [x, 2]
```

### Finding: three county taxes rounded separately are not one 6% tax. They differ by up to a cent, both ways

- **Law:** three separate levies (ss. 125.0104(3)(c), 125.0104(3)(l), 212.0305(4)(b)); no text found on rounding them together.
- **Says:** outside the three cities, the 2%, 1% and 3% taxes rounded one by one differ from 6% rounded once by at most one cent. Both directions occur: a $100.50 room pays $6.04 separately and $6.03 combined; a $100.16 room pays $6.00 separately and $6.01 combined.
- **Why:** a hotel system that uses one 6% rate will not reconcile with a county return that lists the taxes separately. The size of the gap is exact.
- **Limits:** which method the county expects could not be confirmed.

```lean
theorem county_room_rounding (x : Int) :
    halfUp.run [x * 6000, 100000] - 1 ≤ roomTaxesLocal.run [x, 0] ∧ roomTaxesLocal.run [x, 0] ≤ halfUp.run [x * 6000, 100000] + 1 ∧
    roomTaxesLocal.run [10050, 0] = 604 ∧ halfUp.run [10050 * 6000, 100000] = 603 ∧ roomTaxesLocal.run [10016, 0] = 600 ∧ halfUp.run [10016 * 6000, 100000] = 601
```

### Finding: the "major fraction of each dollar" wording changes the 2% tax by at most one cent

- **Law:** s. 125.0104(3)(c): "at a rate of 1 percent or 2 percent of each dollar and major fraction of each dollar of the total consideration charged".
- **Says:** the rule taxes the exact charge. Read literally, the statute first rounds the charge to whole dollars (more than 50 cents goes up). For every charge the two readings of the 2% tax are at most one cent apart; for a $100.60 room they give $2.01 and $2.02. For the 1% tax they differ only when the charge ends in exactly 50 cents, and then by one cent.
- **Why:** the question is unsettled. The theorem shows what is at stake: one cent per charge, never more.
- **Limits:** which reading the county applies could not be confirmed.

```lean
theorem major_fraction (x : Int) :
    touristTax.run [x, 0] - 1 ≤ (x + 49) / 100 * 2 ∧ (x + 49) / 100 * 2 ≤ touristTax.run [x, 0] + 1 ∧
    touristTax.run [10060, 0] = 201 ∧ ((10060 + 49) / 100 * 2 : Int) = 202 ∧
    (sportsTax.run [x, 0] ≠ (x + 49) / 100 ↔ x % 100 = 50) ∧ (x % 100 = 50 → sportsTax.run [x, 0] = (x + 49) / 100 + 1)
```

### Room taxes are never negative and never fall when the rent rises

- **Law:** none; sanity property.
- **Says:** at every place, a higher rent never gives a lower total, and the total is at least zero.
- **Why:** covers all four area branches and all five taxes at once.

```lean
theorem room_total_mono (x y p : Int) (hx : 0 ≤ x) (h : x ≤ y) : 0 ≤ roomTaxesAll.run [x, p] ∧ roomTaxesAll.run [x, p] ≤ roomTaxesAll.run [y, p]
```

### Miami-Dade sales tax: 7% up to $5,000 for one item, 6% above; always 7% otherwise

- **Law:** s. 212.05(1)(a)1.a. (6 percent); Form DR-15DSS 2026 (Miami-Dade 1%); s. 212.054(2)(b)1.
- **Says:** the tax is the nearest cent to 6% of the price plus 1% of the price, where the 1% stops at $5,000 for a single item of tangible property. A $12,000 machine pays $770, not $840.
- **Why:** it fixes the county rate inside the general Florida rule, so a Miami-Dade business cannot enter the wrong one.

```lean
theorem salesTaxHere_correct (p s : Int) :
    Nearest (salesTaxHere.run [p, s]) (p * 6000 + (if s = 1 then min p 500000 else p) * 1000) 100000 ∧ salesTaxHere.run [1200000, 1] = 77000
```

### Which food sales bear the one percent tax

- **Law:** s. 212.0306(2)(a)1.–3., (d). Annual changes start February 1. New businesses collect for 45 days.
- **Says:** the annual branch tests last year's revenue. January uses the prior status. Startups collect through day 45 and then use the projection result. Resort cities remain excluded in all periods.
- **Why:** a formerly exempt restaurant with $500,000 last year owes zero on a $100 January sale, then $1 in February.

```lean
theorem homeless_period (x r p period : Int) :
    homelessTax.run [x, r, p, period] =
      if p = 0 then
        if period = 0 then (if r ≤ 40000000 then 0 else (x * 1000 + 50000) / 100000)
        else if period = 1 then 0 else if period = 4 then 0 else (x * 1000 + 50000) / 100000
      else 0
```

### The 1% tax starts one cent above $400,000 of last year's revenue, and only outside the resort-tax cities

- **Law:** s. 212.0306(2)(a)1.: "gross annual revenues of $400,000 or less in the previous calendar year, are exempt"; (2)(d) for the cities.
- **Says:** at $400,000.00 or less nothing is due; at $400,000.01 the tax is the nearest cent to 1% of the sales; in Miami Beach, Bal Harbour and Surfside it is always zero.
- **Why:** the threshold is a cliff on revenue, not on taxable sales: crossing it by a cent makes every later sale taxable. "Less than" instead of "or less" would be wrong at the edge.
- **Limits:** this is the annual branch effective February 1. January and startup periods are covered by homeless_period.

```lean
theorem homelessTax_correct (x r : Int) :
    (r ≤ 40000000 → homelessTax.run [x, r, 0, 0] = 0) ∧ (40000001 ≤ r → Nearest (homelessTax.run [x, r, 0, 0]) (x * 1000) 100000) ∧ (∀ p, p ≠ 0 → homelessTax.run [x, r, p, 0] = 0)
```

### A new restaurant may stop collecting if its first 45 days brought in $49,315.06 or less

- **Law:** s. 212.0306(2)(a)3.: "dividing gross revenues for the first 45 days by 45, and multiplying the resulting quotient by 365"; may cease if projected revenue is "$400,000 or less".
- **Says:** the rule answers "must continue" exactly when (revenue / 45) x 365, computed without any rounding, exceeds $400,000; that happens from $49,315.07 up.
- **Why:** rounding the daily average to cents first, as a calculator would, can flip the answer near the edge. The rule multiplies both sides out, and the theorem turns the test into one number an owner can use.

```lean
theorem homelessStart_correct (g : Int) :
    (homelessStart.run [g] = 1 ↔ 40000000 * 45 < g * 365) ∧ (homelessStart.run [g] = 1 ↔ 4931507 ≤ g) ∧ (homelessStart.run [g] = 0 ↔ g ≤ 4931506)
```

### The county’s 2% hotel and motel food and beverage tax and 1% food and beverage tax both exclude the three resort-tax cities in 2026

- **Law:** s. 212.0306(2)(d): "Sales in cities or towns presently imposing a municipal resort tax ... are exempt from the taxes authorized by subsection (1)".
- **Says:** in the three cities both county food taxes are zero, whatever the sales and revenue. Elsewhere the hotel tax is the nearest cent to 2%.
- **Why:** charging both is an overcharge of up to 2% on every meal in those cities.
- **Limits:** a city may opt in to the 1% tax by ordinance and referendum. None was found for 2026. The separate county discretionary sales surtax under s. 212.054(2)(a) can still apply.

```lean
theorem food_tax_exclusive (x r p period : Int) :
    (p ≠ 0 → homelessTax.run [x, r, p, period] = 0 ∧ hotelFoodTax.run [x, p] = 0) ∧ Nearest (hotelFoodTax.run [x, 0]) (x * 2000) 100000
```

### County dealer's credit: 3% of the first $1,000 of tax and 1% of the rest, and how far the state rule is from it

- **Law:** Miami-Dade County Code s. 29-51.4, as printed in a 2024 budget ordinance; s. 212.12(1)(a), Fla. Stat. for the state rule.
- **Says:** the credit is the nearest cent to 3% of min(tax, $1,000) plus 1% of the rest; $30 at $1,000 and $45 at $2,500. The state's allowance (2.5% of the first $1,200) is never larger: $30 at $2,500. Above $1,200 of tax the gap is at least $2 and grows by 1% of each further dollar.
- **Why:** two sources disagree about which rule the county uses today. The theorem says which one is safe to assume: a business that deducts the state amount never deducts too much under either reading.
- **Limits:** low confidence. Whether one return gets one credit or two (articles V and VI of the code) is not known.

```lean
theorem dealerCredit_correct (t : Int) (ht : 0 ≤ t) :
    Nearest (dealerCredit.run [t]) (min t 100000 * 3000 + max 0 (t - 100000) * 1000) 100000 ∧ dealerCredit.run [100000] = 3000 ∧ dealerCredit.run [250000] = 4500 ∧
    Florida.collectionAllowance.run [250000] = 3000 ∧ Florida.collectionAllowance.run [t] ≤ dealerCredit.run [t] ∧
    (120000 ≤ t → dealerCredit.run [t] - Florida.collectionAllowance.run [t] = (t - 100000 + 50) / 100)
```

### Surfside caps the operator's 2% at $50 a month; Bal Harbour does not

- **Law:** Surfside Town Code s. 70-115 ("not to exceed $50.00 per monthly remittance per registered business"); Bal Harbour resort tax packet, item 5 (no maximum).
- **Says:** Surfside's credit is the smaller of $50 and the nearest cent to 2% of the tax, and is $50 from $2,499.75 of monthly tax on. Bal Harbour's is the same 2% without the cap. It is larger than Surfside's exactly from $2,500.25 on; up to $2,500.24 both round to the same amount.
- **Why:** the two codes share most of their wording. Copying one city's rule to the other gives a wrong credit to every operator with at least $2,500.25 of tax a month.
- **Limits:** the return is filed and paid on time, and the credit is computed on one amount for the month.

```lean
theorem operator_credits (t : Int) :
    (∃ k, Nearest k (t * 2000) 100000 ∧ surfCredit.run [t] = min k 5000 ∧ balCredit.rule.run [t] = k) ∧ (surfCredit.run [t] = 5000 ↔ 249975 ≤ t) ∧
    (surfCredit.run [t] < balCredit.rule.run [t] ↔ 250025 ≤ t) ∧ surfCredit.run [t] ≤ balCredit.rule.run [t]
```

### Late resort tax: 10%, then another 10% of the tax itself

- **Law:** Surfside Town Code s. 70-117(a), (b): the second penalty applies to an operator who fails to pay "on or before the 30th day following the date on which the tax first became delinquent"; Bal Harbour packet, item 7(a), (b), in nearly the same words.
- **Says:** nothing on time; the nearest cent to 10% when late; exactly twice that amount after the 30th day. Both municipalities give the same result.
- **Why:** the second 10% is on the tax, not on tax plus the first penalty, and paying on the 30th day itself still avoids it.
- **Limits:** rounding each penalty separately is an assumption (the codes are silent). Interest and the fraud penalty are separate rules.
- **Covers:** BalHarbourResortTaxLatePenalty

```lean
theorem resort_penalty_correct (t : Int) :
    surfPenalty.run [t, 0] = 0 ∧ Nearest (surfPenalty.run [t, 1]) (t * 10000) 100000 ∧ surfPenalty.run [t, 2] = 2 * surfPenalty.run [t, 1] ∧ ∀ l, balPenalty.run [t, l] = surfPenalty.run [t, l]
```

### Finding: Bal Harbour's 2027 fee schedule can be read as charging 1% of the tax more

- **Law:** Bal Harbour Fee Schedule FY 2027: "10% Of amount due plus the first 10% Penalty imposed"; the 2023 packet: "10% of the amount of the tax in addition to the full amount of the tax and the 10% penalty first imposed".
- **Says:** if the second fee were 10% of (tax + first penalty), it would exceed the amount used here by 1% of the tax, to within one cent; on $10,000 of tax, $1,100 instead of $1,000.
- **Why:** puts a price on an ambiguous line. The rule follows the longer 2023 text, which matches Surfside's code.
- **Limits:** the village code itself could not be read.
- **Covers:** BalHarbourResortTaxLatePenalty

```lean
theorem balHarbour_second_fee (t : Int) :
    let first := balPenalty.run [t, 1]
    let second := balPenalty.run [t, 2] - first
    let other := halfUp.run [(t + first) * 10000, 100000]
    100 * (other - second) ≤ t + 100 ∧ t ≤ 100 * (other - second) + 100 ∧ halfUp.run [(1000000 + balPenalty.run [1000000, 1]) * 10000, 100000] = 110000
```

### Resort tax interest: 1% of the tax for each started month, not compounded

- **Law:** Surfside Town Code s. 70-117(d): "one percent per month or fraction thereof, on the amount of the tax, exclusive of penalties"; Bal Harbour packet, item 7(d): "1% per month or portion thereof".
- **Says:** interest is the nearest cent to tax x months / 100, zero for no months, never falls with time, and is the same in both municipalities.
- **Why:** charging interest on penalties, or compounding it, overstates the debt.
- **Limits:** the number of started months is counted by the caller.
- **Covers:** BalHarbourResortTaxInterest

```lean
theorem resort_interest_correct (t m k : Int) (ht : 0 ≤ t) (h : m ≤ k) :
    Nearest (surfInterestRule.run [t, m]) (t * m) 100 ∧ surfInterestRule.run [t, 0] = 0 ∧ surfInterestRule.run [t, m] ≤ surfInterestRule.run [t, k] ∧
    ∀ n, balInterestRule.run [t, n] = surfInterestRule.run [t, n]
```

### Miami-Dade deeds: $1.05 per started $100, or 60 cents for a single-family home

- **Law:** Rule 12B-4.012 (60 cents); s. 125.0167(1) ("45 cents for each $100 or fractional part thereof"); s. 201.031(1) (single-family residence).
- **Says:** with k the consideration in hundreds of dollars rounded up, the tax is 60k cents when only a home is transferred and 105k cents otherwise.
- **Why:** the statute that everyone quotes, s. 201.02, prints 70 cents. Using it in Miami-Dade is wrong for every deed.
- **Limits:** whether a deed transfers "only" a single-family residence is a legal question for the caller.

```lean
theorem deed_correct (x : Int) :
    ∃ k, Ceil k x 10000 ∧ deedTotal.run [x, 1] = k * 60 ∧ deedTotal.run [x, 0] = k * 105 ∧ deedTotal.run [x, 0] = deedState.rule.run [x] + deedSurtax.rule.run [x]
```

### The two official Miami-Dade deed examples

- **Law:** Fla. Dept. of Revenue, Documentary Stamp Tax page: a $500,000 vacant lot ("The total tax due is $5,250") and a home transferred in lieu of foreclosure for $225,132.75 ("$1,351.20 tax due").
- **Says:** the rules give $3,000.00 + $2,250.00 = $5,250.00 for the lot, and $1,351.20 for the home.
- **Why:** the only worked examples the state publishes for this county.

```lean
theorem deed_examples :
    deedState.rule.run [50000000] = 300000 ∧ deedSurtax.rule.run [50000000] = 225000 ∧ deedTotal.run [50000000, 0] = 525000 ∧ deedTotal.run [22513275, 1] = 135120
```

### A business deed costs exactly half as much again in Miami-Dade as elsewhere in Florida; a home costs one seventh less

- **Law:** s. 201.02(1)(a) (70 cents) against the Miami-Dade rates.
- **Says:** for every price, twice the Miami-Dade tax on other property is three times the tax in any other county, and seven times the tax on a home is six times it.
- **Why:** relates two rules with different sources, and gives the figure to use when comparing locations.

```lean
theorem deed_compared (x : Int) :
    2 * deedTotal.run [x, 0] = 3 * Florida.deedOther.rule.run [x] ∧ 7 * deedTotal.run [x, 1] = 6 * Florida.deedOther.rule.run [x]
```

### Local fuel taxes: exactly 10 cents a gallon on gasoline and 7 cents on diesel

- **Law:** Dept. of Revenue, 2026 Fuel Tax Rates, Exhibit B ($0.01, $0.06, $0.03); ss. 336.021(6) and 336.025(9) for diesel (1 cent and 6 cents).
- **Says:** for g whole gallons the tax is exactly 10g cents and 7g cents, with no rounding.
- **Why:** the county budget prints 5 cents for the third gasoline part, which would give 12. The state chart, which suppliers file by, has 3.
- **Limits:** state fuel taxes are separate.

```lean
theorem localFuel_exact (g : Int) : localFuel.rule.run [100 * g, 0] = 10 * g ∧ localFuel.rule.run [100 * g, 1] = 7 * g
```

### No utility tax rate in the state database is above the legal maximum

- **Law:** s. 166.231(1)(a): the tax "shall not exceed 10 percent of the payments received by the seller"; (2): fuel oil "not to exceed 4 cents per gallon".
- **Says:** every rate used for electricity, water, natural, liquefied and manufactured gas and percentage-rated fuel oil is between 0 and 10%, and every per-gallon rate is at most 4 cents.
- **Why:** the database is self-reported and old; this compares it with the statute, line by line.
- **Limits:** places whose entry is blank or unusable are not in the tables. A blank is not proof that no tax is due.

```lean
theorem utility_rates_legal :
    (∀ f ∈ [electricTax, waterTax, naturalGasTax, lpGasTax, madeGasTax], ∀ i ∈ f.items, 0 ≤ i.value ∧ i.value ≤ utilityLimit.value) ∧
    (∀ i ∈ fuelOilRows.1 :: fuelOilRows.2, 0 ≤ i.value ∧ i.value ≤ utilityLimit.value) ∧ (∀ i ∈ fuelOilGallons.items, 0 ≤ i.value ∧ i.value ≤ fuelOilCap.value)
```

### The full four-cent ceiling applies wherever the table charges for fuel oil

- **Law:** s. 166.231(1)(a) and (2) scale the ceiling by the ratio of the local electricity rate to 10 percent.
- **Says:** every nonzero fuel oil entry in either table has an electricity entry for that place at the statutory maximum.
- **Why:** a future cut in electricity tax must trigger review of the ceiling. Surfside’s 5% is its fuel oil rate.
- **Covers:** MiamiDadeUtilityTaxFuelOil MiamiDadeUtilityTaxFuelOilPerGallon

```lean
theorem fuelOil_electricity :
    ((fuelOilRows.1 :: fuelOilRows.2) ++ fuelOilGallons.items).all (fun oil =>
      oil.value == 0 || electricTax.items.any (fun power => power.label == oil.label && power.value == 10000)) = true
```

### In the unincorporated area the fuel oil ceiling binds at 40 cents a gallon

- **Law:** s. 166.231(2): "fuel oil shall be taxed at a rate not to exceed 4 cents per gallon".
- **Says:** for non-engine use the tax is the smaller of the reported percentage of the price and 4 cents a gallon, each to the nearest cent. In the unincorporated area (10%), once the price is at least 40 cents a gallon, it equals the 4-cent amount, the same as in the cities that reported "$.04/gal".
- **Why:** taking the database's "10%" at face value would overcharge fuel oil about tenfold at current prices.

```lean
theorem fuelOil_correct (c g : Int) (n : Nat) (h : n < (fuelOilRows.1 :: fuelOilRows.2).length) :
    (∃ a b, Nearest a (c * ((fuelOilRows.1 :: fuelOilRows.2)[n]).value) 100000 ∧ Nearest b (g * 40000) 1000000 ∧ fuelOilTax.run [c, g, n, 0] = min a b) ∧
    (40 * g ≤ 100 * c → fuelOilTax.run [c, g, 0, 0] = fuelOilGallons.rule.run [g, 0])
```

### Engine fuel is exempt before applying the gallon cap

- **Law:** s. 166.231(4)(a), aircraft engine fuel, propellant and internal combustion engine use.
- **Says:** every engine purchase owes zero. Otherwise the table percentage and four-cent cap apply.
- **Why:** 100 gallons of kerosene costing $300 for a Miami engine formerly incurred $4.

```lean
theorem fuelOil_amount (c g s engine : Int) :
    fuelOilTax.run [c, g, s, engine] =
      if engine = 1 then 0 else
        min ((c * pickV s 0 fuelOilRows.1 fuelOilRows.2 + 50000) / 100000) ((g * 40000 + 500000) / 1000000)
```

### Fuel oil across all 26 percentage locations

- **Law:** Florida municipal public service tax table, November 24, 2026, and s. 166.231(2), (4)(a).
- **Says:** engine fuel is free, five places charge zero, Surfside charges 5% and all others charge 10%, subject to the gallon ceiling.
- **Why:** fixes the result without using the implementation’s rate table in the statement.

```lean
theorem fuelOil_by_place (c g engine : Int) (n : Fin 26) :
    fuelOilTax.run [c, g, n.val, engine] =
      if engine = 1 then 0 else
        let rate : Int := if n.val ∈ [3, 6, 7, 8, 11] then 0 else if n.val = 23 then 5000 else 10000
        min ((c * rate + 50000) / 100000) ((g * 40000 + 500000) / 1000000)
```

### Every row of the communications tax table adds up, and the rates run from 1.2% to 6.72%

- **Law:** Dept. of Revenue, TIP 25A19-02, Local Communications Services Tax Rate Table January 2026.
- **Says:** for each of the 35 places, the rate the rule uses (municipal rate + 0.500% surtax conversion) equals the total printed in the same row; the lowest is Indian Creek, 1.200%, the highest Medley, 6.720%.
- **Why:** the conversion rate already contains the county sales surtax. Adding the 1% surtax again is a common mistake, and the printed totals rule it out.

```lean
theorem communications_rows :
    communications.items.length = 35 ∧ (communications.items.map (·.value)) = cstRows.map (·.2.2.value) ∧ (∀ i ∈ communications.items, 1200 ≤ i.value ∧ i.value ≤ 6720) ∧
    (communications.items.filter (·.value = 1200)).map (·.label) = ["Indian Creek"] ∧ (communications.items.filter (·.value = 6720)).map (·.label) = ["Medley"]
```

### Stormwater: $7.50 per unit and month, exact for whole units

- **Law:** Implementing Order 4-87: "$7.50 per month effective October 1, 2025, per Equivalent Residential Unit (ERU)".
- **Says:** for u whole units and m months the fee is exactly 750 x u x m cents; for fractional units it is rounded once to the nearest cent.
- **Why:** rounding a fractional unit each month instead of once can move a year's bill by up to six cents.
- **Limits:** how the county rounds the number of units is in a code section that could not be read.

```lean
theorem stormwater_correct (u m : Int) : stormwater.run [100 * u, m] = 750 * (u * m) ∧ Nearest (stormwater.run [u, m]) (u * m * 750) 100
```

### Connection charges are exact, and water plus sewer is the sum of the two

- **Law:** Implementing Order 4-110 ("Per average daily gallon $1.39"; "$5.60"; "$2.80" with a graywater system).
- **Says:** g gallons a day cost exactly $1.39g for water, $5.60g for sewer, $6.99g for both, and half the sewer charge with a graywater system.
- **Why:** no rounding ever happens, so any difference from an invoice is a difference in gallons, not in arithmetic.

```lean
theorem connection_exact (g : Int) :
    connection.rule.run [g, 1] = 139 * g ∧ connection.rule.run [g, 2] = 560 * g ∧ connection.rule.run [g, 0] = connection.rule.run [g, 1] + connection.rule.run [g, 2] ∧
    2 * connection.rule.run [g, 3] = connection.rule.run [g, 2] ∧ connection.rule.run [g, 4] = connection.rule.run [g, 1] + connection.rule.run [g, 3]
```

### Each city's resort tax, credit and fraud penalty uses the rate of its own code

- **Law:** City of Miami Beach, File/Pay Resort Tax; Bal Harbour Village Code s. 18-29 and resort tax packet; Surfside Town Code ss. 70-109 and 70-117; Rule 12B-4.012 and s. 125.0167(1) for deeds; all quoted at the constants.
- **Says:** worked amounts on $1,000.00, written from the words of the codes and not from the constants: $40.00 on rooms and $20.00 on food and drink in each of the three cities; $20.00 kept by a Bal Harbour operator who pays on time; $250.00 for fraud in Surfside and in Bal Harbour. A deed for $1,000.00 owes $6.00 state tax and $4.50 surtax.
- **Why:** these rules share proofs that hold for any rate. They would accept 4% on a restaurant meal, twice the tax. The need was found by planting such faults (bench/mutation).

```lean
theorem city_rates :
    ([beachRooms, balRooms, surfRooms].map fun f => f.rule.run [100000]) = [4000, 4000, 4000] ∧ ([beachFood, balFood, surfFood].map fun f => f.rule.run [100000]) = [2000, 2000, 2000] ∧
    balCredit.rule.run [100000] = 2000 ∧ surfFraudRule.rule.run [100000] = 25000 ∧ balFraudRule.rule.run [100000] = 25000 ∧
    deedState.rule.run [100000] = 600 ∧ deedSurtax.rule.run [100000] = 450
```

### Each utility tax reads its own table, for the county and for a city

- **Law:** s. 166.231(1)(a); the rows of the Department of Revenue's Municipal Public Service Tax Database, quoted at the constants.
- **Says:** how many places each table has and which of them report a rate other than 10%, read from the state's file by hand. Golden Beach reports 8% for everything except fuel oil, Indian Creek 0% except water (no entry). Water is also at 0% in Bal Harbour, Bay Harbor Islands, Florida City, Miami Beach and North Miami; propane in El Portal; manufactured gas in El Portal, North Miami Beach and Virginia Gardens. On $1,000.00 in Golden Beach the tax is $80.00, in the unincorporated area $100.00.
- **Why:** five rules share one proof that holds for any table. It would accept water taxed from the table of electricity.
- **Limits:** the tables of electricity and natural gas report the same rates for the same places, so exchanging those two changes no amount.

```lean
theorem utility_tables :
    ([electricTax, waterTax, naturalGasTax, lpGasTax, madeGasTax].map fun f => (f.items.length, (f.items.filter fun i => i.value ≠ 10000).map fun i => (i.label, i.value))) =
      [(34, [("Golden Beach", 8000), ("Indian Creek", 0)]),
       (29, [("Bal Harbour", 0), ("Bay Harbor Islands", 0), ("Florida City", 0), ("Golden Beach", 8000), ("Miami Beach", 0), ("North Miami", 0)]),
       (34, [("Golden Beach", 8000), ("Indian Creek", 0)]),
       (33, [("El Portal", 0), ("Golden Beach", 8000), ("Indian Creek", 0)]),
       (32, [("El Portal", 0), ("Golden Beach", 8000), ("Indian Creek", 0), ("North Miami Beach", 0), ("Virginia Gardens", 0)])] ∧
    ([electricTax, waterTax, naturalGasTax, lpGasTax, madeGasTax].map fun f => [f.rule.run [100000, 0], f.rule.run [100000, 9]]) =
      [[10000, 8000], [10000, 8000], [10000, 8000], [10000, 8000], [10000, 8000]]
```

### Official example: the Miami-Dade deed of Form DR-228, $3,214.80 of state tax and $2,411.10 of surtax

- **Law:** worksheet of Form DR-228 (florida/pubs/dr228.txt): "Miami-Dade County is delivered for consideration of $535,750", "5,358 (taxable $100 units) x $.60 = $3,214.80"; for land that is not a single-family dwelling "5,358 (taxable $100 units) x $.45 = $2,411.10".
- **Says:** the state rule gives $3,214.80, the surtax rule $2,411.10, and the rule for the whole deed their sum, or the first alone for a home.
- **Why:** the price is not a whole number of hundreds, unlike the $500,000 lot of the department's web page, so the rounding up to 5,358 units is tested for both parts.
- **Limits:** the form taxes the sale of an interest in a conduit entity (s. 201.02(1)(b), Fla. Stat.) at 70 cents and not 60 cents in this county too. These rules are for deeds and do not cover such a sale.

```lean
theorem deed_form_official :
    deedState.rule.run [53575000] = 321480 ∧ deedSurtax.rule.run [53575000] = 241110 ∧
    deedTotal.run [53575000, 0] = 321480 + 241110 ∧ deedTotal.run [53575000, 1] = 321480
```

Supporting lemmas: `touristTax_eval`, `sportsTax_eval`, `conventionTax_eval`, `resort_edges`, `roomTaxesLocal_eval`, `roomTaxesAll_eval`, `homeless_change`, `homelessTax_eval`, `dealerCredit_eval`, `fuelOil_eval`, `fuelOil_engine_example`.


## Miami-Dade property tax: the adopted millage charts of 2025 and 2026

Source: [`proofs/TaxKernel/MiamiDade/Property.lean`](TaxKernel/MiamiDade/Property.lean)

Law: the Property Appraiser's "2026 Adopted Millage Rates" and "2025 Adopted Millage Rates" (archived in `law/miami-dade/millage/`), which collect the rates adopted by the county, the
cities, the School Board and the regional districts. A mill is one dollar of tax per $1,000 of taxable value.

Every number printed in the two charts is a constant here, with the row it stands in as its quote. The text of the tables was generated from the archived charts by a script that used the
position of each number on the page to decide its column, so a blank cell cannot shift a rate into the wrong column. The theorem `chart_adds_up` then checks every row against its printed total.

Rounding is an assumption: no rule was found in chapters 192 to 200 of the Florida Statutes. Bills list each authority with its own amount in cents, so each authority is rounded
separately, halves up. `bill_near_total_rate` says how much that choice can matter.

Exemptions, the assessment cap, early-payment discounts and late penalties are state law and belong to `Florida/Filing.lean`. The inputs here are taxable values after exemptions.

### One authority's tax is value times millage, to the nearest cent

- **Law:** s. 192.001(6), Fla. Stat.: "the millage is converted to a decimal number representing one one-thousandth of a dollar and then multiplied by the taxable value of the property".
- **Says:** with the value in cents and the rate in ten-thousandths of a mill, the tax is the unique whole number of cents nearest to value x rate / 10,000,000, halves up; it is never negative and never falls when the value or the rate rises.
- **Why:** unit mistakes (mills taken as percent, or a factor of ten in the fourth decimal) are the classic property tax error.
- **Limits:** rounding to the nearest cent is an assumption; the law is silent.

```lean
theorem levy_correct (x y r s : Int) (hx : 0 ≤ x) (hr : 0 ≤ r) (h : x ≤ y) (hs : r ≤ s) :
    Nearest (levy.run [x, r]) (x * r) 10000000 ∧ 0 ≤ levy.run [x, r] ∧ levy.run [x, r] ≤ levy.run [y, s]
```

### Every row of both charts adds up to its printed total

- **Law:** Property Appraiser, 2025 and 2026 Adopted Millage Rates.
- **Says:** for each of the 38 areas and both years, the rates the rules use (municipal, school, regional and county) sum to the "Total Millage" printed at the end of that row, exactly, to the fourth decimal of a mill.
- **Why:** this checks about 1,000 printed numbers at once. A misread digit, a rate in the wrong row, or a city wrongly given the county fire or library levy would break the sum.
- **Limits:** two mistakes that cancel, or two columns exchanged, would not be seen by the sum. The column of each number was decided by its position on the page.
- **Covers:** CityMillage2026, CityDebtMillage2026, DistrictMillage2026, FireRescueMillage2026, LibraryMillage2026, CityMillage2025, CityDebtMillage2025, DistrictMillage2025, FireRescueMillage2025, LibraryMillage2025

```lean
theorem chart_adds_up : ∀ n : Fin 38,
    chart26.schoolSum + chart26.otherSum n.val = (chart26.totals[n.val]?.getD default).value ∧
    chart25.schoolSum + chart25.otherSum n.val = (chart25.totals[n.val]?.getD default).value
```

### The bill is within half a cent per levy of the exact tax

- **Law:** the adopted charts; rounding by authority is an assumption (the statutes searched are silent).
- **Says:** for any chart, any school value, any other value and any area, the sum of separately rounded levies differs from (school value x school rates + other value x other rates) by at most half a cent for each levy that exists in that area.
- **Why:** thirteen separate roundings allow up to 6.5 cents of error against the unrounded chart total. This tolerance alone cannot detect a missing or duplicated small levy.
- **Limits:** city and county levies share one taxable value here. That is right for ordinary business property; a few exemptions differ between city and county.
- **Covers:** PropertyTaxCity2026, PropertyTaxSchools2026, PropertyTaxRegional2026, PropertyTaxCounty2026, PropertyTaxBill2026, PropertyTaxCity2025, PropertyTaxSchools2025, PropertyTaxRegional2025, PropertyTaxCounty2025, PropertyTaxBill2025

```lean
theorem bill_near_exact (c : Chart) (s x n : Int) :
    2 * (s * c.schoolSum + x * c.otherSum n) - 10000000 * c.levies n ≤ 20000000 * c.bill.run [s, x, n] ∧
    20000000 * c.bill.run [s, x, n] ≤ 2 * (s * c.schoolSum + x * c.otherSum n) + 10000000 * c.levies n
```

### With one taxable value, the bill is the printed total millage within half a cent per levy

- **Law:** the "Total Millage" column of the two charts.
- **Says:** when the school value equals the other value, the bill for each of the 38 areas is within half a cent per levy (11 to 14 levies, so at most seven cents) of value x printed total millage.
- **Why:** many calculators multiply by the total millage. This says exactly how good that shortcut is, and that it is only valid when both values are equal.
- **Limits:** none beyond the rounding assumption.

```lean
theorem bill_near_total_rate (n : Fin 38) (x : Int) :
    (2 * (x * (totals26[n.val]?.getD default).value) - 10000000 * 14 ≤ 20000000 * chart26.bill.run [x, x, n.val] ∧
     20000000 * chart26.bill.run [x, x, n.val] ≤ 2 * (x * (totals26[n.val]?.getD default).value) + 10000000 * 14) ∧
    (2 * (x * (totals25[n.val]?.getD default).value) - 10000000 * 14 ≤ 20000000 * chart25.bill.run [x, x, n.val] ∧
     20000000 * chart25.bill.run [x, x, n.val] ≤ 2 * (x * (totals25[n.val]?.getD default).value) + 10000000 * 14)
```

### A higher taxable value never lowers the bill, and no value means no tax

- **Law:** none; sanity property.
- **Says:** for each area and both years, the bill does not fall when either taxable value rises, is never negative, and is zero when both values are zero.
- **Why:** a table error such as a negative or misplaced rate would show up here.

```lean
theorem bill_mono (n : Fin 38) (c : Chart) (hc : c ∈ [chart26, chart25]) (s t x y : Int) (hs : 0 ≤ s) (hx : 0 ≤ x) (h1 : s ≤ t) (h2 : x ≤ y) :
    c.bill.run [0, 0, n.val] = 0 ∧ 0 ≤ c.bill.run [s, x, n.val] ∧ c.bill.run [s, x, n.val] ≤ c.bill.run [t, y, n.val]
```

### Counterexample: value times total millage is not the bill

- **Law:** the 2026 chart, code 0101 (Miami, Downtown Development Authority), total 20.3344 mills.
- **Says:** on a taxable value of $1,616,800 the separately rounded levies add up to $32,876.62 while value x total millage gives $32,876.66; on $1,395,015 they give $28,366.83 against $28,366.79. The shortcut is four cents too high in one case and four cents too low in the other.
- **Why:** a program that multiplies once by the total rate will not reconcile with the lines of a tax bill, although it is within the bound of `bill_near_total_rate`.
- **Limits:** which of the two the Tax Collector's system does was not confirmed; the bill prints one amount per authority.

```lean
theorem total_rate_is_not_the_bill :
    chart26.bill.run [161680000, 161680000, 1] = 3287662 ∧ levy.run [161680000, 203344] = 3287666 ∧
    chart26.bill.run [139501500, 139501500, 1] = 2836683 ∧ levy.run [139501500, 203344] = 2836679
```

### No adopted operating rate breaks the 10-mill limit

- **Law:** s. 200.081, Fla. Stat.: "No municipality shall levy ad valorem taxes ... in excess of 10 mills, except for voted levies"; s. 200.071(1) sets the same limit for counties.
- **Says:** in both years every municipal operating rate and the county operating rate are at most 10 mills. The highest is Biscayne Park, 9.3000 in 2025 and 9.2000 in 2026.
- **Why:** compares the chart with a statute written independently of it; a digit in the wrong place would usually break the limit.
- **Limits:** voted debt levies are outside the limit and are not included.

```lean
theorem ten_mill_limit : ∀ n : Fin 38, ∀ c ∈ [chart26, chart25],
    c.cityRate.run [(n.val : Int)] ≤ millLimit.value ∧ c.county.value ≤ millLimit.value ∧ c.cityRate.run [(n.val : Int)] ≤ (if c.year = "2025" then 93000 else 92000)
```

### North Bay Village's debt rate is two debts added together

- **Law:** footnote of the 2026 chart, "North Bay Village Combined debt Millages (0.9220, 1.2439)".
- **Says:** the two printed debt rates sum to the 2.1659 mills in the table.
- **Why:** the bill may show two lines where the rule rounds once, so this one row can differ by a cent more than the others.
- **Limits:** whether the bill prints one line or two was not confirmed.

```lean
theorem northBay_debt : northBayDebtA.value + northBayDebtB.value = chart26.cityDebtRate.run [25]
```

### From 2025 to 2026 only two county-wide rates changed: both debt levies fell

- **Law:** the two charts.
- **Says:** school operating and voted, all four regional rates, county operating, fire, library and Children's Trust are equal in both years; the school debt rate fell by 0.0100 mill and the county debt rate by 0.0234 mill.
- **Why:** a year-to-year comparison of two separate documents. It explains the change of 0.0334 mill seen in every area whose own city rates did not move.

```lean
theorem countywide_change :
    chart26.schoolOp.value = chart25.schoolOp.value ∧ chart26.schoolVoted.value = chart25.schoolVoted.value ∧ chart26.water.value = chart25.water.value ∧
    chart26.everglades.value = chart25.everglades.value ∧ chart26.basin.value = chart25.basin.value ∧ chart26.find.value = chart25.find.value ∧
    chart26.county.value = chart25.county.value ∧ chart26.fire.value = chart25.fire.value ∧ chart26.library.value = chart25.library.value ∧
    chart26.children.value = chart25.children.value ∧ chart25.schoolDebt.value - chart26.schoolDebt.value = 100 ∧
    chart25.countyDebt.value - chart26.countyDebt.value = 234
```

Supporting lemmas: `levy_eval`, `levy_zero`, `levy_none`, `levy_err`, `rates_nonneg`, `Chart.bill_eval`, `one_le`.


## Official examples for rules of other files

Source: [`proofs/TaxKernel/OfficialExamples.lean`](TaxKernel/OfficialExamples.lean)

Worked examples that the Treasury prints in its regulations, for rules on S corporations, withholding, deposits, estimated tax and retirement plans. The inputs and the result of each are copied from the regulation and never from our program.
An example is used only if the amounts on which its result depends are the same in the law of today. Examples for all other rules stand in the file of the rule.

### Official example: of $20,000 built-in gain, $9,600 is taxed now and $10,400 next year

- **Law:** 26 CFR 1.1374-2(e) (federal/cfr/t26/part1.txt): "a net unrealized built-in gain of $50,000", "a pre-limitation amount of $20,000", "a taxable income limitation of $9,600"; "X's net recognized built-in gain for 1996 is $9,600, because that is the least of the three amounts"; "a recognized built-in gain carryover to 1997 of $10,400".
- **Says:** the two rules give $9,600 and $10,400, and together they are the $20,000.
- **Why:** the inputs and both results are copied from the regulation. It is the case in which taxable income is the least of the three limits.

```lean
theorem builtIn_official :
    builtInRecognized.run [5000000, 0, 2000000, 960000] = 960000 ∧ builtInCarry.run [5000000, 0, 2000000, 960000] = 1040000
```

### Official example: excess net passive income of $45,000, and of $150 when taxable income is not lower

- **Law:** 26 CFR 1.1375-1(f), Examples 1 and 2 (federal/cfr/t26/part1.txt): "total gross receipts of $200,000, passive investment income of $100,000", $10,000 of expenses, "The amount of excess net passive investment income is $45,000 ($90,000 × (50,000 / 100,000))"; "tax-exempt income of $400, its only passive income, gross receipts of $1,000 and taxable income of $250", "excess net income for the taxable year would total $150".
- **Says:** the first example gives $45,000 for every taxable income of at least $45,000. The second gives $150.
- **Why:** the inputs and results are copied from the regulation. The second example shows that income free of tax still counts as passive income here.
- **Limits:** the first example does not print the taxable income. The law caps the result at taxable income, so the theorem says from which taxable income on the printed amount holds.

```lean
theorem passive_official (t : Int) (h : 4500000 ≤ t) :
    excessPassive.run [20000000, 10000000, 9000000, t, 0] = 4500000 ∧ excessPassive.run [100000, 40000, 40000, 25000, 0] = 15000
```

### Official example: 3.8% of $20,000 is $760

- **Law:** 26 CFR 1.1411-2(b)(2) (federal/cfr/t26/part1.txt): an unmarried person with income of "$190,000, which includes $50,000 of net investment income" has "a zero tax"; with income of "$220,000, which includes $50,000 of net investment income, then the individual has a section 1411 tax of $760".
- **Says:** the rule gives nothing in the first year and $760 in the second.
- **Why:** the inputs and results are copied from the regulation. In the second year the income above $200,000 is less than the investment income, so the smaller amount is taxed.

```lean
theorem netInvestment_official : netInvestment.run [5000000, 19000000, 0] = 0 ∧ netInvestment.run [5000000, 22000000, 0] = 76000
```

### Official example: $4,600,000 for a fuel station is deducted in full

- **Law:** 26 CFR 1.168(k)-2(b)(5)(viii)(E), Example 5 (federal/cfr/t26/part1.txt): "total expenditures of $4,600,000 qualify for the 100-percent additional first year depreciation deduction".
- **Says:** with a cost of $3,000,000 + $1,600,000 and nothing deducted under section 179, the rule deducts $4,600,000.
- **Why:** the inputs and the result are copied from the regulation.
- **Limits:** the example is about property placed in service in 2019. The rate of 100 percent went down after 2022 and came back for property acquired after January 19, 2025, which is a condition of the rule.

```lean
theorem bonus_official : bonus.run [300000000 + 160000000, 0] = 460000000
```

### Official example: when no tax is withheld from a winning bet

- **Law:** 26 CFR 31.3402(q)-1(f), Examples 1, 11, 12 and 13 (federal/cfr/t26/part31.txt): a $1 lottery ticket that wins $5,001: "the proceeds of the wager ($5,001—$1) are not greater than $5,000"; $8,000 won on bets of $2,000 at jai alai: "the proceeds from the wager are not at least 300 times as great as the amount wagered"; $5,040 won on $120 at the dog track: "which is below the section 3402(q) withholding threshold"; $5,020 won on a $12 bet: "the amount of the proceeds of $5,008 ($5,020 − $12) is greater than $5,000 and is at least 300 times as great as the amount wagered".
- **Says:** nothing is withheld in the first three cases. In the fourth, tax is withheld.
- **Why:** the inputs and the answers are copied from the regulation. Two cases fail the $5,000 test only because the bet is subtracted first, and one fails the test of 300 times.
- **Limits:** the amounts that the regulation prints for the taxed cases use 20 and 25 percent. The rate is 24 percent today, so for the fourth case only the answer is compared and not the amount.

```lean
theorem gambling_official :
    gambling.run [500100, 100, 0] = 0 ∧ gambling.run [800000, 200000, 1] = 0 ∧ gambling.run [504000, 12000, 1] = 0 ∧ 0 < gambling.run [502000, 1200, 1]
```

### Official example: who deposits payroll tax monthly, semiweekly or on the next day

- **Law:** 26 CFR 31.6302-1(d), Examples 1 to 4 (federal/cfr/t26/part31.txt): "A reported aggregate employment tax liabilities of $42,000", "A is a monthly depositor for the entire calendar year"; "B reported aggregate employment tax liabilities of $88,000", "B is a semi-weekly depositor"; "Employer C accumulates $110,000 in employment taxes", "must be satisfied by the next business day" and "C becomes subject to that rule as of January 11"; D owes $115,000 on Monday and "an additional and separate deposit obligation of $30,000" on Tuesday.
- **Says:** $42,000 in the lookback period makes a monthly depositor and $88,000 a semiweekly one. $110,000 on one day is due on the next business day, and makes the employer a semiweekly depositor whatever the lookback period shows. $115,000 is due on the next day; the later $30,000 is not.
- **Why:** the inputs and answers are copied from the regulation. The last case shows that the count starts again after a next-day deposit.

```lean
theorem deposits_official (lookbackTax : Int) :
    semiweekly.run [4200000, 0] = 0 ∧ semiweekly.run [8800000, 0] = 1 ∧ nextDay.run [11000000] = 1 ∧ semiweekly.run [lookbackTax, 11000000] = 1 ∧
    nextDay.run [11500000] = 1 ∧ nextDay.run [3000000] = 0
```

### Official example: a corporation's four installments, small and large

- **Law:** 26 CFR 1.6655-1(j), Example 2, and 1.6655-3(e) (federal/cfr/t26/part1.txt). Small: tax of $70,000 after $90,000 the year before, "Amount of estimated tax required to be paid on or before each installment date (25% of $70,000) = $17,500". Large: tax of $1,152,600 after $652,800, first installment "(25% of $652,800) = $163,200", second "(25% of $1,152,600 plus the recapture amount under section 6655(d)(2)(B) of $124,950", "= $413,100", third and fourth "(25% of $1,152,600) = $288,150".
- **Says:** a corporation whose income was always under $1,000,000 owes $17,500 on each of the four dates. A corporation with $1,000,000 or more in one of the last three years owes $163,200, $413,100, $288,150 and $288,150.
- **Why:** the inputs and results are copied from the regulation. In the large case the first installment may use last year's lower tax, and the second makes up for it.
- **Limits:** the regulation says of the first corporation only that it is not large, and prints no income; the theorem covers every income under the limit. For the second it prints monthly incomes that add up to $1,920,000 for 2008. The regulation's own second method, for seasonal income, is not covered by the rule.

```lean
theorem installments_official (income large : Int) (h : income < 100000000) (hl : 100000000 ≤ large) :
    [1, 2, 3, 4].map (fun n => corpInstallment.run [7000000, 9000000, 1, income, n]) = [1750000, 1750000, 1750000, 1750000] ∧
    [1, 2, 3, 4].map (fun n => corpInstallment.run [115260000, 65280000, 1, large, n]) = [16320000, 41310000, 28815000, 28815000]
```

### Official example: $37 for a foreign partner's $100

- **Law:** 26 CFR 1.1446-3(e)(4)(i), Example 1 (federal/cfr/t26/part1.txt): "$100 of ECTI allocated to B", a nonresident alien; "$9.25 (.25 × ($100 × .37))" for each of the four installments; "PRS was required to have paid 1446 tax of $37".
- **Says:** the rule gives $37 for the year, which is four times $9.25.
- **Why:** the inputs and the result are copied from the regulation, which states the rate of 37 percent for a person.

```lean
theorem partner_official : partner.rule.run [10000, 0] = 3700 ∧ partner.rule.run [10000, 0] = 4 * 925
```

### Official example: a pension contribution that is $85,918 short costs $8,592

- **Law:** 26 CFR 54.4971(c)-1(g), Example 5(vi) (federal/cfr/t26/part54.txt): "an unpaid minimum required contribution of $85,918 for 2008. The section 4971(a) excise tax is 10% of the unpaid minimum required contribution, or $8,592."
- **Says:** the rule gives $8,591.80, which is $8,592 in whole dollars.
- **Why:** the inputs and the result are copied from the regulation, which prints whole dollars. The return is filled in with whole dollars too.

```lean
theorem planExcise_official : planExcise.rule.run [8591800, 2] = 859180 ∧ lineWhole.run [planExcise.rule.run [8591800, 2]] = 859200
```


## Results that combine several taxes

Source: [`proofs/TaxKernel/Composite.lean`](TaxKernel/Composite.lean)

A business rarely wants one tax. It wants a paycheck, an employer's cost, a corporate year. These rules only call proved rules and combine their results. Their theorems are about the
combination: nothing is lost or counted twice, and the order in which one government's tax reduces another's base is the legal one.

### A paycheck is conserved: take-home pay plus taxes withheld plus benefits in kind equals the wages

- **Law:** IRC 3403 makes the employer liable for exactly what must be withheld; IRC 3401(a): wages include "the cash value of all remuneration (including benefits) paid in any medium other than cash".
- **Says:** take-home pay is between zero and the wages paid in money, and whenever the taxes do not exceed that money, take-home pay, the four taxes and the part not paid in money add up to the wages to the cent.
- **Why:** this is the identity a payroll register is reconciled with. It fails in software that rounds net pay on its own, or that pays out the value of a company car.
- **Limits:** if the employee asks for more extra withholding than the check can bear, take-home pay is zero and the shortfall is not modelled.

```lean
theorem paycheck_conserved (w p st bx o d c e y x b n : Int) (hn : 0 ≤ n ∧ n ≤ w) (h : 0 ≤ withheld.run [w, p, st, bx, o, d, c, e, y, x, b]) :
    0 ≤ netPay.run [w, p, st, bx, o, d, c, e, y, x, b, n] ∧ netPay.run [w, p, st, bx, o, d, c, e, y, x, b, n] ≤ w - n ∧
    (withheld.run [w, p, st, bx, o, d, c, e, y, x, b] ≤ w - n → netPay.run [w, p, st, bx, o, d, c, e, y, x, b, n] + withheld.run [w, p, st, bx, o, d, c, e, y, x, b] + n = w)
```

### An exempt employee still pays Social Security and Medicare

- **Law:** IRC 3402(n); IRS Pub. 15-T (2026): with the claim on Form W-4 there is "no federal income tax withheld"; IRC 3101 has no such exception.
- **Says:** of $2,000 every two weeks an exempt single employee has $153.00 withheld and takes home $1,847.00; without the claim $309.15 and $1,690.85. With $200 going to a 401(k) plan, income tax withholding falls by $24.00 and the other taxes stay. If $300 of the $2,000 is the use of a car, take-home pay falls by exactly $300.
- **Why:** this rule once took $309.15 from the exempt employee as well.

```lean
theorem paycheck_exempt : withheld.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 1, 0] = 15300 ∧ netPay.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0] = 184700 ∧
    withheld.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0] = 30915 ∧ netPay.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] = 169085 ∧
    withheld.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 0, 20000] = 28515 ∧ netPay.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0, 30000] = 139085
```

### Required taxes never exceed 46% of a paycheck (plus two cents of rounding), so take-home pay is never negative

- **Law:** top rates of 37% (IRC 1(j)(2)), 6.2%, 1.45% and 0.9% (IRC 3101).
- **Says:** for an employee with no other income and no extra amount on Form W-4, the four withheld taxes lie between zero and 46% of the wages plus two cents, and never exceed the wages.
- **Why:** a system-wide check over all four rules at once. Sign errors, unit errors or an overlap between the Social Security and Additional Medicare ranges would break it.
- **Limits:** other income (Step 4a) and extra withholding (Step 4c) can exceed a small paycheck; they are excluded here. So is a nonresident alien, for whom Pub. 15-T adds pay that was never earned; that is a condition of the rule.

```lean
theorem withheld_bounds (w p st bx d c y x b : Int) (hw : 0 ≤ w) (hp : 1 ≤ p) (hd : 0 ≤ d) (hc : 0 ≤ c) (hb : 0 ≤ b) :
    0 ≤ withheld.run [w, p, st, bx, 0, d, c, 0, y, x, b] ∧ 100 * withheld.run [w, p, st, bx, 0, d, c, 0, y, x, b] ≤ 46 * w + 200 ∧
    withheld.run [w, p, st, bx, 0, d, c, 0, y, x, b] ≤ w
```

### The employer's payroll taxes are the sum of the four, never more than 20.05% of wages

- **Law:** 6.2% + 1.45% (IRC 3111), at most 6% FUTA (IRC 3301), at most 6.4% reemployment tax for an employer without a penalty rate (s. 443.131: 5.4%, plus 1% with a short-time compensation plan).
- **Says:** the total is non-negative and at most 20.05% of the paycheck plus two cents, for every year-to-date position, credit reduction and Florida rate.
- **Why:** gives a business a safe upper limit for budgeting, valid for any employee.
- **Limits:** an employer who is already at the highest rate and broke the rules on moving employees to another employer's record pays 2% more (s. 443.131(3)(g)3.a.). The rule accepts no such rate, and that there is none is a condition.

```lean
theorem employer_bounds (w y cr r : Int) (hw : 0 ≤ w) (hc : 0 ≤ cr ∧ cr ≤ 5400) (hr : 0 ≤ r ∧ r ≤ 6400) :
    0 ≤ employerTaxes.run [w, y, cr, r] ∧ 10000 * employerTaxes.run [w, y, cr, r] ≤ 2005 * w + 20000
```

### Corporate year: Florida's tax is computed on income before itself, and the federal tax on income after the Florida tax that is deducted this year

- **Law:** IRC 164(a)(3) allows a deduction for state income taxes "for the taxable year within which paid or accrued"; s. 220.13(1)(a)1. adds back to Florida's base "the amount of any tax upon or measured by income ... paid or accrued as a liability to the District of Columbia or any state of the United States which is deductible from gross income" for federal purposes.
- **Says:** federal tax is the nearest cent to 21% of income less the deduction. The deduction is this year's Florida tax, which depends only on the five answers of the Florida rule, or nothing if that tax is deducted in a later year, plus tax of other years that is deducted now. There is no circular computation.
- **Why:** the two bases refer to each other, and spreadsheets often solve this by iteration or ignore the deduction. The add-back removes the circle.

```lean
theorem corporate_order (i a g d m l o : Int) :
    Nearest (corporateFederal.run [i, a, g, d, m, l, o]) (max 0 (i - (if l = 1 then 0 else Florida.corporateTax.run [i, a, g, d, m]) - o) * 21000) 100000 ∧
    corporateBoth.run [i, a, g, d, m, l, o] = Florida.corporateTax.run [i, a, g, d, m] + corporateFederal.run [i, a, g, d, m, l, o]
```

### A Florida tax that is deducted next year does not lower this year's federal tax

- **Law:** IRC 164(a), 461; 26 CFR 1.461-4(g)(6).
- **Says:** on $100,000 of income, all in Florida, the federal tax is $20,422.50 if the Florida tax of $2,750.00 is deducted this year and $21,000.00 if it is deducted later; both taxes together are $23,172.50 or $23,750.00.
- **Why:** these rules once deducted the tax of the year in every case.

```lean
theorem corporate_deducted_later : corporateFederal.run [10000000, 1000000, 0, 0, 0, 0, 0] = 2042250 ∧ corporateFederal.run [10000000, 1000000, 0, 0, 0, 1, 0] = 2100000 ∧
    corporateBoth.run [10000000, 1000000, 0, 0, 0, 0, 0] = 2317250 ∧ corporateBoth.run [10000000, 1000000, 0, 0, 0, 1, 0] = 2375000 ∧
    corporateFederal.run [10000000, 1000000, 0, 0, 0, 1, 275000] = 2042250
```

### For a Florida-only corporation, earning more always leaves at least as much after tax

- **Law:** IRC 11(b); ss. 220.11, 220.14.
- **Says:** for a full year with the whole $50,000 exemption and incomes x ≤ y, with the Florida tax deducted in the same year, income after both taxes at y is at least that at x, to the cent. The combined tax never exceeds 25.345% of income (21% + 5.5% x 79%) plus one cent.
- **Why:** rules out a cliff, including at the $50,000 exemption, and gives the true combined top rate; adding 21 and 5.5 to 26.5 overstates it.

```lean
theorem corporate_no_cliff (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    x - corporateBoth.run [x, 1000000, 0, 0, 0, 0, 0] ≤ y - corporateBoth.run [y, 1000000, 0, 0, 0, 0, 0] ∧
    100000 * corporateBoth.run [x, 1000000, 0, 0, 0, 0, 0] ≤ 25345 * x + 100000
```

### Self-employment tax: 12.4% up to the wage base plus 2.9%, on exactly 92.35% of profit, rounded once

- **Law:** IRC 1401(a), (b)(1); 1402(a)(12), (b); 26 CFR 301.6313-1 (fractions of a cent count until the end).
- **Says:** for a profit whose net earnings reach $400, the tax is the nearest cent to 12.4% of min(0.9235 profit, $184,500 - wages) plus 2.9% of 0.9235 profit; below that it is zero.
- **Why:** this is the owner's largest payroll-type tax. Rounding net earnings first can move the result by a cent.

```lean
theorem seTax_correct (p w : Int) :
    (40000 * 10000 ≤ p * 9235 → Nearest (seTax.run [p, w]) (min (p * 9235) (max 0 (18450000 - w) * 10000) * 124 + p * 9235 * 29) 10000000) ∧
    (p * 9235 < 40000 * 10000 → seTax.run [p, w] = 0)
```

### Filling in Schedule SE line by line gives the same tax to within one cent

- **Law:** Schedule SE (Form 1040) computes net earnings, the Social Security part and the Medicare part on separate lines.
- **Says:** rounding each of the three lines to the cent and adding differs from the exact tax by at most one cent, for every profit and any wages.
- **Why:** two correct programs may disagree by this cent. The theorem says how far apart they can be, so a larger difference is a bug.

```lean
theorem seTax_lines (p w : Int) :
    seTax.run [p, w] - 1 ≤ seSs.run [seNet.run [p], w] + seMed.run [seNet.run [p]] ∧
    seSs.run [seNet.run [p], w] + seMed.run [seNet.run [p]] ≤ seTax.run [p, w] + 1
```

### Owner's taxable income: deductions come off once each, and never push it below zero

- **Law:** IRC 164(f)(1) ("one-half of the taxes imposed by section 1401"), IRC 63(b), (c), (f).
- **Says:** the result is the larger of zero and income - (half the self-employment tax, to the nearest cent) - standard deduction - business income deduction - the other deductions of people who do not itemize. The standard deduction is that of the rule `StandardDeduction` for the same answers, whatever they are.
- **Why:** deducting the whole self-employment tax, or forgetting the half, is a common error in owner estimates.

```lean
theorem ownerTaxable_correct (i s q st sp n dep e o : Int) :
    ∃ h, Nearest h s 2 ∧ ownerTaxable.run [i, s, q, st, sp, n, dep, e, o] = max 0 (i - h - standardDeduction.run [st, sp, n, dep, e] - q - o)
```

### A separate return next to a spouse who itemizes: no standard deduction

- **Law:** IRC 63(c)(6)(A).
- **Says:** $50,000 of income stays $50,000 of taxable income, and is $33,900 if neither spouse itemizes.
- **Why:** this rule once gave $33,900 in both cases.

```lean
theorem ownerTaxable_spouse_itemizes : ownerTaxable.run [5000000, 0, 0, 3, 1, 0, 0, 0, 0] = 5000000 ∧ ownerTaxable.run [5000000, 0, 0, 3, 0, 0, 0, 0, 0] = 3390000
```

### Qualified business income is profit after the deductible half of the self-employment tax and the owner's other business deductions, and a loss stays a loss

- **Law:** IRC 164(f)(1); 199A(c)(2): a net amount "less than zero ... shall be treated as a loss from a qualified trade or business in the succeeding taxable year"; (c)(3)(B), (c)(4)(D); 26 CFR 1.199A-3(b)(1)(vi) counts "the deductible portion of the tax on self-employment income under section 164(f), the self-employed health insurance deduction under section 162(l), and the deduction for contributions to qualified retirement plans" as deductions of the business.
- **Says:** the result is profit - (half the self-employment tax, to the nearest cent) - owner's deductions - items that do not count - loss carried over, using the same half as the owner's taxable income. A loss of $1,000 gives -$1,000.
- **Why:** taking 20% of the full profit overstates the deduction. Using one shared half keeps the two places on the return consistent. A floor at zero, which this rule once had, loses the amount to carry forward.
- **Limits:** how much of the owner's deductions belongs to which business is for the caller. The loss of a service business of an owner above the income threshold is not carried, or only in part (26 CFR 1.199A-5(a)(2)); the conditions of the rule exclude it, see `qbiIncome_service_loss`.

```lean
theorem qbiIncome_correct (p s d x l : Int) :
    (∃ h, Nearest h s 2 ∧ qbiIncome.run [p, s, d, x, l] = p - h - d - x - l ∧ ∀ q st sp n dep e o, ownerTaxable.run [p, s, q, st, sp, n, dep, e, o] = max 0 (p - h - standardDeduction.run [st, sp, n, dep, e] - q - o)) ∧
    qbiIncome.run [-100000, 0, 0, 0, 0] = -100000
```

### What a carried loss does in the next year, and when it must stay out

- **Law:** IRC 199A(c)(2) (a loss counts in the next year); 26 CFR 1.199A-5(a)(2): of a specified service business "no qualified business income (QBI) ... may be taken into account by any individual whose taxable income exceeds the phase-in range".
- **Says:** a loss of $1,000 gives -$1,000. Entered next year beside a profit of $100,000, it leaves $99,000; without it, $100,000.
- **Why:** a baker's loss is carried, so the next year starts from $99,000. A consultant with $400,000 of taxable income had a loss that never counts, so the next year starts from $100,000. The rule gave -$1,000 to both and called it carried. A condition now asks whether the owner may use the result.
- **Covers:** QualifiedBusinessIncome

```lean
theorem qbiIncome_service_loss : qbiIncome.run [-100000, 0, 0, 0, 0] = -100000 ∧ qbiIncome.run [10000000, 0, 0, 0, 100000] = 9900000 ∧ qbiIncome.run [10000000, 0, 0, 0, 0] = 10000000
```

### Equipment worth up to $25,000 is not taxed, and above that only the excess is

- **Law:** s. 196.183(1), Fla. Stat.
- **Says:** the taxable value is zero for assessed values up to $25,000 and exactly $25,000 less than the assessed value above it.
- **Why:** the exemption is an amount taken off, not a cliff: one dollar over the limit adds one dollar of taxable value.
- **Limits:** one return per site; the assessed value is set by the Property Appraiser and is an input.

```lean
theorem tangibleTaxable_correct (a : Int) :
    (a ≤ 2500000 → tangibleTaxable.run [a] = 0) ∧ (2500000 ≤ a → tangibleTaxable.run [a] = a - 2500000)
```

Supporting lemmas: `withheld_plain`, `seTax_eval`.


## Rules for a whole sale: several items, and restaurants of any age

Source: [`proofs/TaxKernel/Business/Sales.lean`](TaxKernel/Business/Sales.lean)

The sales tax rule of `MiamiDade/Local.lean` takes one price. An invoice can have several items, each with its own $5,000 limit for the county surtax (s. 212.054(2)(b)1., Fla. Stat.).
The rule for the 1% tax there asks for the collection period, so its user has to know the result of the projection for a new restaurant (s. 212.0306(2)(a)3.). The rule here asks for the age of the place and its revenue, and
works the period out (`homelessSale_period`). The plans use these rules.

### The 1% tax on a new restaurant: always for 45 days, then by its own projection, and last year's revenue only once there is a last year

- **Law:** s. 212.0306(2)(a)1. (last year's revenue), (2)(a)3. ("Each newly opened establishment must collect the tax ... for 45 days commencing with its first day of business. After such time a newly opened business may cease collecting the tax if its projected gross annual revenues are $400,000 or less."), (2)(b) (veterans' organizations), (2)(d) (the resort-tax cities).
- **Says:** outside the resort-tax cities and for a seller that is no veterans' organization, the rule gives the tax by last year's revenue for an older place; the nearest cent to 1% in the first 45 days, whatever the revenue; and later 1% exactly if the revenue of the first 45 days, times 365 and divided by 45 without rounding, is above $400,000. It gives zero for a veterans' organization and in the cities.
- **Why:** a new restaurant has no revenue last year. The earlier question about last year's revenue alone made every new restaurant exempt, although it owes the tax from the first day (review 003, point 20).
- **Limits:** a new place may stop collecting, it need not; the rule takes it that it does. The notices to the tax collector are not checked.

```lean
theorem homelessSale_correct (x r g : Int) :
    homelessSale.run [x, 0, r, g, 0, 0] = homelessTax.run [x, r, 0, 0] ∧ Nearest (homelessSale.run [x, 1, r, g, 0, 0]) (x * 1000) 100000 ∧
    (40000000 * 45 < g * 365 → Nearest (homelessSale.run [x, 2, r, g, 0, 0]) (x * 1000) 100000) ∧ (g * 365 ≤ 40000000 * 45 → homelessSale.run [x, 2, r, g, 0, 0] = 0) ∧
    (∀ k p, homelessSale.run [x, k, r, g, 1, p] = 0) ∧ (∀ k w p, p ≠ 0 → homelessSale.run [x, k, r, g, w, p] = 0)
```

### The two rules for the 1% tax agree, whichever way the age of a restaurant is asked

- **Law:** s. 212.0306(2)(a)1. and 3., Fla. Stat.
- **Says:** for a seller that is no veterans' organization, HomelessTaxOnSale is HomelessDomesticViolenceTax for the collection period that follows from the age: the annual test for an older place, "first 45 days" for a new one, and later "continuing collection" or "exempt under the projection", as HomelessTaxNewBusinessMustContinue decides.
- **Why:** the two rules were written by different authors at the same time, one from the age and the revenue, the other from the period. Agreement in every case is a check on both.
- **Limits:** January has periods of its own in the other rule. Here the user enters the revenue of the year before last, which gives the status that is still in force.

```lean
theorem homelessSale_period (x r g p : Int) :
    homelessSale.run [x, 0, r, g, 0, p] = homelessTax.run [x, r, p, 0] ∧ homelessSale.run [x, 1, r, g, 0, p] = homelessTax.run [x, r, p, 3] ∧
    homelessSale.run [x, 2, r, g, 0, p] = homelessTax.run [x, r, p, if homelessStart.run [g] = 1 then 5 else 4]
```

### The $5,000 limit counts for each item on an invoice, not for the invoice

- **Law:** s. 212.054(2)(b)1., Fla. Stat.: "The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax."
- **Says:** the tax on an invoice is the nearest cent to 6% of the total plus 1% of its surtaxed part. For one item it is MiamiDadeSalesTax for a single item, and with everything surtaxed it is MiamiDadeSalesTax without the limit. Two items of $3,000 owe $420.00, while one item of $6,000 owes $410.00. State part and county part add up to the tax.
- **Why:** the business layer took one price for a whole invoice, so two items of $3,000 were taxed as one of $6,000 and $10 too little was collected (review 003, point 20).

```lean
theorem invoice_correct (p t : Int) :
    Nearest (invoiceTax.run [p, t]) (p * 6000 + min t p * 1000) 100000 ∧ invoiceTax.run [p, surtaxedPart.run [p]] = salesTaxHere.run [p, 1] ∧ invoiceTax.run [p, p] = salesTaxHere.run [p, 0] ∧
    Florida.salesTaxState.run [p] + invoiceCountyPart.run [p, t] = invoiceTax.run [p, t] ∧
    invoiceTax.run [600000, surtaxedPart.run [300000] + surtaxedPart.run [300000]] = 42000 ∧ invoiceTax.run [600000, surtaxedPart.run [600000]] = 41000
```


## Estimated income tax when this year's profit is not known yet

Source: [`proofs/TaxKernel/Business/Estimates.lean`](TaxKernel/Business/Estimates.lean)

A corporation pays its income tax in four parts during the year, before it knows the year's profit. Both governments offer a safe way out: payments based on *last* year are never short, whatever this year brings
(IRC 6655(d)(1)(B)(ii); s. 220.34(2)(d)1., Fla. Stat.). The two rules here give these payments. They do not ask for this year's profit, so nobody can enter the wrong year.
`CorporateEstimatedInstallment` and `FloridaCorporateInstallment` give the parts when this year's tax is known or estimated.

### Federal payments based on last year are enough for every possible tax of this year

- **Law:** IRC 6655(d)(1): the required installment is "25 percent of the required annual payment", and that payment is "the lesser of" this year's tax and "100 percent of the tax shown on the return of the corporation for the preceding taxable year".
- **Says:** for last year's tax p and every tax c of this year, four times the payment is at least the smaller of c and p. The payment is also at least what CorporateEstimatedInstallment asks on each of the four dates, if last year counts and the corporation is not large. It is never a cent more than needed: four times the payment is less than p plus four cents.
- **Why:** the year on which a payment is based used to be chosen in ordinary code, and no test would have noticed the wrong one. "For every c" is what makes last year the right choice in December, when this year's tax is still unknown.
- **Limits:** a corporation whose tax falls may pay less, by the other rule. The annualized and seasonal methods (6655(e)) are not covered.

```lean
theorem safeInstallment_enough (p c i n : Int) (hp : 0 < p) (hi : i < 100000000) :
    min c p ≤ 4 * safeInstallment.run [p] ∧ 4 * safeInstallment.run [p] < p + 4 ∧ corpInstallment.run [c, p, 1, i, n] ≤ safeInstallment.run [p]
```

### Florida payments based on last year are enough for every possible tax of this year, and add up to last year's tax

- **Law:** s. 220.34(2)(d), Fla. Stat.: no penalty or interest if "the total amount of all such payments made on or before the last date prescribed" reaches what would be due "if the estimated tax were the lesser amount of" the tax on last year's facts at this year's rates and "90 percent of the tax finally due"; s. 220.33(1): "four equal installments".
- **Says:** after n of the four payments, the total paid is n quarters of last year's tax x, rounded up to a cent. So it reaches n quarters of the smaller of x and 90% of this year's tax t, whatever t is. After four payments it is exactly x.
- **Why:** Florida tests the total paid so far, not each payment, so odd cents must go into the early ones. Rounding each quarter to the nearest cent could leave the first payment short.
- **Limits:** the statute asks for a declaration only if the expected tax is above $2,500. Form F-2220 repeats no such limit for last year's tax, so the rule has none either; a company that expects $2,500 or less need not pay (see `installment_sum`).

```lean
theorem floridaSafe_enough (x t : Int) (n : Nat) (hn : n ≤ 4) :
    Ceil (floridaPaid x n) (x * n) 4 ∧ (10 * x ≤ 9 * t → n * (10 * x) ≤ 40 * floridaPaid x n) ∧ (0 ≤ x → 9 * t ≤ 10 * x → n * (9 * t) ≤ 40 * floridaPaid x n) ∧ floridaPaid x 4 = x
```

### Odd cents: $100.01 a year is $25.01 to the IRS each time, and $25.01, then three times $25.00, to Florida

- **Law:** as above.
- **Says:** the four amounts for a tax of $100.01.
- **Why:** figures that can be checked in the head. The IRS tests each payment, Florida the total so far.

```lean
theorem safe_odd_cents : safeInstallment.run [10001] = 2501 ∧ ([1, 2, 3, 4].map fun n => floridaSafeInstallment.run [10001, n]) = [2501, 2500, 2500, 2500]
```

Supporting lemmas: `safeInstallment_eval`, `floridaSafe_eval`.


## The period over which each tax is settled

Source: [`proofs/TaxKernel/Business/Taxes.lean`](TaxKernel/Business/Taxes.lean)

A rule can be right for one paycheck and still be the wrong thing to add up, because the return is quarterly or yearly. Here every rule that the business plans use is listed with the period that one
call covers and the period over which the law, or the form that reports the tax, settles it. The second one is a quotation from the archived source, checked by `tools/lawcheck.py` like every number:
the quoted word ("quarterly", "for each calendar year") has to stand for the period claimed.

If the two periods differ, one call gives an estimate. A plan may show an estimate, marked as one, but `Plan.periodsOk` rejects a plan that adds estimates up to a longer period.

### Every tax used in a plan has one settlement period, taken from the law, and a yearly sum is a sum of settled amounts

- **Law:** the passages quoted in this file, among them IRC 3102(a) ("as and when paid"), the Instructions for Form 941 ("quarterly"), IRC 3301 ("for each calendar year") and s. 443.131(1), Fla. Stat. ("for each calendar quarter").
- **Says:** no rule is listed twice; for each, the quoted word stands for the period claimed; and a rule that adds up a year (for example SocialSecurityEmployerYear) calls only listed rules that are settled for exactly the part it adds, a quarter or a paycheck.
- **Why:** FutaTax on one paycheck is correct and must still not be added up. This makes "may be added up" a property that is checked for each rule instead of a thing to remember.
- **Limits:** that the quoted passage is the one that governs the tax is a reading of the law, not a theorem.

```lean
theorem taxes_have_periods : (Taxes.map (·.rule.fn)).Nodup ∧ ∀ t ∈ Taxes, t.consistent Taxes = true
```

### On a paycheck, the four taxes withheld are final and the employer's four are estimates

- **Law:** IRC 3102(a), 3402(a)(1) for the money withheld; Forms 941 and RT-6 (quarter) and Form 940 (year) for the employer's taxes.
- **Says:** exactly SocialSecurityEmployer, MedicareEmployer, FutaTax and FloridaReemploymentTax are marked as estimates among all rules the plans use.
- **Why:** spelled out, so that a change in the table cannot silently turn an estimate into a settled amount.

```lean
theorem estimates_are : Taxes.filter (·.estimate) = [tSsEmployer, tMedEmployer, tFuta, tRt]
```


## Payroll taxes settled over a quarter or a year

Source: [`proofs/TaxKernel/Business/Payroll.lean`](TaxKernel/Business/Payroll.lean)

The rules in `Federal/Payroll.lean` work on one paycheck. That is what the law asks for the taxes an employer *withholds*. The employer's own taxes are not owed per paycheck:

* Form 941 (each quarter) multiplies the taxable wages of all employees together by the Social Security and Medicare rates. Its line 7 adjusts "for fractions of cents" only for the employee share.
* Form 940 (each year) multiplies the taxable wages of all employees together by 0.006.
* Form RT-6 (each quarter) multiplies the taxable wages of all employees together by the assigned rate.

So the employer's side is rounded once per return, not once per paycheck or per employee. These rules compute the bases and the taxes of the returns for employees who are paid the same amount on
every payday. The yearly amounts withheld are the paychecks added up one by one, because that is the money that really left the employees' pay.

One thing here is an assumption and not law: when `periods` paydays fall in a year, payday number i (counted from 0) is taken to fall in quarter floor(4 i / periods).

### Splitting a year's pay into paychecks neither loses nor adds a cent

- **Law:** none; this is the assumption "the same pay on every payday" made exact.
- **Says:** for every yearly pay and every number of paydays, the paychecks add up to the yearly pay, each payday's year-to-date amount is what was paid on the days before it, and two paychecks never differ by more than one cent.
- **Why:** yearly pay divided by 26 is rarely a whole number of cents. Dropping the remainder would understate the wages of the year by up to 25 cents an employee.

```lean
theorem pay_split (a : Int) (n : Nat) (ha : 0 ≤ a) (hn : 1 ≤ n) :
    sumTo (fun i => payOf.run [a, n, i]) n = a ∧
    (∀ i : Nat, i < n → paidBefore.run [a, n, (i : Int) + 1] = paidBefore.run [a, n, i] + payOf.run [a, n, i]) ∧
    ∀ i : Nat, i < n → a / n ≤ payOf.run [a, n, i] ∧ payOf.run [a, n, i] ≤ a / n + 1
```

### The four quarters of a year add up to the year, whatever the pay schedule, and each yearly limit is used once, also when the business changed hands

- **Law:** IRC 3121(a)(1) and s. 443.1217(2)(a)2., Fla. Stat., set yearly limits, and both count wages of a predecessor: "any remuneration ... paid ... to such individual by such predecessor during such calendar year and prior to such acquisition shall be considered as having been paid by such successor employer"; "paid to the individual by an employer or his or her predecessor". Forms 941 and RT-6 ask for the part that falls in each quarter.
- **Says:** for any yearly pay, any number of paydays and any amount b paid earlier in the year by a predecessor, one employee's quarterly wages add up to the yearly pay; the quarterly Social Security wages to what is left of $184,500 after b, at most the pay; and the quarterly Florida wages to what is left of $7,000 after b, at most the pay. If the predecessor paid $184,500 and the successor $10,000, all of the $10,000 is wages and none of it is taxable under either limit.
- **Why:** the limits are yearly and the returns quarterly. If a quarter forgot the pay of the quarters before it, the limit would be applied four times. The first version of this theorem had no predecessor, and was false for a buyer of a business (research/theorem-checks/round-01.md).
- **Limits:** which payday falls in which quarter is an assumption of the model (see the top of this file). The total does not depend on it. Whether the seller is a predecessor (substantially all the property of the business or of a separate unit was acquired, and the employee worked there right before) is for the user to say.

```lean
theorem quarters_add_up (a n b : Int) (ha : 0 ≤ a) (hn : 1 ≤ n) :
    quarterWages.run [a, n, 0] + quarterWages.run [a, n, 1] + quarterWages.run [a, n, 2] + quarterWages.run [a, n, 3] = a ∧
    quarterSsWages.run [a, n, 0, b] + quarterSsWages.run [a, n, 1, b] + quarterSsWages.run [a, n, 2, b] + quarterSsWages.run [a, n, 3, b] = min a (max 0 (18450000 - b)) ∧
    quarterRtWages.run [a, n, 0, b] + quarterRtWages.run [a, n, 1, b] + quarterRtWages.run [a, n, 2, b] + quarterRtWages.run [a, n, 3, b] = min a (max 0 (700000 - b)) ∧
    ([0, 1, 2, 3].map fun q => (quarterWages.run [1000000, 26, q], quarterSsWages.run [1000000, 26, q, 18450000], quarterRtWages.run [1000000, 26, q, 18450000])) = [(269234, 0, 0), (230772, 0, 0), (269228, 0, 0), (230766, 0, 0)]
```

### The yearly federal unemployment tax does not depend on how pay is split into paychecks, and a predecessor's wages use up the limit

- **Law:** IRC 3301 imposes the tax "for each calendar year"; 3306(b)(1) limits it to the first $7,000 paid "during any calendar year", counting remuneration paid by a predecessor; Form 940 multiplies the year's taxable wages once.
- **Says:** take any two sequences of payments to an employee with the same total, equal or not, weekly or once, after the same amount b from a predecessor. The taxable parts of the payments add up to the same amount, namely YearFutaWages of the total and b, so FutaTaxYear returns the same tax for both. After $7,000 from the predecessor nothing is taxable.
- **Why:** this is what "a yearly tax" means. The first version of the business layer added up 26 rounded paychecks and got $378.01 where Form 940 gives $378.00.

```lean
theorem futa_split_independent (ws vs : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) (hv : ∀ v ∈ vs, 0 ≤ v) (h : ws.sum = vs.sum) (r b : Int) (hb : 0 ≤ b) :
    let taxable := overYear (fun w y => min w (max 0 (700000 - y))) b
    taxable ws = futaWages.run [ws.sum, b] ∧ futaYear.run [taxable ws, r] = futaYear.run [taxable vs, r] ∧ (700000 ≤ b → taxable ws = 0)
```

### Quarterly payroll taxes depend only on what was paid by the end of each quarter

- **Law:** Form 941, lines 5a and 7, and Form RT-6, lines 4 and 5: one multiplication per quarter, on the wages that are still below the yearly limit.
- **Says:** split one quarter's pay into any two sequences of payments with the same total, after the same earlier pay `y`. The Social Security wages and the Florida taxable wages of the quarter are the same, and so are SocialSecurityEmployerQuarter and FloridaReemploymentTaxQuarter.
- **Why:** a business that moves from weekly to monthly pay should not see its quarterly returns change.

```lean
theorem quarter_split_independent (ws vs : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) (hv : ∀ v ∈ vs, 0 ≤ v) (h : ws.sum = vs.sum) (y r : Int) (hy : 0 ≤ y) :
    ssQuarter.run [overYear (fun w y => min w (max 0 (18450000 - y))) y ws] = ssQuarter.run [overYear (fun w y => min w (max 0 (18450000 - y))) y vs] ∧
    rtQuarter.run [overYear (fun w y => min w (max 0 (700000 - y))) y ws, r] = rtQuarter.run [overYear (fun w y => min w (max 0 (700000 - y))) y vs, r]
```

### The employer's returns are 6.2%, 1.45%, the state rate and the FUTA rate of all taxable wages together, rounded once

- **Law:** IRC 3111(a) and (b), 3301, 3302(b), s. 443.131; Instructions for Forms 941, 940 and RT-6.
- **Says:** each quarterly or yearly tax is the nearest cent to its rate times the total taxable wages of all employees.
- **Why:** correctness statement. The base is a total, so the rounding error is at most half a cent for the whole return, not half a cent per employee and paycheck.

```lean
theorem employer_return_correct (t r : Int) :
    Nearest (ssQuarter.run [t]) (t * 6200) 100000 ∧ Nearest (medicareQuarter.run [t]) (t * 1450) 100000 ∧ Nearest (rtQuarter.run [t, r]) (t * r) 100000 ∧
    Nearest (futaYear.run [t, r]) (t * (6000 - (5400 - r))) 100000
```

### For an employer that files Form 941, a year is four quarterly returns, not one yearly product

- **Law:** 26 CFR 31.6011(a)-1(a)(1) and s. 443.131(1), Fla. Stat.: a return for each calendar quarter; 26 CFR 31.6011(a)-1(a)(5)(i): employers "notified of their qualification for the Employers' Annual Federal Tax Program (Form 944) are required to file Form 944" once a year instead.
- **Says:** the yearly employer amounts for Social Security, Medicare and Florida's reemployment tax are the four quarterly taxes added up. For Social Security the sum lies within two cents of 6.2% of the year's taxable wages.
- **Why:** the four returns are the settled amounts. The year is their sum, and this bounds what the four roundings can add.
- **Limits:** not for a Form 944 employer. It rounds once, so its tax can differ by up to two cents: on $1,000.25 a quarter the four returns give $248.08 and one yearly return $248.06. The two federal rules carry this as a condition, after a check of random theorems against the law found the first version, which said "a year is four quarterly returns" without exception, too wide (research/theorem-checks/round-02.md). The bound is stated for Social Security only.

```lean
theorem employer_year (a b c d r : Int) :
    ssYear.run [a, b, c, d] = ssQuarter.run [a] + ssQuarter.run [b] + ssQuarter.run [c] + ssQuarter.run [d] ∧
    medicareYear.run [a, b, c, d] = medicareQuarter.run [a] + medicareQuarter.run [b] + medicareQuarter.run [c] + medicareQuarter.run [d] ∧
    rtYear.run [a, b, c, d, r] = rtQuarter.run [a, r] + rtQuarter.run [b, r] + rtQuarter.run [c, r] + rtQuarter.run [d, r] ∧
    -200000 ≤ 100000 * ssYear.run [a, b, c, d] - 6200 * (a + b + c + d) ∧ 100000 * ssYear.run [a, b, c, d] - 6200 * (a + b + c + d) ≤ 200000
```

### The employer's share agrees with lines 5a and 5c of Form 941, and the FUTA tax with line 8 of Form 940

- **Law:** Instructions for Form 941 (2026): column 1 of line 5a times 0.124 and of line 5c times 0.029, both for all employees together; line 7 adjusts only the employee share for "fractions of cents". Instructions for Form 940 (2026): "multiply line 7 by 0.006".
- **Says:** twice the employer's Social Security and Medicare tax for a quarter differs from line 5a plus line 5c by at most three cents, for any wages, and line 8 of Form 940 is exactly FutaTaxYear without a credit reduction.
- **Why:** the forms print combined rates and never the employer's half. The constants 0.124, 0.029 and 0.006 are read from the forms and the rule uses the statutes' 6.2%, 1.45% and 6% less 5.4%, so a wrong rate on either side would break the statement.
- **Limits:** the form does not say which half gets an odd cent.

```lean
theorem form941_shares (s m : Int) :
    let col2 := halfUp.run [s * line5a.value, 100000] + halfUp.run [m * line5c.value, 100000]
    let ours := 2 * (ssQuarter.run [s] + medicareQuarter.run [m])
    ours - 3 ≤ col2 ∧ col2 ≤ ours + 3 ∧ futaYear.run [s, 0] = halfUp.run [s * form940Rate.value, 100000]
```

### Form RT-89: quarterly tax on taxable wages computed in the theorem

- **Law:** Form RT-89 of the Department of Revenue prints four quarterly reports of an employer with a rate of .0270. Employee 1 earns $3,000 every quarter; employee 2 earns $9,000, $9,000, $6,000 and nothing; employee 3 earns $4,000, $3,000, $7,000 and $500; employee 4 earns $1,000, $2,000, $2,000 and $2,000.
- **Says:** the wages still below $7,000 a year add up to $15,000, $8,000, $3,000 and $2,000, and the tax on line 5 is $405.00, $216.00, $81.00 and $54.00, as printed.
- **Why:** the published worksheet checks the multiplication on each quarter’s taxable wages.
- **Limits:** the theorem’s helper applies the $7,000 annual limit and sums the employees. The quarterly rule takes that total as input.

```lean
theorem rt89_example :
    let taxable (paid : List Int) (q : Nat) : Int := min 700000 (paid.take (q + 1)).sum - min 700000 (paid.take q).sum
    let staff : List (List Int) := [[300000, 300000, 300000, 300000], [900000, 900000, 600000, 0], [400000, 300000, 700000, 50000], [100000, 200000, 200000, 200000]]
    let line4 (q : Nat) : Int := (staff.map (taxable · q)).sum
    [line4 0, line4 1, line4 2, line4 3] = [1500000, 800000, 300000, 200000] ∧
    [rtQuarter.run [line4 0, 2700], rtQuarter.run [line4 1, 2700], rtQuarter.run [line4 2, 2700], rtQuarter.run [line4 3, 2700]] = [40500, 21600, 8100, 5400]
```

### What is withheld in a year is the paychecks added up, within half a cent per paycheck of the yearly rate

- **Law:** IRC 3102(a) (deduct "as and when paid"); 26 CFR 31.3102-1(d) (round each deduction); IRC 3121(a)(1) and 3102(f)(1) (yearly limits); IRS Pub. 15 (2026), section 9: wages of a predecessor count for the wage base and for the $200,000 threshold.
- **Says:** for n paydays, the Social Security, Medicare and Additional Medicare Tax withheld in the year after an amount b from a predecessor, differ from 6.2% of the part of the pay that lies between b and $184,500, 1.45% of the pay and 0.9% of the part above $200,000 by at most n half-cents.
- **Why:** this difference is the one Form 941 line 7 calls "fractions of cents". It is real money that was withheld, so the sum of paychecks is the right answer here, and the bound says how far from the yearly product it can be.

```lean
theorem withheld_year (a b : Int) (n : Nat) (ha : 0 ≤ a) (hn : 1 ≤ n) :
    (2 * (100000 * yearSs.run [a, n, b] - (min (a + b) 18450000 - min b 18450000) * 6200) ≤ 100000 * n ∧ -(100000 * n) ≤ 2 * (100000 * yearSs.run [a, n, b] - (min (a + b) 18450000 - min b 18450000) * 6200)) ∧
    (2 * (100000 * yearMedicare.run [a, n] - a * 1450) ≤ 100000 * n ∧ -(100000 * n) ≤ 2 * (100000 * yearMedicare.run [a, n] - a * 1450)) ∧
    (2 * (100000 * yearAdditional.run [a, n, b] - (max 0 (a + b - 20000000) - max 0 (b - 20000000)) * 900) ≤ 100000 * n ∧ -(100000 * n) ≤ 2 * (100000 * yearAdditional.run [a, n, b] - (max 0 (a + b - 20000000) - max 0 (b - 20000000)) * 900))
```

### Adding up rounded paychecks misses the settled tax by at most half a cent per paycheck, and it does miss

- **Law:** Form 940 is a yearly return and Form 941 a quarterly one; neither is a sum of paychecks.
- **Says:** for one employee with n paydays, FUTA added up from paychecks differs from FutaTaxYear by at most (n + 1) half-cents. It is not zero in general. With $36,000 a year paid every two weeks the paychecks add up to $42.01 of FUTA and the return says $42.00. For nine people who earn $50,000 each, the paychecks add up to $27,899.82 of employer Social Security and the four quarterly returns to $27,900.00.
- **Why:** this is the reason why per-paycheck employer taxes are marked as estimates and may not be added up. The bound says how wrong such a sum can be, the examples that it happens with ordinary numbers.

```lean
theorem paychecks_drift :
    (∀ (a : Int) (n : Nat), 0 ≤ a → 1 ≤ n →
      200000 * (futaPaychecks a n - futaYear.run [futaWages.run [a, 0], 0]) ≤ 100000 * (n + 1) ∧
      -(100000 * (n + 1)) ≤ 200000 * (futaPaychecks a n - futaYear.run [futaWages.run [a, 0], 0])) ∧
    futaPaychecks 3600000 26 = 4201 ∧ futaYear.run [futaWages.run [3600000, 0], 0] = 4200 ∧
    9 * ssPaychecks 5000000 26 = 2789982 ∧ ssYear.run ([0, 1, 2, 3].map fun q => 9 * quarterSsWages.run [5000000, 26, q, 0]) = 2790000
```

### n equal employees owe n times the tax only where the tax is rounded per person

- **Law:** Instructions for Form 941 (2026), lines 5a and 5c, and for Form 940 (2026), line 8: the rate is multiplied by the wages of all employees together. Withholding is per employee (IRC 3102(a)).
- **Says:** for n employees with taxable wages t each, the employer's tax on the return differs from n times the tax on one employee by at most n half-cents plus half a cent, for Social Security, Medicare and FUTA (at the basic rate of 0.6%). For each of these three, it is equal whenever the tax on one employee is a whole number of cents before rounding.
- **Why:** multiplying one employee's rounded tax by the headcount is the obvious shortcut, and the business layer took it. The next theorem shows that it is wrong. The equality was once stated and proved for Social Security alone while the text named no limit (research/theorem-checks/round-03.md).
- **Limits:** nothing is said about Florida's tax here.

```lean
theorem equal_employees (n t : Int) (hn : 0 ≤ n) :
    (200000 * (ssQuarter.run [n * t] - n * ssQuarter.run [t]) ≤ 100000 * (n + 1) ∧ -(100000 * (n + 1)) ≤ 200000 * (ssQuarter.run [n * t] - n * ssQuarter.run [t])) ∧
    (200000 * (medicareQuarter.run [n * t] - n * medicareQuarter.run [t]) ≤ 100000 * (n + 1) ∧ -(100000 * (n + 1)) ≤ 200000 * (medicareQuarter.run [n * t] - n * medicareQuarter.run [t])) ∧
    (200000 * (futaYear.run [n * t, 0] - n * futaYear.run [t, 0]) ≤ 100000 * (n + 1) ∧ -(100000 * (n + 1)) ≤ 200000 * (futaYear.run [n * t, 0] - n * futaYear.run [t, 0])) ∧
    (∀ k, t * 6200 = 100000 * k → ssQuarter.run [n * t] = n * ssQuarter.run [t]) ∧ (∀ k, t * 1450 = 100000 * k → medicareQuarter.run [n * t] = n * medicareQuarter.run [t]) ∧
    (∀ k, t * 600 = 100000 * k → futaYear.run [n * t, 0] = n * futaYear.run [t, 0])
```

### Nine employees do not always owe nine times the tax of one

- **Law:** line 8 of Form 940 and line 5a of Form 941 multiply the total for all employees.
- **Says:** nine employees with $1,000.90 of FUTA wages each owe $54.05 on Form 940, while nine times the rounded $6.01 is $54.09. For Social Security on the same wages it is $558.50 against 9 x $62.06 = $558.54.
- **Why:** a counterexample with ordinary numbers. The old business layer gave the larger amounts.

```lean
theorem headcount_counterexample :
    futaYear.run [9 * 100090, 0] = 5405 ∧ 9 * futaYear.run [100090, 0] = 5409 ∧
    ssQuarter.run [9 * 100090] = 55850 ∧ 9 * ssQuarter.run [100090] = 55854
```

### No health coverage payment without a certified employee, and none below an average of 50 last year

- **Law:** IRC 4980H(a): a payment for a month in which "at least one full-time employee of the applicable large employer has been certified to the employer ... as having enrolled" in a subsidized plan, times the employees "during such month"; (c)(1) (a twelfth of the yearly amount); (c)(2)(A) ("an average of at least 50 full-time employees on business days during the preceding calendar year"); (c)(2)(D) (less 30).
- **Says:** with n full-time employees in each of m months with a certified employee and an average of a last year, the payment is zero if m is zero, zero if a is below 50, zero if n is at most 30, and otherwise m times the payment for one month, rounded to the cent. Fifty employees and no certified employee: nothing. The same employer with twelve such months: $66,800.04.
- **Why:** the first version asked for one headcount and charged twelve months. It took this year's payroll for last year's average and never asked whether anybody had a subsidized plan, so it charged $66,800.04 to an employer that owed nothing (review 005, finding 1).
- **Limits:** the amounts of 2026; the same number of full-time employees in each of the months; no transition or seasonal worker relief (IRC 4980H(c)(2)(B)). An employer that offers coverage which is too expensive or too thin can owe the other payment, AcaPaymentInadequateCoverage.

```lean
theorem acaYear_correct (n a m : Int) :
    acaYear.run [n, a, 0] = 0 ∧ (a < 50 → acaYear.run [n, a, m] = 0) ∧ (n ≤ 30 → acaYear.run [n, a, m] = 0) ∧ (50 ≤ a → acaYear.run [n, a, m] = m * acaNoOffer.run [n, 0]) ∧
    acaYear.run [50, 50, 0] = 0 ∧ acaYear.run [50, 50, 12] = 6680004
```

Supporting lemmas: `paid_eval`, `pay_eval`, `before_eval`, `split_facts`, `paid_eq`, `pay_eq`, `paid_mono`, `paid_ends`, `sumTo_telescope`, `quarter_eval`, `quarterSs_eval`, `quarterRt_eval`, `paidBy_facts`, `taxable_adds_up`, `sumTo_drift`, `yearSs_eval`, `yearMedicare_eval`, `yearAdditional_eval`.


## One list of places

Source: [`proofs/TaxKernel/Business/Places.lean`](TaxKernel/Business/Places.lean)

Miami-Dade County has 34 municipalities and an unincorporated area. The sources spell them in different ways ("Bay Harbor Islands", "BAY HARBOR ISLAND", "1300 Bay Harbor Island"), order them differently and
leave some out, and the Property Appraiser's chart has two rows for three of them. Here every place is listed once, with every spelling that any source or the API uses. The theorems say that a
label names one place only and that in every rate table the label of a row and the name inside the quoted law belong to the same place. The Go lookup is printed from this list; a label that is not in it is
an error, and so is a place that has two rows when the label does not say which.

### A label names exactly one place

- **Law:** none; the names come from the state's and the county's rate tables.
- **Says:** no label occurs twice in the whole list, neither within a place nor in two places, and "elsewhere" is not the name of a place.
- **Why:** the business layer once looked up a millage by label, did not find it and used the first row, the City of Miami. With unique labels a lookup has one answer or none, and none is an error.

```lean
theorem labels_are_unique : (Lookup.map (·.label)).Nodup
```

### Every row of the city charts belongs to one place

- **Law:** Property Appraiser, 2026 Adopted Millage Rates: 38 rows for 35 places, because Miami, Miami Beach and North Miami Beach have a second row for a special district.
- **Says:** the rows assigned to the 35 places are the rows 0 to 37, each once, and the label of each row is one of the labels of its place.
- **Why:** a row without a place could not be found, and a row with two places would give one of them the wrong millage.

```lean
theorem rows_have_places : (Places.flatMap (·.rows)).Nodup ∧ (Places.flatMap (·.rows)).length = MiamiDade.areas.length ∧
    ∀ p ∈ Places, ∀ k ∈ p.rows, ∃ a, MiamiDade.areas[k]? = some a ∧ a ∈ p.all
```

### In every rate table, the label of a row and the name in its quoted source are the same place

- **Law:** Department of Revenue tables of local communications tax rates and of municipal utility taxes; Property Appraiser's charts for 2025 and 2026.
- **Says:** for each of the rows of the ten tables, one place of the list carries both the label shown to the user and the name printed in the archived source next to the rate.
- **Why:** the rates were copied from tables with different orders and spellings. A rate that slipped by one row would sit next to the name of another place, and this would fail.

```lean
theorem table_rows_name_their_place : (∀ r ∈ namedRows, samePlace r = true) ∧ namedRows.length = 305
```

### Only Miami Beach, Bal Harbour and Surfside have their own room and food taxes

- **Law:** s. 125.0104(3)(b) and s. 212.0306(2)(d), Fla. Stat.: the county's taxes do not apply in cities that impose the municipal resort tax.
- **Says:** in the list, exactly these three places have a zone other than 0, and the zone is the position of the same name in the `place` input of the room and food tax rules.
- **Why:** the rules take a number from 0 to 3. This ties the number to the name on both sides.

```lean
theorem zones_are_the_resort_cities :
    (Places.filter fun p => !Nat.beq p.zone 0).map (fun p => (p.name, p.zone)) = [("Bal Harbour", 2), ("Miami Beach", 1), ("Surfside", 3)] ∧
    MiamiDade.placeInput.unit = "choice:Elsewhere in the county,Miami Beach,Bal Harbour,Surfside"
```

### Every spelling of a place gets the room and food taxes of that place

- **Law:** as above.
- **Says:** for each of the 35 places and each of its spellings, the lookup has an entry with this spelling, and every entry with this spelling has the zone of the place.
- **Why:** a planted fault that gave zone 0 to the one spelling "miami-beach" passed all proofs, and a room there was taxed as if it stood outside the city (review 005, planted faults).

```lean
theorem spellings_share_the_zone : ∀ p ∈ Places, ∀ l ∈ p.all, (∃ f ∈ Lookup, f.label = l) ∧ ∀ f ∈ Lookup, f.label = l → f.zone = p.zone
```

### The lookup never guesses

- **Law:** none.
- **Says:** whenever the lookup gives a row of the property tax chart for a label, some place carries that label and has that row. For the labels "Miami", "Miami Beach" and "North Miami Beach", which have two rows each, and for "elsewhere" it gives none. A label with an official code always gives the row with this code.
- **Why:** the Go function returns an error where this table has no row. The first version compared whole labels and refused "0201 Miami Beach", the code and name exactly as the county prints them (review 005, finding 5).

```lean
theorem lookup_is_right : (∀ f ∈ Lookup, ∀ k, f.row = some k → ∃ p ∈ Places, f.label ∈ p.all ∧ k ∈ p.rows) ∧
    (∀ f ∈ Lookup, ∀ a ∈ MiamiDade.areas.zipIdx, codeOf f.label = codeOf a.1 → f.row = some a.2) ∧ (Lookup.filter fun f => f.row.isNone).map (·.label) = ["elsewhere", "Miami", "MIAMI", "Miami Beach", "MIAMI BEACH", "miami-beach", "North Miami Beach", "NORTH MIAMI BEACH"]
```


## Plans: which rule, for which period, with which arguments

Source: [`proofs/TaxKernel/Business/Plan.lean`](TaxKernel/Business/Plan.lean)

A rule answers "how much is this tax on this amount". A plan answers a business question such as "what comes on top of this sale": it lists the taxes that apply, in order, with the condition under
which each applies, the period it covers and the arguments it gets. A plan is data, like a rule. The same printer writes it as Go, and the theorems below hold for every plan that passes `Plan.safe`:

* the Go code neither overflows nor panics, and it returns the values of the mathematical plan or refuses the input (`plan_go_correct`);
* no rule is ever called outside the range for which it was proved (`plan_args_in_range`);
* a total is the sum of the lines it stands for (`totals_add_up`).

A plan contains no tax arithmetic of its own. Its expressions may add, subtract and compare; every rate, limit and rounding is inside a rule.

### A total is the sum of the lines it stands for

- **Law:** none.
- **Says:** if step k of a plan passes the check `totals`, then for every accepted input its value is the sum, over the tax lines selected, of the amounts shown on those lines.
- **Why:** totals used to be added up by hand-written Go, which had to select the lines a second time. Here a total cannot miss a line, count one twice or include a line of another payer.

```lean
theorem totals_add_up (p : Plan) (k : Nat) (pick : Step → Bool) (h : p.totals k pick = true) (ρ : Env) (rows : List Env) (out : Env) (hr : p.run ρ rows = some out) :
    out.getD (p.first + k) 0 = addUp out (linesAt pick p.first p.steps)
```

Supporting lemmas: `_root_.TaxKernel.InRange.append`, `_root_.TaxKernel.FitsAll.append`, `fits_of_all`, `inDom_range`, `_root_.TaxKernel.InRange.tail`, `allWithin_sound`, `step_sound`, `steps_sound`, `addRow_sound`, `addRows_sound`, `start_range`, `sums_fit`, `plan_sound`, `run_vals`, `vals_prefix`, `vals_get`, `guards_get`, `addRow_len`, `addRow_get`, `addRows_get`, `eval_fold`, `eval_sumVars`, `addUp_congr`, `addRows_length`, `inDom_length`.


## What is proved about the plans

Source: [`proofs/TaxKernel/Business/Correct.lean`](TaxKernel/Business/Correct.lean)

The first theorems hold for every plan: the Go code computes the plan, no rule is called outside its range, no estimate is added up, totals are sums of lines. The others say, plan by plan, that the
right taxes are there with the right arguments. Their right-hand sides are written independently of the plans, from the law or from rules proved elsewhere.

### For every plan and every input, the Go code returns the planned amounts or refuses the input

- **Law:** none; this carries the results about plans over to the program.
- **Says:** running a plan with Go's int64 arithmetic never panics and never wraps. It refuses exactly the inputs that the mathematical plan refuses (a value outside its declared range, or a total too large), and otherwise every value, line and total is the exact one.
- **Why:** the business layer used to be hand-written Go that no proof touched. Its additions, multiplications by a headcount and range checks are now inside the proved part.
- **Limits:** as for single rules, this relies on the model of Go arithmetic, on the printer (checked by reading the printed Go back) and on the Go compiler.

```lean
theorem plan_go_correct : ∀ p ∈ Plans, ∀ ρ rows, p.runGo ρ rows = some (p.run ρ rows)
```

### A plan never calls a rule outside the range for which the rule was proved

- **Law:** none.
- **Says:** for every accepted input, whenever a step of a plan applies, the arguments it passes lie in the declared input range of the rule it calls.
- **Why:** the plans call the proved functions directly, without their run-time range checks. This theorem is what makes that safe, and it means that every theorem about a rule applies to each call.

```lean
theorem plan_args_in_range : ∀ p ∈ Plans, ∀ ρ rows t, inDom p.inputs ρ = true → addRows p ρ p.start rows = some t → argsOk (ρ ++ t) p.steps
```

### Every amount of an answer is its rule applied to other amounts of the same answer

- **Law:** none.
- **Says:** take any accepted input of any plan and any of its steps. If the step's conditions hold for the values in the answer, its value is the result of its rule on arguments built from the values in the answer; otherwise it is zero.
- **Why:** an answer explains itself. What a line says it was computed from is what it was computed from, and nothing hidden or outdated is used. The theorems about single plans below rest on this.

```lean
theorem answer_explains_itself (p : Plan) (hp : p ∈ Plans) (ρ : Env) (rows : List Env) (out : Env) (hr : p.run ρ rows = some out) (k : Nat) (s : Step) (hs : p.steps[k]? = some s) :
    out.getD (p.first + k) 0 = s.value out
```

### Plans call shipped rules by their real names

- **Law:** none.
- **Says:** every function a plan calls is in the library, with the body that was proved; every rule behind a line is one of the listed taxes with a settlement period; and no value of a plan has the name of a function or constant of the library.
- **Why:** the printed Go refers to rules by name. A local value with the name of a rule would silently replace it.

```lean
theorem plans_consistent : ∀ p ∈ Plans,
    (∀ c ∈ planCalls p, ∃ q ∈ Rules, q.fn = c.1 ∧ q.body = c.2) ∧
    (∀ s ∈ p.steps, ∀ t, s.source = some t → ∃ q ∈ Taxes, q.rule.fn = t.rule.fn ∧ q.covers = t.covers ∧ q.settles = t.settles) ∧
    (p.names ++ p.rowInputs.map (·.name) ++ (Rules.map (lowerFirst ·.fn) ++ Params.map (·.name))).Nodup
```

### Which amounts are estimates

- **Law:** Forms 941, 940 and RT-6 for the employer's taxes on a paycheck; ss. 212.05 and 125.0104, Fla. Stat., for sales taxes, which are due on each sale.
- **Says:** on a paycheck the estimates are the employer's four taxes, their total and the cost that includes it. A sale, a purchase, a property tax bill, a year of payroll and the estimated payments of a corporation have none: a payment on account is fixed when it is due. In the business year they are the sales, room and food taxes, which are computed on the year's total instead of each receipt, and the totals of money collected that include them; the business's and the owner's own taxes are not among them.
- **Why:** the reader sees this mark. The list is written out here so that it cannot change unnoticed.

```lean
theorem estimates_listed : Plans.map (fun p => (p.name, p.estimates)) =
    [("Paycheck", ["employerSocialSecurity", "employerMedicare", "futa", "reemployment", "employerTax", "employerCost"]), ("Sale", []), ("Closing", []), ("PropertyBill", []), ("PayrollYear", []),
     ("BusinessYear", ["goodsStateTax", "goodsCountyTax", "roomsStateTax", "roomsCountyTax", "roomTourist", "roomSports", "roomConvention", "roomMiamiBeach", "roomBalHarbour", "roomSurfside",
       "foodStateTax", "foodCountyTax", "foodHotel", "foodHomeless", "foodHomelessStart", "foodHomelessLater", "foodMiamiBeach", "foodBalHarbour", "foodSurfside", "floridaCollected", "countyCollected", "allCollected"]), ("EstimatedTax", []), ("FreelancerReturn", [])]
```

### Every plan adds up settled amounts only, and a plan that adds up paychecks fails this test

- **Law:** the settlement periods quoted in `Taxes.lean`, among them the Instructions for Form 941 (a quarter) and Form 940 (a year).
- **Says:** every plan passes the period check, which means two things. A total over rows (the employees of a year) is made of taxes for a period that a return settles, or of wages, never of estimates. And a step that reads an estimate covers the same period and is marked as an estimate itself. The plan `addsPaychecks`, which adds up the unemployment tax of single paychecks over rows into a year, fails the check and the first part. The plan `usesPaycheck`, which does the same inside its steps, fails the check and the second part.
- **Why:** a yearly tax added up from rounded paychecks looked like a settled amount, and this defect started the work. An earlier theorem, `no_estimate_added_up`, had the second part alone. It was also true of `addsPaychecks`, because totals over rows are never marked as estimates, so it did not exclude the very mistake its note named (research/theorem-checks/round-04.md).
- **Limits:** which period a rule covers and which one the law settles is stated in `Taxes`, with a quote for the second. The theorem relies on both.

```lean
theorem only_settled_amounts_add_up :
    (∀ p ∈ Plans, p.periodsOk Taxes Measures = true ∧ AddsSettledOnly p) ∧
    (addsPaychecks.periodsOk Taxes Measures = false ∧ ¬ AddsSettledOnly addsPaychecks) ∧ (usesPaycheck.periodsOk Taxes Measures = false ∧ ¬ AddsSettledOnly usesPaycheck)
```

### The checks reject the mistakes they were made for

- **Law:** none; these are planted errors.
- **Says:** a plan that adds up FUTA over paychecks, a plan that puts two paycheck estimates into a yearly amount, and a plan that calls a paycheck rule with up to $10 billion are each rejected, the first two by the period check only and the third by the range check only.
- **Why:** a check that accepts everything would also accept the shipped plans.

```lean
theorem planted_errors_rejected :
    (addsPaychecks.safe = true ∧ addsPaychecks.periodsOk Taxes Measures = false) ∧ (usesPaycheck.safe = true ∧ usesPaycheck.periodsOk Taxes Measures = false) ∧
    (outOfRange.safe = false ∧ outOfRange.periodsOk Taxes Measures = true)
```

### Every total adds up exactly the lines it stands for

- **Law:** none.
- **Says:** for each of the 20 totals of the plans, and every accepted input, the total is the sum of the amounts of the tax lines paid by the payer (and, in the business year, to the government) it names.
- **Why:** a reader who adds the lines gets the total, to the cent, and no line is counted for the wrong payer.

```lean
theorem lines_add_up : ∀ t ∈ Totals, ∀ ρ rows out, t.1.run ρ rows = some out → t.1.get out t.2.1 = addUp out (linesAt t.2.2 t.1.first t.1.steps)
```

### In a business year, the business's taxes, the owner's taxes and the money collected are all the lines, each once

- **Law:** none.
- **Says:** for every accepted input the three grand totals together are the sum of all tax lines.
- **Why:** a tax without a payer, or with two, would make the summary disagree with the list.

```lean
theorem year_totals_cover_all_lines (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) :
    yearPlan.get out "allBusiness" + yearPlan.get out "allOwner" + yearPlan.get out "allCollected" = addUp out (linesAt anyLine yearPlan.first yearPlan.steps)
```

Supporting lemmas: `plans_checked`, `plain_congr`, `plainL_congr`, `applies_congr`, `value_congr`, `stepsScoped_get`, `run_parts`, `guard_holds`, `value_of`, `guard_of`, `rows_settled`, `steps_settled`, `futa_of_a_paycheck_is_open`, `addUp_split`, `linesAt_congr`.


## Which taxes the law asks for, and when

Source: [`proofs/TaxKernel/Business/Duties.lean`](TaxKernel/Business/Duties.lean)

The theorems about totals say that a plan adds up the lines it has. They cannot say that a line is missing. This file holds, for every plan but two, a table of the taxes that must be there: the rule, the government, who pays, the facts
that make the tax due and the amount it is computed on, each with its passage of the law. The tables were typed from the law and not derived from the plans, but by the same author, so they protect against a line that is lost or changed
later and not against a tax that the author does not know. The sale has a table of its own (`lawful` in Cases.lean), and the return of a freelancer has the lines of the official forms (Freelancer.lean).

### Every tax that the law puts on the stated facts has its line, and no line is there without them

- **Law:** one passage for each row of the tables in Duties.lean, for example IRC 3111(a), s. 443.131(1), s. 201.02(1) and s. 212.0305(4)(b), Fla. Stat.
- **Says:** take a paycheck, a property purchase, a property tax bill, a year of payroll, a year of a business or the estimated payments of a corporation, and any accepted input. For each row of the plan's table whose facts hold in the answer, the answer has a line with that rule, that government and that payer, computed on that value, and the amount in the answer is what the line's own expression gives. Conversely, each tax line that applies belongs to a row whose facts hold. The plan has as many tax lines as the table has rows.
- **Why:** the totals only add up the lines that exist. A reviewer took one county tax out of the business year and changed nothing else: every theorem still held, and only one Go test noticed (review 005, mutation table). With the table, a line that is dropped, added, or given another payer or condition breaks this proof.
- **Limits:** the tables name taxes that the project knows, and their author also wrote the plans. The hidden values they mention (for example "landOwned" and "taxedEquipment") are computed by the plan. The arguments after the first are the subject of the theorems about each plan in Cases.lean. The sale is covered by `sale_has_exactly_the_lawful_taxes`.

```lean
theorem duties_are_the_law : ∀ x ∈ Duties, ∀ (ρ : Env) (rows : List Env) (out : Env), x.1.run ρ rows = some out →
    (∀ d ∈ x.2, (∀ c ∈ d.due, c.holds x.1 out) → ∃ k s, x.1.steps[k]? = some s ∧ d.isLine x.1 s ∧ s.applies out = true ∧ out.getD (x.1.first + k) 0 = eval out s.val.expr) ∧
    (∀ s ∈ x.1.steps, s.shown.isTax = true → s.applies out = true → ∃ d ∈ x.2, d.isLine x.1 s ∧ ∀ c ∈ d.due, c.holds x.1 out) ∧
    x.1.taxLines.length = x.2.length
```

### The comparison notices a missing line

- **Law:** none; this is the planted error of review 005.
- **Says:** the business year without the convention development tax does not fit its table.
- **Why:** a comparison that accepts every plan would prove nothing.

```lean
theorem missing_line_is_noticed : fitsAll yearPlan yearDuties yearPlan.taxLines = true ∧ fitsAll withoutConventionTax yearDuties withoutConventionTax.taxLines = false
```

Supporting lemmas: `Fact.cond_holds`, `sameConds_eq`, `applies_named`, `asked_first`, `input_low`, `Duty.fits_line`, `fitsAll_get`.


## Plan by plan: the right taxes, for the right place, on the right amount

Source: [`proofs/TaxKernel/Business/Cases.lean`](TaxKernel/Business/Cases.lean)

### A paycheck adds up. A 401(k) deferral lowers the income tax base, an exempt Form W-4 ends income tax withholding, and neither touches the other taxes

- **Law:** IRC 3102, 3402, 3403 (withholding); 3402(n): an employer "shall not be required to deduct and withhold any tax under this chapter upon a payment of wages to an employee if there is in effect with respect to such payment a withholding exemption certificate"; 3111, 3301, s. 443.131, Fla. Stat. (the employer's taxes); IRS Pub. 15 (2026), section 15, table 3: elective deferrals to a 401(k) plan are "Generally exempt" from income tax withholding and "Taxable" for Social Security, Medicare and FUTA; s. 443.1217(1), Fla. Stat. (all remuneration for employment).
- **Says:** for every accepted paycheck with gross pay w and deferral k, the income tax withheld is the one for a paycheck of w - k, or zero if the employee claims exemption (e is not 0); the Social Security, Medicare and Additional Medicare lines and all four employer taxes are those for w, so the employer's total is EmployerPayrollTaxes of the gross pay and depends neither on k nor on e. Take-home pay is gross pay less the deferral less the tax withheld, or zero if the taxes are higher. Without a deferral and an exemption, "withheld" is PaycheckTaxesWithheld and take-home pay is NetPay.
- **Why:** one number used to serve as gross pay and as the base of every tax. With a deferral either the income tax was too high or the Social Security tax too low (review 003, point 23). An earlier version of this theorem was false: the plan had no place for an employee who claims exemption and withheld $154.58 instead of $76.50 from $1,000 a week (theorem round 7).
- **Limits:** traditional deferrals up to the yearly limit of $24,500. Catch-up and Roth contributions, and other benefits taken from pay, are not modelled. Whether the employee may claim exemption is the employee's statement.

```lean
theorem paycheck_adds_up (w p st bx o d c x y r k e : Int) (out : Env) (h : paycheckPlan.run [w, p, st, bx, o, d, c, x, y, r, k, e] [] = some out) :
    paycheckPlan.get out "incomeTax" = (if e = 0 then federalWithholding.run [w - k, p, st, bx, o, d, c, x, 0] else 0) ∧
    paycheckPlan.get out "withheld" = paycheckPlan.get out "incomeTax" + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y] ∧
    paycheckPlan.get out "employerTax" = Composite.employerTaxes.run [w, y, 0, r] ∧
    paycheckPlan.get out "net" = max 0 (w - k - paycheckPlan.get out "withheld") ∧
    paycheckPlan.get out "employerCost" = w + paycheckPlan.get out "employerTax" ∧
    (k = 0 → e = 0 → paycheckPlan.get out "withheld" = Composite.withheld.run [w, p, st, bx, o, d, c, x, y, 0, 0] ∧ paycheckPlan.get out "net" = Composite.netPay.run [w, p, st, bx, o, d, c, x, y, 0, 0, 0])
```

### The reviewer's paycheck: $1,000 a week with $100 for the 401(k) plan

- **Law:** as above; IRS Pub. 15-T (2026) for the income tax.
- **Says:** single, no year-to-date pay, a Florida rate of 2.7%: $66.08 income tax, $62.00 Social Security, $14.50 Medicare, take-home pay $757.42; the employer owes $62.00, $14.50, $6.00 of FUTA and $27.00 to Florida. A deferral above the gross pay is refused.
- **Why:** these amounts were worked out by the reviewer from the archived publications and not by this program (research/reviews/003-reading-of-the-law.md, point 23).

```lean
theorem deferral_example :
    (paycheckPlan.run [100000, 52, 0, 0, 0, 0, 0, 0, 0, 2700, 10000, 0] []).map (fun o => ["incomeTax", "socialSecurity", "medicare", "net", "employerSocialSecurity", "employerMedicare", "futa", "reemployment"].map (paycheckPlan.get o)) =
      some [6608, 6200, 1450, 75742, 6200, 1450, 600, 2700] ∧
    paycheckPlan.run [100000, 52, 0, 0, 0, 0, 0, 0, 0, 2700, 100001, 0] [] = none
```

### An employee who claims exemption on Form W-4: $76.50 is withheld from $1,000 a week, not $154.58

- **Law:** IRC 3402(n) for the exemption; 3101 for Social Security and Medicare, which have none for such an employee.
- **Says:** single, weekly pay of $1,000, no pay earlier in the year. With the exemption no income tax is withheld, $76.50 of Social Security and Medicare is, and $923.50 is paid out. Without it $154.58 is withheld.
- **Why:** both amounts are those of theorem round 7, whose author worked them out from the statute (research/theorem-checks/round-07.md).

```lean
theorem exempt_example : ([1, 0].map fun e => (paycheckPlan.run [100000, 52, 0, 0, 0, 0, 0, 0, 0, 2700, 0, e] []).map fun o => ["incomeTax", "withheld", "net"].map (paycheckPlan.get o)) =
    [some [0, 7650, 92350], some [7808, 15458, 84542]]
```

### On every sale exactly the taxes that the law puts there, and never another city's

- **Law:** ss. 212.05, 212.054, 125.0104(3)(b) and (l), 212.0305(4)(b), 212.0306(1) and (2)(d), Fla. Stat.; the resort tax codes of Miami Beach, Bal Harbour (Village Code s. 18-29) and Surfside (Town Code s. 70-109(b)).
- **Says:** for each of the 5 kinds of sale, 4 kinds of place, exempt or not, in a hotel or not, with or without alcohol, and for every price, age and revenue of the place and every answer to the questions, the rules that apply are the ones in the table `lawful`, in this order. A city's own tax is there exactly if the answer to its question is yes: the room is in a hotel, motel or apartment house, the food is sold in a restaurant, bar or nightclub of Miami Beach, or the place in Bal Harbour or Surfside needs a state licence. The table is written from the statutes, next to this theorem.
- **Why:** this choice was made by `switch` statements in Go, and later by a plan that charged a city's tax without asking whether the place is one that the city taxes (review 005, finding 2). Now it is compared with an independent table in all 160 cases, for all amounts and answers.
- **Limits:** the homeless and domestic violence tax is listed as applying wherever alcohol is served outside hotels; the tests of revenue and opening date are inside its rule (`homelessSale_correct`), and the line is left out when the tax is zero. Whether there is an answer at all is the subject of `sale_asks_first`.

```lean
theorem sale_has_exactly_the_lawful_taxes (kind : Fin 5) (place : Fin 4) (exempt hotel alcohol : Bool) (f : SaleFacts) (lodging restaurant licence : Int) :
    applied (saleInputs (kind : Nat) (place : Nat) (bit01 exempt) (bit01 hotel) (bit01 alcohol) f lodging restaurant licence ++ salePlan.start) salePlan.steps =
      lawful kind place exempt hotel alcohol (decide (lodging = 1)) (decide (restaurant = 1)) (decide (licence = 1))
```

### The tax on a sale is the sum computed by the independent composite rules

- **Law:** as for the lines; s. 212.12(10), Fla. Stat., for one rounding of the sales tax on a receipt.
- **Says:** for every accepted sale that is not exempt, the total tax is: on one item, MiamiDadeSalesTax for a single item; on a service, the same without the $5,000 limit; on a room, AllRoomTaxes for that place; on food, MiamiDadeSalesTax plus the hotel tax or the homeless tax of that place plus the city's own food tax; on a boat, MiamiDadeBoatTax. Where the user has said that the city does not tax this kind of place, the city's tax is left out and nothing else changes. The total price is the price plus this tax.
- **Why:** AllRoomTaxes was proved against the published total rates (13%, 14% and 11%) before plans existed. Agreement ties the list of lines to those totals.
- **Limits:** the questions of `sale_asks_first` come first. A new mobile home, electricity and amusement machines have rates of their own; they have no answer here, because the question `otherRate` must be answered no (theorem round 7).

```lean
theorem sale_total_is_right (place : Fin 4) (hotel alcohol : Bool) (kind : Fin 5) (f : SaleFacts) (l r c : Int) (out : Env)
    (h : salePlan.run (saleInputs (kind : Nat) (place : Nat) 0 (bit01 hotel) (bit01 alcohol) f l r c) [] = some out) :
    salePlan.get out "tax" = saleTotal kind place hotel alcohol (decide (l = 1)) (decide (r = 1)) (decide (c = 1)) f.price f.opened f.lastYear f.first45 f.veterans ∧
    salePlan.get out "total" = f.price + salePlan.get out "tax"
```

### A sale gets no amount before the conditions of its taxes are answered

- **Law:** each question quotes its passage, for example s. 212.03(4), Fla. Stat., for the longer lease.
- **Says:** in every answer of the plan, whatever the inputs, take a question at the moment in which it matters (the table `saleAsks`: for a room, the questions about the guest, the stay and the rent; for goods, those about other rates and other counties; and so on). If a yes would put the sale outside the calculator, the answer was no. If the question decides whether a city's tax is due, it was yes or no. "Not stated" is never accepted.
- **Why:** the conditions of a rule used to end at the page of that rule. A sale in Bal Harbour got the village's tax without a word about the licence, and a room its tourist taxes without asking about a student or a lease of a year (review 005, finding 2). Now the refusal is part of the plan, so neither the portal nor the API can leave it out.
- **Limits:** the answers are taken as given. Conditions that are not asked are in `saleSettled` (Asked.lean) with the reason, and those that nothing decides are in the answer.

```lean
theorem sale_asks_first (ρ : Env) (rows : List Env) (out : Env) (h : salePlan.run ρ rows = some out) :
    saleAsks.map (·.1) = saleQuestions.map (·.id) ∧
    ∀ q ∈ saleQuestions, ∀ a ∈ saleAsks, a.1 = q.id → (∀ c ∈ a.2, c.holds salePlan out) →
      0 ≤ salePlan.get out q.id ∧ salePlan.get out q.id ≤ (if q.switches = true then 1 else 0)
```

### On an invoice, the $5,000 surtax limit counts for each item, and one rounding for the whole

- **Law:** s. 212.054(2)(b)1., Fla. Stat. ("on any item of tangible personal property"); s. 212.12(10) (one calculation for the sale).
- **Says:** for every accepted sale that is not exempt and not a boat, with any list of further items (quantity and price of one), the two sales tax lines add up to MiamiDadeSalesTaxInvoice on two sums. The first is the price of everything. The second is the part under the surtax: for each item its price up to $5,000, times the quantity, and a service, room or meal in full. Two items of $3,000 owe $420.00; one of $6,000 owes $410.00.
- **Why:** the plan had room for one price. A user with two items had to enter their sum, and $10 too little was collected (review 003, point 20).
- **Limits:** which things form one item (sold in bulk or as one working unit) is for the user to say.

```lean
theorem surtax_limit_per_item (kind place hotel alcohol l r c : Int) (f : SaleFacts) (hk : kind ≤ 3) (h0 : 0 ≤ kind) (items : List (Int × Int)) (out : Env)
    (h : salePlan.run (saleInputs kind place 0 hotel alcohol f l r c) (itemRows items) = some out) :
    salePlan.get out "salesStateTax" + salePlan.get out "salesCountyTax" =
      invoiceTax.run [f.price + (items.map fun i => i.1 * i.2).sum, (if kind = 0 then min f.price 500000 else f.price) + (items.map fun i => i.1 * min i.2 500000).sum]
```

### A room or food tax without a place is refused, not guessed

- **Law:** none.
- **Says:** if the place is "Not stated" (4) and the sale is a room or food and not exempt, the plan gives no answer at all.
- **Why:** an unknown place used to count as "elsewhere in the county", which charges the tourist taxes and leaves out the city's.

```lean
theorem place_must_be_stated (kind : Int) (hk : kind = 2 ∨ kind = 3) (hotel alcohol : Int) (f : SaleFacts) (l r c : Int) :
    salePlan.run (saleInputs kind 4 0 hotel alcohol f l r c) [] = none
```

### The reviewer's dinner in Bal Harbour, and a room for a student

- **Law:** Bal Harbour Village Code s. 18-29 (the resort tax at a place "required by law to be licensed"); s. 212.03(7)(a), Fla. Stat. (students).
- **Says:** food for $100 in Bal Harbour costs $9.00 of tax at a place with a state licence, $7.00 at a place that needs none, and there is no amount while the question is open. A room for $100 in the City of Miami costs $13.00 after the four questions about the stay are answered with no; if the guest is a student, or if one question is open, there is no amount.
- **Why:** these are the cases with which review 005 showed that the plan charged a tax without its condition. The amounts are the reviewer's.

```lean
theorem unlicensed_kitchen :
    let food := fun (licence buyer : Int) => (salePlan.run (salePlan.given [("kind", 3), ("price", 10000), ("place", 2), ("stateLicence", licence), ("publicBuyer", buyer)]) []).map fun o => (salePlan.get o "foodBalHarbour", salePlan.get o "tax")
    let room := fun (student lease : Int) => (salePlan.run (salePlan.given [("kind", 2), ("price", 10000), ("exemptGuest", student), ("longStay", lease)]) []).map fun o => salePlan.get o "tax"
    food 1 0 = some (200, 900) ∧ food 0 0 = some (0, 700) ∧ food 2 0 = none ∧ food 1 2 = none ∧ room 0 0 = some 1300 ∧ room 1 0 = none ∧ room 0 2 = none
```

### Buying property: which taxes, and what they add up to

- **Law:** ss. 201.02, 201.031 and 125.0167 (deed), 201.08(1)(b) and 199.133 (mortgage), 201.08(1)(a) (separate note), Fla. Stat.; IRC 1445 (foreign seller).
- **Says:** for every accepted purchase the buyer's total is MiamiDadeDeedTax for that kind of property plus the mortgage stamp tax and the intangible tax on the debt, plus the stamp tax on a separate unsecured note; and the amount withheld is ForeignSellerWithholding if the seller is a foreign person, otherwise zero.
- **Why:** MiamiDadeDeedTax was proved on the county's official examples with and without the surtax. The plan must agree with it. A note beside the mortgage was left out before (review 003, point 22).
- **Limits:** every party to the documents can be made to pay the stamp taxes; the plan shows them as the buyer's. One note only: the limit of $2,450 counts for each document.

```lean
theorem closing_total (price debt home foreign_ lives note a1 a2 a3 a4 a5 a6 a7 a8 a9 : Int) (hh : home = 0 ∨ home = 1) (hf : foreign_ = 0 ∨ foreign_ = 1) (out : Env)
    (h : closingPlan.run [price, debt, home, foreign_, lives, note, a1, a2, a3, a4, a5, a6, a7, a8, a9] [] = some out) :
    closingPlan.get out "total" = MiamiDade.deedTotal.run [price, home] + Florida.mortgage.run [debt, 0] + Florida.intangible.run [debt, 0, debt, 0] + Florida.note.run [note] ∧
    closingPlan.get out "withheld" = if foreign_ = 1 then firpta.run [price, lives, 0, 0, 0] else 0
```

### A purchase gets no amount before the conditions of its taxes are answered

- **Law:** each question quotes its passage, for example s. 201.02(9), Fla. Stat., for the winning bid.
- **Says:** in every answer of the plan, the questions about the place, the price and exempt deeds were answered with no; so was the one about the land under a cooperative if the unit counts as a single-family home; so were the three about the loan if there is one, the one about the note if there is one, and the one about a letter from the IRS, a foreclosure and other special sales if the seller is a foreign person.
- **Why:** as for a sale. A deed that names $10 as its price would otherwise get a tax on $10.
- **Limits:** the answers are taken as given. The end of the county surtax on October 1, 2031 is not asked; the rates are those of 2026.

```lean
theorem closing_asks_first (ρ : Env) (rows : List Env) (out : Env) (h : closingPlan.run ρ rows = some out) :
    closingAsks.map (·.1) = closingQuestions.map (·.id) ∧
    ∀ q ∈ closingQuestions, ∀ a ∈ closingAsks, a.1 = q.id → (∀ c ∈ a.2, c.holds closingPlan out) → closingPlan.get out q.id = 0
```

### The four parts of a property tax bill are for the same place, the schools' part on the schools' value and the rest on the other

- **Law:** Property Appraiser, 2026 Adopted Millage Rates; s. 193.1555(2) and (3), Fla. Stat.: "For all levies other than school district levies" the assessed value of business property may rise by at most 10 percent a year, so the two taxable values can differ.
- **Says:** for every accepted pair of values and each of the 38 rows, the schools' line is on the first value, and the county, city and regional lines are on the second value and in that one row. The total is PropertyTaxBill2026 for the two values and that row. If both values are equal, the total lies within seven cents (half a cent per levy, at most 14 levies) of the value times the "Total Millage" printed in the row whose quoted source carries the same place name (`table_rows_name_their_place`). Without a value for the schools there is no bill.
- **Why:** an example once combined one city's name with another city's millage. With one row for all lines and the printed total as a check, that cannot happen inside the plan. The first version of this theorem had one value for all four lines, which is not the law: the reviewer's shop in the City of Miami ($300,000 for schools, $200,000 for the rest) could not be entered at all (review 005, finding 3).
- **Limits:** that the property lies in the place the user chose is not checked. A few exemptions differ between city and county; the plan has one value for both.

```lean
theorem bill_is_for_one_place (schools value year : Int) (area : Fin 38) (out : Env) (h : propertyPlan.run [schools, value, (area.val : Int), year] [] = some out) :
    (propertyPlan.get out "billSchools" = MiamiDade.chart26.schoolTax.run [schools] ∧ propertyPlan.get out "billCounty" = MiamiDade.chart26.countyTax.run [value, area.val] ∧
     propertyPlan.get out "billCity" = MiamiDade.chart26.cityTax.run [value, area.val] ∧ propertyPlan.get out "billRegional" = MiamiDade.chart26.regionalTax.run [value]) ∧
    propertyPlan.get out "total" = MiamiDade.chart26.bill.run [schools, value, area.val] ∧
    (schools = value → 2 * (value * (MiamiDade.totals26[area.val]?.getD default).value) - 140000000 ≤ 20000000 * propertyPlan.get out "total" ∧
      20000000 * propertyPlan.get out "total" ≤ 2 * (value * (MiamiDade.totals26[area.val]?.getD default).value) + 140000000) ∧
    0 ≤ schools ∧ year = 2026
```

### The reviewer's shop: $300,000 for schools and $200,000 for everything else

- **Law:** as above; the chart's row "0100 Miami".
- **Says:** schools $1,986.90, county $1,142.54, city $1,472.32, regional districts $51.42, together $4,653.18. Without the schools' value, and for the year 2027, there is no bill.
- **Why:** the four amounts were worked out by the reviewer from the printed chart and not by this program (research/reviews/005-business-layer.md, finding 3). With one value the plan gave $3,990.88 or $5,986.32.

```lean
theorem split_value_bill :
    (propertyPlan.run [30000000, 20000000, 0, 2026] []).map (fun o => ["billSchools", "billCounty", "billCity", "billRegional", "total"].map (propertyPlan.get o)) = some [198690, 114254, 147232, 5142, 465318] ∧
    propertyPlan.run [-1, 20000000, 0, 2026] [] = none ∧ propertyPlan.run [30000000, 20000000, 0, 2027] [] = none
```

### A year of payroll for one group: withholding is per employee, the employer's taxes are per return

- **Law:** IRC 3102(a) and 3402(a) (withholding from each payment); Forms 941 and RT-6 (each quarter) and 940 (the year) on the wages of all employees.
- **Says:** for n employees with yearly pay a on p paydays, each of whom defers k into a 401(k) plan, the Social Security and Medicare withheld are n times one employee's paychecks added up; the income tax withheld is n times that on a year's pay of a - k. The deferral changes no other tax. An amount b that a predecessor paid to each of them counts against the yearly limits. The employer's taxes are computed on n times one employee's taxable wages: four quarters for Social Security and Florida, one year for FUTA.
- **Why:** this is the correction of the old code, which multiplied one employee's rounded employer taxes by n. `headcount_counterexample` shows the difference.

```lean
theorem payroll_year_settles (rate n a p st bx o d c x k b : Int) (hn : 1 ≤ n) (out : Env) (h : payrollPlan.run [rate] [[n, a, p, st, bx, o, d, c, x, k, b]] = some out) :
    payrollPlan.get out "yearIncomeTax" = n * yearIncomeTax.run [max 0 (a - k), p, st, bx, o, d, c, x] ∧
    payrollPlan.get out "yearSocialSecurity" = n * yearSs.run [a, p, b] ∧ payrollPlan.get out "yearMedicare" = n * yearMedicare.run [a, p] ∧
    payrollPlan.get out "yearEmployerSocialSecurity" = ssYear.run ([0, 1, 2, 3].map fun q => n * quarterSsWages.run [a, p, q, b]) ∧
    payrollPlan.get out "yearEmployerMedicare" = medicareYear.run ([0, 1, 2, 3].map fun q => n * quarterWages.run [a, p, q]) ∧
    payrollPlan.get out "yearFuta" = futaYear.run [n * futaWages.run [a, b], 0] ∧
    payrollPlan.get out "yearReemployment" = rtYear.run ([0, 1, 2, 3].map (fun q => n * quarterRtWages.run [a, p, q, b]) ++ [rate])
```

### Take-home pay of a year, with 401(k) deferrals

- **Law:** IRS Pub. 15 (2026), section 15, table 3; IRC 402(g)(1) and Notice 2025-67 for the yearly limit of $24,500.
- **Says:** for every accepted payroll, the year's take-home pay is wages less deferrals less the tax withheld, or zero if that is negative. For ten employees at $1,000 a week who each defer $100 a week, $34,361.60 of income tax, $32,240.00 of Social Security and $7,540.00 of Medicare are withheld and $393,858.40 is left; the employer owes the same $32,240.00 and $7,540.00 as without deferrals. A group that defers more than its pay, or more than the limit, is refused.
- **Why:** 52 paychecks of the example `deferral_example`, times ten. It ties the yearly plan to the single paycheck.

```lean
theorem payroll_year_net :
    (∀ (rate : Int) (rows : List Env) (out : Env), payrollPlan.run [rate] rows = some out →
      payrollPlan.get out "net" = max 0 (payrollPlan.get out "totalWages" - payrollPlan.get out "deferredTotal" - payrollPlan.get out "withheld")) ∧
    (payrollPlan.run [2700] [[10, 5200000, 52, 0, 0, 0, 0, 0, 0, 520000, 0]]).map (fun o => ["yearIncomeTax", "yearSocialSecurity", "yearMedicare", "net", "yearEmployerSocialSecurity", "yearEmployerMedicare"].map (payrollPlan.get o)) =
      some [3436160, 3224000, 754000, 39385840, 3224000, 754000] ∧
    payrollPlan.run [2700] [[1, 100000, 52, 0, 0, 0, 0, 0, 0, 100001, 0]] = none ∧ payrollPlan.run [2700] [[1, 5200000, 52, 0, 0, 0, 0, 0, 0, 2450001, 0]] = none
```

### Equal employees may be listed together or in several groups

- **Law:** Forms 941, 940 and RT-6 ask for the wages of all employees; nothing depends on how a business groups them.
- **Says:** a group of m + n equal employees adds exactly the same to every total of the payroll plan as a group of m followed by a group of n. All taxes of the year are computed from these totals.
- **Why:** here "n equal employees count n times" is true without any rounding error, because the totals are exact and rounding comes after them. In the old code the split could change the answer.

```lean
theorem groups_can_be_split (rate m n a p st bx o d c x k b : Int) (acc : Env) :
    addRow ([rate] ++ [m + n, a, p, st, bx, o, d, c, x, k, b]) payrollPlan.sums acc =
    addRow ([rate] ++ [n, a, p, st, bx, o, d, c, x, k, b]) payrollPlan.sums (addRow ([rate] ++ [m, a, p, st, bx, o, d, c, x, k, b]) payrollPlan.sums acc)
```

### The restaurant of the examples: nine employees, one year

- **Law:** Forms 941, 940 and RT-6 for 2026.
- **Says:** eight employees at $39,000 and one at $72,000, paid every two weeks, with a Florida rate of 2.7%: the employer owes $23,808.00 of Social Security, $5,568.00 of Medicare, $378.00 of FUTA and $1,701.00 of Florida reemployment tax; $23,807.94 of Social Security and $5,567.90 of Medicare were withheld from the paychecks.
- **Why:** a complete case that can be checked by hand: 6.2% and 1.45% of $384,000, and 0.6% and 2.7% of nine times $7,000. The amounts withheld differ by a few cents, which is what line 7 of Form 941 is for. The old code gave the rounded paychecks also as the employer's share, and FUTA of $378.01 in its first version.

```lean
theorem restaurant_year :
    (payrollPlan.run [2700] [[8, 3900000, 26, 0, 0, 0, 0, 0, 0, 0, 0], [1, 7200000, 26, 1, 0, 0, 0, 0, 0, 0, 0]]).map (fun o => ["yearEmployerSocialSecurity", "yearEmployerMedicare", "yearFuta", "yearReemployment",
      "yearSocialSecurity", "yearMedicare"].map (payrollPlan.get o)) = some [2380800, 556800, 37800, 170100, 2380794, 556790]
```

### A corporation that may owe the corporate minimum tax gets no total

- **Law:** IRC 55(b)(2) (15% of adjusted financial statement income for an applicable corporation, zero for any other); 59(k)(1)(B) (three-year average above $1,000,000,000).
- **Says:** whenever the plan gives an answer for a C corporation, the user has answered "No" to the question about such a group. "Yes" and "Not stated" are refused, whatever the other inputs.
- **Why:** the plan does not compute this tax, because it needs the group's financial statements. A total without it looked complete (review 003, point 21).
- **Limits:** the answer is taken as given. The base erosion tax for groups with receipts of $500,000,000 or more is named in the answer's list of things left out and is not asked.

```lean
theorem minimum_tax_is_asked (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) (hc : isCorporation out) : yearPlan.get out "minimumTaxGroup" = 0
```

### The payment for not offering health coverage is an amount only if its facts were stated

- **Law:** IRC 4980H(a)(2) (at least one full-time employee "certified to the employer ... as having enrolled" in a subsidized plan), (c)(2)(A) (the average of the preceding year).
- **Says:** in every answer for a business year, the payment is zero if coverage is offered, if the user stated no month with a certified employee or did not state the months, if last year's average was not stated or is below 50, or if the number of full-time employees was not stated. In every other case it is the number of months times the payment for one month.
- **Why:** the plan used to charge $66,800.04 to an employer with 50 employees and nobody in a subsidized plan (review 005, finding 1). Here every way to an amount passes through the facts that the statute names. The answer says in a sentence what was not stated (`duties_are_the_law` lists when the line is there, and the plan's sentences say why it is not).

```lean
theorem coverage_payment_needs_facts (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) :
    let get := yearPlan.get out
    (get "offersCoverage" ≠ 0 ∨ get "subsidyMonths" ≤ 0 ∨ get "averageLastYear" < 50 ∨ get "fullTimeEmployees" < 0 → get "coveragePayment" = 0) ∧
    (get "offersCoverage" = 0 → 1 ≤ get "subsidyMonths" → 50 ≤ get "averageLastYear" → 0 ≤ get "fullTimeEmployees" → get "coveragePayment" = get "subsidyMonths" * acaNoOffer.run [get "fullTimeEmployees", 0])
```

### Fifty employees and nobody in a subsidized plan: no payment, and the plan says what it was not told

- **Law:** IRC 4980H(a), (c)(1), (c)(2)(A) and (D); Rev. Proc. 2025-26: $3,340 for 2026.
- **Says:** for a corporation with 50 employees and no coverage, whose average last year was 50: with no month stated as 0 the payment is zero; with twelve months it is $66,800.04 (12 x a twelfth of $3,340 x 20, each month rounded to the cent); with the months not stated it is zero and the sentence about the months applies; with an average of 49 it is zero.
- **Why:** the first and the last amount are the reviewer's (review 005, finding 1).

```lean
theorem coverage_example :
    let year := fun (months average : Int) => yearPlan.run (yearPlan.given [("entity", 2), ("rate", 2700), ("subsidyMonths", months), ("averageLastYear", average), ("fullTimeEmployees", 50)]) [[50, 1000000, 4, 0, 0, 0, 0, 0, 0, 0, 0]]
    let says := fun (o : Env) => (yearPlan.get o "coveragePayment", (yearPlan.stepOf "coverageMonths").applies o)
    (year 0 50).map says = some (0, false) ∧ (year 12 50).map says = some (6680004, false) ∧ (year (-1) 50).map says = some (0, true) ∧ (year 12 49).map says = some (0, false)
```

### In a business year the schools' tax on land is computed on the schools' value

- **Law:** s. 193.1555(2) and (3), Fla. Stat.
- **Says:** in every answer with land of any value, the schools' line is PropertyTaxSchools2026 on the schools' taxable value, the county's, the city's and the regional line are on the other value and in the row of the property's area, and a value for the schools was stated.
- **Why:** this is `bill_is_for_one_place` for the same four lines inside the business year, where an error also moves the income taxes: the reviewer's shop paid $662.30 too little property tax and $167.86 too much income tax.

```lean
theorem year_land_has_two_values (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) :
    let get := yearPlan.get out
    get "realProperty" + max 0 (get "realPropertySchools") ≠ 0 →
      0 ≤ get "realPropertySchools" ∧ get "landSchools" = MiamiDade.chart26.schoolTax.run [get "realPropertySchools"] ∧ get "landCounty" = MiamiDade.chart26.countyTax.run [get "realProperty", get "area"] ∧
      get "landCity" = MiamiDade.chart26.cityTax.run [get "realProperty", get "area"] ∧ get "landRegional" = MiamiDade.chart26.regionalTax.run [get "realProperty"]
```

### A restaurant that opens during the year owes the homeless and domestic violence tax from its first day

- **Law:** s. 212.0306(2)(a)3., Fla. Stat.
- **Says:** with $500,000 of food and drink sales in the year, $60,000 of them in the first 45 days: the first 45 days cost $600.00. The projection from $60,000 is $486,666.67 a year, so the rest costs $4,400.00 more. With $45,000 in the first 45 days the projection is $365,000, and only $450.00 is due. If the user does not say when the place opened, there is no answer.
- **Why:** with last year's revenue as the only question, a new restaurant entered zero and got no tax at all (review 003, point 20).

```lean
theorem new_restaurant :
    (yearPlan.run (restaurantInputs [("opened", 1), ("first45Days", 6000000), ("first45DaysFood", 6000000)]) []).map (fun o => ["foodHomeless", "foodHomelessStart", "foodHomelessLater"].map (yearPlan.get o)) = some [0, 60000, 440000] ∧
    (yearPlan.run (restaurantInputs [("opened", 1), ("first45Days", 4500000), ("first45DaysFood", 4500000)]) []).map (fun o => ["foodHomeless", "foodHomelessStart", "foodHomelessLater"].map (yearPlan.get o)) = some [0, 45000, 0] ∧
    (yearPlan.run (restaurantInputs [("opened", 0), ("revenueLastYear", 40000001)]) []).map (fun o => yearPlan.get o "foodHomeless") = some 500000 ∧
    yearPlan.run (restaurantInputs [("opened", 2)]) [] = none
```

### Florida first, then federal: the order of a corporation's income taxes

- **Law:** IRC 164(a)(3) (state income tax is deductible); s. 220.13(1)(a)1., Fla. Stat. (added back for Florida's own tax).
- **Says:** for a C corporation, whatever its other inputs, the plan's Florida tax is computed on the profit before income taxes; the plan's federal tax is the nearest cent to 21% of the profit less that same Florida tax (zero for a loss); and the line "Federal taxable income" shows exactly this difference.
- **Why:** `corporate_order` proves this for the rules. This theorem says that the plan passes them the same profit and the same fraction, so that the lines on the screen belong together.

```lean
theorem corporation_order (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) (hc : isCorporation out) :
    yearPlan.get out "floridaCorporate" = Florida.corporateTax.run [yearPlan.get out "profit", yearPlan.get out "fraction", 0, 0, 0] ∧
    Nearest (yearPlan.get out "federalCorporate") (max 0 (yearPlan.get out "profit" - yearPlan.get out "floridaCorporate") * 21000) 100000 ∧
    yearPlan.get out "federalTaxable" = yearPlan.get out "profit" - yearPlan.get out "floridaCorporate"
```

### No business owes both kinds of income tax

- **Law:** IRC 11(a) (tax on corporations), 1363(a) (an S corporation is not subject to it), 1 (individuals).
- **Says:** in every answer for a C corporation the owner's three lines (income tax, self-employment tax, Additional Medicare Tax) are zero, and in every other answer both corporate income taxes are zero.
- **Why:** the choice of the tax by legal form was an `if` in Go.

```lean
theorem one_kind_of_income_tax (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) :
    (yearPlan.get out "entity" = 2 → yearPlan.get out "ownIncomeTax" = 0 ∧ yearPlan.get out "ownSelfEmployment" = 0 ∧ yearPlan.get out "ownAdditionalMedicare" = 0) ∧
    (yearPlan.get out "entity" ≠ 2 → yearPlan.get out "floridaCorporate" = 0 ∧ yearPlan.get out "federalCorporate" = 0)
```

### Profit before income taxes: every deductible tax comes off once, and only the deductible ones

- **Law:** IRC 162(a), 164(a) (wages, payroll taxes and property taxes are deductible); IRC 4980H(c)(7) (the health coverage payment is not).
- **Says:** in every answer, the profit is revenue less expenses, less wages, less the employer's four payroll taxes, less the eight property tax lines. Sales taxes collected and the payment for not offering health coverage do not enter.
- **Why:** the amounts taken off are the lines shown, so a tax cannot be shown and forgotten, or taken off twice.

```lean
theorem profit_takes_each_tax_once (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) :
    let get := yearPlan.get out
    get "profit" = get "revenue" - get "expenses" - get "totalWages" -
        (get "yearEmployerSocialSecurity" + get "yearEmployerMedicare" + get "yearFuta" + get "yearReemployment") -
        (get "landSchools" + get "landCounty" + get "landCity" + get "landRegional" + get "equipmentSchools" + get "equipmentCounty" + get "equipmentCity" + get "equipmentRegional")
```

### The four estimated payments of a corporation are based on last year, and no result of this year makes one of them short

- **Law:** IRC 6655(d)(1)(B)(ii), (d)(2) and (g)(2); ss. 220.33(1) and 220.34(2)(d), Fla. Stat.
- **Says:** for every accepted input, each federal payment is at least a quarter of the smaller of last year's tax p and this year's tax c, for every c; the Florida payments up to date n reach n quarters of the smaller of 90% of this year's tax t and the tax on last year's income at this year's rate, for every t, and add up to the latter. The plan refuses a corporation without a full year and its returns before this one, one whose last return showed no tax, and one with $1,000,000 or more of income in one of the last three years.
- **Why:** the choice of the year was made in ordinary code. Here it is a theorem about all possible outcomes, which this year's profit so far does not satisfy. A test may miss the wrong year; this statement would be false.
- **Limits:** a large corporation needs an estimate of this year's tax (`corpInstallment_sum`).

```lean
theorem estimates_safe (p x f w g : Int) (out : Env) (h : estimatePlan.run [p, x, f, w, g] [] = some out) (c t : Int) :
    (w = 1 ∧ 0 < p ∧ g < 100000000) ∧
    (∀ k ∈ ["federal1", "federal2", "federal3", "federal4"], min c p ≤ 4 * estimatePlan.get out k ∧ 4 * estimatePlan.get out k < p + 4) ∧
    (let y := Florida.corporateTax.run [x, f, 0, 0, 0]; let paid := fun n => floridaPaid y n
      (∀ n ≤ 4, 10 * y ≤ 9 * t → n * (10 * y) ≤ 40 * paid n) ∧ (0 ≤ y → ∀ n ≤ 4, 9 * t ≤ 10 * y → n * (9 * t) ≤ 40 * paid n) ∧
      estimatePlan.get out "florida1" = paid 1 ∧ estimatePlan.get out "florida1" + estimatePlan.get out "florida2" = paid 2 ∧
      estimatePlan.get out "florida1" + estimatePlan.get out "florida2" + estimatePlan.get out "florida3" = paid 3 ∧ estimatePlan.get out "floridaTotal" = y)
```

### A corporation with $298,000 of income last year pays $14,928.90 to the IRS and $3,410.00 to Florida each time

- **Law:** as above; IRC 11(b) (21%), ss. 220.11(2) and 220.14, Fla. Stat. (5.5% above $50,000).
- **Says:** Florida's tax on last year is 5.5% of $248,000, which is $13,640.00; the federal tax is 21% of $284,360, which is $59,715.60. The eight payments are quarters of these. With $1,000,000 of income in one of the last three years, or without tax last year, the plan refuses.
- **Why:** worked by hand. This is the invented company of the demo.

```lean
theorem estimates_example :
    (estimatePlan.run [5971560, 29800000, 1000000, 1, 29800000] []).map (fun o => ["federal1", "federal4", "federalTotal", "florida1", "florida4", "floridaTotal"].map (estimatePlan.get o)) =
      some [1492890, 1492890, 5971560, 341000, 341000, 1364000] ∧
    estimatePlan.run [5971560, 29800000, 1000000, 1, 100000000] [] = none ∧ estimatePlan.run [0, 29800000, 1000000, 1, 29800000] [] = none ∧ estimatePlan.run [5971560, 29800000, 1000000, 0, 29800000] [] = none
```

Supporting lemmas: `fin5`, `fin4`, `sale_cases`, `county_part`, `sale_sums0`, `sale_sums1`, `sale_sums2`, `sale_sums3`, `sale_sums4`, `sale_sums`, `sale_lines`, `sale_composite`, `invoice_parts`, `payroll_vals`, `payroll_lines`, `payroll_group`, `group_adds`, `addRow_twice`, `year_value`.


## What is proved about the freelancer's return

Source: [`proofs/TaxKernel/Business/Freelancer.lean`](TaxKernel/Business/Freelancer.lean)

Two questions matter for a calculator that is meant to refuse what it cannot do. Does it refuse every case that its own questions put out of scope? And if it answers, is every line what the forms say?
The second specification below is written from the forms, line by line, in plain integer arithmetic. It does not use the rules of the plan.

### A plan that answers has kept every promise about its values

- **Law:** none.
- **Says:** if a plan accepts an input, then every step that has a range and no condition has a value inside that range, in the answer itself. A step with a condition, which some answers skip, is not covered; the freelancer's plan has none.
- **Why:** a refusal is written as a range that a value must keep. This turns "the plan answered" into facts about the answer.

```lean
theorem answered_in_range (p : Plan) (hp : p ∈ Plans) (ρ : Env) (rows : List Env) (out : Env) (hr : p.run ρ rows = some out) (k : Nat) (s : Step) (g : Ival)
    (hs : p.steps[k]? = some s) (hg : s.guard = some g) (hc : s.conds = []) : g.lo ≤ out.getD (p.first + k) 0 ∧ out.getD (p.first + k) 0 ≤ g.hi
```

### The freelancer's return is refused unless every scope question is answered, and answered with no

- **Law:** each question quotes its passage, for example Form 1040 (2026), line 12b: "Spouse itemizes on a separate return".
- **Says:** whenever the plan gives an answer, the value of each of the questions in `freelancerScope` is 1, which stands for no. The values for yes (2) and for a missing answer (0) therefore always lead to a refusal, in any combination and with any amounts. A missing answer is 0 because a field that a caller forgets is 0 in Go.
- **Why:** a wrong amount for a case that the engine does not know is worse than no amount. This does not depend on the order of the checks in the Go code or on the user interface.
- **Limits:** a plan that refused everything would satisfy this; `freelancer_answers` says when it does answer. The theorem holds for the questions that are asked. That the list is complete is a reading of the forms; an author who had not seen it wrote a second list (bench/return).

```lean
theorem freelancer_refuses (ρ : Env) (rows : List Env) (out : Env) (h : freelancerPlan.run ρ rows = some out) :
    ∀ q ∈ freelancerScope, freelancerPlan.get out q.id = 1
```

### A SEP contribution above the limit of the law is refused, to the cent

- **Law:** IRC 404(h)(1)(C), 415(c)(1)(A) and 4972(a): what goes above the limit is not deductible this year and bears a tax of 10%; Pub. 560 (2026), ch. 5.
- **Says:** whenever the engine answers, the contribution in cents, as entered and before any rounding, is at most a fifth of the line earned income and at most $72,000. A fifth of earned income before the contribution is 25% of what is left after it (`lineSepExcess_correct`). Therefore the rounded contribution is at most the rounded limit as well.
- **Why:** cutting the contribution down to the limit without a word would hide the tax on the excess and the amount that is carried to the next year. Comparing only the rounded lines, as version 3 did, hides an excess of less than a dollar.
- **Limits:** earned income is a line in whole dollars. An agreement with a lower rate sets a lower limit; that is a question and not a check of amounts.

```lean
theorem freelancer_sep_allowed (ρ : Env) (rows : List Env) (out : Env) (h : freelancerPlan.run ρ rows = some out) :
    5 * freelancerPlan.get out "sepContribution" ≤ freelancerPlan.get out "earnedIncome" ∧ freelancerPlan.get out "sepContribution" ≤ 7200000 ∧
    freelancerPlan.get out "sepLine" ≤ freelancerPlan.get out "sepLimit"
```

### If the engine answers, every line is what the 2026 forms say

- **Law:** Schedule C, Schedule SE, Schedule 1, Form 7206, Form 8995, Form 8959 and Form 1040 (2026) and the deduction worksheet of Pub. 560 (2026), with IRC 1(j)(2), 3(a), 63(c), 162(l), 164(f), 199A, 401(c), 404(h), 1401 and 1402.
- **Says:** take the five amounts of any accepted input: receipts, expenses, estimated tax, health insurance premiums and SEP contribution. Round them to whole dollars and work through `returnByForms`, which is written from the forms in plain arithmetic and uses none of the kernel's rules or rounding functions. Each of the 30 lines of the engine's answer is that number of dollars: receipts, expenses, profit, the lines of Schedule SE, the SEP limit, the SEP and health insurance deductions, adjusted gross income, business income, the standard deduction, both limits of the business income deduction, taxable income, income tax, the other taxes, total, overpayment and balance due.
- **Why:** this fixes the answer. A theorem about bounds or single lines would leave room for a line taken from the wrong place; here every line is fixed.
- **Limits:** "what the forms say" is our transcription in `returnByForms`. It was compared with the calculators of two authors who saw only the forms, the second one with both deductions, and the tax with the official Tax Table at the first and the last whole dollar of every row (bench/return). The answer supposes that all scope questions were answered truthfully and that the five amounts are what they are meant to be. The line sepLimit is the limit of the law, not that of an agreement with a lower rate.

```lean
theorem freelancer_correct (ρ : Env) (rows : List Env) (out : Env) (h : freelancerPlan.run ρ rows = some out) :
    let get := freelancerPlan.get out
    let f := returnByForms (nearestDollar (get "grossReceipts") 100) (nearestDollar (get "expenses") 100) (nearestDollar (get "estimatedPayments") 100)
      (nearestDollar (get "healthPremiums") 100) (nearestDollar (get "sepContribution") 100)
    get "receiptsLine" = 100 * f.c1 ∧ get "expensesLine" = 100 * f.c28 ∧ get "standardAmount" = 100 * f.standard ∧ get "otherTaxesLine" = 100 * f.others ∧ get "netProfit" = 100 * f.c31 ∧ get "netEarnings" = 100 * f.se6 ∧ get "socialSecurityPart" = 100 * f.se10 ∧ get "medicarePart" = 100 * f.se11 ∧ get "selfEmployment" = 100 * f.se12 ∧
    get "halfSelfEmployment" = 100 * f.se13 ∧ get "earnedIncome" = 100 * f.p3 ∧ get "sepLimit" = 100 * f.p21 ∧ get "sepLine" = 100 * f.s16 ∧ get "premiumsLine" = 100 * f.h3 ∧ get "healthLine" = 100 * f.s17 ∧
    get "adjustments" = 100 * f.s26 ∧ get "adjustedIncome" = 100 * f.agi ∧ get "businessIncome" = 100 * f.q4 ∧ get "fifthOfBusiness" = 100 * f.q5 ∧ get "taxableBefore" = 100 * f.q13 ∧ get "fifthOfTaxable" = 100 * f.q14 ∧
    get "smallestDeduction" = 100 * f.q16 ∧ get "businessDeduction" = 100 * f.q17 ∧ get "taxableAmount" = 100 * f.taxable ∧ get "taxLine" = 100 * f.tax ∧ get "additionalMedicare" = 100 * f.medicare ∧
    get "totalTax" = 100 * f.total ∧ get "paymentsLine" = 100 * f.paid ∧ get "overpaid" = 100 * f.over ∧ get "balanceDue" = 100 * f.owe
```

### The three amounts that a caller reads by name are the lines of the same name

- **Law:** Form 1040 (2026), lines 24a, 34 and 37.
- **Says:** the plan hands out exactly three values under a name of their own, and TotalTax is the step totalTax, Overpaid the step overpaid and BalanceDue the step balanceDue.
- **Why:** `freelancer_correct` speaks about steps. A review swapped the names of two of these values: every line stayed right, the proof passed, and the summary showed a debt as an overpayment.
- **Limits:** that the Go code and the page show these values in the right place is tested, not proved.

```lean
theorem freelancer_named : (freelancerPlan.steps.filter fun s => s.field ≠ "").map (fun s => (s.field, s.id)) = [("TotalTax", "totalTax"), ("Overpaid", "overpaid"), ("BalanceDue", "balanceDue")]
```

### The answer shows these 30 lines, in this order, each under its place on the forms

- **Law:** none; the places are those of the 2026 forms and of the worksheet of Pub. 560.
- **Says:** the steps that a reader sees as lines are exactly the 30 in the list, with these names and these places on the forms.
- **Why:** `freelancer_correct` fixes the value behind each name. It would also hold if a line were hidden, shown twice or printed under another line of the form.
- **Limits:** the captions and the explanations in words are not part of the statement.

```lean
theorem freelancer_rows : (freelancerPlan.steps.filter fun s => s.shown ≠ .hidden && s.shown ≠ .assumption).map (fun s => (s.id, s.form)) =
    [("receiptsLine", "Schedule C, line 1"), ("expensesLine", "Schedule C, lines 28 and 30, and cost of goods"), ("netProfit", "Schedule C, line 31"), ("netEarnings", "Schedule SE, line 6"),
     ("socialSecurityPart", "Schedule SE, line 10"), ("medicarePart", "Schedule SE, line 11"), ("selfEmployment", "Schedule SE, line 12"), ("halfSelfEmployment", "Schedule SE, line 13; Schedule 1, line 15"),
     ("earnedIncome", "Pub. 560 worksheet, step 3; Form 7206, line 8"), ("sepLimit", "Pub. 560 worksheet, step 21"), ("sepLine", "Schedule 1, line 16; Form 7206, line 9"), ("premiumsLine", "Form 7206, line 3"),
     ("healthLine", "Form 7206, line 14; Schedule 1, line 17"), ("adjustments", "Schedule 1, line 26; Form 1040, line 10"), ("adjustedIncome", "Form 1040, line 11a"), ("standardAmount", "Form 1040, line 12e"),
     ("taxableBefore", "Form 8995, line 13"), ("businessIncome", "Form 8995, lines 2 and 4"), ("fifthOfBusiness", "Form 8995, line 5"), ("fifthOfTaxable", "Form 8995, line 14"), ("smallestDeduction", "Form 8995, line 16"),
     ("businessDeduction", "Form 8995, line 17; Form 1040, line 13b"), ("taxableAmount", "Form 1040, line 15"), ("taxLine", "Form 1040, line 16"), ("additionalMedicare", "Form 8959, line 18; Schedule 2, line 11"),
     ("otherTaxesLine", "Schedule 2, line 21; Form 1040, line 23"), ("totalTax", "Form 1040, line 24a"), ("paymentsLine", "Form 1040, line 26"), ("overpaid", "Form 1040, line 34"), ("balanceDue", "Form 1040, line 37")]
```

### The two deductions do not touch self-employment tax, and business income falls by both

- **Law:** IRC 162(l)(4): the health insurance deduction "shall not be taken into account in determining an individual's net earnings from self-employment"; Pub. 560 (2026), ch. 2: contributions for the owner are not a business expense; 26 CFR 1.199A-3(b)(1)(vi) for business income.
- **Says:** on the forms, a return with premiums m and a contribution k has the same self-employment tax, the same half of it and the same Additional Medicare Tax as the return without them. As long as earned income covers both, business income is lower by exactly the two deductions. Without both, adjusted gross income is the net profit less half of self-employment tax, as in version 2 of this return.
- **Why:** treating the premiums as a business expense is the usual mistake. It lowers self-employment tax by about 14% of the premiums, which the law does not allow.
- **Limits:** this compares two returns worked out on the forms, not two answers of the engine. The engine can refuse one of the two or both: with a profit of $400,000 and no deductions it refuses, because taxable income is too high for Form 8995, and with $100,000 of premiums and a SEP of $72,000 it answers. For two returns that the engine does answer, `freelancer_correct` carries the statement over.

```lean
theorem forms_deductions (r c p m k : Int) :
    (returnByForms r c p m k).se12 = (returnByForms r c p 0 0).se12 ∧ (returnByForms r c p m k).se13 = (returnByForms r c p 0 0).se13 ∧
    (returnByForms r c p m k).medicare = (returnByForms r c p 0 0).medicare ∧
    ((returnByForms r c p m k).q4 = max 0 ((returnByForms r c p 0 0).p3 - (returnByForms r c p m k).s16 - (returnByForms r c p m k).s17)) ∧
    (0 ≤ (returnByForms r c p 0 0).p3 → (returnByForms r c p 0 0).agi = (returnByForms r c p 0 0).c31 - (returnByForms r c p 0 0).se13)
```

### The amounts can also lead out of scope: a loss, a low income and a high income are refused

- **Law:** IRC 32(a)(2)(B), (b) and Rev. Proc. 2025-32, sec. 4.06 ($19,540); IRC 199A(e)(2) and sec. 4.26 ($201,750).
- **Says:** whenever the engine answers, there is a profit of at least a dollar; adjusted gross income or, if greater, earned income (net profit less half of self-employment tax) is at least $19,540, so that no earned income credit without children is possible; and taxable income before the business income deduction is at most $201,750, so that Form 8995 is the right form.
- **Why:** the user does not know these limits and is not asked. The credit is not worked out, so a low income is refused even if a person could not get it for another reason, such as an age below 25.

```lean
theorem freelancer_amounts_in_scope (ρ : Env) (rows : List Env) (out : Env) (h : freelancerPlan.run ρ rows = some out) :
    100 ≤ freelancerPlan.get out "netProfit" ∧ 1954000 ≤ max (freelancerPlan.get out "adjustedIncome") (freelancerPlan.get out "netProfit" - freelancerPlan.get out "halfSelfEmployment") ∧
    freelancerPlan.get out "taxableBefore" ≤ 20175000
```

### When the engine answers: every question no, and four limits on the amounts

- **Law:** the limits are those of `freelancer_sep_allowed` (IRC 404(h)(1)(C), 415(c)(1)(A)) and `freelancer_amounts_in_scope` (IRC 32(b), 199A(e)(2)).
- **Says:** take five amounts from zero up to the largest that the engine reads, and answer every question with no. If the forms give a net profit of at least $1, the SEP contribution is at most a fifth of earned income and at most $72,000, adjusted gross income or earned income is at least $19,540, and taxable income before the business income deduction is at most $201,750, then the engine gives an answer. No other amount can lead to a refusal: that half of self-employment tax never exceeds the profit, that adjusted gross income is never negative and that no alternative minimum tax is due follows from these four.
- **Why:** `freelancer_correct` says nothing about a case that is refused, so a calculator that refused too much would satisfy it. A review put such a limit on the premiums, and no theorem noticed. With `freelancer_refuses`, `freelancer_sep_allowed` and `freelancer_amounts_in_scope`, which say that each condition is needed, this fixes which cases get an answer.
- **Limits:** it speaks about the plan. That the Go package passes the answers on unchanged is tested, not proved.

```lean
theorem freelancer_answers (r c p m k : Int) (hr : 0 ≤ r ∧ r ≤ maxPay) (hc : 0 ≤ c ∧ c ≤ maxPay) (hp : 0 ≤ p ∧ p ≤ maxPay) (hm : 0 ≤ m ∧ m ≤ maxPay) (hk : 0 ≤ k ∧ k ≤ maxPay)
    (f : FormLines) (hf : f = returnByForms (nearestDollar r 100) (nearestDollar c 100) (nearestDollar p 100) (nearestDollar m 100) (nearestDollar k 100))
    (profit : 1 ≤ f.c31) (sep : 5 * k ≤ 100 * f.p3 ∧ k ≤ 7200000) (credit : 19540 ≤ max f.agi f.p3) (limit : f.q13 ≤ 201750) :
    ∃ out, freelancerPlan.run ([r, c, p, m, k] ++ freelancerScope.map fun _ => 1) [] = some out
```

Supporting lemmas: `freelancer_mem`, `explained_of_run`, `step_value`, `freelancer_value`, `forms_lines`, `fl_whole`, `fl_net`, `fl_ss`, `fl_med`, `fl_half`, `fl_sep`, `fl_fits`, `fl_health`, `fl_business`, `fl_twenty`, `fl_least`, `fl_medicare`, `single_nonneg`, `single_is_schedule`, `whole_is_nearest`, `fl_tax`, `forms_follow`, `freelancer_range`, `freelancer_lines`, `guards_of`, `freelancer_inputs`, `half_fits`, `no_minimum_tax`, `answer_bounds`.


## Days, weekdays and holidays

Source: [`proofs/TaxKernel/Business/Days.lean`](TaxKernel/Business/Days.lean)

A due date that falls on a Saturday, Sunday or legal holiday moves to the next day that is none of these (IRC 7503 and its Florida counterparts). This file defines the days of the calendar, their weekdays, the holidays and the move.
The weekday comes from a formula. It is proved against plain counting: go to the next day, and the weekday goes one step on.

### The weekday formula agrees with counting, for every day from January 1, 2026 on

- **Law:** none; IRC 7503 needs to know which days are Saturdays and Sundays.
- **Says:** start on January 1, 2026, a Thursday, and go n days forward one day at a time, with 28 or 29 days in February by the leap year rule. The weekday that the formula gives for that day is Thursday plus n, counted in sevens. This holds for every n, so for all of 2026 and 2027 and every later year.
- **Why:** a wrong weekday would move deadlines that should stay, or leave a Sunday as a due date. The formula is needed for the generated table; counting is the definition a reader can check.
- **Limits:** that January 1, 2026 is a Thursday is a fact about the world. `weekdays_printed` compares with days printed by the IRS.

```lean
theorem weekday_counts (n : Nat) : ((⟨2026, 1, 1⟩ : Day).after n).weekday = (4 + n) % 7
```

### Weekdays that the IRS prints

- **Law:** IRS Pub. 15 (2026), section 11, "Example": "July 1, 2026 (Wednesday)", "June 26, 2026 (Friday)", "May 15, 2026 (Friday)", "August 19, 2026 (Wednesday)".
- **Says:** the formula gives these four weekdays.
- **Why:** it ties the count to the real calendar with dates that come from outside this project.

```lean
theorem weekdays_printed : ([⟨2026, 7, 1⟩, ⟨2026, 6, 26⟩, ⟨2026, 5, 15⟩, ⟨2026, 8, 19⟩] : List Day).map Day.weekday = [3, 5, 5, 3]
```

### The holidays of 2026 and 2027 are the ones that the IRS and Florida print

- **Law:** IRS Pub. 509 (2026) and (2027), "Legal holidays"; Form DR-659 (R. 01/26), "State of Florida Holiday Schedule for 2026".
- **Says:** the rules for the holidays (such as "third Monday in January", and Friday or Monday for a holiday on a weekend) give exactly the twelve weekdays that the IRS lists for 2026 and the thirteen for 2027, and for Florida exactly the days on the Department of Revenue's schedule for 2026.
- **Why:** the lists were typed from the two publications. In 2027, June 19, July 4 and December 25 fall on weekends and are observed on another day, and January 1, 2028 is observed on December 31, 2027.

```lean
theorem holidays_printed :
    holidaysOf dcHolidays 2026 365 = [(1, 1), (1, 19), (2, 16), (4, 16), (5, 25), (6, 19), (7, 3), (9, 7), (10, 12), (11, 11), (11, 26), (12, 25)] ∧
    holidaysOf dcHolidays 2027 365 = [(1, 1), (1, 18), (2, 15), (4, 16), (5, 31), (6, 18), (7, 5), (9, 6), (10, 11), (11, 11), (11, 25), (12, 24), (12, 31)] ∧
    holidaysOf floridaHolidays 2026 365 = [(1, 1), (1, 19), (2, 16), (5, 25), (6, 19), (7, 3), (9, 7), (10, 12), (11, 11), (11, 26), (11, 27), (12, 25)]
```

### The next business day, and the last one before a date, for every day of 2026, 2027 and 2028

- **Law:** IRC 7503: an act is timely "if it is performed on the next succeeding day which is not a Saturday, Sunday, or a legal holiday"; s. 212.11(1)(e), Fla. Stat.: "the next succeeding workday"; Form DR-659: "deadlines for electronic payments are moved back to the previous business day".
- **Says:** take any of the 1,096 days x of the three years and either list of holidays. The moved date is x or a later day that is no Saturday, Sunday or holiday, and all days from x up to it are. The last business day before x is an earlier day that is none of these, and all days between it and x are.
- **Why:** together the two parts leave one answer each. "The Monday after" is not enough: December 31, 2027 is an observed holiday on a Friday, so a deadline on that day moves to January 3, 2028.
- **Limits:** a holiday that the President or the Governor proclaims for one year is not known here, nor a disaster extension.

```lean
theorem moved_dates_correct (hs : List Holiday) (h : hs = dcHolidays ∨ hs = floridaHolidays) (n : Nat) (hn : n < 1096) :
    let x := (⟨2026, 1, 1⟩ : Day).after n
    (closed hs (onOrAfter hs x) = false ∧ ∃ k, onOrAfter hs x = x.after k ∧ ∀ i, i < k → closed hs (x.after i) = true) ∧
    (closed hs (lastBefore hs x) = false ∧ ∃ k, (lastBefore hs x).after (k + 1) = x ∧ ∀ i, 0 < i → i ≤ k → closed hs ((lastBefore hs x).after i) = true)
```

Supporting lemmas: `daysIn_pos`, `valid_next`, `number_next`, `number_after`, `roll_spec`, `prev_next`, `valid_prev`, `after_succ`, `rollBack_spec`, `eachDay_spec`.


## The calendar of returns and payments

Source: [`proofs/TaxKernel/Business/Calendar.lean`](TaxKernel/Business/Calendar.lean)

For each return that goes with the yearly plan: the day the law names, the passage that moves it off a weekend or holiday, and the lines of the plan it reports. The Go code prints nothing of its own; it picks the entries whose lines are in
the answer.

### A date moves exactly as its passage says

- **Law:** IRC 7503; ss. 212.11(1)(e), 205.053(1), 197.162(4) and 220.33(7), Fla. Stat.; Rule 12C-1.0222(1)(a), F.A.C.; Form RT-6N; Miami-Dade County Code s. 29-51.1(a).
- **Says:** take a day x of 2026, 2027 or 2028. A federal date becomes the first day from x on that is no Saturday, Sunday or holiday in the District of Columbia. A Florida date does the same with the holidays of federal and state agencies. Florida's estimated tax due on a June 30 that is a Saturday or Sunday becomes the last business day before it instead. A date without such a passage does not move.
- **Why:** the earlier table was typed by hand, and it left seven Florida and three county deadlines on a Saturday or Sunday. A rule that is applied to every date cannot forget one.
- **Limits:** that each return has the right passage is a reading of the law; `return_dates` compares the results.

```lean
theorem moves_correct (n : Nat) (hn : n < 1096) (p q : Passage) (s : String) :
    let x := (⟨2026, 1, 1⟩ : Day).after n
    (closed dcHolidays ((Move.federal p).apply x) = false ∧ ∃ k, (Move.federal p).apply x = x.after k ∧ ∀ i, i < k → closed dcHolidays (x.after i) = true) ∧
    (closed floridaHolidays ((Move.florida p).apply x) = false ∧ ∃ k, (Move.florida p).apply x = x.after k ∧ ∀ i, i < k → closed floridaHolidays (x.after i) = true) ∧
    (june30 x = false → (Move.floridaEstimate p q).apply x = (Move.florida p).apply x) ∧
    (june30 x = true → (Move.floridaEstimate p q).apply x = lastBefore floridaHolidays x) ∧ (Move.stays s).apply x = x
```

### Florida's estimated tax and a June 30 on a weekend: Friday, June 29, 2029 and Friday, June 28, 2030

- **Law:** s. 220.33(7), Fla. Stat.: a payment that "would otherwise be due on the last Saturday or Sunday of June shall be paid on or before the last Friday of June".
- **Says:** in 2029 (June 30 is a Saturday) and 2030 (a Sunday) the payment is due on the Friday before. In 2026, June 30 is a Tuesday and the date stays.
- **Why:** everywhere else a weekend gives more time. Here it takes time away, because Florida's budget year ends on June 30.

```lean
theorem june_payment (p q : Passage) : [(⟨2029, 6, 30⟩ : Day), ⟨2030, 6, 30⟩, ⟨2026, 6, 30⟩].map (Move.floridaEstimate p q).apply = [⟨2029, 6, 29⟩, ⟨2030, 6, 28⟩, ⟨2026, 6, 30⟩]
```

### The due dates for the tax year 2026, one by one

- **Law:** the passages quoted with each return in this file; IRS Pub. 509 (2026) and (2027) for the federal dates.
- **Says:** these are all dates of the calendar, in the order of the returns: payroll; sales, county and city; property; income. The federal ones were typed from the two editions of Pub. 509, the others from the passages and a printed calendar.
- **Why:** this fixes the whole answer. Ten dates of the earlier Florida and county table were on a Saturday or Sunday: the reemployment reports for the third and fourth quarter, the state's and the county's returns due in June, September and December, the first estimated payment and the income tax return.
- **Limits:** later changes, for example after a storm, are not known here. The date of the property tax bill is approximate.

```lean
theorem return_dates :
    dueDates returnsPayroll 2026 = [[(2026, 4, 30), (2026, 7, 31), (2026, 11, 2), (2027, 2, 1)], [(2027, 2, 1)], [(2027, 2, 1)], [(2026, 4, 30), (2026, 7, 31), (2026, 11, 2), (2027, 2, 1)]] ∧
    dueDates returnsSales 2026 =
      (let moved := [(2026, 2, 20), (2026, 3, 20), (2026, 4, 20), (2026, 5, 20), (2026, 6, 22), (2026, 7, 20), (2026, 8, 20), (2026, 9, 21), (2026, 10, 20), (2026, 11, 20), (2026, 12, 21), (2027, 1, 20)]
      [moved, moved,
       [(2026, 2, 20), (2026, 3, 20), (2026, 4, 20), (2026, 5, 20), (2026, 6, 20), (2026, 7, 20), (2026, 8, 20), (2026, 9, 20), (2026, 10, 20), (2026, 11, 20), (2026, 12, 20), (2027, 1, 20)],
       [(2026, 2, 28), (2026, 3, 30), (2026, 4, 30), (2026, 5, 30), (2026, 6, 30), (2026, 7, 30), (2026, 8, 30), (2026, 9, 30), (2026, 10, 30), (2026, 11, 30), (2026, 12, 30), (2027, 1, 30)]]) ∧
    dueDates returnsProperty 2026 = [[(2026, 4, 1)], [(2026, 11, 1)], [(2027, 3, 31)], [(2026, 9, 30)]] ∧
    dueDates returnsIncome 2026 = [[(2026, 4, 15), (2026, 6, 15), (2026, 9, 15), (2026, 12, 15)], [(2026, 6, 1), (2026, 6, 30), (2026, 9, 30), (2026, 12, 31)], [(2027, 4, 15)], [(2027, 5, 3)], [(2027, 3, 15)],
      [(2026, 4, 15), (2026, 6, 15), (2026, 9, 15), (2027, 1, 15)], [(2027, 4, 15)]]
```

### Every deadline for electronic payment that Florida prints for these taxes in 2026

- **Law:** Form DR-659 (R. 01/26), Florida eServices Calendar of Electronic Payment Deadlines: "deadlines for electronic payments are moved back to the previous business day to ensure the funds are received by the state on the payment due date."
- **Says:** move the 20th of each month off weekends and holidays, then go back to the last business day before it: this gives the twelve printed deadlines for sales tax. The ends of April, July, October and January give the four for reemployment tax, and the ends of all months give the twelve for estimated corporate income tax.
- **Why:** 28 dates typed from a table that the state publishes. Two are hard to guess: June 18, because Friday, June 19 is a federal holiday; and November 25, because the state is closed on the Friday after Thanksgiving. A business that pays online on the due date itself is late, so the calendar shows this day too.

```lean
theorem florida_payment_deadlines :
    payBy ([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map fun m => (m, 20)) = [(1, 16), (2, 19), (3, 19), (4, 17), (5, 19), (6, 18), (7, 17), (8, 19), (9, 18), (10, 19), (11, 19), (12, 18)] ∧
    payBy [(1, 31), (4, 30), (7, 31), (10, 31)] = [(1, 30), (4, 29), (7, 30), (10, 30)] ∧
    payBy [(1, 31), (2, 28), (3, 31), (4, 30), (5, 31), (6, 30), (7, 31), (8, 31), (9, 30), (10, 31), (11, 30), (12, 31)] =
      [(1, 30), (2, 27), (3, 30), (4, 29), (5, 29), (6, 29), (7, 30), (8, 28), (9, 29), (10, 30), (11, 25), (12, 30)]
```

### The 10th and the 15th of every month in 2026 and 2027, as the IRS moves them

- **Law:** IRS Pub. 509 (2026) and (2027), General Tax Calendar and Employer's Tax Calendar, which "make the adjustments for Saturdays, Sundays, and legal holidays".
- **Says:** the rule gives the printed dates for employees' tip reports (due on the 10th) and for monthly deposits (due on the 15th), among them October 13, 2026, October 12, 2027 and February 17, 2026, which skip a weekend and a Monday holiday.
- **Why:** 48 dates from outside the project, for the same rule that moves the returns.

```lean
theorem irs_calendar :
    federalMonthly 2026 10 = [(1, 12), (2, 10), (3, 10), (4, 10), (5, 11), (6, 10), (7, 10), (8, 10), (9, 10), (10, 13), (11, 10), (12, 10)] ∧
    federalMonthly 2027 10 = [(1, 11), (2, 10), (3, 10), (4, 12), (5, 10), (6, 10), (7, 12), (8, 10), (9, 10), (10, 12), (11, 10), (12, 10)] ∧
    federalMonthly 2026 15 = [(1, 15), (2, 17), (3, 16), (4, 15), (5, 15), (6, 15), (7, 15), (8, 17), (9, 15), (10, 15), (11, 16), (12, 15)] ∧
    federalMonthly 2027 15 = [(1, 15), (2, 16), (3, 15), (4, 15), (5, 17), (6, 15), (7, 15), (8, 16), (9, 15), (10, 15), (11, 15), (12, 15)]
```

### No tax line of the business year is without a date

- **Law:** none; this ties the calendar to the plan.
- **Says:** for every tax line of the yearly plan there is a return in the calendar that reports it, except for the lines on Schedule SE and Form 8959, which go with Form 1040, and a payment for missing health coverage, which the IRS bills. The inputs that an entry names exist in the plan.
- **Why:** a tax added to the plan without its return would show an amount and no deadline. Now the proof fails.
- **Limits:** returns without a tax line, such as Form 1120-S, must be thought of; information returns such as Form 1099 are not in the calendar.

```lean
theorem every_line_has_a_date :
    (∀ s ∈ yearPlan.steps, s.shown.isTax = true → (withoutEntry.any fun f => Nat.beq (key f) (key s.form)) = true ∨ ∃ e ∈ Returns, e.reports s = true) ∧
    (∀ e ∈ Returns, match e.applies with | .choice i _ | .given i => yearPlan.pos i < yearPlan.inputs.length | _ => True)
```


## Flat rates in numbers

Source: [`proofs/TaxKernel/FlatRates.lean`](TaxKernel/FlatRates.lean)

`Flat.correct` in `Families.lean` is a lemma about arithmetic: it takes whatever rate a member stores. A member with the wrong rate would satisfy it too. The theorems here therefore state the legal rate of each member as a number, so that a
wrong stored rate makes the proof fail. Rates are in thousandths of a percent. The members that are not here have such a statement next to their rule: seven in `special_flat_correct`, one in `partner_correct`, three next to the Florida rules for minerals and fire premiums.

### Two federal taxes on corporations, with their rates: 20% of accumulated earnings, 20% of undistributed holding company income

- **Law:** IRC 531 "equal to 20 percent of the accumulated taxable income"; 541 "equal to 20 percent of the undistributed personal holding company income".
- **Says:** for every amount, each tax is the nearest cent to that percentage of the amount, halves up.
- **Why:** the general theorem on flat taxes holds for any stored rate, also a wrong one. This one fails if a stored rate is not the one in the statute.
- **Limits:** what belongs in the amount, and whether the corporation owes the tax at all, are inputs and conditions of the rules.

```lean
theorem flat_corporate_correct (x : Int) :
    Nearest (accumulated.rule.run [x]) (x * 20000) 100000 ∧ Nearest (holding.rule.run [x]) (x * 20000) 100000
```

### Five federal excise taxes, with their rates: air freight 6.25%, local telephone 3%, tanning 10%, imported ozone products 1%, harbor use 0.125%

- **Law:** IRC 4271(a), 4251(b)(2), 5000B(a), 4461(b); Instructions for Form 6627 (Rev. January 2026), Part V.
- **Says:** for every amount, each tax is the nearest cent to that percentage of the amount, halves up.
- **Why:** as for the corporate taxes: a wrong stored rate makes this proof fail.

```lean
theorem flat_excise_correct (x : Int) :
    Nearest (airCargo.rule.run [x]) (x * 6250) 100000 ∧ Nearest (phone.rule.run [x]) (x * 3000) 100000 ∧ Nearest (tanning.rule.run [x]) (x * 10000) 100000 ∧
    Nearest (ozoneProduct.rule.run [x]) (x * 1000) 100000 ∧ Nearest (harbor.rule.run [x]) (x * 125) 100000
```

### Five Florida charges, with their rates: gross receipts tax 2.5%, surplus lines 4.94%, dry cleaning 2%, no equipment tax return 25%, equipment left off the return 15%

- **Law:** s. 203.01(1)(b)1., s. 626.932(1), s. 376.70(1), s. 193.072(1)(a) and (c), Fla. Stat. (2026).
- **Says:** for every amount, each charge is the nearest cent to that percentage of the amount, halves up.
- **Why:** as for the federal taxes: a wrong stored rate makes this proof fail.

```lean
theorem flat_florida_correct (x : Int) :
    Nearest (grossReceipts.rule.run [x]) (x * 2500) 100000 ∧ Nearest (surplusLines.rule.run [x]) (x * 4940) 100000 ∧ Nearest (dryCleaning.rule.run [x]) (x * 2000) 100000 ∧
    Nearest (tppNoReturn.rule.run [x]) (x * 25000) 100000 ∧ Nearest (tppOmitted.rule.run [x]) (x * 15000) 100000
```

### Four local percentages, with their rates: 25% for doing business without a tax receipt, 2% kept by a Bal Harbour operator, 25% for fraud in Surfside and in Bal Harbour

- **Law:** s. 205.053(2), Fla. Stat. (2026); Bal Harbour Village resort tax packet (2023), items 5 and 7(c); Surfside Town Code s. 70-117(c).
- **Says:** for every amount of tax, each result is the nearest cent to that percentage of it, halves up.
- **Why:** as for the federal taxes: a wrong stored rate makes this proof fail.

```lean
theorem flat_local_correct (x : Int) :
    Nearest (lbtNoReceipt.rule.run [x]) (x * 25000) 100000 ∧ Nearest (balCredit.rule.run [x]) (x * 2000) 100000 ∧ Nearest (surfFraudRule.rule.run [x]) (x * 25000) 100000 ∧
    Nearest (balFraudRule.rule.run [x]) (x * 25000) 100000
```


## Fast name checks

Source: [`proofs/TaxKernel/Names.lean`](TaxKernel/Names.lean)

The library check compares about two thousand names. Comparing strings two by two inside Lean's proof checker took more than 17 GB of memory and never
finished, so names are first turned into numbers, which the checker compares quickly, and the lists are split by the bits of those numbers before anything
is compared. The theorems here say that the fast checks prove the same facts as the slow ones.

Supporting lemmas: `bytesKey_inj`, `fold_bounds`, `bytesKey_injective`, `key_injective`, `covers_mem`, `apart_nodup`, `nodup_split`, `distinct_nodup`, `nodup_of_keys`.


## Which theorems cover which rule

Rules built from a family are covered by the family's theorems, which hold for every member.

| Go function | Covered by |
|---|---|
| `FederalIncomeTaxWithheld` | its own theorems |
| `FederalIncomeTaxWithheldWholeDollars` | its own theorems |
| `FederalIncomeTaxWithheldOldForm` | its own theorems |
| `SocialSecurityEmployee` | its own theorems |
| `SocialSecurityEmployer` | its own theorems |
| `MedicareEmployee` | its own theorems |
| `MedicareEmployer` | its own theorems |
| `AdditionalMedicareWithheld` | its own theorems |
| `FutaTax` | its own theorems |
| `SupplementalWageWithheld` | its own theorems |
| `BackupWithholding` | its own theorems |
| `SelfEmploymentNetEarnings` | its own theorems |
| `SelfEmploymentSocialSecurity` | its own theorems |
| `SelfEmploymentMedicare` | its own theorems |
| `FederalCorporateIncomeTax` | its own theorems |
| `StockRepurchaseExcise` | its own theorems |
| `AccumulatedEarningsTax` | family `Flat`, its own theorems |
| `PersonalHoldingCompanyTax` | family `Flat`, its own theorems |
| `NetOperatingLossDeduction` | its own theorems |
| `BusinessInterestAllowed` | its own theorems |
| `CorporateCharitableDeduction` | its own theorems |
| `Section179Allowed` | its own theorems |
| `IndividualIncomeTax` | its own theorems |
| `StandardDeduction` | its own theorems |
| `QbiThreshold` | its own theorems |
| `AcaAverageEmployees` | its own theorems |
| `AcaIsLargeEmployer` | its own theorems |
| `AcaPaymentNoCoverage` | its own theorems |
| `AcaPaymentInadequateCoverage` | its own theorems |
| `LateDepositPenalty` | its own theorems |
| `FloridaSalesTax` | its own theorems |
| `FloridaSalesTaxStatePart` | its own theorems |
| `FloridaSalesTaxCountyPart` | its own theorems |
| `FloridaCollectionAllowance` | its own theorems |
| `FloridaApportionmentFraction` | its own theorems |
| `FloridaCorporateIncomeTax` | its own theorems |
| `FloridaReemploymentTax` | its own theorems |
| `FloridaReemploymentTaxNewEmployer` | its own theorems |
| `FloridaDeedTax` | family `PerHundred`, its own theorems |
| `FloridaMortgageStampTax` | its own theorems |
| `FloridaNoteStampTax` | its own theorems |
| `FloridaIntangibleTax` | its own theorems |
| `PaycheckTaxesWithheld` | its own theorems |
| `NetPay` | its own theorems |
| `EmployerPayrollTaxes` | its own theorems |
| `FederalCorporateTaxAfterFlorida` | its own theorems |
| `CorporateIncomeTaxesCombined` | its own theorems |
| `SelfEmploymentTax` | its own theorems |
| `OwnerTaxableIncome` | its own theorems |
| `QualifiedBusinessIncome` | its own theorems |
| `FloridaTangibleTaxableValue` | its own theorems |
| `AdditionalMedicareLiability` | its own theorems |
| `NetInvestmentIncomeTax` | its own theorems |
| `IndividualIncomeTaxWithGains` | its own theorems |
| `IndividualAlternativeMinimumTax` | its own theorems |
| `QbiDeduction` | its own theorems |
| `BuiltInGainTaxed` | its own theorems |
| `BuiltInGainCarriedForward` | its own theorems |
| `BuiltInGainsTax` | its own theorems |
| `ExcessNetPassiveIncome` | its own theorems |
| `ExcessPassiveIncomeTax` | its own theorems |
| `MeetsCorporateAmtIncomeTest` | its own theorems |
| `CorporateAlternativeMinimumTax` | its own theorems |
| `OwesBaseErosionTax` | its own theorems |
| `BaseErosionTax` | its own theorems |
| `BonusDepreciation` | its own theorems |
| `ExcessBusinessLoss` | its own theorems |
| `UnrelatedBusinessIncomeTax` | its own theorems |
| `TipCredit` | its own theorems |
| `HealthPlanResearchFee` | family `Rated`, its own theorems |
| `MisclassifiedWorkerTax` | its own theorems |
| `NonresidentAlienAddOn` | its own theorems |
| `GamblingWinningsWithheld` | its own theorems |
| `FutaCreditAdjustment` | its own theorems |
| `FutaTaxForYear` | its own theorems |
| `FarmWagesTaxable` | its own theorems |
| `IsSemiweeklyDepositor` | its own theorems |
| `IsNextDayDepositDue` | its own theorems |
| `MayPayWithForm941` | its own theorems |
| `DepositShortfallAllowed` | family `AtLeast`, its own theorems |
| `ForeignPersonWithholding` | its own theorems |
| `ForeignSellerWithholding` | its own theorems |
| `ForeignPartnerWithholding` | family `Rated`, its own theorems |
| `PartnershipInterestSaleWithholding` | family `Flat`, its own theorems |
| `WholeDollars` | its own theorems |
| `ScheduleSeNetEarnings` | its own theorems |
| `ScheduleSeSocialSecurity` | its own theorems |
| `ScheduleSeMedicare` | its own theorems |
| `ScheduleSeDeduction` | its own theorems |
| `Form8959SelfEmployment` | its own theorems |
| `SepDeductionLimit` | its own theorems |
| `SepExcess` | its own theorems |
| `Form7206Deduction` | its own theorems |
| `Form8995BusinessIncome` | its own theorems |
| `Form8995TwentyPercent` | its own theorems |
| `Form8995Minimum` | its own theorems |
| `Form8995Allowed` | its own theorems |
| `EarnedIncomeCreditPossible` | its own theorems |
| `Form1040Tax` | its own theorems |
| `LateReturnPenalty` | its own theorems |
| `LatePaymentPenalty` | its own theorems |
| `CorporateEstimatedInstallment` | its own theorems |
| `OwnerEstimatedTaxRequired` | its own theorems |
| `OwnerEstimatedInstallment` | its own theorems |
| `IrsInterestRate` | its own theorems |
| `EstimatedTaxAddition` | its own theorems |
| `LatePassThroughReturn` | its own theorems |
| `InformationReturnPenalty` | its own theorems |
| `IntentionalInformationReturnPenalty` | family `AtLeast`, its own theorems |
| `TrustFundRecoveryPenalty` | its own theorems |
| `AccuracyOrFraudPenalty` | family `Rated`, its own theorems |
| `IsSubstantialUnderstatement` | its own theorems |
| `BadCheckPenalty` | its own theorems |
| `ExcessiveRefundClaimPenalty` | family `Flat`, its own theorems |
| `ProhibitedTransactionTax` | its own theorems |
| `RetirementPlanExciseTax` | family `Rated`, its own theorems |
| `ExcessParachutePayment` | its own theorems |
| `GoldenParachuteTax` | its own theorems |
| `FoundationInvestmentIncomeTax` | family `Flat`, its own theorems |
| `SelfDealingTax` | its own theorems |
| `SelfDealingManagerTax` | its own theorems |
| `ExcessBenefitTax` | its own theorems |
| `ExcessBenefitManagerTax` | its own theorems |
| `ExemptOrganizationExecutivePayTax` | its own theorems |
| `UniversityEndowmentTax` | its own theorems |
| `ExemptOrganizationExciseTax` | family `Rated`, its own theorems |
| `InsiderStockCompensationTax` | family `Flat`, its own theorems |
| `StructuredSettlementFactoringTax` | its own theorems |
| `CobraFailureTax` | its own theorems |
| `HealthPlanFailureTax` | its own theorems |
| `HealthPlanFailureYearLimit` | its own theorems |
| `NonconformingHealthPlanTax` | family `Flat`, its own theorems |
| `PensionDistributionWithheld` | its own theorems |
| `RailroadTier1Employee` | its own theorems |
| `RailroadTier1Employer` | its own theorems |
| `RailroadTier2` | its own theorems |
| `HouseholdWagesTaxable` | its own theorems |
| `HouseholdOwesFuta` | its own theorems |
| `SmallInsuranceCompanyTax` | its own theorems |
| `ImputedUnderpayment` | its own theorems |
| `NetBaseYearIncome` | its own theorems |
| `FiscalYearRequiredPayment` | its own theorems |
| `DividendEquivalentAmount` | its own theorems |
| `BranchProfitsTax` | its own theorems |
| `ForeignTransportationIncomeTax` | family `Flat`, its own theorems |
| `ReitDistributionTax` | its own theorems |
| `FundDistributionTax` | its own theorems |
| `ImportedSubstanceFallbackTax` | family `Flat`, its own theorems |
| `ForeignProcurementTax` | family `Flat`, its own theorems |
| `MerchandiseProcessingFee` | its own theorems |
| `InformalEntryFee` | its own theorems |
| `SmallEmployerHealthCredit` | its own theorems |
| `PensionStartupCredit` | its own theorems |
| `PensionContributionCredit` | its own theorems |
| `PaidLeaveCredit` | its own theorems |
| `ChildCareCredit` | its own theorems |
| `MilitaryDifferentialPayCredit` | its own theorems |
| `ResearchCredit` | its own theorems |
| `ResearchCreditSimplified` | its own theorems |
| `CharitableDeductionAfterFloor` | its own theorems |
| `HighwayFuelTax` | family `Rated`, its own theorems |
| `AviationFuelTax` | family `Rated`, its own theorems |
| `AlternativeFuelEquivalents` | its own theorems |
| `AlternativeFuelTax` | family `Rated`, its own theorems |
| `InlandWaterwayFuelTax` | family `Rated`, its own theorems |
| `HeavyVehicleAnnualTax` | its own theorems |
| `HeavyVehicleUseTax` | its own theorems |
| `HeavyTruckRetailTax` | its own theorems |
| `HeavyTruckPartsTax` | its own theorems |
| `HighwayTireTax` | its own theorems |
| `GasGuzzlerTax` | its own theorems |
| `AirTicketTax` | its own theorems |
| `InternationalAirTax` | its own theorems |
| `AirCargoTax` | family `Flat`, its own theorems |
| `LocalTelephoneTax` | family `Flat`, its own theorems |
| `IndoorTanningTax` | family `Flat`, its own theorems |
| `IndoorTanningTaxIncluded` | its own theorems |
| `CoalTax` | its own theorems |
| `VaccineTax` | its own theorems |
| `SuperfundPetroleumTax` | its own theorems |
| `SuperfundChemicalTax` | family `Rated`, its own theorems |
| `OzoneChemicalTax` | its own theorems |
| `OzoneImportedProductTax` | family `Flat`, its own theorems |
| `SportFishingArcheryTax` | family `Rated`, its own theorems |
| `FishingRodTax` | its own theorems |
| `ArrowShaftTax` | its own theorems |
| `FirearmsAmmunitionTax` | its own theorems |
| `NfaTransferMakingTax` | family `Rated`, its own theorems |
| `NfaOccupationalTax` | family `Rated`, its own theorems |
| `ShipPassengerTax` | family `PerUnit`, its own theorems |
| `HarborMaintenanceTax` | family `Flat`, its own theorems |
| `ForeignInsuranceTax` | its own theorems |
| `UnregisteredObligationTax` | its own theorems |
| `RemittanceTransferTax` | its own theorems |
| `WageringTax` | family `Rated`, its own theorems |
| `WageringOccupationalTax` | its own theorems |
| `DistilledSpiritsTax` | its own theorems |
| `WineTax` | its own theorems |
| `WineProducerCredit` | its own theorems |
| `WineTaxAfterCredit` | its own theorems |
| `BeerTax` | its own theorems |
| `SmallCigarCigaretteTax` | its own theorems |
| `LargeCigarTax` | its own theorems |
| `CigarettePaperTubeTax` | its own theorems |
| `TobaccoByWeightTax` | family `Rated` |
| `TobaccoOccupationalTax` | its own theorems |
| `FloridaUseTax` | its own theorems |
| `FloridaServiceAndRentalTax` | its own theorems |
| `FloridaCashTotal` | its own theorems |
| `FloridaCashChange` | its own theorems |
| `FloridaSalesTaxLatePenalty` | family `AtLeast`, its own theorems |
| `FloridaUndisclosedSalesTaxPenalty` | family `Late`, its own theorems |
| `FloridaAmusementMachineTax` | family `IncludedBy`, its own theorems |
| `FloridaVendingFoodTax` | family `IncludedBy`, its own theorems |
| `FloridaVendingOtherTax` | family `IncludedBy`, its own theorems |
| `FloridaConcessionStandTax` | family `IncludedBy`, its own theorems |
| `FloridaPackageStoreTaxIncluded` | family `IncludedBy`, its own theorems |
| `FloridaMixedDrinksTaxIncluded` | family `IncludedBy`, its own theorems |
| `FloridaPackageStoreTax` | family `Rated`, its own theorems |
| `FloridaMixedDrinksTax` | family `Rated`, its own theorems |
| `FloridaCommercialElectricityTax` | its own theorems |
| `FloridaNewMobileHomeTax` | its own theorems |
| `FloridaBoatTax` | its own theorems |
| `FloridaCommercialRentTax` | its own theorems |
| `FloridaRemoteSellerMustRegister` | its own theorems |
| `FloridaRentalCarSurcharge` | its own theorems |
| `FloridaNewTireFee` | family `PerUnit`, its own theorems |
| `FloridaBatteryFee` | its own theorems |
| `FloridaPrepaidWirelessFee` | family `PerUnit`, its own theorems |
| `FloridaDryCleaningTax` | family `Flat`, its own theorems |
| `FloridaLeaseholdValue` | its own theorems |
| `FloridaLeaseholdIntangibleTax` | its own theorems |
| `FloridaLeaseholdTaxPayment` | its own theorems |
| `FloridaCommunicationsTax` | family `Rated`, its own theorems |
| `FloridaLocalCommunicationsTax` | its own theorems |
| `FloridaGrossReceiptsTax` | family `Flat`, its own theorems |
| `FloridaGasIndexTax` | its own theorems |
| `FloridaFuelTax` | family `Rated`, its own theorems |
| `FloridaSurplusLinesTax` | family `Flat`, its own theorems |
| `FloridaSurplusLinesServiceFee` | its own theorems |
| `FloridaDailyInterestFactor` | its own theorems |
| `FloridaInterest` | its own theorems |
| `FloridaCollectionFee` | family `AtLeast`, its own theorems |
| `FloridaCorporateInstallment` | its own theorems |
| `FloridaCorporateUnderpayment` | its own theorems |
| `FloridaEstimatedTaxPenalty` | its own theorems |
| `FloridaEstimatedTaxInterest` | its own theorems |
| `FloridaCorporateLatePenaltyOnTax` | family `Late`, its own theorems |
| `FloridaCorporateLatePenalty` | its own theorems |
| `FloridaReemploymentLatePenalty` | its own theorems |
| `FloridaLeasedWorkerReemploymentTax` | its own theorems |
| `FloridaStampTaxLatePenalty` | family `LateLeast`, its own theorems |
| `FloridaGrossReceiptsLatePenalty` | family `LateLeast`, its own theorems |
| `FloridaPropertyLevy` | its own theorems |
| `FloridaNonHomesteadAssessedValue` | its own theorems |
| `FloridaTangiblePropertyTax` | its own theorems |
| `FloridaTangibleNoReturnPenalty` | family `Flat`, its own theorems |
| `FloridaTangibleLatePenalty` | family `Late`, its own theorems |
| `FloridaTangibleOmittedPenalty` | family `Flat`, its own theorems |
| `FloridaPropertyDiscountRate` | its own theorems |
| `FloridaPropertyTaxPayment` | its own theorems |
| `FloridaPropertyInstallment` | its own theorems |
| `FloridaPropertyDelinquencyInterest` | its own theorems |
| `FloridaAnnualReportFee` | its own theorems |
| `FloridaPollutantsTax` | family `Rated`, its own theorems |
| `FloridaWaterQualityTax` | its own theorems |
| `FloridaInlandProtectionTax` | its own theorems |
| `FloridaPerchloroethyleneTax` | its own theorems |
| `FloridaOilTax` | family `Rated`, its own theorems |
| `FloridaTieredOilTax` | its own theorems |
| `FloridaGasProductionTax` | family `Rated`, its own theorems |
| `FloridaSulfurProductionTax` | family `Rated`, its own theorems |
| `FloridaSolidMineralsTax` | family `Flat`, its own theorems |
| `FloridaMineralTonnageTax` | family `Rated`, its own theorems |
| `MiamiDadeLakeBeltFee` | its own theorems |
| `FloridaEvergladesFarmTax` | its own theorems |
| `FloridaBasinFarmTax` | its own theorems |
| `FloridaCitrusAssessment` | its own theorems |
| `FloridaCitrusAssessmentByWeight` | its own theorems |
| `FloridaInsurancePremiumTax` | family `Rated`, its own theorems |
| `FloridaInsurerSalaryCredit` | its own theorems |
| `FloridaPremiumTaxAfterCredits` | its own theorems |
| `FloridaFirePremiumPart` | family `Rated`, its own theorems |
| `FloridaFireMarshalAssessment` | family `Flat`, its own theorems |
| `FloridaCommercialFireSurcharge` | family `Flat`, its own theorems |
| `FloridaFirefighterPremiumTax` | its own theorems |
| `FloridaPolicePremiumTax` | its own theorems |
| `FloridaCompAdministrationAssessment` | family `Rated`, its own theorems |
| `FloridaSpecialDisabilityAssessment` | family `Rated`, its own theorems |
| `FloridaCigaretteTax` | its own theorems |
| `FloridaCigaretteStampDiscount` | its own theorems |
| `FloridaTobaccoProductsTax` | its own theorems |
| `FloridaBeverageTax` | its own theorems |
| `FloridaBeerContainerTax` | its own theorems |
| `FloridaBeerMetricContainerTax` | its own theorems |
| `FloridaDistributorAllowance` | family `Rated`, its own theorems |
| `FloridaBreakageDeduction` | family `Rated`, its own theorems |
| `FloridaSlotMachineTax` | family `Rated`, its own theorems |
| `FloridaSlotMachineYearlyFees` | its own theorems |
| `FloridaSlotShortfallShare` | its own theorems |
| `FloridaCardroomTax` | family `Rated`, its own theorems |
| `FloridaCardroomAdmissionTax` | its own theorems |
| `FloridaCardroomTableFee` | its own theorems |
| `FloridaVehicleWarrantyFee` | its own theorems |
| `FloridaDealerPlateTax` | its own theorems |
| `FloridaFractionalAircraftTax` | its own theorems |
| `FloridaAsphaltTax` | its own theorems |
| `FloridaCommunicationsAllowance` | family `Rated`, its own theorems |
| `FloridaStorageTankFee` | its own theorems |
| `MiamiParkingSurcharge` | its own theorems |
| `PropertyLevy` | its own theorems |
| `CityMillage2026` | its own theorems |
| `CityDebtMillage2026` | its own theorems |
| `DistrictMillage2026` | its own theorems |
| `FireRescueMillage2026` | its own theorems |
| `LibraryMillage2026` | its own theorems |
| `PropertyTaxCity2026` | its own theorems |
| `PropertyTaxSchools2026` | its own theorems |
| `PropertyTaxRegional2026` | its own theorems |
| `PropertyTaxCounty2026` | its own theorems |
| `PropertyTaxBill2026` | its own theorems |
| `CityMillage2025` | its own theorems |
| `CityDebtMillage2025` | its own theorems |
| `DistrictMillage2025` | its own theorems |
| `FireRescueMillage2025` | its own theorems |
| `LibraryMillage2025` | its own theorems |
| `PropertyTaxCity2025` | its own theorems |
| `PropertyTaxSchools2025` | its own theorems |
| `PropertyTaxRegional2025` | its own theorems |
| `PropertyTaxCounty2025` | its own theorems |
| `PropertyTaxBill2025` | its own theorems |
| `TouristDevelopmentTax` | its own theorems |
| `ProfessionalSportsTax` | its own theorems |
| `ConventionDevelopmentTax` | its own theorems |
| `MiamiBeachResortTaxRooms` | its own theorems |
| `MiamiBeachResortTaxFood` | its own theorems |
| `BalHarbourResortTaxRooms` | its own theorems |
| `BalHarbourResortTaxFood` | its own theorems |
| `SurfsideResortTaxRooms` | its own theorems |
| `SurfsideResortTaxFood` | its own theorems |
| `LocalRoomTaxes` | its own theorems |
| `MiamiDadeSalesTax` | its own theorems |
| `AllRoomTaxes` | its own theorems |
| `HomelessDomesticViolenceTax` | its own theorems |
| `HomelessTaxNewBusinessMustContinue` | its own theorems |
| `HotelFoodBeverageTax` | its own theorems |
| `CountyTouristTaxDealerCredit` | its own theorems |
| `SurfsideResortTaxCredit` | its own theorems |
| `BalHarbourResortTaxCommission` | family `Flat`, its own theorems |
| `SurfsideResortTaxLatePenalty` | its own theorems |
| `BalHarbourResortTaxLatePenalty` | its own theorems |
| `SurfsideResortTaxInterest` | its own theorems |
| `BalHarbourResortTaxInterest` | its own theorems |
| `SurfsideResortTaxFraudPenalty` | family `Flat`, its own theorems |
| `BalHarbourResortTaxFraudPenalty` | family `Flat`, its own theorems |
| `MiamiDadeDeedStateTax` | family `PerHundred`, its own theorems |
| `MiamiDadeDeedSurtax` | family `PerHundred`, its own theorems |
| `MiamiDadeDeedTax` | its own theorems |
| `MiamiDadeLocalFuelTax` | family `Rated`, its own theorems |
| `MiamiDadeUtilityTaxElectricity` | family `Rated`, its own theorems |
| `MiamiDadeUtilityTaxWater` | family `Rated`, its own theorems |
| `MiamiDadeUtilityTaxNaturalGas` | family `Rated`, its own theorems |
| `MiamiDadeUtilityTaxPropane` | family `Rated`, its own theorems |
| `MiamiDadeUtilityTaxManufacturedGas` | family `Rated`, its own theorems |
| `MiamiDadeUtilityTaxFuelOil` | its own theorems |
| `MiamiDadeUtilityTaxFuelOilPerGallon` | family `Rated`, its own theorems |
| `MiamiDadeLocalCommunicationsTax` | family `Rated`, its own theorems |
| `MiamiDadeStormwaterFee` | its own theorems |
| `MiamiDadeWaterSewerConnectionCharge` | family `Rated`, its own theorems |
| `LocalBusinessTax` | its own theorems |
| `LocalBusinessTaxEatingPlace` | its own theorems |
| `LocalBusinessTaxParking` | its own theorems |
| `LocalBusinessTaxOfficeSpace` | its own theorems |
| `LocalBusinessTaxLatePenalty` | its own theorems |
| `LocalBusinessTaxNoReceiptPenalty` | family `Flat`, its own theorems |
| `LocalBusinessTaxTransferFee` | its own theorems |
| `MiamiDadeSalesTaxCountyPart` | its own theorems |
| `MiamiDadeBoatTax` | its own theorems |
| `QuarterWages` | its own theorems |
| `QuarterSocialSecurityWages` | its own theorems |
| `QuarterReemploymentWages` | its own theorems |
| `YearFutaWages` | its own theorems |
| `SocialSecurityEmployerQuarter` | its own theorems |
| `MedicareEmployerQuarter` | its own theorems |
| `SocialSecurityEmployerYear` | its own theorems |
| `MedicareEmployerYear` | its own theorems |
| `FloridaReemploymentTaxQuarter` | its own theorems |
| `FloridaReemploymentTaxYear` | its own theorems |
| `FutaTaxYear` | its own theorems |
| `YearSocialSecurityWithheld` | its own theorems |
| `YearMedicareWithheld` | its own theorems |
| `YearAdditionalMedicareWithheld` | its own theorems |
| `YearIncomeTaxWithheld` | its own theorems |
| `AcaPaymentNoCoverageYear` | its own theorems |
| `HomelessTaxOnSale` | its own theorems |
| `SurtaxedPartOfItem` | its own theorems |
| `MiamiDadeSalesTaxInvoice` | its own theorems |
| `MiamiDadeSalesTaxInvoiceCountyPart` | its own theorems |
| `FederalInstallmentFromLastYear` | its own theorems |
| `FloridaInstallmentFromLastYear` | its own theorems |
