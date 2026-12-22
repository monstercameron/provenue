package tax

import (
	"bytes"
	"encoding/json"
	"fmt"
)

// The inputs refuse JSON with a member that they do not know, because a misspelled or unsupported fact would otherwise be left out without a word.

func strict(data []byte, into any) error {
	d := json.NewDecoder(bytes.NewReader(data))
	d.DisallowUnknownFields()
	if err := d.Decode(into); err != nil {
		return fmt.Errorf("tax: %w", err)
	}
	return nil
}

// UnmarshalJSON reads the input and refuses members that it does not know.
func (in *PaycheckInput) UnmarshalJSON(data []byte) error {
	type plain PaycheckInput
	return strict(data, (*plain)(in))
}

// UnmarshalJSON reads the input and refuses members that it does not know.
func (in *SaleInput) UnmarshalJSON(data []byte) error {
	type plain SaleInput
	return strict(data, (*plain)(in))
}

// UnmarshalJSON reads the input and refuses members that it does not know.
func (in *ClosingInput) UnmarshalJSON(data []byte) error {
	type plain ClosingInput
	return strict(data, (*plain)(in))
}

// UnmarshalJSON reads the input and refuses members that it does not know.
func (in *YearInput) UnmarshalJSON(data []byte) error {
	type plain YearInput
	return strict(data, (*plain)(in))
}
