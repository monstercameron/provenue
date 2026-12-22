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

The first half is closed as far as mathematics can close it. For the second half we use five aids: every number carries a verbatim quote that a script compares with the archived law; every theorem names the
passage it formalises; properties that the law must have are proved, so that a misreading is likely to break one; separately published government documents are proved to agree with each other; and results are
compared with outside calculations collected by someone who could not see our code.

## Why these properties

We did not try to prove as many things as possible. Each headline theorem belongs to one of six kinds, chosen by asking what a business loses money over.

1. **Meaning.** The result is the statutory formula in exact fractions, rounded the way the law says. "To the nearest cent" is written as `Nearest t n d`: twice the amount lies within one unit of twice the
   result, with halves going up. Only one whole number satisfies that (`Nearest.unique`), so such a theorem fixes the tax completely. Where possible the formula in the theorem is written differently from the
   program. The withholding tables, for example, are programmed as the IRS prints them (base amount plus a rate on the excess) and proved equal to a sum of slices taxed at their own rates, which is how
   Congress wrote them.
2. **Edges.** Most tax errors sit at thresholds: "over" versus "not over", a cap applied before or after a rate, an exemption used twice. For each threshold a theorem says what happens on it and next to it.
3. **Sanity.** A tax is not negative, does not exceed its base, and does not fall when the base grows. The published research on testing tax software (metamorphic testing) uses exactly these relations because
   nobody has a list of right answers. Testing tries some inputs; here they hold for all. When a property turned out to be false, the counterexample is proved instead, because it is a fact about the law or
   about an official table.
4. **Conservation.** Money is neither lost nor created: take-home pay plus withholding equals wages, state part plus county part equals the tax collected, taxable amount plus tax equals the cash in the till.
   This is what bookkeeping reconciles.
5. **Agreement over time and between parts.** Payroll taxes are yearly but collected per paycheck. The year-long theorems show that any sequence of paychecks adds up to the annual tax within half a cent per
   paycheck.
6. **Agreement between documents.** Two official publications that describe the same tax must give the same number. The strongest example: a year of withholding under IRS Publication 15-T equals the income tax
   under Revenue Procedure 2025-32. A typing error in any of about 50 numbers would break that proof.

And one property holds for every rule at once: **the Go code neither overflows, nor divides by zero, nor differs from the mathematics**, for every input in its declared range (`go_computes_spec`).

## How a rule becomes Go

A rule is not Go code with a proof next to it. It is a piece of data in a small language defined in Lean (`Lang.lean`). That language has two meanings, both defined in Lean: exact integer arithmetic, and
arithmetic as Go performs it (64-bit numbers that wrap around, division that drops the remainder and crashes on zero). One theorem, `range_sound`, shows that whenever a simple interval check succeeds the two
meanings agree. The check is run by Lean's kernel for every rule. The tax theorems are proved about the exact meaning and therefore hold for the Go meaning.

The same data is then printed as Go. The printer is not proved. Instead a test parses the printed Go with Go's own parser and compares the result with the rule, node by node, and also replays thousands of
values computed inside Lean.

## Rounding

The law often does not say how to round. Where it does, the theorem uses its words (Florida sales tax: "carried to the third decimal place", up "when the third decimal is greater than four"; proved equal to
ordinary half-up rounding of the exact amount). Where it is silent, the kernel uses the general federal rule of 26 U.S.C. 6313 (half a cent or more becomes a cent), and the note says so. All rules round once, at the end, unless
an official table or example shows otherwise.

## What is trusted

- Lean 4's kernel and its three standard axioms. `sorry`, extra axioms and `native_decide` are rejected by `make verify`.
- The model of Go's integer arithmetic (about 60 lines in `Lang.lean`, taken from the Go specification).
- The printer, apart from the parse-back test, and the Go compiler.
- The reading of the law. This is the largest item by far.

## What is not covered

Eligibility and classification questions (is this worker an employee, is this item exempt), facts (what the income is), deadlines, elections and filing procedure. The kernel takes amounts and yes/no answers as
inputs. Each record in `research/` states when a tax applies; a tax professional decides whether it does.

---

# The theorems

93 headline theorems with notes, 48 supporting lemmas, 49 shipped rules.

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

Supporting lemmas: `fit_some`, `mul_corners`, `mul_corners'`, `mulIval_sound`, `div_sound`, `InRange.snoc`, `InRange.nil`, `InRange.cons`, `FitsAll.snoc`, `range_sound`, `rangeArgs_sound`.


## Rules, statutory constants and the checks every rule must pass

