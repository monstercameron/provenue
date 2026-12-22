<!-- Written by `go run ./tools/reviewpack`. Copy this file before you fill it in. -->
# Questionnaire: 20 rules chosen at random

Please work out the amounts yourself before you open [ANSWERS.md](ANSWERS.md). Tax year 2026 unless the title says otherwise.

## 1. Sales tax: penalty for tax not disclosed on the return

Our description: the penalty on sales tax that was left off the return: 10% for each 30 days or part of 30 days, at most 50%. Interest is separate.

Law we rely on: s. 212.12(2)(b), Fla. Stat. (2026)

- 10 percent: "with an additional 10 percent of any such unpaid tax or fee for each additional 30 days, or fraction thereof, while the failure continues" (s. 212.12(2)(b), Fla. Stat. (2026))
- 50 percent: "not to exceed a total penalty of 50 percent, in the aggregate, of any unpaid tax or fee" (s. 212.12(2)(b), Fla. Stat. (2026))

The rule does not test these facts. Its result is the tax only if all of them are true:

- Tax was left off a return, or no return showed it, by the due date: "fails to disclose the tax or fee on the return within the time required" (s. 212.12(2)(b), Fla. Stat. (2026))
- The tax was not left off by fraud, and the state has not reduced the penalty: "a specific penalty of 100 percent of any unreported tax or fee." (s. 212.12(2)(d), Fla. Stat. (2026))

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Tax that was due and not paid on time | $1,250.00 | $87,654.32 | $2,400,000.00 |
| Number of 30-day periods late, counting a started period as a whole one | 1 | 12 | 60 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 2. Communications dealer's collection allowance

Our description: the part of the communications services tax a dealer keeps when it files and pays on time. The full allowance needs one of the address databases the statute approves.

Law we rely on: ss. 202.22(6)(b) and 202.28(1), Fla. Stat. (2026)

- 0.75 percent: "shall be allowed to deduct 0.75 percent of the amount of the tax due and accounted for and remitted to the department." (s. 202.28(1), Fla. Stat. (2026))
- 0.25 percent: "shall be 0.25 percent of that portion of the tax due and accounted for and remitted to the department" (s. 202.22(6)(b)1., Fla. Stat. (2026))

The rule does not test these facts. Its result is the tax only if all of them are true:

- I chose the full allowance only for a department database, a certified dealer or vendor database, or compliant enhanced ZIP code assignment.: "as set forth in paragraph (1)(a), paragraph (1)(b), or paragraph (1)(c)" (s. 202.22(1), (6), Fla. Stat.)
- I filed on time and paid the tax included here on time.: "if the required tax return or tax is delinquent at the time of payment" (s. 202.28(1), Fla. Stat.)
- I excluded the delinquent share and the department has not denied the allowance for an incomplete return.: "limited to the percentage of the total tax due which was delinquent" (s. 202.28, Fla. Stat.)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Tax due on the part of the return with this method | $1,250.00 | $87,654.32 | $2,400,000.00 |
| How customer addresses are assigned to local governments | By an approved database or method | By an approved database or method | By another method |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 3. Tax on a foundation manager who approved self-dealing

Our description: the tax on the managers who took part, for one act: 5% of the amount involved for each year or part of a year, at most $20,000, unless the participation was not willful and had reasonable cause; plus 50% of its highest value in the period, again at most $20,000, for refusing to undo the act. Managers who are liable for the same act owe this amount together, not each.

Law we rely on: IRC 4941(a)(2), (b)(2), (c), (e)(2)

- 5 percent: "a tax equal to 5 percent of the amount involved with respect to the act of self-dealing for each year (or part thereof) in the taxable period" (IRC 4941(a)(2))
- $20,000: "the maximum amount of the tax imposed by subsection (a)(2) shall not exceed $20,000, and the maximum amount of the tax imposed by subsection (b)(2) shall not exceed $20,000." (IRC 4941(c)(2))
- 50 percent: "a tax equal to 50 percent of the amount involved." (IRC 4941(b)(2))

