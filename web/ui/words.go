package ui

import (
	"github.com/monstercameron/provenue/tax"
)

// governments in the order they are always shown.
var governments = []tax.Government{tax.Federal, tax.Florida, tax.MiamiDade}

// govTitle names a government. The kernel also has rules that combine several governments.
func govTitle(g string) string {
	switch tax.Government(g) {
	case tax.Federal:
		return "United States"
	case tax.Florida:
		return "Florida"
	case tax.MiamiDade:
		return "Miami-Dade County"
	case "combined":
		return "Several governments together"
	}
	return g
}

// paidBy says whose money pays a line.
func paidBy(p tax.Party) string {
	switch p {
	case tax.Business:
		return "Paid by the business"
	case tax.Employee:
		return "Taken from the employee's pay"
	case tax.Customer:
		return "Collected from the customer"
	case tax.Owner:
		return "Paid by the owner"
	case tax.Seller:
		return "Kept back from the seller"
	}
	return string(p)
}
