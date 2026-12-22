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
	YtdWages    int64 // Wages already paid to this employee this year by this employer, or by the previous owner of the business
	Rate        int64 // Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan)
	Deferral    int64 // Part of this pay that the employee puts into a 401(k) plan before tax (a traditional elective deferral)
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
	deferral := p.Deferral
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
	if deferral < 0 || deferral > 2_450_000 {
		return nil, &RangeError{"Paycheck", "deferral", deferral, 0, 2_450_000}
	}
	a := Answer{plan: paycheckSteps}
	var incomeTaxWages int64 = wages - deferral
	if incomeTaxWages < 0 || incomeTaxWages > 10_000_000_000 {
		return nil, &RangeError{"Paycheck", "incomeTaxWages", incomeTaxWages, 0, 10_000_000_000}
	}
	var incomeTax int64 = federalIncomeTaxWithheld(incomeTaxWages, periods, status, box, otherIncome, deductions, credits, extra)
	a.tax(1, incomeTax, incomeTaxWages, incomeTaxWages, periods, status, box, otherIncome, deductions, credits, extra)
	var socialSecurity int64 = socialSecurityEmployee(wages, ytdWages)
	a.tax(2, socialSecurity, wages, wages, ytdWages)
	var medicare int64 = medicareEmployee(wages)
	a.tax(3, medicare, wages, wages)
	var additionalMedicare int64 = additionalMedicareWithheld(wages, ytdWages)
	a.tax(4, additionalMedicare, wages, wages, ytdWages)
	var employerSocialSecurity int64 = socialSecurityEmployer(wages, ytdWages)
	a.tax(5, employerSocialSecurity, wages, wages, ytdWages)
	var employerMedicare int64 = medicareEmployer(wages)
	a.tax(6, employerMedicare, wages, wages)
	var futa int64 = futaTax(wages, ytdWages, 0)
	a.tax(7, futa, wages, wages, ytdWages, 0)
	var reemployment int64 = floridaReemploymentTax(wages, ytdWages, rate)
	a.tax(8, reemployment, wages, wages, ytdWages, rate)
	var withheld int64 = incomeTax + socialSecurity + medicare + additionalMedicare
	var net int64 = max(0, wages-deferral-withheld)
	var employerTax int64 = employerSocialSecurity + employerMedicare + futa + reemployment
	var employerCost int64 = wages + employerTax
	a.Values = []int64{wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages, rate, deferral, incomeTaxWages, incomeTax, socialSecurity, medicare, additionalMedicare, employerSocialSecurity, employerMedicare, futa, reemployment, withheld, net, employerTax, employerCost}
	return &PaycheckAnswer{a, withheld, net, employerTax, employerCost}, nil
}

var paycheckSteps = []planStep{
	{ID: "incomeTaxWages", Shown: "hidden", Period: "paycheck"},
	{ID: "incomeTax", Shown: "tax", Label: "Federal income tax", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Period: "paycheck", Rule: "FederalIncomeTaxWithheld", Settles: "paycheck", PeriodLaw: "IRC 3402(a)(1)"},
	{ID: "socialSecurity", Shown: "tax", Label: "Social Security", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Period: "paycheck", Rule: "SocialSecurityEmployee", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "medicare", Shown: "tax", Label: "Medicare", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Period: "paycheck", Rule: "MedicareEmployee", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "additionalMedicare", Shown: "tax", Label: "Additional Medicare Tax", Government: "federal", PaidBy: "employee", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Period: "paycheck", Rule: "AdditionalMedicareWithheld", Settles: "paycheck", PeriodLaw: "IRC 3102(a)"},
	{ID: "employerSocialSecurity", Shown: "tax", Label: "Social Security, employer share", Government: "federal", PaidBy: "business", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "An estimate: this tax is settled on the quarterly return, for all employees together.", Period: "paycheck", Rule: "SocialSecurityEmployer", Settles: "quarter", PeriodLaw: "Instructions for Form 941 (2026), Who Must File Form 941", Estimate: true},
	{ID: "employerMedicare", Shown: "tax", Label: "Medicare, employer share", Government: "federal", PaidBy: "business", Form: "Form 941", Due: "Deposits monthly or semiweekly; return by the end of the month after each quarter", Note: "An estimate: this tax is settled on the quarterly return, for all employees together.", Period: "paycheck", Rule: "MedicareEmployer", Settles: "quarter", PeriodLaw: "Instructions for Form 941 (2026), Who Must File Form 941", Estimate: true},
	{ID: "futa", Shown: "tax", Label: "Federal unemployment tax (FUTA)", Government: "federal", PaidBy: "business", Form: "Form 940", Due: "January 31; deposit quarterly once more than $500 is owed", Note: "An estimate: this tax is settled once a year, for all employees together. Assumes Florida reemployment tax is paid on time, which gives the full credit.", Period: "paycheck", Rule: "FutaTax", Settles: "year", PeriodLaw: "IRC 3301", Estimate: true},
	{ID: "reemployment", Shown: "tax", Label: "Florida reemployment tax", Government: "florida", PaidBy: "business", Form: "Form RT-6", Due: "The last day of the month after each quarter", Note: "An estimate: this tax is settled on the quarterly return, for all employees together.", Period: "paycheck", Rule: "FloridaReemploymentTax", Settles: "quarter", PeriodLaw: "s. 443.131(1), Fla. Stat. (2026)", Estimate: true},
	{ID: "withheld", Shown: "hidden", Period: "paycheck"},
	{ID: "net", Shown: "hidden", Period: "paycheck"},
	{ID: "employerTax", Shown: "hidden", Period: "paycheck", Estimate: true},
	{ID: "employerCost", Shown: "hidden", Period: "paycheck", Estimate: true},
}

// SalePlaceNotStated is the value of SalePlan.Place when the user did not say. The plan refuses it if
// a tax depends on the answer.
const SalePlaceNotStated = 4

// SaleOpenedNotStated is the value of SalePlan.Opened when the user did not say. The plan refuses it
// if a tax depends on the answer.
const SaleOpenedNotStated = 3

// SalePlan holds the inputs of the plan for the taxes to add to one sale or invoice in Miami-Dade
// County.
type SalePlan struct {
	Kind            int64 // What is sold: 0 One item of goods, 1 Taxable service or admission, 2 Room for six months or less, 3 Prepared food and drink, 4 Boat
	Price           int64 // Price before taxes. For goods: of one item, or of things that are normally sold in bulk or form one working unit
	Place           int64 // Where the sale takes place; needed for rooms and food: 0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside, 4 Not stated
	Exempt          int64 // Is the whole sale exempt, or did the customer give a resale certificate?: 0 No, 1 Yes
	InHotel         int64 // Is the food sold in a hotel or motel?: 0 No, 1 Yes
	ServesAlcohol   int64 // Is the seller licensed to serve alcohol on the premises?: 0 No, 1 Yes
	Opened          int64 // How long the place has been open on the day of the sale. Choose "New" also if it opened fewer than 45 days before the end of last year: 0 Open since last year or longer, 1 In its first 45 days, 2 New and past its first 45 days, 3 Not stated
	RevenueLastYear int64 // Gross revenue of the establishment in the previous calendar year. For January: of the year before that, because a new status starts on February 1
	First45Days     int64 // Gross revenue of the first 45 days of business, for a new place that is past them
	Veterans        int64 // Is the seller a veterans' organization?: 0 No, 1 Yes
	// MoreItems may be empty.
	MoreItems []SaleRow
}

// SaleRow is one entry of SalePlan.MoreItems.
type SaleRow struct {
	Quantity  int64 // How many of this item
	ItemPrice int64 // Taxable price of one item of goods, before taxes
}

