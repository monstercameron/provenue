package strongtest

import (
	"bufio"
	"encoding/json"
	"math/big"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// outsideCase is one line of a case file in bench/external (research/ORACLE_FORMAT.md).
type outsideCase struct {
	ID       string         `json:"id"`
	Quantity string         `json:"quantity"`
	Inputs   map[string]any `json:"inputs"`
	Expected string         `json:"expected_usd"`
	Within   string         `json:"tolerance_usd"`
	Year     int            `json:"year"`
}

// outside checks cases against functions and counts what was compared.
type outside struct {
	*checker
	p Package
}

func readCases(t *testing.T, source string) []outsideCase {
	t.Helper()
	f, err := os.Open(filepath.Join(repository, "bench/external", source, "cases.jsonl"))
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	var out []outsideCase
	lines := bufio.NewScanner(f)
	lines.Buffer(nil, 1<<20)
	for lines.Scan() {
		if source == "irs-p15t-wage-bracket" && strings.Contains(lines.Text(), `"2019_or_earlier"`) {
			continue // another form, which the specification leaves out
		}
		var c outsideCase
		if err := json.Unmarshal(lines.Bytes(), &c); err != nil {
			t.Fatal(err)
		}
		out = append(out, c)
	}
	if err := lines.Err(); err != nil {
		t.Fatal(err)
	}
	return out
}

func dollars(s string) *big.Rat {
	x, ok := new(big.Rat).SetString(s)
	if !ok {
		panic("bad amount " + s)
	}
	return times(x, 100, 1)
}

// usd reads an input in dollars as cents; an input that is missing is zero.
func (c outsideCase) usd(key string) int64 {
	s, _ := c.Inputs[key].(string)
	if s == "" {
		return 0
	}
	x := dollars(s)
	if !x.IsInt() {
		panic(c.ID + ": " + key + " is not in whole cents")
	}
	return x.Num().Int64()
}

func (c outsideCase) usds(key string) (out []int64) {
	list, _ := c.Inputs[key].([]any)
	for _, x := range list {
		out = append(out, dollars(x.(string)).Num().Int64())
	}
	return out
}

func (c outsideCase) text(key string) string { s, _ := c.Inputs[key].(string); return s }
func (c outsideCase) yes(key string) bool    { b, _ := c.Inputs[key].(bool); return b }
func (c outsideCase) count(key string) int64 { f, _ := c.Inputs[key].(float64); return int64(f) }

func (c outsideCase) taxStatus() int {
	return map[string]int{"single": taxSingle, "married_jointly": taxJoint, "head_of_household": taxHead, "married_separately": taxSeparately}[c.text("filing_status")]
}

func (c outsideCase) w4Status() int {
	s, ok := map[string]int{"single_or_married_separately": w4Single, "married_jointly": w4Joint, "head_of_household": w4Head}[c.text("filing_status")]
	if !ok {
		panic(c.ID + ": filing status")
	}
	return s
}

// match compares a result with the case. roundings is the number of times the result was rounded to the cent more often than the source did; each adds
// half a cent to the tolerance of the source.
func (o *outside) match(c outsideCase, got int64, roundings int64) {
	o.Helper()
	o.matchTo(c, got, dollars(c.Expected), roundings)
}

func (o *outside) matchTo(c outsideCase, got int64, want *big.Rat, roundings int64) {
	o.Helper()
	gap := minus(whole(got), want)
	allowed := plus(dollars(c.Within), rat(roundings, 2))
	o.ok(gap.Abs(gap).Cmp(allowed) <= 0, "%s: got %d cents, want %s within %s", c.ID, got, want.FloatString(2), allowed.FloatString(2))
}

// Outside runs the cases of bench/external that fit one of the 18 functions.
func Outside(t *testing.T, p Package) {
	run := func(source string, least int, each func(o *outside, c outsideCase)) {
		t.Run(source, func(t *testing.T) {
			o := &outside{newChecker(t), p}
			for _, c := range readCases(t, source) {
				each(o, c)
			}
			if o.done < least { // a changed file format must not turn the test into an empty one
				t.Errorf("only %d comparisons, expected at least %d", o.done, least)
			}
		})
	}
	run("irs-p15t-wage-bracket", 4000, wageBracket)
	run("irs-p15t-percentage", 200, percentageMethod)
	run("official-examples", 80, officialExample)
	run("lexifina-us-coverage", 7, lexifina)
	for _, source := range []string{"policyengine-us", "tax-calculator"} {
		t.Run(source, func(t *testing.T) { calculator(&outside{newChecker(t), p}, readCases(t, source)) })
	}
}

func (o *outside) withholding(c outsideCase, wages, periods int64) int64 {
	return o.p.FederalWithholding(wages, periods, c.w4Status(), c.yes("step2_checkbox"), c.usd("step3_credits_usd"), c.usd("step4a_other_income_usd"),
		c.usd("step4b_deductions_usd"), c.usd("step4c_extra_usd"))
}

// wageBracket compares with the printed wage bracket tables. The IRS computed them at the middle of each bracket and rounded once, half up, to $1 ($0.10
// for daily pay). The function rounds to the cent, so its result must lie from half a unit below to half a unit above the printed amount.
func wageBracket(o *outside, c outsideCase) {
	unit := c.usd("round_result_half_up_to_usd")
	o.near(o.withholding(c, c.usd("wages_usd"), c.count("pay_periods_per_year")), dollars(c.Expected).Num().Int64(), unit/2, "%s", c.ID)
}

// percentageMethod compares with the printed percentage method tables: the tax at the start of every bracket.
func percentageMethod(o *outside, c outsideCase) {
	if c.text("form_w4") == "2019_or_earlier" {
		return
	}
	wages := c.usd("wages_usd")
	if _, annual := c.Inputs["adjusted_annual_wage_usd"]; annual { // the wage after line 1g; adding line 1g lets the function subtract it again
		wages = c.usd("adjusted_annual_wage_usd")
		if !c.yes("step2_checkbox") {
			if c.w4Status() == w4Joint {
				wages += line1gJoint
			} else {
				wages += line1gOther
			}
		}
	}
	o.match(c, o.withholding(c, wages, c.count("pay_periods_per_year")), 0)
}

// officialExample compares with the examples printed by the IRS, Treasury, the Florida Department of Revenue and the county. Examples that use rates of
// another year are used only where a single rate applies, by scaling the printed amount to the rate of 2026; each such line says so.
func officialExample(o *outside, c outsideCase) {
	p, want := o.p, dollars(c.Expected)
	scaled := func(got, rate, oldRate, roundings int64) { o.matchTo(c, got, times(want, rate, oldRate), roundings) }
	switch c.Quantity {
	case "income_tax_withheld":
		if c.text("form_w4") == "2020_or_later" {
			o.match(c, o.withholding(c, c.usd("wages_usd"), c.count("pay_periods_per_year")), 0)
		}
	case "income_tax_withheld_on_bonus", "income_tax_withheld_first_component", "income_tax_withheld_second_component", "income_tax_withheld_on_sick_pay":
		if c.text("method") != "supplemental_flat_rate" { // aggregate method: the tax on everything less the tax already withheld
			before := c.usd("last_regular_wages_usd")
			for _, b := range c.usds("earlier_bonuses_usd") {
				before += b
			}
			n := c.count("pay_periods_per_year")
			o.match(c, o.withholding(c, before+c.usd("bonus_usd"), n)-o.withholding(c, before, n), 0)
			return
		}
		pay, before := c.usd("supplemental_wages_usd"), c.usd("prior_supplemental_wages_this_year_usd")
		got := p.SupplementalWithheld(pay, before)
		switch {
		case c.Year == 2026:
			o.match(c, got, 0)
		case c.yes("employer_applies_mandatory_rate_to_whole_payment"): // an option of the employer that the specification leaves out
		case before >= supplementalMillion: // 35% in 2007, 37% now
			scaled(got, 37, 35, 0)
		case before+pay <= supplementalMillion: // 25% in 2007, 22% now
			scaled(got, 22, 25, 0)
		}
	case "employee_social_security_tax":
		o.match(c, p.SocialSecurityEmployee(c.usd("wages_usd"), 0), 0)
	case "employee_medicare_tax":
		o.match(c, p.MedicareEmployee(c.usd("wages_usd")), 0)
	case "employee_social_security_and_medicare_tax":
		o.match(c, p.SocialSecurityEmployee(c.usd("wages_usd"), 0)+p.MedicareEmployee(c.usd("wages_usd")), 0)
	case "employee_plus_employer_social_security_and_medicare_tax": // the employer pays the same again
		o.match(c, 2*(p.SocialSecurityEmployee(c.usd("wages_usd"), 0)+p.MedicareEmployee(c.usd("wages_usd"))), 0)
	case "remaining_social_security_wage_base": // the example gives the wages still taxed; the tax is 6.2% of them
		scaled(p.SocialSecurityEmployee(maxAmount, c.usd("wages_paid_by_predecessor_usd")), 62, 1000, 1)
	case "social_security_taxable_part_of_payment":
		scaled(p.SocialSecurityEmployee(c.usd("payment_usd"), c.usd("prior_wages_usd")), 62, 1000, 1)
	case "social_security_wage_base":
		scaled(p.SocialSecurityEmployee(maxAmount, 0), 62, 1000, 1)
	case "additional_medicare_withholding_base": // an employer looks only at the wages it pays itself
		scaled(p.AdditionalMedicareWithheld(c.usd("wages_from_this_employer_usd"), 0), 9, 1000, 1)
	case "net_earnings_from_self_employment": // printed in whole dollars; the tax is 15.3% of the net earnings
		if want.Cmp(rat(seMinimum, 1)) >= 0 {
			got := minus(whole(p.SelfEmploymentTax(c.usd("net_profit_usd"), 0)), percent(want.Num().Int64(), 153, 1000))
			o.ok(got.Abs(got).Cmp(rat(50*153+500, 1000)) <= 0, "%s: tax on net earnings of %s", c.ID, c.Expected)
		}
	case "self_employment_tax": // $360 of net earnings is less than $400; the profit that gives it is 360 / 0.9235
		o.match(c, p.SelfEmploymentTax(c.usd("net_earnings_from_self_employment_usd")*10_000/9235, 0), 0)
	case "futa_liability":
		for _, s := range c.Inputs["subject_to_state_unemployment_tax"].([]any) {
			if s != true {
				return // without the state credit
			}
		}
		o.match(c, o.futa(c), 0)
	case "futa_taxable_wages":
		scaled(o.futa(c), 6, 1000, 3)
	case "wages_over_futa_base_and_predecessor_wages": // $5,000 + $3,000 - $6,000 is taxed, which is what is left of $7,000
		pre, own := c.usd("predecessor_wages_usd"), c.usd("own_wages_usd")
		o.matchTo(c, p.FUTAEmployer(own, pre), times(minus(whole(pre+own), want), 6, 1000), 1)
	case "employer_shared_responsibility_payment": // $2,000 a year in the statute, $3,340 for 2026
		if n := c.count("months"); !c.yes("offers_coverage") && c.Inputs["group_full_time_employees"] == nil {
			scaled(n*p.ACAPaymentA(c.count("full_time_employees")), 3340, 2000, n)
		}
	case "limit_on_4980h_b_payment": // the limit is what 4980H(a) would give
		scaled(c.count("months")*p.ACAPaymentA(c.count("full_time_employees")), 3340, 2000, c.count("months"))
	case "income_tax_before_credits":
		if c.text("filing_status") != "estate_or_trust" {
			o.match(c, p.IndividualIncomeTax(c.usd("taxable_income_usd"), c.taxStatus()), 0)
		}
	case "sales_tax_and_surtax", "use_tax_and_surtax", "state_sales_tax", "surtax", "surtax_base", "amount_not_subject_to_surtax":
		o.floridaSale(c)
	case "florida_corporate_income_tax":
		if net := c.usd("florida_net_income_usd"); net > 0 { // the exemption was already taken off
			o.match(c, p.FloridaCorporateTax(net+floridaExemption, 1_000_000), 0)
		}
	case "documentary_stamp_tax":
		switch {
		case c.text("document") == "note":
			o.match(c, p.FloridaNoteStampTax(c.usd("amount_usd")), 0)
		case c.text("document") == "deed" && c.text("county") == "miami-dade":
			o.match(c, p.DeedTaxMiamiDade(c.usd("consideration_usd"), c.yes("single_family_residence")), 0)
		case c.text("document") == "deed": // 70 cents for the same $100 units elsewhere in Florida
			scaled(p.DeedTaxMiamiDade(c.usd("consideration_usd"), true), 60, 70, 0)
		}
	case "documentary_stamp_tax_without_surtax": // what a single-family home pays
		o.match(c, p.DeedTaxMiamiDade(c.usd("consideration_usd"), true), 0)
	case "documentary_surtax":
		o.match(c, p.DeedTaxMiamiDade(c.usd("consideration_usd"), false)-p.DeedTaxMiamiDade(c.usd("consideration_usd"), true), 0)
	case "reemployment_tax":
		var total int64
		for _, worker := range c.Inputs["wages_by_employee_by_quarter_usd"].([]any) {
			var before int64
			for i, x := range worker.([]any) {
				pay := dollars(x.(string)).Num().Int64()
				if int64(i+1) == c.count("quarter") {
					total += p.FloridaReemployment(pay, before, 2700)
				}
				before += pay
			}
		}
		o.match(c, total, 0)
	}
}

// futa adds up a year of wages, less exempt payments, for each employee.
func (o *outside) futa(c outsideCase) (total int64) {
	exempt := c.usds("exempt_payments_by_employee_usd")
	for i, pay := range c.usds("wages_by_employee_usd") {
		if exempt != nil {
			pay -= exempt[i]
		}
		total += o.p.FUTAEmployer(pay, 0)
	}
	return total
}

// floridaSale uses examples of goods sold at the 6% rate in a county with a 1% surtax. The parts of the tax that an example leaves out are added.
func (o *outside) floridaSale(c outsideCase) {
	prices, want := c.usds("item_prices_usd"), dollars(c.Expected)
	if rate := c.text("surtax_rate_percent"); prices == nil || c.text("kind") == "service" || rate != "" && rate != "1" {
		return
	}
	var got, all, over int64
	for _, x := range prices {
		got, all, over = got+o.p.FloridaSalesTax(x, min(x, surtaxLimit)), all+x, over+max(0, x-surtaxLimit)
	}
	switch c.Quantity {
	case "state_sales_tax":
		want = plus(want, percent(all-over, 1, 100))
	case "surtax":
		want = plus(want, percent(all, 6, 100))
	case "surtax_base":
		want = plus(times(want, 1, 100), percent(all, 6, 100))
	case "amount_not_subject_to_surtax":
		want = minus(percent(all, 7, 100), times(want, 1, 100))
	}
	o.matchTo(c, got, want, 0)
}

// lexifina uses the published cases on Florida; they carry a tolerance of $1 or 0.5%.
func lexifina(o *outside, c outsideCase) {
	for kind, x := range c.Inputs {
		m, ok := x.(map[string]any)
		if !ok {
			return
		}
		in := outsideCase{ID: c.ID, Inputs: m}
		switch kind {
		case "flRetailSales": // state tax only; the surtax of the function is added
			price := in.usd("taxableSales") + in.usd("salesPrice")
			o.matchTo(c, o.p.FloridaSalesTax(price, min(price, surtaxLimit)), plus(dollars(c.Expected), percent(min(price, surtaxLimit), 1, 100)), 0)
		case "flCountyDiscretionarySurtax", "flDiscretionarySurtax": // surtax only
			price := in.usd("tppItemPrice") + in.usd("singleItemSales")
			o.matchTo(c, o.p.FloridaSalesTax(price, surtaxLimit), plus(dollars(c.Expected), percent(price, 6, 100)), 0)
		case "flMiamiDadeDeed":
			o.match(c, o.p.DeedTaxMiamiDade(in.usd("consideration"), false), 0)
		case "flPromissoryNoteStamp":
			o.match(c, o.p.FloridaNoteStampTax(in.usd("promissoryNoteAmount")), 0)
		case "flLocalExcise": // 6% is the sum of the three county taxes
			o.match(c, o.p.MiamiDadeLodgingTaxes(in.usd("transientRental"), 0), 1)
		}
	}
}

// calculator uses the two open-source tax models. They work on whole years, so every case is one payment with nothing paid before.
func calculator(o *outside, cases []outsideCase) {
	p := o.p
	household := func(c outsideCase) string { return strings.TrimSuffix(c.ID, "-"+c.Quantity) }
	taxable := map[string]string{} // the taxable income that the same model computed for the same household
	for _, c := range cases {
		if c.Quantity == "taxable_income" {
			taxable[household(c)] = c.Expected
		}
	}
	seen := map[string]int{}
	for _, c := range cases {
		wages, spouse, profit := c.usd("wages_usd"), c.usd("spouse_wages_usd"), c.usd("schedule_c_net_profit_usd")
		before := o.done
		switch c.Quantity {
		case "social_security_tax_employee", "social_security_tax_employer": // the employer's rate and base are the same
			o.match(c, p.SocialSecurityEmployee(wages, 0), 1)
		case "medicare_tax_employee_without_additional", "medicare_tax_employer":
			o.match(c, p.MedicareEmployee(wages), 1)
		case "fica_employee_plus_employer_all_earners":
			o.match(c, 2*(p.SocialSecurityEmployee(wages, 0)+p.MedicareEmployee(wages)+p.SocialSecurityEmployee(spouse, 0)+p.MedicareEmployee(spouse)), 8)
		case "additional_medicare_tax_on_return":
			// The return and the employer use the same $200,000 only for one earner who is single or head of household and has no business.
			if s := c.text("filing_status"); profit == 0 && spouse == 0 && (s == "single" || s == "head_of_household") {
				o.match(c, p.AdditionalMedicareWithheld(wages, 0), 1)
			}
		case "futa_tax_after_full_state_credit":
			o.match(c, p.FUTAEmployer(wages, 0), 1)
		case "florida_reemployment_tax_at_initial_rate":
			o.match(c, p.FloridaReemployment(wages, 0, 2700), 1)
		case "self_employment_tax":
			o.match(c, p.SelfEmploymentTax(profit, wages), 1)
		case "income_tax_before_credits":
			// The step from taxable income to tax. Where the two models disagree, they disagree on the taxable income, which is taken as given here.
			income, ok := taxable[household(c)]
			if !ok {
				o.Fatalf("%s: no taxable income", c.ID)
			}
			o.match(c, p.IndividualIncomeTax(halfUp(dollars(income)), c.taxStatus()), 1)
		}
		seen[c.Quantity] += o.done - before
	}
	for _, q := range []string{"additional_medicare_tax_on_return", "self_employment_tax", "income_tax_before_credits"} {
		if seen[q] < 50 {
			o.Errorf("only %d cases of %s", seen[q], q)
		}
	}
	o.Logf("cases used: %v", seen)
}
