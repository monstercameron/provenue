# Review 001: the project owner's critique of the evidence

Received December 22, 2026, about 11:15. Based on reading the repository; nothing was built or run. Shortened here, in the order of importance given.

| # | Point | Answer |
|---|---|---|
| 1 | The central question comes out against proofs so far: ordinary code was as accurate, and the kernel needed two corrections | **Accepted.** It now leads the README. The law-change experiment (`bench/update2027/`) is designed to decide the question and is reviewed before it runs |
| 2 | The specification is the weak point, and the same kind of model wrote everything. No professional has reviewed it | **Accepted.** An agent of another provider will write independent specifications of 20 hard rules and the judges of the experiment. A pack for a professional review of a random sample is prepared; the review itself needs a person and has not happened |
| 3 | Some theorems are close to tautologies: "amount × rate, rounded" proved about "amount × rate, rounded". Worked amounts are single examples | **Accepted.** For the simple shapes the theorem adds overflow safety, the exact rounding and little else. The kind of evidence behind each rule will be counted and printed per rule, so that the headline number cannot hide it |
| 4 | The 1.3% against 6.6 to 7.9% compares developed proofs with quick tests | **Accepted.** A strong baseline is being built: same code, much stronger tests |
| 4b | The 1.3% also counts broken proofs as catches when no observed answer changed | **Rejected, with evidence.** `bench/mutation/table.py` counts a fault as real only if a probe input gives another answer. The 62 broken proofs without a changed answer are listed apart as false alarms and are in neither the numerator nor the denominator. (For the conventional versions a failing test counts as a changed answer, which favours them.) The wording in the results was easy to misread and is made plainer |
| 5 | The riskiest code, `tax/` and the portal, is unproved, and the later bugs were there | **Accepted.** Period, rounding and place selection move into proved rules next |
| 6 | Too broad for a research claim; 20 hard rules with independent specifications would convince more | **Accepted for the claim, not for the code.** The breadth stays, because it shows cost and coverage, but no claim rests on the number of rules. The evidence study uses 20 hard rules |
