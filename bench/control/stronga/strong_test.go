package stronga

import (
	"testing"

	"github.com/monstercameron/provenue/bench/control/strongtest"
)

// TestStrong runs the shared suite of bench/control/strongtest on this package.
func TestStrong(t *testing.T) {
	strongtest.Run(t, strongtest.Package{
		FederalWithholding:         FederalWithholding,
		SocialSecurityEmployee:     SocialSecurityEmployee,
		MedicareEmployee:           MedicareEmployee,
		AdditionalMedicareWithheld: AdditionalMedicareWithheld,
		SupplementalWithheld:       SupplementalWithheld,
		FUTAEmployer:               FUTAEmployer,
		SelfEmploymentTax:          SelfEmploymentTax,
		CorporateIncomeTax:         CorporateIncomeTax,
		IndividualIncomeTax:        IndividualIncomeTax,
		ACAPaymentA:                ACAPaymentA,
		FloridaSalesTax:            FloridaSalesTax,
		FloridaCorporateTax:        FloridaCorporateTax,
		FloridaApportionment:       FloridaApportionment,
		FloridaReemployment:        FloridaReemployment,
		DeedTaxMiamiDade:           DeedTaxMiamiDade,
		FloridaNoteStampTax:        FloridaNoteStampTax,
		MiamiDadeLodgingTaxes:      MiamiDadeLodgingTaxes,
		PropertyTaxUnincorporated:  PropertyTaxUnincorporated,
		NoFactors:                  1_000_000, // NOTES.md of the first version: a business with no factors anywhere is not doing business outside Florida.
	})
}