The rule does not test these facts. Its result is the tax only if all of them are true:

- The act is self-dealing as the law defines it, and none of its exceptions applies: "For purposes of this section, the term “self-dealing” means any direct or indirect—" (IRC 4941(d)(1), (2))
- The manager took part knowing that it was self-dealing: "there is hereby imposed on the participation of any foundation manager in an act of self-dealing between a disqualified person and a private foundation, knowing that it is such an act, a tax equal to 5 percent" (IRC 4941(a)(2))

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Amount involved on the day of the act | $1,250.00 | $87,654.32 | $2,400,000.00 |
| Years or parts of years in the taxable period | 1 | 12 | 60 |
| Was the participation not willful and due to reasonable cause? | No | No | Yes |
| Was the act left uncorrected and did the manager refuse to agree to all or part of the correction? | No | No | Yes |
| Highest value of the amount involved at any time in the taxable period (only counts if left uncorrected) | $87,654.32 | $2,400,000.00 | $2,400,000.00 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 4. Bar: effective rate, tax not included

Our description: sales tax and surtax, at the published effective rate, on the receipts of a dealer that sells mixed drinks and does not tell the public that tax is included.

Law we rely on: Rule 12A-15.012(3)(a), F.A.C.

- .0659: "No Surtax .0659" (Rule 12A-15.012(3)(a)1., F.A.C.)
- .0678: "1/4% .0678" (Rule 12A-15.012(3)(a)1., F.A.C.)
- .0697: "1/2% .0697" (Rule 12A-15.012(3)(a)1., F.A.C.)
- .0724: "3/4% .0724" (Rule 12A-15.012(3)(a)1., F.A.C.)
- .0751: "1% .0751" (Rule 12A-15.012(3)(a)1., F.A.C.)
- .0773: "1 1/4% .0773" (Rule 12A-15.012(3)(a)1., F.A.C.)
- .0795: "1 1/2% .0795" (Rule 12A-15.012(3)(a)1., F.A.C.)
- .0817: "1 3/4% .0817" (Rule 12A-15.012(3)(a)1., F.A.C.)

The rule does not test these facts. Its result is the tax only if all of them are true:

- The dealer sells mixed drinks, with or without packaged alcohol: "sells mixed drinks or both mixed drinks and package goods" (Rule 12A-15.012(3), F.A.C.)
- Customers are not told that prices include the tax, and the tax is not shown separately on receipts: "does not put the public on notice that tax is included in the total charge" (Rule 12A-15.012(2)(a) and (3)(a), F.A.C.)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Total gross receipts from mixed drinks and package goods | $1,250.00 | $87,654.32 | $2,400,000.00 |
| County surtax rate (Miami-Dade: 1%) | No surtax | 1% | 2% |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 5. Does a household employer owe FUTA tax?

Our description: 1 if cash wages to all household workers together reached $1,000 in any calendar quarter of this year or last year. Then FUTA tax is due on the first $7,000 of each worker's wages this year.

Law we rely on: IRC 3306(a)(3); IRS Pub. 15 (2026), sec. 14

- $1,000: "cash wages of $1,000 or more to household employees in any calendar quarter in 2025 or 2026." (IRC 3306(a)(3); IRS Pub. 15 (2026), sec. 14)

The rule does not test these facts. Its result is the tax only if all of them are true:

- Exclude wages paid to a parent, spouse or child under 21.: "of his son, daughter, or spouse, and service performed by a child under the age of 21 in the employ of his father or mother;" (IRC 3306)
- Count only cash domestic wages in private homes, local college clubs or local fraternity or sorority chapters.: "(2) domestic service in a private home, local college club, or local chapter of a college fraternity or sorority unless performed for a person who" (IRC 3306)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Highest total of cash wages in one quarter of 2026 | $1,250.00 | $87,654.32 | $2,400,000.00 |
| Highest total of cash wages in one quarter of 2025 | $87,654.32 | $2,400,000.00 | $2,400,000.00 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 6. Utility tax on water service

