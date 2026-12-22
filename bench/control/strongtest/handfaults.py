#!/usr/bin/env python3
"""Faults written by hand that bench/mutation/gomut does not plant: wrong ways to round, and misreadings of the law.

usage: python3 bench/control/strongtest/handfaults.py   (from the root of the repository, about two minutes)

Each fault is put into stronga or strongb through an overlay of the go command, so no file is changed. Then the tests of that package run.
"""
import json, os, re, subprocess, tempfile
ROOT=os.getcwd()
A,B='stronga','strongb'
RA='''	hi, lo := bits.Mul64(uint64(a), uint64(b))
	q, r := bits.Div64(hi, lo, uint64(d)) // panics if the quotient overflows
	if r >= uint64(d)-r {
		q++
	}
	return int64(q)'''
RB='''	q, r := num/den, num%den
	if r >= den-r {
		q++
	}
	return q'''
def both(name,a,b):
    return [(name,A,'arith.go',RA,RA.replace('if r >= uint64(d)-r {',a)),(name,B,'round.go',RB,RB.replace('if r >= den-r {',b))]
F=[]
F+=both('cut off','if r > uint64(d) {','if r > den {')
F+=both('always up','if r > 0 {','if r > 0 {')
F+=both('half to even','if r > uint64(d)-r || r == uint64(d)-r && q%2 == 1 {','if r > den-r || r == den-r && q%2 == 1 {')
F+=both('half down','if r > uint64(d)-r {','if r > den-r {')
F+=both('half to odd','if r > uint64(d)-r || r == uint64(d)-r && q%2 == 0 {','if r > den-r || r == den-r && q%2 == 0 {')
F+=both('tenths of a cent first','if t := new(big.Int).Div(new(big.Int).Add(new(big.Int).Mul(new(big.Int).SetUint64(r), big.NewInt(20)), new(big.Int).SetUint64(uint64(d))), new(big.Int).SetUint64(2*uint64(d))); t.Int64() >= 5 {',
 'if t := new(big.Int).Div(new(big.Int).Add(new(big.Int).Mul(big.NewInt(r), big.NewInt(20)), big.NewInt(den)), big.NewInt(2*den)); t.Int64() >= 5 {')
def one(name,p,f,a,b): F.append((name,p,f,a,b))
one('supplemental: parts rounded apart',A,'federal.go','mulDivHalfUp(under*22+(payment-under)*37, 1, 100)','mulDivHalfUp(under, 22, 100) + mulDivHalfUp(payment-under, 37, 100)')
one('supplemental: parts rounded apart',B,'federal.go','divHalfUp(over*37+(payment-over)*22, 100)','divHalfUp(over*37, 100) + divHalfUp((payment-over)*22, 100)')
one('self-employment: parts rounded apart',A,'federal.go','mulDivHalfUp(earnings*29+socialSecurity*124, 1, 1000*scale)','mulDivHalfUp(earnings, 29, 1000*scale) + mulDivHalfUp(socialSecurity, 124, 1000*scale)')
one('self-employment: parts rounded apart',B,'federal.go','divHalfUp(min(net, room)*124+net*29, 1000*unit)','divHalfUp(min(net, room)*124, 1000*unit) + divHalfUp(net*29, 1000*unit)')
one('self-employment: net earnings rounded to cents first',A,'federal.go','earnings := netProfit * 9_235','earnings := mulDivHalfUp(netProfit, 9_235, scale) * scale')
one('self-employment: net earnings rounded to cents first',B,'federal.go','net := netProfit * 9235','net := divHalfUp(netProfit*9235, unit) * unit')
one('self-employment: minimum tested on the profit',A,'federal.go','if earnings < 400_00*scale {','if netProfit < 400_00 {')
one('self-employment: minimum tested on the profit',B,'federal.go','if net < selfEmploymentMinimum*unit {','if netProfit < selfEmploymentMinimum {')
one('sales tax: two roundings',B,'florida.go','divHalfUp(taxable*6+min(taxable, surtaxItemLimit), 100)','divHalfUp(taxable*6, 100) + divHalfUp(min(taxable, surtaxItemLimit), 100)')
one('sales tax: third decimal rounded, not cut',A,'florida.go','mills := (taxable*6 + surtaxBase*1) / 10','mills := (taxable*6 + surtaxBase*1 + 5) / 10')
one('sales tax: no limit on the surtax',A,'florida.go','min(taxable, 5_000_00)','taxable')
one('sales tax: limit on the state tax too',B,'florida.go','taxable*6+min(taxable, surtaxItemLimit)','min(taxable, surtaxItemLimit)*7')
one('corporate: apportioned income rounded to cents',B,'florida.go','	net.Sub(net,','	net = new(big.Int).Mul(new(big.Int).Div(net, big.NewInt(million)), big.NewInt(million))\n	net.Sub(net,')
one('corporate: exemption apportioned',A,'florida.go','net := adjustedFederalIncome*fractionMillionths - 50_000_00*million','net := (adjustedFederalIncome - 50_000_00)*fractionMillionths')
one('apportionment: not rounded in between',A,'florida.go','''			ratio := mulDivHalfUp(f.florida, million, f.everywhere)
			fraction += mulDivHalfUp(ratio, f.weight, totalWeight)''','''			fraction += mulDivHalfUp(f.florida, million*f.weight/totalWeight, f.everywhere)''')
