package tax

// Place is where in Miami-Dade County a sale happens: one of the constants below, or the name of a city as in the county's and the state's tax tables. Room
// and food taxes differ only for three municipalities. An unknown name is an error; an empty one is an error when a tax depends on it.
type Place string

// Places with their own room and food taxes, and everywhere else.
const (
	Elsewhere  Place = "elsewhere"
	MiamiBeach Place = "miami-beach"
	BalHarbour Place = "bal-harbour"
	Surfside   Place = "surfside"
)

// SaleKind is what is being sold.
type SaleKind string

// The kinds of sale the portal asks about.
const (
	Goods   SaleKind = "goods"   // one item of tangible personal property; further items go into SaleInput.MoreItems
	Service SaleKind = "service" // a taxable service, admission or parking
	Room    SaleKind = "room"    // a hotel room or other lodging for six months or less
	Food    SaleKind = "food"    // prepared food and drinks
	Boat    SaleKind = "boat"
)

// Opened says how long a restaurant or bar has been open. It decides which revenue counts for the homeless and domestic violence tax. The empty value means "not
// stated" and is an error where that tax may be due.
type Opened string

// The ages of a place that the law treats differently. A place that opened fewer than 45 days before the end of last year still counts as new.
const (
	OpenBefore      Opened = "before"        // open since last year or longer: last year's revenue decides
	OpenFirst45Days Opened = "first_45_days" // in its first 45 days: the tax is always due
	OpenNew         Opened = "new"           // new and past its first 45 days: the projection from these days decides
)

// Item is a number of equal goods on an invoice.
type Item struct {
	Quantity int64 `json:"quantity"`
	// Price is the taxable price of one.
	Price Money `json:"price"`
}

// SaleInput describes one sale or invoice in Miami-Dade County.
type SaleInput struct {
	Kind  SaleKind `json:"kind"`
	Price Money    `json:"price"`
	// MoreItems are taxable goods on the same invoice. The county surtax stops at $5,000 for each item, so every kind of item needs its own entry. Things that are
	// normally sold in bulk, or that form one working unit, are one item.
	MoreItems []Item `json:"moreItems,omitempty"`
	Place     Place  `json:"place"`
	// Exempt is true when the whole sale is exempt, or the customer gave a resale certificate.
	Exempt bool `json:"exempt"`
	// The rest matters for food only. ServesAlcohol means a state licence for alcohol drunk on the premises.
	InHotel       bool   `json:"inHotel"`
	ServesAlcohol bool   `json:"servesAlcohol"`
	Opened        Opened `json:"opened,omitempty"`
	// RevenueLastYear is needed for OpenBefore. For a sale in January it is the revenue of the year before last, because a new status starts on February 1.
	RevenueLastYear Money `json:"revenueLastYear"`
	// First45Days is the gross revenue of the first 45 days, needed for OpenNew.
	First45Days Money `json:"first45Days,omitempty"`
	Veterans    bool  `json:"veterans,omitempty"`
}

// Sale is the tax to add to one sale. Price is the price of everything before tax.
type Sale struct {
	Price Money  `json:"price"`
	Lines []Line `json:"lines"`
	Tax   Money  `json:"tax"`
	Total Money  `json:"total"`
	// CashTotal is the total rounded to the nickel, which Florida allows for cash since May 11, 2026.
	CashTotal Money `json:"cashTotal"`
}

// ClosingInput describes the purchase of real property in Miami-Dade County, with or without a loan.
type ClosingInput struct {
	Price Money `json:"price"`
	// Mortgage is the debt secured by the property.
	Mortgage Money `json:"mortgage"`
	// SingleFamily is true when only a single-family home changes hands (a house, condominium or cooperative unit). It frees the deed from the county surtax.
	SingleFamily bool `json:"singleFamily"`
	// ForeignSeller is true when the seller is a foreign person, so that the buyer must withhold.
	ForeignSeller bool `json:"foreignSeller"`
	// BuyerWillLiveThere lowers that withholding for homes up to $1,000,000.
	BuyerWillLiveThere bool `json:"buyerWillLiveThere"`
	// UnsecuredNote is a separate promissory note for part of the price that the property does not secure, signed or delivered in Florida.
	UnsecuredNote Money `json:"unsecuredNote,omitempty"`
}

// Closing lists the taxes due when the deed and mortgage are recorded.
type Closing struct {
	Lines []Line `json:"lines"`
	Total Money  `json:"total"`
	// Withheld is taken from a foreign seller's price and is not a cost.
	Withheld Money `json:"withheld"`
}

// PropertyBill is one year's property tax bill, before the discount for paying early.
type PropertyBill struct {
	Lines []Line `json:"lines"`
	Total Money  `json:"total"`
}

// Entity is the legal form of the business.
type Entity string

// Legal forms.
const (
	SoleProprietor Entity = "sole_proprietor"
	SCorporation   Entity = "s_corporation"
	CCorporation   Entity = "c_corporation"
)

// Answer is the answer to a question that must not be skipped. The empty value means "not stated".
type Answer string