Source: [`proofs/TaxKernel/Rule.lean`](TaxKernel/Rule.lean)

Supporting lemmas: `Rule.go_correct`, `Nearest.unique`.


## Shared arithmetic: rates and rounding

Source: [`proofs/TaxKernel/Common.lean`](TaxKernel/Common.lean)

Supporting lemmas: `halfUp_nearest`, `halfUp_mono`, `ceilDiv_ceil`.


## Rule families

Source: [`proofs/TaxKernel/Families.lean`](TaxKernel/Families.lean)

Many taxes have the same shape: a percentage of an amount, or so much per gallon. Each family has one constructor and one set of theorems, proved for every
possible member. Adding a tax of a known shape therefore needs a citation but no new proof.

### Every flat-rate tax is its rate times the amount, to the nearest cent

- **Law:** the citation carried by each member.
- **Says:** for every amount, the result is the unique whole number of cents nearest to amount times rate, halves up.
- **Why:** one proof covers every present and future member, so the only thing left to check for a new flat tax is its citation.
- **Limits:** says nothing about what belongs in the amount.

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

- **Law:** Florida s. 201.02(1)(a) and s. 201.08(1): "for each $100 or fractional part thereof".
- **Says:** the tax is the rate times the number of hundreds, where that number is the amount divided by $100 rounded up.
- **Why:** multiplying by a percentage instead (0.7% rather than 70 cents per started $100) is the standard mistake with stamp taxes; it undercharges by up to one unit rate.

```lean
theorem PerHundred.correct (f : PerHundred) (x : Int) :
    ∃ k, Ceil k x 10000 ∧ f.rule.run [x] = k * f.rate.value
```

### The rounding-up in "$100 or fraction thereof" costs less than one unit rate

- **Law:** same.
- **Says:** the tax is at least rate × amount / $100 and exceeds it by less than one unit rate.
- **Why:** bounds the difference between the stamp-tax wording and a plain percentage.

```lean
theorem PerHundred.bounds (f : PerHundred) (hr : 0 ≤ f.rate.value) (x : Int) :
    x * f.rate.value ≤ 10000 * f.rule.run [x] ∧ 10000 * f.rule.run [x] ≤ (x + 9999) * f.rate.value
```

Supporting lemmas: `Flat.eval`, `PerUnit.eval`, `PerHundred.eval`.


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
- **Says:** whenever a rule calls another by name, the body it was proved with is the body shipped under that name; every named constant has the one value listed in `Params`; no variable is out of scope; rule and constant names are unique.
- **Why:** the Go code refers to functions and constants by name, while the proofs refer to their contents. This closes the gap between the two.

```lean
theorem all_consistent :
    Rules.all (fun r => r.body.scoped r.inputs.length &&
      r.body.calls.all (fun c => Rules.any fun q => q.fn == c.1 && same q.body c.2) &&
      r.body.csts.all (fun c => Params.any fun p => p.name == c.1 && p.value == c.2)) = true ∧
    (Rules.map (·.fn)).Nodup ∧ (Params.map (·.name)).Nodup
```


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

### A year of withholding equals the year's income tax, for an employee with one job and the standard deduction

- **Law:** Pub. 15-T (2026) schedules and line 1g, against Rev. Proc. 2025-32 tables and standard deduction.
- **Says:** for joint filers, single filers and heads of household, the annual tentative withholding on wages W (Step 2 box not checked) is exactly the income tax on W minus the standard deduction.
- **Why:** this is the purpose of the withholding system, and it links two independently published IRS documents. Any wrong number in either (about 50 of them) would break it.
- **Limits:** one job all year, no other income, credits or itemized deductions; before per-paycheck rounding.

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

### Interest limit: interest income, plus 30% of positive adjusted income, plus floor plan interest

- **Law:** IRC 163(j)(1), last sentence: "The amount determined under subparagraph (B) shall not be less than zero."
- **Says:** the deduction is the lesser of interest paid and that sum; a loss does not reduce it below interest income.
- **Why:** the last sentence of the statute is easy to miss, and it only matters for loss years.

```lean
theorem interest_correct (p inc a f : Int) :
    ∃ cap, Nearest cap (max 0 a * 30000) 100000 ∧ interest.run [p, inc, a, f] = min p (inc + cap + f)
```

### Corporate gifts: only the part between 1% and 10% of income counts

- **Law:** IRC 170(b)(2)(A) as amended for 2026: deductible "only to the extent that the aggregate ... exceeds 1 percent ... and does not exceed 10 percent".
- **Says:** the deduction is never negative, never more than the gifts, and never more than 9% of income (plus a cent of rounding); gifts at or below 1% of income give nothing.
- **Why:** the 1% floor is new in 2026, so older software does not have it.

