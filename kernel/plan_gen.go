// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// PaycheckPlan holds the inputs of the plan for what happens to one paycheck: the taxes withheld from
// it, take-home pay, and what the employer's own taxes on it come to.
type PaycheckPlan struct {
	Wages       int64 // Gross pay of this paycheck
	Periods     int64 // Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly
	Status      int64 // Filing status, Form W-4 Step 1(c): 0 Single or married filing separately, 1 Married filing jointly, 2 Head of household
	Box         int64 // 1 if the box in Form W-4 Step 2 is checked
	OtherIncome int64 // Form W-4 Step 4(a), other income, per year
	Deductions  int64 // Form W-4 Step 4(b), deductions, per year
	Credits     int64 // Form W-4 Step 3, dependents and credits, per year
	Extra       int64 // Form W-4 Step 4(c), extra withholding each pay period
	YtdWages    int64 // Wages already paid to this employee this year by this employer
	Rate        int64 // Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan)
}

// PaycheckAnswer holds the named results of PaycheckPlan.
type PaycheckAnswer struct {
	Answer
	Withheld     int64
	Net          int64
	EmployerTax  int64
	EmployerCost int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p PaycheckPlan) Run() (*PaycheckAnswer, error) {
	wages := p.Wages
	periods := p.Periods
	status := p.Status
	box := p.Box
	otherIncome := p.OtherIncome
	deductions := p.Deductions
	credits := p.Credits
	extra := p.Extra
	ytdWages := p.YtdWages
	rate := p.Rate
	if wages < 0 || wages > 10_000_000_000 {
		return nil, &RangeError{"Paycheck", "wages", wages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return nil, &RangeError{"Paycheck", "periods", periods, 1, 366}
	}
	if status < 0 || status > 2 {
		return nil, &RangeError{"Paycheck", "status", status, 0, 2}
	}
	if box < 0 || box > 1 {
		return nil, &RangeError{"Paycheck", "box", box, 0, 1}
	}
	if otherIncome < 0 || otherIncome > 10_000_000_000 {
		return nil, &RangeError{"Paycheck", "otherIncome", otherIncome, 0, 10_000_000_000}
	}
	if deductions < 0 || deductions > 10_000_000_000 {
		return nil, &RangeError{"Paycheck", "deductions", deductions, 0, 10_000_000_000}
	}
	if credits < 0 || credits > 10_000_000_000 {
		return nil, &RangeError{"Paycheck", "credits", credits, 0, 10_000_000_000}
	}
	if extra < 0 || extra > 10_000_000_000 {
		return nil, &RangeError{"Paycheck", "extra", extra, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return nil, &RangeError{"Paycheck", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	if rate < 100 || rate > 6_400 {
		return nil, &RangeError{"Paycheck", "rate", rate, 100, 6_400}
	}
	a := Answer{plan: paycheckSteps}
	var incomeTax int64 = federalIncomeTaxWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra, 0)
	a.tax(0, incomeTax, wages, wages, periods, status, box, otherIncome, deductions, credits, extra, 0)
	var socialSecurity int64 = socialSecurityEmployee(wages, ytdWages)
	a.tax(1, socialSecurity, wages, wages, ytdWages)
	var medicare int64 = medicareEmployee(wages)
	a.tax(2, medicare, wages, wages)
	var additionalMedicare int64 = additionalMedicareWithheld(wages, ytdWages)
	a.tax(3, additionalMedicare, wages, wages, ytdWages)
	var employerSocialSecurity int64 = socialSecurityEmployer(wages, ytdWages)
	a.tax(4, employerSocialSecurity, wages, wages, ytdWages)
	var employerMedicare int64 = medicareEmployer(wages)
	a.tax(5, employerMedicare, wages, wages)
	var futa int64 = futaTax(wages, ytdWages, 0)
	a.tax(6, futa, wages, wages, ytdWages, 0)
	var reemployment int64 = floridaReemploymentTax(wages, ytdWages, rate)
	a.tax(7, reemployment, wages, wages, ytdWages, rate)
	var withheld int64 = incomeTax + socialSecurity + medicare + additionalMedicare
	var net int64 = netPay(wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages, 0, 0, 0)
	var employerTax int64 = employerSocialSecurity + employerMedicare + futa + reemployment
	var employerCost int64 = wages + employerTax
	a.Values = []int64{wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages, rate, incomeTax, socialSecurity, medicare, additionalMedicare, employerSocialSecurity, employerMedicare, futa, reemployment, withheld, net, employerTax, employerCost}
	return &PaycheckAnswer{a, withheld, net, employerTax, employerCost}, nil
}

var paycheckSteps = []planStep{
	{ID: "incomeTax", Shown: "tax", Label: "Federal income tax", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Period: "paycheck", Rule: "FederalIncomeTaxWithheld", Settles: "paycheck", PeriodLaw: "IRC 3402(a)(1)"},
	{ID: "socialSecurity", Shown: "tax", Label: "Social Security", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Period: "paycheck", Rule: "SocialSecurityEmployee", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "medicare", Shown: "tax", Label: "Medicare", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Period: "paycheck", Rule: "MedicareEmployee", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "additionalMedicare", Shown: "tax", Label: "Additional Medicare Tax", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Period: "paycheck", Rule: "AdditionalMedicareWithheld", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "employerSocialSecurity", Shown: "tax", Label: "Social Security, employer share", Government: "federal", PaidBy: "business", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "An estimate: this tax is settled on the quarterly return, for all employees together.", Period: "paycheck", Rule: "SocialSecurityEmployer", Settles: "quarter", PeriodLaw: "Instructions for Form 941 (2026), Who Must File Form 941", Estimate: true},
	{ID: "employerMedicare", Shown: "tax", Label: "Medicare, employer share", Government: "federal", PaidBy: "business", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "An estimate: this tax is settled on the quarterly return, for all employees together.", Period: "paycheck", Rule: "MedicareEmployer", Settles: "quarter", PeriodLaw: "Instructions for Form 941 (2026), Who Must File Form 941", Estimate: true},
	{ID: "futa", Shown: "tax", Label: "Federal unemployment tax (FUTA)", Government: "federal", PaidBy: "business", Form: "Form 940", Due: "January 31; deposit quarterly once more than $500 is owed", Note: "An estimate: this tax is settled once a year, for all employees together. Assumes Florida reemployment tax is paid on time, which gives the full credit.", Period: "paycheck", Rule: "FutaTax", Settles: "year", PeriodLaw: "IRC 3301", Estimate: true},
	{ID: "reemployment", Shown: "tax", Label: "Florida reemployment tax", Government: "florida", PaidBy: "business", Form: "Form RT-6", Due: "The last day of the month after each quarter", Note: "An estimate: this tax is settled on the quarterly return, for all employees together.", Period: "paycheck", Rule: "FloridaReemploymentTax", Settles: "quarter", PeriodLaw: "s. 443.131(1), Fla. Stat. (2026)", Estimate: true},
	{ID: "withheld", Shown: "hidden", Period: "paycheck"},
	{ID: "net", Shown: "hidden", Period: "paycheck", Rule: "NetPay", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "employerTax", Shown: "hidden", Period: "paycheck", Estimate: true},
	{ID: "employerCost", Shown: "hidden", Period: "paycheck", Estimate: true},
}

// SalePlaceNotStated is the value of SalePlan.Place when the user did not say. The plan refuses it if
// a tax depends on the answer.
const SalePlaceNotStated = 4

// SalePlan holds the inputs of the plan for the taxes to add to the price of one sale in Miami-Dade
// County.
type SalePlan struct {
	Kind            int64 // What is sold: 0 One item of goods, 1 Taxable service or admission, 2 Room for six months or less, 3 Prepared food and drink, 4 Boat
	Price           int64 // Price before taxes
	Place           int64 // Where the sale takes place; needed for rooms and food: 0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside, 4 Not stated
	Exempt          int64 // Is the customer or the item exempt, or did the customer give a resale certificate?: 0 No, 1 Yes
	InHotel         int64 // Is the food sold in a hotel or motel?: 0 No, 1 Yes
	ServesAlcohol   int64 // Is the seller licensed to serve alcohol on the premises?: 0 No, 1 Yes
	RevenueLastYear int64 // Gross revenue of the establishment in the previous calendar year
	FoodPeriod      int64 // Which collection period applies to this sale? Annual changes take effect February 1. Skip the first review if open fewer than 45 days at year-end.: 0 Annual test in force from February 1, 1 January with prior exemption, 2 January with prior collection, 3 First 45 days of business, 4 After day 45 and exempt under the projection, 5 After day 45 and continuing collection
}

// SaleAnswer holds the named results of SalePlan.
type SaleAnswer struct {
	Answer
	Tax       int64
	Total     int64
	CashTotal int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p SalePlan) Run() (*SaleAnswer, error) {
	kind := p.Kind
	price := p.Price
	place := p.Place
	exempt := p.Exempt
	inHotel := p.InHotel
	servesAlcohol := p.ServesAlcohol
	revenueLastYear := p.RevenueLastYear
	foodPeriod := p.FoodPeriod
	if kind < 0 || kind > 4 {
		return nil, &RangeError{"Sale", "kind", kind, 0, 4}
	}
	if price < 0 || price > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "price", price, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 4 {
		return nil, &RangeError{"Sale", "place", place, 0, 4}
	}
	if exempt < 0 || exempt > 1 {
		return nil, &RangeError{"Sale", "exempt", exempt, 0, 1}
	}
	if inHotel < 0 || inHotel > 1 {
		return nil, &RangeError{"Sale", "inHotel", inHotel, 0, 1}
	}
	if servesAlcohol < 0 || servesAlcohol > 1 {
		return nil, &RangeError{"Sale", "servesAlcohol", servesAlcohol, 0, 1}
	}
	if revenueLastYear < 0 || revenueLastYear > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "revenueLastYear", revenueLastYear, 0, 1_000_000_000_000}
	}
	if foodPeriod < 0 || foodPeriod > 5 {
		return nil, &RangeError{"Sale", "foodPeriod", foodPeriod, 0, 5}
	}
	a := Answer{plan: saleSteps}
	var zone int64
	if exempt == 0 && kind >= 2 && kind <= 3 {
		zone = place
		if zone < 0 || zone > 3 {
			return nil, &RangeError{"Sale", "zone", zone, 0, 3}
		}
	}
	var oneItem int64
	if kind == 0 {
		oneItem = 1
	}
	var salesStateTax int64
	if exempt == 0 && kind <= 3 {
		salesStateTax = floridaSalesTaxStatePart(price)
		a.tax(2, salesStateTax, price, price)
	}
	var salesCountyTax int64
	if exempt == 0 && kind <= 3 {
		salesCountyTax = miamiDadeSalesTaxCountyPart(price, oneItem)
		a.tax(3, salesCountyTax, price, price, oneItem)
	}
	var boatTax int64
	if exempt == 0 && kind == 4 {
		boatTax = miamiDadeBoatTax(price)
		a.tax(4, boatTax, price, price)
	}
	var roomTourist int64
	if exempt == 0 && kind == 2 && zone == 0 {
		roomTourist = touristDevelopmentTax(price, zone)
		a.tax(5, roomTourist, price, price, zone)
	}
	var roomSports int64
	if exempt == 0 && kind == 2 && zone == 0 {
		roomSports = professionalSportsTax(price, zone)
		a.tax(6, roomSports, price, price, zone)
	}
	var roomConvention int64
	if exempt == 0 && kind == 2 && zone <= 1 {
		roomConvention = conventionDevelopmentTax(price, zone)
		a.tax(7, roomConvention, price, price, zone)
	}
	var roomMiamiBeach int64
	if exempt == 0 && kind == 2 && zone == 1 {
		roomMiamiBeach = miamiBeachResortTaxRooms(price)
		a.tax(8, roomMiamiBeach, price, price)
	}
	var roomBalHarbour int64
	if exempt == 0 && kind == 2 && zone == 2 {
		roomBalHarbour = balHarbourResortTaxRooms(price)
		a.tax(9, roomBalHarbour, price, price)
	}
	var roomSurfside int64
	if exempt == 0 && kind == 2 && zone == 3 {
		roomSurfside = surfsideResortTaxRooms(price)
		a.tax(10, roomSurfside, price, price)
	}
	var foodHotel int64
	if exempt == 0 && kind == 3 && zone == 0 && inHotel == 1 {
		foodHotel = hotelFoodBeverageTax(price, zone)
		a.tax(11, foodHotel, price, price, zone)
	}
	var foodHomeless int64
	if exempt == 0 && kind == 3 && zone == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodHomeless = homelessDomesticViolenceTax(price, revenueLastYear, zone, foodPeriod)
		a.tax(12, foodHomeless, price, price, revenueLastYear, zone, foodPeriod)
	}
	var foodMiamiBeach int64
	if exempt == 0 && kind == 3 && zone == 1 {
		foodMiamiBeach = miamiBeachResortTaxFood(price)
		a.tax(13, foodMiamiBeach, price, price)
	}
	var foodBalHarbour int64
	if exempt == 0 && kind == 3 && zone == 2 {
		foodBalHarbour = balHarbourResortTaxFood(price)
		a.tax(14, foodBalHarbour, price, price)
	}
	var foodSurfside int64
	if exempt == 0 && kind == 3 && zone == 3 {
		foodSurfside = surfsideResortTaxFood(price)
		a.tax(15, foodSurfside, price, price)
	}
	var tax int64 = salesStateTax + salesCountyTax + boatTax + roomTourist + roomSports + roomConvention + roomMiamiBeach + roomBalHarbour + roomSurfside + foodHotel + foodHomeless + foodMiamiBeach + foodBalHarbour + foodSurfside
	var total int64 = price + tax
	if total < 0 || total > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "total", total, 0, 1_000_000_000_000}
	}
	var cash int64 = floridaCashTotal(total)
	a.Values = []int64{kind, price, place, exempt, inHotel, servesAlcohol, revenueLastYear, foodPeriod, zone, oneItem, salesStateTax, salesCountyTax, boatTax, roomTourist, roomSports, roomConvention, roomMiamiBeach, roomBalHarbour, roomSurfside, foodHotel, foodHomeless, foodMiamiBeach, foodBalHarbour, foodSurfside, tax, total, cash}
	return &SaleAnswer{a, tax, total, cash}, nil
}

