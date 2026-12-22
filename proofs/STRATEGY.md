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

## From rules to answers: plans

A rule says how much a tax is on an amount. Someone still has to decide which rules apply, for which period, for which place, on which amount, and how the rounded results are added. That used to be hand-written
Go, and the later bugs were all there. It is now data in Lean too (`TaxKernel/Business`), with its own theorems:

- **Periods.** Each tax used in a plan carries the period over which the law or the return settles it (one payment of wages, a quarter, a year, one sale, one document, one tax bill), with a quoted passage. An
  amount worked out for another period is marked as an estimate, and a check rejects every plan that uses an estimate for a longer period than its own.
- **Plans.** A plan lists its inputs and its steps: a value, the condition under which it applies, who pays, to whom, on which form. Its arithmetic may only add, subtract and compare; every rate and every
  rounding is inside a rule. The interval check of the rules covers plans as well, so a plan never calls a rule outside the range for which the rule was proved. Go methods are printed from the plans, and a test
  reads them back.
- **Places.** One list of places holds every spelling that the tables use. A label belongs to one place, and an unknown label is an error.

What stays outside: whether the user's answers are true, whether the conditions of a plan are a correct reading of the law (they are written next to the citations, and some are proved equal to an independent table),
and the calendar of due dates, which is still Go.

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