// SaleAnswer holds the named results of SalePlan.
type SaleAnswer struct {
	Answer
	Tax       int64
	BeforeTax int64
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
	opened := p.Opened
	revenueLastYear := p.RevenueLastYear
	first45Days := p.First45Days
	veterans := p.Veterans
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
	if opened < 0 || opened > 3 {
		return nil, &RangeError{"Sale", "opened", opened, 0, 3}
	}
	if revenueLastYear < 0 || revenueLastYear > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "revenueLastYear", revenueLastYear, 0, 1_000_000_000_000}
	}
	if first45Days < 0 || first45Days > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "first45Days", first45Days, 0, 1_000_000_000_000}
	}
	if veterans < 0 || veterans > 1 {
		return nil, &RangeError{"Sale", "veterans", veterans, 0, 1}
	}
	var moreItemsPrice, moreItemsSurtaxed, moreItemsCount int64
	for _, r := range p.MoreItems {
		quantity := r.Quantity
		itemPrice := r.ItemPrice
		if quantity < 1 || quantity > 100_000 {
			return nil, &RangeError{"Sale", "quantity", quantity, 1, 100_000}
		}
		if itemPrice < 0 || itemPrice > 1_000_000_000_000 {
			return nil, &RangeError{"Sale", "itemPrice", itemPrice, 0, 1_000_000_000_000}
		}
		var moreItemsPriceEach int64 = itemPrice
		if moreItemsPriceEach > 1_000_000_000_000 {
			return nil, &RangeError{"Sale", "moreItemsPriceEach", moreItemsPriceEach, 0, 1_000_000_000_000}
		}
		moreItemsPrice += quantity * moreItemsPriceEach
		if moreItemsPrice > 1_000_000_000_000 {
			return nil, &RangeError{"Sale", "moreItemsPrice", moreItemsPrice, 0, 1_000_000_000_000}
		}
		var moreItemsSurtaxedEach int64 = surtaxedPartOfItem(itemPrice)
		if moreItemsSurtaxedEach > 1_000_000_000_000 {
			return nil, &RangeError{"Sale", "moreItemsSurtaxedEach", moreItemsSurtaxedEach, 0, 1_000_000_000_000}
		}
		moreItemsSurtaxed += quantity * moreItemsSurtaxedEach
		if moreItemsSurtaxed > 1_000_000_000_000 {
			return nil, &RangeError{"Sale", "moreItemsSurtaxed", moreItemsSurtaxed, 0, 1_000_000_000_000}
		}
		var moreItemsCountEach int64 = 1
		if moreItemsCountEach > 1_000_000_000_000 {
			return nil, &RangeError{"Sale", "moreItemsCountEach", moreItemsCountEach, 0, 1_000_000_000_000}
		}
		moreItemsCount += quantity * moreItemsCountEach
		if moreItemsCount > 10_000_000 {
			return nil, &RangeError{"Sale", "moreItemsCount", moreItemsCount, 0, 10_000_000}
		}
	}
	a := Answer{plan: saleSteps}
	var zone int64
	if exempt == 0 && kind >= 2 && kind <= 3 {
		zone = place
		if zone < 0 || zone > 3 {
			return nil, &RangeError{"Sale", "zone", zone, 0, 3}
		}
	}
	var mainPrice int64
	if kind <= 3 {
		mainPrice = price
	}
	var mainItemSurtaxed int64
	if kind == 0 {
		mainItemSurtaxed = surtaxedPartOfItem(price)
	}
	var mainOtherSurtaxed int64
	if kind >= 1 && kind <= 3 {
		mainOtherSurtaxed = price
	}
	var invoicePrice int64 = mainPrice + moreItemsPrice
	if invoicePrice < 0 || invoicePrice > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "invoicePrice", invoicePrice, 0, 1_000_000_000_000}
	}
	var invoiceSurtaxed int64 = mainItemSurtaxed + mainOtherSurtaxed + moreItemsSurtaxed
	if invoiceSurtaxed < 0 || invoiceSurtaxed > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "invoiceSurtaxed", invoiceSurtaxed, 0, 1_000_000_000_000}
	}
	var general int64
	if kind <= 3 {
		general = 1
	}
	var withSalesTax int64 = general + moreItemsCount
	var salesStateTax int64
	if exempt == 0 && withSalesTax >= 1 {
		salesStateTax = floridaSalesTaxStatePart(invoicePrice)
		a.tax(8, salesStateTax, invoicePrice, invoicePrice)
	}
	var salesCountyTax int64
	if exempt == 0 && withSalesTax >= 1 {
		salesCountyTax = miamiDadeSalesTaxInvoiceCountyPart(invoicePrice, invoiceSurtaxed)
		a.tax(9, salesCountyTax, invoicePrice, invoicePrice, invoiceSurtaxed)
	}
	var boatTax int64
	if exempt == 0 && kind == 4 {
		boatTax = miamiDadeBoatTax(price)
		a.tax(10, boatTax, price, price)
	}
	var roomTourist int64
	if exempt == 0 && kind == 2 && zone == 0 {
		roomTourist = touristDevelopmentTax(price, zone)
		a.tax(11, roomTourist, price, price, zone)
	}
	var roomSports int64
	if exempt == 0 && kind == 2 && zone == 0 {
		roomSports = professionalSportsTax(price, zone)
		a.tax(12, roomSports, price, price, zone)
	}
	var roomConvention int64
	if exempt == 0 && kind == 2 && zone <= 1 {
		roomConvention = conventionDevelopmentTax(price, zone)
		a.tax(13, roomConvention, price, price, zone)
	}
	var roomMiamiBeach int64
	if exempt == 0 && kind == 2 && zone == 1 {
		roomMiamiBeach = miamiBeachResortTaxRooms(price)
		a.tax(14, roomMiamiBeach, price, price)
	}
	var roomBalHarbour int64
	if exempt == 0 && kind == 2 && zone == 2 {
		roomBalHarbour = balHarbourResortTaxRooms(price)
		a.tax(15, roomBalHarbour, price, price)
	}
	var roomSurfside int64
	if exempt == 0 && kind == 2 && zone == 3 {
		roomSurfside = surfsideResortTaxRooms(price)
		a.tax(16, roomSurfside, price, price)
	}
	var foodHotel int64
	if exempt == 0 && kind == 3 && zone == 0 && inHotel == 1 {
		foodHotel = hotelFoodBeverageTax(price, zone)
		a.tax(17, foodHotel, price, price, zone)
	}
	var foodOpened int64
	if exempt == 0 && kind == 3 && zone == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodOpened = opened
		if foodOpened < 0 || foodOpened > 2 {
			return nil, &RangeError{"Sale", "foodOpened", foodOpened, 0, 2}
		}
	}
	var foodHomeless int64
	if exempt == 0 && kind == 3 && zone == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodHomeless = homelessTaxOnSale(price, foodOpened, revenueLastYear, first45Days, veterans, zone)
		a.tax(19, foodHomeless, price, price, foodOpened, revenueLastYear, first45Days, veterans, zone)
	}
	var foodMiamiBeach int64
	if exempt == 0 && kind == 3 && zone == 1 {
		foodMiamiBeach = miamiBeachResortTaxFood(price)
		a.tax(20, foodMiamiBeach, price, price)
	}
	var foodBalHarbour int64
	if exempt == 0 && kind == 3 && zone == 2 {
		foodBalHarbour = balHarbourResortTaxFood(price)
		a.tax(21, foodBalHarbour, price, price)
	}
	var foodSurfside int64
	if exempt == 0 && kind == 3 && zone == 3 {
		foodSurfside = surfsideResortTaxFood(price)
		a.tax(22, foodSurfside, price, price)
	}
	var tax int64 = salesStateTax + salesCountyTax + boatTax + roomTourist + roomSports + roomConvention + roomMiamiBeach + roomBalHarbour + roomSurfside + foodHotel + foodHomeless + foodMiamiBeach + foodBalHarbour + foodSurfside
	var beforeTax int64 = price + moreItemsPrice
	var total int64 = beforeTax + tax
	if total < 0 || total > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "total", total, 0, 1_000_000_000_000}
	}
	var cash int64 = floridaCashTotal(total)
	a.Values = []int64{kind, price, place, exempt, inHotel, servesAlcohol, opened, revenueLastYear, first45Days, veterans, moreItemsPrice, moreItemsSurtaxed, moreItemsCount, zone, mainPrice, mainItemSurtaxed, mainOtherSurtaxed, invoicePrice, invoiceSurtaxed, general, withSalesTax, salesStateTax, salesCountyTax, boatTax, roomTourist, roomSports, roomConvention, roomMiamiBeach, roomBalHarbour, roomSurfside, foodHotel, foodOpened, foodHomeless, foodMiamiBeach, foodBalHarbour, foodSurfside, tax, beforeTax, total, cash}
	return &SaleAnswer{a, tax, beforeTax, total, cash}, nil
}

