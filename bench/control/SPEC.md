# Control group: the same taxes, written the ordinary way

Purpose: measure what careful, conventional engineering (Go plus unit tests, no proofs) gets wrong on the same material, so that the benefit of proofs is measured instead of claimed.

Each control team writes one package, `bench/control/<team>/` (package name = team name), from the law in `law/` and the records in `research/*.json` only.

**Do not open** `proofs/`, `kernel/`, `tax/`, `bench/external/`, `devlog/` or another team's directory. Work as a competent engineer normally would: read the record and the law, write the code, write
table-driven unit tests, fix what they find. Do not write proofs. Do not tell anyone that a number "looks wrong" elsewhere; record problems in your own `NOTES.md`.

All money is `int64` cents. Every function returns the tax in cents, rounded to the cent as the law or the record says (half up when nothing else is stated). Inputs are valid: amounts are 0 to
1,000,000,000,000 cents unless stated; the functions need not return errors.

```go
// status: 0 single or married filing separately, 1 married filing jointly, 2 head of household
// Percentage method for automated payroll (Pub. 15-T Worksheet 1A), 2020-or-later Form W-4, result in cents, no whole-dollar rounding. wages up to 100,000,000 cents.
func FederalWithholding(wages, periodsPerYear int64, status int, step2 bool, dependents, otherIncome, deductions, extra int64) int64
func SocialSecurityEmployee(wages, ytdWages int64) int64          // one paycheck; ytd before this paycheck
func MedicareEmployee(wages int64) int64                          // 1.45% part only
func AdditionalMedicareWithheld(wages, ytdWages int64) int64
func SupplementalWithheld(payment, ytdSupplemental int64) int64   // optional flat rate, with the mandatory rate over the threshold
func FUTAEmployer(wages, ytdWages int64) int64                    // one employee and payment, full state credit, no credit reduction
func SelfEmploymentTax(netProfit, socialSecurityWages int64) int64 // Social Security + Medicare parts, no Additional Medicare
func CorporateIncomeTax(taxableIncome int64) int64                // may be negative input: loss
func IndividualIncomeTax(taxableIncome int64, status int) int64   // status here: 0 single, 1 joint, 2 head of household, 3 married separately; ordinary income only
func ACAPaymentA(fullTimeEmployees int64) int64                   // one month, stand-alone employer that offers no coverage
func FloridaSalesTax(taxable, items5000Base int64) int64          // state tax plus Miami-Dade surtax for one item of tangible personal property; items5000Base is ignored if you do not need it
func FloridaCorporateTax(adjustedFederalIncome, fractionMillionths int64) int64 // income may be negative
func FloridaApportionment(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll int64) int64 // millionths
func FloridaReemployment(wages, ytdWages, ratePerHundredThousand int64) int64
func DeedTaxMiamiDade(consideration int64, singleFamilyOnly bool) int64 // state tax + county surtax
func FloridaNoteStampTax(debt int64) int64                        // unsecured note
func MiamiDadeLodgingTaxes(rent int64, place int) int64           // county taxes only (tourist, sports, convention), each rounded separately; place 0 elsewhere, 1 Miami Beach, 2 Bal Harbour or Surfside
func PropertyTaxUnincorporated(taxableValue int64) int64          // 2026 adopted millage, code 3000, every authority rounded separately, same taxable value for all
```

Deliver: the package, its tests (`go test ./bench/control/<team>`), and `NOTES.md` with: start and end time (`date`), which records were used, every ambiguity and the choice made, defects your own tests caught, and
anything you are unsure of.
