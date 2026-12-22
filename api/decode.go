//go:build !js || goexperiment.jsonv2

// The portal sends requests and decodes responses. Its size-optimized JS
// build omits JSON v2. The native server always requires strict decoding.
package api

import "encoding/json/v2"

// UnmarshalJSON refuses duplicate object keys and unknown fields in rule evaluations.
func (r *EvalRequest) UnmarshalJSON(data []byte) error {
	type request EvalRequest
	var decoded request
	if err := json.Unmarshal(data, &decoded, json.RejectUnknownMembers(true)); err != nil {
		return err
	}
	*r = EvalRequest(decoded)
	return nil
}

// UnmarshalJSON refuses duplicate object keys and unknown fields in rule explanations.
func (r *ExplainRequest) UnmarshalJSON(data []byte) error {
	type request ExplainRequest
	var decoded request
	if err := json.Unmarshal(data, &decoded, json.RejectUnknownMembers(true)); err != nil {
		return err
	}
	*r = ExplainRequest(decoded)
	return nil
}

// UnmarshalJSON refuses fields in procedures that take no input.
func (*Empty) UnmarshalJSON(data []byte) error {
	return json.Unmarshal(data, &struct{}{}, json.RejectUnknownMembers(true))
}
