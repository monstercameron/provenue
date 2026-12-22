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
input|claimsExempt|0|1
step|incomeTaxWages||(- wages deferral)|0:10000000000|||Shown=hidden|Period=paycheck
step|incomeTax|claimsExempt == 0|(call FederalIncomeTaxWithheld incomeTaxWages periods status box otherIncome deductions credits extra 0)||incomeTaxWages||Shown=tax|Label=Federal income tax|Government=federal|PaidBy=employee|Form=Form 941|Due=Deposits monthly or semiweekly; return by the end of the month after each quarter|Period=paycheck|Rule=FederalIncomeTaxWithheld|Settles=paycheck|PeriodLaw=IRC 3402(a)(1)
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
input|otherRate|0|2
input|elsewhere|0|2
input|itemsWrong|0|2
input|prepaid|0|2
input|exemptGuest|0|2
input|publicBuyer|0|2
input|longStay|0|2
input|timeshare|0|2
input|rentWrong|0|2
input|packaged|0|2
input|balExempt|0|2
input|boatLeaves|0|2
input|trailer|0|2
input|cityLodging|0|2
input|beachRestaurant|0|2
input|stateLicence|0|2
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
step|mainIsGoods|kind == 0|1||||Shown=hidden|Period=sale
step|mainIsService|kind == 1|1||||Shown=hidden|Period=sale
step|mainIsBoat|kind == 4|1||||Shown=hidden|Period=sale
step|goodsSold||(+ mainIsGoods moreItemsCount)||||Shown=hidden|Period=sale
step|goodsOrServices||(+ goodsSold mainIsService)||||Shown=hidden|Period=sale
step|delivered||(+ goodsOrServices mainIsBoat)||||Shown=hidden|Period=sale
step|aboveLimit||(- invoicePrice invoiceSurtaxed)||||Shown=hidden|Period=sale
step|askOtherRate|exempt == 0 && goodsOrServices >= 1|otherRate|0:0|||Shown=hidden|Period=sale
step|askElsewhere|exempt == 0 && delivered >= 1|elsewhere|0:0|||Shown=hidden|Period=sale
step|askItemsWrong|exempt == 0 && goodsSold >= 1 && invoicePrice >= 500001|itemsWrong|0:0|||Shown=hidden|Period=sale
step|askPrepaid|exempt == 0 && aboveLimit >= 1|prepaid|0:0|||Shown=hidden|Period=sale
step|askExemptGuest|exempt == 0 && kind == 2|exemptGuest|0:0|||Shown=hidden|Period=sale
step|askLongStay|exempt == 0 && kind == 2|longStay|0:0|||Shown=hidden|Period=sale
step|askTimeshare|exempt == 0 && kind == 2|timeshare|0:0|||Shown=hidden|Period=sale
step|askRentWrong|exempt == 0 && kind == 2|rentWrong|0:0|||Shown=hidden|Period=sale
step|askPublicBuyer|exempt == 0 && kind >= 2 && kind <= 3 && place >= 1 && place <= 3|publicBuyer|0:0|||Shown=hidden|Period=sale
step|askPackaged|exempt == 0 && kind == 3 && place == 0 && inHotel == 0 && servesAlcohol == 1|packaged|0:0|||Shown=hidden|Period=sale
step|askBalExempt|exempt == 0 && kind == 3 && place == 2|balExempt|0:0|||Shown=hidden|Period=sale
step|askBoatLeaves|exempt == 0 && kind == 4|boatLeaves|0:0|||Shown=hidden|Period=sale
step|askTrailer|exempt == 0 && kind == 4|trailer|0:0|||Shown=hidden|Period=sale
step|askCityLodging|exempt == 0 && kind == 2 && place >= 1 && place <= 3|cityLodging|0:1|||Shown=hidden|Period=sale
step|askBeachRestaurant|exempt == 0 && kind == 3 && place == 1|beachRestaurant|0:1|||Shown=hidden|Period=sale
step|askStateLicence|exempt == 0 && kind == 3 && place >= 2 && place <= 3|stateLicence|0:1|||Shown=hidden|Period=sale
step|salesStateTax|exempt == 0 && withSalesTax >= 1|(call FloridaSalesTaxStatePart invoicePrice)||invoicePrice||Shown=tax|Label=Florida sales tax|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Period=sale|Rule=FloridaSalesTaxStatePart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|salesCountyTax|exempt == 0 && withSalesTax >= 1|(call MiamiDadeSalesTaxInvoiceCountyPart invoicePrice invoiceSurtaxed)||invoicePrice||Shown=tax|Label=Miami-Dade sales surtax|Government=miami-dade|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Collected by the state on the same return.|Period=sale|Rule=MiamiDadeSalesTaxInvoiceCountyPart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|boatTax|exempt == 0 && kind == 4|(call MiamiDadeBoatTax price)||price||Shown=tax|Label=Florida and Miami-Dade tax on a boat|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=The tax on one boat, with the county surtax, stops at $18,000.|Period=sale|Rule=MiamiDadeBoatTax|Settles=sale|PeriodLaw=s. 212.05(5), Fla. Stat. (2026)
step|roomTourist|exempt == 0 && kind == 2 && place == 0|(call TouristDevelopmentTax price zone)||price||Shown=tax|Label=Tourist development tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=sale|Rule=TouristDevelopmentTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomSports|exempt == 0 && kind == 2 && place == 0|(call ProfessionalSportsTax price zone)||price||Shown=tax|Label=Professional sports facility tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=sale|Rule=ProfessionalSportsTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomConvention|exempt == 0 && kind == 2 && place <= 1|(call ConventionDevelopmentTax price zone)||price||Shown=tax|Label=Convention development tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=sale|Rule=ConventionDevelopmentTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomMiamiBeach|exempt == 0 && kind == 2 && place == 1 && askCityLodging == 1|(call MiamiBeachResortTaxRooms price)||price||Shown=tax|Label=Miami Beach resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=sale|Rule=MiamiBeachResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomBalHarbour|exempt == 0 && kind == 2 && place == 2 && askCityLodging == 1|(call BalHarbourResortTaxRooms price)||price||Shown=tax|Label=Bal Harbour resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=sale|Rule=BalHarbourResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|roomSurfside|exempt == 0 && kind == 2 && place == 3 && askCityLodging == 1|(call SurfsideResortTaxRooms price)||price||Shown=tax|Label=Surfside resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 30th of the month after the sale|Period=sale|Rule=SurfsideResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)
step|foodHotel|exempt == 0 && kind == 3 && place == 0 && inHotel == 1|(call HotelFoodBeverageTax price zone)||price||Shown=tax|Label=Hotel food and drink tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=sale|Rule=HotelFoodBeverageTax|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|foodOpened|exempt == 0 && kind == 3 && place == 0 && inHotel == 0 && servesAlcohol == 1|opened|0:2|||Shown=hidden|Period=sale
step|foodHomeless|exempt == 0 && kind == 3 && place == 0 && inHotel == 0 && servesAlcohol == 1|(call HomelessTaxOnSale price foodOpened revenueLastYear first45Days veterans zone)||price||Shown=taxIfDue|Label=Homeless and domestic violence tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Note=Due because the place serves alcohol and is in its first 45 days, or has more than $400,000 in revenue a year: last year's, or for a new place the projection from its first 45 days.|Period=sale|Rule=HomelessTaxOnSale|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|foodMiamiBeach|exempt == 0 && kind == 3 && place == 1 && askBeachRestaurant == 1|(call MiamiBeachResortTaxFood price)||price||Shown=tax|Label=Miami Beach resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=sale|Rule=MiamiBeachResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|foodBalHarbour|exempt == 0 && kind == 3 && place == 2 && askStateLicence == 1|(call BalHarbourResortTaxFood price)||price||Shown=tax|Label=Bal Harbour resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=sale|Rule=BalHarbourResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
step|foodSurfside|exempt == 0 && kind == 3 && place == 3 && askStateLicence == 1|(call SurfsideResortTaxFood price)||price||Shown=tax|Label=Surfside resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 30th of the month after the sale|Period=sale|Rule=SurfsideResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)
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
input|elsewhere|0|2
input|priceWrong|0|2
input|exemptDeed|0|2
input|leasedLand|0|2
input|futureAdvances|0|2
input|oldLoan|0|2
input|oldNote|0|2
input|lessWithheld|0|2
input|specialLoan|0|2
step|askElsewhere||elsewhere|0:0|||Shown=hidden|Period=document
step|askPriceWrong||priceWrong|0:0|||Shown=hidden|Period=document
step|askExemptDeed||exemptDeed|0:0|||Shown=hidden|Period=document
step|askLeasedLand|singleFamily == 1|leasedLand|0:0|||Shown=hidden|Period=document
step|askFutureAdvances|mortgage != 0|futureAdvances|0:0|||Shown=hidden|Period=document
step|askOldLoan|mortgage != 0|oldLoan|0:0|||Shown=hidden|Period=document
step|askOldNote|unsecuredNote != 0|oldNote|0:0|||Shown=hidden|Period=document
step|askLessWithheld|foreignSeller == 1|lessWithheld|0:0|||Shown=hidden|Period=document
step|askSpecialLoan|mortgage != 0|specialLoan|0:0|||Shown=hidden|Period=document
step|deedTax||(call MiamiDadeDeedStateTax price)||price||Shown=tax|Label=State stamp tax on the deed|Government=florida|PaidBy=business|Form=Form DR-219|Due=When the document is recorded|Period=document|Rule=MiamiDadeDeedStateTax|Settles=document|PeriodLaw=s. 201.02(1)(a), Fla. Stat. (2026)
step|deedSurtax|singleFamily == 0|(call MiamiDadeDeedSurtax price)||price||Shown=tax|Label=County surtax on the deed|Government=miami-dade|PaidBy=business|Form=Form DR-219|Due=When the document is recorded|Period=document|Rule=MiamiDadeDeedSurtax|Settles=document|PeriodLaw=s. 201.02(1)(a), Fla. Stat. (2026)
step|mortgageTax|mortgage != 0|(call FloridaMortgageStampTax mortgage 0)||mortgage||Shown=tax|Label=Stamp tax on the mortgage|Government=florida|PaidBy=business|Form=None; the county clerk collects it|Due=When the document is recorded|Period=document|Rule=FloridaMortgageStampTax|Settles=document|PeriodLaw=s. 201.08(1)(b), Fla. Stat. (2026)
step|intangibleTax|mortgage != 0|(call FloridaIntangibleTax mortgage 0 mortgage 0)||mortgage||Shown=tax|Label=Intangible tax on the mortgage|Government=florida|PaidBy=business|Form=None; the county clerk collects it|Due=When the document is recorded|Period=document|Rule=FloridaIntangibleTax|Settles=document|PeriodLaw=s. 199.133(1), Fla. Stat. (2026)
step|noteTax|unsecuredNote != 0|(call FloridaNoteStampTax unsecuredNote)||unsecuredNote||Shown=tax|Label=Stamp tax on the separate note|Government=florida|PaidBy=business|Form=Form DR-228|Due=The 20th of the month after the note is signed|Note=At most $2,450 for one note. A note that the mortgage secures is taxed with the mortgage, not here.|Period=document|Rule=FloridaNoteStampTax|Settles=document|PeriodLaw=s. 201.08(1)(a), Fla. Stat. (2026)
step|sellerTax|foreignSeller == 1|(call ForeignSellerWithholding price buyerWillLiveThere 0 0 0)||price||Shown=tax|Label=Withheld from the foreign seller|Government=federal|PaidBy=seller|Form=Forms 8288 and 8288-A|Due=The 20th day after the transfer|Note=The buyer keeps this part of the price and pays it to the IRS. It is an advance on the seller's own tax.|Period=document|Rule=ForeignSellerWithholding|Settles=document|PeriodLaw=IRC 1445(a)
step|total||(+ (+ (+ (+ deedTax deedSurtax) mortgageTax) intangibleTax) noteTax)|||Total|Shown=hidden|Period=document
step|withheld||sellerTax|||Withheld|Shown=hidden|Period=document
plan|PropertyBill|
input|schoolValue|-1|1000000000000
input|value|0|1000000000000
input|area|0|38
input|year|2026|2026
step|row||area|0:37|||Shown=hidden|Period=bill
step|schoolsStated||schoolValue|0:1000000000000|||Shown=hidden|Period=bill
step|billSchools||(call PropertyTaxSchools2026 schoolsStated)||schoolsStated||Shown=tax|Label=Property tax on the property: schools|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxSchools2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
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
step|quarterlyForms|people >= 1|0||||Shown=assumption|Label=You file Form 941 every quarter. If the IRS has told you in writing to file Form 944 once a year, your own share of Social Security and Medicare is rounded once instead of four times, which can change each by up to two cents.|Period=year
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
input|realPropertySchools|-1|1000000000000
input|year|2026|2026
input|subsidyMonths|-1|12
input|averageLastYear|-1|5000000
input|fullTimeEmployees|-1|5000000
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
step|quarterlyForms|people >= 1|0||||Shown=assumption|Label=You file Form 941 every quarter. If the IRS has told you in writing to file Form 944 once a year, your own share of Social Security and Medicare is rounded once instead of four times, which can change each by up to two cents.|Period=year
step|employerTax||(+ (+ (+ yearEmployerSocialSecurity yearEmployerMedicare) yearFuta) yearReemployment)||||Shown=hidden|Period=year
step|samePay|people >= 1|0||||Shown=assumption|Label=Pay is the same on every payday, and each employee works for you all year. Overtime, tips, benefits and employer contributions to retirement plans are not included. Nobody claims on Form W-4 to be exempt from income tax withholding.|Period=year
step|deferrals|deferredTotal != 0|0||||Shown=assumption|Label=Pay that employees put into a 401(k) plan before tax lowers only the income tax withheld. It stays in the wages for all other payroll taxes and in your deductible wages. Catch-up contributions from age 50 and Roth contributions are not included.|Period=year
step|coveragePossible|offersCoverage == 0|(call AcaPaymentNoCoverage people 0)||||Shown=hidden|Period=month|Rule=AcaPaymentNoCoverage|Settles=month|PeriodLaw=IRC 4980H(c)(1)
step|coveragePayment|offersCoverage == 0 && subsidyMonths >= 1 && averageLastYear >= 0 && fullTimeEmployees >= 0|(call AcaPaymentNoCoverageYear (max 0 fullTimeEmployees) (max 0 averageLastYear) (max 0 subsidyMonths))||(max 0 fullTimeEmployees)||Shown=taxIfDue|Label=Payment for not offering health coverage|Government=federal|PaidBy=business|Form=Letter 226-J|Due=When the IRS sends a bill|Note=One payment for each month in which a full-time employee was certified as having a subsidized health plan. It cannot be deducted.|Period=year|Rule=AcaPaymentNoCoverageYear|Settles=month|PeriodLaw=IRC 4980H(c)(1)
step|coverageMonths|offersCoverage == 0 && coveragePossible != 0 && subsidyMonths == -1|0||||Shown=assumption|Label=The payment for not offering health coverage is not included, because you did not say in how many months the Marketplace certified to you that a full-time employee had a subsidized health plan. It is due for such months if you averaged 50 or more full-time employees last year.|Period=year
step|coverageAverage|offersCoverage == 0 && coveragePossible != 0 && subsidyMonths >= 1 && averageLastYear == -1|0||||Shown=assumption|Label=The payment for not offering health coverage is not included, because you did not state last year's average number of full-time employees. It is due if that was 50 or more.|Period=year
step|coverageFullTime|offersCoverage == 0 && coveragePossible != 0 && subsidyMonths >= 1 && fullTimeEmployees == -1|0||||Shown=assumption|Label=The payment for not offering health coverage is not included, because you did not state the number of full-time employees in the months with a subsidized plan.|Period=year
step|coverageSame|coveragePayment != 0|0||||Shown=assumption|Label=The number of full-time employees was the same in each month with a subsidized health plan.|Period=year
step|coverageOffered|offersCoverage == 1 && people >= 1|0||||Shown=assumption|Label=You offer health coverage. If it is too expensive for an employee or covers too little, and the employee has a subsidized plan instead, another payment can be due (IRC 4980H(b)). It is not included.|Period=year
step|zoneRooms|roomSales != 0|place|0:3|||Shown=hidden|Period=year
step|zoneFood|foodSales != 0|place|0:3|||Shown=hidden|Period=year
step|goodsStateTax|taxableGoods != 0|(call FloridaSalesTaxStatePart taxableGoods)||taxableGoods||Shown=tax|Label=Florida sales tax on goods and services|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=FloridaSalesTaxStatePart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|goodsCountyTax|taxableGoods != 0|(call MiamiDadeSalesTaxInvoiceCountyPart taxableGoods taxableGoods)||taxableGoods||Shown=tax|Label=Miami-Dade sales surtax on goods and services|Government=miami-dade|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=MiamiDadeSalesTaxInvoiceCountyPart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|roomsStateTax|roomSales != 0|(call FloridaSalesTaxStatePart roomSales)||roomSales||Shown=tax|Label=Florida sales tax on rooms|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=FloridaSalesTaxStatePart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|roomsCountyTax|roomSales != 0|(call MiamiDadeSalesTaxInvoiceCountyPart roomSales roomSales)||roomSales||Shown=tax|Label=Miami-Dade sales surtax on rooms|Government=miami-dade|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=MiamiDadeSalesTaxInvoiceCountyPart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|roomTourist|roomSales != 0 && place == 0|(call TouristDevelopmentTax roomSales zoneRooms)||roomSales||Shown=tax|Label=Tourist development tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=year|Rule=TouristDevelopmentTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomSports|roomSales != 0 && place == 0|(call ProfessionalSportsTax roomSales zoneRooms)||roomSales||Shown=tax|Label=Professional sports facility tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=year|Rule=ProfessionalSportsTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomConvention|roomSales != 0 && place <= 1|(call ConventionDevelopmentTax roomSales zoneRooms)||roomSales||Shown=tax|Label=Convention development tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=year|Rule=ConventionDevelopmentTax|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomMiamiBeach|roomSales != 0 && place == 1|(call MiamiBeachResortTaxRooms roomSales)||roomSales||Shown=tax|Label=Miami Beach resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=year|Rule=MiamiBeachResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomBalHarbour|roomSales != 0 && place == 2|(call BalHarbourResortTaxRooms roomSales)||roomSales||Shown=tax|Label=Bal Harbour resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=year|Rule=BalHarbourResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|roomSurfside|roomSales != 0 && place == 3|(call SurfsideResortTaxRooms roomSales)||roomSales||Shown=tax|Label=Surfside resort tax on rooms|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 30th of the month after the sale|Period=year|Rule=SurfsideResortTaxRooms|Settles=sale|PeriodLaw=ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)|Estimate=true
step|foodStateTax|foodSales != 0|(call FloridaSalesTaxStatePart foodSales)||foodSales||Shown=tax|Label=Florida sales tax on food and drink|Government=florida|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=FloridaSalesTaxStatePart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodCountyTax|foodSales != 0|(call MiamiDadeSalesTaxInvoiceCountyPart foodSales foodSales)||foodSales||Shown=tax|Label=Miami-Dade sales surtax on food and drink|Government=miami-dade|PaidBy=customer|Form=Form DR-15|Due=The 20th of the month after the sale|Note=Collected by the state on the same return. Computed on the year's total, so it is an estimate: the tax is due on each receipt.|Period=year|Rule=MiamiDadeSalesTaxInvoiceCountyPart|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodHotel|foodSales != 0 && place == 0 && inHotel == 1|(call HotelFoodBeverageTax foodSales zoneFood)||foodSales||Shown=tax|Label=Hotel food and drink tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Period=year|Rule=HotelFoodBeverageTax|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodOpened|foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1|opened|0:1|||Shown=hidden|Period=year
step|foodLater|foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 1|(- foodSales first45DaysFood)|0:1000000000000|||Shown=hidden|Period=year
step|foodHomeless|foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 0|(call HomelessTaxOnSale foodSales 0 revenueLastYear 0 veterans zoneFood)||foodSales||Shown=taxIfDue|Label=Homeless and domestic violence tax|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Note=Due because the place serves alcohol and had more than $400,000 in revenue last year.|Period=year|Rule=HomelessTaxOnSale|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodHomelessStart|foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 1|(call HomelessTaxOnSale first45DaysFood 1 0 0 veterans zoneFood)||first45DaysFood||Shown=taxIfDue|Label=Homeless and domestic violence tax, first 45 days|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Note=Every new place that serves alcohol collects this tax in its first 45 days.|Period=year|Rule=HomelessTaxOnSale|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodHomelessLater|foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 1|(call HomelessTaxOnSale foodLater (+ 1 1) 0 first45Days veterans zoneFood)||foodLater||Shown=taxIfDue|Label=Homeless and domestic violence tax, after 45 days|Government=miami-dade|PaidBy=customer|Form=County tourist and convention development tax return|Due=The 20th of the month after the sale|Note=Due because the revenue of the first 45 days, divided by 45 and multiplied by 365, is more than $400,000.|Period=year|Rule=HomelessTaxOnSale|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|oneStatus|foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 0|0||||Shown=assumption|Label=The homeless and domestic violence tax uses one status for the whole year. If yours changed on February 1, January still follows the old one.|Period=year
step|mayStop|foodSales != 0 && place == 0 && inHotel == 0 && servesAlcohol == 1 && opened == 1|0||||Shown=assumption|Label=A new place whose projected revenue is $400,000 or less stops collecting the homeless and domestic violence tax after 45 days and tells the county within 20 days.|Period=year
step|foodMiamiBeach|foodSales != 0 && place == 1|(call MiamiBeachResortTaxFood foodSales)||foodSales||Shown=tax|Label=Miami Beach resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=year|Rule=MiamiBeachResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodBalHarbour|foodSales != 0 && place == 2|(call BalHarbourResortTaxFood foodSales)||foodSales||Shown=tax|Label=Bal Harbour resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 20th of the month after the sale|Period=year|Rule=BalHarbourResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|foodSurfside|foodSales != 0 && place == 3|(call SurfsideResortTaxFood foodSales)||foodSales||Shown=tax|Label=Surfside resort tax on food and drink|Government=miami-dade|PaidBy=customer|Form=City resort tax return|Due=The 30th of the month after the sale|Period=year|Rule=SurfsideResortTaxFood|Settles=sale|PeriodLaw=s. 212.05, Fla. Stat. (2026)|Estimate=true
step|allSales||(+ (+ taxableGoods roomSales) foodSales)||||Shown=hidden|Period=year
step|salesOnTotal|allSales != 0|0||||Shown=assumption|Label=Sales taxes are computed on the year's total. Your returns add up tax charged on each receipt, so they can differ by some cents, and by more if you sell single items for over $5,000 (the county surtax stops there).|Period=year
step|noAllowance|allSales != 0|0||||Shown=assumption|Label=The collection allowance for filing sales tax returns on time is not subtracted.|Period=year
step|landOwned||(+ realProperty (max 0 realPropertySchools))||||Shown=hidden|Period=bill
step|owned||(+ landOwned equipment)||||Shown=hidden|Period=bill
step|row|owned != 0|area|0:37|||Shown=hidden|Period=bill
step|landSchoolValue|landOwned != 0|realPropertySchools|0:1000000000000|||Shown=hidden|Period=bill
step|landSchools|landOwned != 0|(call PropertyTaxSchools2026 landSchoolValue)||landSchoolValue||Shown=tax|Label=Property tax on land and buildings: schools|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxSchools2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|landCounty|landOwned != 0|(call PropertyTaxCounty2026 realProperty row)||realProperty||Shown=tax|Label=Property tax on land and buildings: county|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxCounty2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|landCity|landOwned != 0|(call PropertyTaxCity2026 realProperty row)||realProperty||Shown=tax|Label=Property tax on land and buildings: city or unincorporated area|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxCity2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
step|landRegional|landOwned != 0|(call PropertyTaxRegional2026 realProperty)||realProperty||Shown=tax|Label=Property tax on land and buildings: regional districts|Government=miami-dade|PaidBy=business|Form=Tax bill from the Tax Collector|Due=From November 1; late on April 1|Period=bill|Rule=PropertyTaxRegional2026|Settles=bill|PeriodLaw=s. 192.042(1), Fla. Stat. (2026)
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
step|fraction|entity == 2|(call FloridaApportionmentFraction salesFl salesAll propertyFl propertyAll payrollFl payrollAll 0 0 0)||||Shown=hidden|Period=year|Rule=FloridaApportionmentFraction|Settles=year|PeriodLaw=s. 220.11(1), Fla. Stat. (2026)
step|floridaCorporate|entity == 2|(call FloridaCorporateIncomeTax profit fraction 0 0 0)||profit||Shown=tax|Label=Florida corporate income tax|Government=florida|PaidBy=business|Form=Form F-1120|Due=May 3, 2027|Note=Computed first, because the federal tax allows a deduction for it.|Period=year|Rule=FloridaCorporateIncomeTax|Settles=year|PeriodLaw=s. 220.11(1), Fla. Stat. (2026)
step|lessFlorida|entity == 2|(- 0 floridaCorporate)||||Shown=income|Label=Florida corporate income tax|Note=Deductible for the federal tax, but not for Florida's own.|Period=year
step|federalTaxable|entity == 2|(- profit floridaCorporate)||||Shown=result|Label=Federal taxable income|Period=year
step|federalCorporate|entity == 2|(call FederalCorporateTaxAfterFlorida profit fraction 0 0 0 0 0)||profit||Shown=tax|Label=Federal corporate income tax|Government=federal|PaidBy=business|Form=Form 1120|Due=April 15, 2027|Note=Estimated payments are due on April 15, June 15, September 15 and December 15, 2026.|Period=year|Rule=FederalCorporateTaxAfterFlorida|Settles=year|PeriodLaw=IRC 11(a)
step|lessFederal|entity == 2|(- 0 federalCorporate)||||Shown=income|Label=Federal corporate income tax|Period=year
step|afterTaxes|entity == 2|(- (- profit floridaCorporate) federalCorporate)||||Shown=result|Label=Profit after income taxes|Period=year
step|noMinimumTax|entity == 2|0||||Shown=assumption|Label=You said that the corporation does not belong to a very large group, so the federal corporate minimum tax is not due. It applies to groups whose financial statement income averages more than $1,000,000,000 a year (IRC 55(b)(2), 59(k)(1)).|Period=year
step|onlyFlorida|entity == 2 && multiState == 0|0||||Shown=assumption|Label=The corporation does business only in Florida.|Period=year
step|noDividends|entity == 2|0||||Shown=assumption|Label=Dividends are not included. Owners pay their own tax on them.|Period=year
step|joint|ownerStatus == 1|1||||Shown=hidden|Period=year
step|gain|entity == 0|(max 0 profit)|0:10000000000|||Shown=hidden|Period=year
step|ownSelfEmployment|entity == 0|(call SelfEmploymentTax gain ownerWages)||gain||Shown=tax|Label=Self-employment tax|Government=federal|PaidBy=owner|Form=Schedule SE|Due=April 15, 2027|Note=Social Security and Medicare for the owner.|Period=year|Rule=SelfEmploymentTax|Settles=year|PeriodLaw=IRC 1401(a)
step|netEarnings|entity == 0|(call SelfEmploymentNetEarnings gain)||||Shown=hidden|Period=year|Rule=SelfEmploymentNetEarnings|Settles=year|PeriodLaw=IRC 1401(a)
step|ownAdditionalMedicare|entity <= 1|(call AdditionalMedicareLiability ownerWages netEarnings ownerStatus 0)||ownerWages||Shown=taxIfDue|Label=Additional Medicare Tax|Government=federal|PaidBy=owner|Form=Form 8959|Due=April 15, 2027|Note=On the owner's wages and business earnings together. Tax an employer already withheld counts as paid.|Period=year|Rule=AdditionalMedicareLiability|Settles=year|PeriodLaw=IRC 441(a)
step|lessSelfEmployment|entity == 0|(- 0 ownSelfEmployment)||||Shown=income|Label=Self-employment tax|Note=Half of it is deducted from the owner's income.|Period=year
step|sCorporation|entity == 1|0||||Shown=assumption|Label=The S corporation pays no income tax itself. One owner holds all shares, takes a reasonable salary (included in the payroll) and reports the profit on their own return.|Period=year
step|lossNotAllowed|entity <= 1|(call ExcessBusinessLoss (max 0 (- 0 profit)) 0 joint)||||Shown=incomeIfAny|Label=Loss that cannot be used this year|Note=Carried to later years.|Period=year|Rule=ExcessBusinessLoss|Settles=year|PeriodLaw=IRC 441(a)
step|ownerIncome|entity <= 1|(+ (+ profit lossNotAllowed) ownerOtherIncome)|-1000000000000:1000000000000|||Shown=hidden|Period=year
step|otherOwnerIncome|entity <= 1|ownerOtherIncome||||Shown=income|Label=Owner's other income|Period=year
step|beforeDeduction|entity <= 1|(call OwnerTaxableIncome ownerIncome ownSelfEmployment 0 ownerStatus 0 0 0 0 0)||||Shown=result|Label=Taxable income before the business income deduction|Note=After the standard deduction.|Period=year|Rule=OwnerTaxableIncome|Settles=year|PeriodLaw=IRC 441(a)
step|qualifiedSole|entity == 0|(call QualifiedBusinessIncome profit ownSelfEmployment 0 0 0)||||Shown=hidden|Period=year|Rule=QualifiedBusinessIncome|Settles=year|PeriodLaw=IRC 441(a)
step|qualifiedShare|entity == 1|(max 0 profit)||||Shown=hidden|Period=year
step|qualified|entity <= 1|(+ qualifiedSole qualifiedShare)|-25000000000:25000000000|||Shown=hidden|Period=year
step|wagesPaid|entity <= 1|totalWages|0:500000000000|||Shown=hidden|Period=year
step|businessDeduction|entity <= 1|(call QbiDeduction qualified wagesPaid 0 beforeDeduction 0 ownerStatus serviceBusiness 1 0 0)||||Shown=hidden|Period=year|Rule=QbiDeduction|Settles=year|PeriodLaw=IRC 441(a)
step|lessDeduction|entity <= 1|(- 0 businessDeduction)||||Shown=income|Label=Business income deduction|Note=Up to 20% of qualified business income.|Period=year
step|ownerTaxable|entity <= 1|(call OwnerTaxableIncome ownerIncome ownSelfEmployment businessDeduction ownerStatus 0 0 0 0 0)||||Shown=result|Label=Owner's taxable income|Period=year|Rule=OwnerTaxableIncome|Settles=year|PeriodLaw=IRC 441(a)
step|taxableWithout|entity <= 1|(call OwnerTaxableIncome ownerOtherIncome 0 0 ownerStatus 0 0 0 0 0)||||Shown=hidden|Period=year|Rule=OwnerTaxableIncome|Settles=year|PeriodLaw=IRC 441(a)
step|taxWithout|entity <= 1|(call IndividualIncomeTax taxableWithout ownerStatus)||||Shown=hidden|Period=year|Rule=IndividualIncomeTax|Settles=year|PeriodLaw=IRC 441(a)
step|ownIncomeTax|entity <= 1|(call IndividualIncomeTax ownerTaxable ownerStatus)||ownerTaxable||Shown=tax|Label=Owner's income tax|Government=federal|PaidBy=owner|Form=Form 1040|Due=April 15, 2027|Note=On the owner's whole return, including other income.|Period=year|Rule=IndividualIncomeTax|Settles=year|PeriodLaw=IRC 441(a)
step|ownIncomeTaxResult|entity <= 1|ownIncomeTax||||Shown=result|Label=Owner's income tax|Period=year
step|causedByBusiness|entity <= 1|(- ownIncomeTax taxWithout)||||Shown=income|Label=Part caused by this business|Note=The tax above less the tax the owner would pay without the business.|Period=year
step|noStateTax|entity <= 1|0||||Shown=assumption|Label=Florida has no personal income tax.|Period=year
step|simpleReturn|entity <= 1|0||||Shown=assumption|Label=The owner takes part in the business, uses the standard deduction, is under 65 and not blind, and is nobody's dependent. For a married owner who files separately, the spouse does not itemize. There are no capital gains, dependents or credits, and the alternative minimum tax is not checked.|Period=year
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
step|floridaTaxLastYear||(call FloridaCorporateIncomeTax incomeLastYear fraction 0 0 0)||||Shown=hidden|Period=year|Rule=FloridaCorporateIncomeTax|Settles=year|PeriodLaw=s. 220.11(1), Fla. Stat. (2026)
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
plan|FreelancerReturn|
input|grossReceipts|0|10000000000
input|expenses|0|10000000000
input|estimatedPayments|0|10000000000
input|healthPremiums|0|10000000000
input|sepContribution|0|10000000000
input|otherPeriod|0|2
input|notUsResident|0|2
input|married|0|2
input|otherStatus|0|2
input|dependent|0|2
input|ownDependents|0|2
input|relative|0|2
input|senior|0|2
input|blind|0|2
input|notSoleOwner|0|2
input|otherBusiness|0|2
input|notActive|0|2
input|ownWork|0|2
input|specialWork|0|2
input|formerEmployer|0|2
input|cooperative|0|2
input|lossesCarried|0|2
input|foreign|0|2
input|inventory|0|2
input|specialIncome|0|2
input|receiptsWrong|0|2
input|refunds|0|2
input|expensesWrong|0|2
input|expensesBarred|0|2
input|expensesMissing|0|2
input|ownCosts|0|2
input|paymentsWrong|0|2
input|extensionPayment|0|2
input|wages|0|2
input|investments|0|2
input|otherIncome|0|2
input|scheduleK1|0|2
input|healthEmployer|0|2
input|healthFormer|0|2
input|healthPaid|0|2
input|healthPolicy|0|2
input|healthOthers|0|2
input|healthKind|0|2
input|longTermCare|0|2
input|healthYear|0|2
input|healthRefund|0|2
input|sepAgreement|0|2
input|sepAccount|0|2
input|sepLowRate|0|2
input|sepMoney|0|2
input|sepReturned|0|2
input|sepStaff|0|2
input|sepRoth|0|2
input|sepSpecial|0|2
input|sepLate|0|2
input|sepOtherYear|0|2
input|itemizes|0|2
input|charity|0|2
input|marketplace|0|2
input|retirement|0|2
input|personalIra|0|2
input|sepCarried|0|2
input|otherAdjustments|0|2
input|tips|0|2
input|overtime|0|2
input|carLoan|0|2
input|credits|0|2
input|otherTaxes|0|2
input|latePenalty|0|2
input|minimumTaxItems|0|2
input|withheld|0|2
step|askOtherPeriod||otherPeriod|1:1|||Shown=hidden|Period=year
step|askNotUsResident||notUsResident|1:1|||Shown=hidden|Period=year
step|askMarried||married|1:1|||Shown=hidden|Period=year
step|askOtherStatus||otherStatus|1:1|||Shown=hidden|Period=year
step|askDependent||dependent|1:1|||Shown=hidden|Period=year
step|askOwnDependents||ownDependents|1:1|||Shown=hidden|Period=year
step|askRelative||relative|1:1|||Shown=hidden|Period=year
step|askSenior||senior|1:1|||Shown=hidden|Period=year
step|askBlind||blind|1:1|||Shown=hidden|Period=year
step|askNotSoleOwner||notSoleOwner|1:1|||Shown=hidden|Period=year
step|askOtherBusiness||otherBusiness|1:1|||Shown=hidden|Period=year
step|askNotActive||notActive|1:1|||Shown=hidden|Period=year
step|askOwnWork||ownWork|1:1|||Shown=hidden|Period=year
step|askSpecialWork||specialWork|1:1|||Shown=hidden|Period=year
step|askFormerEmployer||formerEmployer|1:1|||Shown=hidden|Period=year
step|askCooperative||cooperative|1:1|||Shown=hidden|Period=year
step|askLossesCarried||lossesCarried|1:1|||Shown=hidden|Period=year
step|askForeign||foreign|1:1|||Shown=hidden|Period=year
step|askInventory||inventory|1:1|||Shown=hidden|Period=year
step|askSpecialIncome||specialIncome|1:1|||Shown=hidden|Period=year
step|askReceiptsWrong||receiptsWrong|1:1|||Shown=hidden|Period=year
step|askRefunds||refunds|1:1|||Shown=hidden|Period=year
step|askExpensesWrong||expensesWrong|1:1|||Shown=hidden|Period=year
step|askExpensesBarred||expensesBarred|1:1|||Shown=hidden|Period=year
step|askExpensesMissing||expensesMissing|1:1|||Shown=hidden|Period=year
step|askOwnCosts||ownCosts|1:1|||Shown=hidden|Period=year
step|askPaymentsWrong||paymentsWrong|1:1|||Shown=hidden|Period=year
step|askExtensionPayment||extensionPayment|1:1|||Shown=hidden|Period=year
step|askWages||wages|1:1|||Shown=hidden|Period=year
step|askInvestments||investments|1:1|||Shown=hidden|Period=year
step|askOtherIncome||otherIncome|1:1|||Shown=hidden|Period=year
step|askScheduleK1||scheduleK1|1:1|||Shown=hidden|Period=year
step|askHealthEmployer||healthEmployer|1:1|||Shown=hidden|Period=year
step|askHealthFormer||healthFormer|1:1|||Shown=hidden|Period=year
step|askHealthPaid||healthPaid|1:1|||Shown=hidden|Period=year
step|askHealthPolicy||healthPolicy|1:1|||Shown=hidden|Period=year
step|askHealthOthers||healthOthers|1:1|||Shown=hidden|Period=year
step|askHealthKind||healthKind|1:1|||Shown=hidden|Period=year
step|askLongTermCare||longTermCare|1:1|||Shown=hidden|Period=year
step|askHealthYear||healthYear|1:1|||Shown=hidden|Period=year
step|askHealthRefund||healthRefund|1:1|||Shown=hidden|Period=year
step|askSepAgreement||sepAgreement|1:1|||Shown=hidden|Period=year
step|askSepAccount||sepAccount|1:1|||Shown=hidden|Period=year
step|askSepLowRate||sepLowRate|1:1|||Shown=hidden|Period=year
step|askSepMoney||sepMoney|1:1|||Shown=hidden|Period=year
step|askSepReturned||sepReturned|1:1|||Shown=hidden|Period=year
step|askSepStaff||sepStaff|1:1|||Shown=hidden|Period=year
step|askSepRoth||sepRoth|1:1|||Shown=hidden|Period=year
step|askSepSpecial||sepSpecial|1:1|||Shown=hidden|Period=year
step|askSepLate||sepLate|1:1|||Shown=hidden|Period=year
step|askSepOtherYear||sepOtherYear|1:1|||Shown=hidden|Period=year
step|askItemizes||itemizes|1:1|||Shown=hidden|Period=year
step|askCharity||charity|1:1|||Shown=hidden|Period=year
step|askMarketplace||marketplace|1:1|||Shown=hidden|Period=year
step|askRetirement||retirement|1:1|||Shown=hidden|Period=year
step|askPersonalIra||personalIra|1:1|||Shown=hidden|Period=year
step|askSepCarried||sepCarried|1:1|||Shown=hidden|Period=year
step|askOtherAdjustments||otherAdjustments|1:1|||Shown=hidden|Period=year
step|askTips||tips|1:1|||Shown=hidden|Period=year
step|askOvertime||overtime|1:1|||Shown=hidden|Period=year
step|askCarLoan||carLoan|1:1|||Shown=hidden|Period=year
step|askCredits||credits|1:1|||Shown=hidden|Period=year
step|askOtherTaxes||otherTaxes|1:1|||Shown=hidden|Period=year
step|askLatePenalty||latePenalty|1:1|||Shown=hidden|Period=year
step|askMinimumTaxItems||minimumTaxItems|1:1|||Shown=hidden|Period=year
step|askWithheld||withheld|1:1|||Shown=hidden|Period=year
step|receiptsLine||(call WholeDollars grossReceipts)||||Shown=income|Label=Gross receipts|Form=Schedule C, line 1|Note=Your total, rounded to whole dollars.|Period=year|Rule=WholeDollars|Settles=year|PeriodLaw=IRC 441(a)
step|expensesLine||(call WholeDollars expenses)||||Shown=income|Label=Expenses, home office and cost of goods|Form=Schedule C, lines 28 and 30, and cost of goods|Note=Your total, rounded to whole dollars.|Period=year|Rule=WholeDollars|Settles=year|PeriodLaw=IRC 441(a)
step|netProfit||(- receiptsLine expensesLine)|100:10000000000|||Shown=result|Label=Net profit|Form=Schedule C, line 31|Note=Gross receipts less expenses.|Period=year
step|netEarnings||(call ScheduleSeNetEarnings netProfit)||||Shown=income|Label=Net earnings from self-employment|Form=Schedule SE, line 6|Note=92.35% of the net profit.|Period=year|Rule=ScheduleSeNetEarnings|Settles=year|PeriodLaw=IRC 1401(a)
step|socialSecurityPart||(call ScheduleSeSocialSecurity netEarnings 0)||||Shown=income|Label=Social Security part|Form=Schedule SE, line 10|Note=12.4% of net earnings, up to $184,500 of them.|Period=year|Rule=ScheduleSeSocialSecurity|Settles=year|PeriodLaw=IRC 1401(a)
step|medicarePart||(call ScheduleSeMedicare netEarnings)||||Shown=income|Label=Medicare part|Form=Schedule SE, line 11|Note=2.9% of net earnings.|Period=year|Rule=ScheduleSeMedicare|Settles=year|PeriodLaw=IRC 1401(a)
step|selfEmployment||(+ socialSecurityPart medicarePart)||||Shown=result|Label=Self-employment tax|Form=Schedule SE, line 12|Note=The two parts added.|Period=year
step|halfSelfEmployment||(call ScheduleSeDeduction selfEmployment)||||Shown=income|Label=Deductible half of self-employment tax|Form=Schedule SE, line 13; Schedule 1, line 15|Note=Half of the self-employment tax.|Period=year|Rule=ScheduleSeDeduction|Settles=year|PeriodLaw=IRC 441(a)
step|earnedIncome||(- netProfit halfSelfEmployment)|0:10000000000|||Shown=income|Label=Earned income before the deductions|Form=Pub. 560 worksheet, step 3; Form 7206, line 8|Note=Net profit less the deductible half of self-employment tax. Self-employment tax itself does not change with a SEP or with health insurance.|Period=year
step|sepLimit||(call SepDeductionLimit earnedIncome)||||Shown=income|Label=Most that the law allows into a SEP|Form=Pub. 560 worksheet, step 21|Note=20% of earned income, at most $72,000. This is 25% of what is left after a contribution of that size. It is the limit of the law; an agreement can set a lower one. This line is rounded, and the exact limit can be up to 50 cents lower.|Period=year|Rule=SepDeductionLimit|Settles=year|PeriodLaw=IRC 441(a)
step|sepLine||(call WholeDollars sepContribution)||||Shown=income|Label=SEP contribution|Form=Schedule 1, line 16; Form 7206, line 9|Note=Your total, rounded to whole dollars. The limit is checked before rounding, and more than the limit is refused.|Period=year|Rule=WholeDollars|Settles=year|PeriodLaw=IRC 441(a)
step|sepAboveLimit||(call SepExcess sepContribution earnedIncome)|0:0|||Shown=hidden|Period=year|Rule=SepExcess|Settles=year|PeriodLaw=IRC 441(a)
step|premiumsLine||(call WholeDollars healthPremiums)||||Shown=income|Label=Health insurance premiums|Form=Form 7206, line 3|Note=Your total, rounded to whole dollars.|Period=year|Rule=WholeDollars|Settles=year|PeriodLaw=IRC 441(a)
step|healthLine||(call Form7206Deduction premiumsLine earnedIncome sepLine)||||Shown=income|Label=Self-employed health insurance deduction|Form=Form 7206, line 14; Schedule 1, line 17|Note=The smaller of the premiums and the earned income after the SEP.|Period=year|Rule=Form7206Deduction|Settles=year|PeriodLaw=IRC 441(a)
step|adjustments||(+ (+ halfSelfEmployment sepLine) healthLine)||||Shown=income|Label=Adjustments to income|Form=Schedule 1, line 26; Form 1040, line 10|Note=Half of self-employment tax, the SEP contribution and the health insurance deduction added.|Period=year
step|adjustedIncome||(- netProfit adjustments)|0:10000000000|||Shown=result|Label=Adjusted gross income|Form=Form 1040, line 11a|Note=Net profit less the adjustments.|Period=year
step|creditPossible||(call EarnedIncomeCreditPossible adjustedIncome earnedIncome)|0:0|||Shown=hidden|Period=year|Rule=EarnedIncomeCreditPossible|Settles=year|PeriodLaw=IRC 441(a)
step|standardAmount||(call StandardDeduction 0 0 0 0 0)||||Shown=income|Label=Standard deduction|Form=Form 1040, line 12e|Note=The amount for a single person under 65.|Period=year|Rule=StandardDeduction|Settles=year|PeriodLaw=IRC 441(a)
step|taxableBefore||(max 0 (- adjustedIncome standardAmount))||||Shown=income|Label=Taxable income before the business income deduction|Form=Form 8995, line 13|Note=Adjusted gross income less the standard deduction (line 11, which can be negative), less net capital gain (line 12, zero here), not below zero.|Period=year
step|simpleForm||(call Form8995Allowed taxableBefore 0)|1:1|||Shown=hidden|Period=year|Rule=Form8995Allowed|Settles=year|PeriodLaw=IRC 441(a)
step|businessIncome||(call Form8995BusinessIncome netProfit halfSelfEmployment sepLine healthLine)||||Shown=income|Label=Qualified business income|Form=Form 8995, lines 2 and 4|Note=Net profit less the deductible half of self-employment tax, the SEP contribution and the health insurance deduction. All three belong to the business.|Period=year|Rule=Form8995BusinessIncome|Settles=year|PeriodLaw=IRC 441(a)
step|fifthOfBusiness||(call Form8995TwentyPercent businessIncome)||||Shown=income|Label=20% of business income|Form=Form 8995, line 5|Note=A fifth of qualified business income.|Period=year|Rule=Form8995TwentyPercent|Settles=year|PeriodLaw=IRC 441(a)
step|fifthOfTaxable||(call Form8995TwentyPercent taxableBefore)||||Shown=income|Label=20% of taxable income|Form=Form 8995, line 14|Note=A fifth of taxable income before the deduction. The deduction cannot be more, except for the minimum.|Period=year|Rule=Form8995TwentyPercent|Settles=year|PeriodLaw=IRC 441(a)
step|smallestDeduction||(call Form8995Minimum businessIncome)||||Shown=income|Label=Minimum deduction|Form=Form 8995, line 16|Note=$400 for an active business with at least $1,000 of business income.|Period=year|Rule=Form8995Minimum|Settles=year|PeriodLaw=IRC 441(a)
step|businessDeduction||(max (min fifthOfBusiness fifthOfTaxable) smallestDeduction)||||Shown=result|Label=Business income deduction|Form=Form 8995, line 17; Form 1040, line 13b|Note=The smaller of the two fifths, but at least the minimum.|Period=year
step|taxableAmount||(max 0 (- adjustedIncome (+ standardAmount businessDeduction)))||||Shown=result|Label=Taxable income|Form=Form 1040, line 15|Note=Adjusted gross income less the standard deduction and the business income deduction, not below zero.|Period=year
step|taxLine||(call Form1040Tax taxableAmount 0)||||Shown=income|Label=Income tax|Form=Form 1040, line 16|Note=From the 2026 Tax Table below $100,000, from the Tax Computation Worksheet above.|Period=year|Rule=Form1040Tax|Settles=year|PeriodLaw=IRC 441(a)
step|minimumTax||(call IndividualAlternativeMinimumTax (+ taxableAmount standardAmount) taxLine 0 0)|0:0|||Shown=hidden|Period=year|Rule=IndividualAlternativeMinimumTax|Settles=year|PeriodLaw=IRC 441(a)
step|additionalMedicare||(call Form8959SelfEmployment netEarnings)||||Shown=income|Label=Additional Medicare Tax|Form=Form 8959, line 18; Schedule 2, line 11|Note=0.9% of net earnings above $200,000.|Period=year|Rule=Form8959SelfEmployment|Settles=year|PeriodLaw=IRC 441(a)
step|otherTaxesLine||(+ selfEmployment additionalMedicare)||||Shown=income|Label=Self-employment and additional Medicare tax|Form=Schedule 2, line 21; Form 1040, line 23|Note=The two taxes added.|Period=year
step|totalTax||(+ taxLine otherTaxesLine)|||TotalTax|Shown=result|Label=Total tax|Form=Form 1040, line 24a|Note=Income tax and the other taxes added.|Period=year
step|paymentsLine||(call WholeDollars estimatedPayments)||||Shown=income|Label=Estimated tax payments|Form=Form 1040, line 26|Note=Your total, rounded to whole dollars.|Period=year|Rule=WholeDollars|Settles=year|PeriodLaw=IRC 441(a)
step|overpaid||(max 0 (- paymentsLine totalTax))|||Overpaid|Shown=result|Label=Overpaid|Form=Form 1040, line 34|Note=Payments less total tax, if that is more than zero.|Period=year
step|balanceDue||(max 0 (- totalTax paymentsLine))|||BalanceDue|Shown=result|Label=Amount you owe|Form=Form 1040, line 37|Note=Total tax less payments, if that is more than zero.|Period=year
step|expensesDeductible||0||||Shown=assumption|Label=The receipts are all of the business's income for 2026, and no customer got money back. The expenses are deductible in 2026 and within the limits for meals, vehicles, a home office and equipment.|Period=year
step|ownBusiness||0||||Shown=assumption|Label=Your customers treat you as an independent business, and rightly so: you are not their employee.|Period=year
step|ownPayments||0||||Shown=assumption|Label=The payments are your own estimated tax for 2026, with any overpayment from 2025 that was applied to it.|Period=year
step|noPenalty||0||||Shown=assumption|Label=The penalty for paying too little estimated tax during the year (Form 1040, line 38) is not worked out.|Period=year
step|federalOnly||0||||Shown=assumption|Label=State and local taxes are not included.|Period=year
step|roundedLines||0||||Shown=assumption|Label=Every line is rounded to whole dollars. The instructions for Form 1040 allow this, but do not demand it. A return with cents can differ by a few dollars.|Period=year