```lean
theorem gifts_correct (g i : Int) (hg : 0 ≤ g) :
    0 ≤ gifts.run [g, i] ∧ gifts.run [g, i] ≤ g ∧ 100000 * gifts.run [g, i] ≤ 9000 * max 0 i + 100000 ∧ (100 * g ≤ i → gifts.run [g, i] = 0)
```

### Section 179: capped at $2,560,000, reduced dollar for dollar above $4,090,000, gone at $6,650,000

- **Law:** IRC 179(b)(1) to (3); Rev. Proc. 2025-32, section 4.24.
- **Says:** the allowance never exceeds the cost, the income or the reduced limit, and is zero once purchases reach $6,650,000.
- **Why:** $6,650,000 is not in the source; deriving the end of the phase-out checks both amounts together.

```lean
theorem s179_correct (c b : Int) (hc : 0 ≤ c) :
    0 ≤ s179.run [c, b] ∧ s179.run [c, b] ≤ c ∧ (0 ≤ b → s179.run [c, b] ≤ b) ∧ s179.run [c, b] ≤ 256000000 ∧
    (c ≤ 256000000 → c ≤ b → s179.run [c, b] = c) ∧ (665000000 ≤ c → s179.run [c, b] = 0)
```

### The business income threshold for each filing status, and the joint threshold is twice the single one

- **Law:** IRC 199A(e)(2); Rev. Proc. 2025-32, section 4.26.
- **Says:** status 0 (single) and 2 (head of household) use $201,750, 1 (joint) $403,500, 3 (married separately) $201,775.
- **Why:** the odd $25 for separate filers is easily lost by "halving the joint amount" ($201,750).

```lean
theorem qbiThreshold_values : qbiThreshold.run [0] = 20175000 ∧ qbiThreshold.run [2] = 20175000 ∧ qbiThreshold.run [3] = 20177500 ∧
    qbiThreshold.run [1] = 2 * qbiThreshold.run [0]
```

### Business income deduction, simple case: 20%, limited by 20% of other taxable income, at least $400 for an active business

- **Law:** IRC 199A(a), (b)(2)(A), (i).
- **Says:** the deduction is at least $400 when business income is at least $1,000; otherwise it is the smaller of the two 20% amounts.
- **Why:** the $400 minimum is new for 2026.
- **Limits:** valid only up to the income threshold (`QbiThreshold`); above it, wage and property limits apply and this rule must not be used. The statute's minimum can exceed taxable income; the caller must not let the deduction create a loss.

```lean
theorem qbi_correct (q t g : Int) :
    ∃ a b, Nearest a (q * 20000) 100000 ∧ Nearest b (max 0 (t - g) * 20000) 100000 ∧
      qbi.run [q, t, g] = if 100000 ≤ q then max (min a b) 40000 else min a b
```

### The 2026 ACA amounts follow from the statute's formula

- **Law:** IRC 4980H(c)(5): amounts grow by the premium adjustment percentage and are rounded down to a multiple of $10; Rev. Proc. 2025-26: factor 1.6726771319.
- **Says:** $2,000 and $3,000 times 1.6726771319, rounded down to a multiple of $10, are $3,340 and $5,010.
- **Why:** checks the two published amounts against their legal derivation.

```lean
theorem aca_amounts : 2000 * 16726771319 / 10000000000 / 10 * 10 = (3340 : Int) ∧ 3000 * 16726771319 / 10000000000 / 10 * 10 = (5010 : Int)
```

### An employer is "large" exactly when the 12-month average reaches 50

- **Law:** IRC 4980H(c)(2)(A) and (E); 26 CFR 54.4980H-2(b)(1): "rounded to the next lowest whole number".
- **Says:** the rule returns 50 or more if and only if full-time months times 120 plus part-time hours is at least 72,000 (50 x 12 x 120).
- **Why:** this is a cliff: one hour can decide whether the whole regime applies. The proof shows that rounding down never moves the line.
- **Limits:** the seasonal worker exception and the grouping of related companies are for the caller.

```lean
theorem ale_cliff (ft h : Int) : 50 ≤ aleSize.run [ft, h] ↔ 72000 ≤ ft * 120 + h
```

### ACA payments: the first 30 employees are free, and partial coverage never costs more than none

