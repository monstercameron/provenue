// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// PaycheckPlan holds the inputs of the plan for what happens to one paycheck: the taxes withheld from
// it, take-home pay, and what the employer's own taxes on it come to.
type PaycheckPlan struct {
	Wages        int64 // Gross pay of this paycheck
	Periods      int64 // Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly
	Status       int64 // Filing status, Form W-4 Step 1(c): 0 Single or married filing separately, 1 Married filing jointly, 2 Head of household
	Box          int64 // 1 if the box in Form W-4 Step 2 is checked
	OtherIncome  int64 // Form W-4 Step 4(a), other income, per year
	Deductions   int64 // Form W-4 Step 4(b), deductions, per year
	Credits      int64 // Form W-4 Step 3, dependents and credits, per year
	Extra        int64 // Form W-4 Step 4(c), extra withholding each pay period
	YtdWages     int64 // Wages already paid to this employee this year by this employer, or by the previous owner of the business
	Rate         int64 // Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan)
	Deferral     int64 // Part of this pay that the employee puts into a 401(k) plan before tax (a traditional elective deferral)
	ClaimsExempt int64 // Does the employee claim exemption from withholding on this year's Form W-4?: 0 No, 1 Yes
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
	claimsExempt := p.ClaimsExempt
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
	if claimsExempt < 0 || claimsExempt > 1 {
		return nil, &RangeError{"Paycheck", "claimsExempt", claimsExempt, 0, 1}
	}
	a := Answer{plan: paycheckSteps}
	var incomeTaxWages int64 = wages - deferral
	if incomeTaxWages < 0 || incomeTaxWages > 10_000_000_000 {
		return nil, &RangeError{"Paycheck", "incomeTaxWages", incomeTaxWages, 0, 10_000_000_000}
	}
	var incomeTax int64
	if claimsExempt == 0 {
		incomeTax = federalIncomeTaxWithheld(incomeTaxWages, periods, status, box, otherIncome, deductions, credits, extra, 0)
		a.tax(1, incomeTax, incomeTaxWages, incomeTaxWages, periods, status, box, otherIncome, deductions, credits, extra, 0)
	}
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
	a.Values = []int64{wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages, rate, deferral, claimsExempt, incomeTaxWages, incomeTax, socialSecurity, medicare, additionalMedicare, employerSocialSecurity, employerMedicare, futa, reemployment, withheld, net, employerTax, employerCost}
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

// SaleOtherRateNotStated is the value of SalePlan.OtherRate when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleOtherRateNotStated = 2

// SaleElsewhereNotStated is the value of SalePlan.Elsewhere when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleElsewhereNotStated = 2

// SaleItemsWrongNotStated is the value of SalePlan.ItemsWrong when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleItemsWrongNotStated = 2

// SalePrepaidNotStated is the value of SalePlan.Prepaid when the user did not say. The plan refuses it
// if a tax depends on the answer.
const SalePrepaidNotStated = 2

// SaleExemptGuestNotStated is the value of SalePlan.ExemptGuest when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleExemptGuestNotStated = 2

// SalePublicBuyerNotStated is the value of SalePlan.PublicBuyer when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SalePublicBuyerNotStated = 2

// SaleLongStayNotStated is the value of SalePlan.LongStay when the user did not say. The plan refuses
// it if a tax depends on the answer.
const SaleLongStayNotStated = 2

// SaleTimeshareNotStated is the value of SalePlan.Timeshare when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleTimeshareNotStated = 2

// SaleRentWrongNotStated is the value of SalePlan.RentWrong when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleRentWrongNotStated = 2

// SalePackagedNotStated is the value of SalePlan.Packaged when the user did not say. The plan refuses
// it if a tax depends on the answer.
const SalePackagedNotStated = 2

// SaleBalExemptNotStated is the value of SalePlan.BalExempt when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleBalExemptNotStated = 2

// SaleBoatLeavesNotStated is the value of SalePlan.BoatLeaves when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleBoatLeavesNotStated = 2

// SaleTrailerNotStated is the value of SalePlan.Trailer when the user did not say. The plan refuses it
// if a tax depends on the answer.
const SaleTrailerNotStated = 2

// SaleCityLodgingNotStated is the value of SalePlan.CityLodging when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleCityLodgingNotStated = 2

// SaleBeachRestaurantNotStated is the value of SalePlan.BeachRestaurant when the user did not say. The
// plan refuses it if a tax depends on the answer.
const SaleBeachRestaurantNotStated = 2

// SaleStateLicenceNotStated is the value of SalePlan.StateLicence when the user did not say. The plan
// refuses it if a tax depends on the answer.
const SaleStateLicenceNotStated = 2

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
	OtherRate       int64 // Is any of it electricity, a new mobile home, or money paid to use a coin-operated amusement machine? Or does the customer run ships, trains or trucks between states and pay tax only for the miles in Florida?: 0 No, 1 Yes, 2 Not stated
	Elsewhere       int64 // Do you deliver any of it, or do the work, outside Miami-Dade County? Or is it a car, a mobile home, or a boat with a trailer, and the buyer's address on the title is in another county?: 0 No, 1 Yes, 2 Not stated
	ItemsWrong      int64 // Is one of the prices the price of several separate things together? Or are two of the entries things that are normally sold in bulk, or that work only together? Or does one of the prices cover several payments of a rental?: 0 No, 1 Yes, 2 Not stated
	Prepaid         int64 // Is the item for more than $5,000 a prepaid calling card or prepaid minutes?: 0 No, 1 Yes, 2 Not stated
	ExemptGuest     int64 // Is the guest a full-time college student, a soldier on active duty, or somebody who lives there as their permanent home? Or is the place a camp for migrant workers or run by a housing authority? Or is it an official stay that a government or a charity with a Florida exemption certificate pays, or that the federal government repays to its employee?: 0 No, 1 Yes, 2 Not stated
	PublicBuyer     int64 // Does a federal, state or city agency or a nonprofit organization pay? Or is it a room or a meal for patients of a hospital, or a meal for the pupils or teachers of a school?: 0 No, 1 Yes, 2 Not stated
	LongStay        int64 // Does the guest have a written lease for more than 6 months, or have they already lived there for 6 months? Or does a company rent a number of rooms from you all the time for more than 6 months?: 0 No, 1 Yes, 2 Not stated
	Timeshare       int64 // Is it a timeshare?: 0 No, 1 Yes, 2 Not stated
	RentWrong       int64 // Does the price leave out a fee that every guest must pay, such as a cleaning or resort fee? Or does it include a deposit that the guest gets back?: 0 No, 1 Yes, 2 Not stated
	Packaged        int64 // Is any of it alcohol in a closed package, to be drunk somewhere else?: 0 No, 1 Yes, 2 Not stated
	BalExempt       int64 // Is any of it alcohol to be drunk somewhere else, or a meal for less than $10 that you deliver to a home on a regular schedule?: 0 No, 1 Yes, 2 Not stated
	BoatLeaves      int64 // Is one of these true? The seller is a private owner and not a registered boat dealer. The buyer lives outside Florida and takes the boat out of the state. The boat is not sold but only docked here, brought in for use, or shown to customers. The buyer carries people or goods with it between states or fishes commercially, and signs an affidavit about the miles. A sales tax on it was already paid in another state.: 0 No, 1 Yes, 2 Not stated
	Trailer         int64 // Does the price include a trailer that is not made for this boat, or that is on another invoice?: 0 No, 1 Yes, 2 Not stated
	CityLodging     int64 // Is the room in a hotel, a motel or an apartment house? In Miami Beach a rooming house counts too.: 0 No, 1 Yes, 2 Not stated
	BeachRestaurant int64 // Is it sold in a restaurant, a bar or a nightclub?: 0 No, 1 Yes, 2 Not stated
	StateLicence    int64 // Does the place have, or need, a state licence to serve food or to sell alcohol?: 0 No, 1 Yes, 2 Not stated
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
	otherRate := p.OtherRate
	elsewhere := p.Elsewhere
	itemsWrong := p.ItemsWrong
	prepaid := p.Prepaid
	exemptGuest := p.ExemptGuest
	publicBuyer := p.PublicBuyer
	longStay := p.LongStay
	timeshare := p.Timeshare
	rentWrong := p.RentWrong
	packaged := p.Packaged
	balExempt := p.BalExempt
	boatLeaves := p.BoatLeaves
	trailer := p.Trailer
	cityLodging := p.CityLodging
	beachRestaurant := p.BeachRestaurant
	stateLicence := p.StateLicence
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
	if otherRate < 0 || otherRate > 2 {
		return nil, &RangeError{"Sale", "otherRate", otherRate, 0, 2}
	}
	if elsewhere < 0 || elsewhere > 2 {
		return nil, &RangeError{"Sale", "elsewhere", elsewhere, 0, 2}
	}
	if itemsWrong < 0 || itemsWrong > 2 {
		return nil, &RangeError{"Sale", "itemsWrong", itemsWrong, 0, 2}
	}
	if prepaid < 0 || prepaid > 2 {
		return nil, &RangeError{"Sale", "prepaid", prepaid, 0, 2}
	}
	if exemptGuest < 0 || exemptGuest > 2 {
		return nil, &RangeError{"Sale", "exemptGuest", exemptGuest, 0, 2}
	}
	if publicBuyer < 0 || publicBuyer > 2 {
		return nil, &RangeError{"Sale", "publicBuyer", publicBuyer, 0, 2}
	}
	if longStay < 0 || longStay > 2 {
		return nil, &RangeError{"Sale", "longStay", longStay, 0, 2}
	}
	if timeshare < 0 || timeshare > 2 {
		return nil, &RangeError{"Sale", "timeshare", timeshare, 0, 2}
	}
	if rentWrong < 0 || rentWrong > 2 {
		return nil, &RangeError{"Sale", "rentWrong", rentWrong, 0, 2}
	}
	if packaged < 0 || packaged > 2 {
		return nil, &RangeError{"Sale", "packaged", packaged, 0, 2}
	}
	if balExempt < 0 || balExempt > 2 {
		return nil, &RangeError{"Sale", "balExempt", balExempt, 0, 2}
	}
	if boatLeaves < 0 || boatLeaves > 2 {
		return nil, &RangeError{"Sale", "boatLeaves", boatLeaves, 0, 2}
	}
	if trailer < 0 || trailer > 2 {
		return nil, &RangeError{"Sale", "trailer", trailer, 0, 2}
	}
	if cityLodging < 0 || cityLodging > 2 {
		return nil, &RangeError{"Sale", "cityLodging", cityLodging, 0, 2}
	}
	if beachRestaurant < 0 || beachRestaurant > 2 {
		return nil, &RangeError{"Sale", "beachRestaurant", beachRestaurant, 0, 2}
	}
	if stateLicence < 0 || stateLicence > 2 {
		return nil, &RangeError{"Sale", "stateLicence", stateLicence, 0, 2}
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
	var mainIsGoods int64
	if kind == 0 {
		mainIsGoods = 1
	}
	var mainIsService int64
	if kind == 1 {
		mainIsService = 1
	}
	var mainIsBoat int64
	if kind == 4 {
		mainIsBoat = 1
	}
	var goodsSold int64 = mainIsGoods + moreItemsCount
	var goodsOrServices int64 = goodsSold + mainIsService
	var delivered int64 = goodsOrServices + mainIsBoat
	var aboveLimit int64 = invoicePrice - invoiceSurtaxed
	var askOtherRate int64
	if exempt == 0 && goodsOrServices >= 1 {
		askOtherRate = otherRate
		if askOtherRate < 0 || askOtherRate > 0 {
			return nil, &RangeError{"Sale", "askOtherRate", askOtherRate, 0, 0}
		}
	}
	var askElsewhere int64
	if exempt == 0 && delivered >= 1 {
		askElsewhere = elsewhere
		if askElsewhere < 0 || askElsewhere > 0 {
			return nil, &RangeError{"Sale", "askElsewhere", askElsewhere, 0, 0}
		}
	}
	var askItemsWrong int64
	if exempt == 0 && goodsSold >= 1 && invoicePrice >= 500_001 {
		askItemsWrong = itemsWrong
		if askItemsWrong < 0 || askItemsWrong > 0 {
			return nil, &RangeError{"Sale", "askItemsWrong", askItemsWrong, 0, 0}
		}
	}
	var askPrepaid int64
	if exempt == 0 && aboveLimit >= 1 {
		askPrepaid = prepaid
		if askPrepaid < 0 || askPrepaid > 0 {
			return nil, &RangeError{"Sale", "askPrepaid", askPrepaid, 0, 0}
		}
	}
	var askExemptGuest int64
	if exempt == 0 && kind == 2 {
		askExemptGuest = exemptGuest
		if askExemptGuest < 0 || askExemptGuest > 0 {
			return nil, &RangeError{"Sale", "askExemptGuest", askExemptGuest, 0, 0}
		}
	}
	var askLongStay int64
	if exempt == 0 && kind == 2 {
		askLongStay = longStay
		if askLongStay < 0 || askLongStay > 0 {
			return nil, &RangeError{"Sale", "askLongStay", askLongStay, 0, 0}
		}
	}
	var askTimeshare int64
	if exempt == 0 && kind == 2 {
		askTimeshare = timeshare
		if askTimeshare < 0 || askTimeshare > 0 {
			return nil, &RangeError{"Sale", "askTimeshare", askTimeshare, 0, 0}
		}
	}
	var askRentWrong int64
	if exempt == 0 && kind == 2 {
		askRentWrong = rentWrong
		if askRentWrong < 0 || askRentWrong > 0 {
			return nil, &RangeError{"Sale", "askRentWrong", askRentWrong, 0, 0}
		}
	}
	var askPublicBuyer int64
	if exempt == 0 && kind >= 2 && kind <= 3 && place >= 1 && place <= 3 {
		askPublicBuyer = publicBuyer
		if askPublicBuyer < 0 || askPublicBuyer > 0 {
			return nil, &RangeError{"Sale", "askPublicBuyer", askPublicBuyer, 0, 0}
		}
	}
	var askPackaged int64
	if exempt == 0 && kind == 3 && place == 0 && inHotel == 0 && servesAlcohol == 1 {
		askPackaged = packaged
		if askPackaged < 0 || askPackaged > 0 {
			return nil, &RangeError{"Sale", "askPackaged", askPackaged, 0, 0}
		}
	}
	var askBalExempt int64
	if exempt == 0 && kind == 3 && place == 2 {
		askBalExempt = balExempt
		if askBalExempt < 0 || askBalExempt > 0 {
			return nil, &RangeError{"Sale", "askBalExempt", askBalExempt, 0, 0}
		}
	}
	var askBoatLeaves int64
	if exempt == 0 && kind == 4 {
		askBoatLeaves = boatLeaves
		if askBoatLeaves < 0 || askBoatLeaves > 0 {
			return nil, &RangeError{"Sale", "askBoatLeaves", askBoatLeaves, 0, 0}
		}
	}
	var askTrailer int64
	if exempt == 0 && kind == 4 {
		askTrailer = trailer
		if askTrailer < 0 || askTrailer > 0 {
			return nil, &RangeError{"Sale", "askTrailer", askTrailer, 0, 0}
		}
	}
	var askCityLodging int64
	if exempt == 0 && kind == 2 && place >= 1 && place <= 3 {
		askCityLodging = cityLodging
		if askCityLodging < 0 || askCityLodging > 1 {
			return nil, &RangeError{"Sale", "askCityLodging", askCityLodging, 0, 1}
		}
	}
	var askBeachRestaurant int64
	if exempt == 0 && kind == 3 && place == 1 {
		askBeachRestaurant = beachRestaurant
		if askBeachRestaurant < 0 || askBeachRestaurant > 1 {
			return nil, &RangeError{"Sale", "askBeachRestaurant", askBeachRestaurant, 0, 1}
		}
	}
	var askStateLicence int64
	if exempt == 0 && kind == 3 && place >= 2 && place <= 3 {
		askStateLicence = stateLicence
		if askStateLicence < 0 || askStateLicence > 1 {
			return nil, &RangeError{"Sale", "askStateLicence", askStateLicence, 0, 1}
		}
	}
	var salesStateTax int64
	if exempt == 0 && withSalesTax >= 1 {
		salesStateTax = floridaSalesTaxStatePart(invoicePrice)
		a.tax(31, salesStateTax, invoicePrice, invoicePrice)
	}
	var salesCountyTax int64
	if exempt == 0 && withSalesTax >= 1 {
		salesCountyTax = miamiDadeSalesTaxInvoiceCountyPart(invoicePrice, invoiceSurtaxed)
		a.tax(32, salesCountyTax, invoicePrice, invoicePrice, invoiceSurtaxed)
	}
	var boatTax int64
	if exempt == 0 && kind == 4 {
		boatTax = miamiDadeBoatTax(price)
		a.tax(33, boatTax, price, price)
	}
	var roomTourist int64
	if exempt == 0 && kind == 2 && place == 0 {
		roomTourist = touristDevelopmentTax(price, zone)
		a.tax(34, roomTourist, price, price, zone)
	}
	var roomSports int64
	if exempt == 0 && kind == 2 && place == 0 {
		roomSports = professionalSportsTax(price, zone)
		a.tax(35, roomSports, price, price, zone)
	}
	var roomConvention int64
	if exempt == 0 && kind == 2 && place <= 1 {
		roomConvention = conventionDevelopmentTax(price, zone)
		a.tax(36, roomConvention, price, price, zone)
	}
	var roomMiamiBeach int64
	if exempt == 0 && kind == 2 && place == 1 && askCityLodging == 1 {
		roomMiamiBeach = miamiBeachResortTaxRooms(price)
		a.tax(37, roomMiamiBeach, price, price)
	}
	var roomBalHarbour int64
	if exempt == 0 && kind == 2 && place == 2 && askCityLodging == 1 {
		roomBalHarbour = balHarbourResortTaxRooms(price)
		a.tax(38, roomBalHarbour, price, price)
	}
	var roomSurfside int64
	if exempt == 0 && kind == 2 && place == 3 && askCityLodging == 1 {
		roomSurfside = surfsideResortTaxRooms(price)
		a.tax(39, roomSurfside, price, price)
	}
	var foodHotel int64
	if exempt == 0 && kind == 3 && place == 0 && inHotel == 1 {
		foodHotel = hotelFoodBeverageTax(price, zone)
		a.tax(40, foodHotel, price, price, zone)
	}
	var foodOpened int64
	if exempt == 0 && kind == 3 && place == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodOpened = opened
		if foodOpened < 0 || foodOpened > 2 {
			return nil, &RangeError{"Sale", "foodOpened", foodOpened, 0, 2}
		}
	}
	var foodHomeless int64
	if exempt == 0 && kind == 3 && place == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodHomeless = homelessTaxOnSale(price, foodOpened, revenueLastYear, first45Days, veterans, zone)
		a.tax(42, foodHomeless, price, price, foodOpened, revenueLastYear, first45Days, veterans, zone)
	}
	var foodMiamiBeach int64
	if exempt == 0 && kind == 3 && place == 1 && askBeachRestaurant == 1 {
		foodMiamiBeach = miamiBeachResortTaxFood(price)
		a.tax(43, foodMiamiBeach, price, price)
	}
	var foodBalHarbour int64
	if exempt == 0 && kind == 3 && place == 2 && askStateLicence == 1 {
		foodBalHarbour = balHarbourResortTaxFood(price)
		a.tax(44, foodBalHarbour, price, price)
	}
	var foodSurfside int64
	if exempt == 0 && kind == 3 && place == 3 && askStateLicence == 1 {
		foodSurfside = surfsideResortTaxFood(price)
		a.tax(45, foodSurfside, price, price)
	}
	var tax int64 = salesStateTax + salesCountyTax + boatTax + roomTourist + roomSports + roomConvention + roomMiamiBeach + roomBalHarbour + roomSurfside + foodHotel + foodHomeless + foodMiamiBeach + foodBalHarbour + foodSurfside
	var beforeTax int64 = price + moreItemsPrice
	var total int64 = beforeTax + tax
	if total < 0 || total > 1_000_000_000_000 {
		return nil, &RangeError{"Sale", "total", total, 0, 1_000_000_000_000}
	}
	var cash int64 = floridaCashTotal(total)
	a.Values = []int64{kind, price, place, exempt, inHotel, servesAlcohol, opened, revenueLastYear, first45Days, veterans, otherRate, elsewhere, itemsWrong, prepaid, exemptGuest, publicBuyer, longStay, timeshare, rentWrong, packaged, balExempt, boatLeaves, trailer, cityLodging, beachRestaurant, stateLicence, moreItemsPrice, moreItemsSurtaxed, moreItemsCount, zone, mainPrice, mainItemSurtaxed, mainOtherSurtaxed, invoicePrice, invoiceSurtaxed, general, withSalesTax, mainIsGoods, mainIsService, mainIsBoat, goodsSold, goodsOrServices, delivered, aboveLimit, askOtherRate, askElsewhere, askItemsWrong, askPrepaid, askExemptGuest, askLongStay, askTimeshare, askRentWrong, askPublicBuyer, askPackaged, askBalExempt, askBoatLeaves, askTrailer, askCityLodging, askBeachRestaurant, askStateLicence, salesStateTax, salesCountyTax, boatTax, roomTourist, roomSports, roomConvention, roomMiamiBeach, roomBalHarbour, roomSurfside, foodHotel, foodOpened, foodHomeless, foodMiamiBeach, foodBalHarbour, foodSurfside, tax, beforeTax, total, cash}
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
	{ID: "mainIsGoods", Shown: "hidden", Period: "sale"},
	{ID: "mainIsService", Shown: "hidden", Period: "sale"},
	{ID: "mainIsBoat", Shown: "hidden", Period: "sale"},
	{ID: "goodsSold", Shown: "hidden", Period: "sale"},
	{ID: "goodsOrServices", Shown: "hidden", Period: "sale"},
	{ID: "delivered", Shown: "hidden", Period: "sale"},
	{ID: "aboveLimit", Shown: "hidden", Period: "sale"},
	{ID: "askOtherRate", Shown: "hidden", Period: "sale"},
	{ID: "askElsewhere", Shown: "hidden", Period: "sale"},
	{ID: "askItemsWrong", Shown: "hidden", Period: "sale"},
	{ID: "askPrepaid", Shown: "hidden", Period: "sale"},
	{ID: "askExemptGuest", Shown: "hidden", Period: "sale"},
	{ID: "askLongStay", Shown: "hidden", Period: "sale"},
	{ID: "askTimeshare", Shown: "hidden", Period: "sale"},
	{ID: "askRentWrong", Shown: "hidden", Period: "sale"},
	{ID: "askPublicBuyer", Shown: "hidden", Period: "sale"},
	{ID: "askPackaged", Shown: "hidden", Period: "sale"},
	{ID: "askBalExempt", Shown: "hidden", Period: "sale"},
	{ID: "askBoatLeaves", Shown: "hidden", Period: "sale"},
	{ID: "askTrailer", Shown: "hidden", Period: "sale"},
	{ID: "askCityLodging", Shown: "hidden", Period: "sale"},
	{ID: "askBeachRestaurant", Shown: "hidden", Period: "sale"},
	{ID: "askStateLicence", Shown: "hidden", Period: "sale"},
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