var saleSteps = []planStep{
	{ID: "zone", Shown: "hidden", Period: "sale"},
	{ID: "oneItem", Shown: "hidden", Period: "sale"},
	{ID: "salesStateTax", Shown: "tax", Label: "Florida sales tax", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Period: "sale", Rule: "FloridaSalesTaxStatePart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "salesCountyTax", Shown: "tax", Label: "Miami-Dade sales surtax", Government: "miami-dade", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Collected by the state on the same return.", Period: "sale", Rule: "MiamiDadeSalesTaxCountyPart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "boatTax", Shown: "tax", Label: "Florida and Miami-Dade tax on a boat", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "The tax on one boat, with the county surtax, stops at $18,000.", Period: "sale", Rule: "MiamiDadeBoatTax", Settles: "sale", PeriodLaw: "s. 212.05(5), Fla. Stat. (2026)"},
	{ID: "roomTourist", Shown: "tax", Label: "Tourist development tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "TouristDevelopmentTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomSports", Shown: "tax", Label: "Professional sports facility tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "ProfessionalSportsTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomConvention", Shown: "tax", Label: "Convention development tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "ConventionDevelopmentTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomMiamiBeach", Shown: "tax", Label: "Miami Beach resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "MiamiBeachResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomBalHarbour", Shown: "tax", Label: "Bal Harbour resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "BalHarbourResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomSurfside", Shown: "tax", Label: "Surfside resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 30th of the month after the sale", Period: "sale", Rule: "SurfsideResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "foodHotel", Shown: "tax", Label: "Hotel food and drink tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "HotelFoodBeverageTax", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "foodHomeless", Shown: "taxIfDue", Label: "Homeless and domestic violence tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Note: "The establishment serves alcohol and must collect for this period.", Period: "sale", Rule: "HomelessDomesticViolenceTax", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "foodMiamiBeach", Shown: "tax", Label: "Miami Beach resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "MiamiBeachResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "foodBalHarbour", Shown: "tax", Label: "Bal Harbour resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "BalHarbourResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "foodSurfside", Shown: "tax", Label: "Surfside resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 30th of the month after the sale", Period: "sale", Rule: "SurfsideResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "tax", Shown: "hidden", Period: "sale"},
	{ID: "total", Shown: "hidden", Period: "sale"},
	{ID: "cash", Shown: "hidden", Period: "sale", Rule: "FloridaCashTotal", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
}

// ClosingPlan holds the inputs of the plan for the taxes when real property in Miami-Dade County
// changes hands, with or without a loan.
type ClosingPlan struct {
	Price              int64 // Price paid, including any mortgage on the property
	Mortgage           int64 // Debt secured by the property
	SingleFamily       int64 // Does only a single-family home change hands (a house, condominium or cooperative unit)?: 0 No, 1 Yes
	ForeignSeller      int64 // Is the seller a foreign person?: 0 No, 1 Yes
	BuyerWillLiveThere int64 // Will the buyer use the property as a residence?: 0 No, 1 Yes
}

// ClosingAnswer holds the named results of ClosingPlan.
type ClosingAnswer struct {
	Answer
	Total    int64
	Withheld int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p ClosingPlan) Run() (*ClosingAnswer, error) {
	price := p.Price
	mortgage := p.Mortgage
	singleFamily := p.SingleFamily
	foreignSeller := p.ForeignSeller
	buyerWillLiveThere := p.BuyerWillLiveThere
	if price < 0 || price > 1_000_000_000_000 {
		return nil, &RangeError{"Closing", "price", price, 0, 1_000_000_000_000}
	}
	if mortgage < 0 || mortgage > 1_000_000_000_000 {
		return nil, &RangeError{"Closing", "mortgage", mortgage, 0, 1_000_000_000_000}
	}
	if singleFamily < 0 || singleFamily > 1 {
		return nil, &RangeError{"Closing", "singleFamily", singleFamily, 0, 1}
	}
	if foreignSeller < 0 || foreignSeller > 1 {
		return nil, &RangeError{"Closing", "foreignSeller", foreignSeller, 0, 1}
	}
	if buyerWillLiveThere < 0 || buyerWillLiveThere > 1 {
		return nil, &RangeError{"Closing", "buyerWillLiveThere", buyerWillLiveThere, 0, 1}
	}
	a := Answer{plan: closingSteps}
	var deedTax int64 = miamiDadeDeedStateTax(price)
	a.tax(0, deedTax, price, price)
	var deedSurtax int64
	if singleFamily == 0 {
		deedSurtax = miamiDadeDeedSurtax(price)
		a.tax(1, deedSurtax, price, price)
	}
	var mortgageTax int64
	if mortgage != 0 {
		mortgageTax = floridaMortgageStampTax(mortgage, 0)
		a.tax(2, mortgageTax, mortgage, mortgage, 0)
	}
	var intangibleTax int64
	if mortgage != 0 {
		intangibleTax = floridaIntangibleTax(mortgage, 0, mortgage, 0)
		a.tax(3, intangibleTax, mortgage, mortgage, 0, mortgage, 0)
	}
	var sellerTax int64
	if foreignSeller == 1 {
		sellerTax = foreignSellerWithholding(price, buyerWillLiveThere)
		a.tax(4, sellerTax, price, price, buyerWillLiveThere)
	}
	var total int64 = deedTax + deedSurtax + mortgageTax + intangibleTax
	var withheld int64 = sellerTax
	a.Values = []int64{price, mortgage, singleFamily, foreignSeller, buyerWillLiveThere, deedTax, deedSurtax, mortgageTax, intangibleTax, sellerTax, total, withheld}
	return &ClosingAnswer{a, total, withheld}, nil
}

var closingSteps = []planStep{
	{ID: "deedTax", Shown: "tax", Label: "State stamp tax on the deed", Government: "florida", PaidBy: "business", Form: "Form DR-219", Due: "When the document is recorded", Period: "document", Rule: "MiamiDadeDeedStateTax", Settles: "document", PeriodLaw: "s. 201.02(1)(a), Fla. Stat. (2026)"},
	{ID: "deedSurtax", Shown: "tax", Label: "County surtax on the deed", Government: "miami-dade", PaidBy: "business", Form: "Form DR-219", Due: "When the document is recorded", Period: "document", Rule: "MiamiDadeDeedSurtax", Settles: "document", PeriodLaw: "s. 201.02(1)(a), Fla. Stat. (2026)"},
	{ID: "mortgageTax", Shown: "tax", Label: "Stamp tax on the mortgage", Government: "florida", PaidBy: "business", Form: "None; the county clerk collects it", Due: "When the document is recorded", Period: "document", Rule: "FloridaMortgageStampTax", Settles: "document", PeriodLaw: "s. 201.08(1)(b), Fla. Stat. (2026)"},
	{ID: "intangibleTax", Shown: "tax", Label: "Intangible tax on the mortgage", Government: "florida", PaidBy: "business", Form: "None; the county clerk collects it", Due: "When the document is recorded", Period: "document", Rule: "FloridaIntangibleTax", Settles: "document", PeriodLaw: "s. 199.133(1), Fla. Stat. (2026)"},
	{ID: "sellerTax", Shown: "tax", Label: "Withheld from the foreign seller", Government: "federal", PaidBy: "seller", Form: "Forms 8288 and 8288-A", Due: "The 20th day after the transfer", Note: "The buyer keeps this part of the price and pays it to the IRS. It is an advance on the seller's own tax.", Period: "document", Rule: "ForeignSellerWithholding", Settles: "document", PeriodLaw: "IRC 1445(a)"},
	{ID: "total", Shown: "hidden", Period: "document"},
	{ID: "withheld", Shown: "hidden", Period: "document"},
}

// PropertyBillAreaNotStated is the value of PropertyBillPlan.Area when the user did not say. The plan
// refuses it if a tax depends on the answer.
const PropertyBillAreaNotStated = 38

// PropertyBillPlan holds the inputs of the plan for the property tax bill for one year, before the
// discount for paying early.
type PropertyBillPlan struct {
	Value int64 // Taxable value of the property
	Area  int64 // Row of the Property Appraiser's millage chart for the property
}

// PropertyBillAnswer holds the named results of PropertyBillPlan.
type PropertyBillAnswer struct {
	Answer
	Total int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p PropertyBillPlan) Run() (*PropertyBillAnswer, error) {
	value := p.Value
	area := p.Area
	if value < 0 || value > 1_000_000_000_000 {
		return nil, &RangeError{"PropertyBill", "value", value, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 38 {
		return nil, &RangeError{"PropertyBill", "area", area, 0, 38}
	}
	a := Answer{plan: propertyBillSteps}
	var row int64 = area
	if row < 0 || row > 37 {
		return nil, &RangeError{"PropertyBill", "row", row, 0, 37}
	}
	var billSchools int64 = propertyTaxSchools2026(value)
	a.tax(1, billSchools, value, value)
	var billCounty int64 = propertyTaxCounty2026(value, row)
	a.tax(2, billCounty, value, value, row)
	var billCity int64 = propertyTaxCity2026(value, row)
	a.tax(3, billCity, value, value, row)
	var billRegional int64 = propertyTaxRegional2026(value)
	a.tax(4, billRegional, value, value)
	var total int64 = billSchools + billCounty + billCity + billRegional
	a.Values = []int64{value, area, row, billSchools, billCounty, billCity, billRegional, total}
	return &PropertyBillAnswer{a, total}, nil
}

var propertyBillSteps = []planStep{
	{ID: "row", Shown: "hidden", Period: "bill"},
	{ID: "billSchools", Shown: "tax", Label: "Property tax on the property: schools", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxSchools2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "billCounty", Shown: "tax", Label: "Property tax on the property: county", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxCounty2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "billCity", Shown: "tax", Label: "Property tax on the property: city or unincorporated area", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxCity2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "billRegional", Shown: "tax", Label: "Property tax on the property: regional districts", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxRegional2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "total", Shown: "hidden", Period: "bill"},
}

// PayrollYearPlan holds the inputs of the plan for the payroll taxes of one year for groups of
// employees who are paid the same on every payday, as the quarterly and yearly returns settle them.
type PayrollYearPlan struct {
	Rate int64 // Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan)
	// Groups may be empty.
	Groups []PayrollYearRow
}

// PayrollYearRow is one entry of PayrollYearPlan.Groups.
type PayrollYearRow struct {
	Employees   int64 // Number of employees in the group
	AnnualWages int64 // One employee's pay for the year
	Periods     int64 // Pay periods in the year (26 = every two weeks)
	Status      int64 // Filing status, Form W-4 Step 1(c): 0 Single or married filing separately, 1 Married filing jointly, 2 Head of household
	Box         int64 // 1 if the box in Form W-4 Step 2 is checked
	OtherIncome int64 // Form W-4 Step 4(a), other income, per year
	Deductions  int64 // Form W-4 Step 4(b), deductions, per year
	Credits     int64 // Form W-4 Step 3, dependents and credits, per year
	Extra       int64 // Form W-4 Step 4(c), extra withholding each pay period
}

// PayrollYearAnswer holds the named results of PayrollYearPlan.
type PayrollYearAnswer struct {
	Answer
	Wages       int64
	Withheld    int64
	EmployerTax int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p PayrollYearPlan) Run() (*PayrollYearAnswer, error) {
	rate := p.Rate
	if rate < 0 || rate > 6_400 {
		return nil, &RangeError{"PayrollYear", "rate", rate, 0, 6_400}
	}
	var people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4 int64
	for _, r := range p.Groups {
		employees := r.Employees
		annualWages := r.AnnualWages
		periods := r.Periods
		status := r.Status
		box := r.Box
		otherIncome := r.OtherIncome
		deductions := r.Deductions
		credits := r.Credits
		extra := r.Extra
		if employees < 0 || employees > 100_000 {
			return nil, &RangeError{"PayrollYear", "employees", employees, 0, 100_000}
		}
		if annualWages < 0 || annualWages > 10_000_000_000 {
			return nil, &RangeError{"PayrollYear", "annualWages", annualWages, 0, 10_000_000_000}
		}
		if periods < 1 || periods > 366 {
			return nil, &RangeError{"PayrollYear", "periods", periods, 1, 366}
		}
		if status < 0 || status > 2 {
			return nil, &RangeError{"PayrollYear", "status", status, 0, 2}
		}
		if box < 0 || box > 1 {
			return nil, &RangeError{"PayrollYear", "box", box, 0, 1}
		}
		if otherIncome < 0 || otherIncome > 10_000_000_000 {
			return nil, &RangeError{"PayrollYear", "otherIncome", otherIncome, 0, 10_000_000_000}
		}
		if deductions < 0 || deductions > 10_000_000_000 {
			return nil, &RangeError{"PayrollYear", "deductions", deductions, 0, 10_000_000_000}
		}
		if credits < 0 || credits > 10_000_000_000 {
			return nil, &RangeError{"PayrollYear", "credits", credits, 0, 10_000_000_000}
		}
		if extra < 0 || extra > 10_000_000_000 {
			return nil, &RangeError{"PayrollYear", "extra", extra, 0, 10_000_000_000}
		}
		var peopleEach int64 = 1
		if peopleEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "peopleEach", peopleEach, 0, 1_000_000_000_000}
		}
		people += employees * peopleEach
		if people > 5_000_000 {
			return nil, &RangeError{"PayrollYear", "people", people, 0, 5_000_000}
		}
		var totalWagesEach int64 = annualWages
		if totalWagesEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "totalWagesEach", totalWagesEach, 0, 1_000_000_000_000}
		}
		totalWages += employees * totalWagesEach
		if totalWages > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "totalWages", totalWages, 0, 1_000_000_000_000_000}
		}
		var incomeTaxTotalEach int64 = yearIncomeTaxWithheld(annualWages, periods, status, box, otherIncome, deductions, credits, extra)
		if incomeTaxTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "incomeTaxTotalEach", incomeTaxTotalEach, 0, 1_000_000_000_000}
		}
		incomeTaxTotal += employees * incomeTaxTotalEach
		if incomeTaxTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "incomeTaxTotal", incomeTaxTotal, 0, 1_000_000_000_000_000}
		}
		var socialSecurityTotalEach int64 = yearSocialSecurityWithheld(annualWages, periods)
		if socialSecurityTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "socialSecurityTotalEach", socialSecurityTotalEach, 0, 1_000_000_000_000}
		}
		socialSecurityTotal += employees * socialSecurityTotalEach
		if socialSecurityTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "socialSecurityTotal", socialSecurityTotal, 0, 1_000_000_000_000_000}
		}
		var medicareTotalEach int64 = yearMedicareWithheld(annualWages, periods)
		if medicareTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "medicareTotalEach", medicareTotalEach, 0, 1_000_000_000_000}
		}
		medicareTotal += employees * medicareTotalEach
		if medicareTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "medicareTotal", medicareTotal, 0, 1_000_000_000_000_000}
		}
		var additionalMedicareTotalEach int64 = yearAdditionalMedicareWithheld(annualWages, periods)
		if additionalMedicareTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "additionalMedicareTotalEach", additionalMedicareTotalEach, 0, 1_000_000_000_000}
		}
		additionalMedicareTotal += employees * additionalMedicareTotalEach
		if additionalMedicareTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "additionalMedicareTotal", additionalMedicareTotal, 0, 1_000_000_000_000_000}
		}
		var ssWages1Each int64 = quarterSocialSecurityWages(annualWages, periods, 0)
		if ssWages1Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages1Each", ssWages1Each, 0, 1_000_000_000_000}
		}
		ssWages1 += employees * ssWages1Each
		if ssWages1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages1", ssWages1, 0, 1_000_000_000_000_000}
		}
		var ssWages2Each int64 = quarterSocialSecurityWages(annualWages, periods, 1)
		if ssWages2Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages2Each", ssWages2Each, 0, 1_000_000_000_000}
		}
		ssWages2 += employees * ssWages2Each
		if ssWages2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages2", ssWages2, 0, 1_000_000_000_000_000}
		}
		var ssWages3Each int64 = quarterSocialSecurityWages(annualWages, periods, 2)
		if ssWages3Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages3Each", ssWages3Each, 0, 1_000_000_000_000}
		}
		ssWages3 += employees * ssWages3Each
		if ssWages3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages3", ssWages3, 0, 1_000_000_000_000_000}
		}
		var ssWages4Each int64 = quarterSocialSecurityWages(annualWages, periods, 3)
		if ssWages4Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages4Each", ssWages4Each, 0, 1_000_000_000_000}
		}
		ssWages4 += employees * ssWages4Each
		if ssWages4 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages4", ssWages4, 0, 1_000_000_000_000_000}
		}
		var wagesQuarter1Each int64 = quarterWages(annualWages, periods, 0)
		if wagesQuarter1Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "wagesQuarter1Each", wagesQuarter1Each, 0, 1_000_000_000_000}
		}
		wagesQuarter1 += employees * wagesQuarter1Each
		if wagesQuarter1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "wagesQuarter1", wagesQuarter1, 0, 1_000_000_000_000_000}
		}
		var wagesQuarter2Each int64 = quarterWages(annualWages, periods, 1)
		if wagesQuarter2Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "wagesQuarter2Each", wagesQuarter2Each, 0, 1_000_000_000_000}
		}
		wagesQuarter2 += employees * wagesQuarter2Each
		if wagesQuarter2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "wagesQuarter2", wagesQuarter2, 0, 1_000_000_000_000_000}
		}
		var wagesQuarter3Each int64 = quarterWages(annualWages, periods, 2)
		if wagesQuarter3Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "wagesQuarter3Each", wagesQuarter3Each, 0, 1_000_000_000_000}
		}
		wagesQuarter3 += employees * wagesQuarter3Each
		if wagesQuarter3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "wagesQuarter3", wagesQuarter3, 0, 1_000_000_000_000_000}
		}
		var wagesQuarter4Each int64 = quarterWages(annualWages, periods, 3)
		if wagesQuarter4Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "wagesQuarter4Each", wagesQuarter4Each, 0, 1_000_000_000_000}
		}
		wagesQuarter4 += employees * wagesQuarter4Each
		if wagesQuarter4 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "wagesQuarter4", wagesQuarter4, 0, 1_000_000_000_000_000}
		}
		var futaWagesEach int64 = yearFutaWages(annualWages)
		if futaWagesEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "futaWagesEach", futaWagesEach, 0, 1_000_000_000_000}
		}
		futaWages += employees * futaWagesEach
		if futaWages > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "futaWages", futaWages, 0, 1_000_000_000_000_000}
		}
		var rtWages1Each int64 = quarterReemploymentWages(annualWages, periods, 0)
		if rtWages1Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages1Each", rtWages1Each, 0, 1_000_000_000_000}
		}
		rtWages1 += employees * rtWages1Each
		if rtWages1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages1", rtWages1, 0, 1_000_000_000_000_000}
		}
		var rtWages2Each int64 = quarterReemploymentWages(annualWages, periods, 1)
		if rtWages2Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages2Each", rtWages2Each, 0, 1_000_000_000_000}
		}
		rtWages2 += employees * rtWages2Each
		if rtWages2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages2", rtWages2, 0, 1_000_000_000_000_000}
		}
		var rtWages3Each int64 = quarterReemploymentWages(annualWages, periods, 2)
		if rtWages3Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages3Each", rtWages3Each, 0, 1_000_000_000_000}
		}
		rtWages3 += employees * rtWages3Each
		if rtWages3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages3", rtWages3, 0, 1_000_000_000_000_000}
		}
		var rtWages4Each int64 = quarterReemploymentWages(annualWages, periods, 3)
		if rtWages4Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages4Each", rtWages4Each, 0, 1_000_000_000_000}
		}
		rtWages4 += employees * rtWages4Each
		if rtWages4 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages4", rtWages4, 0, 1_000_000_000_000_000}
		}
	}
	a := Answer{plan: payrollYearSteps}
	var rateUsed int64
	if people >= 1 {
		rateUsed = rate
		if rateUsed < 100 || rateUsed > 6_400 {
			return nil, &RangeError{"PayrollYear", "rateUsed", rateUsed, 100, 6_400}
		}
	}
	var yearIncomeTax int64
	if people >= 1 {
		yearIncomeTax = incomeTaxTotal
		a.tax(1, yearIncomeTax, totalWages)
	}
	var yearSocialSecurity int64
	if people >= 1 {
		yearSocialSecurity = socialSecurityTotal
		a.tax(2, yearSocialSecurity, totalWages)
	}
	var yearMedicare int64
	if people >= 1 {
		yearMedicare = medicareTotal
		a.tax(3, yearMedicare, totalWages)
	}
	var yearAdditionalMedicare int64
	if people >= 1 {
		yearAdditionalMedicare = additionalMedicareTotal
		a.tax(4, yearAdditionalMedicare, totalWages)
	}
	var yearEmployerSocialSecurity int64
	if people >= 1 {
		yearEmployerSocialSecurity = socialSecurityEmployerYear(ssWages1, ssWages2, ssWages3, ssWages4)
		a.tax(5, yearEmployerSocialSecurity, totalWages, ssWages1, ssWages2, ssWages3, ssWages4)
	}
	var yearEmployerMedicare int64
	if people >= 1 {
		yearEmployerMedicare = medicareEmployerYear(wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4)
		a.tax(6, yearEmployerMedicare, totalWages, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4)
	}
	var yearFuta int64
	if people >= 1 {
		yearFuta = futaTaxYear(futaWages, 0)
		a.tax(7, yearFuta, totalWages, futaWages, 0)
	}
	var yearReemployment int64
	if people >= 1 {
		yearReemployment = floridaReemploymentTaxYear(rtWages1, rtWages2, rtWages3, rtWages4, rateUsed)
		a.tax(8, yearReemployment, totalWages, rtWages1, rtWages2, rtWages3, rtWages4, rateUsed)
	}
	var wages int64 = totalWages
	var withheld int64 = yearIncomeTax + yearSocialSecurity + yearMedicare + yearAdditionalMedicare
	var employerTax int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + yearReemployment
	a.Values = []int64{rate, people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4, rateUsed, yearIncomeTax, yearSocialSecurity, yearMedicare, yearAdditionalMedicare, yearEmployerSocialSecurity, yearEmployerMedicare, yearFuta, yearReemployment, wages, withheld, employerTax}
	return &PayrollYearAnswer{a, wages, withheld, employerTax}, nil
}

var payrollYearSteps = []planStep{
	{ID: "rateUsed", Shown: "hidden", Period: "year"},
	{ID: "yearIncomeTax", Shown: "tax", Label: "Federal income tax", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "The amounts withheld from every paycheck of the year, added up.", Period: "year", Rule: "YearIncomeTaxWithheld", Settles: "paycheck", PeriodLaw: "IRC 3402(a)(1)"},
	{ID: "yearSocialSecurity", Shown: "tax", Label: "Social Security", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "The amounts withheld from every paycheck of the year, added up.", Period: "year", Rule: "YearSocialSecurityWithheld", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "yearMedicare", Shown: "tax", Label: "Medicare", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "The amounts withheld from every paycheck of the year, added up.", Period: "year", Rule: "YearMedicareWithheld", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "yearAdditionalMedicare", Shown: "tax", Label: "Additional Medicare Tax", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "The amounts withheld from every paycheck of the year, added up.", Period: "year", Rule: "YearAdditionalMedicareWithheld", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "yearEmployerSocialSecurity", Shown: "tax", Label: "Social Security, employer share", Government: "federal", PaidBy: "business", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "Four quarterly returns, each computed once on the wages of all employees.", Period: "year", Rule: "SocialSecurityEmployerYear", Settles: "quarter", PeriodLaw: "Instructions for Form 941 (2026), Who Must File Form 941"},
	{ID: "yearEmployerMedicare", Shown: "tax", Label: "Medicare, employer share", Government: "federal", PaidBy: "business", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "Four quarterly returns, each computed once on the wages of all employees.", Period: "year", Rule: "MedicareEmployerYear", Settles: "quarter", PeriodLaw: "Instructions for Form 941 (2026), Who Must File Form 941"},
	{ID: "yearFuta", Shown: "tax", Label: "Federal unemployment tax (FUTA)", Government: "federal", PaidBy: "business", Form: "Form 940", Due: "January 31; deposit quarterly once more than $500 is owed", Note: "Computed once on the wages of all employees for the year, as on Form 940. Assumes Florida reemployment tax is paid on time, which gives the full credit.", Period: "year", Rule: "FutaTaxYear", Settles: "year", PeriodLaw: "IRC 3301"},
	{ID: "yearReemployment", Shown: "tax", Label: "Florida reemployment tax", Government: "florida", PaidBy: "business", Form: "Form RT-6", Due: "The last day of the month after each quarter", Note: "Four quarterly returns, each computed once on the wages of all employees.", Period: "year", Rule: "FloridaReemploymentTaxYear", Settles: "quarter", PeriodLaw: "s. 443.131(1), Fla. Stat. (2026)"},
	{ID: "wages", Shown: "hidden", Period: "year"},
	{ID: "withheld", Shown: "hidden", Period: "year"},
	{ID: "employerTax", Shown: "hidden", Period: "year"},
}