- **Law:** IRC 4980H(a), (b)(1), (b)(2), (c)(2)(D).
- **Says:** the no-coverage payment is one-twelfth of $3,340 for each full-time employee above 30, to the nearest cent, and zero at 30 or fewer. The other payment is one-twelfth of $5,010 per credited employee and is never larger.
- **Why:** the overall limit in (b)(2) is what makes offering some coverage never worse than offering none; the proof confirms the rule respects it for every headcount.

```lean
theorem aca_correct (n c : Int) :
    Nearest (acaNoOffer.run [n]) (max 0 (n - 30) * 334000) 12 ∧ (n ≤ 30 → acaNoOffer.run [n] = 0) ∧
    acaOffer.run [n, c] ≤ acaNoOffer.run [n] ∧
    ∃ b, Nearest b (c * 501000) 12 ∧ acaOffer.run [n, c] = min b (acaNoOffer.run [n])
```

### Late deposit penalty: 2%, 5% or 10%, by days late

- **Law:** IRC 6656(b)(1)(A)(i) to (iii).
- **Says:** nothing when on time; 2% for 1 to 5 days, 5% for 6 to 15 days, 10% from day 16; to the nearest cent. The tiers replace each other and do not add up.
- **Why:** the boundary days (5/6 and 15/16) are where such code is usually off by one.

```lean
theorem lateDeposit_correct (d n : Int) :
    Nearest (lateDeposit.run [d, n]) (d * (if n ≤ 0 then 0 else if n ≤ 5 then 2000 else if n ≤ 15 then 5000 else 10000)) 100000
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

### Social Security: the employer pays exactly what the employee pays

- **Law:** IRC 3101(a) and 3111(a), both 6.2 percent on the same wages.
- **Says:** the two rules return the same amount for every paycheck.
- **Why:** Form 941 line 5a reports the combined 12.4%; a mismatch between the halves is a common reconciliation error.

```lean
theorem ss_shares_equal (w y : Int) : ssEmployer.run [w, y] = ssEmployee.run [w, y]
```

### Medicare: the employer pays exactly what the employee pays (before Additional Medicare Tax)

- **Law:** IRC 3101(b)(1) and 3111(b), both 1.45 percent.
- **Says:** the two rules agree for every paycheck.
- **Why:** same reconciliation purpose as for Social Security.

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
- **Limits:** this is what the employer withholds. The employee's own liability depends on filing status and is settled on Form 8959.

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

- **Law:** 26 CFR 31.3402(g)-1(a)(2) and (7); Pub. 15 (2026), section 7.
- **Says:** withholding is 22% of the part of this payment that keeps the year at or below $1 million plus 37% of the part above, rounded once to the nearest cent.
- **Why:** the payment that crosses $1 million must be split; applying 37% to all of it, or 22% to all of it, is the usual mistake.

```lean
theorem supplemental_correct (p y : Int) (hp : 0 ≤ p) :
    Nearest (supplemental.run [p, y])
      ((below 100000000 (y + p) - below 100000000 y) * 22000 + (above 100000000 (y + p) - above 100000000 y) * 37000) 100000
```

### Backup withholding: 24% to the nearest cent

- **Law:** IRC 3406(a)(1): the fourth lowest rate under section 1(c), stated as 24% in Pub. 15 (2026).
- **Says:** exactly that.
- **Why:** correctness statement.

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
- **Limits:** optional methods, church employee income and farm income are not covered.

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

### Social Security part of self-employment tax: wages use up the base first

- **Law:** IRC 1401(a) 12.4 percent; 1402(b)(1) limits self-employment income to the wage base "minus the amount of the wages paid to such individual".
- **Says:** the tax is 12.4% of the part of net earnings that fits under $184,500 after counting wages, to the nearest cent.
- **Why:** owners who also hold a job are the case most often computed wrong.

```lean
theorem seSs_correct (n w : Int) (hn : 0 ≤ n) :
    Nearest (seSs.run [n, w]) ((below 18450000 (w + n) - below 18450000 w) * 12400) 100000
```

### Medicare part of self-employment tax: 2.9% of all net earnings

- **Law:** IRC 1401(b)(1).
- **Says:** exactly that, to the nearest cent.
- **Why:** correctness statement.

```lean
theorem seMed_correct (n : Int) : Nearest (seMed.run [n]) (n * 2900) 100000
```

### A self-employed person pays both halves of FICA

- **Law:** IRC 1401 compared with 3101 and 3111.
- **Says:** on the same base, the 12.4% and 2.9% taxes equal the employee and employer shares added together, to within one cent.
- **Why:** ties two separate chapters of the Code together; a wrong rate in either would break it.

```lean
theorem se_equals_both_halves (n y : Int) (hn : 0 ≤ n) :
    let both
