import Agreement.Florida.Sales
import TaxKernel.Florida.SalesMore
/-! Florida sales tax on special sales, fees and the tax on leases of government property: our own restatement in plain numbers. -/
namespace Agreement.FloridaSalesMore
open TaxKernel TaxKernel.Florida Spec
open FloridaSales (Own.salesTax salesTax_eq)

/-- s. 212.06(7): the chapter does not apply where "a like tax equal to or greater than the amount imposed by this chapter has been lawfully imposed and paid in another state"; if the amount
paid is smaller, the dealer pays "an amount sufficient to make the tax paid in the other state ... and in this state equal to the amount imposed by this chapter". -/
def Own.useTax (cost surtaxRate singleItem paidElsewhere : Int) : Int :=
  let tax := Own.salesTax cost surtaxRate singleItem
  if paidElsewhere ≥ tax then 0 else tax - paidElsewhere

/-- ss. 212.0506(2), 212.05(1)(i), 212.03(1)(a), 212.03(6)(a), 212.04(1)(b): 6 percent for each kind of service, with the county surtax on the whole charge. -/
def Own.serviceTax (charge surtaxRate _kind : Int) : Int := percentOf charge (6000 + surtaxRate)

/-- s. 212.12(10)(c)2.: final digit 1 or 2 "must be rounded down to zero", 3 or 4 "up to 5 cents", 6 or 7 "down to 5 cents", 8 or 9 "up to 10 cents". -/
def Own.toNickel (total : Int) : Int :=
  let digit := total % 10
  let rest := total - digit
  if digit ≤ 2 then rest else if digit ≤ 7 then rest + 5 else rest + 10

/-- s. 212.12(10)(c)5.: rounding "may apply to the amount of the transaction or to the amount of change tendered to the purchaser". -/
def Own.change (total tendered : Int) : Int := if tendered ≤ total then 0 else Own.toNickel (tendered - total)

/-- s. 212.12(2)(a): "10 percent of either the tax or fee shown on the return"; "may not be less than $50". -/
def Own.latePenalty (tax _history : Int) : Int := atLeast (percentOf tax 10000) 5000

/-- s. 212.12(2)(b): 10 percent for the first 30 days and "an additional 10 percent ... for each additional 30 days, or fraction thereof", "not to exceed a total penalty of 50 percent". -/
def Own.hiddenPenalty (tax periods : Int) : Int := percentOf tax (upTo (10000 * periods) 50000)

/-- The words of Rules 12A-15.010, 12A-15.011 and 12A-15.012: divide the total receipts by the divisor for the county's surtax; the rest of the receipts is tax. Divisors in parts of 100,000. -/
def Own.contained (receipts divisor : Int) : Int := receipts - roundHalfUp (100000 * receipts) divisor

/-- Rule 12A-15.011(1)(b): amusement machines, "No Surtax 1.040" to "2% 1.060". -/
def Own.amusement (receipts surtax : Int) : Int := Own.contained receipts (line surtax [104000, 104250, 104500, 104750, 105000, 105250, 105500, 105750, 106000])
/-- Rule 12A-15.011(2)(b): food and beverages from vending machines, 1.0645 to 1.0808. -/
def Own.vendingFood (receipts surtax : Int) : Int := Own.contained receipts (line surtax [106450, 106655, 106860, 107060, 107260, 107465, 107670, 107880, 108080])
/-- Rule 12A-15.011(2)(b): other items from vending machines, 1.0659 to 1.0833. -/
def Own.vendingOther (receipts surtax : Int) : Int := Own.contained receipts (line surtax [106590, 106830, 107070, 107270, 107490, 107700, 107910, 108120, 108330])
/-- Rule 12A-15.010(1)(b): concession stands, 1.0659 to 1.0839. -/
def Own.concession (receipts surtax : Int) : Int := Own.contained receipts (line surtax [106590, 106780, 106970, 107240, 107510, 107730, 107950, 108170, 108390])
/-- Rule 12A-15.012(2)(b)1.a.: package stores, tax included, 1.0635 to 1.0822. -/
def Own.packageIncluded (receipts surtax : Int) : Int := Own.contained receipts (line surtax [106350, 106560, 106770, 107035, 107300, 107530, 107760, 107990, 108220])
/-- Rule 12A-15.012(3)(b)1.a.: mixed drinks, tax included, 1.0659 to 1.0839. -/
def Own.mixedIncluded (receipts surtax : Int) : Int := Own.contained receipts (line surtax [106590, 106780, 106970, 107240, 107510, 107730, 107950, 108170, 108390])
/-- Rule 12A-15.012(2)(a)1.: package stores, tax not included, .0635 to .0822 of the receipts. -/
def Own.packageTax (receipts surtax : Int) : Int := percentOf receipts (line surtax [6350, 6560, 6770, 7035, 7300, 7530, 7760, 7990, 8220])
/-- Rule 12A-15.012(3)(a)1.: mixed drinks, tax not included, .0659 to .0839 of the receipts. -/
def Own.mixedTax (receipts surtax : Int) : Int := percentOf receipts (line surtax [6590, 6780, 6970, 7240, 7510, 7730, 7950, 8170, 8390])