var saleSteps = []planStep{
	{ID: "zone", Shown: "hidden", Period: "sale"},
	{ID: "mainPrice", Shown: "hidden", Period: "sale"},
	{ID: "mainItemSurtaxed", Shown: "hidden", Period: "sale", Rule: "SurtaxedPartOfItem", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "mainOtherSurtaxed", Shown: "hidden", Period: "sale"},
	{ID: "invoicePrice", Shown: "hidden", Period: "sale"},
	{ID: "invoiceSurtaxed", Shown: "hidden", Period: "sale"},
	{ID: "general", Shown: "hidden", Period: "sale"},
	{ID: "withSalesTax", Shown: "hidden", Period: "sale"},
	{ID: "salesStateTax", Shown: "tax", Label: "Florida sales tax", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Period: "sale", Rule: "FloridaSalesTaxStatePart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "salesCountyTax", Shown: "tax", Label: "Miami-Dade sales surtax", Government: "miami-dade", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Collected by the state on the same return.", Period: "sale", Rule: "MiamiDadeSalesTaxInvoiceCountyPart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "boatTax", Shown: "tax", Label: "Florida and Miami-Dade tax on a boat", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "The tax on one boat, with the county surtax, stops at $18,000.", Period: "sale", Rule: "MiamiDadeBoatTax", Settles: "sale", PeriodLaw: "s. 212.05(5), Fla. Stat. (2026)"},
	{ID: "roomTourist", Shown: "tax", Label: "Tourist development tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "TouristDevelopmentTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomSports", Shown: "tax", Label: "Professional sports facility tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "ProfessionalSportsTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomConvention", Shown: "tax", Label: "Convention development tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "ConventionDevelopmentTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomMiamiBeach", Shown: "tax", Label: "Miami Beach resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "MiamiBeachResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomBalHarbour", Shown: "tax", Label: "Bal Harbour resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "BalHarbourResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "roomSurfside", Shown: "tax", Label: "Surfside resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 30th of the month after the sale", Period: "sale", Rule: "SurfsideResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)"},
	{ID: "foodHotel", Shown: "tax", Label: "Hotel food and drink tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "HotelFoodBeverageTax", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "foodOpened", Shown: "hidden", Period: "sale"},
	{ID: "foodHomeless", Shown: "taxIfDue", Label: "Homeless and domestic violence tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Note: "Due because the place serves alcohol and is in its first 45 days, or has more than $400,000 in revenue a year: last year's, or for a new place the projection from its first 45 days.", Period: "sale", Rule: "HomelessTaxOnSale", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "foodMiamiBeach", Shown: "tax", Label: "Miami Beach resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "MiamiBeachResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "foodBalHarbour", Shown: "tax", Label: "Bal Harbour resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "sale", Rule: "BalHarbourResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "foodSurfside", Shown: "tax", Label: "Surfside resort tax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 30th of the month after the sale", Period: "sale", Rule: "SurfsideResortTaxFood", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)"},
	{ID: "tax", Shown: "hidden", Period: "sale"},
	{ID: "beforeTax", Shown: "hidden", Period: "sale"},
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
	UnsecuredNote      int64 // A separate promissory note for part of the price that is not secured by the property, signed or delivered in Florida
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
	unsecuredNote := p.UnsecuredNote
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
	if unsecuredNote < 0 || unsecuredNote > 1_000_000_000_000 {
		return nil, &RangeError{"Closing", "unsecuredNote", unsecuredNote, 0, 1_000_000_000_000}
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
		mortgageTax = floridaMortgageStampTax(mortgage)
		a.tax(2, mortgageTax, mortgage, mortgage)
	}
	var intangibleTax int64
	if mortgage != 0 {
		intangibleTax = floridaIntangibleTax(mortgage)
		a.tax(3, intangibleTax, mortgage, mortgage)
	}
	var noteTax int64
	if unsecuredNote != 0 {
		noteTax = floridaNoteStampTax(unsecuredNote)
		a.tax(4, noteTax, unsecuredNote, unsecuredNote)
	}
	var sellerTax int64
	if foreignSeller == 1 {
		sellerTax = foreignSellerWithholding(price, buyerWillLiveThere)
		a.tax(5, sellerTax, price, price, buyerWillLiveThere)
	}
	var total int64 = deedTax + deedSurtax + mortgageTax + intangibleTax + noteTax
	var withheld int64 = sellerTax
	a.Values = []int64{price, mortgage, singleFamily, foreignSeller, buyerWillLiveThere, unsecuredNote, deedTax, deedSurtax, mortgageTax, intangibleTax, noteTax, sellerTax, total, withheld}
	return &ClosingAnswer{a, total, withheld}, nil
}

var closingSteps = []planStep{
	{ID: "deedTax", Shown: "tax", Label: "State stamp tax on the deed", Government: "florida", PaidBy: "business", Form: "Form DR-219", Due: "When the document is recorded", Period: "document", Rule: "MiamiDadeDeedStateTax", Settles: "document", PeriodLaw: "s. 201.02(1)(a), Fla. Stat. (2026)"},
	{ID: "deedSurtax", Shown: "tax", Label: "County surtax on the deed", Government: "miami-dade", PaidBy: "business", Form: "Form DR-219", Due: "When the document is recorded", Period: "document", Rule: "MiamiDadeDeedSurtax", Settles: "document", PeriodLaw: "s. 201.02(1)(a), Fla. Stat. (2026)"},
	{ID: "mortgageTax", Shown: "tax", Label: "Stamp tax on the mortgage", Government: "florida", PaidBy: "business", Form: "None; the county clerk collects it", Due: "When the document is recorded", Period: "document", Rule: "FloridaMortgageStampTax", Settles: "document", PeriodLaw: "s. 201.08(1)(b), Fla. Stat. (2026)"},
	{ID: "intangibleTax", Shown: "tax", Label: "Intangible tax on the mortgage", Government: "florida", PaidBy: "business", Form: "None; the county clerk collects it", Due: "When the document is recorded", Period: "document", Rule: "FloridaIntangibleTax", Settles: "document", PeriodLaw: "s. 199.133(1), Fla. Stat. (2026)"},
	{ID: "noteTax", Shown: "tax", Label: "Stamp tax on the separate note", Government: "florida", PaidBy: "business", Form: "Form DR-228", Due: "The 20th of the month after the note is signed", Note: "At most $2,450 for one note. A note that the mortgage secures is taxed with the mortgage, not here.", Period: "document", Rule: "FloridaNoteStampTax", Settles: "document", PeriodLaw: "s. 201.08(1)(a), Fla. Stat. (2026)"},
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
	Employees        int64 // Number of employees in the group
	AnnualWages      int64 // One employee's pay for the year
	Periods          int64 // Pay periods in the year (26 = every two weeks)
	Status           int64 // Filing status, Form W-4 Step 1(c): 0 Single or married filing separately, 1 Married filing jointly, 2 Head of household
	Box              int64 // 1 if the box in Form W-4 Step 2 is checked
	OtherIncome      int64 // Form W-4 Step 4(a), other income, per year
	Deductions       int64 // Form W-4 Step 4(b), deductions, per year
	Credits          int64 // Form W-4 Step 3, dependents and credits, per year
	Extra            int64 // Form W-4 Step 4(c), extra withholding each pay period
	Deferral         int64 // What one employee puts into a 401(k) plan in the year before tax (traditional elective deferrals, the same part of every paycheck)
	PredecessorWages int64 // Paid to this employee earlier this year by the previous owner, if you took over the business and the employee came with it; otherwise 0
}

// PayrollYearAnswer holds the named results of PayrollYearPlan.
type PayrollYearAnswer struct {
	Answer
	Wages       int64
	Withheld    int64
	Deferred    int64
	Net         int64
	EmployerTax int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p PayrollYearPlan) Run() (*PayrollYearAnswer, error) {
	rate := p.Rate
	if rate < 0 || rate > 6_400 {
		return nil, &RangeError{"PayrollYear", "rate", rate, 0, 6_400}
	}
	var people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4, deferredTotal, deferredTooMuch int64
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
		deferral := r.Deferral
		predecessorWages := r.PredecessorWages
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
		if deferral < 0 || deferral > 2_450_000 {
			return nil, &RangeError{"PayrollYear", "deferral", deferral, 0, 2_450_000}
		}
		if predecessorWages < 0 || predecessorWages > 10_000_000_000 {
			return nil, &RangeError{"PayrollYear", "predecessorWages", predecessorWages, 0, 10_000_000_000}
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
		var incomeTaxTotalEach int64 = yearIncomeTaxWithheld(max(0, annualWages-deferral), periods, status, box, otherIncome, deductions, credits, extra)
		if incomeTaxTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "incomeTaxTotalEach", incomeTaxTotalEach, 0, 1_000_000_000_000}
		}
		incomeTaxTotal += employees * incomeTaxTotalEach
		if incomeTaxTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "incomeTaxTotal", incomeTaxTotal, 0, 1_000_000_000_000_000}
		}
		var socialSecurityTotalEach int64 = yearSocialSecurityWithheld(annualWages, periods, predecessorWages)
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
		var additionalMedicareTotalEach int64 = yearAdditionalMedicareWithheld(annualWages, periods, predecessorWages)
		if additionalMedicareTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "additionalMedicareTotalEach", additionalMedicareTotalEach, 0, 1_000_000_000_000}
		}
		additionalMedicareTotal += employees * additionalMedicareTotalEach
		if additionalMedicareTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "additionalMedicareTotal", additionalMedicareTotal, 0, 1_000_000_000_000_000}
		}
		var ssWages1Each int64 = quarterSocialSecurityWages(annualWages, periods, 0, predecessorWages)
		if ssWages1Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages1Each", ssWages1Each, 0, 1_000_000_000_000}
		}
		ssWages1 += employees * ssWages1Each
		if ssWages1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages1", ssWages1, 0, 1_000_000_000_000_000}
		}
		var ssWages2Each int64 = quarterSocialSecurityWages(annualWages, periods, 1, predecessorWages)
		if ssWages2Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages2Each", ssWages2Each, 0, 1_000_000_000_000}
		}
		ssWages2 += employees * ssWages2Each
		if ssWages2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages2", ssWages2, 0, 1_000_000_000_000_000}
		}
		var ssWages3Each int64 = quarterSocialSecurityWages(annualWages, periods, 2, predecessorWages)
		if ssWages3Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages3Each", ssWages3Each, 0, 1_000_000_000_000}
		}
		ssWages3 += employees * ssWages3Each
		if ssWages3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "ssWages3", ssWages3, 0, 1_000_000_000_000_000}
		}
		var ssWages4Each int64 = quarterSocialSecurityWages(annualWages, periods, 3, predecessorWages)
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
		var futaWagesEach int64 = yearFutaWages(annualWages, predecessorWages)
		if futaWagesEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "futaWagesEach", futaWagesEach, 0, 1_000_000_000_000}
		}
		futaWages += employees * futaWagesEach
		if futaWages > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "futaWages", futaWages, 0, 1_000_000_000_000_000}
		}
		var rtWages1Each int64 = quarterReemploymentWages(annualWages, periods, 0, predecessorWages)
		if rtWages1Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages1Each", rtWages1Each, 0, 1_000_000_000_000}
		}
		rtWages1 += employees * rtWages1Each
		if rtWages1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages1", rtWages1, 0, 1_000_000_000_000_000}
		}
		var rtWages2Each int64 = quarterReemploymentWages(annualWages, periods, 1, predecessorWages)
		if rtWages2Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages2Each", rtWages2Each, 0, 1_000_000_000_000}
		}
		rtWages2 += employees * rtWages2Each
		if rtWages2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages2", rtWages2, 0, 1_000_000_000_000_000}
		}
		var rtWages3Each int64 = quarterReemploymentWages(annualWages, periods, 2, predecessorWages)
		if rtWages3Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages3Each", rtWages3Each, 0, 1_000_000_000_000}
		}
		rtWages3 += employees * rtWages3Each
		if rtWages3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages3", rtWages3, 0, 1_000_000_000_000_000}
		}
		var rtWages4Each int64 = quarterReemploymentWages(annualWages, periods, 3, predecessorWages)
		if rtWages4Each > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages4Each", rtWages4Each, 0, 1_000_000_000_000}
		}
		rtWages4 += employees * rtWages4Each
		if rtWages4 > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "rtWages4", rtWages4, 0, 1_000_000_000_000_000}
		}
		var deferredTotalEach int64 = deferral
		if deferredTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "deferredTotalEach", deferredTotalEach, 0, 1_000_000_000_000}
		}
		deferredTotal += employees * deferredTotalEach
		if deferredTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"PayrollYear", "deferredTotal", deferredTotal, 0, 1_000_000_000_000_000}
		}
		var deferredTooMuchEach int64 = max(0, deferral-annualWages)
		if deferredTooMuchEach > 0 {
			return nil, &RangeError{"PayrollYear", "deferredTooMuchEach", deferredTooMuchEach, 0, 0}
		}
		deferredTooMuch += employees * deferredTooMuchEach
		if deferredTooMuch > 0 {
			return nil, &RangeError{"PayrollYear", "deferredTooMuch", deferredTooMuch, 0, 0}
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
	var deferred int64 = deferredTotal
	var net int64 = max(0, totalWages-deferredTotal-withheld)
	var employerTax int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + yearReemployment
	a.Values = []int64{rate, people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4, deferredTotal, deferredTooMuch, rateUsed, yearIncomeTax, yearSocialSecurity, yearMedicare, yearAdditionalMedicare, yearEmployerSocialSecurity, yearEmployerMedicare, yearFuta, yearReemployment, wages, withheld, deferred, net, employerTax}
	return &PayrollYearAnswer{a, wages, withheld, deferred, net, employerTax}, nil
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
	{ID: "deferred", Shown: "hidden", Period: "year"},
	{ID: "net", Shown: "hidden", Period: "year"},
	{ID: "employerTax", Shown: "hidden", Period: "year"},
}