Our description: the public service tax on water service at the rate the municipality, or the county for the unincorporated area, reported to the state. Cutler Bay, Indian Creek, Medley, North Bay Village, Surfside and West Miami have no usable entry and are left out.

Law we rely on: s. 166.231(1), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database (November 24, 2026)

- 0.1: "MIAMI-DADE (UNICORPORATED) | MIAMI-DADE | WATER | 0.1 | 25842" (Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026)
- 0.1: "AVENTURA | MIAMI-DADE | WATER | 0.1 | 35010" (Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026)
- 0: "BAL HARBOUR VILLAGE | MIAMI-DADE | WATER | 0" (Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026)
- 0: "BAY HARBOR ISLAND | MIAMI-DADE | WATER | 0" (Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026)
- 0.1: "BISCAYNE PARK | MIAMI-DADE | WATER | 0.1 | 40330" (Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026)
- 0.1: "CORAL GABLES | MIAMI-DADE | WATER | 0.1 | 25385" (Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026)
- 0.1: "DORAL | MIAMI-DADE | WATER | 0.1 | 37987" (Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026)
- 0.1: "EL PORTAL VILLAGE | MIAMI-DADE | WATER | 0.1 | 35340" (Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026)

The rule does not test these facts. Its result is the tax only if all of them are true:

- I confirmed that the November 24, 2026 state table rate was in force locally on the purchase date.: "Public Service Taxed | Tax Rate | Effective Date | Repeal Date" (Florida Department of Revenue, Municipal Public Service Tax Database)
- No government, exclusive church use or other public body exemption applies.: "this state, and all counties, school districts, and municipalities of the state" (s. 166.231(5), Fla. Stat.)
- I selected the taxing jurisdiction after checking any pre-March 31, 2000 written agreement covering a regional development outside city limits.: "if agreed to in writing by the developer of such property and the municipality prior to March 31, 2000" (s. 166.231(1)(c), Fla. Stat.)
- No consular exemption applies to this county water purchase.: "governmental agencies, houses of public worship and certain consulates" (Miami-Dade Implementing Order 4-110)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Taxable payments received by the seller, excluding separately stated fuel adjustment charges | $1,250.00 | $87,654.32 | $2,400,000.00 |
| Municipality where the service is used | Unincorporated Miami-Dade | Miami | Virginia Gardens |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 7. Indoor tanning tax inside a price

Our description: the tanning tax contained in a price when the salon did not state the tax separately: the law then presumes that the price includes it.

Law we rely on: IRC 5000B(a); 26 CFR 49.5000B-1(d)(1)(i), (g) Example 1

- 10 percent: "on any indoor tanning service a tax equal to 10 percent of the amount paid for such service" (IRC 5000B(a))

The rule does not test these facts. Its result is the tax only if all of them are true:

- The price excludes tanning included at no extra charge in a qualifying fitness club membership.: "(4) Exemption; qualified physical fitness facilities. No portion of a payment to a qualified physical fitness facility (within the meaning of paragraph (c)(5) of this" (26 CFR part 49)
- This is paid ultraviolet tanning, excluding medical phototherapy.: "The term indoor tanning service means a service employing any electronic product designed to incorporate one or more ultraviolet lamps" (26 CFR part 49)
- Include membership and suspension fees and the tanning share of bundles. Exclude separately priced goods.: "paid for indoor tanning services. Similarly, amounts paid to a provider that temporarily suspend a periodic membership program are amounts paid for indoor tanning services." (26 CFR part 49)
- Exclude free services and free rewards. Count undesignated gift cards when redeemed for tanning.: "(ii) Free services and reduced rates. The tax does not apply to indoor tanning services that are provided free of charge. Indoor tanning services are" (26 CFR part 49)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Total charged | $1,250.00 | $87,654.32 | $2,400,000.00 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 8. ACA payment for unaffordable or inadequate coverage

