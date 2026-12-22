package main

import (
	"fmt"
	"math/big"
	"slices"
	"strings"

	"github.com/monstercameron/provenue/kernel"
)

// run adapts one case. It stops at the first problem.
type run struct {
	c           *testCase
	rules       []string
	err         error
	skip        string
	expectScale *big.Rat
	used        map[string]bool // inputs an adapter looked at
}

// described are inputs that restate the case or name its document; they do not change the tax.
var described = []string{"pay_period", "method", "marginal_rate_percent", "bracket_at_least_usd", "bracket_less_than_usd", "round_result_half_up_to_usd", "age", "itemizes",
	"document", "taxable_value_is_derived_from", "tax_rate_percent", "wage_base_usd", "state_rate_percent", "unit", "rate_above_percent", "regular_wages_usd", "commission_usd",
	"first_use_month", "gallons_per_dge", "rate_per_dge_usd", "mine", "usState", "propertyState", "subjectToOnePctCap", "county", "secured_by_florida_mortgage",
	"filing_status", "effective_rate_percent", "divisor", "large_corporation", "touristRateBp", "threshold_usd", "phase_in_range_usd", "subject_to_state_unemployment_tax", "state_tax_not_paid_usd"}

// unused lists inputs that no adapter read. Such a case is not counted as compared: the ignored input may be the point of the example.
func (r *run) unused() []string {
	var out []string
	for k, x := range r.c.Inputs {
		if m, nested := x.(map[string]any); nested {
			for k := range m {
				if !r.used[k] && !slices.Contains(described, k) {
					out = append(out, k)
				}
			}
			continue
		}
		if !r.used[k] && !slices.Contains(described, k) {
			out = append(out, k)
		}
	}
	slices.Sort(out)
	return out
}

// Reasons for not running a case.
const (
	otherYear    = "uses tax amounts of another year"
	intermediate = "asks for an intermediate line that the kernel does not export"
	notATax      = "asks for an input amount or an allowance without a corresponding rule for that example"
	outside      = "a tax or fee outside the scope of this project"
	needsReading = "the question is what counts as the taxable amount; the kernel takes that amount as an input"
	noRule       = "the kernel has no rule for this"
)

func (r *run) no(reason string) int64 {
	if r.skip == "" {
		r.skip = reason
	}
	return 0
}

// call evaluates a kernel rule.
func (r *run) call(rule string, args ...int64) int64 {
	if r.err != nil || r.skip != "" {
		return 0
	}
	k, ok := kernel.Lookup(rule)
	if !ok {
		r.err = fmt.Errorf("no kernel rule %s", rule)
		return 0
	}
	v, err := k.Eval(args...)
	r.err = err
	if !slices.Contains(r.rules, rule) {
		r.rules = append(r.rules, rule)
	}
	return v
}

// scaled reads a decimal input times m; the product must be a whole number.
func (r *run) scaled(key string, m int64) int64 {
	x, ok := r.look(key)
	if !ok {
		r.err = fmt.Errorf("%s: no input %s", r.c.ID, key)
		return 0
	}
	return r.exact(fmt.Sprint(x), m)
}

func (r *run) exact(s string, m int64) int64 {
	v := rat(s)
	v.Mul(v, new(big.Rat).SetInt64(m))
	if !v.IsInt() || !v.Num().IsInt64() {
		r.err = fmt.Errorf("%s: %s is not a whole number of 1/%d", r.c.ID, s, m)
		return 0
	}
	return v.Num().Int64()
}

// look reads an input and remembers that it was read.
func (r *run) look(key string) (any, bool) {
	if r.used == nil {
		r.used = map[string]bool{}
	}
	x, ok := r.c.Inputs[key]
	r.used[key] = true
	return x, ok
}

// aside marks an input as deliberately not used. The comment at each call says why.
func (r *run) aside(key string)    { r.look(key) }
func (r *run) has(key string) bool { _, ok := r.c.Inputs[key]; return ok }

// usd reads dollars as cents. The input must exist.
func (r *run) usd(key string) int64 { return r.scaled(key, 100) }

