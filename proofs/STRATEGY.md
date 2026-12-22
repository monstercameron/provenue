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