// BusinessYearPlaceNotStated is the value of BusinessYearPlan.Place when the user did not say. The
// plan refuses it if a tax depends on the answer.
const BusinessYearPlaceNotStated = 4

// BusinessYearOpenedNotStated is the value of BusinessYearPlan.Opened when the user did not say. The
// plan refuses it if a tax depends on the answer.
const BusinessYearOpenedNotStated = 2

// BusinessYearAreaNotStated is the value of BusinessYearPlan.Area when the user did not say. The plan
// refuses it if a tax depends on the answer.
const BusinessYearAreaNotStated = 38

// BusinessYearMinimumTaxGroupNotStated is the value of BusinessYearPlan.MinimumTaxGroup when the user
// did not say. The plan refuses it if a tax depends on the answer.
const BusinessYearMinimumTaxGroupNotStated = 2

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
	Opened           int64 // Did the place that serves food open this year? Choose "Opened this year" also if it opened fewer than 45 days before the end of last year: 0 Open since last year or longer, 1 Opened this year, 2 Not stated
	RevenueLastYear  int64 // Gross revenue of the establishment in the previous calendar year
	First45Days      int64 // Gross revenue of the first 45 days of business, for a new place that is past them
	First45DaysFood  int64 // The part of the year's food and drink sales made in the first 45 days of business, for a new place
	Veterans         int64 // Is the seller a veterans' organization?: 0 No, 1 Yes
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
	PropertyFl       int64 // Average property owned or rented (at 8 times rent) in Florida
	PropertyAll      int64 // Average property everywhere
	PayrollFl        int64 // Compensation paid in Florida
	PayrollAll       int64 // Compensation paid everywhere
	MinimumTaxGroup  int64 // Has the corporation, together with all companies under common control, ever averaged more than $1,000,000,000 a year of financial statement income over three years ending after 2021?: 0 No, 1 Yes, 2 Not stated
	// Groups may be empty.
	Groups []BusinessYearRow
}