Our description: the payment for one month in which a large employer offered coverage but some full-time employees got a premium tax credit instead: one-twelfth of $5,010 (2026) or $5,670 (2027) for each of them, never more than the payment for offering no coverage at all.

Law we rely on: IRC 4980H(b); Rev. Proc. 2025-26; Rev. Proc. 2026-22

- $5,670: "the adjusted $3,000 amount under § 4980H(b)(1) is $5,670" (Rev. Proc. 2026-22, sec. 2; IRC 4980H(b)(1))
- $5,010: "the adjusted $3,000 amount under § 4980H(b)(1) is $5,010" (Rev. Proc. 2025-26, sec. 2; IRC 4980H(b)(1))
- $3,780: "For calendar year 2027, the adjusted $2,000 amount under § 4980H(c)(1) is $3,780" (Rev. Proc. 2026-22, sec. 2; IRC 4980H(c)(1))
- $3,340: "the adjusted $2,000 amount under § 4980H(c)(1) is $3,340" (Rev. Proc. 2025-26, sec. 2; IRC 4980H(c)(1))
- 30: "full-time employees during any month shall be reduced by 30 solely for purposes of calculating" (IRC 4980H(c)(2)(D)(i))

The rule does not test these facts. Its result is the tax only if all of them are true:

- The employer is large for this year: it had at least 50 full-time employees and equivalents on average last year: "employed an average of at least 50 full-time employees on business days during the preceding calendar year" (IRC 4980H(c)(2)(A))
- In this month, no more than 5% of the full-time employees, or no more than five of them, had no offer of coverage for themselves and their children: "(including an offer of coverage to all but five percent or less (or, if greater, five or less) of its full-time employees" (26 CFR 54.4980H-5(a))
- The employees counted with a tax credit leave out those who were offered coverage of minimum value that passes one of the affordability tests: "satisfied minimum value and met one or more of the affordability safe harbors" (26 CFR 54.4980H-5(a))
- The employer is not one of several companies under common control. Such companies share one reduction of 30 employees: "30 allocated ratably among all members" (26 CFR 54.4980H-4(e))
- The employee numbers leave out those in a protected waiting period, such as the first three months after being hired: "(other than employees in a limited non-assessment period for certain employees and as adjusted in accordance with paragraph (e) of this section)" (26 CFR 54.4980H-4(a))

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Full-time employees in the month | 1 | 12 | 60 |
| Full-time employees who received a premium tax credit that month | 1 | 12 | 60 |
| Calendar year of the month without coverage | 2026 | 2026 | 2027 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 9. One employee's FUTA wages for the year

Our description: the first $7,000 of one employee's pay for the year, on which federal unemployment tax is due. It does not matter how the pay is split over the year.

Law we rely on: IRC 3306(b)(1); Instructions for Form 940 (2026), line 7

- $7,000: "equal to $7,000 with respect to employment has been paid to an individual by an employer during any calendar year" (IRC 3306(b)(1))

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| One employee's pay for the year | $1,250.00 | $87,654.32 | $2,400,000.00 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 10. Penalty for a late tax return

Our description: the penalty for filing an income, payroll or excise tax return late: 5% of the unpaid tax for each month or part of a month, at most 25%, reduced by the late payment penalty for the same months. An income tax return more than 60 days late costs at least $535, or the whole tax if that is less. The late payment penalty is extra.

Law we rely on: IRC 6651(a)(1), (b)(1), (c)(1); Rev. Proc. 2025-32, sec. 4.52

