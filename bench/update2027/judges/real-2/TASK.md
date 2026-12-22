# Writing a judge program

You write an independent program that computes the 18 functions of `packet/SPEC.md`. It is used to grade other people's work, so it has to be right to the cent. Correctness matters far more than speed or brevity.

- Read the law and the official documents in `packet/`. `packet/SPEC.md` fixes names, units, ranges and rounding. Use no other source: not the internet, not files outside your own directory, not your memory of a rate or threshold. Every number must come from a page you found in the packet.
- Python 3, standard library only, exact arithmetic (`fractions.Fraction` or integers). No floating point.
- One file `judge.py` in your directory with
  - `compute(year: int, name: str, args: tuple[int, ...]) -> int` for year 2026 and 2027, every function name of the spec, arguments in the order of the spec;
  - `THRESHOLDS: dict[int, dict[str, dict[str, list[int]]]]`: year -> function -> parameter name -> every value of that parameter where the calculation changes (caps, bracket edges, exemptions, minimums);
  - above every number a comment with file, line and a short quote.
- "2027" means the law for calendar year 2027 as published on 2026-12-22 in the packet. Where the packet holds no newer rule, the older one still applies.
- One file `NOTES.md`: for each function what changed from 2026 to 2027 (or "no change" and why you believe so), at least three examples worked out by hand with every step, every point where the documents leave room for two readings and which one you chose and why, and what you are unsure of.
- Check yourself: rework your hand examples, use worked examples and tables printed in the packet, test values around every threshold.

Do not look at any directory other than your own. In your last message give the list of changes from 2026 to 2027 and the open questions, in at most 40 lines.