// BusinessYearPlaceNotStated is the value of BusinessYearPlan.Place when the user did not say. The
// plan refuses it if a tax depends on the answer.
const BusinessYearPlaceNotStated = 4

// BusinessYearAreaNotStated is the value of BusinessYearPlan.Area when the user did not say. The plan
// refuses it if a tax depends on the answer.
const BusinessYearAreaNotStated = 38

// BusinessYearPlan holds the inputs of the plan for the taxes of a business in Miami-Dade County for
// one calendar year, 2026: taxes that are deductible come first, then the income taxes that deduct
// them, Florida's before the federal.
type BusinessYearPlan struct {
	Entity           int64 // Legal form of the business: 0 Sole owner, 1 S corporation, 2 C corporation
	Revenue          int64 // All income of the year, without sales taxes collected
	Expenses         int64 // Deductible costs other than wages and the taxes computed here
	Rate             int64 // Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan)
	OffersCoverage   int64 // Does the employer offer affordable health coverage to its full-time employees?: 0 No, 1 Yes
	TaxableGoods     int64 // The year's taxable sales of goods and services
	RoomSales        int64 // The year's taxable room sales
	FoodSales        int64 // The year's taxable sales of food and drink
	Place            int64 // Where rooms and food are sold: 0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside, 4 Not stated
	InHotel          int64 // Is the food sold in a hotel or motel?: 0 No, 1 Yes
	ServesAlcohol    int64 // Is the business licensed to serve alcohol on the premises?: 0 No, 1 Yes
	RevenueLastYear  int64 // Gross revenue of the establishment in the previous calendar year
	Area             int64 // Row of the Property Appraiser's millage chart for the property
	RealProperty     int64 // Taxable value of land and buildings
	Equipment        int64 // Assessed value of furniture, machines and tools
	OwnerStatus      int64 // Filing status of the owner: 0 Single, 1 Married filing jointly, 2 Head of household, 3 Married filing separately
	OwnerOtherIncome int64 // The owner's ordinary income from other sources, wages included
	OwnerWages       int64 // The part of it that is wages
	ServiceBusiness  int64 // Is it a specified service business (health, law, accounting, consulting, finance and similar)?: 0 No, 1 Yes
	MultiState       int64 // Is the corporation also taxable in another state?: 0 No, 1 Yes
	SalesFl          int64 // Sales in Florida
	SalesAll         int64 // Sales everywhere
	PropertyFl       int64 // Average property used in Florida: owned property at original cost, rented property at 8 times the yearly rent less rent received from subtenants; without certified sponsored-research property
	PropertyAll      int64 // Average property used everywhere, valued the same way
	PayrollFl        int64 // Compensation paid in Florida
	PayrollAll       int64 // Compensation paid everywhere
	// Groups may be empty.
	Groups []BusinessYearRow
}

// BusinessYearRow is one entry of BusinessYearPlan.Groups.
type BusinessYearRow struct {
	Employees   int64 // Number of employees in the group
	AnnualWages int64 // One employee's pay for the year
	Periods     int64 // Pay periods in the year (26 = every two weeks)
	Status      int64 // Filing status, Form W-4 Step 1(c): 0 Single or married filing separately, 1 Married filing jointly, 2 Head of household
	Box         int64 // 1 if the box in Form W-4 Step 2 is checked
	OtherIncome int64 // Form W-4 Step 4(a), other income, per year
	Deductions  int64 // Form W-4 Step 4(b), deductions, per year
	Credits     int64 // Form W-4 Step 3, dependents and credits, per year
	Extra       int64 // Form W-4 Step 4(c), extra withholding each pay period
}