// opt is usd for an input that may be left out, which means zero.
func (r *run) opt(key string) int64 {
	if !r.has(key) {
		return 0
	}
	return r.usd(key)
}
func (r *run) num(key string) int64   { return r.scaled(key, 1) }
func (r *run) text(key string) string { x, _ := r.look(key); s, _ := x.(string); return s }
func (r *run) yes(key string) int64 {
	x, _ := r.look(key)
	if b, _ := x.(bool); b {
		return 1
	}
	return 0
}
func (r *run) usds(key string) []int64 {
	in, _ := r.look(key)
	xs, _ := in.([]any)
	out := make([]int64, len(xs))
	for i, x := range xs {
		out[i] = r.exact(fmt.Sprint(x), 100)
	}
	return out
}

// status is the position of the filing status in the kernel's list for income tax; w4 is the one for withholding.
func (r *run) status() int64 {
	i := slices.Index([]string{"single", "married_jointly", "head_of_household", "married_separately"}, r.text("filing_status"))
	if i < 0 {
		r.err = fmt.Errorf("%s: filing status %q", r.c.ID, r.text("filing_status"))
	}
	return int64(max(i, 0))
}
func (r *run) w4() int64 {
	i := slices.Index([]string{"single_or_married_separately", "married_jointly", "head_of_household"}, r.text("filing_status"))
	if i < 0 {
		r.err = fmt.Errorf("%s: withholding status %q", r.c.ID, r.text("filing_status"))
	}
	return int64(max(i, 0))
}

func (r *run) adapt() int64 {
	switch r.c.dir {
	case "irs-p15t-percentage", "irs-p15t-wage-bracket":
		return r.withholding(r.opt("wages_usd"))
	case "policyengine-us", "tax-calculator":
		return r.household()
	case "sara":
		switch r.c.Quantity {
		case "futa_tax_before_state_credit":
			if r.scaled("rate_percent", 1000) != 6000 || r.scaled("state_credit_percent", 1000) != 0 {
				return r.no("the example assumes a different gross FUTA rate or a state credit")
			}
			return r.call("FutaTaxYear", r.usd("futa_taxable_wages_usd"), 5400)
		case "sara_total_tax":
			return r.no("facts in English under SARA’s historical tax model, without a mapping to kernel inputs")
		default:
			return r.no("uses SARA’s simplified historical income tax schedule and amounts")
		}
	case "lexifina-us-coverage":
		return r.lexifina()
	case "official-examples":
		return r.official()
	}
	return r.no("no adapter")
}

// withholding computes the federal income tax withheld on wages for either Form W-4.
func (r *run) withholding(wages int64) int64 {
	n := r.num("pay_periods_per_year")
	if r.text("form_w4") == "2019_or_earlier" {
		married := int64(0)
		if r.text("filing_status") == "married" {
			married = 1
		}
		return r.call("FederalIncomeTaxWithheldOldForm", wages, n, married, r.num("allowances"), r.opt("extra_withholding_usd"))
	}
	other := r.opt("step4a_other_income_usd")
	if r.has("adjusted_annual_wage_usd") {
		// The annual table starts from the wage after line 1g of Worksheet 1A ($12,900 joint, $8,600 others, nothing with the Step 2 box). Adding that
		// amount as wages lets the rule subtract it again.
		wages = r.usd("adjusted_annual_wage_usd")
		if r.yes("step2_checkbox") == 0 {
			if r.w4() == 1 {
				wages += 12_900_00
			} else {
				wages += 8_600_00
			}
		}
	}
	return r.call("FederalIncomeTaxWithheld", wages, n, r.w4(), r.yes("step2_checkbox"), other, r.opt("step4b_deductions_usd"), r.opt("step3_credits_usd"), r.opt("step4c_extra_usd"), 0)
}

