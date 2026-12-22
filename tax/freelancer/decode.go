package freelancer

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
)

// UnmarshalJSON reads a request without filling in anything. Whatever is missing, null, given twice, unknown or of the wrong kind becomes a refusal of Run
// and never a zero or a no. A null answer counts as no answer.
func (r *Request) UnmarshalJSON(data []byte) error {
	*r = Request{Answers: map[string]bool{}}
	bad := func(field, format string, args ...any) {
		r.problems = append(r.problems, invalid(field, fmt.Sprintf(format, args...)))
	}
	seen := map[string]bool{}
	amount := func(name string, raw json.RawMessage, to *int64) {
		if err := json.Unmarshal(raw, to); err != nil || isNull(raw) {
			bad(name, "This must be a whole number of cents.")
		}
	}
	err := members(data, func(name string, raw json.RawMessage) error {
		if seen[name] {
			bad(name, "This is given twice.")
			return nil
		}
		seen[name] = true
		switch name {
		case "version":
			if json.Unmarshal(raw, &r.Version) != nil || isNull(raw) {
				bad(name, "This must be a text.")
			}
		case "taxYear":
			if json.Unmarshal(raw, &r.TaxYear) != nil {
				bad(name, "This must be a year.")
			}
		case "grossReceiptsCents":
			amount(name, raw, &r.GrossReceipts)
		case "expensesCents":
			amount(name, raw, &r.Expenses)
		case "estimatedPaymentsCents":
			amount(name, raw, &r.EstimatedPayments)
		case "healthPremiumsCents":
			amount(name, raw, &r.HealthPremiums)
		case "sepContributionCents":
			amount(name, raw, &r.SepContribution)
		case "answers":
			if isNull(raw) {
				return nil
			}
			given := map[string]bool{}
			return members(raw, func(id string, raw json.RawMessage) error {
				if given[id] {
					bad(id, "This question is answered twice.")
					return nil
				}
				given[id] = true
				var yes bool
				if isNull(raw) {
					return nil
				}
				if json.Unmarshal(raw, &yes) != nil {
					bad(id, "The answer must be true or false.")
					return nil
				}
				r.Answers[id] = yes
				return nil
			})
		default:
			bad(name, "There is no input with this name in this version.")
		}
		return nil
	})
	for _, name := range []string{"grossReceiptsCents", "expensesCents", "estimatedPaymentsCents", "healthPremiumsCents", "sepContributionCents"} {
		if !seen[name] {
			bad(name, "This amount is missing. Send 0 if there was none.")
		}
	}
	return err
}

func isNull(raw json.RawMessage) bool { return string(bytes.TrimSpace(raw)) == "null" }

// members calls f for every member of a JSON object, in order and with repetitions, which a map would hide.
func members(data []byte, f func(name string, raw json.RawMessage) error) error {
	d := json.NewDecoder(bytes.NewReader(data))
	if t, err := d.Token(); err != nil {
		return err
	} else if t != json.Delim('{') {
		return errors.New("a JSON object was expected")
	}
	for d.More() {
		t, err := d.Token()
		if err != nil {
			return err
		}
		var raw json.RawMessage
		if err := d.Decode(&raw); err != nil {
			return err
		}
		if err := f(t.(string), raw); err != nil {
			return err
		}
	}
	if _, err := d.Token(); err != nil {
		return err
	}
	if _, err := d.Token(); err != io.EOF {
		return errors.New("there is more after the JSON object")
	}
	return nil
}
