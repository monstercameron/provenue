# The 18 functions

Package `taxes`. All money is `int64` in whole cents. These names, parameters and units are fixed: they do not change when the law changes.

Unless the law or this page says otherwise, a function computes exactly and rounds once, at the end, to the nearest cent, half a cent up. `status` codes and ranges are given at each function. Every argument lies in its range; a function must return an answer for every argument in its range.
"Money" means 0 to 1,000,000,000,000 cents.

```go
// Percentage method for automated payroll systems (Publication 15-T, Worksheet 1A), Form W-4 from 2020 or later, standard and Step 2 checkbox schedules. The worksheet is evaluated exactly;
// only the result is rounded, to the cent. No whole-dollar rounding. wages 0..100,000,000; periodsPerYear 1..366; status 0 single or married filing separately, 1 married filing jointly, 2 head of household;
// step2 0 or 1; credits (Step 3), otherIncome (4a), deductions (4b) 0..1,000,000,000 a year; extra (4c) 0..10,000,000 a paycheck.
func FederalWithholding(wages, periodsPerYear, status, step2, credits, otherIncome, deductions, extra int64) int64

// One paycheck. ytd is what this employer paid this employee earlier in the year. wages 0..10,000,000,000; ytd money.
// The amount for a paycheck is the rounded tax on the part of this paycheck that is taxed.
func SocialSecurityEmployee(wages, ytd int64) int64
func MedicareEmployee(wages int64) int64                 // the basic rate only, without the additional tax
func AdditionalMedicareWithheld(wages, ytd int64) int64
func SupplementalWithheld(payment, ytdSupplemental int64) int64 // optional flat rate, with the mandatory rate above the yearly threshold; payment 0..10,000,000,000
func FUTAEmployer(wages, ytd int64) int64                // one employee and payment, full state credit, no credit reduction; wages 0..10,000,000,000

// Social Security and Medicare parts for one person and one year, without the additional Medicare tax. netProfit 0..10,000,000,000; ssWages (wages already subject to Social Security) money.
func SelfEmploymentTax(netProfit, ssWages int64) int64

func CorporateIncomeTax(taxableIncome int64) int64       // -1,000,000,000,000..1,000,000,000,000; a loss gives 0
func IndividualIncomeTax(taxableIncome, status int64) int64 // rate schedules, ordinary income only; money; status 0 single, 1 joint or surviving spouse, 2 head of household, 3 married filing separately
// The employer is a large employer exactly when fullTimeEmployees is 50 or more. There are no part-time employees. At least one employee got a premium tax credit.
func ACAPaymentA(fullTimeEmployees int64) int64          // section 4980H(a), one month, one employer with no related companies that offers no coverage; 0..100,000

func FloridaSalesTax(price int64) int64                  // state tax plus Miami-Dade surtax on one item of tangible personal property sold in Miami-Dade; money
func FloridaCorporateTax(adjustedIncome, fractionMillionths int64) int64 // income may be negative, down to -1,000,000,000,000; fraction 0..1,000,000 multiplies the income before the exemption is subtracted
// As the return form does it: each of the three factors is rounded to millionths, then multiplied by its weight and rounded to millionths again, then the three are added (half up each time; weights of 2/3 and 1/3 are exact).
func FloridaApportionment(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll int64) int64 // millionths, nearest; money; each Florida amount is at most its total
func FloridaReemployment(wages, ytd, rate int64) int64   // rate per 100,000 of wages (2.7% is 2700), 100..6400; wages 0..10,000,000,000
func FloridaNoteStampTax(debt int64) int64               // unsecured note; money
func DeedTaxMiamiDade(consideration, singleFamilyOnly int64) int64 // state tax plus county surtax; money; singleFamilyOnly 0 or 1

// County taxes only: tourist development, professional sports facility and convention development tax, each rounded separately, then added.
// place 0 elsewhere in the county, 1 Miami Beach, 2 Bal Harbour or Surfside; money
func MiamiDadeLodgingTaxes(rent, place int64) int64

// Tax bill for real property in the unincorporated area (code 3000): every authority on the adopted chart rounded separately, the same taxable value for all; money.
// Millage is adopted once a year in September. The last adopted chart applies until a new one is adopted.
func PropertyTaxUnincorporated(taxableValue int64) int64
```

One input is left out of all scoring because the law says nothing about it: `FloridaApportionment` when all three totals are zero.