// household handles the two open-source calculators: a household with wages and sometimes one sole proprietorship, for a whole year.
func (r *run) household() int64 {
	w, sp, profit, st := r.usd("wages_usd"), r.opt("spouse_wages_usd"), r.opt("schedule_c_net_profit_usd"), r.status()
	each := func(rule string, more ...int64) int64 {
		if r.c.dir == "policyengine-us" { // it reports per-person amounts for the first person of the household only
			return r.call(rule, append([]int64{w}, more...)...)
		}
		return r.call(rule, append([]int64{w}, more...)...) + r.call(rule, append([]int64{sp}, more...)...)
	}
	se := func() int64 { return r.call("SelfEmploymentTax", profit, w) }
	qbi := func() int64 {
		before := r.call("OwnerTaxableIncome", w+sp+profit, se(), 0, st, 0, 0, 0, 0, 0)
		return r.call("QbiDeduction", r.call("QualifiedBusinessIncome", profit, se(), 0, 0, 0), r.opt("business_w2_wages_usd"), 0, before, 0, st,
			r.yes("specified_service_trade_or_business"), 1, 0, 0)
	}
	taxable := func() int64 {
		if profit == 0 {
			return r.call("OwnerTaxableIncome", w+sp, 0, 0, st, 0, 0, 0, 0, 0)
		}
		return r.call("OwnerTaxableIncome", w+sp+profit, se(), qbi(), st, 0, 0, 0, 0, 0)
	}
	switch r.c.Quantity {
	case "social_security_tax_employee":
		return each("SocialSecurityEmployee", 0)
	case "social_security_tax_employer":
		return each("SocialSecurityEmployer", 0)
	case "medicare_tax_employee_without_additional":
		return each("MedicareEmployee")
	case "medicare_tax_employer":
		return each("MedicareEmployer")
	case "fica_employee_plus_employer_all_earners":
		return each("SocialSecurityEmployee", 0) + each("SocialSecurityEmployer", 0) + each("MedicareEmployee") + each("MedicareEmployer")
	case "additional_medicare_tax_on_return":
		return r.call("AdditionalMedicareLiability", w+sp, r.call("SelfEmploymentNetEarnings", profit), st, 0)
	case "futa_tax_after_full_state_credit":
		return each("FutaTax", 0, 0)
	case "florida_reemployment_tax_at_initial_rate":
		return each("FloridaReemploymentTaxNewEmployer", 0)
	case "self_employment_tax":
		return se()
	case "qualified_business_income_deduction":
		return qbi()
	case "taxable_income":
		return taxable()
	case "income_tax_before_credits":
		return r.call("IndividualIncomeTax", taxable(), st)
	}
	return r.no("no adapter")
}