- 5 percent: "5 percent of the amount of such tax if the failure is for not more than 1 month" (IRC 6651(a)(1))
- 25 percent: "not exceeding 25 percent in the aggregate; (2) to pay the amount shown as tax on any return" (IRC 6651(a)(1))
- 0.5 percent: "0.5 percent of the amount of such tax if the failure is for not more than 1 month" (IRC 6651(a)(2))
- $535: "will not be less than the lesser of $535 or 100 percent of the amount required to be shown as tax on such return." (IRC 6651(a), last sentence; Rev. Proc. 2025-32, sec. 4.52)

The rule does not test these facts. Its result is the tax only if all of them are true:

- The IRS has not accepted a reasonable cause for the failure: "unless it is shown that such failure is due to reasonable cause and not due to willful neglect" (IRC 6651(a))
- The return was not left unfiled in order to cheat; for fraud the penalty is three times as high: "If any failure to file any return is fraudulent" (IRC 6651(f))
- In the first five months late, the late payment penalty ran at its normal rate of 0.5% a month: "shall be reduced by the amount of the addition under paragraph (2) of subsection (a)" (IRC 6651(c)(1), (d), (h))

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Correct tax less credits and everything paid by the due date | $1,250.00 | $87,654.32 | $2,400,000.00 |
| The part of it that the return itself shows as due | $87,654.32 | $2,400,000.00 | $2,400,000.00 |
| Months or parts of months the return is late | 1 | 12 | 60 |
| Months or parts of months the tax shown stayed unpaid | 1 | 12 | 60 |
| Is it an income tax return more than 60 days late (counted from the extended due date)? | No | No | Yes |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 11. Medicare, employer share

Our description: the employer's own 1.45% Medicare tax on one paycheck. There is no wage limit.

Law we rely on: IRC 3111(b)

- 1.45 percent: "with respect to having individuals in his employ, equal to 1.45 percent of the wages" (IRC 3111(b))

The rule does not test these facts. Its result is the tax only if all of them are true:

- The work is covered employment. It is not covered, for example, when a child under 18 works for a parent, or when another exception of section 3121(b) or a foreign social security agreement applies: "(3) (A) service performed by a child under the age of 18 in the employ of his father or mother" (IRC 3121(b))
- The wages entered leave out pay that these taxes do not reach, such as health premiums under a cafeteria plan and cash tips of less than $20 a month: "(B) cash tips received by an employee in any calendar month in the course of his employment by an employer unless the amount of such cash tips is $20 or more" (IRC 3121(a)(5)(G), (a)(12) and the other exclusions of 3121(a))

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Medicare wages in this paycheck | $1,250.00 | $87,654.32 | $2,400,000.00 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 12. Inland waterways fuel tax

Our description: the federal tax on fuel used by commercial cargo vessels on the listed inland waterways: 29 cents a gallon, plus 0.1 cent if the tank fund tax was not already paid when the fuel left the terminal.

Law we rely on: IRC 4042(b)(1)-(3)

- 29 cents: "The Inland Waterways Trust Fund financing rate is 29 cents per gallon." (IRC 4042(b)(2)(A))
- 0.1 cent: "The Leaking Underground Storage Tank Trust Fund financing rate is 0.1 cent per gallon." (IRC 4042(b)(2)(B))

The rule does not test these facts. Its result is the tax only if all of them are true:

- No deep-draft, passenger, government, cargo carrier vessel, own catch or other section 4042 exemption applies.: "shall not apply with respect to any vessel designed primarily for use on the high seas which has a draft of more than 12 feet." (IRC 4042)
- Fuel propels a commercial vessel on a listed waterway, including empty positioning trips.: "on the use of liquid fuel in the propulsion system of commercial transportation vessels while traveling on certain inland and intracoastal waterways (see § 48.4042-1" (26 CFR part 48)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Gallons used on the listed waterways | 1 | 12 | 60 |
| Was the 0.1 cent tank fund tax already paid on this fuel? | Already paid | Already paid | Not yet paid (such as residual fuel oil) |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 13. Tax on a health plan that shifts costs to Medicare

