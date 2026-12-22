// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// Rules lists every exported rule, in a stable order.
var Rules = []Rule{
	{
		Name: "FederalIncomeTaxWithheld", Title: "Federal income tax withheld from a paycheck", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "federal income tax to withhold from one paycheck by the percentage method for automated payroll, for a 2020 or later Form W-4. The worksheet is evaluated exactly and rounded once, to the nearest cent.",
		Law:     "IRC 3402(a); IRS Pub. 15-T (2026), Worksheet 1A",
		Records: []string{"fed-income-tax-withholding"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Taxable wages this pay period (line 1a)"},
			{Name: "periods", Unit: "count", Min: 1, Max: 366, Doc: "Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly"},
			{Name: "status", Unit: "choice:Single or married filing separately,Married filing jointly,Head of household", Min: 0, Max: 2, Doc: "Filing status, Form W-4 Step 1(c)"},
			{Name: "box", Unit: "flag", Min: 0, Max: 1, Doc: "1 if the box in Form W-4 Step 2 is checked"},
			{Name: "otherIncome", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Form W-4 Step 4(a), other income, per year"},
			{Name: "deductions", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Form W-4 Step 4(b), deductions, per year"},
			{Name: "credits", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Form W-4 Step 3, dependents and credits, per year"},
			{Name: "extra", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Form W-4 Step 4(c), extra withholding each pay period"},
		},
		call: func(a []int64) (int64, error) {
			return FederalIncomeTaxWithheld(a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7])
		},
	},
	{
		Name: "FederalIncomeTaxWithheldWholeDollars", Title: "Federal income tax withheld, whole-dollar option", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "federal income tax to withhold from one paycheck, rounded to the nearest whole dollar as Pub. 15-T permits when an employer does so consistently.",
		Law:     "IRC 3402(a); IRS Pub. 15-T (2026), Introduction (Rounding) and Worksheet 1A",
		Records: []string{"fed-income-tax-withholding"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Taxable wages this pay period (line 1a)"},
			{Name: "periods", Unit: "count", Min: 1, Max: 366, Doc: "Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly"},
			{Name: "status", Unit: "choice:Single or married filing separately,Married filing jointly,Head of household", Min: 0, Max: 2, Doc: "Filing status, Form W-4 Step 1(c)"},
			{Name: "box", Unit: "flag", Min: 0, Max: 1, Doc: "1 if the box in Form W-4 Step 2 is checked"},
			{Name: "otherIncome", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Form W-4 Step 4(a), other income, per year"},
			{Name: "deductions", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Form W-4 Step 4(b), deductions, per year"},
			{Name: "credits", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Form W-4 Step 3, dependents and credits, per year"},
			{Name: "extra", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Form W-4 Step 4(c), extra withholding each pay period"},
		},
		call: func(a []int64) (int64, error) {
			return FederalIncomeTaxWithheldWholeDollars(a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7])
		},
	},
	{
		Name: "SocialSecurityEmployee", Title: "Social Security, employee share", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "the 6.2% Social Security tax withheld from one paycheck, on wages up to the yearly wage base.",
		Law:     "IRC 3101(a), 3121(a)(1); 26 CFR 31.3102-1(d)",
		Records: []string{"fed-fica-social-security"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Social Security wages in this paycheck"},
			{Name: "ytdWages", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Social Security wages already paid to this employee this year by this employer"},
		},
		call: func(a []int64) (int64, error) { return SocialSecurityEmployee(a[0], a[1]) },
	},
	{
		Name: "SocialSecurityEmployer", Title: "Social Security, employer share", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "the employer's own 6.2% Social Security tax on one paycheck, on wages up to the yearly wage base.",
		Law:     "IRC 3111(a), 3121(a)(1)",
		Records: []string{"fed-fica-social-security"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Social Security wages in this paycheck"},
			{Name: "ytdWages", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Social Security wages already paid to this employee this year by this employer"},
		},
		call: func(a []int64) (int64, error) { return SocialSecurityEmployer(a[0], a[1]) },
	},
	{
		Name: "MedicareEmployee", Title: "Medicare, employee share", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "the 1.45% Medicare tax withheld from one paycheck. There is no wage limit.",
		Law:     "IRC 3101(b)(1); 26 CFR 31.3102-1(d)",
		Records: []string{"fed-fica-medicare"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Medicare wages in this paycheck"},
		},
		call: func(a []int64) (int64, error) { return MedicareEmployee(a[0]) },
	},
	{
		Name: "MedicareEmployer", Title: "Medicare, employer share", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "the employer's own 1.45% Medicare tax on one paycheck. There is no wage limit.",
		Law:     "IRC 3111(b)",
		Records: []string{"fed-fica-medicare"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Medicare wages in this paycheck"},
		},
		call: func(a []int64) (int64, error) { return MedicareEmployer(a[0]) },
	},
	{
		Name: "AdditionalMedicareWithheld", Title: "Additional Medicare Tax withheld", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "the 0.9% Additional Medicare Tax an employer withholds on wages it has paid this employee above $200,000 this year. The employer pays no matching share.",
		Law:     "IRC 3101(b)(2), 3102(f)(1)",
		Records: []string{"fed-additional-medicare-withholding"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Medicare wages in this paycheck"},
			{Name: "ytdWages", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Medicare wages already paid to this employee this year by this employer"},
		},
		call: func(a []int64) (int64, error) { return AdditionalMedicareWithheld(a[0], a[1]) },
	},
	{
		Name: "FutaTax", Title: "Federal unemployment tax (FUTA)", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "the employer's federal unemployment tax on one paycheck: 6% of the first $7,000 a year, less the 5.4% credit for state unemployment tax paid in full and on time, plus any credit reduction for the state (Florida: none for 2026).",
		Law:     "IRC 3301, 3302(a)-(c), 3306(b)(1)",
		Records: []string{"fed-futa"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "FUTA wages in this paycheck"},
			{Name: "ytdWages", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "FUTA wages already paid to this employee this year by this employer"},
			{Name: "creditReduction", Unit: "rate", Min: 0, Max: 5_400, Doc: "Credit reduction rate for the state, per 100,000 of wages (0 for Florida in 2026)"},
		},
		call: func(a []int64) (int64, error) { return FutaTax(a[0], a[1], a[2]) },
	},
	{
		Name: "SupplementalWageWithheld", Title: "Flat-rate withholding on supplemental wages", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "federal income tax withheld from a bonus or other supplemental payment under the flat-rate method: 22%, and 37% on the part above $1 million for the year.",
		Law:     "26 CFR 31.3402(g)-1(a); IRS Pub. 15 (2026), sec. 7",
		Records: []string{"fed-supplemental-wage-withholding"},
		Inputs: []Input{
			{Name: "payment", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "This supplemental payment"},
			{Name: "ytdSupplemental", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Supplemental wages already paid to this employee this year"},
		},
		call: func(a []int64) (int64, error) { return SupplementalWageWithheld(a[0], a[1]) },
	},
	{
		Name: "BackupWithholding", Title: "Backup withholding", Jurisdiction: "federal", Category: "withholding",
		Unit: "cents", Doc: "the 24% withheld from a reportable payment when the payee gave no valid taxpayer number.",
		Law:     "IRC 3406(a)(1)",
		Records: []string{"fed-backup-withholding"},
		Inputs: []Input{
			{Name: "payment", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Reportable payment"},
		},
		call: func(a []int64) (int64, error) { return BackupWithholding(a[0]) },
	},
	{
		Name: "SelfEmploymentNetEarnings", Title: "Net earnings from self-employment", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "net earnings from self-employment: business profit less one-half of the combined 15.3% rate (so 92.35% of profit), or zero if that is under $400.",
		Law:     "IRC 1402(a)(12), 1402(b)(2)",
		Records: []string{"fed-self-employment-tax"},
		Inputs: []Input{
			{Name: "profit", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Net profit from the trade or business"},
		},
		call: func(a []int64) (int64, error) { return SelfEmploymentNetEarnings(a[0]) },
	},
	{
		Name: "SelfEmploymentSocialSecurity", Title: "Self-employment tax, Social Security part", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the 12.4% part of self-employment tax, on net earnings up to the wage base less wages that already bore Social Security tax.",
		Law:     "IRC 1401(a), 1402(b)(1)",
		Records: []string{"fed-self-employment-tax"},
		Inputs: []Input{
			{Name: "netEarnings", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Net earnings from self-employment"},
			{Name: "ssWages", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Social Security wages received as an employee this year"},
		},
		call: func(a []int64) (int64, error) { return SelfEmploymentSocialSecurity(a[0], a[1]) },
	},
	{
		Name: "SelfEmploymentMedicare", Title: "Self-employment tax, Medicare part", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the 2.9% part of self-employment tax, on all net earnings.",
		Law:     "IRC 1401(b)(1)",
		Records: []string{"fed-self-employment-tax"},
		Inputs: []Input{
			{Name: "netEarnings", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Net earnings from self-employment"},
		},
		call: func(a []int64) (int64, error) { return SelfEmploymentMedicare(a[0]) },
	},
}