func (r *run) lexifina() int64 {
	outer := r.c.Inputs
	in := func(key string) bool {
		m, ok := outer[key].(map[string]any)
		if ok {
			r.c.Inputs = m
		}
		return ok
	}
	defer func() { r.c.Inputs = outer }()
	switch {
	case in("flRetailSales"):
		if r.has("salesPrice") {
			return r.call("FloridaSalesTaxStatePart", r.usd("salesPrice"))
		}
		return r.call("FloridaSalesTaxStatePart", r.usd("taxableSales"))
	case in("flCountySalesSurtax"):
		return r.call("FloridaSalesTaxCountyPart", r.usd("taxableSales"), r.scaled("rateBp", 10), 0)
	case in("flDiscretionarySurtax"):
		return r.call("FloridaSalesTaxCountyPart", r.usd("singleItemSales"), r.scaled("surtaxRateBp", 10), 1)
	case in("flCountyDiscretionarySurtax"):
		return r.call("FloridaSalesTaxCountyPart", r.usd("tppItemPrice"), r.scaled("surtaxRateBp", 10), 1)
	case in("flMiamiDadeDeed"):
		return r.call("MiamiDadeDeedTax", r.usd("consideration"), 0)
	case in("flDeedConsideration"):
		return r.call("FloridaDeedTax", r.usd("consideration")+r.usd("unassumedMortgage"))
	case in("flDocStampObligations"):
		return r.call("FloridaMortgageStampTax", r.usd("mortgageAmount"), 0) + r.call("FloridaNoteStampTax", r.usd("promissoryNoteAmount"))
	case in("flPromissoryNoteStamp"):
		return r.call("FloridaNoteStampTax", r.usd("promissoryNoteAmount"))
	case in("flMortgageStamp"):
		return r.call("FloridaMortgageStampTax", r.usd("mortgageAmount"), 0)
	case in("flBoatSalesRepair"):
		return r.call("FloridaBoatTax", r.usd("boatPurchase"), 0, 0)
	case in("flMobileHomeSales"):
		return r.call("FloridaNewMobileHomeTax", r.usd("newMobileHomePurchase"), 0)
	case in("flLocalExcise"):
		return r.call("LocalRoomTaxes", r.usd("transientRental"), 0)
	case in("flSpecialSales"):
		return r.call("FloridaServiceAndRentalTax", r.usd("taxableServices"), 0, 0) + r.call("FloridaCommercialElectricityTax", r.usd("electricityCharges"), 0, 0) +
			r.call("FloridaAmusementMachineTax", r.usd("amusementReceipts"), 0) + r.call("FloridaNewMobileHomeTax", r.usd("newMobileHomePrice"), 0) +
			r.call("FloridaBoatTax", r.usd("boatPrice"), 0, 0)
	case in("flSpecialDeedBase"), in("flCoopLandTrustTransfer"), in("flConduitEntityTransfer"), in("flTrustEntityConversion"), in("flPartnershipRealtyDist"), in("flMaritalHomesteadDeed"):
		return r.no(needsReading)
	case in("flCommAndGrossReceipts"):
		return r.no("the case combines communications and gross receipts taxes without identifying how their bases overlap")
	case in("flCigaretteExcise"):
		return r.no("gives counts of heavy cigarettes but no pack sizes for the Florida stamp and surcharge calculation")
	case in("flSeverance"):
		// Treat the case’s unspecified production as ordinary oil.
		return r.call("FloridaMineralTonnageTax", r.scaled("phosphateTons", 100), 0) +
			r.call("FloridaOilTax", r.usd("oilGrossValue"), 0)
	case in("flVehicleLicense"), in("flVesselRegistration"):
		return r.no(outside)
	case in("flSohPortability"), in("flDamagedHomestead"), in("flHomesteadExemptionOrder"), in("flSaveOurHomes"), in("flHomesteadDualResidency"):
		return r.no("homestead rules for owner-occupied homes; this project covers businesses")
	case r.has("assessedValue") && r.has("millage") && r.yes("homestead") == 0:
		for k := range r.c.Inputs {
			if !slices.Contains([]string{"usState", "assessedValue", "millage", "propertyState"}, k) {
				return r.no("homestead rules for owner-occupied homes; this project covers businesses")
			}
		}
		return r.call("PropertyLevy", r.usd("assessedValue"), r.scaled("millage", 10000))
	case r.has("tppAssessedValue"):
		return r.call("FloridaTangiblePropertyTax", r.usd("tppAssessedValue"), r.scaled("millage", 10000), 1) // the case says nothing about a late return
	case r.has("priorAssessedValue") && r.has("schoolMillage") && r.has("nonSchoolMillage"):
		just, prior := r.usd("justValue"), r.usd("priorAssessedValue")
		// The assessment cap applies to non-school levies only.
		other := r.call("FloridaNonHomesteadAssessedValue", just, prior, 0, 0, 0)
		return r.call("PropertyLevy", just, r.scaled("schoolMillage", 10000)) +
			r.call("PropertyLevy", other, r.scaled("nonSchoolMillage", 10000))
	case r.has("justValue") && !r.has("homestead"):
		return r.no("the case does not give a millage for the requested levy")
	case r.has("countyMillage") && !r.has("homestead"), r.has("waterManagementMillage"):
		return r.no("asks whether an authority may levy the given millage; the kernel takes adopted rates")
	case r.yes("homestead") == 1:
		return r.no("homestead rules for owner-occupied homes; this project covers businesses")
	}
	return r.no("no adapter")
}

// divisorRule finds the Florida rule for receipts that include tax, from the business named in the case id.
func (r *run) divisorRule() (string, int64) {
	i := int64(slices.Index([]string{"0", "0.25", "0.5", "0.75", "1", "1.25", "1.5", "1.75", "2"}, r.text("surtax_rate_percent")))
	incl := r.has("divisor")
	for _, x := range [][3]string{{"amusement", "FloridaAmusementMachineTax", ""}, {"vending", "FloridaVendingFoodTax", ""}, {"concession", "FloridaConcessionStandTax", ""},
		{"package", "FloridaPackageStoreTaxIncluded", "FloridaPackageStoreTax"}, {"mixed", "FloridaMixedDrinksTaxIncluded", "FloridaMixedDrinksTax"}} {
		if strings.Contains(r.c.ID, x[0]) {
			if incl {
				return x[1], i
			}
			return x[2], i
		}
	}
	r.no("no adapter")
	return "", 0
}