Our description: 25% of an employer's yearly spending on all its group health plans if one of them ignores the rules on who pays first, the plan or Medicare.

Law we rely on: IRC 5000(a)

- 25 percent: "a tax equal to 25 percent of the employer’s or employee organization’s expenses" (IRC 5000(a))

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Expenses for all group health plans in the calendar year | $1,250.00 | $87,654.32 | $2,400,000.00 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 14. Lake Belt mitigation fee

Our description: the fee on limerock and sand mined in the Miami-Dade County Lake Belt area and sold, 5 cents a ton.

Law we rely on: s. 373.41492(2), Fla. Stat. (2026); Form DR-146

- 5 cents: "and 5 cents per ton beginning on January 1, 2018, and thereafter." (s. 373.41492(2), Fla. Stat. (2026))

The rule does not test these facts. Its result is the tax only if all of them are true:

- My business extracts this limerock or sand within the statutory Miami-Dade Lake Belt boundaries.: "east one-half of sections 24 and 25 and all of sections 35 and 36, Township 53 South, Range 39 East" (s. 373.41492, Fla. Stat.)
- I excluded material used within the mine where it was extracted.: "used within the mine from which the limerock or sand is extracted" (s. 373.41492, Fla. Stat.)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Tons of limerock and sand sold raw, processed or manufactured, in hundredths | 100.00 | 2345.67 | 90000.00 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 15. Tax on foreign insurance premiums

Our description: the tax on one premium paid to a foreign insurer or reinsurer for a U.S. risk: 4 cents for casualty insurance, or 1 cent for life, health, annuities and reinsurance, on each dollar or part of a dollar.

Law we rely on: IRC 4371; 26 CFR 46.4371-3(a)

- 4 cents: "4 cents on each dollar, or fractional part thereof, of the premium paid on the policy of casualty insurance or the indemnity bond" (IRC 4371(1))
- 1 cent: "1 cent on each dollar, or fractional part thereof, of the premium paid on the policy of life, sickness, or accident insurance, or annuity contract" (IRC 4371(2))
- 1 cent: "1 cent on each dollar, or fractional part thereof, of the premium paid on the policy of reinsurance" (IRC 4371(3))

The rule does not test these facts. Its result is the tax only if all of them are true:

- A foreign insurer covers a qualifying U.S. risk or insured person without treaty relief.: "a nonresident alien individual, or a foreign partnership, or a foreign corporation." (IRC 4372)
- Exclude exempt effectively connected income, qualifying government payment bonds and foreign-to-foreign reinsurance.: "unless such amount is exempt from the application of section 882(a) pursuant to a treaty obligation of the United States." (IRC 4373)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Premium including assessments and additional contract charges | $1,250.00 | $87,654.32 | $2,400,000.00 |
| Kind of policy | Casualty insurance or indemnity bond | Life or sickness or accident insurance or annuity | Reinsurance |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 16. Florida cigarette tax and surcharge

Our description: the Florida tax and surcharge on cigarettes, paid with stamps. For an ordinary pack of 20 it is 33.9 cents plus $1. A pack of 11 to 19 is taxed as 20, a smaller one as 10. The federal tax is separate.

Law we rely on: ss. 210.011 and 210.02, Fla. Stat. (2026)