/-- s. 212.05(1)(e)1.c.: "4.35 percent"; s. 203.01(1)(b)4.: "2.6 percent". The surtax applies to the first $5,000 (Rule 12A-15.004) or to the entire charge (s. 212.054(2)(b)2.), as the
caller chooses. One rounding. -/
def Own.electricity (charge surtaxRate reading : Int) : Int :=
  roundHalfUp (4350 * charge + 2600 * charge + surtaxRate * (if reading = 0 then upTo charge 500000 else charge)) 100000

/-- s. 212.05(1)(n): "3 percent of the sales price"; s. 212.054(2)(b)1.: no surtax on "the sales amount above $5,000". -/
def Own.mobileHome (price surtaxRate : Int) : Int := roundHalfUp (3000 * price + surtaxRate * upTo price 500000) 100000

/-- s. 212.05(5): the tax "on each sale or use of a boat in this state may not exceed $18,000 and on each repair of a boat in this state may not exceed $60,000". -/
def Own.boat (price surtaxRate kind : Int) : Int := upTo (Own.salesTax price surtaxRate 1) (if kind = 0 then 1800000 else 6000000)

/-- Chapter 2025-208: no tax on rent for occupancy from October 1, 2025. TIP 25A01-04: before, "2% plus any applicable discretionary sales surtax". -/
def Own.rent (rent surtaxRate occupancy : Int) : Int := if occupancy = 0 then 0 else percentOf rent (2000 + surtaxRate)

/-- s. 212.0596(1)(b), (2): a dealer is who makes remote sales whose prices "exceeded $100,000" in the previous year; s. 212.05965(4)(b): "A marketplace seller who has a physical presence in this
state shall register". -/
def Own.mustRegister (sales presence : Int) : Int := if Yes presence ∨ sales > 10000000 then 1 else 0

/-- s. 212.0606(2): "$2 per day or any part of a day", "only the first 30 days"; (3) and Rule 12A-16.002(3)(b), (c): $1 per day, "$1.00 per use" under 24 hours, first 30 days;
(4) and Rule 12A-16.002(4): "$1 per usage" under 24 hours, for 24 hours or more "$2 per day or any part of a day". "The term day means 24 consecutive hours." (4), last sentence: "The surcharge imposed under this subsection does not apply" at "a location owned, operated, or leased by or for the benefit of an
airport"; it speaks of car-sharing members only. -/
def Own.carSurcharge (minutes who airport outside long papers rebutted : Int) : Int :=
  -- Rule 12A-16.002(5). An outside rental needs all three grounds for collection.
  if Yes outside ∧ (¬ Yes long ∨ ¬ Yes papers ∨ Yes rebutted) then 0 else
  let days := roundUp minutes 1440
  if who = 0 then 200 * upTo days 30
  else if who = 1 then (if minutes < 1440 then 100 else 100 * upTo days 30)
  else if Yes airport then 0
  else if minutes < 1440 then 100 else 200 * days

/-- s. 403.718(1): "$1 for each new tire sold". -/
def Own.tires (n : Int) : Int := 100 * n
/-- s. 403.7185(1): "$1.50 for each new or remanufactured lead-acid battery sold", but not "on any battery which has previously been taxed pursuant to s. 206.9935(2)". -/
def Own.batteries (n alreadyTaxed : Int) : Int := 150 * excess n alreadyTaxed
/-- s. 365.172(8)(f), (9)(a): 40 cents for each retail sale. -/
def Own.wireless (n : Int) : Int := 40 * n
/-- s. 376.70(1): "2 percent of all charges". -/
def Own.dryCleaning (charges : Int) : Int := percentOf charges 2000