```

Supporting lemmas: `overYear_drift`, `seNet_eval`.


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
- **Says:** if annual wages rise, annual tentative withholding falls by at most 12 cents.
- **Why:** bounds the practical effect of the irregularity: under one cent on a biweekly paycheck.

```lean
theorem boxSingle_almost_mono (x y : Int) (h : x ≤ y) : whBoxSingle.run [x] ≤ whBoxSingle.run [y] + 12 * 100000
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

### Withholding is the exact worksheet result to the nearest cent

- **Law:** IRC 3402(a); Pub. 15-T (2026), Worksheet 1A, lines 1a to 4b.
- **Says:** the amount withheld, less any extra the employee asked for, is the exact annual amount after credits divided by the number of pay periods, rounded to the nearest cent with halves up.
- **Why:** this is the correctness statement. `Nearest.unique` shows only one number satisfies it.
- **Limits:** the publication permits, but does not define, rounding to cents. Rounding at every worksheet line instead of once can differ by a cent.

```lean
theorem withholding_correct (w p st bx o d c e : Int) (hp : 1 ≤ p) :
    Nearest (federalWithholding.run [w, p, st, bx, o, d, c, e] - e) (dueSpec w p st bx o d c) (p * 100000)
```

### A bigger paycheck never has less withheld

- **Law:** Pub. 15-T (2026), Worksheet 1A.
- **Says:** with the same Form W-4 and pay frequency, raising taxable wages cannot reduce federal withholding, for every schedule except Single with the Step 2 box.
- **Why:** the first thing an employee notices. The exception is real and comes from the printed table (`boxSingle_not_mono`).

```lean
theorem withholding_mono (w w' p st bx o d c e : Int) (hp : 1 ≤ p) (h : w ≤ w') (hx : ¬(st ≠ 1 ∧ st ≠ 2 ∧ bx = 1)) :
    federalWithholding.run [w, p, st, bx, o, d, c, e] ≤ federalWithholding.run [w', p, st, bx, o, d, c, e]
```

### Claiming more credits never raises withholding

- **Law:** Form W-4 Step 3; Pub. 15-T (2026), Worksheet 1A, lines 3a to 3c.
- **Says:** withholding is non-increasing in the Step 3 amount.
- **Why:** guards the sign and position of the credit in the calculation, a classic transcription error.

```lean
theorem withholding_credit_antitone (w p st bx o d c c' e : Int) (hp : 1 ≤ p) (h : c ≤ c') :
    federalWithholding.run [w, p, st, bx, o, d, c', e] ≤ federalWithholding.run [w, p, st, bx, o, d, c, e]
```

### Withholding is never negative and never more than 37% of the wage

- **Law:** Pub. 15-T (2026): 37% is the highest rate in every schedule.
- **Says:** with no Step 4(a) other income and no Step 4(c) extra amount, withholding is between zero and 37% of taxable wages (plus half a cent of rounding).
- **Why:** withholding that could exceed pay would be a payroll incident. It also shows no rounding or bracket path leaks above the top rate.
- **Limits:** other income or an extra amount can push withholding above this bound, and can even exceed the paycheck; that is what the employee asked for.

```lean
theorem withholding_bounds (w p st bx d c : Int) (hw : 0 ≤ w) (hp : 1 ≤ p) (hd : 0 ≤ d) (hc : 0 ≤ c) :
    0 ≤ federalWithholding.run [w, p, st, bx, 0, d, c, 0] ∧
    100000 * federalWithholding.run [w, p, st, bx, 0, d, c, 0] ≤ 37000 * w + 50000
```

### The whole-dollar option is the exact worksheet result to the nearest dollar

- **Law:** Pub. 15-T (2026), Rounding: "dropping amounts under 50 cents and increasing amounts from 50 to 99 cents to the next dollar".
- **Says:** the result less the extra amount is 100 cents times the exact amount rounded to the nearest dollar, halves up.
- **Why:** the IRS wage-bracket tables use whole dollars, so this version is the one compared with thousands of official table entries.
- **Limits:** rounds the exact amount once. Rounding to cents first and then to dollars could differ when the exact amount is just under 50 cents.

```lean
theorem withholdingDollars_correct (w p st bx o d c e : Int) (hp : 1 ≤ p) :
    ∃ t, federalWithholdingDollars.run [w, p, st, bx, o, d, c, e] = 100 * t + e ∧
      Nearest t (dueSpec w p st bx o d c) (p * 100000 * 100)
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
    federalWithholdingOldForm.run [w, p, 0, 2, e] = federalWithholding.run [w, p, 0, 0, 0, 0, 0, e] ∧
    federalWithholdingOldForm.run [w, p, 1, 3, e] = federalWithholding.run [w, p, 1, 0, 0, 0, 0, e]
```

