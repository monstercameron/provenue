/-! The rule as it was on 2026-12-22 before the correction, and as it is now. -/
def nearCent (n d : Int) : Int := (n + d / 2) / d
def oldRule (p w : Int) : Int :=
  let net := nearCent (p * 184700) 200000
  if 40000 ≤ net then nearCent (min net (max 0 (18450000 - w)) * 12400 + net * 2900) 100000 else 0
def newRule (p w : Int) : Int :=
  let scaled := p * 184700
  if 40000 * 200000 ≤ scaled then nearCent (min scaled (max 0 (18450000 - w) * 200000) * 12400 + scaled * 2900) (200000 * 100000) else 0
def firstDiff (f g : Int → Int → Int) : Option (Nat × Int × Int) :=
  ((List.range 20000).map (· + 35000)).findSome? fun (p : Nat) => if f (p : Int) 0 = g (p : Int) 0 then none else some (p, f p 0, g p 0)
def edge (f : Int → Int → Int) : Option Nat := ((List.range 20000).map (· + 35000)).find? fun p => f p 0 > 0
#eval ("first taxed profit", edge selfEmploymentTax)
#eval ("old rule, first difference", firstDiff oldRule selfEmploymentTax)
#eval ("new rule, first difference", firstDiff newRule selfEmploymentTax)
#eval ("largest gap of new rule", ((List.range 20000).map fun (p : Nat) => (newRule (p*977+p : Int) 0 - selfEmploymentTax (p*977+p : Int) 0).natAbs).foldl max 0)
#eval ("edge fixed as in the new rule", decide (edge newRule = edge selfEmploymentTax))
