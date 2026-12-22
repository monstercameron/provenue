# Lexifina "US tax coverage check", Florida cases

**What it is.** 43 of the 3,162 worked cases published at https://github.com/lexifina/tax-calculator-benchmarks (folder `us-coverage`), frozen
4 December 2026: sales tax and surtax, documentary stamps, property tax and a few excises. Licence CC0 1.0.

**How independent.** Independent of this project, but weaker than the other sources. The authors say each figure was "worked by hand from the
statute" and used to accept a change to their own Lean model. All 43 agree with that model, so they are its acceptance tests, not outside evidence
for it. No official document confirms the figures. A disagreement here is a reason to read the statute, nothing more.

**Read before use.** Input names are the authors' and are not explained in their schema (`rateBp` and `millageBp` are hundredths of a percent). Three cases
are for 2025. Some cases add several taxes together. The tolerance is the authors' own rule: $1 or 0.5%, whichever is larger.

**Regenerate.** `bench/external/cache/tc/bin/python bench/external/lexifina-us-coverage/generate.py` (needs `pyarrow` in that environment)
