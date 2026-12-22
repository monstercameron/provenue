// Package server exposes package tax over typed RPC with GoWebFrameWire. It translates messages and errors and contains no tax logic.
package server

import (
	"context"
	"crypto/sha256"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"slices"
	"time"

	"github.com/monstercameron/GoWebFrameWerks/rpc"
	"github.com/monstercameron/GoWebFrameWire/wire"
	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/tax"
	"github.com/monstercameron/provenue/tax/freelancer"
)

// New builds the Wire server with every procedure of package api. The procedures are public: they compute from their input alone, store nothing and
// know no users. Put the service behind your own authentication before giving it private data in a shared environment, because access logs and
// proxies are outside its control.
func New(logger *slog.Logger) (*wire.Server, error) { return wire.New(options(logger)...) }

func options(logger *slog.Logger) []wire.Option {
	return []wire.Option{
		wire.WithLogger(logger),
		wire.WithDrainDelay(time.Second),
		wire.WithRegistry(api.Registry),
		wire.WithPublicProcedure(api.ListAreas, func(context.Context, api.Empty) (api.AreaList, error) { return api.AreaList{Areas: tax.Areas()}, nil }),
		wire.WithPublicProcedure(api.ListRules, listRules),
		wire.WithPublicProcedure(api.EvalRule, evalRule),
		wire.WithPublicProcedure(api.ExplainRule, explainRule),
		wire.WithPublicProcedure(api.Paycheck, compute(tax.ComputePaycheck)),
		wire.WithPublicProcedure(api.Sale, compute(tax.ComputeSale)),
		wire.WithPublicProcedure(api.Closing, compute(tax.ComputeClosing)),
		wire.WithPublicProcedure(api.SaleQuestions, questions(tax.SaleQuestions)),
		wire.WithPublicProcedure(api.ClosingQuestions, questions(tax.ClosingQuestions)),
		wire.WithPublicProcedure(api.BusinessYear, compute(tax.ComputeYear)),
		wire.WithPublicProcedure(api.FreelancerReturn, func(_ context.Context, in freelancer.Request) (freelancer.Response, error) {
			return freelancer.Run(in), nil
		}),
		wire.WithPublicProcedure(api.FreelancerQuestions, func(context.Context, api.Empty) (api.QuestionList, error) {
			return api.QuestionList{Version: freelancer.Version, Questions: freelancer.Questions()}, nil
		}),
	}
}

// Routes mounts the RPC endpoints and health checks on mux.
func Routes(mux *http.ServeMux, s *wire.Server) {
	mux.Handle("/_fw/rpc/", s.Binding().HTTPHandler())
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) { w.WriteHeader(http.StatusNoContent) })
	mux.HandleFunc("GET /readyz", func(w http.ResponseWriter, _ *http.Request) {
		if !s.Status().Ready {
			http.Error(w, "not ready", http.StatusServiceUnavailable)
			return
		}
		w.WriteHeader(http.StatusNoContent)
	})
}

// compute adapts a function of package tax to an RPC handler.
func compute[In, Out any](f func(In) (Out, error)) func(context.Context, In) (Out, error) {
	return func(_ context.Context, in In) (Out, error) {
		out, err := f(in)
		return out, asStatus(err)
	}
}

// questions lists what one calculation may ask.
func questions(f func() []tax.Question) func(context.Context, api.Empty) (api.QuestionList, error) {
	return func(context.Context, api.Empty) (api.QuestionList, error) {
		return api.QuestionList{Questions: f()}, nil
	}
}

// asStatus turns a computation error into a client error. An input outside the proved range is the caller's to fix, so the message is passed on.
func asStatus(err error) error {
	if err == nil {
		return nil
	}
	var qe *tax.QuestionsError
	if errors.As(err, &qe) {
		fields := map[string]string{}
		for _, id := range qe.Asked {
			fields[id] = api.Answered
		}
		for _, r := range qe.Refusals {
			fields[r.Question.ID] = r.Code
		}
		return rpc.Error(http.StatusUnprocessableEntity, api.CodeQuestions, qe.Error(), fields)
	}
	var re *kernel.RangeError
	if errors.As(err, &re) {
		return rpc.Error(http.StatusUnprocessableEntity, "out_of_range", re.Error(), map[string]string{"rule": re.Rule, "input": re.Input})
	}
	return rpc.Error(http.StatusUnprocessableEntity, "invalid_input", err.Error())
}

func describe(r kernel.Rule) api.Rule {
	out := api.Rule{Name: r.Name, Title: r.Title, Jurisdiction: r.Jurisdiction, Category: r.Category, Unit: r.Unit, Doc: r.Doc, Law: r.Law}
	for _, in := range r.Inputs {
		ri := api.RuleInput{Name: in.Name, Unit: in.Unit, Min: in.Min, Max: in.Max, Doc: in.Doc}
		if labels := in.Options(); labels != nil {
			ri.Unit, ri.Choices = "choice", labels
		}
		out.Inputs = append(out.Inputs, ri)
	}
	for _, c := range r.Conditions {
		out.Conditions = append(out.Conditions, api.Condition{
			ID: fmt.Sprintf("%x", sha256.Sum256([]byte(c.Text))), Text: c.Text,
			Cite: c.Cite, Source: c.Source, Quote: c.Quote, Branch: (*api.Branch)(c.Branch),
		})
	}
	return out
}

