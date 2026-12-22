# Order: repair H, the gaps of the Florida ledger

**Input.** `research/ledger/fl-*.json` (160 gaps), `research/reviews/011-florida-ledger.md` with the lead's answers. Start only when the second order of repair F is on main; it works in the same files.

**First rule: no repair may turn a wrong tax into a wrong $0.** An exemption has conditions of its own: who pays, proof, dates, parts that are left out. So:

1. **Exemptions that remove the tax.** One table in Lean for the sales, use and boat rules. Each row: a stable identifier, kind of buyer, kind of goods, use, plain words, the facts that the exemption needs, the first and last day, and *all* passages
   (exemption, proof, exception to the exception). A rule that meets a row does not compute $0. It refuses, names the exemption and says what it needs. The questions start with what stands on the invoice (who buys, what, what for)
   and show only the rows that are left. "None of these" is an answer; "I do not know" is an answer and gives no amount. The same answer serves the sales, the use and the county rule.
2. **Laws that change the amount** (maximum for boats, mileage share, trade-in, part of a price that is taxed, note or deed with less tax, prior tax as a credit): an input and the formula, or a rule of its own. No row in the table.
3. **Laws that change the place** (florist, delivery, registration): a question about the place.
4. **Refunds after the purchase:** no change of the tax; the page of the rule says that a refund exists.
5. **Results that are too low** come first: boat not removed in time, land exchange, registered corporate notes, underpriced used cars, renewal without proof, sale of an interest in a company that holds Miami-Dade land (Form DR-228, $6,161.70).
6. **The question "our ledger lists it as a general-rate sale"** goes away wherever it stands. It asks what the owner wrote down, not what was sold.
7. **Entries.** Complete the nine cases of part 1 of the review, add the five misses of part 2 and the absent passages, set `"repaired"` on each entry that you close, with the name of the condition or input.

**Proof.** Every row and every changed formula has a theorem with a positive case and one neighbour that differs in one fact and is taxed (date, share, proof). The theorem that fixes the answer is updated. `make verify` passes.

**Not measured by you.** After the repair somebody else draws 30 gaps and 30 neighbours and tries them through the API as an ordinary owner would.