// ClosingElsewhereNotStated is the value of ClosingPlan.Elsewhere when the user did not say. The plan
// refuses it if a tax depends on the answer.
const ClosingElsewhereNotStated = 2

// ClosingPriceWrongNotStated is the value of ClosingPlan.PriceWrong when the user did not say. The
// plan refuses it if a tax depends on the answer.
const ClosingPriceWrongNotStated = 2

// ClosingExemptDeedNotStated is the value of ClosingPlan.ExemptDeed when the user did not say. The
// plan refuses it if a tax depends on the answer.
const ClosingExemptDeedNotStated = 2

// ClosingLeasedLandNotStated is the value of ClosingPlan.LeasedLand when the user did not say. The
// plan refuses it if a tax depends on the answer.
const ClosingLeasedLandNotStated = 2

// ClosingFutureAdvancesNotStated is the value of ClosingPlan.FutureAdvances when the user did not say.
// The plan refuses it if a tax depends on the answer.
const ClosingFutureAdvancesNotStated = 2

// ClosingOldLoanNotStated is the value of ClosingPlan.OldLoan when the user did not say. The plan
// refuses it if a tax depends on the answer.
const ClosingOldLoanNotStated = 2

// ClosingOldNoteNotStated is the value of ClosingPlan.OldNote when the user did not say. The plan
// refuses it if a tax depends on the answer.
const ClosingOldNoteNotStated = 2

