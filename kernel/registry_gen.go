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
	{
		Name: "FederalCorporateIncomeTax", Title: "Federal corporate income tax", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the 21% federal income tax on a C corporation's taxable income. Zero for a loss.",
		Law:     "IRC 11(b)",
		Records: []string{"fed-corporate-income-tax"},
		Inputs: []Input{
			{Name: "taxableIncome", Unit: "cents", Min: -1_000_000_000_000, Max: 1_000_000_000_000, Doc: "Taxable income after all deductions, including state income tax"},
		},
		call: func(a []int64) (int64, error) { return FederalCorporateIncomeTax(a[0]) },
	},
	{
		Name: "StockRepurchaseExcise", Title: "Stock buyback excise tax", Jurisdiction: "federal", Category: "excise",
		Unit: "cents", Doc: "the 1% excise tax on a listed corporation's net stock repurchases for the year.",
		Law:     "IRC 4501(a), (c)(3)",
		Records: []string{"fed-stock-buyback-excise"},
		Inputs: []Input{
			{Name: "repurchased", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Value of stock repurchased less value issued in the year (no tax if repurchases total $1 million or less)"},
		},
		call: func(a []int64) (int64, error) { return StockRepurchaseExcise(a[0]) },
	},
	{
		Name: "AccumulatedEarningsTax", Title: "Accumulated earnings tax", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the 20% tax on a C corporation's income retained beyond the reasonable needs of the business.",
		Law:     "IRC 531, 535",
		Records: []string{"fed-accumulated-earnings-tax"},
		Inputs: []Input{
			{Name: "accumulated", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Accumulated taxable income (IRC 535)"},
		},
		call: func(a []int64) (int64, error) { return AccumulatedEarningsTax(a[0]) },
	},
	{
		Name: "PersonalHoldingCompanyTax", Title: "Personal holding company tax", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the 20% tax on undistributed income of a closely held corporation with mostly passive income.",
		Law:     "IRC 541, 545",
		Records: []string{"fed-personal-holding-company-tax"},
		Inputs: []Input{
			{Name: "undistributed", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Undistributed personal holding company income (IRC 545)"},
		},
		call: func(a []int64) (int64, error) { return PersonalHoldingCompanyTax(a[0]) },
	},
	{
		Name: "NetOperatingLossDeduction", Title: "Net operating loss deduction", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the deduction for losses carried forward from years after 2017: the carryforward, limited to 80% of this year's income before the deduction.",
		Law:     "IRC 172(a)(2)(B)",
		Records: []string{"fed-nol-deduction"},
		Inputs: []Input{
			{Name: "income", Unit: "cents", Min: -1_000_000_000_000, Max: 1_000_000_000_000, Doc: "Taxable income before the loss deduction"},
			{Name: "carryforward", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Unused losses from years beginning after 2017"},
		},
		call: func(a []int64) (int64, error) { return NetOperatingLossDeduction(a[0], a[1]) },
	},
	{
		Name: "BusinessInterestAllowed", Title: "Business interest deduction allowed", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "business interest that may be deducted this year: interest income plus 30% of adjusted taxable income plus floor plan interest, at most the interest paid. Small businesses under the gross receipts test are exempt from this limit.",
		Law:     "IRC 163(j)(1)",
		Records: []string{"fed-163j-interest-limit"},
		Inputs: []Input{
			{Name: "interestPaid", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Business interest expense, including amounts carried from earlier years"},
			{Name: "interestIncome", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Business interest income"},
			{Name: "adjustedIncome", Unit: "cents", Min: -1_000_000_000_000, Max: 1_000_000_000_000, Doc: "Adjusted taxable income (before interest, losses, depreciation and amortization)"},
			{Name: "floorPlan", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Floor plan financing interest"},
		},
		call: func(a []int64) (int64, error) { return BusinessInterestAllowed(a[0], a[1], a[2], a[3]) },
	},
	{
		Name: "CorporateCharitableDeduction", Title: "Corporate charitable deduction allowed", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "charitable gifts a corporation may deduct this year: gifts up to 10% of taxable income, less a floor of 1% of taxable income.",
		Law:     "IRC 170(b)(2)(A)",
		Records: []string{"fed-corporate-charitable-limit"},
		Inputs: []Input{
			{Name: "gifts", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Gifts made or carried forward"},
			{Name: "income", Unit: "cents", Min: -1_000_000_000_000, Max: 1_000_000_000_000, Doc: "Taxable income before the charitable deduction"},
		},
		call: func(a []int64) (int64, error) { return CorporateCharitableDeduction(a[0], a[1]) },
	},
	{
		Name: "Section179Allowed", Title: "Section 179 expensing allowed", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the cost of equipment that may be deducted at once under section 179: at most $2,560,000, reduced dollar for dollar by purchases above $4,090,000, and at most the income of the business.",
		Law:     "IRC 179(b)(1)-(3); Rev. Proc. 2025-32, sec. 4.24",
		Records: []string{"fed-section-179"},
		Inputs: []Input{
			{Name: "cost", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Cost of section 179 property placed in service in the year"},
			{Name: "businessIncome", Unit: "cents", Min: -1_000_000_000_000, Max: 1_000_000_000_000, Doc: "Taxable income from active businesses before this deduction"},
		},
		call: func(a []int64) (int64, error) { return Section179Allowed(a[0], a[1]) },
	},
	{
		Name: "IndividualIncomeTax", Title: "Owner's federal income tax", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "regular income tax from the 2026 rate tables on ordinary taxable income, before credits. For sole proprietors, partners and S corporation shareholders. Rounded once, to the nearest cent.",
		Law:     "IRC 1(j)(2); Rev. Proc. 2025-32, sec. 4.01",
		Records: []string{"fed-individual-income-tax"},
		Inputs: []Input{
			{Name: "taxableIncome", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Ordinary taxable income after deductions"},
			{Name: "status", Unit: "choice:Single,Married filing jointly,Head of household,Married filing separately", Min: 0, Max: 3, Doc: "Filing status"},
		},
		call: func(a []int64) (int64, error) { return IndividualIncomeTax(a[0], a[1]) },
	},
	{
		Name: "StandardDeduction", Title: "Standard deduction", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the basic 2026 standard deduction by filing status, without the additional amounts for age or blindness.",
		Law:     "IRC 63(c)(2); Rev. Proc. 2025-32, sec. 4.14",
		Records: []string{"fed-individual-income-tax"},
		Inputs: []Input{
			{Name: "status", Unit: "choice:Single,Married filing jointly,Head of household,Married filing separately", Min: 0, Max: 3, Doc: "Filing status"},
		},
		call: func(a []int64) (int64, error) { return StandardDeduction(a[0]) },
	},
	{
		Name: "QbiDeductionBelowThreshold", Title: "Qualified business income deduction (simple case)", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the owner's 20% deduction for qualified business income when taxable income is at or below the yearly threshold, so that the wage and property limits do not apply: the lesser of 20% of business income and 20% of taxable income less net capital gain, but at least $400 when active business income is $1,000 or more.",
		Law:     "IRC 199A(a), (b)(3)(A), (i)",
		Records: []string{"fed-qbi-deduction"},
		Inputs: []Input{
			{Name: "businessIncome", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Qualified business income from businesses in which the owner takes part"},
			{Name: "taxableIncome", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Taxable income before this deduction"},
			{Name: "capitalGain", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Net capital gain and qualified dividends"},
		},
		call: func(a []int64) (int64, error) { return QbiDeductionBelowThreshold(a[0], a[1], a[2]) },
	},
	{
		Name: "QbiThreshold", Title: "Qualified business income threshold", Jurisdiction: "federal", Category: "income",
		Unit: "cents", Doc: "the 2026 taxable income up to which the simple qualified business income deduction applies.",
		Law:     "IRC 199A(e)(2); Rev. Proc. 2025-32, sec. 4.26",
		Records: []string{"fed-qbi-deduction"},
		Inputs: []Input{
			{Name: "status", Unit: "choice:Single,Married filing jointly,Head of household,Married filing separately", Min: 0, Max: 3, Doc: "Filing status"},
		},
		call: func(a []int64) (int64, error) { return QbiThreshold(a[0]) },
	},
	{
		Name: "AcaAverageEmployees", Title: "Average employees for the ACA size test", Jurisdiction: "federal", Category: "payroll",
		Unit: "count", Doc: "the average number of full-time employees and full-time equivalents over last year, rounded down as the regulation says. At 50 or more the employer must offer health coverage or may owe a payment.",
		Law:     "IRC 4980H(c)(2)(A), (E); 26 CFR 54.4980H-2(b)(1)",
		Records: []string{"fed-aca-4980h"},
		Inputs: []Input{
			{Name: "fullTimeMonths", Unit: "count", Min: 0, Max: 60_000_000, Doc: "Full-time employees (30+ hours a week) added up over the 12 months of last year"},
			{Name: "partTimeHours", Unit: "count", Min: 0, Max: 10_000_000_000, Doc: "Hours worked by all other employees over the 12 months, counting at most 120 hours per person per month"},
		},
		call: func(a []int64) (int64, error) { return AcaAverageEmployees(a[0], a[1]) },
	},
	{
		Name: "AcaPaymentNoCoverage", Title: "ACA payment for not offering coverage", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "the payment for one month in which a large employer did not offer coverage to at least 95% of full-time employees and at least one of them got a premium tax credit: one-twelfth of $3,340 for each full-time employee after the first 30.",
		Law:     "IRC 4980H(a), (c)(1), (c)(2)(D); Rev. Proc. 2025-26",
		Records: []string{"fed-aca-4980h"},
		Inputs: []Input{
			{Name: "fullTime", Unit: "count", Min: 0, Max: 5_000_000, Doc: "Full-time employees in the month"},
		},
		call: func(a []int64) (int64, error) { return AcaPaymentNoCoverage(a[0]) },
	},
	{
		Name: "AcaPaymentInadequateCoverage", Title: "ACA payment for unaffordable or inadequate coverage", Jurisdiction: "federal", Category: "payroll",
		Unit: "cents", Doc: "the payment for one month in which a large employer offered coverage but some full-time employees got a premium tax credit instead: one-twelfth of $5,010 for each of them, never more than the payment for offering no coverage at all.",
		Law:     "IRC 4980H(b); Rev. Proc. 2025-26",
		Records: []string{"fed-aca-4980h"},
		Inputs: []Input{
			{Name: "fullTime", Unit: "count", Min: 0, Max: 5_000_000, Doc: "Full-time employees in the month"},
			{Name: "credited", Unit: "count", Min: 0, Max: 5_000_000, Doc: "Full-time employees who received a premium tax credit that month"},
		},
		call: func(a []int64) (int64, error) { return AcaPaymentInadequateCoverage(a[0], a[1]) },
	},
	{
		Name: "LateDepositPenalty", Title: "Penalty for a late payroll tax deposit", Jurisdiction: "federal", Category: "penalty",
		Unit: "cents", Doc: "the penalty for depositing payroll taxes late: 2% up to 5 days, 5% up to 15 days, 10% after that. The 15% rate after an IRS demand is not included.",
		Law:     "IRC 6656(a), (b)(1)(A)",
		Records: []string{"fed-failure-to-deposit"},
		Inputs: []Input{
			{Name: "deposit", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Amount deposited late"},
			{Name: "daysLate", Unit: "count", Min: 0, Max: 36_500, Doc: "Calendar days late"},
		},
		call: func(a []int64) (int64, error) { return LateDepositPenalty(a[0], a[1]) },
	},
	{
		Name: "FloridaSalesTax", Title: "Florida sales tax with county surtax", Jurisdiction: "florida", Category: "sales",
		Unit: "cents", Doc: "sales tax to collect on one sale: 6% state tax on the whole price plus the county surtax, which on a single item of tangible property applies only to the first $5,000. Rounded once by the statutory algorithm.",
		Law:     "ss. 212.05(1)(a), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)",
		Records: []string{"fl-sales-use-tax", "fl-discretionary-surtax"},
		Inputs: []Input{
			{Name: "price", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Taxable sales price of the item, service or rental"},
			{Name: "surtaxRate", Unit: "rate", Min: 0, Max: 2_500, Doc: "County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%)"},
			{Name: "singleItem", Unit: "flag", Min: 0, Max: 1, Doc: "1 if this is a single item of tangible personal property, so the surtax stops at $5,000; 0 for services, rentals and admissions"},
		},
		call: func(a []int64) (int64, error) { return FloridaSalesTax(a[0], a[1], a[2]) },
	},
	{
		Name: "FloridaSalesTaxStatePart", Title: "State part of the sales tax", Jurisdiction: "florida", Category: "sales",
		Unit: "cents", Doc: "the state's 6% part of the tax on one sale, rounded by the statutory algorithm.",
		Law:     "ss. 212.05(1)(a), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)",
		Records: []string{"fl-sales-use-tax", "fl-discretionary-surtax"},
		Inputs: []Input{
			{Name: "price", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Taxable sales price of the item, service or rental"},
		},
		call: func(a []int64) (int64, error) { return FloridaSalesTaxStatePart(a[0]) },
	},
	{
		Name: "FloridaSalesTaxCountyPart", Title: "County part of the sales tax", Jurisdiction: "florida", Category: "sales",
		Unit: "cents", Doc: "the county surtax part of the tax on one sale: tax collected less the state's part.",
		Law:     "ss. 212.05(1)(a), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)",
		Records: []string{"fl-sales-use-tax", "fl-discretionary-surtax"},
		Inputs: []Input{
			{Name: "price", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Taxable sales price of the item, service or rental"},
			{Name: "surtaxRate", Unit: "rate", Min: 0, Max: 2_500, Doc: "County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%)"},
			{Name: "singleItem", Unit: "flag", Min: 0, Max: 1, Doc: "1 if this is a single item of tangible personal property, so the surtax stops at $5,000; 0 for services, rentals and admissions"},
		},
		call: func(a []int64) (int64, error) { return FloridaSalesTaxCountyPart(a[0], a[1], a[2]) },
	},
	{
		Name: "FloridaCollectionAllowance", Title: "Sales tax collection allowance", Jurisdiction: "florida", Category: "sales",
		Unit: "cents", Doc: "the discount a dealer keeps for filing and paying electronically and on time: 2.5% of the first $1,200 of tax due in the period.",
		Law:     "s. 212.12(1)(a), Fla. Stat. (2026)",
		Records: []string{"fl-sales-collection-allowance"},
		Inputs: []Input{
			{Name: "taxDue", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Sales tax due for the reporting period"},
		},
		call: func(a []int64) (int64, error) { return FloridaCollectionAllowance(a[0]) },
	},
	{
		Name: "FloridaApportionmentFraction", Title: "Florida apportionment fraction", Jurisdiction: "florida", Category: "income",
		Unit: "fraction", Doc: "the share of a multistate corporation's income taxed by Florida, to six decimals (1,000,000 is 100%): sales factor 50%, property 25%, payroll 25%, reweighted when a factor does not exist.",
		Law:     "s. 220.15(1), Fla. Stat. (2026); Form F-1120 instructions, Schedule III-A",
		Records: []string{"fl-corporate-income-tax"},
		Inputs: []Input{
			{Name: "salesFl", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Sales in Florida"},
			{Name: "salesAll", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Sales everywhere"},
			{Name: "propertyFl", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Average property owned or rented (at 8 times rent) in Florida"},
			{Name: "propertyAll", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Average property everywhere"},
			{Name: "payrollFl", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Compensation paid in Florida"},
			{Name: "payrollAll", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Compensation paid everywhere"},
		},
		call: func(a []int64) (int64, error) {
			return FloridaApportionmentFraction(a[0], a[1], a[2], a[3], a[4], a[5])
		},
	},
	{
		Name: "FloridaCorporateIncomeTax", Title: "Florida corporate income tax", Jurisdiction: "florida", Category: "income",
		Unit: "cents", Doc: "the 5.5% Florida corporate income tax on adjusted federal income apportioned to Florida, after the $50,000 exemption. Zero for a loss.",
		Law:     "ss. 220.11(2), 220.1105(5), 220.12, 220.14, Fla. Stat. (2026)",
		Records: []string{"fl-corporate-income-tax"},
		Inputs: []Input{
			{Name: "income", Unit: "cents", Min: -1_000_000_000_000, Max: 1_000_000_000_000, Doc: "Adjusted federal income: federal taxable income with Florida additions (including Florida tax deducted) and subtractions"},
			{Name: "fraction", Unit: "fraction", Min: 0, Max: 1_000_000, Doc: "Apportionment fraction to six decimals; 1,000,000 for a corporation doing business only in Florida"},
		},
		call: func(a []int64) (int64, error) { return FloridaCorporateIncomeTax(a[0], a[1]) },
	},
	{
		Name: "FloridaReemploymentTax", Title: "Florida reemployment tax", Jurisdiction: "florida", Category: "payroll",
		Unit: "cents", Doc: "the employer's Florida reemployment (unemployment) tax on one paycheck: the employer's assigned rate on the first $7,000 paid to each employee in the year.",
		Law:     "ss. 443.1217(2), 443.131(1)-(3), Fla. Stat. (2026)",
		Records: []string{"fl-reemployment-tax"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Gross wages in this paycheck"},
			{Name: "ytdWages", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Wages already paid to this employee this year by this employer"},
			{Name: "rate", Unit: "rate", Min: 100, Max: 6_400, Doc: "Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan)"},
		},
		call: func(a []int64) (int64, error) { return FloridaReemploymentTax(a[0], a[1], a[2]) },
	},
	{
		Name: "FloridaReemploymentTaxNewEmployer", Title: "Florida reemployment tax, new employer", Jurisdiction: "florida", Category: "payroll",
		Unit: "cents", Doc: "Florida reemployment tax on one paycheck at the 2.7% initial rate that applies until an employer has enough history for an experience rate.",
		Law:     "ss. 443.1217(2), 443.131(1)-(3), Fla. Stat. (2026)",
		Records: []string{"fl-reemployment-tax"},
		Inputs: []Input{
			{Name: "wages", Unit: "cents", Min: 0, Max: 10_000_000_000, Doc: "Gross wages in this paycheck"},
			{Name: "ytdWages", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Wages already paid to this employee this year by this employer"},
		},
		call: func(a []int64) (int64, error) { return FloridaReemploymentTaxNewEmployer(a[0], a[1]) },
	},
	{
		Name: "FloridaDeedTax", Title: "Documentary stamp tax on a deed (outside Miami-Dade)", Jurisdiction: "florida", Category: "transfer",
		Unit: "cents", Doc: "documentary stamp tax on a deed in any county except Miami-Dade: 70 cents for each $100 of consideration or fraction of it.",
		Law:     "s. 201.02(1)(a), Fla. Stat. (2026)",
		Records: []string{"fl-documentary-stamp-deeds"},
		Inputs: []Input{
			{Name: "consideration", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Price paid, including any mortgage on the property"},
		},
		call: func(a []int64) (int64, error) { return FloridaDeedTax(a[0]) },
	},
	{
		Name: "FloridaMortgageStampTax", Title: "Documentary stamp tax on a recorded mortgage", Jurisdiction: "florida", Category: "transfer",
		Unit: "cents", Doc: "documentary stamp tax on a mortgage or other recorded lien: 35 cents for each $100 of debt or fraction of it, with no maximum.",
		Law:     "s. 201.08(1)(b), Fla. Stat. (2026)",
		Records: []string{"fl-documentary-stamp-notes"},
		Inputs: []Input{
			{Name: "debt", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Amount secured"},
		},
		call: func(a []int64) (int64, error) { return FloridaMortgageStampTax(a[0]) },
	},
	{
		Name: "FloridaNoteStampTax", Title: "Documentary stamp tax on an unsecured note", Jurisdiction: "florida", Category: "transfer",
		Unit: "cents", Doc: "documentary stamp tax on a promissory note not secured by Florida real estate: 35 cents for each $100 or fraction, at most $2,450.",
		Law:     "s. 201.08(1)(a), Fla. Stat. (2026)",
		Records: []string{"fl-documentary-stamp-notes"},
		Inputs: []Input{
			{Name: "debt", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Face amount of the note"},
		},
		call: func(a []int64) (int64, error) { return FloridaNoteStampTax(a[0]) },
	},
	{
		Name: "FloridaIntangibleTax", Title: "Nonrecurring intangible tax on a mortgage", Jurisdiction: "florida", Category: "transfer",
		Unit: "cents", Doc: "the one-time 2-mill (0.2%) tax on new debt secured by Florida real estate.",
		Law:     "s. 199.133(1), Fla. Stat. (2026)",
		Records: []string{"fl-nonrecurring-intangible-tax"},
		Inputs: []Input{
			{Name: "debt", Unit: "cents", Min: 0, Max: 1_000_000_000_000, Doc: "Amount secured by Florida real property"},
		},
		call: func(a []int64) (int64, error) { return FloridaIntangibleTax(a[0]) },
	},
}
