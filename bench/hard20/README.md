# Twenty hard rules, written a second time by somebody else

A theorem compares our code with *our* reading of the law. It cannot notice a wrong reading. So an agent of another provider (Codex, `gpt-6.3-astra`) wrote the twenty hardest rules again, in Python with exact fractions, from the archived law. It saw the names, inputs and citations
([`TASK.json`](TASK.json)) but not our rules, theorems, research notes or results. It worked for 7 minutes and wrote down its assumptions and 60 hand-worked examples ([`NOTES.md`](NOTES.md)).

The twenty rules were picked by a script and not by us ([`choose.py`](choose.py)): the longest formulas per government, at most one from each family.

## Result

100,000 points per rule, half of the arguments next to a number that occurs in the independent program (`python3 bench/hard20/compare.py 100000`; [`compare.json`](compare.json)):

| | Rules |
|---|---:|
| same result at every point | 15 |
| differ by a rounding convention that the law does not settle, one cent | 2 |
| the independent program missed a sentence of the law | 1 |
| our description of an input was ambiguous (**a defect of ours, fixed**) | 1 |
| our task text was ambiguous | 1 |
| wrong calculation in the kernel | 0 |

For every rule that differs, one changed reading removes **all** differences:

| Rule | Largest gap | Explanation |
|---|---:|---|
| `BaseErosionTax` | 1 cent | We round 80% of the protected credits to the cent before using it. Section 59A does not say. |
| `BalHarbourResortTaxLatePenalty` | 1 cent | We round each of two 10% penalties. The village's papers do not say. |
| `WineProducerCredit` | 5 cents | The quantity is first rounded to a tenth of a gallon, 26 U.S.C. 5041(d). The independent program does not do that. |
| `IndividualAlternativeMinimumTax` | $19,628 | Married persons filing separately must add an amount to their income, section 55(d)(3). Our rule adds it. We called the input "Alternative minimum taxable income (Form 6251)", and line 4 of that form *already contains* the addition. Someone who copied line 4 would have been charged too much. The rule is right for the input it means. The label did not say which one it means, and **no theorem could notice that**. |
| `PropertyTaxCounty2025` | large | The rule covers the county's levies, the independent program all levies but the schools'. With the same levies the gap is at most 4 cents, because each levy is rounded by itself. |

**Inputs left out.** The first comparison showed more differences, on inputs that cannot occur or that a rule excludes ([`compare-first.txt`](compare-first.txt)): Florida sales larger than total sales, an installment plan for a tax of $100 or less, a return "more than 60 days late" by zero months, whole-dollar withholding with extra cents.
`compare.py` lists each condition. We chose them after seeing the differences, so read them with that in mind. How many points each removes is in the output.

## What this shows, and what it does not

- For these twenty rules, the reading of the law does not rest on one reader any more. For the other rules it mostly still does ([`research/EVIDENCE.md`](../../research/EVIDENCE.md)).
- Both readers are AI models with the same archived documents. They can share a mistake, and they share any mistake in the choice of documents.
- The one real defect was in a label. The proofs guard the arithmetic behind it and say nothing about what a person types in.
