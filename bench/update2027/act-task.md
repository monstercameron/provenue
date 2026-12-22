# Writing the invented act and its program

An experiment asks how well different ways of building software cope with a change in the law. One of its tasks uses an **invented** amending act, so that nobody can know it from memory. You write that act and a program that computes the taxes under it.

You see `packet/` (2026 law and official documents) and `packet/SPEC.md` (18 functions). Use nothing else: no internet, no files outside your directory.

**The act**, `ACT.txt`: a realistic amending act in the style of a statute, headed "INVENTED FOR A SOFTWARE EXPERIMENT. NOT LAW.", effective for calendar year 2026 as amendments to the 2026 law in the packet. Exactly six sections. A lot has fixed which function each section changes and in what way:

1. `FUTAEmployer`: a different rounding rule
2. `ACAPaymentA`: a minimum or maximum amount of tax
3. `SelfEmploymentTax`: an exemption, deduction or threshold that phases out
4. `CorporateIncomeTax`: a special rate inside a window of amounts
5. `SocialSecurityEmployee`: steps in a different order
6. `FloridaCorporateTax`: a cap after which a second, different rate applies

If a pairing cannot be made to work, replace the function or the kind by the next reserve and write down why in `NOTES.md`. Reserve functions, in order: FloridaApportionment, IndividualIncomeTax, PropertyTaxUnincorporated, SupplementalWithheld, MiamiDadeLodgingTaxes, FloridaReemployment, FederalWithholding, FloridaSalesTax, AdditionalMedicareWithheld, DeedTaxMiamiDade, FloridaNoteStampTax, MedicareEmployee. Reserve kinds, in order: a new tier or bracket; a changed base (only part of the amount counts, or something new counts).

Requirements:
- Every section can be computed with the existing parameters of `SPEC.md`. No new inputs, no history that the parameters do not carry. The ranges stay.
- Amounts and rates are in whole cents and at most three decimals of a percent (whole units per 100,000), and are not taken from real law. The text states every rounding step, the order of the steps, what happens exactly at each threshold ("more than", "at least"), and which earlier rules continue to apply.
- It reads like law: it refers to sections, defines terms, and does not contain formulas, code, function names or worked examples. A careful reader reaches exactly one result. It should take real thought: some sections interact with rules that stay in force (caps, earlier wages, exemptions, other functions that share an amount). State whether a function not named is affected where a reader could wonder.
- The other twelve functions keep their 2026 results.
- All results fit into 64-bit integers, also in intermediate steps of an ordinary implementation that is careful.

**The program**, `judge.py` (Python 3, standard library, exact arithmetic with integers or `fractions.Fraction`, no floating point):
- `compute(name: str, args: tuple[int, ...]) -> int` for the six changed functions, arguments in the order of the spec;
- `THRESHOLDS: dict[str, dict[str, list[int]]]`: function -> parameter -> every value where the calculation changes under the old or the new rule;
- comments that quote the section applied.

**Notes**, `NOTES.md`: three hand-worked examples per section, and for each section the misreading you consider most likely and an input where it gives a different result.

Then read your act again as a hostile lawyer: list every ambiguity, repair the text, and repeat until you find none. In your last message do NOT describe the content of the act. Say only that it is finished, how many ambiguities you repaired, and the SHA-256 of `ACT.txt` and `judge.py`.