// ClosingLessWithheldNotStated is the value of ClosingPlan.LessWithheld when the user did not say. The
// plan refuses it if a tax depends on the answer.
const ClosingLessWithheldNotStated = 2

// ClosingSpecialLoanNotStated is the value of ClosingPlan.SpecialLoan when the user did not say. The
// plan refuses it if a tax depends on the answer.
const ClosingSpecialLoanNotStated = 2

// ClosingPlan holds the inputs of the plan for the taxes when real property in Miami-Dade County
// changes hands, with or without a loan.
type ClosingPlan struct {
	Price              int64 // Price paid, including any mortgage on the property
	Mortgage           int64 // Debt secured by the property
	SingleFamily       int64 // Does only a single-family home change hands (a house, condominium or cooperative unit)?: 0 No, 1 Yes
	ForeignSeller      int64 // Is the seller a foreign person?: 0 No, 1 Yes
	BuyerWillLiveThere int64 // Will the buyer use the property as a residence?: 0 No, 1 Yes
	UnsecuredNote      int64 // A separate promissory note for part of the price that is not secured by the property, signed or delivered in Florida
	Elsewhere          int64 // Is any part of the property outside Miami-Dade County?: 0 No, 1 Yes, 2 Not stated
	PriceWrong         int64 // Does the price you entered leave out something that the seller gets, such as a thing given in exchange or a debt that the buyer takes over? Is it only a token price from the deed? Or, at a foreclosure sale, is it not the winning bid?: 0 No, 1 Yes, 2 Not stated
	ExemptDeed         int64 // Is one of these true? The property is the home of a married couple, and one gives it to the other or a divorce divides it. A nature conservation organization gives the land to the state or a local government. A government takes the property or threatened in writing to take it. One government agency gives it to another. A bank hands it to the federal agency that guaranteed the loan. A Chapter 11 bankruptcy plan that a court confirmed orders the transfer.: 0 No, 1 Yes, 2 Not stated
	LeasedLand         int64 // Is it a cooperative apartment, and does the cooperative neither own the land nor have a lease that was made for more than 98 years?: 0 No, 1 Yes, 2 Not stated
	FutureAdvances     int64 // Does the loan amount include money that the lender will pay out only later? Or is it a reverse mortgage, and the amount is not the most that you can draw at closing?: 0 No, 1 Yes, 2 Not stated
	OldLoan            int64 // Is it a loan that was already on the property and that the buyer takes over, or that only moves from one lender to another, or does the document only change or renew an older loan?: 0 No, 1 Yes, 2 Not stated
	OldNote            int64 // Does the separate note only renew an older note without new money, or is it the slip of a payment by card, or a student loan?: 0 No, 1 Yes, 2 Not stated
	LessWithheld       int64 // Do you have a letter from the IRS that allows you to withhold less from the foreign seller, or a signed notice from the seller that the gain is not taxed now?: 0 No, 1 Yes, 2 Not stated
	SpecialLoan        int64 // Is one of these true of the loan? It is a federal loan or a loan of the state after a disaster for which the Governor declared an emergency. A city, a county or a state agency borrows the money. A lender borrows it and pledges notes of its own customers. Another state already took a tax on the same document.: 0 No, 1 Yes, 2 Not stated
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
	elsewhere := p.Elsewhere
	priceWrong := p.PriceWrong
	exemptDeed := p.ExemptDeed
	leasedLand := p.LeasedLand
	futureAdvances := p.FutureAdvances
	oldLoan := p.OldLoan
	oldNote := p.OldNote
	lessWithheld := p.LessWithheld
	specialLoan := p.SpecialLoan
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
	if elsewhere < 0 || elsewhere > 2 {
		return nil, &RangeError{"Closing", "elsewhere", elsewhere, 0, 2}
	}
	if priceWrong < 0 || priceWrong > 2 {
		return nil, &RangeError{"Closing", "priceWrong", priceWrong, 0, 2}
	}
	if exemptDeed < 0 || exemptDeed > 2 {
		return nil, &RangeError{"Closing", "exemptDeed", exemptDeed, 0, 2}
	}
	if leasedLand < 0 || leasedLand > 2 {
		return nil, &RangeError{"Closing", "leasedLand", leasedLand, 0, 2}
	}
	if futureAdvances < 0 || futureAdvances > 2 {
		return nil, &RangeError{"Closing", "futureAdvances", futureAdvances, 0, 2}
	}
	if oldLoan < 0 || oldLoan > 2 {
		return nil, &RangeError{"Closing", "oldLoan", oldLoan, 0, 2}
	}
	if oldNote < 0 || oldNote > 2 {
		return nil, &RangeError{"Closing", "oldNote", oldNote, 0, 2}
	}
	if lessWithheld < 0 || lessWithheld > 2 {
		return nil, &RangeError{"Closing", "lessWithheld", lessWithheld, 0, 2}
	}
	if specialLoan < 0 || specialLoan > 2 {
		return nil, &RangeError{"Closing", "specialLoan", specialLoan, 0, 2}
	}
	a := Answer{plan: closingSteps}
	var askElsewhere int64 = elsewhere
	if askElsewhere < 0 || askElsewhere > 0 {
		return nil, &RangeError{"Closing", "askElsewhere", askElsewhere, 0, 0}
	}
	var askPriceWrong int64 = priceWrong
	if askPriceWrong < 0 || askPriceWrong > 0 {
		return nil, &RangeError{"Closing", "askPriceWrong", askPriceWrong, 0, 0}
	}
	var askExemptDeed int64 = exemptDeed
	if askExemptDeed < 0 || askExemptDeed > 0 {
		return nil, &RangeError{"Closing", "askExemptDeed", askExemptDeed, 0, 0}
	}
	var askLeasedLand int64
	if singleFamily == 1 {
		askLeasedLand = leasedLand
		if askLeasedLand < 0 || askLeasedLand > 0 {
			return nil, &RangeError{"Closing", "askLeasedLand", askLeasedLand, 0, 0}
		}
	}
	var askFutureAdvances int64
	if mortgage != 0 {
		askFutureAdvances = futureAdvances
		if askFutureAdvances < 0 || askFutureAdvances > 0 {
			return nil, &RangeError{"Closing", "askFutureAdvances", askFutureAdvances, 0, 0}
		}
	}
	var askOldLoan int64
	if mortgage != 0 {
		askOldLoan = oldLoan
		if askOldLoan < 0 || askOldLoan > 0 {
			return nil, &RangeError{"Closing", "askOldLoan", askOldLoan, 0, 0}
		}
	}
	var askOldNote int64
	if unsecuredNote != 0 {
		askOldNote = oldNote
		if askOldNote < 0 || askOldNote > 0 {
			return nil, &RangeError{"Closing", "askOldNote", askOldNote, 0, 0}
		}
	}
	var askLessWithheld int64
	if foreignSeller == 1 {
		askLessWithheld = lessWithheld
		if askLessWithheld < 0 || askLessWithheld > 0 {
			return nil, &RangeError{"Closing", "askLessWithheld", askLessWithheld, 0, 0}
		}
	}
	var askSpecialLoan int64
	if mortgage != 0 {
		askSpecialLoan = specialLoan
		if askSpecialLoan < 0 || askSpecialLoan > 0 {
			return nil, &RangeError{"Closing", "askSpecialLoan", askSpecialLoan, 0, 0}
		}
	}
	var deedTax int64 = miamiDadeDeedStateTax(price)
	a.tax(9, deedTax, price, price)
	var deedSurtax int64
	if singleFamily == 0 {
		deedSurtax = miamiDadeDeedSurtax(price)
		a.tax(10, deedSurtax, price, price)
	}
	var mortgageTax int64
	if mortgage != 0 {
		mortgageTax = floridaMortgageStampTax(mortgage, 0)
		a.tax(11, mortgageTax, mortgage, mortgage, 0)
	}
	var intangibleTax int64
	if mortgage != 0 {
		intangibleTax = floridaIntangibleTax(mortgage, 0, mortgage, 0)
		a.tax(12, intangibleTax, mortgage, mortgage, 0, mortgage, 0)
	}
	var noteTax int64
	if unsecuredNote != 0 {
		noteTax = floridaNoteStampTax(unsecuredNote)
		a.tax(13, noteTax, unsecuredNote, unsecuredNote)
	}
	var sellerTax int64
	if foreignSeller == 1 {
		sellerTax = foreignSellerWithholding(price, buyerWillLiveThere)
		a.tax(14, sellerTax, price, price, buyerWillLiveThere)
	}
	var total int64 = deedTax + deedSurtax + mortgageTax + intangibleTax + noteTax
	var withheld int64 = sellerTax
	a.Values = []int64{price, mortgage, singleFamily, foreignSeller, buyerWillLiveThere, unsecuredNote, elsewhere, priceWrong, exemptDeed, leasedLand, futureAdvances, oldLoan, oldNote, lessWithheld, specialLoan, askElsewhere, askPriceWrong, askExemptDeed, askLeasedLand, askFutureAdvances, askOldLoan, askOldNote, askLessWithheld, askSpecialLoan, deedTax, deedSurtax, mortgageTax, intangibleTax, noteTax, sellerTax, total, withheld}
	return &ClosingAnswer{a, total, withheld}, nil
}

