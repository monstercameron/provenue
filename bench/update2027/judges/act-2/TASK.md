# Writing the second judge program for the act

`ACT.txt` is an invented amending act for a software experiment. It amends the 2026 law in `packet/`. `packet/SPEC.md` describes 18 functions; the act changes six of them. You write an independent program that computes these six **under the act**. It is used to grade other people's work, so it has to be right to the cent.

- Use only `ACT.txt` and `packet/`. Not the internet, not files outside your directory, not your memory of a rate or threshold.
- Python 3, standard library only, exact arithmetic (`fractions.Fraction` or integers), no floating point.
- `judge.py` with
  - `compute(name: str, args: tuple[int, ...]) -> int` for the six changed functions, arguments in the order of the spec;
  - `THRESHOLDS: dict[str, dict[str, list[int]]]`: function -> parameter -> every value where the calculation changes under the old or the new rule;
  - comments that quote the section applied.
- `NOTES.md`: for each section three examples worked out by hand with every step, and **every place where the text allows two readings**, with both readings, the one you chose, and an input at which they differ. Read like a hostile lawyer; a missed ambiguity makes the experiment unfair.
- State whether the act could be read to change any of the other twelve functions.

In your last message do NOT describe the content of the act or the content of any ambiguity: the person who receives it must not learn it. Say only that it is finished, how many places with two readings you found, and which section numbers they are in.