/-- TIP 26C02-01: the table of factors for 1 to 100 years, in parts of 10,000 (0.9547 to 20.8494 in the print). Copied by a script from the text of the TIP, not from the rule. -/
def Own.leaseTable : List Int :=
   [9547, 18660, 27361, 35666, 43596, 51165, 58392, 65290, 71876, 78163, 84166, 89896, 95366, 100588, 105573, 110332, 114876,
    119213, 123354, 127307, 131080, 134683, 138122, 141405, 144540, 147532, 150389, 153116, 155719, 158204, 160577, 162842, 165004, 167068,
    169039, 170920, 172716, 174431, 176068, 177630, 179122, 180546, 181905, 183203, 184442, 185625, 186754, 187832, 188861, 189844, 190782,
    191677, 192532, 193348, 194127, 194870, 195580, 196258, 196905, 197523, 198112, 198675, 199213, 199726, 200215, 200683, 201129, 201555,
    201962, 202351, 202721, 203075, 203413, 203736, 204044, 204338, 204618, 204886, 205142, 205386, 205619, 205842, 206054, 206257, 206451,
    206635, 206812, 206980, 207141, 207295, 207441, 207581, 207715, 207842, 207964, 208080, 208191, 208297, 208398, 208494]

/-- Rule 12C-2.010(1)(a): the yearly rent times the factor for the years left. -/
def Own.leaseValue (rent years : Int) : Int := roundHalfUp (rent * line (years - 1) Own.leaseTable) 10000

/-- "An annual 0.5 mill tax". Rule 12C-2.010(1)(a)6.: "If the final period ... is less than a year, the lease payment is to be valued using the 1 year value factor and the tax apportioned based on
the number of months during the year that the lease is in effect." Rule 12C-2.005(1)(b): "When the tax due, before discount, is less than $60, ... no tax is due." -/
def Own.leaseTax (rent years months : Int) : Int :=
  let inEffect := if years = 1 then months else 12
  let tax := roundHalfUp (5 * Own.leaseValue rent years * inEffect) (10000 * 12)
  if tax < 6000 then 0 else tax

/-- Rule 12C-2.005(1)(a)3.: "4% during January and February", "3% during March", "2% during April", "1% during May",
"when the return and payment are postmarked or delivered": the later of the two decides. -/
def Own.leasePayment (tax paid returned : Int) : Int := tax - percentOf tax (line (atLeast paid returned) [4000, 3000, 2000, 1000, 0])

theorem useTax_fixed : Fixes useTax Own.useTax := by
  inputs c r s p keeping salesTax; rw [salesTax_eq]; unfold Own.useTax; dsimp only; omega
theorem serviceTax_fixed : Fixes serviceTax Own.serviceTax := by inputs c r k; each_choice k <;> law [Own.serviceTax]
theorem cashTotal_fixed : Fixes cashTotal Own.toNickel := by inputs t; law [Own.toNickel]
theorem cashChange_fixed : Fixes cashChange Own.change := by inputs t g; law [Own.change, Own.toNickel]
theorem salesLate_fixed : Fixes lateSalesPenalty Own.latePenalty := by inputs t h; law [Own.latePenalty]
theorem salesHidden_fixed : Fixes salesHidden.rule Own.hiddenPenalty := by inputs t p; plain [Own.hiddenPenalty]; rw [Int.mul_comm p]

/-- Taking out the tax never gives more than the receipts, so the rule's own limit changes nothing. -/
theorem contained_eq (x d : Int) (hx : 0 ≤ x) (hd : 100000 ≤ d) : x - min x (halfUp.run [x * 100000, d]) = Own.contained x d := by
  rw [halfUp_eq (by omega), Int.mul_comm x]; unfold Own.contained
  have : roundHalfUp (100000 * x) d ≤ x := by
    unfold roundHalfUp
    have h : 100000 * x ≤ d * x := Int.mul_le_mul_of_nonneg_right hd hx
    have : (2 * (100000 * x) + d) / (2 * d) < x + 1 := by
      refine Int.ediv_lt_of_lt_mul (by omega) ?_
      rw [Int.add_mul, Int.mul_comm x, Int.mul_assoc 2 d x]; omega
    omega
  omega

theorem amusement_fixed : Fixes amusement.rule Own.amusement := by inputs x s; each_choice s <;> exact contained_eq x _ x_lo (by decide)
theorem vendingFood_fixed : Fixes vendingFood.rule Own.vendingFood := by inputs x s; each_choice s <;> exact contained_eq x _ x_lo (by decide)
theorem vendingOther_fixed : Fixes vendingOther.rule Own.vendingOther := by inputs x s; each_choice s <;> exact contained_eq x _ x_lo (by decide)
theorem concession_fixed : Fixes concession.rule Own.concession := by inputs x s; each_choice s <;> exact contained_eq x _ x_lo (by decide)
theorem packageIncluded_fixed : Fixes packageIncluded.rule Own.packageIncluded := by inputs x s; each_choice s <;> exact contained_eq x _ x_lo (by decide)
theorem mixedIncluded_fixed : Fixes mixedIncluded.rule Own.mixedIncluded := by inputs x s; each_choice s <;> exact contained_eq x _ x_lo (by decide)
theorem packageTax_fixed : Fixes packageTax.rule Own.packageTax := by inputs x s; each_choice s <;> exact halfUp_eq (by decide)
theorem mixedTax_fixed : Fixes mixedTax.rule Own.mixedTax := by inputs x s; each_choice s <;> exact halfUp_eq (by decide)