var closingSteps = []planStep{
	{ID: "askElsewhere", Shown: "hidden", Period: "document"},
	{ID: "askPriceWrong", Shown: "hidden", Period: "document"},
	{ID: "askExemptDeed", Shown: "hidden", Period: "document"},
	{ID: "askLeasedLand", Shown: "hidden", Period: "document"},
	{ID: "askFutureAdvances", Shown: "hidden", Period: "document"},
	{ID: "askOldLoan", Shown: "hidden", Period: "document"},
	{ID: "askOldNote", Shown: "hidden", Period: "document"},
	{ID: "askLessWithheld", Shown: "hidden", Period: "document"},
	{ID: "askSpecialLoan", Shown: "hidden", Period: "document"},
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

// PropertyBillPlan holds the inputs of the plan for the property tax bill for 2026, before the
// discount for paying early.
type PropertyBillPlan struct {
	SchoolValue int64 // Taxable value for school taxes, or -1 if it was not stated. The tax bill and the notice of proposed taxes show it apart from the other value, because the limit of 10% on yearly increases does not count for school taxes
	Value       int64 // Taxable value of the property for all other taxes: county, city and regional districts
	Area        int64 // Row of the Property Appraiser's millage chart for the property
	Year        int64 // Calendar year of the taxes. Only 2026 is covered
}

// PropertyBillAnswer holds the named results of PropertyBillPlan.
type PropertyBillAnswer struct {
	Answer
	Total int64
}

// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.
func (p PropertyBillPlan) Run() (*PropertyBillAnswer, error) {
	schoolValue := p.SchoolValue
	value := p.Value
	area := p.Area
	year := p.Year
	if schoolValue < -1 || schoolValue > 1_000_000_000_000 {
		return nil, &RangeError{"PropertyBill", "schoolValue", schoolValue, -1, 1_000_000_000_000}
	}
	if value < 0 || value > 1_000_000_000_000 {
		return nil, &RangeError{"PropertyBill", "value", value, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 38 {
		return nil, &RangeError{"PropertyBill", "area", area, 0, 38}
	}
	if year < 2_026 || year > 2_026 {
		return nil, &RangeError{"PropertyBill", "year", year, 2_026, 2_026}
	}
	a := Answer{plan: propertyBillSteps}
	var row int64 = area
	if row < 0 || row > 37 {
		return nil, &RangeError{"PropertyBill", "row", row, 0, 37}
	}
	var schoolsStated int64 = schoolValue
	if schoolsStated < 0 || schoolsStated > 1_000_000_000_000 {
		return nil, &RangeError{"PropertyBill", "schoolsStated", schoolsStated, 0, 1_000_000_000_000}
	}
	var billSchools int64 = propertyTaxSchools2026(schoolsStated)
	a.tax(2, billSchools, schoolsStated, schoolsStated)
	var billCounty int64 = propertyTaxCounty2026(value, row)
	a.tax(3, billCounty, value, value, row)
	var billCity int64 = propertyTaxCity2026(value, row)
	a.tax(4, billCity, value, value, row)
	var billRegional int64 = propertyTaxRegional2026(value)
	a.tax(5, billRegional, value, value)
	var total int64 = billSchools + billCounty + billCity + billRegional
	a.Values = []int64{schoolValue, value, area, year, row, schoolsStated, billSchools, billCounty, billCity, billRegional, total}
	return &PropertyBillAnswer{a, total}, nil
}

var propertyBillSteps = []planStep{
	{ID: "row", Shown: "hidden", Period: "bill"},
	{ID: "schoolsStated", Shown: "hidden", Period: "bill"},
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
	var quarterlyForms int64
	if people >= 1 {
		quarterlyForms = 0
		a.assume(9)
	}
	var wages int64 = totalWages
	var withheld int64 = yearIncomeTax + yearSocialSecurity + yearMedicare + yearAdditionalMedicare
	var deferred int64 = deferredTotal
	var net int64 = max(0, totalWages-deferredTotal-withheld)
	var employerTax int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + yearReemployment
	a.Values = []int64{rate, people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4, deferredTotal, deferredTooMuch, rateUsed, yearIncomeTax, yearSocialSecurity, yearMedicare, yearAdditionalMedicare, yearEmployerSocialSecurity, yearEmployerMedicare, yearFuta, yearReemployment, quarterlyForms, wages, withheld, deferred, net, employerTax}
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
	{ID: "quarterlyForms", Shown: "assumption", Label: "You file Form 941 every quarter. If the IRS has told you in writing to file Form 944 once a year, your own share of Social Security and Medicare is rounded once instead of four times, which can change each by up to two cents.", Period: "year"},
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
	Entity              int64 // Legal form of the business: 0 Sole owner, 1 S corporation, 2 C corporation
	Revenue             int64 // All income of the year, without sales taxes collected
	Expenses            int64 // Deductible costs other than wages and the taxes computed here
	Rate                int64 // Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan)
	OffersCoverage      int64 // Does the employer offer health coverage to at least 95% of its full-time employees, or to all but five of them?: 0 No, 1 Yes
	TaxableGoods        int64 // The year's taxable sales of goods and services
	RoomSales           int64 // The year's taxable room sales
	FoodSales           int64 // The year's taxable sales of food and drink
	Place               int64 // Where rooms and food are sold: 0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside, 4 Not stated
	InHotel             int64 // Is the food sold in a hotel or motel?: 0 No, 1 Yes
	ServesAlcohol       int64 // Is the business licensed to serve alcohol on the premises?: 0 No, 1 Yes
	Opened              int64 // Did the place that serves food open this year? Choose "Opened this year" also if it opened fewer than 45 days before the end of last year: 0 Open since last year or longer, 1 Opened this year, 2 Not stated
	RevenueLastYear     int64 // Gross revenue of the establishment in the previous calendar year
	First45Days         int64 // Gross revenue of the first 45 days of business, for a new place that is past them
	First45DaysFood     int64 // The part of the year's food and drink sales made in the first 45 days of business, for a new place
	Veterans            int64 // Is the seller a veterans' organization?: 0 No, 1 Yes
	Area                int64 // Row of the Property Appraiser's millage chart for the property
	RealProperty        int64 // Taxable value of land and buildings for all taxes except those of the schools
	Equipment           int64 // Assessed value of furniture, machines and tools
	OwnerStatus         int64 // Filing status of the owner: 0 Single, 1 Married filing jointly, 2 Head of household, 3 Married filing separately
	OwnerOtherIncome    int64 // The owner's ordinary income from other sources, wages included
	OwnerWages          int64 // The part of it that is wages
	ServiceBusiness     int64 // Is it a specified service business (health, law, accounting, consulting, finance and similar)?: 0 No, 1 Yes
	MultiState          int64 // Is the corporation also taxable in another state?: 0 No, 1 Yes
	SalesFl             int64 // Sales in Florida
	SalesAll            int64 // Sales everywhere
	PropertyFl          int64 // Average property used in Florida: owned property at original cost, rented property at 8 times the yearly rent less rent received from subtenants; without certified sponsored-research property
	PropertyAll         int64 // Average property used everywhere, valued the same way
	PayrollFl           int64 // Compensation paid in Florida
	PayrollAll          int64 // Compensation paid everywhere
	MinimumTaxGroup     int64 // Has the corporation, together with all companies under common control, ever averaged more than $1,000,000,000 a year of financial statement income over three years ending after 2021?: 0 No, 1 Yes, 2 Not stated
	RealPropertySchools int64 // Taxable value for school taxes, or -1 if it was not stated. The tax bill and the notice of proposed taxes show it apart from the other value, because the limit of 10% on yearly increases does not count for school taxes
	Year                int64 // Calendar year of the taxes. Only 2026 is covered
	SubsidyMonths       int64 // Months of 2026 without an offer of coverage in which the Marketplace certified to the employer that a full-time employee had a subsidized health plan, or -1 if this was not stated
	AverageLastYear     int64 // Average number of full-time employees last year (30 hours a week or more, with part-time hours counted as full-time equivalents), or -1 if this was not stated. A business that is new this year states what it expects for this year
	FullTimeEmployees   int64 // Full-time employees in each of these months, or -1 if this was not stated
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
	realPropertySchools := p.RealPropertySchools
	year := p.Year
	subsidyMonths := p.SubsidyMonths
	averageLastYear := p.AverageLastYear
	fullTimeEmployees := p.FullTimeEmployees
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
	if realPropertySchools < -1 || realPropertySchools > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "realPropertySchools", realPropertySchools, -1, 1_000_000_000_000}
	}
	if year < 2_026 || year > 2_026 {
		return nil, &RangeError{"BusinessYear", "year", year, 2_026, 2_026}
	}
	if subsidyMonths < -1 || subsidyMonths > 12 {
		return nil, &RangeError{"BusinessYear", "subsidyMonths", subsidyMonths, -1, 12}
	}
	if averageLastYear < -1 || averageLastYear > 5_000_000 {
		return nil, &RangeError{"BusinessYear", "averageLastYear", averageLastYear, -1, 5_000_000}
	}
	if fullTimeEmployees < -1 || fullTimeEmployees > 5_000_000 {
		return nil, &RangeError{"BusinessYear", "fullTimeEmployees", fullTimeEmployees, -1, 5_000_000}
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
	var quarterlyForms int64
	if people >= 1 {
		quarterlyForms = 0
		a.assume(9)
	}
	var employerTax int64 = yearEmployerSocialSecurity + yearEmployerMedicare + yearFuta + yearReemployment
	var samePay int64
	if people >= 1 {
		samePay = 0
		a.assume(11)
	}
	var deferrals int64
	if deferredTotal != 0 {
		deferrals = 0
		a.assume(12)
	}
	var coveragePossible int64
	if offersCoverage == 0 {
		coveragePossible = acaPaymentNoCoverage(people, 0)
	}
	var coveragePayment int64
	if offersCoverage == 0 && subsidyMonths >= 1 && averageLastYear >= 0 && fullTimeEmployees >= 0 {
		coveragePayment = acaPaymentNoCoverageYear(max(0, fullTimeEmployees), max(0, averageLastYear), max(0, subsidyMonths))
		a.tax(14, coveragePayment, max(0, fullTimeEmployees), max(0, fullTimeEmployees), max(0, averageLastYear), max(0, subsidyMonths))
	}
	var coverageMonths int64
	if offersCoverage == 0 && coveragePossible != 0 && subsidyMonths == -1 {
		coverageMonths = 0
		a.assume(15)
	}
	var coverageAverage int64
	if offersCoverage == 0 && coveragePossible != 0 && subsidyMonths >= 1 && averageLastYear == -1 {
		coverageAverage = 0
		a.assume(16)
	}
	var coverageFullTime int64
	if offersCoverage == 0 && coveragePossible != 0 && subsidyMonths >= 1 && fullTimeEmployees == -1 {
		coverageFullTime = 0
		a.assume(17)
	}
	var coverageSame int64
	if coveragePayment != 0 {
		coverageSame = 0
		a.assume(18)
	}
	var coverageOffered int64
	if offersCoverage == 1 && people >= 1 {
		coverageOffered = 0
		a.assume(19)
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
		a.tax(22, goodsStateTax, taxableGoods, taxableGoods)
	}
	var goodsCountyTax int64
	if taxableGoods != 0 {
		goodsCountyTax = miamiDadeSalesTaxInvoiceCountyPart(taxableGoods, taxableGoods)
		a.tax(23, goodsCountyTax, taxableGoods, taxableGoods, taxableGoods)
	}
	var roomsStateTax int64
	if roomSales != 0 {
		roomsStateTax = floridaSalesTaxStatePart(roomSales)
		a.tax(24, roomsStateTax, roomSales, roomSales)
	}
	var roomsCountyTax int64
	if roomSales != 0 {
		roomsCountyTax = miamiDadeSalesTaxInvoiceCountyPart(roomSales, roomSales)
		a.tax(25, roomsCountyTax, roomSales, roomSales, roomSales)
	}
	var roomTourist int64
	if roomSales != 0 && place == 0 {
		roomTourist = touristDevelopmentTax(roomSales, zoneRooms)
		a.tax(26, roomTourist, roomSales, roomSales, zoneRooms)
	}
	var roomSports int64
	if roomSales != 0 && place == 0 {
		roomSports = professionalSportsTax(roomSales, zoneRooms)
		a.tax(27, roomSports, roomSales, roomSales, zoneRooms)
	}
	var roomConvention int64
	if roomSales != 0 && place <= 1 {
		roomConvention = conventionDevelopmentTax(roomSales, zoneRooms)
		a.tax(28, roomConvention, roomSales, roomSales, zoneRooms)
	}
	var roomMiamiBeach int64
	if roomSales != 0 && place == 1 {
		roomMiamiBeach = miamiBeachResortTaxRooms(roomSales)
		a.tax(29, roomMiamiBeach, roomSales, roomSales)
	}
	var roomBalHarbour int64
	if roomSales != 0 && place == 2 {
		roomBalHarbour = balHarbourResortTaxRooms(roomSales)
		a.tax(30, roomBalHarbour, roomSales, roomSales)
	}
	var roomSurfside int64
	if roomSales != 0 && place == 3 {
		roomSurfside = surfsideResortTaxRooms(roomSales)
		a.tax(31, roomSurfside, roomSales, roomSales)
	}
	var foodStateTax int64
	if foodSales != 0 {
		foodStateTax = floridaSalesTaxStatePart(foodSales)
		a.tax(32, foodStateTax, foodSales, foodSales)
	}
	var foodCountyTax int64
	if foodSales != 0 {
		foodCountyTax = miamiDadeSalesTaxInvoiceCountyPart(foodSales, foodSales)
		a.tax(33, foodCountyTax, foodSales, foodSales, foodSales)
	}
	var foodHotel int64
	if foodSales != 0 && place == 0 && inHotel == 1 {
		foodHotel = hotelFoodBeverageTax(foodSales, zoneFood)
		a.tax(34, foodHotel, foodSales, foodSales, zoneFood)
	}
	var foodOpened int64
	if foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 {
		foodOpened = opened
		if foodOpened < 0 || foodOpened > 1 {
			return nil, &RangeError{"BusinessYear", "foodOpened", foodOpened, 0, 1}
		}
	}
	var foodLater int64
	if foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 1 {
		foodLater = foodSales - first45DaysFood
		if foodLater < 0 || foodLater > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "foodLater", foodLater, 0, 1_000_000_000_000}
		}
	}
	var foodHomeless int64
	if foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 0 {
		foodHomeless = homelessTaxOnSale(foodSales, 0, revenueLastYear, 0, veterans, zoneFood)
		a.tax(37, foodHomeless, foodSales, foodSales, 0, revenueLastYear, 0, veterans, zoneFood)
	}
	var foodHomelessStart int64
	if foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 1 {
		foodHomelessStart = homelessTaxOnSale(first45DaysFood, 1, 0, 0, veterans, zoneFood)
		a.tax(38, foodHomelessStart, first45DaysFood, first45DaysFood, 1, 0, 0, veterans, zoneFood)
	}
	var foodHomelessLater int64
	if foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 1 {
		foodHomelessLater = homelessTaxOnSale(foodLater, 1+1, 0, first45Days, veterans, zoneFood)
		a.tax(39, foodHomelessLater, foodLater, foodLater, 1+1, 0, first45Days, veterans, zoneFood)
	}
	var oneStatus int64
	if foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 0 {
		oneStatus = 0
		a.assume(40)
	}
	var mayStop int64
	if foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 1 {
		mayStop = 0
		a.assume(41)
	}
	var foodMiamiBeach int64
	if foodSales != 0 && place == 1 {
		foodMiamiBeach = miamiBeachResortTaxFood(foodSales)
		a.tax(42, foodMiamiBeach, foodSales, foodSales)
	}
	var foodBalHarbour int64
	if foodSales != 0 && place == 2 {
		foodBalHarbour = balHarbourResortTaxFood(foodSales)
		a.tax(43, foodBalHarbour, foodSales, foodSales)
	}
	var foodSurfside int64
	if foodSales != 0 && place == 3 {
		foodSurfside = surfsideResortTaxFood(foodSales)
		a.tax(44, foodSurfside, foodSales, foodSales)
	}
	var allSales int64 = taxableGoods + roomSales + foodSales
	var salesOnTotal int64
	if allSales != 0 {
		salesOnTotal = 0
		a.assume(46)
	}
	var noAllowance int64
	if allSales != 0 {
		noAllowance = 0
		a.assume(47)
	}
	var landOwned int64 = realProperty + max(0, realPropertySchools)
	var owned int64 = landOwned + equipment
	var row int64
	if owned != 0 {
		row = area
		if row < 0 || row > 37 {
			return nil, &RangeError{"BusinessYear", "row", row, 0, 37}
		}
	}
	var landSchoolValue int64
	if landOwned != 0 {
		landSchoolValue = realPropertySchools
		if landSchoolValue < 0 || landSchoolValue > 1_000_000_000_000 {
			return nil, &RangeError{"BusinessYear", "landSchoolValue", landSchoolValue, 0, 1_000_000_000_000}
		}
	}
	var landSchools int64
	if landOwned != 0 {
		landSchools = propertyTaxSchools2026(landSchoolValue)
		a.tax(52, landSchools, landSchoolValue, landSchoolValue)
	}
	var landCounty int64
	if landOwned != 0 {
		landCounty = propertyTaxCounty2026(realProperty, row)
		a.tax(53, landCounty, realProperty, realProperty, row)
	}
	var landCity int64
	if landOwned != 0 {
		landCity = propertyTaxCity2026(realProperty, row)
		a.tax(54, landCity, realProperty, realProperty, row)
	}
	var landRegional int64
	if landOwned != 0 {
		landRegional = propertyTaxRegional2026(realProperty)
		a.tax(55, landRegional, realProperty, realProperty)
	}
	var taxedEquipment int64 = floridaTangibleTaxableValue(equipment)
	var equipmentSchools int64
	if taxedEquipment != 0 {
		equipmentSchools = propertyTaxSchools2026(taxedEquipment)
		a.tax(57, equipmentSchools, taxedEquipment, taxedEquipment)
	}
	var equipmentCounty int64
	if taxedEquipment != 0 {
		equipmentCounty = propertyTaxCounty2026(taxedEquipment, row)
		a.tax(58, equipmentCounty, taxedEquipment, taxedEquipment, row)
	}
	var equipmentCity int64
	if taxedEquipment != 0 {
		equipmentCity = propertyTaxCity2026(taxedEquipment, row)
		a.tax(59, equipmentCity, taxedEquipment, taxedEquipment, row)
	}
	var equipmentRegional int64
	if taxedEquipment != 0 {
		equipmentRegional = propertyTaxRegional2026(taxedEquipment)
		a.tax(60, equipmentRegional, taxedEquipment, taxedEquipment)
	}
	var smallEquipment int64
	if equipment != 0 && taxedEquipment == 0 {
		smallEquipment = 0
		a.assume(61)
	}
	var noDiscount int64
	if owned != 0 {
		noDiscount = 0
		a.assume(62)
	}
	var propertyTax int64 = landSchools + landCounty + landCity + landRegional + equipmentSchools + equipmentCounty + equipmentCity + equipmentRegional
	var incomeRevenue int64 = revenue
	a.income(64, incomeRevenue)
	var lessExpenses int64 = 0 - expenses
	a.income(65, lessExpenses)
	var lessWages int64
	if totalWages != 0 {
		lessWages = 0 - totalWages
		a.income(66, lessWages)
	}
	var lessEmployerTax int64
	if totalWages != 0 {
		lessEmployerTax = 0 - employerTax
		a.income(67, lessEmployerTax)
	}
	var lessPropertyTax int64
	if propertyTax != 0 {
		lessPropertyTax = 0 - propertyTax
		a.income(68, lessPropertyTax)
	}
	var profit int64 = revenue - expenses - totalWages - employerTax - propertyTax
	if profit < -1_000_000_000_000 || profit > 1_000_000_000_000 {
		return nil, &RangeError{"BusinessYear", "profit", profit, -1_000_000_000_000, 1_000_000_000_000}
	}
	a.income(69, profit)
	var deductible int64 = 0
	a.assume(70)
	var minimumTaxCheck int64
	if entity == 2 {
		minimumTaxCheck = minimumTaxGroup
		if minimumTaxCheck < 0 || minimumTaxCheck > 0 {
			return nil, &RangeError{"BusinessYear", "minimumTaxCheck", minimumTaxCheck, 0, 0}
		}
	}
	var fraction int64
	if entity == 2 {
		fraction = floridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll, 0, 0, 0)
	}
	var floridaCorporate int64
	if entity == 2 {
		floridaCorporate = floridaCorporateIncomeTax(profit, fraction, 0, 0, 0)
		a.tax(73, floridaCorporate, profit, profit, fraction, 0, 0, 0)
	}
	var lessFlorida int64
	if entity == 2 {
		lessFlorida = 0 - floridaCorporate
		a.income(74, lessFlorida)
	}
	var federalTaxable int64
	if entity == 2 {
		federalTaxable = profit - floridaCorporate
		a.income(75, federalTaxable)
	}
	var federalCorporate int64
	if entity == 2 {
		federalCorporate = federalCorporateTaxAfterFlorida(profit, fraction, 0, 0, 0, 0, 0)
		a.tax(76, federalCorporate, profit, profit, fraction, 0, 0, 0, 0, 0)
	}
	var lessFederal int64
	if entity == 2 {
		lessFederal = 0 - federalCorporate
		a.income(77, lessFederal)
	}
	var afterTaxes int64
	if entity == 2 {
		afterTaxes = profit - floridaCorporate - federalCorporate
		a.income(78, afterTaxes)
	}
	var noMinimumTax int64
	if entity == 2 {
		noMinimumTax = 0
		a.assume(79)
	}
	var onlyFlorida int64
	if entity == 2 && multiState == 0 {
		onlyFlorida = 0
		a.assume(80)
	}
	var noDividends int64
	if entity == 2 {
		noDividends = 0
		a.assume(81)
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
		a.tax(84, ownSelfEmployment, gain, gain, ownerWages)
	}
	var netEarnings int64
	if entity == 0 {
		netEarnings = selfEmploymentNetEarnings(gain)
	}
	var ownAdditionalMedicare int64
	if entity <= 1 {
		ownAdditionalMedicare = additionalMedicareLiability(ownerWages, netEarnings, ownerStatus, 0)
		a.tax(86, ownAdditionalMedicare, ownerWages, ownerWages, netEarnings, ownerStatus, 0)
	}
	var lessSelfEmployment int64
	if entity == 0 {
		lessSelfEmployment = 0 - ownSelfEmployment
		a.income(87, lessSelfEmployment)
	}
	var sCorporation int64
	if entity == 1 {
		sCorporation = 0
		a.assume(88)
	}
	var lossNotAllowed int64
	if entity <= 1 {
		lossNotAllowed = excessBusinessLoss(max(0, 0-profit), 0, joint)
		a.income(89, lossNotAllowed)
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
		a.income(91, otherOwnerIncome)
	}
	var beforeDeduction int64
	if entity <= 1 {
		beforeDeduction = ownerTaxableIncome(ownerIncome, ownSelfEmployment, 0, ownerStatus, 0, 0, 0, 0, 0)
		a.income(92, beforeDeduction)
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
		a.income(98, lessDeduction)
	}
	var ownerTaxable int64
	if entity <= 1 {
		ownerTaxable = ownerTaxableIncome(ownerIncome, ownSelfEmployment, businessDeduction, ownerStatus, 0, 0, 0, 0, 0)
		a.income(99, ownerTaxable)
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
		a.tax(102, ownIncomeTax, ownerTaxable, ownerTaxable, ownerStatus)
	}
	var ownIncomeTaxResult int64
	if entity <= 1 {
		ownIncomeTaxResult = ownIncomeTax
		a.income(103, ownIncomeTaxResult)
	}
	var causedByBusiness int64
	if entity <= 1 {
		causedByBusiness = ownIncomeTax - taxWithout
		a.income(104, causedByBusiness)
	}
	var noStateTax int64
	if entity <= 1 {
		noStateTax = 0
		a.assume(105)
	}
	var simpleReturn int64
	if entity <= 1 {
		simpleReturn = 0
		a.assume(106)
	}
	var wageLimit int64
	if entity <= 1 {
		wageLimit = 0
		a.assume(107)
	}
	var leftOut int64 = 0
	a.assume(108)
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
	a.Values = []int64{entity, revenue, expenses, rate, offersCoverage, taxableGoods, roomSales, foodSales, place, inHotel, servesAlcohol, opened, revenueLastYear, first45Days, first45DaysFood, veterans, area, realProperty, equipment, ownerStatus, ownerOtherIncome, ownerWages, serviceBusiness, multiState, salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll, minimumTaxGroup, realPropertySchools, year, subsidyMonths, averageLastYear, fullTimeEmployees, people, totalWages, incomeTaxTotal, socialSecurityTotal, medicareTotal, additionalMedicareTotal, ssWages1, ssWages2, ssWages3, ssWages4, wagesQuarter1, wagesQuarter2, wagesQuarter3, wagesQuarter4, futaWages, rtWages1, rtWages2, rtWages3, rtWages4, deferredTotal, deferredTooMuch, rateUsed, yearIncomeTax, yearSocialSecurity, yearMedicare, yearAdditionalMedicare, yearEmployerSocialSecurity, yearEmployerMedicare, yearFuta, yearReemployment, quarterlyForms, employerTax, samePay, deferrals, coveragePossible, coveragePayment, coverageMonths, coverageAverage, coverageFullTime, coverageSame, coverageOffered, zoneRooms, zoneFood, goodsStateTax, goodsCountyTax, roomsStateTax, roomsCountyTax, roomTourist, roomSports, roomConvention, roomMiamiBeach, roomBalHarbour, roomSurfside, foodStateTax, foodCountyTax, foodHotel, foodOpened, foodLater, foodHomeless, foodHomelessStart, foodHomelessLater, oneStatus, mayStop, foodMiamiBeach, foodBalHarbour, foodSurfside, allSales, salesOnTotal, noAllowance, landOwned, owned, row, landSchoolValue, landSchools, landCounty, landCity, landRegional, taxedEquipment, equipmentSchools, equipmentCounty, equipmentCity, equipmentRegional, smallEquipment, noDiscount, propertyTax, incomeRevenue, lessExpenses, lessWages, lessEmployerTax, lessPropertyTax, profit, deductible, minimumTaxCheck, fraction, floridaCorporate, lessFlorida, federalTaxable, federalCorporate, lessFederal, afterTaxes, noMinimumTax, onlyFlorida, noDividends, joint, gain, ownSelfEmployment, netEarnings, ownAdditionalMedicare, lessSelfEmployment, sCorporation, lossNotAllowed, ownerIncome, otherOwnerIncome, beforeDeduction, qualifiedSole, qualifiedShare, qualified, wagesPaid, businessDeduction, lessDeduction, ownerTaxable, taxableWithout, taxWithout, ownIncomeTax, ownIncomeTaxResult, causedByBusiness, noStateTax, simpleReturn, wageLimit, leftOut, federalBusiness, federalOwner, federalCollected, floridaBusiness, floridaOwner, floridaCollected, countyBusiness, countyOwner, countyCollected, allBusiness, allOwner, allCollected}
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
	{ID: "quarterlyForms", Shown: "assumption", Label: "You file Form 941 every quarter. If the IRS has told you in writing to file Form 944 once a year, your own share of Social Security and Medicare is rounded once instead of four times, which can change each by up to two cents.", Period: "year"},
	{ID: "employerTax", Shown: "hidden", Period: "year"},
	{ID: "samePay", Shown: "assumption", Label: "Pay is the same on every payday, and each employee works for you all year. Overtime, tips, benefits and employer contributions to retirement plans are not included. Nobody claims on Form W-4 to be exempt from income tax withholding.", Period: "year"},
	{ID: "deferrals", Shown: "assumption", Label: "Pay that employees put into a 401(k) plan before tax lowers only the income tax withheld. It stays in the wages for all other payroll taxes and in your deductible wages. Catch-up contributions from age 50 and Roth contributions are not included.", Period: "year"},
	{ID: "coveragePossible", Shown: "hidden", Period: "month", Rule: "AcaPaymentNoCoverage", Settles: "month", PeriodLaw: "IRC 4980H(c)(1)"},
	{ID: "coveragePayment", Shown: "taxIfDue", Label: "Payment for not offering health coverage", Government: "federal", PaidBy: "business", Form: "Letter 226-J", Due: "When the IRS sends a bill", Note: "One payment for each month in which a full-time employee was certified as having a subsidized health plan. It cannot be deducted.", Period: "year", Rule: "AcaPaymentNoCoverageYear", Settles: "month", PeriodLaw: "IRC 4980H(c)(1)"},
	{ID: "coverageMonths", Shown: "assumption", Label: "The payment for not offering health coverage is not included, because you did not say in how many months the Marketplace certified to you that a full-time employee had a subsidized health plan. It is due for such months if you averaged 50 or more full-time employees last year.", Period: "year"},
	{ID: "coverageAverage", Shown: "assumption", Label: "The payment for not offering health coverage is not included, because you did not state last year's average number of full-time employees. It is due if that was 50 or more.", Period: "year"},
	{ID: "coverageFullTime", Shown: "assumption", Label: "The payment for not offering health coverage is not included, because you did not state the number of full-time employees in the months with a subsidized plan.", Period: "year"},
	{ID: "coverageSame", Shown: "assumption", Label: "The number of full-time employees was the same in each month with a subsidized health plan.", Period: "year"},
	{ID: "coverageOffered", Shown: "assumption", Label: "You offer health coverage. If it is too expensive for an employee or covers too little, and the employee has a subsidized plan instead, another payment can be due (IRC 4980H(b)). It is not included.", Period: "year"},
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
	{ID: "landOwned", Shown: "hidden", Period: "bill"},
	{ID: "owned", Shown: "hidden", Period: "bill"},
	{ID: "row", Shown: "hidden", Period: "bill"},
	{ID: "landSchoolValue", Shown: "hidden", Period: "bill"},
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
	{ID: "floridaCorporate", Shown: "tax", Label: "Florida corporate income tax", Government: "florida", PaidBy: "business", Form: "Form F-1120", Due: "May 3, 2027", Note: "Computed first, because the federal tax allows a deduction for it.", Period: "year", Rule: "FloridaCorporateIncomeTax", Settles: "year", PeriodLaw: "s. 220.11(1), Fla. Stat. (2026)"},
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
	var floridaTaxLastYear int64 = floridaCorporateIncomeTax(incomeLastYear, fraction, 0, 0, 0)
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