// The two answers.
const (
	No  Answer = "no"
	Yes Answer = "yes"
)

// Factors are the amounts behind Florida's apportionment fraction. Use them only for a corporation taxable in Florida and in another state.
type Factors struct {
	SalesFlorida, SalesEverywhere       Money
	PropertyFlorida, PropertyEverywhere Money
	PayrollFlorida, PayrollEverywhere   Money
}

// YearInput describes a business in Miami-Dade County for one calendar year, 2026.
type YearInput struct {
	Entity Entity `json:"entity"`
	// Revenue is all income; Expenses are deductible costs other than wages and the taxes computed here.
	Revenue  Money `json:"revenue"`
	Expenses Money `json:"expenses"`
	// Payroll lists groups of employees with equal pay. For an S corporation include the owner's own salary.
	Payroll []PayrollYearInput `json:"payroll"`
	// OffersCoverage says that the employer offers affordable health coverage to its full-time employees.
	OffersCoverage bool `json:"offersCoverage"`

	// TaxableGoods, RoomSales and FoodSales are the year's taxable sales, before tax, by kind.
	TaxableGoods  Money `json:"taxableGoods"`
	RoomSales     Money `json:"roomSales"`
	FoodSales     Money `json:"foodSales"`
	Place         Place `json:"place"`
	InHotel       bool  `json:"inHotel"`
	ServesAlcohol bool  `json:"servesAlcohol"`
	// Opened is OpenBefore or, for a place that opened this year, OpenNew. A new place also states its revenue and its food sales in the first 45 days.
	Opened          Opened `json:"opened,omitempty"`
	RevenueLastYear Money  `json:"revenueLastYear"`
	First45Days     Money  `json:"first45Days,omitempty"`
	First45DaysFood Money  `json:"first45DaysFood,omitempty"`
	Veterans        bool   `json:"veterans,omitempty"`

	// Area is the label of the property's row in the Property Appraiser's millage chart (Areas lists them), for example "0200 Miami Beach". It may be
	// empty only if the business owns neither property nor equipment.
	Area string `json:"area"`
	// RealProperty is the taxable value of land and buildings the business owns. Equipment is the assessed value of its furniture, machines and tools.
	RealProperty Money `json:"realProperty"`
	Equipment    Money `json:"equipment"`

	// Owner* describe the owner's own tax return. They are ignored for a C corporation.
	OwnerStatus int64 `json:"ownerStatus"`
	// OwnerOtherIncome is ordinary income from other sources; OwnerWages is the part of it that is wages from another employer.
	// For an S corporation both include the salary the company pays the owner.
	OwnerOtherIncome Money `json:"ownerOtherIncome"`
	OwnerWages       Money `json:"ownerWages"`
	// ServiceBusiness is true for health, law, accounting, consulting, finance and similar fields, which lose the business income deduction at high
	// incomes.
	ServiceBusiness bool `json:"serviceBusiness"`

	// MultiState holds the apportionment factors of a C corporation that is also taxable in another state; nil otherwise.
	MultiState *Factors `json:"multiState,omitempty"`
	// MinimumTaxGroup must be answered for a C corporation: has it, with all companies under common control, averaged more than $1,000,000,000 a year of financial
	// statement income over three years since 2021? Such a corporation may owe the corporate minimum tax, which is not computed here, so Yes is an error.
	MinimumTaxGroup Answer `json:"minimumTaxGroup,omitempty"`
}

// Step is one line of the income computation, so that the reader can follow how the taxable amount came about.
type Step struct {
	Label  string `json:"label"`
	Amount Money  `json:"amount"`
	// Result marks a subtotal.
	Result bool   `json:"result,omitempty"`
	Note   string `json:"note,omitempty"`
}

// GovernmentTotal splits one government's taxes by who bears them.
type GovernmentTotal struct {
	Government Government `json:"government"`
	// Business is the cost to the business; Owner is on the owner's own return; Collected is money taken from customers and employees and passed on.
	Business  Money `json:"business"`
	Owner     Money `json:"owner"`
	Collected Money `json:"collected"`
}

// Deadline is a filing date.
type Deadline struct {
	Date string `json:"date"`
	// PayBy is the last day to start an electronic payment, one business day before Date for Florida. Note says what is uncertain about the date.
	PayBy string     `json:"payBy"`
	Note  string     `json:"note"`
	What  string     `json:"what"`
	Form  string     `json:"form"`
	Gov   Government `json:"government"`
}

// Year is a business's taxes for 2026.
type Year struct {
	Lines    []Line            `json:"lines"`
	Income   []Step            `json:"income"`
	Totals   []GovernmentTotal `json:"totals"`
	Business Money             `json:"business"`
	Owner    Money             `json:"owner"`
	// Collected is owed to governments but paid by customers and employees.
	Collected Money      `json:"collected"`
	Calendar  []Deadline `json:"calendar"`
	// Assumptions are the choices made for the reader, in plain words.
	Assumptions []string `json:"assumptions"`
}