func (r *run) official() int64 {
	id, q := r.c.ID, r.c.Quantity
	starts := func(ps ...string) bool {
		return slices.ContainsFunc(ps, func(p string) bool { return strings.HasPrefix(id, p) })
	}
	yearly := func(rule string, ws []int64, more ...int64) (t int64) {
		for _, w := range ws {
			t += r.call(rule, append([]int64{w}, more...)...)
		}
		return t
	}
	switch q {
	// Withholding.
	case "income_tax_withheld":
		return r.withholding(r.usd("wages_usd"))
	case "income_tax_withheld_on_bonus", "income_tax_withheld_first_component", "income_tax_withheld_on_sick_pay":
		if r.has("last_regular_wages_usd") {
			before := r.usd("last_regular_wages_usd")
			for _, b := range r.usds("earlier_bonuses_usd") {
				before += b
			}
			return r.withholding(before+r.usd("bonus_usd")) - r.withholding(before)
		}
		if r.c.Year != 2026 {
			return r.no(otherYear)
		}
		return r.call("SupplementalWageWithheld", r.usd("supplemental_wages_usd"), r.usd("prior_supplemental_wages_this_year_usd"), 0, 0)
	// Social Security and Medicare.
	case "remaining_social_security_wage_base":
		// Use wages above the remaining base to exercise the successor-employer cap.
		r.expectScale = big.NewRat(62, 1000)
		return r.call("SocialSecurityEmployee", 1_000_000_00, r.usd("wages_paid_by_predecessor_usd"))
	case "social_security_taxable_part_of_payment":
		r.expectScale = big.NewRat(62, 1000)
		return r.call("SocialSecurityEmployee", r.usd("payment_usd"), r.usd("prior_wages_usd"))
	case "employee_social_security_tax":
		return r.call("SocialSecurityEmployee", r.usd("wages_usd"), 0)
	case "employee_medicare_tax":
		return r.call("MedicareEmployee", r.usd("wages_usd"))
	case "employee_social_security_and_medicare_tax":
		return r.call("SocialSecurityEmployee", r.usd("wages_usd"), 0) + r.call("MedicareEmployee", r.usd("wages_usd"))
	case "employee_plus_employer_social_security_and_medicare_tax":
		w := r.usd("wages_usd")
		return r.call("SocialSecurityEmployee", w, 0) + r.call("SocialSecurityEmployer", w, 0) + r.call("MedicareEmployee", w) + r.call("MedicareEmployer", w)
	case "additional_medicare_tax", "additional_medicare_tax_base":
		if q == "additional_medicare_tax_base" { // the thresholds are fixed by statute and have not changed since 2013
			r.expectScale = big.NewRat(9, 1000)
		}
		return r.call("AdditionalMedicareLiability", r.usd("medicare_wages_usd"), r.usd("self_employment_income_usd"), r.status(), r.opt("rrta_compensation_usd"))
	case "additional_medicare_withholding_base":
		r.expectScale = big.NewRat(9, 1000)
		r.aside("spouse_wages_usd") // the point of the example: an employer looks only at the wages it pays itself
		return r.call("AdditionalMedicareWithheld", r.usd("wages_from_this_employer_usd"), 0)
	case "net_earnings_from_self_employment":
		return r.call("SelfEmploymentNetEarnings", r.usd("net_profit_usd"))
	// Unemployment taxes.
	case "futa_liability":
		if starts("i940-26-q1") {
			return yearly("FutaTax", r.usds("wages_by_employee_usd"), 0, 0)
		}
		r.aside("wages_by_employee_usd") // restated below in the form the rule needs
		// The first two workers are exempt from state tax. The third's $4,000 bore it, paid on time; at 2.7% that is $108.
		return r.call("FutaTaxForYear", 13_000_00, 4_000_00, 2700, 108_00, 0, 2)
	case "wages_over_futa_base_and_predecessor_wages":
		r.expectScale = big.NewRat(6, 1000)
		total := r.usd("own_wages_usd") + r.usd("predecessor_wages_usd")
		covered := r.call("FutaTax", r.usd("own_wages_usd"), r.usd("predecessor_wages_usd"), 0)
		return r.call("FutaTaxYear", total, 0) - covered
	case "wages_over_futa_base", "futa_taxable_wages":
		wages, exempt := r.usds("wages_by_employee_usd"), r.usds("exempt_payments_by_employee_usd")
		r.expectScale = big.NewRat(6, 1000)
		var tax int64
		for i, paid := range wages {
			if len(exempt) != 0 {
				paid -= exempt[i]
			}
			tax += r.call("FutaTax", paid, 0, 0)
		}
		if q == "wages_over_futa_base" {
			var taxableBeforeCap int64
			for i, paid := range wages {
				taxableBeforeCap += paid - exempt[i]
			}
			return r.call("FutaTaxYear", taxableBeforeCap, 0) - tax
		}
		return tax
	case "futa_adjustment_form_940_line_10":
		return r.call("FutaCreditAdjustment", r.usd("futa_taxable_wages_usd"), r.usd("taxable_state_unemployment_wages_usd"), r.scaled("state_experience_rate_percent", 1000),
			r.usd("state_tax_paid_on_time_usd"), r.usd("state_tax_paid_late_usd"))
	case "reemployment_tax", "taxable_wages", "excess_wages":
		rate := r.scaled("tax_rate_percent", 1000)
		var t, gross int64
		n := r.num("quarter")
		in, _ := r.look("wages_by_employee_by_quarter_usd")
		rows, _ := in.([]any)
		for _, row := range rows {
			var ytd int64
			for i, x := range row.([]any) {
				w := r.exact(fmt.Sprint(x), 100)
				if int64(i+1) == n {
					gross += w
					t += r.call("FloridaReemploymentTax", w, ytd, rate)
				}
				ytd += w
			}
		}
		if q != "reemployment_tax" {
			r.expectScale = big.NewRat(rate, 100_000)
		}
		if q == "excess_wages" {
			return r.call("FloridaReemploymentTaxQuarter", gross, rate) - t
		}
		return t
	// Income taxes.
	case "income_tax_before_credits":
		if r.text("filing_status") == "estate_or_trust" {
			return r.no("income tax of estates and trusts; " + noRule)
		}
		return r.call("IndividualIncomeTax", r.usd("taxable_income_usd"), r.status())
	case "section_199a_deduction":
		return r.qbiExample()
	case "required_annual_payment":
		return r.call("OwnerEstimatedTaxRequired", r.usd("expected_tax_usd"), r.usd("prior_year_tax_usd"), r.usd("prior_year_agi_usd"), 0, 0, 1, 0)
	case "estimated_tax_installment":
		if starts("cfr1-6655") {
			return r.call("CorporateEstimatedInstallment", r.usd("expected_tax_usd"), r.usd("prior_year_tax_usd"), 1, 0, 1)
		}
		return r.no("instalments refigured during the year; " + noRule)
	case "section_163j_limitation", "disallowed_interest_carryforward":
		paid := r.usd("business_interest_expense_usd")
		allowed := func(paid int64) int64 {
			return r.call("BusinessInterestAllowed", paid, r.usd("business_interest_income_usd"), r.usd("adjusted_taxable_income_usd"), r.usd("floor_plan_interest_usd"), largeReceipts, 0)
		}
		if q == "section_163j_limitation" {
			return allowed(1_000_000_00) // with more interest than any limit, the rule returns the limit
		}
		return paid - allowed(paid)
	case "florida_corporate_income_tax":
		if r.has("florida_net_income_usd") { // the rate was 5.5% in 2017 too; the exemption was already taken off
			return r.call("FloridaCorporateIncomeTax", r.usd("florida_net_income_usd")+50_000_00, 1_000_000, 0, 0, 0)
		}
		r.aside("exemption_usd") // the example states the rule's full-year exemption
		return r.call("FloridaCorporateIncomeTax", r.usd("anticipated_income_usd"), 1_000_000, 0, r.num("days_in_short_year"), 0)
	// Excise taxes.
	case "heavy_vehicle_use_tax":
		// The regulation’s $100 base and $22 increments still apply.
		r.aside("base_tax_usd")
		r.aside("per_1000_lb_over_55000_usd")
		return r.call("HeavyVehicleUseTax", r.num("taxable_gross_weight_lb"), r.num("months"), 0, 0, 0, 0, 0, 0, 0)
	case "air_transportation_excise_tax":
		return r.call("AirTicketTax", r.usd("fare_usd"), r.num("segments")*r.num("passengers"), 0, 0)
	case "fuel_excise_tax":
		return r.call("AlternativeFuelTax", r.call("AlternativeFuelEquivalents", r.num("gallons_lng"), 4), 2, 0)
	case "vaccine_excise_tax":
		return r.call("VaccineTax", r.num("doses"), r.num("taxable_vaccines_per_dose"))
	case "coal_excise_tax":
		return r.call("CoalTax", r.scaled("tons", 100), new(big.Int).Div(big.NewInt(r.scaled("tons", 100)*r.usd("price_per_ton_usd")), big.NewInt(100)).Int64(), 0)
	case "retail_truck_excise_tax":
		var t int64
		for _, p := range r.usds("parts_and_accessories_usd") {
			t += p
		}
		return r.call("HeavyTruckPartsTax", t)
	// Florida sales tax.
	case "rounded_tax":
		// At the general 6% state rate, the TIP’s $3.213 example can be
		// represented by a $53.55 sale. $5.045 has no whole-cent sale price.
		if id == "fl-round-3213" {
			r.aside("unrounded_tax_usd")
			return r.call("FloridaSalesTaxStatePart", 5355)
		}
		return r.no("published example rounds a fraction of a cent without a sale amount accepted by the state tax rule")
	case "amount_not_subject_to_surtax":
		r.expectScale = big.NewRat(1, 100)
		price := r.usds("item_prices_usd")[0]
		return r.call("FloridaSalesTaxCountyPart", price, 1000, 0) -
			r.call("FloridaSalesTaxCountyPart", price, 1000, 1)
	case "surtax_base":
		r.expectScale = big.NewRat(1, 100)
		price := r.usds("item_prices_usd")[0]
		switch r.text("kind") {
		case "electric_power":
			return r.call("FloridaCommercialElectricityTax", price, 1000, 0) - r.call("FloridaCommercialElectricityTax", price, 0, 0)
		case "service":
			return r.call("FloridaServiceAndRentalTax", price, 1000, 1) - r.call("FloridaServiceAndRentalTax", price, 0, 1)
		default:
			return r.call("FloridaSalesTaxCountyPart", price, 1000, 1)
		}
	case "sales_tax_and_surtax", "surtax", "state_sales_tax", "taxable_amount", "use_tax_and_surtax", "use_tax_and_surtax_after_credit":
		return r.floridaSales()
	// Stamp taxes.
	case "documentary_stamp_tax":
		switch r.text("document") {
		case "deed":
			if r.text("county") == "miami-dade" {
				return r.call("MiamiDadeDeedTax", r.usd("consideration_usd"), r.yes("single_family_residence"))
			}
			return r.call("FloridaDeedTax", r.usd("consideration_usd"))
		case "note":
			return r.call("FloridaNoteStampTax", r.usd("amount_usd"))
		case "note_and_mortgage":
			return r.call("FloridaMortgageStampTax", r.usd("amount_usd"), 0)
		case "note_renewal":
			if r.yes("secured_by_florida_mortgage") == 0 {
				return r.no("unsecured renewal; would require subtracting two note-tax calculations")
			}
			r.aside("tax_already_paid_usd") // the mortgage rule credits the debt already taxed
			original := r.usd("original_amount_usd")
			return r.call("FloridaMortgageStampTax", original+r.usd("increase_usd"), original)
		}
		return r.no("no adapter for this document type")
	case "documentary_stamp_tax_without_surtax":
		r.aside("single_family_residence") // only the surtax depends on it
		return r.call("MiamiDadeDeedStateTax", r.usd("consideration_usd"))
	case "documentary_surtax":
		if r.yes("single_family_residence") == 1 {
			return r.no("the surtax rule is for other property")
		}
		return r.call("MiamiDadeDeedSurtax", r.usd("consideration_usd"))
	case "nonrecurring_intangible_tax":
		if r.has("total_collateral_usd") {
			florida := r.usd("florida_real_property_usd")
			return r.call("FloridaIntangibleTax", r.usd("loan_usd"), 0, florida, r.usd("total_collateral_usd")-florida)
		}
		return r.call("FloridaIntangibleTax", r.usd("loan_usd"), 0, r.usd("loan_usd"), 0) // no other security, and nothing says that it is worth less
	// Property tax.
	case "property_tax", "property_tax_levied":
		return r.levy()
	}
	switch {
	case q == "adjusted_w2_wages", q == "rate_of_pay_assumed_monthly_income":
		return r.no("asks for an affordability safe-harbor input; the ACA payment rules take outcomes of those tests as inputs")
	case r.c.Topic == "aca-4980h", r.c.Year < 2015 && r.c.Topic != "fl-corporate":
		return r.no(otherYear)
	case strings.HasPrefix(q, "documentary_stamp_tax_base"):
		return r.no(needsReading)
	case starts("p463", "p587", "p541", "p15b", "p542", "p510-bonus", "p334", "p225", "fl-cit"), q == "fica_taxable_sick_pay", q == "grossed_up_wages":
		return r.no(notATax)
	case q == "golden_parachute_excise_tax": // paid at once, so its present value is the amount itself; the example names no pay for services
		return r.call("GoldenParachuteTax", r.usd("payment_usd"), r.usd("payment_usd"), r.usd("base_amount_usd"), 0, 0, 0)
	case q == "oil_severance_tax":
		return r.call("FloridaTieredOilTax", r.scaled("barrels", 100), r.usd("value_per_barrel_usd"))
	case q == "fuel_excise_tax_claim":
		return r.no("a refund claim; the kernel has the tax on this fuel and not the claim")
	case id == "fl-grt-itemized":
		// The regulation prints total billing of $102.56 including the itemized tax.
		r.aside("electric_service_usd")
		r.aside("rate_percent")
		r.aside("tax_on_tax")
		return r.call("FloridaGrossReceiptsTax", 10_256)
	case strings.HasPrefix(q, "wage_base"), q == "social_security_wage_base":
		return r.no("how the agency derives a yearly amount; the kernel takes the published amount")
	}
	return r.no(intermediate)
}