// BusinessYearRow is one entry of BusinessYearPlan.Groups.
type BusinessYearRow struct {
	Employees        int64 // Number of employees in the group
	AnnualWages      int64 // One employee's pay for the year
	Periods          int64 // Pay periods in the year (26 = every two weeks)
	Status           int64 // Filing status, Form W-4 Step 1(c): 0 Single or married filing separately, 1 Married filing jointly, 2 Head of household
	Box              int64 // 1 if the box in Form W-4 Step 2 is checked
	OtherIncome      int64 // Form W-4 Step 4(a), other income, per year
	Deductions       int64 // Form W-4 Step 4(b), deductions, per year
	Credits          int64 // Form W-4 Step 3, dependents and credits, per year
	Extra            int64 // Form W-4 Step 4(c), extra withholding each pay period
	Deferral         int64 // What one employee puts into a 401(k) plan in the year before tax (traditional elective deferrals, the same part of every paycheck)
	PredecessorWages int64 // Paid to this employee earlier this year by the previous owner, if you took over the business and the employee came with it; otherwise 0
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
	opened := p.Opened
	revenueLastYear := p.RevenueLastYear
	first45Days := p.First45Days
	first45DaysFood := p.First45DaysFood
	veterans := p.Veterans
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
	minimumTaxGroup := p.MinimumTaxGroup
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
	if opened < 0 || opened > 2 {
		return nil, &RangeError{"BusinessYear", "opened", opened, 0, 2}
	}
	if revenueLastYear < 0 || revenueLastYear > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "revenueLastYear", revenueLastYear, 0, 1_000_000_000_000}
	}
	if first45Days < 0 || first45Days > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "first45Days", first45Days, 0, 1_000_000_000_000}
	}
	if first45DaysFood < 0 || first45DaysFood > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "first45DaysFood", first45DaysFood, 0, 1_000_000_000_000}
	}
	if veterans < 0 || veterans > 1 {
		return nil, &RangeError{"BusinessYear", "veterans", veterans, 0, 1}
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
	if minimumTaxGroup < 0 || minimumTaxGroup > 2 {
		return nil, &RangeError{"BusinessYear", "minimumTaxGroup", minimumTaxGroup, 0, 2}
	}
	var people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4, deferredTotal, deferredTooMuch int64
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
		deferral := r.Deferral
		predecessorWages := r.PredecessorWages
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
		if deferral < 0 || deferral > 2_450_000 {
			return nil, &RangeError{"BusinessYear", "deferral", deferral, 0, 2_450_000}
		}
		if predecessorWages < 0 || predecessorWages > 10_000_000_000 {
			return nil, &RangeError{"BusinessYear", "predecessorWages", predecessorWages, 0, 10_000_000_000}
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
		var incomeTaxTotalEach int64 = yearIncomeTaxWithheld(max(0, annualWages-deferral), periods, status, box, otherIncome, deductions, credits, extra)
		if incomeTaxTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "incomeTaxTotalEach", incomeTaxTotalEach, 0, 1_000_000_000_000}
		}
		incomeTaxTotal += employees * incomeTaxTotalEach
		if incomeTaxTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "incomeTaxTotal", incomeTaxTotal, 0, 1_000_000_000_000_000}
		}
		var socialSecurityTotalEach int64 = yearSocialSecurityWithheld(annualWages, periods, predecessorWages)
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
		var additionalMedicareTotalEach int64 = yearAdditionalMedicareWithheld(annualWages, periods, predecessorWages)
		if additionalMedicareTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "additionalMedicareTotalEach", additionalMedicareTotalEach, 0, 1_000_000_000_000}
		}
		additionalMedicareTotal += employees * additionalMedicareTotalEach
		if additionalMedicareTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "additionalMedicareTotal", additionalMedicareTotal, 0, 1_000_000_000_000_000}
		}
		var ssWages1Each int64 = quarterSocialSecurityWages(annualWages, periods, 0, predecessorWages)
		if ssWages1Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages1Each", ssWages1Each, 0, 1_000_000_000_000}
		}
		ssWages1 += employees * ssWages1Each
		if ssWages1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages1", ssWages1, 0, 1_000_000_000_000_000}
		}
		var ssWages2Each int64 = quarterSocialSecurityWages(annualWages, periods, 1, predecessorWages)
		if ssWages2Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages2Each", ssWages2Each, 0, 1_000_000_000_000}
		}
		ssWages2 += employees * ssWages2Each
		if ssWages2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages2", ssWages2, 0, 1_000_000_000_000_000}
		}
		var ssWages3Each int64 = quarterSocialSecurityWages(annualWages, periods, 2, predecessorWages)
		if ssWages3Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages3Each", ssWages3Each, 0, 1_000_000_000_000}
		}
		ssWages3 += employees * ssWages3Each
		if ssWages3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "ssWages3", ssWages3, 0, 1_000_000_000_000_000}
		}
		var ssWages4Each int64 = quarterSocialSecurityWages(annualWages, periods, 3, predecessorWages)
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
		var futaWagesEach int64 = yearFutaWages(annualWages, predecessorWages)
		if futaWagesEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "futaWagesEach", futaWagesEach, 0, 1_000_000_000_000}
		}
		futaWages += employees * futaWagesEach
		if futaWages > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "futaWages", futaWages, 0, 1_000_000_000_000_000}
		}
		var rtWages1Each int64 = quarterReemploymentWages(annualWages, periods, 0, predecessorWages)
		if rtWages1Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages1Each", rtWages1Each, 0, 1_000_000_000_000}
		}
		rtWages1 += employees * rtWages1Each
		if rtWages1 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages1", rtWages1, 0, 1_000_000_000_000_000}
		}
		var rtWages2Each int64 = quarterReemploymentWages(annualWages, periods, 1, predecessorWages)
		if rtWages2Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages2Each", rtWages2Each, 0, 1_000_000_000_000}
		}
		rtWages2 += employees * rtWages2Each
		if rtWages2 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages2", rtWages2, 0, 1_000_000_000_000_000}
		}
		var rtWages3Each int64 = quarterReemploymentWages(annualWages, periods, 2, predecessorWages)
		if rtWages3Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages3Each", rtWages3Each, 0, 1_000_000_000_000}
		}
		rtWages3 += employees * rtWages3Each
		if rtWages3 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages3", rtWages3, 0, 1_000_000_000_000_000}
		}
		var rtWages4Each int64 = quarterReemploymentWages(annualWages, periods, 3, predecessorWages)
		if rtWages4Each > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages4Each", rtWages4Each, 0, 1_000_000_000_000}
		}
		rtWages4 += employees * rtWages4Each
		if rtWages4 > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "rtWages4", rtWages4, 0, 1_000_000_000_000_000}
		}
		var deferredTotalEach int64 = deferral
		if deferredTotalEach > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "deferredTotalEach", deferredTotalEach, 0, 1_000_000_000_000}
		}
		deferredTotal += employees * deferredTotalEach
		if deferredTotal > 1_000_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "deferredTotal", deferredTotal, 0, 1_000_000_000_000_000}
		}
		var deferredTooMuchEach int64 = max(0, deferral-annualWages)
		if deferredTooMuchEach > 0 {
			return nil, &RangeError{"BusinessYear", "deferredTooMuchEach", deferredTooMuchEach, 0, 0}
		}
		deferredTooMuch += employees * deferredTooMuchEach
		if deferredTooMuch > 0 {
			return nil, &RangeError{"BusinessYear", "deferredTooMuch", deferredTooMuch, 0, 0}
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
	var deferrals int64
	if deferredTotal != 0 {
		deferrals = 0
		a.assume(11)
	}
	var coveragePayment int64
	if offersCoverage == 0 {
		coveragePayment = acaPaymentNoCoverageYear(people)
		a.tax(12, coveragePayment, people, people)
	}
	var fullTime int64
	if coveragePayment != 0 {
		fullTime = 0
		a.assume(13)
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
		a.tax(16, goodsStateTax, taxableGoods, taxableGoods)
	}
	var goodsCountyTax int64
	if taxableGoods != 0 {
		goodsCountyTax = miamiDadeSalesTaxInvoiceCountyPart(taxableGoods, taxableGoods)
		a.tax(17, goodsCountyTax, taxableGoods, taxableGoods, taxableGoods)
	}
	var roomsStateTax int64
	if roomSales != 0 {
		roomsStateTax = floridaSalesTaxStatePart(roomSales)
		a.tax(18, roomsStateTax, roomSales, roomSales)
	}
	var roomsCountyTax int64
	if roomSales != 0 {
		roomsCountyTax = miamiDadeSalesTaxInvoiceCountyPart(roomSales, roomSales)
		a.tax(19, roomsCountyTax, roomSales, roomSales, roomSales)
	}
	var roomTourist int64
	if roomSales != 0 && zoneRooms == 0 {
		roomTourist = touristDevelopmentTax(roomSales, zoneRooms)
		a.tax(20, roomTourist, roomSales, roomSales, zoneRooms)
	}
	var roomSports int64
	if roomSales != 0 && zoneRooms == 0 {
		roomSports = professionalSportsTax(roomSales, zoneRooms)
		a.tax(21, roomSports, roomSales, roomSales, zoneRooms)
	}
	var roomConvention int64
	if roomSales != 0 && zoneRooms <= 1 {
		roomConvention = conventionDevelopmentTax(roomSales, zoneRooms)
		a.tax(22, roomConvention, roomSales, roomSales, zoneRooms)
	}
	var roomMiamiBeach int64
	if roomSales != 0 && zoneRooms == 1 {
		roomMiamiBeach = miamiBeachResortTaxRooms(roomSales)
		a.tax(23, roomMiamiBeach, roomSales, roomSales)
	}
	var roomBalHarbour int64
	if roomSales != 0 && zoneRooms == 2 {
		roomBalHarbour = balHarbourResortTaxRooms(roomSales)
		a.tax(24, roomBalHarbour, roomSales, roomSales)
	}
	var roomSurfside int64
	if roomSales != 0 && zoneRooms == 3 {
		roomSurfside = surfsideResortTaxRooms(roomSales)
		a.tax(25, roomSurfside, roomSales, roomSales)
	}
	var foodStateTax int64
	if foodSales != 0 {
		foodStateTax = floridaSalesTaxStatePart(foodSales)
		a.tax(26, foodStateTax, foodSales, foodSales)
	}
	var foodCountyTax int64
	if foodSales != 0 {
		foodCountyTax = miamiDadeSalesTaxInvoiceCountyPart(foodSales, foodSales)
		a.tax(27, foodCountyTax, foodSales, foodSales, foodSales)
	}
	var foodHotel int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 1 {
		foodHotel = hotelFoodBeverageTax(foodSales, zoneFood)
		a.tax(28, foodHotel, foodSales, foodSales, zoneFood)
	}
	var foodOpened int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodOpened = opened
		if foodOpened < 0 || foodOpened > 1 {
			return nil, &RangeError{"BusinessYear", "foodOpened", foodOpened, 0, 1}
		}
	}
	var foodLater int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 1 {
		foodLater = foodSales - first45DaysFood
		if foodLater < 0 || foodLater > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "foodLater", foodLater, 0, 1_000_000_000_000}
		}
	}
	var foodHomeless int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 0 {
		foodHomeless = homelessTaxOnSale(foodSales, 0, revenueLastYear, 0, veterans, zoneFood)
		a.tax(31, foodHomeless, foodSales, foodSales, 0, revenueLastYear, 0, veterans, zoneFood)
	}
	var foodHomelessStart int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 1 {
		foodHomelessStart = homelessTaxOnSale(first45DaysFood, 1, 0, 0, veterans, zoneFood)
		a.tax(32, foodHomelessStart, first45DaysFood, first45DaysFood, 1, 0, 0, veterans, zoneFood)
	}
	var foodHomelessLater int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 1 {
		foodHomelessLater = homelessTaxOnSale(foodLater, 1+1, 0, first45Days, veterans, zoneFood)
		a.tax(33, foodHomelessLater, foodLater, foodLater, 1+1, 0, first45Days, veterans, zoneFood)
	}
	var oneStatus int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 0 {
		oneStatus = 0
		a.assume(34)
	}
	var mayStop int64
	if foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 1 {
		mayStop = 0
		a.assume(35)
	}
	var foodMiamiBeach int64
	if foodSales != 0 && zoneFood == 1 {
		foodMiamiBeach = miamiBeachResortTaxFood(foodSales)
		a.tax(36, foodMiamiBeach, foodSales, foodSales)
	}
	var foodBalHarbour int64
	if foodSales != 0 && zoneFood == 2 {
		foodBalHarbour = balHarbourResortTaxFood(foodSales)
		a.tax(37, foodBalHarbour, foodSales, foodSales)
	}
	var foodSurfside int64
	if foodSales != 0 && zoneFood == 3 {
		foodSurfside = surfsideResortTaxFood(foodSales)
		a.tax(38, foodSurfside, foodSales, foodSales)
	}
	var allSales int64 = taxableGoods + roomSales + foodSales
	var salesOnTotal int64
	if allSales != 0 {
		salesOnTotal = 0
		a.assume(40)
	}
	var noAllowance int64
	if allSales != 0 {
		noAllowance = 0
		a.assume(41)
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
		a.tax(44, landSchools, realProperty, realProperty)
	}
	var landCounty int64
	if realProperty != 0 {
		landCounty = propertyTaxCounty2026(realProperty, row)
		a.tax(45, landCounty, realProperty, realProperty, row)
	}
	var landCity int64
	if realProperty != 0 {
		landCity = propertyTaxCity2026(realProperty, row)
		a.tax(46, landCity, realProperty, realProperty, row)
	}
	var landRegional int64
	if realProperty != 0 {
		landRegional = propertyTaxRegional2026(realProperty)
		a.tax(47, landRegional, realProperty, realProperty)
	}
	var taxedEquipment int64 = floridaTangibleTaxableValue(equipment)
	var equipmentSchools int64
	if taxedEquipment != 0 {
		equipmentSchools = propertyTaxSchools2026(taxedEquipment)
		a.tax(49, equipmentSchools, taxedEquipment, taxedEquipment)
	}
	var equipmentCounty int64
	if taxedEquipment != 0 {
		equipmentCounty = propertyTaxCounty2026(taxedEquipment, row)
		a.tax(50, equipmentCounty, taxedEquipment, taxedEquipment, row)
	}
	var equipmentCity int64
	if taxedEquipment != 0 {
		equipmentCity = propertyTaxCity2026(taxedEquipment, row)
		a.tax(51, equipmentCity, taxedEquipment, taxedEquipment, row)
	}
	var equipmentRegional int64
	if taxedEquipment != 0 {
		equipmentRegional = propertyTaxRegional2026(taxedEquipment)
		a.tax(52, equipmentRegional, taxedEquipment, taxedEquipment)
	}
	var smallEquipment int64
	if equipment != 0 && taxedEquipment == 0 {
		smallEquipment = 0
		a.assume(53)
	}
	var noDiscount int64
	if owned != 0 {
		noDiscount = 0
		a.assume(54)
	}
	var propertyTax int64 = landSchools + landCounty + landCity + landRegional + equipmentSchools + equipmentCounty + equipmentCity + equipmentRegional
	var incomeRevenue int64 = revenue
	a.income(56, incomeRevenue)
	var lessExpenses int64 = 0 - expenses
	a.income(57, lessExpenses)
	var lessWages int64
	if totalWages != 0 {
		lessWages = 0 - totalWages
		a.income(58, lessWages)
	}
	var lessEmployerTax int64
	if totalWages != 0 {
		lessEmployerTax = 0 - employerTax
		a.income(59, lessEmployerTax)
	}
	var lessPropertyTax int64
	if propertyTax != 0 {
		lessPropertyTax = 0 - propertyTax
		a.income(60, lessPropertyTax)
	}
	var profit int64 = revenue - expenses - totalWages - employerTax - propertyTax
	if profit < -1_000_000_000_000 || profit > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "profit", profit, -1_000_000_000_000, 1_000_000_000_000}
	}
	a.income(61, profit)
	var deductible int64 = 0
	a.assume(62)
	var minimumTaxCheck int64
	if entity == 2 {
		minimumTaxCheck = minimumTaxGroup
		if minimumTaxCheck < 0 || minimumTaxCheck > 0 {
			return nil, &RangeError{"BusinessYear", "minimumTaxCheck", minimumTaxCheck, 0, 0}
		}
	}
	var fraction int64
	if entity == 2 {
		fraction = floridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll)
	}
	var floridaCorporate int64
	if entity == 2 {
		floridaCorporate = floridaCorporateIncomeTax(profit, fraction)
		a.tax(65, floridaCorporate, profit, profit, fraction)
	}
	var lessFlorida int64
	if entity == 2 {
		lessFlorida = 0 - floridaCorporate
		a.income(66, lessFlorida)
	}
	var federalTaxable int64
	if entity == 2 {
		federalTaxable = profit - floridaCorporate
		a.income(67, federalTaxable)
	}
	var federalCorporate int64
	if entity == 2 {
		federalCorporate = federalCorporateTaxAfterFlorida(profit, fraction)
		a.tax(68, federalCorporate, profit, profit, fraction)
	}
	var lessFederal int64
	if entity == 2 {
		lessFederal = 0 - federalCorporate
		a.income(69, lessFederal)
	}
	var afterTaxes int64
	if entity == 2 {
		afterTaxes = profit - floridaCorporate - federalCorporate
		a.income(70, afterTaxes)
	}
	var noMinimumTax int64
	if entity == 2 {
		noMinimumTax = 0
		a.assume(71)
	}
	var onlyFlorida int64
	if entity == 2 && multiState == 0 {
		onlyFlorida = 0
		a.assume(72)
	}
	var noDividends int64
	if entity == 2 {
		noDividends = 0
		a.assume(73)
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
		a.tax(76, ownSelfEmployment, gain, gain, ownerWages)
	}
	var netEarnings int64
	if entity == 0 {
		netEarnings = selfEmploymentNetEarnings(gain)
	}
	var ownAdditionalMedicare int64
	if entity <= 1 {
		ownAdditionalMedicare = additionalMedicareLiability(ownerWages, netEarnings, ownerStatus)
		a.tax(78, ownAdditionalMedicare, ownerWages, ownerWages, netEarnings, ownerStatus)
	}
	var lessSelfEmployment int64
	if entity == 0 {
		lessSelfEmployment = 0 - ownSelfEmployment
		a.income(79, lessSelfEmployment)
	}
	var sCorporation int64
	if entity == 1 {
		sCorporation = 0
		a.assume(80)
	}
	var lossNotAllowed int64
	if entity <= 1 {
		lossNotAllowed = excessBusinessLoss(max(0, 0-profit), 0, joint)
		a.income(81, lossNotAllowed)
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
		a.income(83, otherOwnerIncome)
	}
	var beforeDeduction int64
	if entity <= 1 {
		beforeDeduction = ownerTaxableIncome(ownerIncome, ownSelfEmployment, 0, ownerStatus)
		a.income(84, beforeDeduction)
	}
	var qualifiedSole int64
	if entity == 0 {
		qualifiedSole = qualifiedBusinessIncome(profit, ownSelfEmployment)
	}
	var qualifiedShare int64
	if entity == 1 {
		qualifiedShare = max(0, profit)
	}
	var qualified int64
	if entity <= 1 {
		qualified = qualifiedSole + qualifiedShare
		if qualified < 0 || qualified > 25_000_000_000 {
			return nil, &RangeError{"BusinessYear", "qualified", qualified, 0, 25_000_000_000}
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
		businessDeduction = qbiDeduction(qualified, wagesPaid, 0, beforeDeduction, 0, ownerStatus, serviceBusiness, 1)
	}
	var lessDeduction int64
	if entity <= 1 {
		lessDeduction = 0 - businessDeduction
		a.income(90, lessDeduction)
	}
	var ownerTaxable int64
	if entity <= 1 {
		ownerTaxable = ownerTaxableIncome(ownerIncome, ownSelfEmployment, businessDeduction, ownerStatus)
		a.income(91, ownerTaxable)
	}
	var taxableWithout int64
	if entity <= 1 {
		taxableWithout = ownerTaxableIncome(ownerOtherIncome, 0, 0, ownerStatus)
	}
	var taxWithout int64
	if entity <= 1 {
		taxWithout = individualIncomeTax(taxableWithout, ownerStatus)
	}
	var ownIncomeTax int64
	if entity <= 1 {
		ownIncomeTax = individualIncomeTax(ownerTaxable, ownerStatus)
		a.tax(94, ownIncomeTax, ownerTaxable, ownerTaxable, ownerStatus)
	}
	var ownIncomeTaxResult int64
	if entity <= 1 {
		ownIncomeTaxResult = ownIncomeTax
		a.income(95, ownIncomeTaxResult)
	}
	var causedByBusiness int64
	if entity <= 1 {
		causedByBusiness = ownIncomeTax - taxWithout
		a.income(96, causedByBusiness)
	}
	var noStateTax int64
	if entity <= 1 {
		noStateTax = 0
		a.assume(97)
	}
	var simpleReturn int64
	if entity <= 1 {
		simpleReturn = 0
		a.assume(98)
	}
	var wageLimit int64
	if entity <= 1 {
		wageLimit = 0
		a.assume(99)
	}
	var leftOut int64 = 0
	a.assume(100)
	var federalBusiness int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + coveragePayment + federalCorporate
	var federalOwner int64 = ownSelfEmployment + ownAdditionalMedicare + ownIncomeTax
	var federalCollected int64 = yearIncomeTax + yearSocialSecurity + yearMedicare + yearAdditionalMedicare
	var floridaBusiness int64 = yearReemployment + floridaCorporate
	var floridaOwner int64 = 0
	var floridaCollected int64 = goodsStateTax + roomsStateTax + foodStateTax
	var countyBusiness int64 = landSchools + landCounty + landCity + landRegional + equipmentSchools + equipmentCounty + equipmentCity + equipmentRegional
	var countyOwner int64 = 0
	var countyCollected int64 = goodsCountyTax + roomsCountyTax + roomTourist + roomSports + roomConvention + roomMiamiBeach + roomBalHarbour + roomSurfside + foodCountyTax + foodHotel + foodHomeless + foodHomelessStart + foodHomelessLater + foodMiamiBeach + foodBalHarbour + foodSurfside
	var allBusiness int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + yearReemployment + coveragePayment + landSchools + landCounty + landCity + landRegional + equipmentSchools + equipmentCounty + equipmentCity + equipmentRegional + floridaCorporate + federalCorporate
	var allOwner int64 = ownSelfEmployment + ownAdditionalMedicare + ownIncomeTax
	var allCollected int64 = yearIncomeTax + yearSocialSecurity + yearMedicare + yearAdditionalMedicare + goodsStateTax + goodsCountyTax + roomsStateTax + roomsCountyTax + roomTourist + roomSports + roomConvention + roomMiamiBeach + roomBalHarbour + roomSurfside + foodStateTax + foodCountyTax + foodHotel + foodHomeless + foodHomelessStart + foodHomelessLater + foodMiamiBeach + foodBalHarbour + foodSurfside
	a.Values = []int64{entity, revenue, expenses, rate, offersCoverage, taxableGoods, roomSales, foodSales, place, inHotel, servesAlcohol, opened, revenueLastYear, first45Days, first45DaysFood, veterans, area, realProperty, equipment, ownerStatus, ownerOtherIncome, ownerWages, serviceBusiness, multiState, salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll, minimumTaxGroup, people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4, deferredTotal, deferredTooMuch, rateUsed, yearIncomeTax, yearSocialSecurity, yearMedicare, yearAdditionalMedicare, yearEmployerSocialSecurity, yearEmployerMedicare, yearFuta, yearReemployment, employerTax, samePay, deferrals, coveragePayment, fullTime, zoneRooms, zoneFood, goodsStateTax, goodsCountyTax, roomsStateTax, roomsCountyTax, roomTourist, roomSports, roomConvention, roomMiamiBeach, roomBalHarbour, roomSurfside, foodStateTax, foodCountyTax, foodHotel, foodOpened, foodLater, foodHomeless, foodHomelessStart, foodHomelessLater, oneStatus, mayStop, foodMiamiBeach, foodBalHarbour, foodSurfside, allSales, salesOnTotal, noAllowance, owned, row, landSchools, landCounty, landCity, landRegional, taxedEquipment, equipmentSchools, equipmentCounty, equipmentCity, equipmentRegional, smallEquipment, noDiscount, propertyTax, incomeRevenue, lessExpenses, lessWages, lessEmployerTax, lessPropertyTax, profit, deductible, minimumTaxCheck, fraction, floridaCorporate, lessFlorida, federalTaxable, federalCorporate, lessFederal, afterTaxes, noMinimumTax, onlyFlorida, noDividends, joint, gain, ownSelfEmployment, netEarnings, ownAdditionalMedicare, lessSelfEmployment, sCorporation, lossNotAllowed, ownerIncome, otherOwnerIncome, beforeDeduction, qualifiedSole, qualifiedShare, qualified, wagesPaid, businessDeduction, lessDeduction, ownerTaxable, taxableWithout, taxWithout, ownIncomeTax, ownIncomeTaxResult, causedByBusiness, noStateTax, simpleReturn, wageLimit, leftOut, federalBusiness, federalOwner, federalCollected, floridaBusiness, floridaOwner, floridaCollected, countyBusiness, countyOwner, countyCollected, allBusiness, allOwner, allCollected}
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
	{ID: "samePay", Shown: "assumption", Label: "Pay is the same on every payday, and each employee works for you all year. Overtime, tips, benefits and employer contributions to retirement plans are not included.", Period: "year"},
	{ID: "deferrals", Shown: "assumption", Label: "Pay that employees put into a 401(k) plan before tax lowers only the income tax withheld. It stays in the wages for all other payroll taxes and in your deductible wages. Catch-up contributions from age 50 and Roth contributions are not included.", Period: "year"},
	{ID: "coveragePayment", Shown: "taxIfDue", Label: "Payment for not offering health coverage", Government: "federal", PaidBy: "business", Form: "Letter 226-J", Due: "When the IRS sends a bill", Note: "Twelve monthly payments. Due only if at least one full-time employee bought subsidised coverage. It cannot be deducted.", Period: "year", Rule: "AcaPaymentNoCoverageYear", Settles: "month", PeriodLaw: "IRC 4980H(c)(1)"},
	{ID: "fullTime", Shown: "assumption", Label: "All employees work at least 30 hours a week, and last year's headcount was the same as this year's.", Period: "year"},
	{ID: "zoneRooms", Shown: "hidden", Period: "year"},
	{ID: "zoneFood", Shown: "hidden", Period: "year"},
	{ID: "goodsStateTax", Shown: "tax", Label: "Florida sales tax on goods and services", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "FloridaSalesTaxStatePart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "goodsCountyTax", Shown: "tax", Label: "Miami-Dade sales surtax on goods and services", Government: "miami-dade", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "MiamiDadeSalesTaxInvoiceCountyPart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "roomsStateTax", Shown: "tax", Label: "Florida sales tax on rooms", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "FloridaSalesTaxStatePart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "roomsCountyTax", Shown: "tax", Label: "Miami-Dade sales surtax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "MiamiDadeSalesTaxInvoiceCountyPart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "roomTourist", Shown: "tax", Label: "Tourist development tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "TouristDevelopmentTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomSports", Shown: "tax", Label: "Professional sports facility tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "ProfessionalSportsTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomConvention", Shown: "tax", Label: "Convention development tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "ConventionDevelopmentTax", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomMiamiBeach", Shown: "tax", Label: "Miami Beach resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "MiamiBeachResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomBalHarbour", Shown: "tax", Label: "Bal Harbour resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "BalHarbourResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "roomSurfside", Shown: "tax", Label: "Surfside resort tax on rooms", Government: "miami-dade", PaidBy: "customer", Form: "City resort tax return", Due: "The 30th of the month after the sale", Period: "year", Rule: "SurfsideResortTaxRooms", Settles: "sale", PeriodLaw: "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)", Estimate: true},
	{ID: "foodStateTax", Shown: "tax", Label: "Florida sales tax on food and drink", Government: "florida", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "FloridaSalesTaxStatePart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodCountyTax", Shown: "tax", Label: "Miami-Dade sales surtax on food and drink", Government: "miami-dade", PaidBy: "customer", Form: "Form DR-15", Due: "The 20th of the month after the sale", Note: "Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.", Period: "year", Rule: "MiamiDadeSalesTaxInvoiceCountyPart", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodHotel", Shown: "tax", Label: "Hotel food and drink tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Period: "year", Rule: "HotelFoodBeverageTax", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodOpened", Shown: "hidden", Period: "year"},
	{ID: "foodLater", Shown: "hidden", Period: "year"},
	{ID: "foodHomeless", Shown: "taxIfDue", Label: "Homeless and domestic violence tax", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Note: "Due because the place serves alcohol and had more than $400,000 in revenue last year.", Period: "year", Rule: "HomelessTaxOnSale", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodHomelessStart", Shown: "taxIfDue", Label: "Homeless and domestic violence tax, first 45 days", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Note: "Every new place that serves alcohol collects this tax in its first 45 days.", Period: "year", Rule: "HomelessTaxOnSale", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "foodHomelessLater", Shown: "taxIfDue", Label: "Homeless and domestic violence tax, after 45 days", Government: "miami-dade", PaidBy: "customer", Form: "County tourist and convention development tax return", Due: "The 20th of the month after the sale", Note: "Due because the revenue of the first 45 days, divided by 45 and multiplied by 365, is more than $400,000.", Period: "year", Rule: "HomelessTaxOnSale", Settles: "sale", PeriodLaw: "s. 212.05, Fla. Stat. (2026)", Estimate: true},
	{ID: "oneStatus", Shown: "assumption", Label: "The homeless and domestic violence tax uses one status for the whole year. If yours changed on February 1, January still follows the old one.", Period: "year"},
	{ID: "mayStop", Shown: "assumption", Label: "A new place whose projected revenue is $400,000 or less stops collecting the homeless and domestic violence tax after 45 days and tells the county within 20 days.", Period: "year"},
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
	{ID: "minimumTaxCheck", Shown: "hidden", Period: "year"},
	{ID: "fraction", Shown: "hidden", Period: "year", Rule: "FloridaApportionmentFraction", Settles: "year", PeriodLaw: "s. 220.11(1), Fla. Stat. (2026)"},
	{ID: "floridaCorporate", Shown: "tax", Label: "Florida corporate income tax", Government: "florida", PaidBy: "business", Form: "Form F-1120", Due: "May 1, 2027", Note: "Computed first, because the federal tax allows a deduction for it.", Period: "year", Rule: "FloridaCorporateIncomeTax", Settles: "year", PeriodLaw: "s. 220.11(1), Fla. Stat. (2026)"},
	{ID: "lessFlorida", Shown: "income", Label: "Florida corporate income tax", Note: "Deductible for the federal tax, but not for Florida's own.", Period: "year"},
	{ID: "federalTaxable", Shown: "result", Label: "Federal taxable income", Period: "year"},
	{ID: "federalCorporate", Shown: "tax", Label: "Federal corporate income tax", Government: "federal", PaidBy: "business", Form: "Form 1120", Due: "April 15, 2027", Note: "Estimated payments are due on April 15, June 15, September 15 and December 15, 2026.", Period: "year", Rule: "FederalCorporateTaxAfterFlorida", Settles: "year", PeriodLaw: "IRC 11(a)"},
	{ID: "lessFederal", Shown: "income", Label: "Federal corporate income tax", Period: "year"},
	{ID: "afterTaxes", Shown: "result", Label: "Profit after income taxes", Period: "year"},
	{ID: "noMinimumTax", Shown: "assumption", Label: "You said that the corporation does not belong to a very large group, so the federal corporate minimum tax is not due. It applies to groups whose financial statement income averages more than $1,000,000,000 a year (IRC 55(b)(2), 59(k)(1)).", Period: "year"},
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
	{ID: "leftOut", Shown: "assumption", Label: "Not included: the local business tax, licence fees, the base erosion tax of groups with $500,000,000 or more in receipts, and taxes on particular products such as fuel, alcohol and tobacco. The portal's rule list has calculators for many of them.", Period: "year"},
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

// EstimatedTaxPlan holds the inputs of the plan for the four estimated income tax payments of a
// corporation for 2026, based on last year alone, so that no payment is short whatever this year's
// profit is.
type EstimatedTaxPlan struct {
	FederalTaxLastYear int64 // Total tax shown on last year's federal return
	IncomeLastYear     int64 // Last year's adjusted federal income on the Florida return: federal taxable income with Florida's additions, among them Florida tax deducted, and subtractions
	Fraction           int64 // Last year's Florida apportionment fraction to six decimals; 1,000,000 for a corporation doing business only in Florida
	LastYearCounts     int64 // Was last year a full tax year of 12 months, and did the corporation file its federal and Florida returns for it?: 0 No, 1 Yes
	LargestIncome      int64 // Highest federal taxable income in any of the last three years, also of a business that the corporation took over
}

// EstimatedTaxAnswer holds the named results of EstimatedTaxPlan.
type EstimatedTaxAnswer struct {
	Answer
	Federal1     int64
	Federal2     int64
	Federal3     int64
	Federal4     int64
	Florida1     int64
	Florida2     int64
	Florida3     int64
	Florida4     int64
	FederalTotal int64
	FloridaTotal int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p EstimatedTaxPlan) Run() (*EstimatedTaxAnswer, error) {
	federalTaxLastYear := p.FederalTaxLastYear
	incomeLastYear := p.IncomeLastYear
	fraction := p.Fraction
	lastYearCounts := p.LastYearCounts
	largestIncome := p.LargestIncome
	if federalTaxLastYear < 0 || federalTaxLastYear > 1_000_000_000_000 {
		return nil, &RangeError{"EstimatedTax", "federalTaxLastYear", federalTaxLastYear, 0, 1_000_000_000_000}
	}
	if incomeLastYear < -1_000_000_000_000 || incomeLastYear > 1_000_000_000_000 {
		return nil, &RangeError{"EstimatedTax", "incomeLastYear", incomeLastYear, -1_000_000_000_000, 1_000_000_000_000}
	}
	if fraction < 0 || fraction > 1_000_000 {
		return nil, &RangeError{"EstimatedTax", "fraction", fraction, 0, 1_000_000}
	}
	if lastYearCounts < 0 || lastYearCounts > 1 {
		return nil, &RangeError{"EstimatedTax", "lastYearCounts", lastYearCounts, 0, 1}
	}
	if largestIncome < 0 || largestIncome > 1_000_000_000_000 {
		return nil, &RangeError{"EstimatedTax", "largestIncome", largestIncome, 0, 1_000_000_000_000}
	}
	a := Answer{plan: estimatedTaxSteps}
	var lastYearCheck int64 = lastYearCounts
	if lastYearCheck < 1 || lastYearCheck > 1 {
		return nil, &RangeError{"EstimatedTax", "lastYearCheck", lastYearCheck, 1, 1}
	}
	var taxShown int64 = federalTaxLastYear
	if taxShown < 1 || taxShown > 1_000_000_000_000 {
		return nil, &RangeError{"EstimatedTax", "taxShown", taxShown, 1, 1_000_000_000_000}
	}
	var notLarge int64 = largestIncome
	if notLarge < 0 || notLarge > 99_999_999 {
		return nil, &RangeError{"EstimatedTax", "notLarge", notLarge, 0, 99_999_999}
	}
	var floridaTaxLastYear int64 = floridaCorporateIncomeTax(incomeLastYear, fraction)
	var federal1 int64 = federalInstallmentFromLastYear(federalTaxLastYear)
	a.tax(4, federal1, federalTaxLastYear, federalTaxLastYear)
	var federal2 int64 = federalInstallmentFromLastYear(federalTaxLastYear)
	a.tax(5, federal2, federalTaxLastYear, federalTaxLastYear)
	var federal3 int64 = federalInstallmentFromLastYear(federalTaxLastYear)
	a.tax(6, federal3, federalTaxLastYear, federalTaxLastYear)
	var federal4 int64 = federalInstallmentFromLastYear(federalTaxLastYear)
	a.tax(7, federal4, federalTaxLastYear, federalTaxLastYear)
	var florida1 int64 = floridaInstallmentFromLastYear(floridaTaxLastYear, 1)
	a.tax(8, florida1, floridaTaxLastYear, floridaTaxLastYear, 1)
	var florida2 int64 = floridaInstallmentFromLastYear(floridaTaxLastYear, 1+1)
	a.tax(9, florida2, floridaTaxLastYear, floridaTaxLastYear, 1+1)
	var florida3 int64 = floridaInstallmentFromLastYear(floridaTaxLastYear, 1+1+1)
	a.tax(10, florida3, floridaTaxLastYear, floridaTaxLastYear, 1+1+1)
	var florida4 int64 = floridaInstallmentFromLastYear(floridaTaxLastYear, 1+1+1+1)
	a.tax(11, florida4, floridaTaxLastYear, floridaTaxLastYear, 1+1+1+1)
	var federalTotal int64 = federal1 + federal2 + federal3 + federal4
	var floridaTotal int64 = florida1 + florida2 + florida3 + florida4
	var safe int64 = 0
	a.assume(14)
	a.Values = []int64{federalTaxLastYear, incomeLastYear, fraction, lastYearCounts, largestIncome, lastYearCheck, taxShown, notLarge, floridaTaxLastYear, federal1, federal2, federal3, federal4, florida1, florida2, florida3, florida4, federalTotal, floridaTotal, safe}
	return &EstimatedTaxAnswer{a, federal1, federal2, federal3, federal4, florida1, florida2, florida3, florida4, federalTotal, floridaTotal}, nil
}

var estimatedTaxSteps = []planStep{
	{ID: "lastYearCheck", Shown: "hidden", Period: "year"},
	{ID: "taxShown", Shown: "hidden", Period: "year"},
	{ID: "notLarge", Shown: "hidden", Period: "year"},
	{ID: "floridaTaxLastYear", Shown: "hidden", Period: "year", Rule: "FloridaCorporateIncomeTax", Settles: "year", PeriodLaw: "s. 220.11(1), Fla. Stat. (2026)"},
	{ID: "federal1", Shown: "tax", Label: "First federal estimated payment", Government: "federal", PaidBy: "business", Form: "Estimated tax", Due: "April 15, 2026", Period: "year", Rule: "FederalInstallmentFromLastYear", Settles: "year", PeriodLaw: "IRC 6655(c)(1)"},
	{ID: "federal2", Shown: "tax", Label: "Second federal estimated payment", Government: "federal", PaidBy: "business", Form: "Estimated tax", Due: "June 15, 2026", Period: "year", Rule: "FederalInstallmentFromLastYear", Settles: "year", PeriodLaw: "IRC 6655(c)(1)"},
	{ID: "federal3", Shown: "tax", Label: "Third federal estimated payment", Government: "federal", PaidBy: "business", Form: "Estimated tax", Due: "September 15, 2026", Period: "year", Rule: "FederalInstallmentFromLastYear", Settles: "year", PeriodLaw: "IRC 6655(c)(1)"},
	{ID: "federal4", Shown: "tax", Label: "Fourth federal estimated payment", Government: "federal", PaidBy: "business", Form: "Estimated tax", Due: "December 15, 2026", Period: "year", Rule: "FederalInstallmentFromLastYear", Settles: "year", PeriodLaw: "IRC 6655(c)(1)"},
	{ID: "florida1", Shown: "tax", Label: "First Florida estimated payment", Government: "florida", PaidBy: "business", Form: "Form F-1120ES", Due: "June 1, 2026", Period: "year", Rule: "FloridaInstallmentFromLastYear", Settles: "year", PeriodLaw: "s. 220.24(1), Fla. Stat. (2026)"},
	{ID: "florida2", Shown: "tax", Label: "Second Florida estimated payment", Government: "florida", PaidBy: "business", Form: "Form F-1120ES", Due: "June 30, 2026", Period: "year", Rule: "FloridaInstallmentFromLastYear", Settles: "year", PeriodLaw: "s. 220.24(1), Fla. Stat. (2026)"},
	{ID: "florida3", Shown: "tax", Label: "Third Florida estimated payment", Government: "florida", PaidBy: "business", Form: "Form F-1120ES", Due: "September 30, 2026", Period: "year", Rule: "FloridaInstallmentFromLastYear", Settles: "year", PeriodLaw: "s. 220.24(1), Fla. Stat. (2026)"},
	{ID: "florida4", Shown: "tax", Label: "Fourth Florida estimated payment", Government: "florida", PaidBy: "business", Form: "Form F-1120ES", Due: "December 31, 2026", Period: "year", Rule: "FloridaInstallmentFromLastYear", Settles: "year", PeriodLaw: "s. 220.24(1), Fla. Stat. (2026)"},
	{ID: "federalTotal", Shown: "hidden", Period: "year"},
	{ID: "floridaTotal", Shown: "hidden", Period: "year"},
	{ID: "safe", Shown: "assumption", Label: "These payments avoid underpayment charges whatever this year's tax is. If this year's tax will be lower than last year's, smaller payments can be enough.", Period: "year"},
}
