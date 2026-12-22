plan|Paycheck|
input|wages|0|10000000000
input|periods|1|366
input|status|0|2
input|box|0|1
input|otherIncome|0|10000000000
input|deductions|0|10000000000
input|credits|0|10000000000
input|extra|0|10000000000
input|ytdWages|0|1000000000000
input|rate|100|6400
input|deferral|0|2450000
step|incomeTaxWages||(- wages deferral)|0:10000000000|||Shown=hidden|Period=paycheck
step|incomeTax||(call FederalIncomeTaxWithheld incomeTaxWages periods status box otherIncome deductions credits extra)||incomeTaxWages||Shown=tax|Label=Federal income tax|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Period=paycheck|Rule=FederalIncomeTaxWithheld|Settles=paycheck|PeriodLaw=IRC 3402(a)(1)
step|socialSecurity||(call SocialSecurityEmployee wages ytdWages)||wages||Shown=tax|Label=Social Security|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Period=paycheck|Rule=SocialSecurityEmployee|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|medicare||(call MedicareEmployee wages)||wages||Shown=tax|Label=Medicare|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Period=paycheck|Rule=MedicareEmployee|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|additionalMedicare||(call AdditionalMedicareWithheld wages ytdWages)||wages||Shown=tax|Label=Additional Medicare Tax|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Period=paycheck|Rule=AdditionalMedicareWithheld|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|employerSocialSecurity||(call SocialSecurityEmployer wages ytdWages)||wages||Shown=tax|Label=Social Security, employer share|Government=federal|PaidBy=business|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=An estimate: this tax is settled on the quarterly return, for all employees together.|Period=paycheck|Rule=SocialSecurityEmployer|Settles=quarter|PeriodLaw=Instructions for Form 941 (2026), Who Must File Form 941|Estimate=true
step|employerMedicare||(call MedicareEmployer wages)||wages||Shown=tax|Label=Medicare, employer share|Government=federal|PaidBy=business|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=An estimate: this tax is settled on the quarterly return, for all employees together.|Period=paycheck|Rule=MedicareEmployer|Settles=quarter|PeriodLaw=Instructions for Form 941 (2026), Who Must File Form 941|Estimate=true
step|futa||(call FutaTax wages ytdWages 0)||wages||Shown=tax|Label=Federal unemployment tax (FUTA)|Government=federal|PaidBy=business|Form=Form 940|Due=January 31; deposit quarterly once more than $500 is owed|Note=An estimate: this tax is settled once a year, for all employees together. Assumes Florida reemployment tax is paid on time, which gives the full credit.|Period=paycheck|Rule=FutaTax|Settles=year|PeriodLaw=IRC 3301|Estimate=true
step|reemployment||(call FloridaReemploymentTax wages ytdWages rate)||wages||Shown=tax|Label=Florida reemployment tax|Government=florida|PaidBy=business|Form=Form RT-6|Due=The last day of the month after each quarter|Note=An estimate: this tax is settled on the quarterly return, for all employees together.|Period=paycheck|Rule=FloridaReemploymentTax|Settles=quarter|PeriodLaw=s. 443.131(1), Fla. Stat. (2026)|Estimate=true
step|withheld||(+ (+ (+ incomeTax socialSecurity) medicare) additionalMedicare)|||Withheld|Shown=hidden|Period=paycheck
step|net||(max 0 (- (- wages deferral) withheld))|||Net|Shown=hidden|Period=paycheck
step|employerTax||(+ (+ (+ employerSocialSecurity employerMedicare) futa) reemployment)|||EmployerTax|Shown=hidden|Period=paycheck|Estimate=true
step|employerCost||(+ wages employerTax)|||EmployerCost|Shown=hidden|Period=paycheck|Estimate=true
plan|Sale|MoreItems
input|kind|0|4
input|price|0|1000000000000
input|place|0|4
input|exempt|0|1
input|inHotel|0|1
input|servesAlcohol|0|1
input|opened|0|3
input|revenueLastYear|0|1000000000000
input|first45Days|0|1000000000000
input|veterans|0|1
row|quantity|1|100000
row|itemPrice|0|1000000000000
sum|moreItemsPrice|quantity|itemPrice|1000000000000|1000000000000
sum|moreItemsSurtaxed|quantity|(call SurtaxedPartOfItem itemPrice)|1000000000000|1000000000000
sum|moreItemsCount|quantity|1|1000000000000|10000000
step|zone|exempt == 0 && kind >= 2 && kind <= 3|place|0:3|||Shown=hidden|Period=sale
step|mainPrice|kind <= 3|price||||Shown=hidden|Period=sale
step|mainItemSurtaxed|kind == 0|(call SurtaxedPartOfItem price)||||Shown=hidden|Period=sale|Rule=SurtaxedPartOfItem|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|mainOtherSurtaxed|kind >= 1 && kind <= 3|price||||Shown=hidden|Period=sale
step|invoicePrice||(+ mainPrice moreItemsPrice)|0:1000000000000|||Shown=hidden|Period=sale
step|invoiceSurtaxed||(+ (+ mainItemSurtaxed mainOtherSurtaxed) moreItemsSurtaxed)|0:1000000000000|||Shown=hidden|Period=sale
step|general|kind <= 3|1||||Shown=hidden|Period=sale
step|withSalesTax||(+ general moreItemsCount)||||Shown=hidden|Period=sale
step|salesStateTax|exempt == 0 && withSalesTax >= 1|(call FloridaSalesTaxStatePart invoicePrice)||invoicePrice||Shown=tax|Label=Florida sales tax|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Period=sale|Rule=FloridaSalesTaxStatePart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|salesCountyTax|exempt == 0 && withSalesTax >= 1|(call MiamiDadeSalesTaxInvoiceCountyPart invoicePrice invoiceSurtaxed)||invoicePrice||Shown=tax|Label=Miami-Dade sales surtax|Government=miami-dade|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Collected by the state on the same return.|Period=sale|Rule=MiamiDadeSalesTaxInvoiceCountyPart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|boatTax|exempt == 0 && kind == 4|(call MiamiDadeBoatTax price)||price||Shown=tax|Label=Florida and Miami-Dade tax on a boat|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=The tax on one boat, with the county surtax, stops at $18,000.|Period=sale|Rule=MiamiDadeBoatTax|Settles=sale|PeriodLaw=s. 212.05(5), Fla. Stat. (2026)
step|roomTourist|exempt == 0 && kind == 2 && zone == 0|(call TouristDevelopmentTax price zone)||price||Shown=tax|Label=Tourist development tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=sale|Rule=TouristDevelopmentTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomSports|exempt == 0 && kind == 2 && zone == 0|(call ProfessionalSportsTax price zone)||price||Shown=tax|Label=Professional sports facility tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=sale|Rule=ProfessionalSportsTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomConvention|exempt == 0 && kind == 2 && zone <= 1|(call ConventionDevelopmentTax price zone)||price||Shown=tax|Label=Convention development tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=sale|Rule=ConventionDevelopmentTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomMiamiBeach|exempt == 0 && kind == 2 && zone == 1|(call MiamiBeachResortTaxRooms price)||price||Shown=tax|Label=Miami Beach resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=sale|Rule=MiamiBeachResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomBalHarbour|exempt == 0 && kind == 2 && zone == 2|(call BalHarbourResortTaxRooms price)||price||Shown=tax|Label=Bal Harbour resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=sale|Rule=BalHarbourResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomSurfside|exempt == 0 && kind == 2 && zone == 3|(call SurfsideResortTaxRooms price)||price||Shown=tax|Label=Surfside resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 30th of the month after the sale|Period=sale|Rule=SurfsideResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|foodHotel|exempt == 0 && kind == 3 && zone == 0 && inHotel == 1|(call HotelFoodBeverageTax price zone)||price||Shown=tax|Label=Hotel food and drink tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=sale|Rule=HotelFoodBeverageTax|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|foodOpened|exempt == 0 && kind == 3 && zone == 0 && inHotel == 0 && servesAlcohol == 1|opened|0:2|||Shown=hidden|Period=sale
step|foodHomeless|exempt == 0 && kind == 3 && zone == 0 && inHotel == 0 && servesAlcohol == 1|(call HomelessTaxOnSale price foodOpened revenueLastYear first45Days veterans zone)||price||Shown=taxIfDue|Label=Homeless and domestic violence tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Note=Due because the place serves alcohol and is in its first 45 days, or has more than $400,000 in revenue a year: last year's, or for a new place the projection from its first 45 days.|Period=sale|Rule=HomelessTaxOnSale|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|foodMiamiBeach|exempt == 0 && kind == 3 && zone == 1|(call MiamiBeachResortTaxFood price)||price||Shown=tax|Label=Miami Beach resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=sale|Rule=MiamiBeachResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|foodBalHarbour|exempt == 0 && kind == 3 && zone == 2|(call BalHarbourResortTaxFood price)||price||Shown=tax|Label=Bal Harbour resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=sale|Rule=BalHarbourResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|foodSurfside|exempt == 0 && kind == 3 && zone == 3|(call SurfsideResortTaxFood price)||price||Shown=tax|Label=Surfside resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 30th of the month after the sale|Period=sale|Rule=SurfsideResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|tax||(+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ salesStateTax salesCountyTax) boatTax) roomTourist) roomSports) roomConvention) roomMiamiBeach) roomBalHarbour) roomSurfside) foodHotel) foodHomeless) foodMiamiBeach) foodBalHarbour) foodSurfside)|||Tax|Shown=hidden|Period=sale
step|beforeTax||(+ price moreItemsPrice)|||BeforeTax|Shown=hidden|Period=sale
step|total||(+ beforeTax tax)|0:1000000000000||Total|Shown=hidden|Period=sale
step|cash||(call FloridaCashTotal total)|||CashTotal|Shown=hidden|Period=sale|Rule=FloridaCashTotal|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
plan|Closing|
input|price|0|1000000000000
input|mortgage|0|1000000000000
input|singleFamily|0|1
input|foreignSeller|0|1
input|buyerWillLiveThere|0|1
input|unsecuredNote|0|1000000000000
step|deedTax||(call MiamiDadeDeedStateTax price)||price||Shown=tax|Label=State stamp tax on the deed|Government=florida|PaidBy=business|Form=Form DR-219|Due=When the document is recorded|Period=document|Rule=MiamiDadeDeedStateTax|Settles=document|PeriodLaw=s. 201.02(1)(a), Fla. Stat. (2026)
step|deedSurtax|singleFamily == 0|(call MiamiDadeDeedSurtax price)||price||Shown=tax|Label=County surtax on the deed|Government=miami-dade|PaidBy=business|Form=Form DR-219|Due=When the document is recorded|Period=document|Rule=MiamiDadeDeedSurtax|Settles=document|PeriodLaw=s. 201.02(1)(a), Fla. Stat. (2026)
step|mortgageTax|mortgage != 0|(call FloridaMortgageStampTax mortgage)||mortgage||Shown=tax|Label=Stamp tax on the mortgage|Government=florida|PaidBy=business|Form=None; the county clerk collects it|Due=When the document is recorded|Period=document|Rule=FloridaMortgageStampTax|Settles=document|PeriodLaw=s. 201.08(1)(b), Fla. Stat. (2026)
step|intangibleTax|mortgage != 0|(call FloridaIntangibleTax mortgage)||mortgage||Shown=tax|Label=Intangible tax on the mortgage|Government=florida|PaidBy=business|Form=None; the county clerk collects it|Due=When the document is recorded|Period=document|Rule=FloridaIntangibleTax|Settles=document|PeriodLaw=s. 199.133(1), Fla. Stat. (2026)
step|noteTax|unsecuredNote != 0|(call FloridaNoteStampTax unsecuredNote)||unsecuredNote||Shown=tax|Label=Stamp tax on the separate note|Government=florida|PaidBy=business|Form=Form DR-228|Due=The 20th of the month after the note is signed|Note=At most $2,450 for one note. A note that the mortgage secures is taxed with the mortgage, not here.|Period=document|Rule=FloridaNoteStampTax|Settles=document|PeriodLaw=s. 201.08(1)(a), Fla. Stat. (2026)
step|sellerTax|foreignSeller == 1|(call ForeignSellerWithholding price buyerWillLiveThere)||price||Shown=tax|Label=Withheld from the foreign seller|Government=federal|PaidBy=seller|Form=Forms 8288 and 8288-A|Due=The 20th day after the transfer|Note=The buyer keeps this part of the price and pays it to the IRS. It is an advance on the seller's own tax.|Period=document|Rule=ForeignSellerWithholding|Settles=document|PeriodLaw=IRC 1445(a)
step|total||(+ (+ (+ (+ deedTax deedSurtax) mortgageTax) intangibleTax) noteTax)|||Total|Shown=hidden|Period=document
step|withheld||sellerTax|||Withheld|Shown=hidden|Period=document
plan|PropertyBill|
input|value|0|1000000000000
input|area|0|38
step|row||area|0:37|||Shown=hidden|Period=bill
step|billSchools||(call PropertyTaxSchools2026 value)||value||Shown=tax|Label=Property tax on the property: schools|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxSchools2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|billCounty||(call PropertyTaxCounty2026 value row)||value||Shown=tax|Label=Property tax on the property: county|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxCounty2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|billCity||(call PropertyTaxCity2026 value row)||value||Shown=tax|Label=Property tax on the property: city or unincorporated area|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxCity2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|billRegional||(call PropertyTaxRegional2026 value)||value||Shown=tax|Label=Property tax on the property: regional districts|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxRegional2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|total||(+ (+ (+ billSchools billCounty) billCity) billRegional)|||Total|Shown=hidden|Period=bill
plan|PayrollYear|Groups
input|rate|0|6400
row|employees|0|100000
row|annualWages|0|10000000000
row|periods|1|366
row|status|0|2
row|box|0|1
row|otherIncome|0|10000000000
row|deductions|0|10000000000
row|credits|0|10000000000
row|extra|0|10000000000
row|deferral|0|2450000
row|predecessorWages|0|10000000000
sum|people|employees|1|1000000000000|5000000
sum|totalWages|employees|annualWages|1000000000000|1000000000000000
sum|incomeTaxTotal|employees|(call YearIncomeTaxWithheld (max 0 (- annualWages deferral)) periods status box otherIncome deductions credits extra)|1000000000000|1000000000000000
sum|socialSecurityTotal|employees|(call YearSocialSecurityWithheld annualWages periods predecessorWages)|1000000000000|1000000000000000
sum|medicareTotal|employees|(call YearMedicareWithheld annualWages periods)|1000000000000|1000000000000000
sum|additionalMedicareTotal|employees|(call YearAdditionalMedicareWithheld annualWages periods predecessorWages)|1000000000000|1000000000000000
sum|ssWages1|employees|(call QuarterSocialSecurityWages annualWages periods 0 predecessorWages)|1000000000000|1000000000000000
sum|ssWages2|employees|(call QuarterSocialSecurityWages annualWages periods 1 predecessorWages)|1000000000000|1000000000000000
sum|ssWages3|employees|(call QuarterSocialSecurityWages annualWages periods 2 predecessorWages)|1000000000000|1000000000000000
sum|ssWages4|employees|(call QuarterSocialSecurityWages annualWages periods 3 predecessorWages)|1000000000000|1000000000000000
sum|wagesQuarter1|employees|(call QuarterWages annualWages periods 0)|1000000000000|1000000000000000
sum|wagesQuarter2|employees|(call QuarterWages annualWages periods 1)|1000000000000|1000000000000000
sum|wagesQuarter3|employees|(call QuarterWages annualWages periods 2)|1000000000000|1000000000000000
sum|wagesQuarter4|employees|(call QuarterWages annualWages periods 3)|1000000000000|1000000000000000
sum|futaWages|employees|(call YearFutaWages annualWages predecessorWages)|1000000000000|1000000000000000
sum|rtWages1|employees|(call QuarterReemploymentWages annualWages periods 0 predecessorWages)|1000000000000|1000000000000000
sum|rtWages2|employees|(call QuarterReemploymentWages annualWages periods 1 predecessorWages)|1000000000000|1000000000000000
sum|rtWages3|employees|(call QuarterReemploymentWages annualWages periods 2 predecessorWages)|1000000000000|1000000000000000
sum|rtWages4|employees|(call QuarterReemploymentWages annualWages periods 3 predecessorWages)|1000000000000|1000000000000000
sum|deferredTotal|employees|deferral|1000000000000|1000000000000000
sum|deferredTooMuch|employees|(max 0 (- deferral annualWages))|0|0
step|rateUsed|people >= 1|rate|100:6400|||Shown=hidden|Period=year
step|yearIncomeTax|people >= 1|incomeTaxTotal||totalWages||Shown=tax|Label=Federal income tax|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=The amounts withheld from every paycheck of the year, added up.|Period=year|Rule=YearIncomeTaxWithheld|Settles=paycheck|PeriodLaw=IRC 3402(a)(1)
step|yearSocialSecurity|people >= 1|socialSecurityTotal||totalWages||Shown=tax|Label=Social Security|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=The amounts withheld from every paycheck of the year, added up.|Period=year|Rule=YearSocialSecurityWithheld|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|yearMedicare|people >= 1|medicareTotal||totalWages||Shown=tax|Label=Medicare|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=The amounts withheld from every paycheck of the year, added up.|Period=year|Rule=YearMedicareWithheld|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|yearAdditionalMedicare|people >= 1|additionalMedicareTotal||totalWages||Shown=tax|Label=Additional Medicare Tax|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=The amounts withheld from every paycheck of the year, added up.|Period=year|Rule=YearAdditionalMedicareWithheld|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|yearEmployerSocialSecurity|people >= 1|(call SocialSecurityEmployerYear ssWages1 ssWages2 ssWages3 ssWages4)||totalWages||Shown=tax|Label=Social Security, employer share|Government=federal|PaidBy=business|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=Four quarterly returns, each computed once on the wages of all employees.|Period=year|Rule=SocialSecurityEmployerYear|Settles=quarter|PeriodLaw=Instructions for Form 941 (2026), Who Must File Form 941
step|yearEmployerMedicare|people >= 1|(call MedicareEmployerYear wagesQuarter1 wagesQuarter2 wagesQuarter3 wagesQuarter4)||totalWages||Shown=tax|Label=Medicare, employer share|Government=federal|PaidBy=business|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=Four quarterly returns, each computed once on the wages of all employees.|Period=year|Rule=MedicareEmployerYear|Settles=quarter|PeriodLaw=Instructions for Form 941 (2026), Who Must File Form 941
step|yearFuta|people >= 1|(call FutaTaxYear futaWages 0)||totalWages||Shown=tax|Label=Federal unemployment tax (FUTA)|Government=federal|PaidBy=business|Form=Form 940|Due=January 31; deposit quarterly once more than $500 is owed|Note=Computed once on the wages of all employees for the year, as on Form 940. Assumes Florida reemployment tax is paid on time, which gives the full credit.|Period=year|Rule=FutaTaxYear|Settles=year|PeriodLaw=IRC 3301
step|yearReemployment|people >= 1|(call FloridaReemploymentTaxYear rtWages1 rtWages2 rtWages3 rtWages4 rateUsed)||totalWages||Shown=tax|Label=Florida reemployment tax|Government=florida|PaidBy=business|Form=Form RT-6|Due=The last day of the month after each quarter|Note=Four quarterly returns, each computed once on the wages of all employees.|Period=year|Rule=FloridaReemploymentTaxYear|Settles=quarter|PeriodLaw=s. 443.131(1), Fla. Stat. (2026)
step|wages||totalWages|||Wages|Shown=hidden|Period=year
step|withheld||(+ (+ (+ yearIncomeTax yearSocialSecurity) yearMedicare) yearAdditionalMedicare)|||Withheld|Shown=hidden|Period=year
step|deferred||deferredTotal|||Deferred|Shown=hidden|Period=year
step|net||(max 0 (- (- totalWages deferredTotal) withheld))|||Net|Shown=hidden|Period=year
step|employerTax||(+ (+ (+ yearEmployerSocialSecurity yearEmployerMedicare) yearFuta) yearReemployment)|||EmployerTax|Shown=hidden|Period=year
plan|BusinessYear|Groups
input|entity|0|2
input|revenue|0|1000000000000
input|expenses|0|1000000000000
input|rate|0|6400
input|offersCoverage|0|1
input|taxableGoods|0|1000000000000
input|roomSales|0|1000000000000
input|foodSales|0|1000000000000
input|place|0|4
input|inHotel|0|1
input|servesAlcohol|0|1
input|opened|0|2
input|revenueLastYear|0|1000000000000
input|first45Days|0|1000000000000
input|first45DaysFood|0|1000000000000
input|veterans|0|1
input|area|0|38
input|realProperty|0|1000000000000
input|equipment|0|1000000000000
input|ownerStatus|0|3
input|ownerOtherIncome|-1000000000000|1000000000000
input|ownerWages|0|1000000000000
input|serviceBusiness|0|1
input|multiState|0|1
input|salesFl|0|1000000000000
input|salesAll|0|1000000000000
input|propertyFl|0|1000000000000
input|propertyAll|0|1000000000000
input|payrollFl|0|1000000000000
input|payrollAll|0|1000000000000
input|minimumTaxGroup|0|2
row|employees|0|100000
row|annualWages|0|10000000000
row|periods|1|366
row|status|0|2
row|box|0|1
row|otherIncome|0|10000000000
row|deductions|0|10000000000
row|credits|0|10000000000
row|extra|0|10000000000
row|deferral|0|2450000
row|predecessorWages|0|10000000000
sum|people|employees|1|1000000000000|5000000
sum|totalWages|employees|annualWages|1000000000000|1000000000000000
sum|incomeTaxTotal|employees|(call YearIncomeTaxWithheld (max 0 (- annualWages deferral)) periods status box otherIncome deductions credits extra)|1000000000000|1000000000000000
sum|socialSecurityTotal|employees|(call YearSocialSecurityWithheld annualWages periods predecessorWages)|1000000000000|1000000000000000
sum|medicareTotal|employees|(call YearMedicareWithheld annualWages periods)|1000000000000|1000000000000000
sum|additionalMedicareTotal|employees|(call YearAdditionalMedicareWithheld annualWages periods predecessorWages)|1000000000000|1000000000000000
sum|ssWages1|employees|(call QuarterSocialSecurityWages annualWages periods 0 predecessorWages)|1000000000000|1000000000000000
sum|ssWages2|employees|(call QuarterSocialSecurityWages annualWages periods 1 predecessorWages)|1000000000000|1000000000000000
sum|ssWages3|employees|(call QuarterSocialSecurityWages annualWages periods 2 predecessorWages)|1000000000000|1000000000000000
sum|ssWages4|employees|(call QuarterSocialSecurityWages annualWages periods 3 predecessorWages)|1000000000000|1000000000000000
sum|wagesQuarter1|employees|(call QuarterWages annualWages periods 0)|1000000000000|1000000000000000
sum|wagesQuarter2|employees|(call QuarterWages annualWages periods 1)|1000000000000|1000000000000000
sum|wagesQuarter3|employees|(call QuarterWages annualWages periods 2)|1000000000000|1000000000000000
sum|wagesQuarter4|employees|(call QuarterWages annualWages periods 3)|1000000000000|1000000000000000
sum|futaWages|employees|(call YearFutaWages annualWages predecessorWages)|1000000000000|1000000000000000
sum|rtWages1|employees|(call QuarterReemploymentWages annualWages periods 0 predecessorWages)|1000000000000|1000000000000000
sum|rtWages2|employees|(call QuarterReemploymentWages annualWages periods 1 predecessorWages)|1000000000000|1000000000000000
sum|rtWages3|employees|(call QuarterReemploymentWages annualWages periods 2 predecessorWages)|1000000000000|1000000000000000
sum|rtWages4|employees|(call QuarterReemploymentWages annualWages periods 3 predecessorWages)|1000000000000|1000000000000000
sum|deferredTotal|employees|deferral|1000000000000|1000000000000000
sum|deferredTooMuch|employees|(max 0 (- deferral annualWages))|0|0
step|rateUsed|people >= 1|rate|100:6400|||Shown=hidden|Period=year
step|yearIncomeTax|people >= 1|incomeTaxTotal||totalWages||Shown=tax|Label=Federal income tax|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=The amounts withheld from every paycheck of the year, added up.|Period=year|Rule=YearIncomeTaxWithheld|Settles=paycheck|PeriodLaw=IRC 3402(a)(1)
step|yearSocialSecurity|people >= 1|socialSecurityTotal||totalWages||Shown=tax|Label=Social Security|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=The amounts withheld from every paycheck of the year, added up.|Period=year|Rule=YearSocialSecurityWithheld|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|yearMedicare|people >= 1|medicareTotal||totalWages||Shown=tax|Label=Medicare|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=The amounts withheld from every paycheck of the year, added up.|Period=year|Rule=YearMedicareWithheld|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|yearAdditionalMedicare|people >= 1|additionalMedicareTotal||totalWages||Shown=tax|Label=Additional Medicare Tax|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=The amounts withheld from every paycheck of the year, added up.|Period=year|Rule=YearAdditionalMedicareWithheld|Settles=paycheck|PeriodLaw=IRC 3102(a)
step|yearEmployerSocialSecurity|people >= 1|(call SocialSecurityEmployerYear ssWages1 ssWages2 ssWages3 ssWages4)||totalWages||Shown=tax|Label=Social Security, employer share|Government=federal|PaidBy=business|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=Four quarterly returns, each computed once on the wages of all employees.|Period=year|Rule=SocialSecurityEmployerYear|Settles=quarter|PeriodLaw=Instructions for Form 941 (2026), Who Must File Form 941
step|yearEmployerMedicare|people >= 1|(call MedicareEmployerYear wagesQuarter1 wagesQuarter2 wagesQuarter3 wagesQuarter4)||totalWages||Shown=tax|Label=Medicare, employer share|Government=federal|PaidBy=business|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Note=Four quarterly returns, each computed once on the wages of all employees.|Period=year|Rule=MedicareEmployerYear|Settles=quarter|PeriodLaw=Instructions for Form 941 (2026), Who Must File Form 941
step|yearFuta|people >= 1|(call FutaTaxYear futaWages 0)||totalWages||Shown=tax|Label=Federal unemployment tax (FUTA)|Government=federal|PaidBy=business|Form=Form 940|Due=January 31; deposit quarterly once more than $500 is owed|Note=Computed once on the wages of all employees for the year, as on Form 940. Assumes Florida reemployment tax is paid on time, which gives the full credit.|Period=year|Rule=FutaTaxYear|Settles=year|PeriodLaw=IRC 3301
step|yearReemployment|people >= 1|(call FloridaReemploymentTaxYear rtWages1 rtWages2 rtWages3 rtWages4 rateUsed)||totalWages||Shown=tax|Label=Florida reemployment tax|Government=florida|PaidBy=business|Form=Form RT-6|Due=The last day of the month after each quarter|Note=Four quarterly returns, each computed once on the wages of all employees.|Period=year|Rule=FloridaReemploymentTaxYear|Settles=quarter|PeriodLaw=s. 443.131(1), Fla. Stat. (2026)
step|employerTax||(+ (+ (+ yearEmployerSocialSecurity yearEmployerMedicare) yearFuta) yearReemployment)||||Shown=hidden|Period=year
step|samePay|people >= 1|0||||Shown=assumption|Label=Pay is the same on every payday, and each employee works for you all year. Overtime, tips, benefits and employer contributions to retirement plans are not included.|Period=year
step|deferrals|deferredTotal != 0|0||||Shown=assumption|Label=Pay that employees put into a 401(k) plan before tax lowers only the income tax withheld. It stays in the wages for all other payroll taxes and in your deductible wages. Catch-up contributions from age 50 and Roth contributions are not included.|Period=year
step|coveragePayment|offersCoverage == 0|(call AcaPaymentNoCoverageYear people)||people||Shown=taxIfDue|Label=Payment for not offering health coverage|Government=federal|PaidBy=business|Form=Letter 226-J|Due=When the IRS sends a bill|Note=Twelve monthly payments. Due only if at least one full-time employee bought subsidised coverage. It cannot be deducted.|Period=year|Rule=AcaPaymentNoCoverageYear|Settles=month|PeriodLaw=IRC 4980H(c)(1)
step|fullTime|coveragePayment != 0|0||||Shown=assumption|Label=All employees work at least 30 hours a week, and last year's headcount was the same as this year's.|Period=year
step|zoneRooms|roomSales != 0|place|0:3|||Shown=hidden|Period=year
step|zoneFood|foodSales != 0|place|0:3|||Shown=hidden|Period=year
step|goodsStateTax|taxableGoods != 0|(call FloridaSalesTaxStatePart taxableGoods)||taxableGoods||Shown=tax|Label=Florida sales tax on goods and services|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=FloridaSalesTaxStatePart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|goodsCountyTax|taxableGoods != 0|(call MiamiDadeSalesTaxInvoiceCountyPart taxableGoods taxableGoods)||taxableGoods||Shown=tax|Label=Miami-Dade sales surtax on goods and services|Government=miami-dade|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=MiamiDadeSalesTaxInvoiceCountyPart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|roomsStateTax|roomSales != 0|(call FloridaSalesTaxStatePart roomSales)||roomSales||Shown=tax|Label=Florida sales tax on rooms|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=FloridaSalesTaxStatePart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|roomsCountyTax|roomSales != 0|(call MiamiDadeSalesTaxInvoiceCountyPart roomSales roomSales)||roomSales||Shown=tax|Label=Miami-Dade sales surtax on rooms|Government=miami-dade|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=MiamiDadeSalesTaxInvoiceCountyPart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|roomTourist|roomSales != 0 && zoneRooms == 0|(call TouristDevelopmentTax roomSales zoneRooms)||roomSales||Shown=tax|Label=Tourist development tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=year|Rule=TouristDevelopmentTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomSports|roomSales != 0 && zoneRooms == 0|(call ProfessionalSportsTax roomSales zoneRooms)||roomSales||Shown=tax|Label=Professional sports facility tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=year|Rule=ProfessionalSportsTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomConvention|roomSales != 0 && zoneRooms <= 1|(call ConventionDevelopmentTax roomSales zoneRooms)||roomSales||Shown=tax|Label=Convention development tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=year|Rule=ConventionDevelopmentTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomMiamiBeach|roomSales != 0 && zoneRooms == 1|(call MiamiBeachResortTaxRooms roomSales)||roomSales||Shown=tax|Label=Miami Beach resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=year|Rule=MiamiBeachResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomBalHarbour|roomSales != 0 && zoneRooms == 2|(call BalHarbourResortTaxRooms roomSales)||roomSales||Shown=tax|Label=Bal Harbour resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=year|Rule=BalHarbourResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomSurfside|roomSales != 0 && zoneRooms == 3|(call SurfsideResortTaxRooms roomSales)||roomSales||Shown=tax|Label=Surfside resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 30th of the month after the sale|Period=year|Rule=SurfsideResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|foodStateTax|foodSales != 0|(call FloridaSalesTaxStatePart foodSales)||foodSales||Shown=tax|Label=Florida sales tax on food and drink|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=FloridaSalesTaxStatePart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodCountyTax|foodSales != 0|(call MiamiDadeSalesTaxInvoiceCountyPart foodSales foodSales)||foodSales||Shown=tax|Label=Miami-Dade sales surtax on food and drink|Government=miami-dade|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=MiamiDadeSalesTaxInvoiceCountyPart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodHotel|foodSales != 0 && zoneFood == 0 && inHotel == 1|(call HotelFoodBeverageTax foodSales zoneFood)||foodSales||Shown=tax|Label=Hotel food and drink tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=year|Rule=HotelFoodBeverageTax|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodOpened|foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1|opened|0:1|||Shown=hidden|Period=year
step|foodLater|foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 1|(- foodSales first45DaysFood)|0:1000000000000|||Shown=hidden|Period=year
step|foodHomeless|foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 0|(call HomelessTaxOnSale foodSales 0 revenueLastYear 0 veterans zoneFood)||foodSales||Shown=taxIfDue|Label=Homeless and domestic violence tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Note=Due because the place serves alcohol and had more than $400,000 in revenue last year.|Period=year|Rule=HomelessTaxOnSale|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodHomelessStart|foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 1|(call HomelessTaxOnSale first45DaysFood 1 0 0 veterans zoneFood)||first45DaysFood||Shown=taxIfDue|Label=Homeless and domestic violence tax, first 45 days|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Note=Every new place that serves alcohol collects this tax in its first 45 days.|Period=year|Rule=HomelessTaxOnSale|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodHomelessLater|foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 1|(call HomelessTaxOnSale foodLater (+ 1 1) 0 first45Days veterans zoneFood)||foodLater||Shown=taxIfDue|Label=Homeless and domestic violence tax, after 45 days|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Note=Due because the revenue of the first 45 days, divided by 45 and multiplied by 365, is more than $400,000.|Period=year|Rule=HomelessTaxOnSale|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|oneStatus|foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 0|0||||Shown=assumption|Label=The homeless and domestic violence tax uses one status for the whole year. If yours changed on February 1, January still follows the old one.|Period=year
step|mayStop|foodSales != 0 && zoneFood == 0 && inHotel == 0 && servesAlcohol == 1 && foodOpened == 1|0||||Shown=assumption|Label=A new place whose projected revenue is $400,000 or less stops collecting the homeless and domestic violence tax after 45 days and tells the county within 20 days.|Period=year
step|foodMiamiBeach|foodSales != 0 && zoneFood == 1|(call MiamiBeachResortTaxFood foodSales)||foodSales||Shown=tax|Label=Miami Beach resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=year|Rule=MiamiBeachResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodBalHarbour|foodSales != 0 && zoneFood == 2|(call BalHarbourResortTaxFood foodSales)||foodSales||Shown=tax|Label=Bal Harbour resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=year|Rule=BalHarbourResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodSurfside|foodSales != 0 && zoneFood == 3|(call SurfsideResortTaxFood foodSales)||foodSales||Shown=tax|Label=Surfside resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 30th of the month after the sale|Period=year|Rule=SurfsideResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|allSales||(+ (+ taxableGoods roomSales) foodSales)||||Shown=hidden|Period=year
step|salesOnTotal|allSales != 0|0||||Shown=assumption|Label=Sales taxes are computed on the year's total. Your returns add up tax charged on each receipt, so they can differ by some cents, and by more if you sell single items for over $5,000 (the county surtax stops there).|Period=year
step|noAllowance|allSales != 0|0||||Shown=assumption|Label=The collection allowance for filing sales tax returns on time is not subtracted.|Period=year
step|owned||(+ realProperty equipment)||||Shown=hidden|Period=bill
step|row|owned != 0|area|0:37|||Shown=hidden|Period=bill
step|landSchools|realProperty != 0|(call PropertyTaxSchools2026 realProperty)||realProperty||Shown=tax|Label=Property tax on land and buildings: schools|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxSchools2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|landCounty|realProperty != 0|(call PropertyTaxCounty2026 realProperty row)||realProperty||Shown=tax|Label=Property tax on land and buildings: county|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxCounty2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|landCity|realProperty != 0|(call PropertyTaxCity2026 realProperty row)||realProperty||Shown=tax|Label=Property tax on land and buildings: city or unincorporated area|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxCity2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|landRegional|realProperty != 0|(call PropertyTaxRegional2026 realProperty)||realProperty||Shown=tax|Label=Property tax on land and buildings: regional districts|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxRegional2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|taxedEquipment||(call FloridaTangibleTaxableValue equipment)||||Shown=hidden|Period=bill|Rule=FloridaTangibleTaxableValue|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|equipmentSchools|taxedEquipment != 0|(call PropertyTaxSchools2026 taxedEquipment)||taxedEquipment||Shown=tax|Label=Property tax on equipment: schools|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxSchools2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|equipmentCounty|taxedEquipment != 0|(call PropertyTaxCounty2026 taxedEquipment row)||taxedEquipment||Shown=tax|Label=Property tax on equipment: county|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxCounty2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|equipmentCity|taxedEquipment != 0|(call PropertyTaxCity2026 taxedEquipment row)||taxedEquipment||Shown=tax|Label=Property tax on equipment: city or unincorporated area|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxCity2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|equipmentRegional|taxedEquipment != 0|(call PropertyTaxRegional2026 taxedEquipment)||taxedEquipment||Shown=tax|Label=Property tax on equipment: regional districts|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxRegional2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|smallEquipment|equipment != 0 && taxedEquipment == 0|0||||Shown=assumption|Label=Equipment worth $25,000 or less is not taxed, if you file Form DR-405 on time.|Period=year
step|noDiscount|owned != 0|0||||Shown=assumption|Label=Property tax is shown before the discount for paying early (4% in November) and without fees such as waste collection that appear on the same bill.|Period=year
step|propertyTax||(+ (+ (+ (+ (+ (+ (+ landSchools landCounty) landCity) landRegional) equipmentSchools) equipmentCounty) equipmentCity) equipmentRegional)||||Shown=hidden|Period=year
step|incomeRevenue||revenue||||Shown=income|Label=Revenue|Note=Without the sales taxes collected from customers.|Period=year
step|lessExpenses||(- 0 expenses)||||Shown=income|Label=Business expenses|Period=year
step|lessWages|totalWages != 0|(- 0 totalWages)||||Shown=income|Label=Wages|Period=year
step|lessEmployerTax|totalWages != 0|(- 0 employerTax)||||Shown=income|Label=Employer's payroll taxes|Period=year
step|lessPropertyTax|propertyTax != 0|(- 0 propertyTax)||||Shown=income|Label=Property taxes|Period=year
step|profit||(- (- (- (- revenue expenses) totalWages) employerTax) propertyTax)|-1000000000000:1000000000000|||Shown=result|Label=Profit before income taxes|Period=year
step|deductible||0||||Shown=assumption|Label=All expenses you entered are deductible this year. Credits, losses from earlier years and special deductions are not included.|Period=year
step|minimumTaxCheck|entity == 2|minimumTaxGroup|0:0|||Shown=hidden|Period=year
step|fraction|entity == 2|(call FloridaApportionmentFraction salesFl salesAll propertyFl propertyAll payrollFl payrollAll)||||Shown=hidden|Period=year|Rule=FloridaApportionmentFraction|Settles=year|PeriodLaw=s. 220.11(1), Fla. Stat. (2026)
step|floridaCorporate|entity == 2|(call FloridaCorporateIncomeTax profit fraction)||profit||Shown=tax|Label=Florida corporate income tax|Government=florida|PaidBy=business|Form=Form F-1120|Due=May 1, 2027|Note=Computed first, because the federal tax allows a deduction for it.|Period=year|Rule=FloridaCorporateIncomeTax|Settles=year|PeriodLaw=s. 220.11(1), Fla. Stat. (2026)
step|lessFlorida|entity == 2|(- 0 floridaCorporate)||||Shown=income|Label=Florida corporate income tax|Note=Deductible for the federal tax, but not for Florida's own.|Period=year
step|federalTaxable|entity == 2|(- profit floridaCorporate)||||Shown=result|Label=Federal taxable income|Period=year
step|federalCorporate|entity == 2|(call FederalCorporateTaxAfterFlorida profit fraction)||profit||Shown=tax|Label=Federal corporate income tax|Government=federal|PaidBy=business|Form=Form 1120|Due=April 15, 2027|Note=Estimated payments are due on April 15, June 15, September 15 and December 15, 2026.|Period=year|Rule=FederalCorporateTaxAfterFlorida|Settles=year|PeriodLaw=IRC 11(a)
step|lessFederal|entity == 2|(- 0 federalCorporate)||||Shown=income|Label=Federal corporate income tax|Period=year
step|afterTaxes|entity == 2|(- (- profit floridaCorporate) federalCorporate)||||Shown=result|Label=Profit after income taxes|Period=year
step|noMinimumTax|entity == 2|0||||Shown=assumption|Label=You said that the corporation does not belong to a very large group, so the federal corporate minimum tax is not due. It applies to groups whose financial statement income averages more than $1,000,000,000 a year (IRC 55(b)(2), 59(k)(1)).|Period=year
step|onlyFlorida|entity == 2 && multiState == 0|0||||Shown=assumption|Label=The corporation does business only in Florida.|Period=year
step|noDividends|entity == 2|0||||Shown=assumption|Label=Dividends are not included. Owners pay their own tax on them.|Period=year
step|joint|ownerStatus == 1|1||||Shown=hidden|Period=year
step|gain|entity == 0|(max 0 profit)|0:10000000000|||Shown=hidden|Period=year
step|ownSelfEmployment|entity == 0|(call SelfEmploymentTax gain ownerWages)||gain||Shown=tax|Label=Self-employment tax|Government=federal|PaidBy=owner|Form=Schedule SE|Due=April 15, 2027|Note=Social Security and Medicare for the owner.|Period=year|Rule=SelfEmploymentTax|Settles=year|PeriodLaw=IRC 1401(a)
step|netEarnings|entity == 0|(call SelfEmploymentNetEarnings gain)||||Shown=hidden|Period=year|Rule=SelfEmploymentNetEarnings|Settles=year|PeriodLaw=IRC 1401(a)
step|ownAdditionalMedicare|entity <= 1|(call AdditionalMedicareLiability ownerWages netEarnings ownerStatus)||ownerWages||Shown=taxIfDue|Label=Additional Medicare Tax|Government=federal|PaidBy=owner|Form=Form 8959|Due=April 15, 2027|Note=On the owner's wages and business earnings together. Tax an employer already withheld counts as paid.|Period=year|Rule=AdditionalMedicareLiability|Settles=year|PeriodLaw=IRC 441(a)
step|lessSelfEmployment|entity == 0|(- 0 ownSelfEmployment)||||Shown=income|Label=Self-employment tax|Note=Half of it is deducted from the owner's income.|Period=year
step|sCorporation|entity == 1|0||||Shown=assumption|Label=The S corporation pays no income tax itself. One owner holds all shares, takes a reasonable salary (included in the payroll) and reports the profit on their own return.|Period=year
step|lossNotAllowed|entity <= 1|(call ExcessBusinessLoss (max 0 (- 0 profit)) 0 joint)||||Shown=incomeIfAny|Label=Loss that cannot be used this year|Note=Carried to later years.|Period=year|Rule=ExcessBusinessLoss|Settles=year|PeriodLaw=IRC 441(a)
step|ownerIncome|entity <= 1|(+ (+ profit lossNotAllowed) ownerOtherIncome)|-1000000000000:1000000000000|||Shown=hidden|Period=year
step|otherOwnerIncome|entity <= 1|ownerOtherIncome||||Shown=income|Label=Owner's other income|Period=year
step|beforeDeduction|entity <= 1|(call OwnerTaxableIncome ownerIncome ownSelfEmployment 0 ownerStatus)||||Shown=result|Label=Taxable income before the business income deduction|Note=After the standard deduction.|Period=year|Rule=OwnerTaxableIncome|Settles=year|PeriodLaw=IRC 441(a)
step|qualifiedSole|entity == 0|(call QualifiedBusinessIncome profit ownSelfEmployment)||||Shown=hidden|Period=year|Rule=QualifiedBusinessIncome|Settles=year|PeriodLaw=IRC 441(a)
step|qualifiedShare|entity == 1|(max 0 profit)||||Shown=hidden|Period=year
step|qualified|entity <= 1|(+ qualifiedSole qualifiedShare)|0:25000000000|||Shown=hidden|Period=year
step|wagesPaid|entity <= 1|totalWages|0:500000000000|||Shown=hidden|Period=year
step|businessDeduction|entity <= 1|(call QbiDeduction qualified wagesPaid 0 beforeDeduction 0 ownerStatus serviceBusiness 1)||||Shown=hidden|Period=year|Rule=QbiDeduction|Settles=year|PeriodLaw=IRC 441(a)
step|lessDeduction|entity <= 1|(- 0 businessDeduction)||||Shown=income|Label=Business income deduction|Note=Up to 20% of qualified business income.|Period=year
step|ownerTaxable|entity <= 1|(call OwnerTaxableIncome ownerIncome ownSelfEmployment businessDeduction ownerStatus)||||Shown=result|Label=Owner's taxable income|Period=year|Rule=OwnerTaxableIncome|Settles=year|PeriodLaw=IRC 441(a)
step|taxableWithout|entity <= 1|(call OwnerTaxableIncome ownerOtherIncome 0 0 ownerStatus)||||Shown=hidden|Period=year|Rule=OwnerTaxableIncome|Settles=year|PeriodLaw=IRC 441(a)
step|taxWithout|entity <= 1|(call IndividualIncomeTax taxableWithout ownerStatus)||||Shown=hidden|Period=year|Rule=IndividualIncomeTax|Settles=year|PeriodLaw=IRC 441(a)
step|ownIncomeTax|entity <= 1|(call IndividualIncomeTax ownerTaxable ownerStatus)||ownerTaxable||Shown=tax|Label=Owner's income tax|Government=federal|PaidBy=owner|Form=Form 1040|Due=April 15, 2027|Note=On the owner's whole return, including other income.|Period=year|Rule=IndividualIncomeTax|Settles=year|PeriodLaw=IRC 441(a)
step|ownIncomeTaxResult|entity <= 1|ownIncomeTax||||Shown=result|Label=Owner's income tax|Period=year
step|causedByBusiness|entity <= 1|(- ownIncomeTax taxWithout)||||Shown=income|Label=Part caused by this business|Note=The tax above less the tax the owner would pay without the business.|Period=year
step|noStateTax|entity <= 1|0||||Shown=assumption|Label=Florida has no personal income tax.|Period=year
step|simpleReturn|entity <= 1|0||||Shown=assumption|Label=The owner takes part in the business, uses the standard deduction, and has no capital gains, dependents or credits. The alternative minimum tax is not checked.|Period=year
step|wageLimit|entity <= 1|0||||Shown=assumption|Label=The deduction limit for higher incomes counts the wages paid but not the cost of buildings and equipment, which can only raise it.|Period=year
step|leftOut||0||||Shown=assumption|Label=Not included: the local business tax, licence fees, the base erosion tax of groups with $500,000,000 or more in receipts, and taxes on particular products such as fuel, alcohol and tobacco. The portal's rule list has calculators for many of them.|Period=year
step|federalBusiness||(+ (+ (+ (+ yearEmployerSocialSecurity yearEmployerMedicare) yearFuta) coveragePayment) federalCorporate)|||FederalBusiness|Shown=hidden|Period=year
step|federalOwner||(+ (+ ownSelfEmployment ownAdditionalMedicare) ownIncomeTax)|||FederalOwner|Shown=hidden|Period=year
step|federalCollected||(+ (+ (+ yearIncomeTax yearSocialSecurity) yearMedicare) yearAdditionalMedicare)|||FederalCollected|Shown=hidden|Period=year
step|floridaBusiness||(+ yearReemployment floridaCorporate)|||FloridaBusiness|Shown=hidden|Period=year
step|floridaOwner||0|||FloridaOwner|Shown=hidden|Period=year
step|floridaCollected||(+ (+ goodsStateTax roomsStateTax) foodStateTax)|||FloridaCollected|Shown=hidden|Period=year|Estimate=true
step|countyBusiness||(+ (+ (+ (+ (+ (+ (+ landSchools landCounty) landCity) landRegional) equipmentSchools) equipmentCounty) equipmentCity) equipmentRegional)|||CountyBusiness|Shown=hidden|Period=year
step|countyOwner||0|||CountyOwner|Shown=hidden|Period=year
step|countyCollected||(+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ goodsCountyTax roomsCountyTax) roomTourist) roomSports) roomConvention) roomMiamiBeach) roomBalHarbour) roomSurfside) foodCountyTax) foodHotel) foodHomeless) foodHomelessStart) foodHomelessLater) foodMiamiBeach) foodBalHarbour) foodSurfside)|||CountyCollected|Shown=hidden|Period=year|Estimate=true
step|allBusiness||(+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ yearEmployerSocialSecurity yearEmployerMedicare) yearFuta) yearReemployment) coveragePayment) landSchools) landCounty) landCity) landRegional) equipmentSchools) equipmentCounty) equipmentCity) equipmentRegional) floridaCorporate) federalCorporate)|||Business|Shown=hidden|Period=year
step|allOwner||(+ (+ ownSelfEmployment ownAdditionalMedicare) ownIncomeTax)|||Owner|Shown=hidden|Period=year
step|allCollected||(+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ (+ yearIncomeTax yearSocialSecurity) yearMedicare) yearAdditionalMedicare) goodsStateTax) goodsCountyTax) roomsStateTax) roomsCountyTax) roomTourist) roomSports) roomConvention) roomMiamiBeach) roomBalHarbour) roomSurfside) foodStateTax) foodCountyTax) foodHotel) foodHomeless) foodHomelessStart) foodHomelessLater) foodMiamiBeach) foodBalHarbour) foodSurfside)|||Collected|Shown=hidden|Period=year|Estimate=true
plan|EstimatedTax|
input|federalTaxLastYear|0|1000000000000
input|incomeLastYear|-1000000000000|1000000000000
input|fraction|0|1000000
input|lastYearCounts|0|1
input|largestIncome|0|1000000000000
step|lastYearCheck||lastYearCounts|1:1|||Shown=hidden|Period=year
step|taxShown||federalTaxLastYear|1:1000000000000|||Shown=hidden|Period=year
step|notLarge||largestIncome|0:99999999|||Shown=hidden|Period=year
step|floridaTaxLastYear||(call FloridaCorporateIncomeTax incomeLastYear fraction)||||Shown=hidden|Period=year|Rule=FloridaCorporateIncomeTax|Settles=year|PeriodLaw=s. 220.11(1), Fla. Stat. (2026)
step|federal1||(call FederalInstallmentFromLastYear federalTaxLastYear)||federalTaxLastYear|Federal1|Shown=tax|Label=First federal estimated payment|Government=federal|PaidBy=business|Form=Estimated tax|Due=April 15, 2026|Period=year|Rule=FederalInstallmentFromLastYear|Settles=year|PeriodLaw=IRC 6655(c)(1)
step|federal2||(call FederalInstallmentFromLastYear federalTaxLastYear)||federalTaxLastYear|Federal2|Shown=tax|Label=Second federal estimated payment|Government=federal|PaidBy=business|Form=Estimated tax|Due=June 15, 2026|Period=year|Rule=FederalInstallmentFromLastYear|Settles=year|PeriodLaw=IRC 6655(c)(1)
step|federal3||(call FederalInstallmentFromLastYear federalTaxLastYear)||federalTaxLastYear|Federal3|Shown=tax|Label=Third federal estimated payment|Government=federal|PaidBy=business|Form=Estimated tax|Due=September 15, 2026|Period=year|Rule=FederalInstallmentFromLastYear|Settles=year|PeriodLaw=IRC 6655(c)(1)
step|federal4||(call FederalInstallmentFromLastYear federalTaxLastYear)||federalTaxLastYear|Federal4|Shown=tax|Label=Fourth federal estimated payment|Government=federal|PaidBy=business|Form=Estimated tax|Due=December 15, 2026|Period=year|Rule=FederalInstallmentFromLastYear|Settles=year|PeriodLaw=IRC 6655(c)(1)
step|florida1||(call FloridaInstallmentFromLastYear floridaTaxLastYear 1)||floridaTaxLastYear|Florida1|Shown=tax|Label=First Florida estimated payment|Government=florida|PaidBy=business|Form=Form F-1120ES|Due=June 1, 2026|Period=year|Rule=FloridaInstallmentFromLastYear|Settles=year|PeriodLaw=s. 220.24(1), Fla. Stat. (2026)
step|florida2||(call FloridaInstallmentFromLastYear floridaTaxLastYear (+ 1 1))||floridaTaxLastYear|Florida2|Shown=tax|Label=Second Florida estimated payment|Government=florida|PaidBy=business|Form=Form F-1120ES|Due=June 30, 2026|Period=year|Rule=FloridaInstallmentFromLastYear|Settles=year|PeriodLaw=s. 220.24(1), Fla. Stat. (2026)
step|florida3||(call FloridaInstallmentFromLastYear floridaTaxLastYear (+ (+ 1 1) 1))||floridaTaxLastYear|Florida3|Shown=tax|Label=Third Florida estimated payment|Government=florida|PaidBy=business|Form=Form F-1120ES|Due=September 30, 2026|Period=year|Rule=FloridaInstallmentFromLastYear|Settles=year|PeriodLaw=s. 220.24(1), Fla. Stat. (2026)
step|florida4||(call FloridaInstallmentFromLastYear floridaTaxLastYear (+ (+ (+ 1 1) 1) 1))||floridaTaxLastYear|Florida4|Shown=tax|Label=Fourth Florida estimated payment|Government=florida|PaidBy=business|Form=Form F-1120ES|Due=December 31, 2026|Period=year|Rule=FloridaInstallmentFromLastYear|Settles=year|PeriodLaw=s. 220.24(1), Fla. Stat. (2026)
step|federalTotal||(+ (+ (+ federal1 federal2) federal3) federal4)|||FederalTotal|Shown=hidden|Period=year
step|floridaTotal||(+ (+ (+ florida1 florida2) florida3) florida4)|||FloridaTotal|Shown=hidden|Period=year
step|safe||0||||Shown=assumption|Label=These payments avoid underpayment charges whatever this year's tax is. If this year's tax will be lower than last year's, smaller payments can be enough.|Period=year