// BusinessYearAnswer holds the named results of BusinessYearPlan.
type BusinessYearAnswer struct {
	Answer
	FederalBusiness  int64
	FederalOwner     int64
	FederalCollected int64
	FloridaBusiness  int64
	FloridaOwner     int64
	FloridaCollected int64
	CountyBusiness   int64
	CountyOwner      int64
	CountyCollected  int64
	Business         int64
	Owner            int64
	Collected        int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p BusinessYearPlan) Run() (*BusinessYearAnswer, error) {
	entity := p.Entity
	revenue := p.Revenue
	expenses := p.Expenses
	rate := p.Rate
	offersCoverage := p.OffersCoverage
	taxableGoods := p.TaxableGoods
	roomSales := p.RoomSales
	foodSales := p.FoodSales
	place := p.Place
	inHotel := p.InHotel
	servesAlcohol := p.ServesAlcohol
	revenueLastYear := p.RevenueLastYear
	area := p.Area
	realProperty := p.RealProperty
	equipment := p.Equipment
	ownerStatus := p.OwnerStatus
	ownerOtherIncome := p.OwnerOtherIncome
	ownerWages := p.OwnerWages
	serviceBusiness := p.ServiceBusiness
	multiState := p.MultiState
	salesFl := p.SalesFl
	salesAll := p.SalesAll
	propertyFl := p.PropertyFl
	propertyAll := p.PropertyAll
	payrollFl := p.PayrollFl
	payrollAll := p.PayrollAll
	if entity < 0 || entity > 2 {
		return nil, &RangeError{"BusinessYear", "entity", entity, 0, 2}
	}
	if revenue < 0 || revenue > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "revenue", revenue, 0, 1_000_000_000_000}
	}
	if expenses < 0 || expenses > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "expenses", expenses, 0, 1_000_000_000_000}
	}
	if rate < 0 || rate > 6_400 {
		return nil, &RangeError{"BusinessYear", "rate", rate, 0, 6_400}
	}
	if offersCoverage < 0 || offersCoverage > 1 {
		return nil, &RangeError{"BusinessYear", "offersCoverage", offersCoverage, 0, 1}
	}
	if taxableGoods < 0 || taxableGoods > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "taxableGoods", taxableGoods, 0, 1_000_000_000_000}
	}
	if roomSales < 0 || roomSales > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "roomSales", roomSales, 0, 1_000_000_000_000}
	}
	if foodSales < 0 || foodSales > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "foodSales", foodSales, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 4 {
		return nil, &RangeError{"BusinessYear", "place", place, 0, 4}
	}
	if inHotel < 0 || inHotel > 1 {
		return nil, &RangeError{"BusinessYear", "inHotel", inHotel, 0, 1}
	}
	if servesAlcohol < 0 || servesAlcohol > 1 {
		return nil, &RangeError{"BusinessYear", "servesAlcohol", servesAlcohol, 0, 1}
	}
	if revenueLastYear < 0 || revenueLastYear > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "revenueLastYear", revenueLastYear, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 38 {
		return nil, &RangeError{"BusinessYear", "area", area, 0, 38}
	}
	if realProperty < 0 || realProperty > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "realProperty", realProperty, 0, 1_000_000_000_000}
	}
	if equipment < 0 || equipment > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "equipment", equipment, 0, 1_000_000_000_000}
	}
	if ownerStatus < 0 || ownerStatus > 3 {
		return nil, &RangeError{"BusinessYear", "ownerStatus", ownerStatus, 0, 3}
	}
	if ownerOtherIncome < -1_000_000_000_000 || ownerOtherIncome > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "ownerOtherIncome", ownerOtherIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if ownerWages < 0 || ownerWages > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "ownerWages", ownerWages, 0, 1_000_000_000_000}
	}
	if serviceBusiness < 0 || serviceBusiness > 1 {
		return nil, &RangeError{"BusinessYear", "serviceBusiness", serviceBusiness, 0, 1}
	}
	if multiState < 0 || multiState > 1 {
		return nil, &RangeError{"BusinessYear", "multiState", multiState, 0, 1}
	}
	if salesFl < 0 || salesFl > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "salesFl", salesFl, 0, 1_000_000_000_000}
	}
	if salesAll < 0 || salesAll > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "salesAll", salesAll, 0, 1_000_000_000_000}
	}
	if propertyFl < 0 || propertyFl > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "propertyFl", propertyFl, 0, 1_000_000_000_000}
	}
	if propertyAll < 0 || propertyAll > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "propertyAll", propertyAll, 0, 1_000_000_000_000}
	}
	if payrollFl < 0 || payrollFl > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "payrollFl", payrollFl, 0, 1_000_000_000_000}
	}
	if payrollAll < 0 || payrollAll > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "payrollAll", payrollAll, 0, 1_000_000_000_000}
	}
	var people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4 int64
	for _, r := range p.Groups {
		employees := r.Employees
		annualWages := r.AnnualWages
		periods := r.Periods
		status := r.Status
		box := r.Box
		otherIncome := r.OtherIncome
		deductions := r.Deductions
		credits := r.Credits
		extra := r.Extra
		if employees < 0 || employees > 100_000 {
			return nil, &RangeError{"BusinessYear", "employees", employees, 0, 100_000}
		}
		if annualWages < 0 || annualWages > 10_000_000_000 {
			return nil, &RangeError{"BusinessYear", "annualWages", annualWages, 0, 10_000_000_000}
		}
		if periods < 1 || periods > 366 {
			return nil, &RangeError{"BusinessYear", "periods", periods, 1, 366}
		}
		if status < 0 || status > 2 {
			return nil, &RangeError{"BusinessYear", "status", status, 0, 2}
		}
		if box < 0 || box > 1 {
			return nil, &RangeError{"BusinessYear", "box", box, 0, 1}
		}
		if otherIncome < 0 || otherIncome > 10_000_000_000 {
			return nil, &RangeError{"BusinessYear", "otherIncome", otherIncome, 0, 10_000_000_000}
		}
		if deductions < 0 || deductions > 10_000_000_000 {
			return nil, &RangeError{"BusinessYear", "deductions", deductions, 0, 10_000_000_000}
		}
		if credits < 0 || credits > 10_000_000_000 {
			return nil, &RangeError{"BusinessYear", "credits", credits, 0, 10_000_000_000}
		}
		if extra < 0 || extra > 10_000_000_000 {
			return nil, &RangeError{"BusinessYear", "extra", extra, 0, 10_000_000_000}
		}
		var peopleEach int64 = 1
		if peopleEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "peopleEach", peopleEach, 0, 1_000_000_000_000}
		}
		people += employees * peopleEach
		if people > 5_000_000 {
			return nil, &RangeError{"BusinessYear", "people", people, 0, 5_000_000}
		}
		var totalWagesEach int64 = annualWages
		if totalWagesEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "totalWagesEach", totalWagesEach, 0, 1_000_000_000_000}
		}
		totalWages += employees * totalWagesEach
		if totalWages > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "totalWages", totalWages, 0, 1_000_000_000_000_000}
		}
		var incomeTaxTotalEach int64 = yearIncomeTaxWithheld(annualWages, periods, status, box, otherIncome, deductions, credits, extra)
		if incomeTaxTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "incomeTaxTotalEach", incomeTaxTotalEach, 0, 1_000_000_000_000}
		}
		incomeTaxTotal += employees * incomeTaxTotalEach
		if incomeTaxTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "incomeTaxTotal", incomeTaxTotal, 0, 1_000_000_000_000_000}
		}
		var socialSecurityTotalEach int64 = yearSocialSecurityWithheld(annualWages, periods)
		if socialSecurityTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "socialSecurityTotalEach", socialSecurityTotalEach, 0, 1_000_000_000_000}
		}
		socialSecurityTotal += employees * socialSecurityTotalEach
		if socialSecurityTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "socialSecurityTotal", socialSecurityTotal, 0, 1_000_000_000_000_000}
		}
		var medicareTotalEach int64 = yearMedicareWithheld(annualWages, periods)
		if medicareTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "medicareTotalEach", medicareTotalEach, 0, 1_000_000_000_000}
		}
		medicareTotal += employees * medicareTotalEach
		if medicareTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "medicareTotal", medicareTotal, 0, 1_000_000_000_000_000}
		}
		var additionalMedicareTotalEach int64 = yearAdditionalMedicareWithheld(annualWages, periods)
		if additionalMedicareTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "additionalMedicareTotalEach", additionalMedicareTotalEach, 0, 1_000_000_000_000}
		}
		additionalMedicareTotal += employees * additionalMedicareTotalEach
		if additionalMedicareTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "additionalMedicareTotal", additionalMedicareTotal, 0, 1_000_000_000_000_000}
		}
		var ssWages1Each int64 = quarterSocialSecurityWages(annualWages, periods, 0)
		if ssWages1Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages1Each", ssWages1Each, 0, 1_000_000_000_000}
		}
		ssWages1 += employees * ssWages1Each
		if ssWages1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages1", ssWages1, 0, 1_000_000_000_000_000}
		}
		var ssWages2Each int64 = quarterSocialSecurityWages(annualWages, periods, 1)
		if ssWages2Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages2Each", ssWages2Each, 0, 1_000_000_000_000}
		}
		ssWages2 += employees * ssWages2Each
		if ssWages2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages2", ssWages2, 0, 1_000_000_000_000_000}
		}
		var ssWages3Each int64 = quarterSocialSecurityWages(annualWages, periods, 2)
		if ssWages3Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages3Each", ssWages3Each, 0, 1_000_000_000_000}
		}
		ssWages3 += employees * ssWages3Each
		if ssWages3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages3", ssWages3, 0, 1_000_000_000_000_000}
		}
		var ssWages4Each int64 = quarterSocialSecurityWages(annualWages, periods, 3)
		if ssWages4Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages4Each", ssWages4Each, 0, 1_000_000_000_000}
		}
		ssWages4 += employees * ssWages4Each
		if ssWages4 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages4", ssWages4, 0, 1_000_000_000_000_000}
		}
		var wagesQuarter1Each int64 = quarterWages(annualWages, periods, 0)
		if wagesQuarter1Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesQuarter1Each", wagesQuarter1Each, 0, 1_000_000_000_000}
		}
		wagesQuarter1 += employees * wagesQuarter1Each
		if wagesQuarter1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesQuarter1", wagesQuarter1, 0, 1_000_000_000_000_000}
		}
		var wagesQuarter2Each int64 = quarterWages(annualWages, periods, 1)
		if wagesQuarter2Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesQuarter2Each", wagesQuarter2Each, 0, 1_000_000_000_000}
		}
		wagesQuarter2 += employees * wagesQuarter2Each
		if wagesQuarter2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesQuarter2", wagesQuarter2, 0, 1_000_000_000_000_000}
		}
		var wagesQuarter3Each int64 = quarterWages(annualWages, periods, 2)
		if wagesQuarter3Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesQuarter3Each", wagesQuarter3Each, 0, 1_000_000_000_000}
		}
		wagesQuarter3 += employees * wagesQuarter3Each
		if wagesQuarter3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesQuarter3", wagesQuarter3, 0, 1_000_000_000_000_000}
		}
		var wagesQuarter4Each int64 = quarterWages(annualWages, periods, 3)
		if wagesQuarter4Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesQuarter4Each", wagesQuarter4Each, 0, 1_000_000_000_000}
		}
		wagesQuarter4 += employees * wagesQuarter4Each
		if wagesQuarter4 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesQuarter4", wagesQuarter4, 0, 1_000_000_000_000_000}
		}
		var futaWagesEach int64 = yearFutaWages(annualWages)
		if futaWagesEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "futaWagesEach", futaWagesEach, 0, 1_000_000_000_000}
		}
		futaWages += employees * futaWagesEach
		if futaWages > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "futaWages", futaWages, 0, 1_000_000_000_000_000}
		}
		var rtWages1Each int64 = quarterReemploymentWages(annualWages, periods, 0)
		if rtWages1Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages1Each", rtWages1Each, 0, 1_000_000_000_000}
		}
		rtWages1 += employees * rtWages1Each
		if rtWages1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages1", rtWages1, 0, 1_000_000_000_000_000}
		}
		var rtWages2Each int64 = quarterReemploymentWages(annualWages, periods, 1)
		if rtWages2Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages2Each", rtWages2Each, 0, 1_000_000_000_000}
		}
		rtWages2 += employees * rtWages2Each
		if rtWages2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages2", rtWages2, 0, 1_000_000_000_000_000}
		}
		var rtWages3Each int64 = quarterReemploymentWages(annualWages, periods, 2)
		if rtWages3Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages3Each", rtWages3Each, 0, 1_000_000_000_000}
		}
		rtWages3 += employees * rtWages3Each
		if rtWages3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages3", rtWages3, 0, 1_000_000_000_000_000}
		}
		var rtWages4Each int64 = quarterReemploymentWages(annualWages, periods, 3)
		if rtWages4Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages4Each", rtWages4Each, 0, 1_000_000_000_000}
		}
		rtWages4 += employees * rtWages4Each
		if rtWages4 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages4", rtWages4, 0, 1_000_000_000_000_000}
		}
	}
	a := Answer{plan: businessYearSteps}
	var rateUsed int64
	if people >= 1 {
		rateUsed = rate
		if rateUsed < 100 || rateUsed > 6_400 {
			return nil, &RangeError{"BusinessYear", "rateUsed", rateUsed, 100, 6_400}
		}
	}
	var yearIncomeTax int64
	if people >= 1 {
		yearIncomeTax = incomeTaxTotal
		a.tax(1, yearIncomeTax, totalWages)
	}
	var yearSocialSecurity int64
	if people >= 1 {
		yearSocialSecurity = socialSecurityTotal
		a.tax(2, yearSocialSecurity, totalWages)
	}
	var yearMedicare int64
	if people >= 1 {
		yearMedicare = medicareTotal
		a.tax(3, yearMedicare, totalWages)
	}
	var yearAdditionalMedicare int64
	if people >= 1 {
		yearAdditionalMedicare = additionalMedicareTotal
		a.tax(4, yearAdditionalMedicare, totalWages)
	}
	var yearEmployerSocialSecurity int64
	if people >= 1 {
		yearEmployerSocialSecurity = socialSecurityEmployerYear(ssWages1, ssWages2, ssWages3, ssWages4)
		a.tax(5, yearEmployerSocialSecurity, totalWages, ssWages1, ssWages2, ssWages3, ssWages4)
	}
	var yearEmployerMedicare int64
	if people >= 1 {
		yearEmployerMedicare = medicareEmployerYear(wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4)
		a.tax(6, yearEmployerMedicare, totalWages, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4)
	}
	var yearFuta int64
	if people >= 1 {
		yearFuta = futaTaxYear(futaWages, 0)
		a.tax(7, yearFuta, totalWages, futaWages, 0)
	}
	var yearReemployment int64
	if people >= 1 {
		yearReemployment = floridaReemploymentTaxYear(rtWages1, rtWages2, rtWages3, rtWages4, rateUsed)
		a.tax(8, yearReemployment, totalWages, rtWages1, rtWages2, rtWages3, rtWages4, rateUsed)
	}
	var employerTax int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + yearReemployment
	var samePay int64
	if people >= 1 {
		samePay = 0
		a.assume(10)
	}
	var coveragePayment int64
	if offersCoverage == 0 {
		coveragePayment = acaPaymentNoCoverageYear(people)
		a.tax(11, coveragePayment, people, people)
	}
	var fullTime int64
	if coveragePayment != 0 {
		fullTime = 0
		a.assume(12)
	}
	var zoneRooms int64
	if roomSales != 0 {
		zoneRooms = place
		if zoneRooms < 0 || zoneRooms > 3 {
			return nil, &RangeError{"BusinessYear", "zoneRooms", zoneRooms, 0, 3}
		}
	}
	var zoneFood int64
	if foodSales != 0 {
		zoneFood = place
		if zoneFood < 0 || zoneFood > 3 {
			return nil, &RangeError{"BusinessYear", "zoneFood", zoneFood, 0, 3}
		}
	}
	var goodsStateTax int64
	if taxableGoods != 0 {
		goodsStateTax = floridaSalesTaxStatePart(taxableGoods)
		a.tax(15, goodsStateTax, taxableGoods, taxableGoods)
	}
	var goodsCountyTax int64
	if taxableGoods != 0 {
		goodsCountyTax = miamiDadeSalesTaxCountyPart(taxableGoods, 0)
		a.tax(16, goodsCountyTax, taxableGoods, taxableGoods, 0)
	}
	var roomsStateTax int64
	if roomSales != 0 {
		roomsStateTax = floridaSalesTaxStatePart(roomSales)
		a.tax(17, roomsStateTax, roomSales, roomSales)
	}
	var roomsCountyTax int64
	if roomSales != 0 {
		roomsCountyTax = miamiDadeSalesTaxCountyPart(roomSales, 0)
		a.tax(18, roomsCountyTax, roomSales, roomSales, 0)
	}
	var roomTourist int64
	if roomSales != 0 && zoneRooms == 0 {
		roomTourist = touristDevelopmentTax(roomSales, zoneRooms)
		a.tax(19, roomTourist, roomSales, roomSales, zoneRooms)
	}
	var roomSports int64
	if roomSales != 0 && zoneRooms == 0 {
		roomSports = professionalSportsTax(roomSales, zoneRooms)
		a.tax(20, roomSports, roomSales, roomSales, zoneRooms)
	}
	var roomConvention int64
	if roomSales != 0 && zoneRooms <= 1 {
		roomConvention = conventionDevelopmentTax(roomSales, zoneRooms)
		a.tax(21, roomConvention, roomSales, roomSales, zoneRooms)
	}
	var roomMiamiBeach int64
	if roomSales != 0 && zoneRooms == 1 {
		roomMiamiBeach = miamiBeachResortTaxRooms(roomSales)
		a.tax(22, roomMiamiBeach, roomSales, roomSales)
	}
	var roomBalHarbour int64
	if roomSales != 0 && zoneRooms == 2 {
		roomBalHarbour = balHarbourResortTaxRooms(roomSales)
		a.tax(23, roomBalHarbour, roomSales, roomSales)
	}
	var roomSurfside int64
	if roomSales != 0 && zoneRooms == 3 {
		roomSurfside = surfsideResortTaxRooms(roomSales)
		a.tax(24, roomSurfside, roomSales, roomSales)
	}
	var foodStateTax int64
	if foodSales != 0 {
		foodStateTax = floridaSalesTaxStatePart(foodSales)
		a.tax(25, foodStateTax, foodSales, foodSales)
	}
	var foodCountyTax int64
	if foodSales != 0 {
		foodCountyTax = miamiDadeSalesTaxCountyPart(foodSales, 0)
		a.tax(26, foodCountyTax, foodSales, foodSales, 0)
	}
	var foodPeriod int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodPeriod = 0
		a.assume(27)
	}
	var foodHotel int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 1 {
		foodHotel = hotelFoodBeverageTax(foodSales, zoneFood)
		a.tax(28, foodHotel, foodSales, foodSales, zoneFood)
	}
	var foodHomeless int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodHomeless = homelessDomesticViolenceTax(foodSales, revenueLastYear, zoneFood, 0)
		a.tax(29, foodHomeless, foodSales, foodSales, revenueLastYear, zoneFood, 0)
	}
	var foodMiamiBeach int64
	if foodSales != 0 && zoneFood == 1 {
		foodMiamiBeach = miamiBeachResortTaxFood(foodSales)
		a.tax(30, foodMiamiBeach, foodSales, foodSales)
	}
	var foodBalHarbour int64
	if foodSales != 0 && zoneFood == 2 {
		foodBalHarbour = balHarbourResortTaxFood(foodSales)
		a.tax(31, foodBalHarbour, foodSales, foodSales)
	}
	var foodSurfside int64
	if foodSales != 0 && zoneFood == 3 {
		foodSurfside = surfsideResortTaxFood(foodSales)
		a.tax(32, foodSurfside, foodSales, foodSales)
	}
	var allSales int64 = taxableGoods + roomSales + foodSales
	var salesOnTotal int64
	if allSales != 0 {
		salesOnTotal = 0
		a.assume(34)
	}
	var noAllowance int64
	if allSales != 0 {
		noAllowance = 0
		a.assume(35)
	}
	var owned int64 = realProperty + equipment
	var row int64
	if owned != 0 {
		row = area
		if row < 0 || row > 37 {
			return nil, &RangeError{"BusinessYear", "row", row, 0, 37}
		}
	}
	var landSchools int64
	if realProperty != 0 {
		landSchools = propertyTaxSchools2026(realProperty)
		a.tax(38, landSchools, realProperty, realProperty)
	}
	var landCounty int64
	if realProperty != 0 {
		landCounty = propertyTaxCounty2026(realProperty, row)
		a.tax(39, landCounty, realProperty, realProperty, row)
	}
	var landCity int64
	if realProperty != 0 {
		landCity = propertyTaxCity2026(realProperty, row)
		a.tax(40, landCity, realProperty, realProperty, row)
	}
	var landRegional int64
	if realProperty != 0 {
		landRegional = propertyTaxRegional2026(realProperty)
		a.tax(41, landRegional, realProperty, realProperty)
	}
	var taxedEquipment int64 = floridaTangibleTaxableValue(equipment)
	var equipmentSchools int64
	if taxedEquipment != 0 {
		equipmentSchools = propertyTaxSchools2026(taxedEquipment)
		a.tax(43, equipmentSchools, taxedEquipment, taxedEquipment)
	}
	var equipmentCounty int64
	if taxedEquipment != 0 {
		equipmentCounty = propertyTaxCounty2026(taxedEquipment, row)
		a.tax(44, equipmentCounty, taxedEquipment, taxedEquipment, row)
	}
	var equipmentCity int64
	if taxedEquipment != 0 {
		equipmentCity = propertyTaxCity2026(taxedEquipment, row)
		a.tax(45, equipmentCity, taxedEquipment, taxedEquipment, row)
	}
	var equipmentRegional int64
	if taxedEquipment != 0 {
		equipmentRegional = propertyTaxRegional2026(taxedEquipment)
		a.tax(46, equipmentRegional, taxedEquipment, taxedEquipment)
	}
	var smallEquipment int64
	if equipment != 0 && taxedEquipment == 0 {
		smallEquipment = 0
		a.assume(47)
	}
	var noDiscount int64
	if owned != 0 {
		noDiscount = 0
		a.assume(48)
	}
	var propertyTax int64 = landSchools + landCounty + landCity + landRegional + equipmentSchools + equipmentCounty + equipmentCity + equipmentRegional
	var incomeRevenue int64 = revenue
	a.income(50, incomeRevenue)
	var lessExpenses int64 = 0 - expenses
	a.income(51, lessExpenses)
	var lessWages int64
	if totalWages != 0 {
		lessWages = 0 - totalWages
		a.income(52, lessWages)
	}
	var lessEmployerTax int64
	if totalWages != 0 {
		lessEmployerTax = 0 - employerTax
		a.income(53, lessEmployerTax)
	}
	var lessPropertyTax int64
	if propertyTax != 0 {
		lessPropertyTax = 0 - propertyTax
		a.income(54, lessPropertyTax)
	}
	var profit int64 = revenue - expenses - totalWages - employerTax - propertyTax
	if profit < -1_000_000_000_000 || profit > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "profit", profit, -1_000_000_000_000, 1_000_000_000_000}
	}
	a.income(55, profit)
	var deductible int64 = 0
	a.assume(56)
	var fraction int64
	if entity == 2 {
		fraction = floridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll, 0, 0, 0)
	}
	var floridaCorporate int64
	if entity == 2 {
		floridaCorporate = floridaCorporateIncomeTax(profit, fraction, 0, 0, 0)
		a.tax(58, floridaCorporate, profit, profit, fraction, 0, 0, 0)
	}
	var lessFlorida int64
	if entity == 2 {
		lessFlorida = 0 - floridaCorporate
		a.income(59, lessFlorida)
	}
	var federalTaxable int64
	if entity == 2 {
		federalTaxable = profit - floridaCorporate
		a.income(60, federalTaxable)
	}
	var federalCorporate int64
	if entity == 2 {
		federalCorporate = federalCorporateTaxAfterFlorida(profit, fraction, 0, 0, 0, 0, 0)
		a.tax(61, federalCorporate, profit, profit, fraction, 0, 0, 0, 0, 0)
	}
	var lessFederal int64
	if entity == 2 {
		lessFederal = 0 - federalCorporate
		a.income(62, lessFederal)
	}
	var afterTaxes int64
	if entity == 2 {
		afterTaxes = profit - floridaCorporate - federalCorporate
		a.income(63, afterTaxes)
	}
	var onlyFlorida int64
	if entity == 2 && multiState == 0 {
		onlyFlorida = 0
		a.assume(64)
	}
	var noDividends int64
	if entity == 2 {
		noDividends = 0
		a.assume(65)
	}
	var joint int64
	if ownerStatus == 1 {
		joint = 1
	}
	var gain int64
	if entity == 0 {
		gain = max(0, profit)
		if gain < 0 || gain > 10_000_000_000 {
			return nil, &RangeError{"BusinessYear", "gain", gain, 0, 10_000_000_000}
		}
	}
	var ownSelfEmployment int64
	if entity == 0 {
		ownSelfEmployment = selfEmploymentTax(gain, ownerWages)
		a.tax(68, ownSelfEmployment, gain, gain, ownerWages)
	}
	var netEarnings int64
	if entity == 0 {
		netEarnings = selfEmploymentNetEarnings(gain)
	}
	var ownAdditionalMedicare int64
	if entity <= 1 {
		ownAdditionalMedicare = additionalMedicareLiability(ownerWages, netEarnings, ownerStatus, 0)
		a.tax(70, ownAdditionalMedicare, ownerWages, ownerWages, netEarnings, ownerStatus, 0)
	}
	var lessSelfEmployment int64
	if entity == 0 {
		lessSelfEmployment = 0 - ownSelfEmployment
		a.income(71, lessSelfEmployment)
	}
	var sCorporation int64
	if entity == 1 {
		sCorporation = 0
		a.assume(72)
	}
	var lossNotAllowed int64
	if entity <= 1 {
		lossNotAllowed = excessBusinessLoss(max(0, 0-profit), 0, joint)
		a.income(73, lossNotAllowed)
	}
	var ownerIncome int64
	if entity <= 1 {
		ownerIncome = profit + lossNotAllowed + ownerOtherIncome
		if ownerIncome < -1_000_000_000_000 || ownerIncome > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ownerIncome", ownerIncome, -1_000_000_000_000, 1_000_000_000_000}
		}
	}
	var otherOwnerIncome int64
	if entity <= 1 {
		otherOwnerIncome = ownerOtherIncome
		a.income(75, otherOwnerIncome)
	}
	var beforeDeduction int64
	if entity <= 1 {
		beforeDeduction = ownerTaxableIncome(ownerIncome, ownSelfEmployment, 0, ownerStatus, 0, 0, 0, 0, 0)
		a.income(76, beforeDeduction)
	}
	var qualifiedSole int64
	if entity == 0 {
		qualifiedSole = qualifiedBusinessIncome(profit, ownSelfEmployment, 0, 0, 0)
	}
	var qualifiedShare int64
	if entity == 1 {
		qualifiedShare = max(0, profit)
	}
	var qualified int64
	if entity <= 1 {
		qualified = qualifiedSole + qualifiedShare
		if qualified < -25_000_000_000 || qualified > 25_000_000_000 {
			return nil, &RangeError{"BusinessYear", "qualified", qualified, -25_000_000_000, 25_000_000_000}
		}
	}
	var wagesPaid int64
	if entity <= 1 {
		wagesPaid = totalWages
		if wagesPaid < 0 || wagesPaid > 500_000_000_000 {
			return nil, &RangeError{"BusinessYear", "wagesPaid", wagesPaid, 0, 500_000_000_000}
		}
	}
	var businessDeduction int64
	if entity <= 1 {
		businessDeduction = qbiDeduction(qualified, wagesPaid, 0, beforeDeduction, 0, ownerStatus, serviceBusiness, 1, 0, 0)
	}
	var lessDeduction int64
	if entity <= 1 {
		lessDeduction = 0 - businessDeduction
		a.income(82, lessDeduction)
	}
	var ownerTaxable int64
	if entity <= 1 {
		ownerTaxable = ownerTaxableIncome(ownerIncome, ownSelfEmployment, businessDeduction, ownerStatus, 0, 0, 0, 0, 0)
		a.income(83, ownerTaxable)
	}
	var taxableWithout int64
	if entity <= 1 {
		taxableWithout = ownerTaxableIncome(ownerOtherIncome, 0, 0, ownerStatus, 0, 0, 0, 0, 0)
	}
	var taxWithout int64
	if entity <= 1 {
		taxWithout = individualIncomeTax(taxableWithout, ownerStatus)
	}
	var ownIncomeTax int64
	if entity <= 1 {
		ownIncomeTax = individualIncomeTax(ownerTaxable, ownerStatus)
		a.tax(86, ownIncomeTax, ownerTaxable, ownerTaxable, ownerStatus)
	}
	var ownIncomeTaxResult int64
	if entity <= 1 {
		ownIncomeTaxResult = ownIncomeTax
		a.income(87, ownIncomeTaxResult)
	}
	var causedByBusiness int64
	if entity <= 1 {
		causedByBusiness = ownIncomeTax - taxWithout
		a.income(88, causedByBusiness)
	}
	var noStateTax int64
	if entity <= 1 {
		noStateTax = 0
		a.assume(89)
	}
	var simpleReturn int64
	if entity <= 1 {
		simpleReturn = 0
		a.assume(90)
	}
	var wageLimit int64
	if entity <= 1 {
		wageLimit = 0
		a.assume(91)
	}
	var leftOut int64 = 0
	a.assume(92)
	var federalBusiness int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + coveragePayment + federalCorporate
	var federalOwner int64 = ownSelfEmployment + ownAdditionalMedicare + ownIncomeTax
	var federalCollected int64 = yearIncomeTax + yearSocialSecurity + yearMedicare + yearAdditionalMedicare
	var floridaBusiness int64 = yearReemployment + floridaCorporate
	var floridaOwner int64 = 0
	var floridaCollected int64 = goodsStateTax + roomsStateTax + foodStateTax
	var countyBusiness int64 = landSchools + landCounty + landCity + landRegional + equipmentSchools + equipmentCounty + equipmentCity + equipmentRegional
	var countyOwner int64 = 0
	var countyCollected int64 = goodsCountyTax + roomsCountyTax + roomTourist + roomSports + roomConvention + roomMiamiBeach + roomBalHarbour + roomSurfside + foodCountyTax + foodHotel + foodHomeless + foodMiamiBeach + foodBalHarbour + foodSurfside
	var allBusiness int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + yearReemployment + coveragePayment + landSchools + landCounty + landCity + landRegional + equipmentSchools + equipmentCounty + equipmentCity + equipmentRegional + floridaCorporate + federalCorporate
	var allOwner int64 = ownSelfEmployment + ownAdditionalMedicare + ownIncomeTax
	var allCollected int64 = yearIncomeTax + yearSocialSecurity + yearMedicare + yearAdditionalMedicare + goodsStateTax + goodsCountyTax + roomsStateTax + roomsCountyTax + roomTourist + roomSports + roomConvention + roomMiamiBeach + roomBalHarbour + roomSurfside + foodStateTax + foodCountyTax + foodHotel + foodHomeless + foodMiamiBeach + foodBalHarbour + foodSurfside
	a.Values = []int64{entity, revenue, expenses, rate, offersCoverage, taxableGoods, roomSales, foodSales, place, inHotel, servesAlcohol, revenueLastYear, area, realProperty, equipment, ownerStatus, ownerOtherIncome, ownerWages, serviceBusiness, multiState, salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll, people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4, rateUsed, yearIncomeTax, yearSocialSecurity, yearMedicare, yearAdditionalMedicare, yearEmployerSocialSecurity, yearEmployerMedicare, yearFuta, yearReemployment, employerTax, samePay, coveragePayment, fullTime, zoneRooms, zoneFood, goodsStateTax, goodsCountyTax, roomsStateTax, roomsCountyTax, roomTourist, roomSports, roomConvention, roomMiamiBeach, roomBalHarbour, roomSurfside, foodStateTax, foodCountyTax, foodPeriod, foodHotel, foodHomeless, foodMiamiBeach, foodBalHarbour, foodSurfside, allSales, salesOnTotal, noAllowance, owned, row, landSchools, landCounty, landCity, landRegional, taxedEquipment, equipmentSchools, equipmentCounty, equipmentCity, equipmentRegional, smallEquipment, noDiscount, propertyTax, incomeRevenue, lessExpenses, lessWages, lessEmployerTax, lessPropertyTax, profit, deductible, fraction, floridaCorporate, lessFlorida, federalTaxable, federalCorporate, lessFederal, afterTaxes, onlyFlorida, noDividends, joint, gain, ownSelfEmployment, netEarnings, ownAdditionalMedicare, lessSelfEmployment, sCorporation, lossNotAllowed, ownerIncome, otherOwnerIncome, beforeDeduction, qualifiedSole, qualifiedShare, qualified, wagesPaid, businessDeduction, lessDeduction, ownerTaxable, taxableWithout, taxWithout, ownIncomeTax, ownIncomeTaxResult, causedByBusiness, noStateTax, simpleReturn, wageLimit, leftOut, federalBusiness, federalOwner, federalCollected, floridaBusiness, floridaOwner, floridaCollected, countyBusiness, countyOwner, countyCollected, allBusiness, allOwner, allCollected}
	return &BusinessYearAnswer{a, federalBusiness, federalOwner, federalCollected, floridaBusiness, floridaOwner, floridaCollected, countyBusiness, countyOwner, countyCollected, allBusiness, allOwner, allCollected}, nil
}

