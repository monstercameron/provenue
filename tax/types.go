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
	Goods   SaleKind = "goods"   // one item of tangible personal property
	Service SaleKind = "service" // a taxable service, admission or parking
	Room    SaleKind = "room"    // a hotel room or other lodging for six months or less
	Food    SaleKind = "food"    // prepared food and drinks
	Boat    SaleKind = "boat"
)

// SaleInput describes one sale in Miami-Dade County.
type SaleInput struct {
	Kind  SaleKind `json:"kind"`
	Price Money    `json:"price"`
	Place Place    `json:"place"`
	// Exempt is true when the customer or the item is exempt, or the customer gave a resale certificate.
	Exempt bool `json:"exempt"`
	// InHotel, ServesAlcohol and RevenueLastYear matter for food only. ServesAlcohol means a state licence for alcohol drunk on the premises.
	InHotel         bool  `json:"inHotel"`
	ServesAlcohol   bool  `json:"servesAlcohol"`
	RevenueLastYear Money `json:"revenueLastYear"`
	// FoodPeriod selects the annual test (zero), January status or startup collection period.
	FoodPeriod int64 `json:"foodPeriod,omitempty"`
}

// Sale is the tax to add to one sale.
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
	TaxableGoods    Money `json:"taxableGoods"`
	RoomSales       Money `json:"roomSales"`
	FoodSales       Money `json:"foodSales"`
	Place           Place `json:"place"`
	InHotel         bool  `json:"inHotel"`
	ServesAlcohol   bool  `json:"servesAlcohol"`
	RevenueLastYear Money `json:"revenueLastYear"`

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
	Date string     `json:"date"`
	What string     `json:"what"`
	Form string     `json:"form"`
	Gov  Government `json:"government"`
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