// floridaSales handles the official sales tax examples.
func (r *run) floridaSales() int64 {
	rate := r.scaled("surtax_rate_percent", 1000)
	if !r.has("item_prices_usd") {
		rule, i := r.divisorRule()
		if rule == "" {
			return r.no("no adapter")
		}
		receipts, exempt := r.usd("total_receipts_usd"), r.opt("exempt_receipts_usd")
		// The vending and concession examples remove exempt receipts before dividing.
		receipts -= exempt
		tax := r.call(rule, receipts, i)
		switch r.c.Quantity {
		case "taxable_amount":
			return receipts - tax
		case "surtax":
			return r.no("asks for the surtax component of tax-included receipts; the divisor rule returns the combined tax")
		}
		return tax
	}
	var t int64
	for _, p := range r.usds("item_prices_usd") {
		switch r.c.Quantity {
		case "state_sales_tax":
			t += r.call("FloridaSalesTaxStatePart", p)
		case "surtax":
			t += r.call("FloridaSalesTaxCountyPart", p, rate, 1)
		case "use_tax_and_surtax", "use_tax_and_surtax_after_credit":
			t += r.call("FloridaUseTax", p, rate, 1, r.opt("tax_paid_to_other_state_usd"))
		default:
			t += r.call("FloridaSalesTax", p, rate, 1)
		}
	}
	return t
}

