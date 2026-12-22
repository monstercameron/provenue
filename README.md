# Provenue

**Business taxes where the code is printed from the proof.**

Provenue is an experiment. It takes the taxes that three governments (the United States, Florida and Miami-Dade County) put on one business,
states each rule in [Lean 4](https://lean-lang.org), proves properties about it, and prints the Go source from the same object that was proved.
An API and a small tax portal sit on top.

The question behind it: if AI agents can now write proofs, should ordinary business software be backed by them? The
[devlog](devlog/DEVLOG.md) records every decision, mistake and result with timestamps so the cost can be measured as well as the benefit.

> **Status: work in progress.** Research and proof foundations are being built now. Nothing here is ready to use.
>
> **Not tax advice.** A proof shows that code matches a written specification. It cannot show that the specification reads the law the way
> a court or tax agency would.

## How a number gets from the law into the program

```
law/            statute, regulation or official table, saved with URL and SHA-256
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

## What is proved once, for every rule

`proofs/TaxKernel/Sound.lean` gives each rule two meanings: exact integer mathematics, and Go's 64-bit arithmetic with wrap-around and
truncating division. The theorem `range_sound` shows the two agree for every input in the rule's declared range. A theorem about the
mathematics is therefore a theorem about the Go code, given the trusted parts listed in [AGENTS.md](AGENTS.md) and the devlog.

## Build

Tool versions are pinned in `mise.toml` (Lean 4.37.1, Go 1.28rc1).

```sh
mise install
cd proofs && lake build      # check every proof
```

## License

Code is under the [MIT License](LICENSE). Files in `law/` are government documents collected from the public sources listed in
[`law/MANIFEST.tsv`](law/MANIFEST.tsv); no rights are claimed in them.