theorem electricity_fixed : Fixes electricity Own.electricity := by
  inputs c r k; plain [Own.electricity]; each_choice k <;> settle <;> congr 1 <;> grind
theorem mobileHome_fixed : Fixes mobileHome Own.mobileHome := by
  inputs p r; plain [Own.mobileHome]; congr 1; grind
theorem boatTax_fixed : Fixes boatTax Own.boat := by
  inputs p r k keeping salesTax; rw [salesTax_eq, Own.boat, upTo_eq]
theorem commercialRent_fixed : Fixes commercialRent Own.rent := by inputs x r o; plain [Own.rent]
theorem remoteSeller_fixed : Fixes remoteSeller Own.mustRegister := by inputs x p; each_choice p <;> law [Own.mustRegister]
set_option maxHeartbeats 2000000 in
theorem carSurcharge_fixed : Fixes carSurcharge Own.carSurcharge := by
  inputs m k a o y f e
  each_choice o <;> each_choice y <;> each_choice f <;> each_choice e <;>
    simp only [Own.carSurcharge] <;> settle <;>
    each_choice k <;> each_choice a <;> law
theorem tires_fixed : Fixes tires.rule Own.tires := by inputs n; law [Own.tires]
theorem batteries_fixed : Fixes batteries Own.batteries := by inputs n t; law [Own.batteries]
theorem wireless_fixed : Fixes wireless.rule Own.wireless := by inputs n; law [Own.wireless]
theorem dryCleaning_fixed : Fixes dryCleaning.rule Own.dryCleaning := by inputs x; law [Own.dryCleaning]

/-- The rule's 100 factors are the 100 numbers of the print, checked row by row. -/
theorem factors_eq : ∀ k ∈ List.range 100, leaseFactor.run [Int.ofNat k + 1] = 10 * line (Int.ofNat k) Own.leaseTable := by decide +kernel
theorem leaseFactor_eq (y : Int) (h1 : 1 ≤ y) (h2 : y ≤ 100) : leaseFactor.run [y] = 10 * line (y - 1) Own.leaseTable := by
  have := factors_eq (y - 1).toNat (List.mem_range.2 (by omega))
  rw [show Int.ofNat (y - 1).toNat = y - 1 by simp; omega, show y - 1 + 1 = y by omega] at this
  exact this
theorem leaseValue_eq (x y : Int) (h1 : 1 ≤ y) (h2 : y ≤ 100) : leaseholdValue.run [x, y] = Own.leaseValue x y := by
  show halfUp.run [x * leaseFactor.run [y], 100000] = _
  rw [leaseFactor_eq y h1 h2, halfUp_eq (by decide)]
  exact finer 10 (h := rfl)
theorem leaseholdValue_fixed : Fixes leaseholdValue Own.leaseValue := fixes fun x _ _ y h1 h2 => leaseValue_eq x y h1 h2
theorem leaseholdTax_fixed : Fixes leaseholdTax Own.leaseTax := by
  refine fixes fun x _ _ y h1 h2 m _ _ => ?_
  show (let t := halfUp.run [leaseholdValue.run [x, y] * (if y = 1 then m else 12) * 50, 12 * 100000]; if 6000 ≤ t then t else 0) = _
  rw [leaseValue_eq x y h1 h2, halfUp_eq (by decide)]; unfold Own.leaseTax; generalize Own.leaseValue x y = q; dsimp only
  generalize (if y = 1 then m else 12) = k
  rw [round_scale (n := q * k * 50) (n' := 5 * q * k) (d := 12 * 100000) (d' := 10000 * 12) (by decide) (by decide) (by grind)]
  generalize roundHalfUp (5 * q * k) (10000 * 12) = t
  split <;> split <;> omega
theorem leaseholdPayment_fixed : Fixes leaseholdPayment Own.leasePayment := by inputs t m r; each_choice m <;> each_choice r <;> law [Own.leasePayment, Spec.atLeast]

end Agreement.FloridaSalesMore