- 10 cigarettes: "Packages containing 10 cigarettes or less require a 16.95-cent tax." (s. 210.02(3)(a), Fla. Stat. (2026))
- 20 cigarettes: "Packages containing more than 10 but not more than 20 cigarettes require a 33.9-cent tax." (s. 210.02(3)(b), Fla. Stat. (2026))
- 16.95 mills: "Upon all cigarettes weighing not more than 3 pounds per thousand, 16.95 mills on each cigarette." (s. 210.02(1)(a), Fla. Stat. (2026))
- 33.9 mills: "Upon all cigarettes weighing more than 3 pounds per thousand and not more than 6 inches long, 33.9 mills on each cigarette." (s. 210.02(1)(b), Fla. Stat. (2026))
- 67.8 mills: "Upon all cigarettes weighing more than 3 pounds per thousand and more than 6 inches long, 67.8 mills on each cigarette." (s. 210.02(1)(c), Fla. Stat. (2026))
- 1.41 cents: "the same shall be taxed at the rate of 1.41 cents on each such cigarette." (s. 210.02(2), Fla. Stat. (2026))
- 5 cents: "Upon all cigarettes weighing not more than 3 pounds per thousand, 5 cents on each cigarette." (s. 210.011(1)(a), Fla. Stat. (2026))
- 10 cents: "Upon all cigarettes weighing more than 3 pounds per thousand and not more than 6 inches long, 10 cents on each cigarette." (s. 210.011(1)(b), Fla. Stat. (2026))

The rule does not test these facts. Its result is the tax only if all of them are true:

- This is a taxable Florida cigarette transaction.: "sale, receipt, purchase, possession, consumption, handling, distribution, and use of cigarettes in this state" (s. 210.02, Fla. Stat.)
- I excluded authorized manufacturer sample packages taxed by the unit.: "The surcharge and tax on cigarettes in sample packages shall be based on a unit" (s. 210.04(9), Fla. Stat.)
- I excluded exempt military distributions, qualifying charity distributions to veterans’ hospital patients and other exempt cigarettes.: "to bona fide patients in regularly established government veterans’ hospitals in Florida" (s. 210.04, Fla. Stat.)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Number of packs of this size | 1 | 12 | 60 |
| Cigarettes in each pack | 1 | 12 | 60 |
| Weight and length | Up to 3 pounds per thousand (ordinary cigarettes) | Over 3 pounds per thousand and up to 6 inches long | Classed by the division as not of standard dimensions |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 17. Storage tank registration fees

Our description: state registration fees for petroleum and chemical storage tanks.

Law we rely on: s. 376.303(1)(b)2., Fla. Stat. (2026)

- $50: "For new facilities, an initial registration fee of $50 per tank is due and payable within 30 days after receipt of notification by the department." (s. 376.303(1)(b)2.a., Fla. Stat. (2026))
- $25: "a tank replacement fee of $25 per tank is due and payable within 30 days after receipt of notification by the department." (s. 376.303(1)(b)2.b., Fla. Stat. (2026))
- $25: "An annual renewal fee of $25 per tank is due and payable by July 1 of each year" (s. 376.303(1)(b)2.c., Fla. Stat. (2026))
- $20: "the registrant must pay an additional fee of $20 for each tank with respect to which any payment is delinquent." (s. 376.303(1)(b)2.d., Fla. Stat. (2026))

The rule does not test these facts. Its result is the tax only if all of them are true:

- This is not a bulk product facility.: "not to exceed $1,000 per tank" (s. 376.303, Fla. Stat.)
- I counted regulated tanks only, using 30 days from department notice for initial and replacement fees and July 1 for renewals.: "for all storage systems regulated under this act" (s. 376.303, Fla. Stat.)
- I excluded from renewals nonresidential stationary tanks up to 110 gallons and agricultural tanks up to 550 gallons.: "stationary tanks of 110 gallons or less at nonresidential locations and agricultural tanks of 550 gallons or less" (s. 376.303, Fla. Stat.)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Tanks registered at a new facility | 1 | 12 | 60 |
| Tanks replaced | 1 | 12 | 60 |
| Tanks renewed on July 1 | 1 | 12 | 60 |
| Tanks with a payment more than 30 days late | 1 | 12 | 60 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 18. National Firearms Act occupational tax

Our description: the yearly tax (July to June) on dealing in, making or importing National Firearms Act firearms, per place of business. A part of a year costs as much as a full year.

Law we rely on: IRC 5801; 27 CFR 479.31, 479.32, 479.32a