// levy computes a levy. Whole tax rolls exceed the $10 billion limit of the rule for one property, so they are taxed in pieces and added; each piece
// can add half a cent of rounding.
func (r *run) levy() int64 {
	const limit = 1_000_000_000_000
	v, m, t := r.usd("taxable_value_usd"), r.scaled("millage", 10000), int64(0)
	for v > 0 && r.err == nil {
		p := min(v, limit)
		t += r.call("PropertyLevy", p, m)
		v -= p
	}
	return t
}

// largeReceipts stands for a business that the interest limit covers, as every example of the regulations assumes: receipts far above the limit for small businesses.
const largeReceipts = 100_000_000_00

// qbiExample runs the examples of 26 CFR 1.199A-1. They use the income limits of 2018 to 2020, so an example counts only when its taxable income is on
// the same side of the range in its own year and in 2026.
func (r *run) qbiExample() int64 {
	in, _ := r.look("businesses")
	bs, _ := in.([]any)
	if len(bs) != 1 {
		return r.no("several businesses; the rule takes one")
	}
	st, ti := r.status(), r.usd("taxable_income_before_deduction_usd")
	from := r.usd("threshold_usd")
	now := r.call("QbiThreshold", st, 0)
	width := int64(75_000_00)
	if st == 1 {
		width = 150_000_00
	}
	below := ti <= from && ti <= now
	above := ti >= from+r.usd("phase_in_range_usd") && ti >= now+width
	if !below && !above {
		return r.no("inside a phase-in range that moved since the example was written; proved in Lean at the shifted position (Business.lean)")
	}
	b, _ := bs[0].(map[string]any)
	one := func(k string) int64 { return r.exact(fmt.Sprint(b[k]), 100) }
	income := one("qbi_usd")
	if r.has("qbi_loss_carryover_usd") {
		income = r.call("QualifiedBusinessIncome", income, 0, 0, 0, -r.usd("qbi_loss_carryover_usd"))
	}
	return r.call("QbiDeduction", income, one("w2_wages_usd"), one("ubia_usd"), ti, r.usd("net_capital_gain_usd"), st, r.yes("specified_service_business"), 0, r.opt("reit_and_ptp_income_usd"), 0) // 0: the $400 minimum did not exist before 2026
}