Supporting lemmas: `eval_schedule`, `run_schedule`, `withholding_eval`, `tentative_mono`, `tentative_bounds`.


## Florida corporate income tax

Source: [`proofs/TaxKernel/Florida/Corporate.lean`](TaxKernel/Florida/Corporate.lean)

Law: s. 220.11(2)(a) and 220.1105(5) (5.5%), s. 220.14 ($50,000 exemption), s. 220.15 (three-factor apportionment, sales counted twice),
s. 220.13(1)(a)1. (Florida's own tax is added back, so it is not deducted from its own base). Form F-1120 instructions fix the rounding of the fraction: six decimal places.
S corporations, partnerships, LLCs taxed as such and sole proprietors do not owe this tax on ordinary business income.

### An apportionment factor is a true share: between 0 and 100%

- **Law:** s. 220.15(2), (4), (5): numerator in this state, denominator everywhere.
- **Says:** the factor is within half a millionth of inside/everywhere when that is a proper fraction, and always between 0 and 1,000,000.
- **Why:** a factor above 100% would tax income twice.

```lean
theorem factor_bounds (a b : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ factor.run [a, b] ∧ factor.run [a, b] ≤ 1000000
```

### The apportionment fraction uses the statutory weights, including the special cases

- **Law:** s. 220.15(1): sales 50 percent, property 25, payroll 25; paragraph (a): a single existing factor counts 100 percent; (b): without sales, property and payroll 50 percent each; (c): without property or payroll, the other counts 33 1/3 percent and sales 66 2/3 percent. Rule 12C-1.015(2): a taxpayer not doing business inside and outside Florida has "all of its adjusted federal income" taxed; so with no factor at all the fraction is 100%. F-1120 instructions: round each weighted factor to six decimals.
- **Says:** for all eight combinations of missing factors, the rule gives the sum of the weighted factors, each rounded half up.
- **Why:** the reweighting cases are rarely tested in practice because few taxpayers hit them; a proof covers them at no extra cost. The one-third weights are used exactly, not as 0.33.

```lean
theorem apportionment_correct (a b c d e f : Int) :
    apportionment.run [a, b, c, d, e, f] = fractionSpec (factor.run [a, b]) (factor.run [c, d]) (factor.run [e, f]) b d f
```

### The fraction never exceeds 100%, and a business entirely in Florida gets exactly 100%

- **Law:** s. 220.15(1).
- **Says:** the fraction is between 0 and 1,000,000 millionths; if every existing factor is wholly in Florida it equals 1,000,000 despite the rounding of each part.
- **Why:** weights of 1/3 and 2/3 with rounding could in principle add up to 999,999 or 1,000,001. They do not.

```lean
theorem apportionment_bounds (a b c d e f : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) (he : 0 ≤ e) (hf : 0 ≤ f) :
    0 ≤ apportionment.run [a, b, c, d, e, f] ∧ apportionment.run [a, b, c, d, e, f] ≤ 1000000
```

### Florida corporate tax: 5.5% of apportioned income above $50,000

- **Law:** s. 220.12 (net income is the apportioned share "less the exemption allowed by s. 220.14"), s. 220.14(1) ($50,000), s. 220.1105(5) (5.5 percent).
- **Says:** apportioned income is the nearest cent to income times fraction, and the tax is 5.5% of what exceeds $50,000, to the nearest cent.
- **Why:** the order matters. The exemption comes off after apportionment, so a multistate taxpayer keeps the full $50,000.
- **Limits:** the short-year proration of the exemption and the once-per-controlled-group limit are the caller's responsibility.

```lean
theorem corporateTax_correct (i a : Int) :
    ∃ fl, Nearest fl (max 0 i * a) 1000000 ∧ Nearest (corporateTax.run [i, a]) (max 0 (fl - 5000000) * 5500) 100000
```

### A Florida-only corporation earning $50,000 or less owes nothing; above that, the tax starts from zero

- **Law:** s. 220.14(1).
- **Says:** with fraction 100%, tax is zero up to $50,000 (and for losses), and 5.5% of the excess beyond, to the nearest cent. There is no jump at $50,000.
- **Why:** an exemption (first $50,000 free) is often confused with a threshold (everything taxed once you pass it). This settles which one was coded.

```lean
theorem corporateTax_exemption (i : Int) :
    (i ≤ 5000000 → corporateTax.run [i, 1000000] = 0) ∧
    (5000000 ≤ i → Nearest (corporateTax.run [i, 1000000]) ((i - 5000000) * 5500) 100000)
```

### Rounding the apportioned income first moves the tax by less than three hundredths of a cent

- **Law:** silent on intermediate rounding. Form F-1120 has a line for apportioned income, which is where this rule rounds.
- **Says:** compared with the exact fraction 5.5% x max(0, income x fraction - $50,000), the result is off by at most 0.5275 cent, of which 0.5 is the final rounding.
- **Why:** a program that rounds only once (as both control teams did) can differ by a cent. This bounds the difference and shows neither is drifting.
- **Limits:** a case where the two differ exists only when the exact tax is within 0.0275 cent of a half cent.

```lean
theorem corporateTax_near_exact (i a : Int) :
    -(52750000000) ≤ 100000000000 * corporateTax.run [i, a] - max 0 (max 0 i * a - 5000000 * 1000000) * 5500 ∧
    100000000000 * corporateTax.run [i, a] - max 0 (max 0 i * a - 5000000 * 1000000) * 5500 ≤ 52750000000
```

Supporting lemmas: `factor_eval`, `factor_correct`, `factor_whole`, `apportionment_all_florida`, `corporateTax_eval`.


## Florida documentary stamp and intangible taxes

Source: [`proofs/TaxKernel/Florida/Documents.lean`](TaxKernel/Florida/Documents.lean)

Law: s. 201.02(1)(a) (deeds), s. 201.08(1) (notes and mortgages), s. 199.133(1) (nonrecurring intangible tax on mortgages). The Miami-Dade deed rate and surtax are in
`MiamiDade/Documents.lean`.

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
theorem note_le_mortgage (x : Int) : note.run [x] ≤ mortgage.rule.run [x] ∧ (x ≤ 70000000 → note.run [x] = mortgage.rule.run [x])
```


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


## Results that combine several taxes

Source: [`proofs/TaxKernel/Composite.lean`](TaxKernel/Composite.lean)

A business rarely wants one tax. It wants a paycheck, an employer's cost, a corporate year. These rules only call proved rules and combine their results. Their theorems are about the
combination: nothing is lost or counted twice, and the order in which one government's tax reduces another's base is the legal one.

### A paycheck is conserved: take-home pay plus taxes withheld equals the wages

- **Law:** IRC 3403 makes the employer liable for exactly what must be withheld.
- **Says:** take-home pay is between zero and the wages, and whenever the taxes do not exceed the wages, take-home pay plus the four taxes add up to the wages to the cent.
- **Why:** this is the identity a payroll register is reconciled with. It fails in software that rounds net pay on its own.
- **Limits:** if the employee asks for more extra withholding than the check can bear, take-home pay is zero and the shortfall is not modelled.

```lean
theorem paycheck_conserved (w p st bx o d c e y : Int) (hw : 0 ≤ w) (h : 0 ≤ withheld.run [w, p, st, bx, o, d, c, e, y]) :
    0 ≤ netPay.run [w, p, st, bx, o, d, c, e, y] ∧ netPay.run [w, p, st, bx, o, d, c, e, y] ≤ w ∧
    (withheld.run [w, p, st, bx, o, d, c, e, y] ≤ w → netPay.run [w, p, st, bx, o, d, c, e, y] + withheld.run [w, p, st, bx, o, d, c, e, y] = w)
```

### Required taxes never exceed 46% of a paycheck (plus two cents of rounding), so take-home pay is never negative

- **Law:** top rates of 37% (IRC 1(j)(2)), 6.2%, 1.45% and 0.9% (IRC 3101).
- **Says:** for an employee with no other income and no extra amount on Form W-4, the four withheld taxes lie between zero and 46% of the wages plus two cents, and never exceed the wages.
- **Why:** a system-wide check over all four rules at once. Sign errors, unit errors or an overlap between the Social Security and Additional Medicare ranges would break it.
- **Limits:** other income (Step 4a) and extra withholding (Step 4c) can exceed a small paycheck; they are excluded here.

```lean
theorem withheld_bounds (w p st bx d c y : Int) (hw : 0 ≤ w) (hp : 1 ≤ p) (hd : 0 ≤ d) (hc : 0 ≤ c) :
    0 ≤ withheld.run [w, p, st, bx, 0, d, c, 0, y] ∧ 100 * withheld.run [w, p, st, bx, 0, d, c, 0, y] ≤ 46 * w + 200 ∧
    withheld.run [w, p, st, bx, 0, d, c, 0, y] ≤ w
```

### The employer's payroll taxes are the sum of the four, never more than 19.05% of wages

- **Law:** 6.2% + 1.45% (IRC 3111), at most 6% FUTA (IRC 3301), at most 5.4% reemployment tax (s. 443.131).
- **Says:** the total is non-negative and at most 19.05% of the paycheck plus two cents, for every year-to-date position, credit reduction and Florida rate.
- **Why:** gives a business a safe upper limit for budgeting, valid for any employee.

```lean
theorem employer_bounds (w y cr r : Int) (hw : 0 ≤ w) (hc : 0 ≤ cr ∧ cr ≤ 5400) (hr : 0 ≤ r ∧ r ≤ 5400) :
    0 ≤ employerTaxes.run [w, y, cr, r] ∧ 10000 * employerTaxes.run [w, y, cr, r] ≤ 1905 * w + 20000
```

### Corporate year: Florida's tax is computed on income before itself, and the federal tax on income after it

- **Law:** IRC 164(a)(3) allows a deduction for state income taxes; s. 220.13(1)(a)1. adds back to Florida's base "the amount of any tax upon or measured by income ... paid or accrued as a liability to the District of Columbia or any state of the United States which is deductible from gross income" for federal purposes.
- **Says:** federal tax is the nearest cent to 21% of (income - Florida tax), where Florida tax depends only on income and the apportionment fraction. There is no circular computation.
- **Why:** the two bases refer to each other, and spreadsheets often solve this by iteration or ignore the deduction. The add-back removes the circle.

```lean
theorem corporate_order (i a : Int) :
    Nearest (corporateFederal.run [i, a]) (max 0 (i - Florida.corporateTax.run [i, a]) * 21000) 100000 ∧
    corporateBoth.run [i, a] = Florida.corporateTax.run [i, a] + corporateFederal.run [i, a]
```

### For a Florida-only corporation, earning more always leaves at least as much after tax

- **Law:** IRC 11(b); ss. 220.11, 220.14.
- **Says:** for incomes x ≤ y, income after both taxes at y is at least that at x, to the cent. The combined tax never exceeds 25.345% of income (21% + 5.5% x 79%) plus one cent.
- **Why:** rules out a cliff, including at the $50,000 exemption, and gives the true combined top rate; adding 21 and 5.5 to 26.5 overstates it.

```lean
theorem corporate_no_cliff (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    x - corporateBoth.run [x, 1000000] ≤ y - corporateBoth.run [y, 1000000] ∧
    100000 * corporateBoth.run [x, 1000000] ≤ 25345 * x + 100000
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

- **Law:** IRC 164(f)(1) ("one-half of the taxes imposed by section 1401"), IRC 63(c).
- **Says:** the result is the larger of zero and income - (half the self-employment tax, to the nearest cent) - standard deduction - business income deduction.
- **Why:** deducting the whole self-employment tax, or forgetting the half, is a common error in owner estimates.

```lean
theorem ownerTaxable_correct (i s q st : Int) :
    ∃ h, Nearest h s 2 ∧ ownerTaxable.run [i, s, q, st] = max 0 (i - h - standardDeduction.run [st] - q)
```

Supporting lemmas: `seTax_eval`.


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
| `StockRepurchaseExcise` | family `Flat` |
| `AccumulatedEarningsTax` | family `Flat` |
| `PersonalHoldingCompanyTax` | family `Flat` |
| `NetOperatingLossDeduction` | its own theorems |
| `BusinessInterestAllowed` | its own theorems |
| `CorporateCharitableDeduction` | its own theorems |
| `Section179Allowed` | its own theorems |
| `IndividualIncomeTax` | its own theorems |
| `StandardDeduction` | its own theorems |
| `QbiDeductionBelowThreshold` | its own theorems |
| `QbiThreshold` | its own theorems |
| `AcaAverageEmployees` | its own theorems |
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
| `FloridaDeedTax` | family `PerHundred` |
| `FloridaMortgageStampTax` | family `PerHundred`, its own theorems |
| `FloridaNoteStampTax` | its own theorems |
| `FloridaIntangibleTax` | family `Flat` |
| `PaycheckTaxesWithheld` | its own theorems |
| `NetPay` | its own theorems |
| `EmployerPayrollTaxes` | its own theorems |
| `FederalCorporateTaxAfterFlorida` | its own theorems |
| `CorporateIncomeTaxesCombined` | its own theorems |
| `SelfEmploymentTax` | its own theorems |
| `OwnerTaxableIncome` | its own theorems |