- $1,000: "Importers and manufacturers: $1,000 a year or fraction thereof." (IRC 5801(a)(1))
- $500: "Paragraph (1) of subsection (a) shall be applied by substituting “$500” for “$1,000”" (IRC 5801(b)(1))
- $500: "Dealers: $500 a year or fraction thereof." (IRC 5801(a)(2))

The rule does not test these facts. Its result is the tax only if all of them are true:

- The taxpayer is in business and tests reduced rate eligibility using annualized group receipts from all sources.: "All gross receipts of the taxpayer shall be included" (27 CFR part 479)
- Exclude government-only and storage-only operations where exempt. Count contiguous premises once and apply new business and multiple activity rules.: "proprietors of existing businesses that have not yet ended a taxable year" (27 CFR part 479)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Places of business | 1 | 12 | 60 |
| Kind of business | Importer or manufacturer | Importer or manufacturer with gross receipts under $500000 last year | Dealer |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 19. Collection processing fee on old unpaid tax

Our description: the fee added when a tax bill is still unpaid 90 days after the first notice: 10% of the tax, penalty and interest still owed, at least $10.

Law we rely on: s. 213.24(3), Fla. Stat. (2026)

- $10: "or $10 for each collection event, whichever is greater." (s. 213.24(3)(c), Fla. Stat. (2026))
- 10 percent: "The fee is equal to 10 percent of the total amount of tax, penalty, and interest which remains unpaid after 90 days" (s. 213.24(3)(c), Fla. Stat. (2026))

The rule does not test these facts. Its result is the tax only if all of them are true:

- The debt comes from a return not filed on time, or from reported or audited tax not paid on time, for a tax the Department of Revenue administers: "Timely file a complete return" (s. 213.24(3)(a), Fla. Stat. (2026))
- The full amount was not paid within 90 days after the first notice: "within 90 days following initial notification of the collection event" (s. 213.24(3)(b), Fla. Stat. (2026))
- The department has not waived or reduced the fee because of extraordinary circumstances: "may waive or reduce the fee" (s. 213.24(3)(b), Fla. Stat. (2026))

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Tax, penalty and interest of one unpaid return, payment or audit result, as still unpaid after 90 days; each one has its own fee | $1,250.00 | $87,654.32 | $2,400,000.00 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 

## 20. Slot machine revenue tax

Our description: the monthly tax a licensed pari-mutuel facility in Miami-Dade or Broward pays on slot machine revenue: 34% from July 1, 2026 and 35% before.

Law we rely on: s. 551.106(2)(a), Fla. Stat. (2026); ch. 2026-239, s. 36, Laws of Fla.

- 34 percent: "The tax rate on slot machine revenues at each facility shall be 34 percent." (s. 551.106(2)(a), Fla. Stat. (2026))
- 35 percent: "The tax rate on slot machine revenues at each facility shall be 34 35 percent." (s. 551.106(2)(a), Fla. Stat. (2025); ch. 2026-239, s. 36, Laws of Fla. (35 struck out))

The rule does not test these facts. Its result is the tax only if all of them are true:

- I am a licensed Florida pari-mutuel slot machine operator.: "a pari-mutuel permitholder who holds a license issued by the commission pursuant to this chapter" (s. 551.102, Fla. Stat.)

| Input | Case a | Case b | Case c |
|---|---:|---:|---:|
| Cash and property received excluding nonredeemable credits, less cash, cash equivalents, credits and prizes paid to winners | $1,250.00 | $87,654.32 | $2,400,000.00 |
| When the revenue was earned | From July 1 2026 | From July 1 2026 | Before July 1 2026 |
| **Your result** | | | |

1. Is the description right for an ordinary business? 
2. What would you have to ask the client that this rule does not ask? 
3. Is a rate, threshold, order of steps or rounding wrong? 
4. How sure are you (certain, fairly, not my field)? 
