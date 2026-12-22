# SARA v2 (StAtutory Reasoning Assessment)

**What it is.** A research dataset on tax statutes by Nils Holzenberger, Andrew Blair-Stanek and Benjamin Van Durme (Johns Hopkins University),
https://nlp.jhu.edu/law/sara_v2/ . Licence: MIT, copyright 2021 Nils Holzenberger (the `LICENSE` file in the archive). The archive holds 376 cases:
276 yes-or-no and 100 that ask for an amount of tax.

**This is not current law.** The statutes are simplified. Income tax uses the 1993 rate brackets of section 1 (15%, 28%, 31%, 36%, 39.6%) without
inflation adjustment, and there are no credits and no FICA. An engine can only be tested here if its rules take the parameters as inputs.

**Taken here: 131 cases.**

- 30 on section 1: tax on a given taxable income. The full rate schedule is in `inputs`. Each answer was recomputed from the rate text shipped with SARA.
- 1 on section 3301 (FUTA): 6% of $453,009 of taxable wages. It is the only correct dollar answer about employer tax alone. The section 3306 cases are
  yes-or-no questions about who is an employer and what counts as wages, and were left out.
- 100 "tax cases". The facts are English sentences in `inputs.facts_in_english`; nobody has decoded them into numbers. `may_include_futa` is a word
  search, not a judgement: 44 cases mention employing or paying someone, and the answer then can include FUTA on top of income tax.

Section 63 cases (standard deduction) were read but not taken, because their answers are deductions stated in, or one step from, the question.

**Known fault.** The question of `tax_case_71` prints the wrong year ("in 356472"). The year is taken from the case's Prolog query instead (2017).

**Regenerate.** `python3 bench/external/sara/generate.py` (downloads 0.9 MB to `cache/sara`).
