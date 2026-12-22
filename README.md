# Provenue

**Business taxes where the code is printed from the proof.**

[![verify](https://github.com/monstercameron/provenue/actions/workflows/verify.yml/badge.svg)](https://github.com/monstercameron/provenue/actions/workflows/verify.yml)

Provenue is an experiment. It takes the taxes that three governments (the United States, Florida and Miami-Dade County) put on one business,
states each rule in [Lean 4](https://lean-lang.org), proves properties about it, and prints the Go source from the same object that was proved.
An API and a small tax portal sit on top.

The question behind it: if AI agents can now write proofs, should ordinary business software be backed by them?


> **Not tax advice, and not for filing.** A proof shows that code matches a written specification. It cannot show that the specification reads the
> law the way a court or tax agency would. No tax professional has reviewed this work.

![The portal showing why a number is what it is: the inputs, the result, the words of the law and what is proved](web/screenshots/why-this-number.png)

## What came out so far

**Cost.** One day, AI agents directed by one person, 2.0 million tokens written ([table](devlog/EFFORT.md)). About 1.6 lines of Lean for each line of Go logic.

**Benefit: not shown yet for the main question.**

- Two ordinary Go versions of 18 functions, about four minutes each, gave the same answers as the proved kernel, apart from one case on which the law is silent. The kernel needed two corrections to get there. One was a rule that was
  wrong despite a valid proof: Lean shows that the code matches our reading of the law, not that the reading is right.
- When small faults were planted, the quick tests of the ordinary versions missed 6.6% and 7.9% of them, the proofs 1.3% ([details](bench/mutation/RESULTS.md)). That compares proofs that got much attention with tests that got little. A stronger baseline is being built.
- The errors that reached a page were in the code that calls the rules (wrong city, wrong period), where there was no proof.
- What the proofs did find: cliffs and contradictions in the law that nobody had asked about ([examples](research/)).

**The next test decides:** update both kinds of code to the law of 2027 and count what goes wrong. The [design](bench/update2027/DESIGN.md) was published before the first run. A result against proofs will be published as well.

**Scope.** 363 tax rules and 1,781 legal constants, each constant with a verbatim quote that a script finds in the archived law. 219 of 260 researched taxes, fees and penalties have at least one rule ([list](research/COVERAGE.md)); many rules share a few simple
shapes. Against 26,766 outside cases, 26,597 agree and the rest are explained [one by one](bench/compare/REPORT.md); those cases reach 57 of the rules. For the other 306 the reading of the law has been checked only against quotes, official examples inside the proofs and our own second look ([evidence for each rule](research/EVIDENCE.md)). This is not the first tax law in Lean ([prior work](research/prior-work.md)).

## Try it

Tool versions are pinned in `mise.toml` (Lean 4.37.1, Go 1.28rc1).

```sh
mise install
make portal && bin/provenue -addr 127.0.0.1:8080    # then open http://127.0.0.1:8080
```

In the portal you can work through a business year, one paycheck, one sale or one property purchase, and use a calculator for every single rule. Beside each tax, "Why this number?"
shows the inputs, the law and the theorems.

From Go, the kernel is an ordinary package without dependencies. Amounts are whole cents:

```go
tax, err := kernel.FederalCorporateIncomeTax(10_000_000) // $100,000.00 of taxable income: 2100000, which is $21,000.00
```

## Check it

```sh
make verify    # every proof, the axiom audit, all quotes, the notes, Go tests, the outside comparison and the portal
```

GitHub runs the same chain on every push.

## How a number gets from the law into the program

```
law/            statute, regulation or official table, saved with address and SHA-256
  │  verbatim quote, checked by a script
research/       one record per tax: rate, trigger, rounding, exceptions
  │
proofs/         Lean: constant (with its quote) → rule → theorems
  │  printed, then parsed back and compared
kernel/         generated Go, standard library only
  │
tax/            business scenarios: a paycheck, an invoice, a corporate year
  │
server/  web/   API (GoWebFrameWire) and portal (GoWebFrameWerks, GoWebFrameWidgets)
```

`proofs/TaxKernel/Sound.lean` gives each rule two meanings: exact integer mathematics, and Go's 64-bit arithmetic with wrap-around and
truncating division. The theorem `range_sound` shows that the two agree for every input in the rule's declared range. A theorem about the
mathematics is therefore a theorem about the Go code, given the parts that must be trusted ([list](proofs/STRATEGY.md#what-is-trusted)).

## Where to look

| | |
|---|---|
| [bench/update2027/DESIGN.md](bench/update2027/DESIGN.md) | The law-change experiment, written before it runs |
| [proofs/STRATEGY.md](proofs/STRATEGY.md) | Which properties were proved, and why these |
| [proofs/PROOF_NOTES.md](proofs/PROOF_NOTES.md) | Every theorem: the law, the meaning, the reason, the limits |
| [devlog/DEVLOG.md](devlog/DEVLOG.md) | Every decision, mistake and result, with times |
| [devlog/EFFORT.md](devlog/EFFORT.md) | Time and tokens for each agent |
| [research/](research/) | The tax records, notes on conflicts between sources, prior work |
| [bench/](bench/) | Outside comparison, differential test, planted faults |

## License

Code is under the [MIT License](LICENSE). Files in `law/` are government documents collected from the public sources listed in
[`law/MANIFEST.tsv`](law/MANIFEST.tsv); no rights are claimed in them.