func listRules(context.Context, api.Empty) (api.RuleList, error) {
	out := api.RuleList{Rules: make([]api.Rule, len(kernel.Rules))}
	for i, r := range kernel.Rules {
		out.Rules[i] = describe(r)
	}
	return out, nil
}

func find(name string) (kernel.Rule, error) {
	r, ok := kernel.Lookup(name)
	if !ok {
		return r, rpc.Error(http.StatusNotFound, "unknown_rule", "no rule has this name")
	}
	return r, nil
}

func evalRule(_ context.Context, in api.EvalRequest) (api.EvalResponse, error) {
	r, err := find(in.Rule)
	if err != nil {
		return api.EvalResponse{}, err
	}
	if err := checkChoices(r, in); err != nil {
		return api.EvalResponse{}, err
	}
	if len(in.Args) != len(r.Inputs) {
		return api.EvalResponse{}, asStatus(fmt.Errorf("%s requires %d arguments", r.Name, len(r.Inputs)))
	}
	for i, x := range r.Inputs {
		if v := in.Args[i]; v < x.Min || v > x.Max {
			return api.EvalResponse{}, asStatus(&kernel.RangeError{Rule: r.Name, Input: x.Name, Got: v, Min: x.Min, Max: x.Max})
		}
	}
	rule := describe(r)
	if err := checkAnswerIDs(rule, in.Answers); err != nil {
		return api.EvalResponse{}, err
	}

	out := api.EvalResponse{Unit: r.Unit, FormulaOnly: in.FormulaOnly}
	switch {
	case in.FormulaOnly:
		out.ConditionStatus = api.FormulaOnly
		out.Notice = "Formula value only. This does not establish the tax."
	case len(rule.Conditions) == 0:
		out.ConditionStatus = api.NoConditionsRecorded
		out.Notice = "We have not recorded any condition for this rule. It can still have exceptions that nobody asks about here."
	default:
		if err := checkConditions(rule, in); err != nil {
			return api.EvalResponse{}, err
		}
		out.ConditionStatus = api.ConditionsSatisfied
		out.Notice = "All applicable recorded conditions were satisfied."
	}
	out.Value, err = r.Eval(in.Args...)
	return out, asStatus(err)
}

// checkAnswerIDs checks every supplied answer, including answers for closed branches and formula-only requests.
func checkAnswerIDs(rule api.Rule, answers map[string]bool) error {
	var unknown []string
	for id := range answers {
		if !slices.ContainsFunc(rule.Conditions, func(c api.Condition) bool { return c.ID == id }) {
			unknown = append(unknown, id)
		}
	}
	if len(unknown) != 0 {
		slices.Sort(unknown)
		return rpc.Error(http.StatusUnprocessableEntity, "condition_unknown",
			fmt.Sprintf("%s does not have these condition IDs: %q. Fetch the current questions.", rule.Name, unknown))
	}
	return nil
}

func checkConditions(rule api.Rule, in api.EvalRequest) error {
	// A known exclusion decides the case even if an earlier question is unanswered.
	var missing *api.Condition
	for i, c := range rule.Conditions {
		if !rule.Applies(c, in.Args) {
			continue
		}
		yes, answered := in.Answers[c.ID]
		if !answered {
			if missing == nil {
				missing = &rule.Conditions[i]
			}
			continue
		}
		if !yes {
			return rpc.Error(http.StatusUnprocessableEntity, "condition_failed", fmt.Sprintf("%s — %s “%s”", c.Text, c.Cite, c.Quote))
		}
	}
	if missing != nil {
		return rpc.Error(http.StatusUnprocessableEntity, "condition_missing", "Answer this question: "+missing.Text)
	}
	return nil
}

// checkChoices refuses a choice that comes as a bare number or whose label means another number in this rule.
func checkChoices(r kernel.Rule, in api.EvalRequest) error {
	bad := func(code, text string, args ...any) error {
		return rpc.Error(http.StatusUnprocessableEntity, code, fmt.Sprintf(text, args...))
	}
	named := 0
	for i, input := range r.Inputs {
		if input.Options() == nil || i >= len(in.Args) {
			continue
		}
		label, ok := in.Choices[input.Name]
		if !ok {
			return bad("choice_missing", "%s: name the choice %q in choices; its number has another meaning in other rules", r.Name, input.Name)
		}
		named++
		n, err := input.Option(label)
		if err != nil {
			return bad("choice_unknown", "%s: %v", r.Name, err)
		}
		if n != in.Args[i] {
			return bad("choice_mismatch", "%s: %s %q has the number %d here, not %d", r.Name, input.Name, label, n, in.Args[i])
		}
	}
	if named != len(in.Choices) {
		return bad("choice_unknown", "%s: choices holds a name that is not a choice of this rule", r.Name)
	}
	return nil
}

func explainRule(_ context.Context, in api.ExplainRequest) (api.ExplainResponse, error) {
	r, err := find(in.Rule)
	if err != nil {
		return api.ExplainResponse{}, err
	}
	why, _ := explain.For(in.Rule)
	return api.ExplainResponse{Rule: describe(r), Why: why}, nil
}