one('apportionment: a missing factor counts as zero',B,'florida.go','sales, payroll = 8, 4','sales, payroll = 6, 3')
one('withholding: the tax per period rounded before the credit',A,'federal.go','return mulDivHalfUp(scaled, 1, 100*periodsPerYear) + extra','return max(0, mulDivHalfUp(scaled+dependents*100, 1, 100*periodsPerYear)-mulDivHalfUp(dependents, 1, periodsPerYear)) + extra')
one('withholding: Step 2 table with line 1g',B,'federal.go','table, line1g = withholdingStep2[status], 0','table = withholdingStep2[status]')
one('withholding: extra amount taken once a year',B,'federal.go','100*periodsPerYear) + extra','100*periodsPerYear) + extra/periodsPerYear')
one('withholding: head of household uses the single table',A,'federal.go','table := withholdingStandard[status]','table := withholdingStandard[status%2]')
one('income tax: separate filers use the single table',B,'federal.go','incomeTaxSchedules[status]','incomeTaxSchedules[status%3]')
one('Additional Medicare: on all wages once over',A,'federal.go','over := wages - roomUnder(additionalMedicareFloor, ytdWages, wages)','over := wages\n	if ytdWages+wages <= additionalMedicareFloor {\n		over = 0\n	}')
one('4980H: monthly amount rounded first',A,'federal.go','mulDivHalfUp(max(0, fullTimeEmployees-30), 3_340_00, 12)','max(0, fullTimeEmployees-30) * 278_33')
one('4980H: monthly amount rounded first',B,'federal.go','divHalfUp(max(0, fullTimeEmployees-30)*3_340_00, 12)','max(0, fullTimeEmployees-30) * 278_33')
one('deed: tax in proportion, not by $100 units',B,'florida.go','divCeil(consideration, stampUnit) * perUnit','divHalfUp(consideration*perUnit, stampUnit)')
one('note: maximum of the units, not of the tax',A,'florida.go','min(hundreds(debt)*35, 2_450_00)','min(hundreds(debt), 2_450_00)*35')
one('lodging: one rounding',A,'miamidade.go','return tourist + sports + convention','_, _ = tourist, sports\n		return mulDivHalfUp(rent, 6, 100)')
one('lodging: Miami Beach pays all',B,'miamidade.go','case placeElsewhere:\n		return tourist + sports + convention\n	case placeMiamiBeach:\n		return convention','case placeElsewhere, placeMiamiBeach:\n		return tourist + sports + convention')
one('property: one rounding',A,'miamidade.go','		total += mulDivHalfUp(taxableValue, m.rate, 10_000*1000)\n	}\n	return total','		total += m.rate\n	}\n	return mulDivHalfUp(taxableValue, total, 10_000*1000)')
one('property: two neighbouring levies exchanged with one unit',B,'miamidade.go','{"library", 2812},\n	{"Children\'s Trust", 4638}','{"library", 2813},\n	{"Children\'s Trust", 4637}')
one('corporate: a product that passes 64 bits',A,'federal.go','mulDivHalfUp(max(0, taxableIncome), 21, 100)','max(0, taxableIncome*21*1_000_000/100_000_000)')
g=re.compile(r'^    --- FAIL: TestStrong/(\w+) ',re.M)
miss=0
for name,p,f,a,b in F:
    path=f'{ROOT}/bench/control/{p}/{f}'; s=open(path).read()
    assert s.count(a)==1,(name,p,s.count(a))
    s=s.replace(a,b)
    if 'big.' in s and '"math/big"' not in s:
        s=s.replace('import "math/bits"','import (\n	"math/big"\n	"math/bits"\n)') if 'import "math/bits"' in s else s.replace(f'package {p}\n',f'package {p}\n\nimport "math/big"\n',1)
    with tempfile.TemporaryDirectory() as d:
        open(d+'/x.go','w').write(s); json.dump({'Replace':{path:d+'/x.go'}},open(d+'/o.json','w'))
        r=subprocess.run(['go','test','-count=1','-vet=off','-overlay',d+'/o.json','./bench/control/'+p],capture_output=True,text=True,timeout=170)
    out=r.stdout+r.stderr
    if 'build failed' in out: print('BUILD',name,p,out[:600]); continue
    if r.returncode==0: miss+=1
    print('MISSED' if r.returncode==0 else 'caught',p,'|',name,'|',' '.join(g.findall(out)) or ('panic' if 'panic' in out else ''))
print(len(F),'faults,',miss,'missed')