var businessYearSteps = []planStep{
	{ID: "rateUsed", Shown: "hidden", Period: "year"},
	{ID: "yearIncomeTax", Shown: "tax", Label: "Federal income tax", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "The amounts withheld from every paycheck of the year, added up.", Period: "year", Rule: "YearIncomeTaxWithheld", Settles: "paycheck", PeriodLaw: "IRC 3402(a)(1)"},
	{ID: "yearSocialSecurity", Shown: "tax", Label: "Social Security", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "The amounts withheld from every paycheck of the year, added up.", Period: "year", Rule: "YearSocialSecurityWithheld", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "yearMedicare", Shown: "tax", Label: "Medicare", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "The amounts withheld from every paycheck of the year, added up.", Period: "year", Rule: "YearMedicareWithheld", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "yearAdditionalMedicare", Shown: "tax", Label: "Additional Medicare Tax", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "The amounts withheld from every paycheck of the year, added up.", Period: "year", Rule: "YearAdditionalMedicareWithheld", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "yearEmployerSocialSecurity", Shown: "tax", Label: "Social Security, employer share", Government: "federal", PaidBy: "business", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "Four quarterly returns, each computed once on the wages of all employees.", Period: "year", Rule: "SocialSecurityEmployerYear", Settles: "quarter", PeriodLaw: "Instructions for Form 941 (2026), Who Must File Form 941"},
	{ID: "yearEmployerMedicare", Shown: "tax", Label: "Medicare, employer share", Government: "federal", PaidBy: "business", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "Four quarterly returns, each computed once on the wages of all employees.", Period: "year", Rule: "MedicareEmployerYear", Settles: "quarter", PeriodLaw: "Instructions for Form 941 (2026), Who Must File Form 941"},
	{ID: "yearFuta", Shown: "tax", Label: "Federal unemployment tax (FUTA)", Government: "federal", PaidBy: "business", Form: "Form 940", Due: "January 31; deposit quarterly once more than $500 is owed", Note: "Computed once on the wages of all employees for the year, as on Form 940. Assumes Florida reemployment tax is paid on time, which gives the full credit.", Period: "year", Rule: "FutaTaxYear", Settles: "year", PeriodLaw: "IRC 3301"},
	{ID: "yearReemployment", Shown: "tax", Label: "Florida reemployment tax", Government: "florida", PaidBy: "business", Form: "Form RT-6", Due: "The last day of the month after each quarter", Note: "Four quarterly returns, each computed once on the wages of all employees.", Period: "year", Rule: "FloridaReemploymentTaxYear", Settles: "quarter", PeriodLaw: "s. 443.131(1), Fla. Stat. (2026)"},
	{ID: "employerTax", Shown: "hidden", Period: "year"},
	{ID: "samePay", Shown: "assumption", Label: "Pay is the same on every payday, and each employee works for you all year. Overtime, tips, benefits and retirement plans are not included.", Period: "year"},
	{ID: "coveragePayment", Shown: "taxIfDue", Label: "Payment for not offering health coverage", Government: "federal", PaidBy: "business", Form: "Letter 226-J", Due: "When the IRS sends a bill", Note: "Twelve monthly payments. Due only if at least one full-time employee bought subsidised coverage. It cannot be deducted.", Period: "year", Rule: "AcaPaymentNoCoverageYear", Settles: "month", PeriodLaw: "IRC 4980H(c)(1)"},
	{ID: "fullTime", Shown: "assumption", Label: "All employees work at least 30 hours a week, and last year's headcount was the same as this year's.", Period: "year"},
	{ID: "zoneRooms", Shown: "hidden", Period: "year"},
	{ID: "zoneFood", Shown: "hidden", Period: "year"},
	{ID: "goodsStateTax", Shown: "tax", Label: "Florida sales tax on goods and services", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "FloridaSalesTaxStatePart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "goodsCountyTax", Shown: "tax", Label: "Miami-Dade sales surtax on goods and services", Government: "miami-dade", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "MiamiDadeSalesTaxCountyPart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "roomsStateTax", Shown: "tax", Label: "Florida sales tax on rooms", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "FloridaSalesTaxStatePart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "roomsCountyTax", Shown: "tax", Label: "Miami-Dade sales surtax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "MiamiDadeSalesTaxCountyPart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "roomTourist", Shown: "tax", Label: "Tourist development tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "TouristDevelopmentTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomSports", Shown: "tax", Label: "Professional sports facility tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "ProfessionalSportsTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomConvention", Shown: "tax", Label: "Convention development tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "ConventionDevelopmentTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomMiamiBeach", Shown: "tax", Label: "Miami Beach resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "MiamiBeachResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomBalHarbour", Shown: "tax", Label: "Bal Harbour resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "BalHarbourResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomSurfside", Shown: "tax", Label: "Surfside resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 30th of the month after the sale", Period: "year", Rule: "SurfsideResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "foodStateTax", Shown: "tax", Label: "Florida sales tax on food and drink", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "FloridaSalesTaxStatePart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodCountyTax", Shown: "tax", Label: "Miami-Dade sales surtax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "MiamiDadeSalesTaxCountyPart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodPeriod", Shown: "assumption", Label: "The annual estimate assumes the February revenue test applies to all food sales. Use individual sales for January changes or new establishments.", Period: "year"},
	{ID: "foodHotel", Shown: "tax", Label: "Hotel food and drink tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "HotelFoodBeverageTax", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodHomeless", Shown: "taxIfDue", Label: "Homeless and domestic violence tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Note: "The establishment serves alcohol and must collect for this period.", Period: "year", Rule: "HomelessDomesticViolenceTax", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodMiamiBeach", Shown: "tax", Label: "Miami Beach resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "MiamiBeachResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodBalHarbour", Shown: "tax", Label: "Bal Harbour resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "BalHarbourResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodSurfside", Shown: "tax", Label: "Surfside resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 30th of the month after the sale", Period: "year", Rule: "SurfsideResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "allSales", Shown: "hidden", Period: "year"},
	{ID: "salesOnTotal", Shown: "assumption", Label: "Sales taxes are computed on the year's total. Your returns add up tax charged on each receipt, so they can differ by some cents, and by more if you sell single items for over $5,000 (the county surtax stops there).", Period: "year"},
	{ID: "noAllowance", Shown: "assumption", Label: "The collection allowance for filing sales tax returns on time is not subtracted.", Period: "year"},
	{ID: "owned", Shown: "hidden", Period: "bill"},
	{ID: "row", Shown: "hidden", Period: "bill"},
	{ID: "landSchools", Shown: "tax", Label: "Property tax on land and buildings: schools", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxSchools2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "landCounty", Shown: "tax", Label: "Property tax on land and buildings: county", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxCounty2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "landCity", Shown: "tax", Label: "Property tax on land and buildings: city or unincorporated area", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxCity2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "landRegional", Shown: "tax", Label: "Property tax on land and buildings: regional districts", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxRegional2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "taxedEquipment", Shown: "hidden", Period: "bill", Rule: "FloridaTangibleTaxableValue", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "equipmentSchools", Shown: "tax", Label: "Property tax on equipment: schools", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxSchools2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "equipmentCounty", Shown: "tax", Label: "Property tax on equipment: county", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxCounty2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "equipmentCity", Shown: "tax", Label: "Property tax on equipment: city or unincorporated area", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxCity2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "equipmentRegional", Shown: "tax", Label: "Property tax on equipment: regional districts", Government: "miami-dade", PaidBy: "business", Form: "Tax bill from the Tax Collector", Due: "From November 1; late on April 1", Period: "bill", Rule: "PropertyTaxRegional2026", Settles: "bill", PeriodLaw: "s. 192.042(1), Fla. Stat. (2026)"},
	{ID: "smallEquipment", Shown: "assumption", Label: "Equipment worth $25,000 or less is not taxed, if you file Form DR-405 on time.", Period: "year"},
	{ID: "noDiscount", Shown: "assumption", Label: "Property tax is shown before the discount for paying early (4% in November) and without fees such as waste collection that appear on the same bill.", Period: "year"},
	{ID: "propertyTax", Shown: "hidden", Period: "year"},
	{ID: "incomeRevenue", Shown: "income", Label: "Revenue", Note: "Without the sales taxes collected from customers.", Period: "year"},
	{ID: "lessExpenses", Shown: "income", Label: "Business expenses", Period: "year"},
	{ID: "lessWages", Shown: "income", Label: "Wages", Period: "year"},
	{ID: "lessEmployerTax", Shown: "income", Label: "Employer's payroll taxes", Period: "year"},
	{ID: "lessPropertyTax", Shown: "income", Label: "Property taxes", Period: "year"},
	{ID: "profit", Shown: "result", Label: "Profit before income taxes", Period: "year"},
	{ID: "deductible", Shown: "assumption", Label: "All expenses you entered are deductible this year. Credits, losses from earlier years and special deductions are not included.", Period: "year"},
	{ID: "fraction", Shown: "hidden", Period: "year", Rule: "FloridaApportionmentFraction", Settles: "year", PeriodLaw: "s. 220.11(1), Fla. Stat. (2026)"},
	{ID: "floridaCorporate", Shown: "tax", Label: "Florida corporate income tax", Government: "florida", PaidBy: "business", Form: "Form F-1120", Due: "May 1, 2027", Note: "Computed first, because the federal tax allows a deduction for it.", Period: "year", Rule: "FloridaCorporateIncomeTax", Settles: "year", PeriodLaw: "s. 220.11(1), Fla. Stat. (2026)"},
	{ID: "lessFlorida", Shown: "income", Label: "Florida corporate income tax", Note: "Deductible for the federal tax, but not for Florida's own.", Period: "year"},
	{ID: "federalTaxable", Shown: "result", Label: "Federal taxable income", Period: "year"},
	{ID: "federalCorporate", Shown: "tax", Label: "Federal corporate income tax", Government: "federal", PaidBy: "business", Form: "Form 1120", Due: "April 15, 2027", Note: "Estimated payments are due on April 15, June 15, September 15 and December 15, 2026.", Period: "year", Rule: "FederalCorporateTaxAfterFlorida", Settles: "year", PeriodLaw: "IRC 11(a)"},
	{ID: "lessFederal", Shown: "income", Label: "Federal corporate income tax", Period: "year"},
	{ID: "afterTaxes", Shown: "result", Label: "Profit after income taxes", Period: "year"},
	{ID: "onlyFlorida", Shown: "assumption", Label: "The corporation does business only in Florida.", Period: "year"},
	{ID: "noDividends", Shown: "assumption", Label: "Dividends are not included. Owners pay their own tax on them.", Period: "year"},
	{ID: "joint", Shown: "hidden", Period: "year"},
	{ID: "gain", Shown: "hidden", Period: "year"},
	{ID: "ownSelfEmployment", Shown: "tax", Label: "Self-employment tax", Government: "federal", PaidBy: "owner", Form: "Schedule SE", Due: "April 15, 2027", Note: "Social Security and Medicare for the owner.", Period: "year", Rule: "SelfEmploymentTax", Settles: "year", PeriodLaw: "IRC 1401(a)"},
	{ID: "netEarnings", Shown: "hidden", Period: "year", Rule: "SelfEmploymentNetEarnings", Settles: "year", PeriodLaw: "IRC 1401(a)"},
	{ID: "ownAdditionalMedicare", Shown: "taxIfDue", Label: "Additional Medicare Tax", Government: "federal", PaidBy: "owner", Form: "Form 8959", Due: "April 15, 2027", Note: "On the owner's wages and business earnings together. Tax an employer already withheld counts as paid.", Period: "year", Rule: "AdditionalMedicareLiability", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "lessSelfEmployment", Shown: "income", Label: "Self-employment tax", Note: "Half of it is deducted from the owner's income.", Period: "year"},
	{ID: "sCorporation", Shown: "assumption", Label: "The S corporation pays no income tax itself. One owner holds all shares, takes a reasonable salary (included in the payroll) and reports the profit on their own return.", Period: "year"},
	{ID: "lossNotAllowed", Shown: "incomeIfAny", Label: "Loss that cannot be used this year", Note: "Carried to later years.", Period: "year", Rule: "ExcessBusinessLoss", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "ownerIncome", Shown: "hidden", Period: "year"},
	{ID: "otherOwnerIncome", Shown: "income", Label: "Owner's other income", Period: "year"},
	{ID: "beforeDeduction", Shown: "result", Label: "Taxable income before the business income deduction", Note: "After the standard deduction.", Period: "year", Rule: "OwnerTaxableIncome", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "qualifiedSole", Shown: "hidden", Period: "year", Rule: "QualifiedBusinessIncome", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "qualifiedShare", Shown: "hidden", Period: "year"},
	{ID: "qualified", Shown: "hidden", Period: "year"},
	{ID: "wagesPaid", Shown: "hidden", Period: "year"},
	{ID: "businessDeduction", Shown: "hidden", Period: "year", Rule: "QbiDeduction", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "lessDeduction", Shown: "income", Label: "Business income deduction", Note: "Up to 20% of qualified business income.", Period: "year"},
	{ID: "ownerTaxable", Shown: "result", Label: "Owner's taxable income", Period: "year", Rule: "OwnerTaxableIncome", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "taxableWithout", Shown: "hidden", Period: "year", Rule: "OwnerTaxableIncome", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "taxWithout", Shown: "hidden", Period: "year", Rule: "IndividualIncomeTax", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "ownIncomeTax", Shown: "tax", Label: "Owner's income tax", Government: "federal", PaidBy: "owner", Form: "Form 1040", Due: "April 15, 2027", Note: "On the owner's whole return, including other income.", Period: "year", Rule: "IndividualIncomeTax", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "ownIncomeTaxResult", Shown: "result", Label: "Owner's income tax", Period: "year"},
	{ID: "causedByBusiness", Shown: "income", Label: "Part caused by this business", Note: "The tax above less the tax the owner would pay without the business.", Period: "year"},
	{ID: "noStateTax", Shown: "assumption", Label: "Florida has no personal income tax.", Period: "year"},
	{ID: "simpleReturn", Shown: "assumption", Label: "The owner takes part in the business, uses the standard deduction, and has no capital gains, dependents or credits. The alternative minimum tax is not checked.", Period: "year"},
	{ID: "wageLimit", Shown: "assumption", Label: "The deduction limit for higher incomes counts the wages paid but not the cost of buildings and equipment, which can only raise it.", Period: "year"},
	{ID: "leftOut", Shown: "assumption", Label: "Not included: the local business tax, licence fees, and taxes on particular products such as fuel, alcohol and tobacco. The portal's rule list has calculators for many of them.", Period: "year"},
	{ID: "federalBusiness", Shown: "hidden", Period: "year"},
	{ID: "federalOwner", Shown: "hidden", Period: "year"},
	{ID: "federalCollected", Shown: "hidden", Period: "year"},
	{ID: "floridaBusiness", Shown: "hidden", Period: "year"},
	{ID: "floridaOwner", Shown: "hidden", Period: "year"},
	{ID: "floridaCollected", Shown: "hidden", Period: "year", Estimate: true},
	{ID: "countyBusiness", Shown: "hidden", Period: "year"},
	{ID: "countyOwner", Shown: "hidden", Period: "year"},
	{ID: "countyCollected", Shown: "hidden", Period: "year", Estimate: true},
	{ID: "allBusiness", Shown: "hidden", Period: "year"},
	{ID: "allOwner", Shown: "hidden", Period: "year"},
	{ID: "allCollected", Shown: "hidden", Period: "year", Estimate: true},
}

// FreelancerReturnOtherPeriodNotStated is the value of FreelancerReturnPlan.OtherPeriod when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOtherPeriodNotStated = 2

// FreelancerReturnNotUsResidentNotStated is the value of FreelancerReturnPlan.NotUsResident when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnNotUsResidentNotStated = 2

// FreelancerReturnMarriedNotStated is the value of FreelancerReturnPlan.Married when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnMarriedNotStated = 2

// FreelancerReturnOtherStatusNotStated is the value of FreelancerReturnPlan.OtherStatus when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOtherStatusNotStated = 2

// FreelancerReturnDependentNotStated is the value of FreelancerReturnPlan.Dependent when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnDependentNotStated = 2

// FreelancerReturnOwnDependentsNotStated is the value of FreelancerReturnPlan.OwnDependents when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOwnDependentsNotStated = 2

// FreelancerReturnRelativeNotStated is the value of FreelancerReturnPlan.Relative when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnRelativeNotStated = 2

// FreelancerReturnSeniorNotStated is the value of FreelancerReturnPlan.Senior when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSeniorNotStated = 2

// FreelancerReturnBlindNotStated is the value of FreelancerReturnPlan.Blind when the user did not say.
// The plan refuses it if a tax depends on the answer.
const FreelancerReturnBlindNotStated = 2

// FreelancerReturnNotSoleOwnerNotStated is the value of FreelancerReturnPlan.NotSoleOwner when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnNotSoleOwnerNotStated = 2

// FreelancerReturnOtherBusinessNotStated is the value of FreelancerReturnPlan.OtherBusiness when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOtherBusinessNotStated = 2

// FreelancerReturnNotActiveNotStated is the value of FreelancerReturnPlan.NotActive when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnNotActiveNotStated = 2

// FreelancerReturnOwnWorkNotStated is the value of FreelancerReturnPlan.OwnWork when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOwnWorkNotStated = 2

// FreelancerReturnSpecialWorkNotStated is the value of FreelancerReturnPlan.SpecialWork when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSpecialWorkNotStated = 2

// FreelancerReturnFormerEmployerNotStated is the value of FreelancerReturnPlan.FormerEmployer when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnFormerEmployerNotStated = 2

// FreelancerReturnCooperativeNotStated is the value of FreelancerReturnPlan.Cooperative when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnCooperativeNotStated = 2

// FreelancerReturnLossesCarriedNotStated is the value of FreelancerReturnPlan.LossesCarried when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnLossesCarriedNotStated = 2

// FreelancerReturnForeignNotStated is the value of FreelancerReturnPlan.Foreign when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnForeignNotStated = 2

// FreelancerReturnInventoryNotStated is the value of FreelancerReturnPlan.Inventory when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnInventoryNotStated = 2

// FreelancerReturnSpecialIncomeNotStated is the value of FreelancerReturnPlan.SpecialIncome when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSpecialIncomeNotStated = 2

// FreelancerReturnReceiptsWrongNotStated is the value of FreelancerReturnPlan.ReceiptsWrong when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnReceiptsWrongNotStated = 2

// FreelancerReturnRefundsNotStated is the value of FreelancerReturnPlan.Refunds when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnRefundsNotStated = 2

// FreelancerReturnExpensesWrongNotStated is the value of FreelancerReturnPlan.ExpensesWrong when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnExpensesWrongNotStated = 2

// FreelancerReturnOwnCostsNotStated is the value of FreelancerReturnPlan.OwnCosts when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOwnCostsNotStated = 2

// FreelancerReturnPaymentsWrongNotStated is the value of FreelancerReturnPlan.PaymentsWrong when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnPaymentsWrongNotStated = 2

// FreelancerReturnExtensionPaymentNotStated is the value of FreelancerReturnPlan.ExtensionPayment when
// the user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnExtensionPaymentNotStated = 2

// FreelancerReturnWagesNotStated is the value of FreelancerReturnPlan.Wages when the user did not say.
// The plan refuses it if a tax depends on the answer.
const FreelancerReturnWagesNotStated = 2

// FreelancerReturnInvestmentsNotStated is the value of FreelancerReturnPlan.Investments when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnInvestmentsNotStated = 2

// FreelancerReturnOtherIncomeNotStated is the value of FreelancerReturnPlan.OtherIncome when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOtherIncomeNotStated = 2

// FreelancerReturnScheduleK1NotStated is the value of FreelancerReturnPlan.ScheduleK1 when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnScheduleK1NotStated = 2

// FreelancerReturnHealthEmployerNotStated is the value of FreelancerReturnPlan.HealthEmployer when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnHealthEmployerNotStated = 2

// FreelancerReturnHealthPolicyNotStated is the value of FreelancerReturnPlan.HealthPolicy when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnHealthPolicyNotStated = 2

// FreelancerReturnHealthOthersNotStated is the value of FreelancerReturnPlan.HealthOthers when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnHealthOthersNotStated = 2

// FreelancerReturnHealthKindNotStated is the value of FreelancerReturnPlan.HealthKind when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnHealthKindNotStated = 2

// FreelancerReturnLongTermCareNotStated is the value of FreelancerReturnPlan.LongTermCare when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnLongTermCareNotStated = 2

// FreelancerReturnHealthYearNotStated is the value of FreelancerReturnPlan.HealthYear when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnHealthYearNotStated = 2

// FreelancerReturnHealthRefundNotStated is the value of FreelancerReturnPlan.HealthRefund when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnHealthRefundNotStated = 2

// FreelancerReturnSepStaffNotStated is the value of FreelancerReturnPlan.SepStaff when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSepStaffNotStated = 2

// FreelancerReturnSepRothNotStated is the value of FreelancerReturnPlan.SepRoth when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSepRothNotStated = 2

// FreelancerReturnSepRateBelowNotStated is the value of FreelancerReturnPlan.SepRateBelow when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSepRateBelowNotStated = 2

// FreelancerReturnSepSpecialNotStated is the value of FreelancerReturnPlan.SepSpecial when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSepSpecialNotStated = 2

// FreelancerReturnSepLateNotStated is the value of FreelancerReturnPlan.SepLate when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSepLateNotStated = 2

// FreelancerReturnSepOtherYearNotStated is the value of FreelancerReturnPlan.SepOtherYear when the
// user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnSepOtherYearNotStated = 2

// FreelancerReturnItemizesNotStated is the value of FreelancerReturnPlan.Itemizes when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnItemizesNotStated = 2

// FreelancerReturnCharityNotStated is the value of FreelancerReturnPlan.Charity when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnCharityNotStated = 2

// FreelancerReturnMarketplaceNotStated is the value of FreelancerReturnPlan.Marketplace when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnMarketplaceNotStated = 2

// FreelancerReturnRetirementNotStated is the value of FreelancerReturnPlan.Retirement when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnRetirementNotStated = 2

// FreelancerReturnOtherAdjustmentsNotStated is the value of FreelancerReturnPlan.OtherAdjustments when
// the user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOtherAdjustmentsNotStated = 2

// FreelancerReturnTipsNotStated is the value of FreelancerReturnPlan.Tips when the user did not say.
// The plan refuses it if a tax depends on the answer.
const FreelancerReturnTipsNotStated = 2

// FreelancerReturnOvertimeNotStated is the value of FreelancerReturnPlan.Overtime when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOvertimeNotStated = 2

// FreelancerReturnCarLoanNotStated is the value of FreelancerReturnPlan.CarLoan when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnCarLoanNotStated = 2

// FreelancerReturnCreditsNotStated is the value of FreelancerReturnPlan.Credits when the user did not
// say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnCreditsNotStated = 2

// FreelancerReturnOtherTaxesNotStated is the value of FreelancerReturnPlan.OtherTaxes when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnOtherTaxesNotStated = 2

// FreelancerReturnLatePenaltyNotStated is the value of FreelancerReturnPlan.LatePenalty when the user
// did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnLatePenaltyNotStated = 2

// FreelancerReturnMinimumTaxItemsNotStated is the value of FreelancerReturnPlan.MinimumTaxItems when
// the user did not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnMinimumTaxItemsNotStated = 2

// FreelancerReturnWithheldNotStated is the value of FreelancerReturnPlan.Withheld when the user did
// not say. The plan refuses it if a tax depends on the answer.
const FreelancerReturnWithheldNotStated = 2

// FreelancerReturnPlan holds the inputs of the plan for the 2026 federal return of a single US
// freelancer with one business and no other income, in whole dollars. It refuses a case that needs a
// rule it does not have.
type FreelancerReturnPlan struct {
	GrossReceipts     int64 // Gross receipts of the business for the year
	Expenses          int64 // All deductible expenses of the business for the year
	EstimatedPayments int64 // Estimated tax paid for 2026
	HealthPremiums    int64 // Premiums paid in 2026 for the owner's own medical, dental and vision insurance
	SepContribution   int64 // Contribution to the owner's own SEP for 2026
	OtherPeriod       int64 // Is the return for anything other than the calendar year 2026?: 0 No, 1 Yes, 2 Not stated
	NotUsResident     int64 // Were you a nonresident or dual-status alien, or a resident of a US territory, at any time in 2026, or did any of your income come from a territory?: 0 No, 1 Yes, 2 Not stated
	Married           int64 // Were you married or in a registered domestic partnership at any time in 2026?: 0 No, 1 Yes, 2 Not stated
	OtherStatus       int64 // Do you file with any status other than Single, such as head of household?: 0 No, 1 Yes, 2 Not stated
	Dependent         int64 // Can someone else claim you as a dependent?: 0 No, 1 Yes, 2 Not stated
	OwnDependents     int64 // Do you have a child or another dependent?: 0 No, 1 Yes, 2 Not stated
	Relative          int64 // Did a brother, sister, niece, nephew or other younger relative, or a disabled relative of any age, live with you for more than half of 2026?: 0 No, 1 Yes, 2 Not stated
	Senior            int64 // Were you born before January 2, 1962?: 0 No, 1 Yes, 2 Not stated
	Blind             int64 // On December 31, 2026, were you blind, or was your sight 20/200 or less in the better eye with glasses, or your field of vision 20 degrees or less?: 0 No, 1 Yes, 2 Not stated
	NotSoleOwner      int64 // Is the business a partnership or a corporation, or is it taxed as one?: 0 No, 1 Yes, 2 Not stated
	OtherBusiness     int64 // Do you have a second business, a farm, or a share in a partnership or S corporation?: 0 No, 1 Yes, 2 Not stated
	NotActive         int64 // Is it a hobby, or a business in which you do not materially participate?: 0 No, 1 Yes, 2 Not stated
	OwnWork           int64 // Does the business earn its money mainly from something other than your own work, such as equipment or money you invested?: 0 No, 1 Yes, 2 Not stated
	SpecialWork       int64 // Are you a minister, a member of a religious order, a church or statutory employee, a notary public or a public official, or is part of your pay exempt from self-employment tax, or do you use an optional method for it?: 0 No, 1 Yes, 2 Not stated
	FormerEmployer    int64 // Do you do the same work for a company that employed you in the last three years?: 0 No, 1 Yes, 2 Not stated
	Cooperative       int64 // Are you a patron of an agricultural or horticultural cooperative?: 0 No, 1 Yes, 2 Not stated
	LossesCarried     int64 // Do you carry a loss from an earlier year into 2026?: 0 No, 1 Yes, 2 Not stated
	Foreign           int64 // Did you earn any of the income outside the United States, or pay foreign tax?: 0 No, 1 Yes, 2 Not stated
	Inventory         int64 // Do you make or resell goods and keep a stock of them?: 0 No, 1 Yes, 2 Not stated
	SpecialIncome     int64 // Does a special tax rule apply to some of the income: tribal fishing rights, a long-term contract, gains on foreign currency, or averaging for farming and fishing?: 0 No, 1 Yes, 2 Not stated
	ReceiptsWrong     int64 // Does your total of gross receipts leave out anything you earned in 2026 (cash, crypto, work without a Form 1099), or include money that belongs to another year?: 0 No, 1 Yes, 2 Not stated
	Refunds           int64 // Did you give any customer money back in 2026?: 0 No, 1 Yes, 2 Not stated
	ExpensesWrong     int64 // Does your total of expenses include personal costs, private or commuting miles, meals in full, equipment that has to be depreciated, or anything twice? Or is a cost missing that you want to deduct, such as a home office?: 0 No, 1 Yes, 2 Not stated
	OwnCosts          int64 // Did you count your own health insurance or retirement savings among the expenses?: 0 No, 1 Yes, 2 Not stated
	PaymentsWrong     int64 // Does your total of estimated tax include state tax or payments made together with a former spouse, or leave out a refund from 2025 that you left with the IRS?: 0 No, 1 Yes, 2 Not stated
	ExtensionPayment  int64 // Did you pay any 2026 tax together with a request for more time to file?: 0 No, 1 Yes, 2 Not stated
	Wages             int64 // Did you have wages, tips or other pay from a job in 2026?: 0 No, 1 Yes, 2 Not stated
	Investments       int64 // Did you have interest, dividends, or gains or losses from selling anything, digital assets included?: 0 No, 1 Yes, 2 Not stated
	OtherIncome       int64 // Did you have any other income, taxed or not: rent, a pension, a withdrawal or rollover from a retirement account, Social Security, unemployment pay, alimony, prizes, cancelled debt?: 0 No, 1 Yes, 2 Not stated
	ScheduleK1        int64 // Did you get a Schedule K-1 from anyone, such as an estate, a trust or a partnership?: 0 No, 1 Yes, 2 Not stated
	HealthEmployer    int64 // Could you have joined a health plan that an employer helps to pay for in any month of the premiums you entered? A former employer or a spouse's employer counts too.: 0 No, 1 Yes, 2 Not stated
	HealthPolicy      int64 // Is any of these health policies in someone else's name, or kept from a former job?: 0 No, 1 Yes, 2 Not stated
	HealthOthers      int64 // Do the premiums cover anyone besides you?: 0 No, 1 Yes, 2 Not stated
	HealthKind        int64 // Do the premiums include anything other than medical, dental or vision insurance?: 0 No, 1 Yes, 2 Not stated
	LongTermCare      int64 // Do the premiums include long-term care insurance?: 0 No, 1 Yes, 2 Not stated
	HealthYear        int64 // Were any of the premiums paid outside 2026, or for months outside 2026 or before the business began?: 0 No, 1 Yes, 2 Not stated
	HealthRefund      int64 // Did someone else pay part of the premiums, or did you get any of the money back?: 0 No, 1 Yes, 2 Not stated
	SepStaff          int64 // Do you have a SEP, and did you have employees in 2026?: 0 No, 1 Yes, 2 Not stated
	SepRoth           int64 // Did any of the SEP contribution go into a Roth account?: 0 No, 1 Yes, 2 Not stated
	SepRateBelow      int64 // Does your SEP agreement set a rate below 25%, and is your contribution higher than that rate allows?: 0 No, 1 Yes, 2 Not stated
	SepSpecial        int64 // Does your SEP let you set aside salary (SARSEP), or does it run on a year other than the calendar year?: 0 No, 1 Yes, 2 Not stated
	SepLate           int64 // Was or will any of the SEP contribution be paid after the due date of your 2026 return, with extensions?: 0 No, 1 Yes, 2 Not stated
	SepOtherYear      int64 // Is any of the SEP contribution for another year, or left over from an earlier year?: 0 No, 1 Yes, 2 Not stated
	Itemizes          int64 // Do you want to itemize deductions (mortgage interest, state taxes, medical costs) or claim a disaster loss?: 0 No, 1 Yes, 2 Not stated
	Charity           int64 // Did you give money to charity that you want to deduct?: 0 No, 1 Yes, 2 Not stated
	Marketplace       int64 // Did you have Marketplace health insurance (HealthCare.gov or a state exchange) with a premium tax credit, or might you be entitled to one?: 0 No, 1 Yes, 2 Not stated
	Retirement        int64 // Did you pay, or will you pay, into another retirement plan for 2026, such as a solo 401(k), a SIMPLE or an IRA?: 0 No, 1 Yes, 2 Not stated
	OtherAdjustments  int64 // Do you want to deduct anything else: a health savings account, student loan interest, alimony paid, an early withdrawal penalty, teaching supplies, a military move, travel as a reservist, repaid benefits, or anything else on Schedule 1?: 0 No, 1 Yes, 2 Not stated
	Tips              int64 // Did your customers pay you tips?: 0 No, 1 Yes, 2 Not stated
	Overtime          int64 // Was any overtime pay reported to you on a Form 1099?: 0 No, 1 Yes, 2 Not stated
	CarLoan           int64 // Did you pay interest on a loan for a new car?: 0 No, 1 Yes, 2 Not stated
	Credits           int64 // Do you want to claim a credit: earned income, education, child care, energy, electric vehicle, adoption, retirement savings, business credits?: 0 No, 1 Yes, 2 Not stated
	OtherTaxes        int64 // Do you owe a tax besides income tax, self-employment tax and Additional Medicare Tax: for a household employee, an early withdrawal from a retirement or health account, the repayment of a credit, interest on a long-term contract, or anything else on Schedule 2?: 0 No, 1 Yes, 2 Not stated
	LatePenalty       int64 // Do you want the penalty for paying too little estimated tax (Form 2210) included in what you owe?: 0 No, 1 Yes, 2 Not stated
	MinimumTaxItems   int64 // Did you exercise incentive stock options, or have other items for the alternative minimum tax?: 0 No, 1 Yes, 2 Not stated
	Withheld          int64 // Did anyone withhold federal income tax from a payment to you?: 0 No, 1 Yes, 2 Not stated
}

// FreelancerReturnAnswer holds the named results of FreelancerReturnPlan.
type FreelancerReturnAnswer struct {
	Answer
	TotalTax   int64
	Overpaid   int64
	BalanceDue int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p FreelancerReturnPlan) Run() (*FreelancerReturnAnswer, error) {
	grossReceipts := p.GrossReceipts
	expenses := p.Expenses
	estimatedPayments := p.EstimatedPayments
	healthPremiums := p.HealthPremiums
	sepContribution := p.SepContribution
	otherPeriod := p.OtherPeriod
	notUsResident := p.NotUsResident
	married := p.Married
	otherStatus := p.OtherStatus
	dependent := p.Dependent
	ownDependents := p.OwnDependents
	relative := p.Relative
	senior := p.Senior
	blind := p.Blind
	notSoleOwner := p.NotSoleOwner
	otherBusiness := p.OtherBusiness
	notActive := p.NotActive
	ownWork := p.OwnWork
	specialWork := p.SpecialWork
	formerEmployer := p.FormerEmployer
	cooperative := p.Cooperative
	lossesCarried := p.LossesCarried
	foreign := p.Foreign
	inventory := p.Inventory
	specialIncome := p.SpecialIncome
	receiptsWrong := p.ReceiptsWrong
	refunds := p.Refunds
	expensesWrong := p.ExpensesWrong
	ownCosts := p.OwnCosts
	paymentsWrong := p.PaymentsWrong
	extensionPayment := p.ExtensionPayment
	wages := p.Wages
	investments := p.Investments
	otherIncome := p.OtherIncome
	scheduleK1 := p.ScheduleK1
	healthEmployer := p.HealthEmployer
	healthPolicy := p.HealthPolicy
	healthOthers := p.HealthOthers
	healthKind := p.HealthKind
	longTermCare := p.LongTermCare
	healthYear := p.HealthYear
	healthRefund := p.HealthRefund
	sepStaff := p.SepStaff
	sepRoth := p.SepRoth
	sepRateBelow := p.SepRateBelow
	sepSpecial := p.SepSpecial
	sepLate := p.SepLate
	sepOtherYear := p.SepOtherYear
	itemizes := p.Itemizes
	charity := p.Charity
	marketplace := p.Marketplace
	retirement := p.Retirement
	otherAdjustments := p.OtherAdjustments
	tips := p.Tips
	overtime := p.Overtime
	carLoan := p.CarLoan
	credits := p.Credits
	otherTaxes := p.OtherTaxes
	latePenalty := p.LatePenalty
	minimumTaxItems := p.MinimumTaxItems
	withheld := p.Withheld
	if grossReceipts < 0 || grossReceipts > 10_000_000_000 {
		return nil, &RangeError{"FreelancerReturn", "grossReceipts", grossReceipts, 0, 10_000_000_000}
	}
	if expenses < 0 || expenses > 10_000_000_000 {
		return nil, &RangeError{"FreelancerReturn", "expenses", expenses, 0, 10_000_000_000}
	}
	if estimatedPayments < 0 || estimatedPayments > 10_000_000_000 {
		return nil, &RangeError{"FreelancerReturn", "estimatedPayments", estimatedPayments, 0, 10_000_000_000}
	}
	if healthPremiums < 0 || healthPremiums > 10_000_000_000 {
		return nil, &RangeError{"FreelancerReturn", "healthPremiums", healthPremiums, 0, 10_000_000_000}
	}
	if sepContribution < 0 || sepContribution > 10_000_000_000 {
		return nil, &RangeError{"FreelancerReturn", "sepContribution", sepContribution, 0, 10_000_000_000}
	}
	if otherPeriod < 0 || otherPeriod > 2 {
		return nil, &RangeError{"FreelancerReturn", "otherPeriod", otherPeriod, 0, 2}
	}
	if notUsResident < 0 || notUsResident > 2 {
		return nil, &RangeError{"FreelancerReturn", "notUsResident", notUsResident, 0, 2}
	}
	if married < 0 || married > 2 {
		return nil, &RangeError{"FreelancerReturn", "married", married, 0, 2}
	}
	if otherStatus < 0 || otherStatus > 2 {
		return nil, &RangeError{"FreelancerReturn", "otherStatus", otherStatus, 0, 2}
	}
	if dependent < 0 || dependent > 2 {
		return nil, &RangeError{"FreelancerReturn", "dependent", dependent, 0, 2}
	}
	if ownDependents < 0 || ownDependents > 2 {
		return nil, &RangeError{"FreelancerReturn", "ownDependents", ownDependents, 0, 2}
	}
	if relative < 0 || relative > 2 {
		return nil, &RangeError{"FreelancerReturn", "relative", relative, 0, 2}
	}
	if senior < 0 || senior > 2 {
		return nil, &RangeError{"FreelancerReturn", "senior", senior, 0, 2}
	}
	if blind < 0 || blind > 2 {
		return nil, &RangeError{"FreelancerReturn", "blind", blind, 0, 2}
	}
	if notSoleOwner < 0 || notSoleOwner > 2 {
		return nil, &RangeError{"FreelancerReturn", "notSoleOwner", notSoleOwner, 0, 2}
	}
	if otherBusiness < 0 || otherBusiness > 2 {
		return nil, &RangeError{"FreelancerReturn", "otherBusiness", otherBusiness, 0, 2}
	}
	if notActive < 0 || notActive > 2 {
		return nil, &RangeError{"FreelancerReturn", "notActive", notActive, 0, 2}
	}
	if ownWork < 0 || ownWork > 2 {
		return nil, &RangeError{"FreelancerReturn", "ownWork", ownWork, 0, 2}
	}
	if specialWork < 0 || specialWork > 2 {
		return nil, &RangeError{"FreelancerReturn", "specialWork", specialWork, 0, 2}
	}
	if formerEmployer < 0 || formerEmployer > 2 {
		return nil, &RangeError{"FreelancerReturn", "formerEmployer", formerEmployer, 0, 2}
	}
	if cooperative < 0 || cooperative > 2 {
		return nil, &RangeError{"FreelancerReturn", "cooperative", cooperative, 0, 2}
	}
	if lossesCarried < 0 || lossesCarried > 2 {
		return nil, &RangeError{"FreelancerReturn", "lossesCarried", lossesCarried, 0, 2}
	}
	if foreign < 0 || foreign > 2 {
		return nil, &RangeError{"FreelancerReturn", "foreign", foreign, 0, 2}
	}
	if inventory < 0 || inventory > 2 {
		return nil, &RangeError{"FreelancerReturn", "inventory", inventory, 0, 2}
	}
	if specialIncome < 0 || specialIncome > 2 {
		return nil, &RangeError{"FreelancerReturn", "specialIncome", specialIncome, 0, 2}
	}
	if receiptsWrong < 0 || receiptsWrong > 2 {
		return nil, &RangeError{"FreelancerReturn", "receiptsWrong", receiptsWrong, 0, 2}
	}
	if refunds < 0 || refunds > 2 {
		return nil, &RangeError{"FreelancerReturn", "refunds", refunds, 0, 2}
	}
	if expensesWrong < 0 || expensesWrong > 2 {
		return nil, &RangeError{"FreelancerReturn", "expensesWrong", expensesWrong, 0, 2}
	}
	if ownCosts < 0 || ownCosts > 2 {
		return nil, &RangeError{"FreelancerReturn", "ownCosts", ownCosts, 0, 2}
	}
	if paymentsWrong < 0 || paymentsWrong > 2 {
		return nil, &RangeError{"FreelancerReturn", "paymentsWrong", paymentsWrong, 0, 2}
	}
	if extensionPayment < 0 || extensionPayment > 2 {
		return nil, &RangeError{"FreelancerReturn", "extensionPayment", extensionPayment, 0, 2}
	}
	if wages < 0 || wages > 2 {
		return nil, &RangeError{"FreelancerReturn", "wages", wages, 0, 2}
	}
	if investments < 0 || investments > 2 {
		return nil, &RangeError{"FreelancerReturn", "investments", investments, 0, 2}
	}
	if otherIncome < 0 || otherIncome > 2 {
		return nil, &RangeError{"FreelancerReturn", "otherIncome", otherIncome, 0, 2}
	}
	if scheduleK1 < 0 || scheduleK1 > 2 {
		return nil, &RangeError{"FreelancerReturn", "scheduleK1", scheduleK1, 0, 2}
	}
	if healthEmployer < 0 || healthEmployer > 2 {
		return nil, &RangeError{"FreelancerReturn", "healthEmployer", healthEmployer, 0, 2}
	}
	if healthPolicy < 0 || healthPolicy > 2 {
		return nil, &RangeError{"FreelancerReturn", "healthPolicy", healthPolicy, 0, 2}
	}
	if healthOthers < 0 || healthOthers > 2 {
		return nil, &RangeError{"FreelancerReturn", "healthOthers", healthOthers, 0, 2}
	}
	if healthKind < 0 || healthKind > 2 {
		return nil, &RangeError{"FreelancerReturn", "healthKind", healthKind, 0, 2}
	}
	if longTermCare < 0 || longTermCare > 2 {
		return nil, &RangeError{"FreelancerReturn", "longTermCare", longTermCare, 0, 2}
	}
	if healthYear < 0 || healthYear > 2 {
		return nil, &RangeError{"FreelancerReturn", "healthYear", healthYear, 0, 2}
	}
	if healthRefund < 0 || healthRefund > 2 {
		return nil, &RangeError{"FreelancerReturn", "healthRefund", healthRefund, 0, 2}
	}
	if sepStaff < 0 || sepStaff > 2 {
		return nil, &RangeError{"FreelancerReturn", "sepStaff", sepStaff, 0, 2}
	}
	if sepRoth < 0 || sepRoth > 2 {
		return nil, &RangeError{"FreelancerReturn", "sepRoth", sepRoth, 0, 2}
	}
	if sepRateBelow < 0 || sepRateBelow > 2 {
		return nil, &RangeError{"FreelancerReturn", "sepRateBelow", sepRateBelow, 0, 2}
	}
	if sepSpecial < 0 || sepSpecial > 2 {
		return nil, &RangeError{"FreelancerReturn", "sepSpecial", sepSpecial, 0, 2}
	}
	if sepLate < 0 || sepLate > 2 {
		return nil, &RangeError{"FreelancerReturn", "sepLate", sepLate, 0, 2}
	}
	if sepOtherYear < 0 || sepOtherYear > 2 {
		return nil, &RangeError{"FreelancerReturn", "sepOtherYear", sepOtherYear, 0, 2}
	}
	if itemizes < 0 || itemizes > 2 {
		return nil, &RangeError{"FreelancerReturn", "itemizes", itemizes, 0, 2}
	}
	if charity < 0 || charity > 2 {
		return nil, &RangeError{"FreelancerReturn", "charity", charity, 0, 2}
	}
	if marketplace < 0 || marketplace > 2 {
		return nil, &RangeError{"FreelancerReturn", "marketplace", marketplace, 0, 2}
	}
	if retirement < 0 || retirement > 2 {
		return nil, &RangeError{"FreelancerReturn", "retirement", retirement, 0, 2}
	}
	if otherAdjustments < 0 || otherAdjustments > 2 {
		return nil, &RangeError{"FreelancerReturn", "otherAdjustments", otherAdjustments, 0, 2}
	}
	if tips < 0 || tips > 2 {
		return nil, &RangeError{"FreelancerReturn", "tips", tips, 0, 2}
	}
	if overtime < 0 || overtime > 2 {
		return nil, &RangeError{"FreelancerReturn", "overtime", overtime, 0, 2}
	}
	if carLoan < 0 || carLoan > 2 {
		return nil, &RangeError{"FreelancerReturn", "carLoan", carLoan, 0, 2}
	}
	if credits < 0 || credits > 2 {
		return nil, &RangeError{"FreelancerReturn", "credits", credits, 0, 2}
	}
	if otherTaxes < 0 || otherTaxes > 2 {
		return nil, &RangeError{"FreelancerReturn", "otherTaxes", otherTaxes, 0, 2}
	}
	if latePenalty < 0 || latePenalty > 2 {
		return nil, &RangeError{"FreelancerReturn", "latePenalty", latePenalty, 0, 2}
	}
	if minimumTaxItems < 0 || minimumTaxItems > 2 {
		return nil, &RangeError{"FreelancerReturn", "minimumTaxItems", minimumTaxItems, 0, 2}
	}
	if withheld < 0 || withheld > 2 {
		return nil, &RangeError{"FreelancerReturn", "withheld", withheld, 0, 2}
	}
	a := Answer{plan: freelancerReturnSteps}
	var askOtherPeriod int64 = otherPeriod
	if askOtherPeriod < 0 || askOtherPeriod > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOtherPeriod", askOtherPeriod, 0, 0}
	}
	var askNotUsResident int64 = notUsResident
	if askNotUsResident < 0 || askNotUsResident > 0 {
		return nil, &RangeError{"FreelancerReturn", "askNotUsResident", askNotUsResident, 0, 0}
	}
	var askMarried int64 = married
	if askMarried < 0 || askMarried > 0 {
		return nil, &RangeError{"FreelancerReturn", "askMarried", askMarried, 0, 0}
	}
	var askOtherStatus int64 = otherStatus
	if askOtherStatus < 0 || askOtherStatus > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOtherStatus", askOtherStatus, 0, 0}
	}
	var askDependent int64 = dependent
	if askDependent < 0 || askDependent > 0 {
		return nil, &RangeError{"FreelancerReturn", "askDependent", askDependent, 0, 0}
	}
	var askOwnDependents int64 = ownDependents
	if askOwnDependents < 0 || askOwnDependents > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOwnDependents", askOwnDependents, 0, 0}
	}
	var askRelative int64 = relative
	if askRelative < 0 || askRelative > 0 {
		return nil, &RangeError{"FreelancerReturn", "askRelative", askRelative, 0, 0}
	}
	var askSenior int64 = senior
	if askSenior < 0 || askSenior > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSenior", askSenior, 0, 0}
	}
	var askBlind int64 = blind
	if askBlind < 0 || askBlind > 0 {
		return nil, &RangeError{"FreelancerReturn", "askBlind", askBlind, 0, 0}
	}
	var askNotSoleOwner int64 = notSoleOwner
	if askNotSoleOwner < 0 || askNotSoleOwner > 0 {
		return nil, &RangeError{"FreelancerReturn", "askNotSoleOwner", askNotSoleOwner, 0, 0}
	}
	var askOtherBusiness int64 = otherBusiness
	if askOtherBusiness < 0 || askOtherBusiness > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOtherBusiness", askOtherBusiness, 0, 0}
	}
	var askNotActive int64 = notActive
	if askNotActive < 0 || askNotActive > 0 {
		return nil, &RangeError{"FreelancerReturn", "askNotActive", askNotActive, 0, 0}
	}
	var askOwnWork int64 = ownWork
	if askOwnWork < 0 || askOwnWork > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOwnWork", askOwnWork, 0, 0}
	}
	var askSpecialWork int64 = specialWork
	if askSpecialWork < 0 || askSpecialWork > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSpecialWork", askSpecialWork, 0, 0}
	}
	var askFormerEmployer int64 = formerEmployer
	if askFormerEmployer < 0 || askFormerEmployer > 0 {
		return nil, &RangeError{"FreelancerReturn", "askFormerEmployer", askFormerEmployer, 0, 0}
	}
	var askCooperative int64 = cooperative
	if askCooperative < 0 || askCooperative > 0 {
		return nil, &RangeError{"FreelancerReturn", "askCooperative", askCooperative, 0, 0}
	}
	var askLossesCarried int64 = lossesCarried
	if askLossesCarried < 0 || askLossesCarried > 0 {
		return nil, &RangeError{"FreelancerReturn", "askLossesCarried", askLossesCarried, 0, 0}
	}
	var askForeign int64 = foreign
	if askForeign < 0 || askForeign > 0 {
		return nil, &RangeError{"FreelancerReturn", "askForeign", askForeign, 0, 0}
	}
	var askInventory int64 = inventory
	if askInventory < 0 || askInventory > 0 {
		return nil, &RangeError{"FreelancerReturn", "askInventory", askInventory, 0, 0}
	}
	var askSpecialIncome int64 = specialIncome
	if askSpecialIncome < 0 || askSpecialIncome > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSpecialIncome", askSpecialIncome, 0, 0}
	}
	var askReceiptsWrong int64 = receiptsWrong
	if askReceiptsWrong < 0 || askReceiptsWrong > 0 {
		return nil, &RangeError{"FreelancerReturn", "askReceiptsWrong", askReceiptsWrong, 0, 0}
	}
	var askRefunds int64 = refunds
	if askRefunds < 0 || askRefunds > 0 {
		return nil, &RangeError{"FreelancerReturn", "askRefunds", askRefunds, 0, 0}
	}
	var askExpensesWrong int64 = expensesWrong
	if askExpensesWrong < 0 || askExpensesWrong > 0 {
		return nil, &RangeError{"FreelancerReturn", "askExpensesWrong", askExpensesWrong, 0, 0}
	}
	var askOwnCosts int64 = ownCosts
	if askOwnCosts < 0 || askOwnCosts > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOwnCosts", askOwnCosts, 0, 0}
	}
	var askPaymentsWrong int64 = paymentsWrong
	if askPaymentsWrong < 0 || askPaymentsWrong > 0 {
		return nil, &RangeError{"FreelancerReturn", "askPaymentsWrong", askPaymentsWrong, 0, 0}
	}
	var askExtensionPayment int64 = extensionPayment
	if askExtensionPayment < 0 || askExtensionPayment > 0 {
		return nil, &RangeError{"FreelancerReturn", "askExtensionPayment", askExtensionPayment, 0, 0}
	}
	var askWages int64 = wages
	if askWages < 0 || askWages > 0 {
		return nil, &RangeError{"FreelancerReturn", "askWages", askWages, 0, 0}
	}
	var askInvestments int64 = investments
	if askInvestments < 0 || askInvestments > 0 {
		return nil, &RangeError{"FreelancerReturn", "askInvestments", askInvestments, 0, 0}
	}
	var askOtherIncome int64 = otherIncome
	if askOtherIncome < 0 || askOtherIncome > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOtherIncome", askOtherIncome, 0, 0}
	}
	var askScheduleK1 int64 = scheduleK1
	if askScheduleK1 < 0 || askScheduleK1 > 0 {
		return nil, &RangeError{"FreelancerReturn", "askScheduleK1", askScheduleK1, 0, 0}
	}
	var askHealthEmployer int64 = healthEmployer
	if askHealthEmployer < 0 || askHealthEmployer > 0 {
		return nil, &RangeError{"FreelancerReturn", "askHealthEmployer", askHealthEmployer, 0, 0}
	}
	var askHealthPolicy int64 = healthPolicy
	if askHealthPolicy < 0 || askHealthPolicy > 0 {
		return nil, &RangeError{"FreelancerReturn", "askHealthPolicy", askHealthPolicy, 0, 0}
	}
	var askHealthOthers int64 = healthOthers
	if askHealthOthers < 0 || askHealthOthers > 0 {
		return nil, &RangeError{"FreelancerReturn", "askHealthOthers", askHealthOthers, 0, 0}
	}
	var askHealthKind int64 = healthKind
	if askHealthKind < 0 || askHealthKind > 0 {
		return nil, &RangeError{"FreelancerReturn", "askHealthKind", askHealthKind, 0, 0}
	}
	var askLongTermCare int64 = longTermCare
	if askLongTermCare < 0 || askLongTermCare > 0 {
		return nil, &RangeError{"FreelancerReturn", "askLongTermCare", askLongTermCare, 0, 0}
	}
	var askHealthYear int64 = healthYear
	if askHealthYear < 0 || askHealthYear > 0 {
		return nil, &RangeError{"FreelancerReturn", "askHealthYear", askHealthYear, 0, 0}
	}
	var askHealthRefund int64 = healthRefund
	if askHealthRefund < 0 || askHealthRefund > 0 {
		return nil, &RangeError{"FreelancerReturn", "askHealthRefund", askHealthRefund, 0, 0}
	}
	var askSepStaff int64 = sepStaff
	if askSepStaff < 0 || askSepStaff > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSepStaff", askSepStaff, 0, 0}
	}
	var askSepRoth int64 = sepRoth
	if askSepRoth < 0 || askSepRoth > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSepRoth", askSepRoth, 0, 0}
	}
	var askSepRateBelow int64 = sepRateBelow
	if askSepRateBelow < 0 || askSepRateBelow > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSepRateBelow", askSepRateBelow, 0, 0}
	}
	var askSepSpecial int64 = sepSpecial
	if askSepSpecial < 0 || askSepSpecial > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSepSpecial", askSepSpecial, 0, 0}
	}
	var askSepLate int64 = sepLate
	if askSepLate < 0 || askSepLate > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSepLate", askSepLate, 0, 0}
	}
	var askSepOtherYear int64 = sepOtherYear
	if askSepOtherYear < 0 || askSepOtherYear > 0 {
		return nil, &RangeError{"FreelancerReturn", "askSepOtherYear", askSepOtherYear, 0, 0}
	}
	var askItemizes int64 = itemizes
	if askItemizes < 0 || askItemizes > 0 {
		return nil, &RangeError{"FreelancerReturn", "askItemizes", askItemizes, 0, 0}
	}
	var askCharity int64 = charity
	if askCharity < 0 || askCharity > 0 {
		return nil, &RangeError{"FreelancerReturn", "askCharity", askCharity, 0, 0}
	}
	var askMarketplace int64 = marketplace
	if askMarketplace < 0 || askMarketplace > 0 {
		return nil, &RangeError{"FreelancerReturn", "askMarketplace", askMarketplace, 0, 0}
	}
	var askRetirement int64 = retirement
	if askRetirement < 0 || askRetirement > 0 {
		return nil, &RangeError{"FreelancerReturn", "askRetirement", askRetirement, 0, 0}
	}
	var askOtherAdjustments int64 = otherAdjustments
	if askOtherAdjustments < 0 || askOtherAdjustments > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOtherAdjustments", askOtherAdjustments, 0, 0}
	}
	var askTips int64 = tips
	if askTips < 0 || askTips > 0 {
		return nil, &RangeError{"FreelancerReturn", "askTips", askTips, 0, 0}
	}
	var askOvertime int64 = overtime
	if askOvertime < 0 || askOvertime > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOvertime", askOvertime, 0, 0}
	}
	var askCarLoan int64 = carLoan
	if askCarLoan < 0 || askCarLoan > 0 {
		return nil, &RangeError{"FreelancerReturn", "askCarLoan", askCarLoan, 0, 0}
	}
	var askCredits int64 = credits
	if askCredits < 0 || askCredits > 0 {
		return nil, &RangeError{"FreelancerReturn", "askCredits", askCredits, 0, 0}
	}
	var askOtherTaxes int64 = otherTaxes
	if askOtherTaxes < 0 || askOtherTaxes > 0 {
		return nil, &RangeError{"FreelancerReturn", "askOtherTaxes", askOtherTaxes, 0, 0}
	}
	var askLatePenalty int64 = latePenalty
	if askLatePenalty < 0 || askLatePenalty > 0 {
		return nil, &RangeError{"FreelancerReturn", "askLatePenalty", askLatePenalty, 0, 0}
	}
	var askMinimumTaxItems int64 = minimumTaxItems
	if askMinimumTaxItems < 0 || askMinimumTaxItems > 0 {
		return nil, &RangeError{"FreelancerReturn", "askMinimumTaxItems", askMinimumTaxItems, 0, 0}
	}
	var askWithheld int64 = withheld
	if askWithheld < 0 || askWithheld > 0 {
		return nil, &RangeError{"FreelancerReturn", "askWithheld", askWithheld, 0, 0}
	}
	var receiptsLine int64 = wholeDollars(grossReceipts)
	a.income(56, receiptsLine)
	var expensesLine int64 = wholeDollars(expenses)
	a.income(57, expensesLine)
	var netProfit int64 = receiptsLine - expensesLine
	if netProfit < 100 || netProfit > 10_000_000_000 {
		return nil, &RangeError{"FreelancerReturn", "netProfit", netProfit, 100, 10_000_000_000}
	}
	a.income(58, netProfit)
	var netEarnings int64 = scheduleSeNetEarnings(netProfit)
	a.income(59, netEarnings)
	var socialSecurityPart int64 = scheduleSeSocialSecurity(netEarnings, 0)
	a.income(60, socialSecurityPart)
	var medicarePart int64 = scheduleSeMedicare(netEarnings)
	a.income(61, medicarePart)
	var selfEmployment int64 = socialSecurityPart + medicarePart
	a.income(62, selfEmployment)
	var halfSelfEmployment int64 = scheduleSeDeduction(selfEmployment)
	a.income(63, halfSelfEmployment)
	var earnedIncome int64 = netProfit - halfSelfEmployment
	if earnedIncome < 0 || earnedIncome > 10_000_000_000 {
		return nil, &RangeError{"FreelancerReturn", "earnedIncome", earnedIncome, 0, 10_000_000_000}
	}
	a.income(64, earnedIncome)
	var sepLimit int64 = sepDeductionLimit(earnedIncome)
	a.income(65, sepLimit)
	var sepLine int64 = wholeDollars(sepContribution)
	a.income(66, sepLine)
	var sepAboveLimit int64 = max(0, sepLine-sepLimit)
	if sepAboveLimit < 0 || sepAboveLimit > 0 {
		return nil, &RangeError{"FreelancerReturn", "sepAboveLimit", sepAboveLimit, 0, 0}
	}
	var premiumsLine int64 = wholeDollars(healthPremiums)
	a.income(68, premiumsLine)
	var healthLine int64 = form7206Deduction(premiumsLine, earnedIncome, sepLine)
	a.income(69, healthLine)
	var adjustments int64 = halfSelfEmployment + sepLine + healthLine
	a.income(70, adjustments)
	var adjustedIncome int64 = netProfit - adjustments
	if adjustedIncome < 0 || adjustedIncome > 10_000_000_000 {
		return nil, &RangeError{"FreelancerReturn", "adjustedIncome", adjustedIncome, 0, 10_000_000_000}
	}
	a.income(71, adjustedIncome)
	var creditPossible int64 = earnedIncomeCreditPossible(adjustedIncome, earnedIncome)
	if creditPossible < 0 || creditPossible > 0 {
		return nil, &RangeError{"FreelancerReturn", "creditPossible", creditPossible, 0, 0}
	}
	var standardAmount int64 = standardDeduction(0, 0, 0, 0, 0)
	a.income(73, standardAmount)
	var taxableBefore int64 = max(0, adjustedIncome-standardAmount)
	a.income(74, taxableBefore)
	var simpleForm int64 = form8995Allowed(taxableBefore, 0)
	if simpleForm < 1 || simpleForm > 1 {
		return nil, &RangeError{"FreelancerReturn", "simpleForm", simpleForm, 1, 1}
	}
	var businessIncome int64 = form8995BusinessIncome(netProfit, halfSelfEmployment, sepLine, healthLine)
	a.income(76, businessIncome)
	var fifthOfBusiness int64 = form8995TwentyPercent(businessIncome)
	a.income(77, fifthOfBusiness)
	var fifthOfTaxable int64 = form8995TwentyPercent(taxableBefore)
	a.income(78, fifthOfTaxable)
	var smallestDeduction int64 = form8995Minimum(businessIncome)
	a.income(79, smallestDeduction)
	var businessDeduction int64 = max(min(fifthOfBusiness, fifthOfTaxable), smallestDeduction)
	a.income(80, businessDeduction)
	var taxableAmount int64 = max(0, adjustedIncome-(standardAmount+businessDeduction))
	a.income(81, taxableAmount)
	var taxLine int64 = form1040Tax(taxableAmount, 0)
	a.income(82, taxLine)
	var minimumTax int64 = individualAlternativeMinimumTax(taxableAmount+standardAmount, taxLine, 0, 0)
	if minimumTax < 0 || minimumTax > 0 {
		return nil, &RangeError{"FreelancerReturn", "minimumTax", minimumTax, 0, 0}
	}
	var additionalMedicare int64 = form8959SelfEmployment(netEarnings)
	a.income(84, additionalMedicare)
	var otherTaxesLine int64 = selfEmployment + additionalMedicare
	a.income(85, otherTaxesLine)
	var totalTax int64 = taxLine + otherTaxesLine
	a.income(86, totalTax)
	var paymentsLine int64 = wholeDollars(estimatedPayments)
	a.income(87, paymentsLine)
	var overpaid int64 = max(0, paymentsLine-totalTax)
	a.income(88, overpaid)
	var balanceDue int64 = max(0, totalTax-paymentsLine)
	a.income(89, balanceDue)
	var expensesDeductible int64 = 0
	a.assume(90)
	var ownBusiness int64 = 0
	a.assume(91)
	var ownPayments int64 = 0
	a.assume(92)
	var noPenalty int64 = 0
	a.assume(93)
	var federalOnly int64 = 0
	a.assume(94)
	var roundedLines int64 = 0
	a.assume(95)
	a.Values = []int64{grossReceipts, expenses, estimatedPayments, healthPremiums, sepContribution, otherPeriod, notUsResident, married, otherStatus, dependent, ownDependents, relative, senior, blind, notSoleOwner, otherBusiness, notActive, ownWork, specialWork, formerEmployer, cooperative, lossesCarried, foreign, inventory, specialIncome, receiptsWrong, refunds, expensesWrong, ownCosts, paymentsWrong, extensionPayment, wages, investments, otherIncome, scheduleK1, healthEmployer, healthPolicy, healthOthers, healthKind, longTermCare, healthYear, healthRefund, sepStaff, sepRoth, sepRateBelow, sepSpecial, sepLate, sepOtherYear, itemizes, charity, marketplace, retirement, otherAdjustments, tips, overtime, carLoan, credits, otherTaxes, latePenalty, minimumTaxItems, withheld, askOtherPeriod, askNotUsResident, askMarried, askOtherStatus, askDependent, askOwnDependents, askRelative, askSenior, askBlind, askNotSoleOwner, askOtherBusiness, askNotActive, askOwnWork, askSpecialWork, askFormerEmployer, askCooperative, askLossesCarried, askForeign, askInventory, askSpecialIncome, askReceiptsWrong, askRefunds, askExpensesWrong, askOwnCosts, askPaymentsWrong, askExtensionPayment, askWages, askInvestments, askOtherIncome, askScheduleK1, askHealthEmployer, askHealthPolicy, askHealthOthers, askHealthKind, askLongTermCare, askHealthYear, askHealthRefund, askSepStaff, askSepRoth, askSepRateBelow, askSepSpecial, askSepLate, askSepOtherYear, askItemizes, askCharity, askMarketplace, askRetirement, askOtherAdjustments, askTips, askOvertime, askCarLoan, askCredits, askOtherTaxes, askLatePenalty, askMinimumTaxItems, askWithheld, receiptsLine, expensesLine, netProfit, netEarnings, socialSecurityPart, medicarePart, selfEmployment, halfSelfEmployment, earnedIncome, sepLimit, sepLine, sepAboveLimit, premiumsLine, healthLine, adjustments, adjustedIncome, creditPossible, standardAmount, taxableBefore, simpleForm, businessIncome, fifthOfBusiness, fifthOfTaxable, smallestDeduction, businessDeduction, taxableAmount, taxLine, minimumTax, additionalMedicare, otherTaxesLine, totalTax, paymentsLine, overpaid, balanceDue, expensesDeductible, ownBusiness, ownPayments, noPenalty, federalOnly, roundedLines}
	return &FreelancerReturnAnswer{a, totalTax, overpaid, balanceDue}, nil
}

