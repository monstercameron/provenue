#!/usr/bin/env python3
"""Draw what the invented act changes, before anybody writes it, and the order and pairing of the runs.

The seed is the SHA-256 of packet.sha256, so nobody picked it. Output: draw.json."""
import hashlib, json, pathlib, random

HERE = pathlib.Path(__file__).parent
FUNCTIONS = """FederalWithholding SocialSecurityEmployee MedicareEmployee AdditionalMedicareWithheld SupplementalWithheld FUTAEmployer SelfEmploymentTax CorporateIncomeTax
IndividualIncomeTax ACAPaymentA FloridaSalesTax FloridaCorporateTax FloridaApportionment FloridaReemployment FloridaNoteStampTax DeedTaxMiamiDade MiamiDadeLodgingTaxes
PropertyTaxUnincorporated""".split()
KINDS = ["a new tier or bracket", "an exemption, deduction or threshold that phases out", "a cap after which a second, different rate applies", "steps in a different order", "a different rounding rule",
         "a changed base (only part of the amount counts, or something new counts)", "a minimum or maximum amount of tax", "a special rate inside a window of amounts"]
seed = hashlib.sha256((HERE / "packet.sha256").read_bytes()).hexdigest()
r = random.Random(seed)
functions, kinds = r.sample(FUNCTIONS, len(FUNCTIONS)), r.sample(KINDS, len(KINDS))
# Nine matched pairs. The task and the model strength are fixed by the design; the version used by S and the order inside a pair are drawn.
pairs = [("real", "strong")] * 2 + [("real", "weak")] * 3 + [("act", "strong")] + [("act", "weak")] * 3


def balanced(schedule):
    """Every task/model group of two or more pairs uses both versions and both orders, as evenly as its size allows (review 002, point 21c)."""
    for g in {(x["task"], x["model"]) for x in schedule}:
        rows = [x for x in schedule if (x["task"], x["model"]) == g]
        if len(rows) > 1 and any(abs(2 * sum(x[k] == v for x in rows) - len(rows)) > 1 for k, v in (("version", "a"), ("first", "P"))):
            return False
    return True


# The first draw was unbalanced (every strong S run on version A; order and task confounded) and is kept in draw-1.json. The first balanced draw after it is used.
tries = 0
while True:
    versions = r.sample(["a"] * 5 + ["b"] * 4, 9)
    schedule = [{"pair": i + 1, "task": t, "model": m, "version": v, "first": r.choice(["P", "S"])} for i, ((t, m), v) in enumerate(zip(pairs, versions))]
    r.shuffle(schedule)
    tries += 1
    if balanced(schedule):
        break
out = {"seed": seed, "act_sections": [{"function": f, "kind": k} for f, k in zip(functions[:6], kinds)], "act_reserve_functions": functions[6:], "act_reserve_kinds": kinds[6:], "draws": tries, "schedule": schedule}
(HERE / "draw.json").write_text(json.dumps(out, indent=1) + "\n")
print(json.dumps(out, indent=1))