var freelancerReturnSteps = []planStep{
	{ID: "askOtherPeriod", Shown: "hidden", Period: "year"},
	{ID: "askNotUsResident", Shown: "hidden", Period: "year"},
	{ID: "askMarried", Shown: "hidden", Period: "year"},
	{ID: "askOtherStatus", Shown: "hidden", Period: "year"},
	{ID: "askDependent", Shown: "hidden", Period: "year"},
	{ID: "askOwnDependents", Shown: "hidden", Period: "year"},
	{ID: "askRelative", Shown: "hidden", Period: "year"},
	{ID: "askSenior", Shown: "hidden", Period: "year"},
	{ID: "askBlind", Shown: "hidden", Period: "year"},
	{ID: "askNotSoleOwner", Shown: "hidden", Period: "year"},
	{ID: "askOtherBusiness", Shown: "hidden", Period: "year"},
	{ID: "askNotActive", Shown: "hidden", Period: "year"},
	{ID: "askOwnWork", Shown: "hidden", Period: "year"},
	{ID: "askSpecialWork", Shown: "hidden", Period: "year"},
	{ID: "askFormerEmployer", Shown: "hidden", Period: "year"},
	{ID: "askCooperative", Shown: "hidden", Period: "year"},
	{ID: "askLossesCarried", Shown: "hidden", Period: "year"},
	{ID: "askForeign", Shown: "hidden", Period: "year"},
	{ID: "askInventory", Shown: "hidden", Period: "year"},
	{ID: "askSpecialIncome", Shown: "hidden", Period: "year"},
	{ID: "askReceiptsWrong", Shown: "hidden", Period: "year"},
	{ID: "askRefunds", Shown: "hidden", Period: "year"},
	{ID: "askExpensesWrong", Shown: "hidden", Period: "year"},
	{ID: "askOwnCosts", Shown: "hidden", Period: "year"},
	{ID: "askPaymentsWrong", Shown: "hidden", Period: "year"},
	{ID: "askExtensionPayment", Shown: "hidden", Period: "year"},
	{ID: "askWages", Shown: "hidden", Period: "year"},
	{ID: "askInvestments", Shown: "hidden", Period: "year"},
	{ID: "askOtherIncome", Shown: "hidden", Period: "year"},
	{ID: "askScheduleK1", Shown: "hidden", Period: "year"},
	{ID: "askHealthEmployer", Shown: "hidden", Period: "year"},
	{ID: "askHealthPolicy", Shown: "hidden", Period: "year"},
	{ID: "askHealthOthers", Shown: "hidden", Period: "year"},
	{ID: "askHealthKind", Shown: "hidden", Period: "year"},
	{ID: "askLongTermCare", Shown: "hidden", Period: "year"},
	{ID: "askHealthYear", Shown: "hidden", Period: "year"},
	{ID: "askHealthRefund", Shown: "hidden", Period: "year"},
	{ID: "askSepStaff", Shown: "hidden", Period: "year"},
	{ID: "askSepRoth", Shown: "hidden", Period: "year"},
	{ID: "askSepRateBelow", Shown: "hidden", Period: "year"},
	{ID: "askSepSpecial", Shown: "hidden", Period: "year"},
	{ID: "askSepLate", Shown: "hidden", Period: "year"},
	{ID: "askSepOtherYear", Shown: "hidden", Period: "year"},
	{ID: "askItemizes", Shown: "hidden", Period: "year"},
	{ID: "askCharity", Shown: "hidden", Period: "year"},
	{ID: "askMarketplace", Shown: "hidden", Period: "year"},
	{ID: "askRetirement", Shown: "hidden", Period: "year"},
	{ID: "askOtherAdjustments", Shown: "hidden", Period: "year"},
	{ID: "askTips", Shown: "hidden", Period: "year"},
	{ID: "askOvertime", Shown: "hidden", Period: "year"},
	{ID: "askCarLoan", Shown: "hidden", Period: "year"},
	{ID: "askCredits", Shown: "hidden", Period: "year"},
	{ID: "askOtherTaxes", Shown: "hidden", Period: "year"},
	{ID: "askLatePenalty", Shown: "hidden", Period: "year"},
	{ID: "askMinimumTaxItems", Shown: "hidden", Period: "year"},
	{ID: "askWithheld", Shown: "hidden", Period: "year"},
	{ID: "receiptsLine", Shown: "income", Label: "Gross receipts", Form: "Schedule C, line 1", Note: "Your total, rounded to whole dollars.", Period: "year", Rule: "WholeDollars", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "expensesLine", Shown: "income", Label: "Expenses", Form: "Schedule C, lines 28 and 30, and cost of goods", Note: "Your total, rounded to whole dollars.", Period: "year", Rule: "WholeDollars", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "netProfit", Shown: "result", Label: "Net profit", Form: "Schedule C, line 31", Note: "Gross receipts less expenses.", Period: "year"},
	{ID: "netEarnings", Shown: "income", Label: "Net earnings from self-employment", Form: "Schedule SE, line 6", Note: "92.35% of the net profit.", Period: "year", Rule: "ScheduleSeNetEarnings", Settles: "year", PeriodLaw: "IRC 1401(a)"},
	{ID: "socialSecurityPart", Shown: "income", Label: "Social Security part", Form: "Schedule SE, line 10", Note: "12.4% of net earnings, up to $184,500 of them.", Period: "year", Rule: "ScheduleSeSocialSecurity", Settles: "year", PeriodLaw: "IRC 1401(a)"},
	{ID: "medicarePart", Shown: "income", Label: "Medicare part", Form: "Schedule SE, line 11", Note: "2.9% of net earnings.", Period: "year", Rule: "ScheduleSeMedicare", Settles: "year", PeriodLaw: "IRC 1401(a)"},
	{ID: "selfEmployment", Shown: "result", Label: "Self-employment tax", Form: "Schedule SE, line 12", Note: "The two parts added.", Period: "year"},
	{ID: "halfSelfEmployment", Shown: "income", Label: "Deductible half of self-employment tax", Form: "Schedule SE, line 13; Schedule 1, line 15", Note: "Half of the self-employment tax.", Period: "year", Rule: "ScheduleSeDeduction", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "earnedIncome", Shown: "income", Label: "Earned income before the deductions", Form: "Pub. 560 worksheet, step 3; Form 7206, line 8", Note: "Net profit less the deductible half of self-employment tax. Self-employment tax itself does not change with a SEP or with health insurance.", Period: "year"},
	{ID: "sepLimit", Shown: "income", Label: "Most that can go into a SEP", Form: "Pub. 560 worksheet, step 21", Note: "20% of earned income, at most $72,000. This is the same as 25% of what is left after the contribution.", Period: "year", Rule: "SepDeductionLimit", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "sepLine", Shown: "income", Label: "SEP contribution", Form: "Schedule 1, line 16; Form 7206, line 9", Note: "Your total, rounded to whole dollars. More than the limit is refused.", Period: "year", Rule: "WholeDollars", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "sepAboveLimit", Shown: "hidden", Period: "year"},
	{ID: "premiumsLine", Shown: "income", Label: "Health insurance premiums", Form: "Form 7206, line 3", Note: "Your total, rounded to whole dollars.", Period: "year", Rule: "WholeDollars", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "healthLine", Shown: "income", Label: "Self-employed health insurance deduction", Form: "Form 7206, line 14; Schedule 1, line 17", Note: "The smaller of the premiums and the earned income after the SEP.", Period: "year", Rule: "Form7206Deduction", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "adjustments", Shown: "income", Label: "Adjustments to income", Form: "Schedule 1, line 26; Form 1040, line 10", Note: "Half of self-employment tax, the SEP contribution and the health insurance deduction added.", Period: "year"},
	{ID: "adjustedIncome", Shown: "result", Label: "Adjusted gross income", Form: "Form 1040, line 11a", Note: "Net profit less the adjustments.", Period: "year"},
	{ID: "creditPossible", Shown: "hidden", Period: "year", Rule: "EarnedIncomeCreditPossible", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "standardAmount", Shown: "income", Label: "Standard deduction", Form: "Form 1040, line 12e", Note: "The amount for a single person under 65.", Period: "year", Rule: "StandardDeduction", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "taxableBefore", Shown: "income", Label: "Taxable income before the business income deduction", Form: "Form 8995, line 13", Note: "Adjusted gross income less the standard deduction (line 11, which can be negative), less net capital gain (line 12, zero here), not below zero.", Period: "year"},
	{ID: "simpleForm", Shown: "hidden", Period: "year", Rule: "Form8995Allowed", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "businessIncome", Shown: "income", Label: "Qualified business income", Form: "Form 8995, lines 2 and 4", Note: "Net profit less the deductible half of self-employment tax, the SEP contribution and the health insurance deduction. All three belong to the business.", Period: "year", Rule: "Form8995BusinessIncome", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "fifthOfBusiness", Shown: "income", Label: "20% of business income", Form: "Form 8995, line 5", Note: "A fifth of qualified business income.", Period: "year", Rule: "Form8995TwentyPercent", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "fifthOfTaxable", Shown: "income", Label: "20% of taxable income", Form: "Form 8995, line 14", Note: "A fifth of taxable income before the deduction. The deduction cannot be more, except for the minimum.", Period: "year", Rule: "Form8995TwentyPercent", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "smallestDeduction", Shown: "income", Label: "Minimum deduction", Form: "Form 8995, line 16", Note: "$400 for an active business with at least $1,000 of business income.", Period: "year", Rule: "Form8995Minimum", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "businessDeduction", Shown: "result", Label: "Business income deduction", Form: "Form 8995, line 17; Form 1040, line 13b", Note: "The smaller of the two fifths, but at least the minimum.", Period: "year"},
	{ID: "taxableAmount", Shown: "result", Label: "Taxable income", Form: "Form 1040, line 15", Note: "Adjusted gross income less the standard deduction and the business income deduction, not below zero.", Period: "year"},
	{ID: "taxLine", Shown: "income", Label: "Income tax", Form: "Form 1040, line 16", Note: "From the 2026 Tax Table below $100,000, from the Tax Computation Worksheet above.", Period: "year", Rule: "Form1040Tax", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "minimumTax", Shown: "hidden", Period: "year", Rule: "IndividualAlternativeMinimumTax", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "additionalMedicare", Shown: "income", Label: "Additional Medicare Tax", Form: "Form 8959, line 18; Schedule 2, line 11", Note: "0.9% of net earnings above $200,000.", Period: "year", Rule: "Form8959SelfEmployment", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "otherTaxesLine", Shown: "income", Label: "Self-employment and additional Medicare tax", Form: "Schedule 2, line 21; Form 1040, line 23", Note: "The two taxes added.", Period: "year"},
	{ID: "totalTax", Shown: "result", Label: "Total tax", Form: "Form 1040, line 24a", Note: "Income tax and the other taxes added.", Period: "year"},
	{ID: "paymentsLine", Shown: "income", Label: "Estimated tax payments", Form: "Form 1040, line 26", Note: "Your total, rounded to whole dollars.", Period: "year", Rule: "WholeDollars", Settles: "year", PeriodLaw: "IRC 441(a)"},
	{ID: "overpaid", Shown: "result", Label: "Overpaid", Form: "Form 1040, line 34", Note: "Payments less total tax, if that is more than zero.", Period: "year"},
	{ID: "balanceDue", Shown: "result", Label: "Amount you owe", Form: "Form 1040, line 37", Note: "Total tax less payments, if that is more than zero.", Period: "year"},
	{ID: "expensesDeductible", Shown: "assumption", Label: "The receipts are all of the business's income for 2026, and no customer got money back. The expenses are deductible in 2026 and within the limits for meals, vehicles, a home office and equipment.", Period: "year"},
	{ID: "ownBusiness", Shown: "assumption", Label: "Your customers treat you as an independent business, and rightly so: you are not their employee.", Period: "year"},
	{ID: "ownPayments", Shown: "assumption", Label: "The payments are your own estimated tax for 2026, with any overpayment from 2025 that was applied to it.", Period: "year"},
	{ID: "noPenalty", Shown: "assumption", Label: "The penalty for paying too little estimated tax during the year (Form 1040, line 38) is not worked out.", Period: "year"},
	{ID: "federalOnly", Shown: "assumption", Label: "State and local taxes are not included.", Period: "year"},
	{ID: "roundedLines", Shown: "assumption", Label: "Every line is rounded to whole dollars, as the instructions for Form 1040 allow. A return with cents can differ by a few dollars.", Period: "year"},
}
