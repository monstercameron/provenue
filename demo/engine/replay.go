package engine

import (
	"encoding/json"
	"errors"
	"fmt"
	"slices"
)

// MoveKind names a decision that changes the company.
type MoveKind string

// The moves a visitor can make.
const (
	MoveHire     MoveKind = "hire"
	MoveJob      MoveKind = "job"
	MoveVan      MoveKind = "van"
	MovePayroll  MoveKind = "payroll"
	MoveProperty MoveKind = "property"
	MoveFinish   MoveKind = "finish"
)

// Move is one decision with what the visitor chose. It holds no amount that a rule worked out.
type Move struct {
	Kind MoveKind `json:"do"`
	// Month is the first month of a new employee.
	Month int `json:"month,omitempty"`
	// Wanted is what the visitor wants to have left from a job.
	Wanted Money `json:"wanted,omitempty"`
}

// Do carries out a move.
func (c *Company) Do(m Move) error {
	switch m.Kind {
	case MoveHire:
		return c.Hire(m.Month)
	case MoveJob:
		return c.TakeJob(m.Wanted)
	case MoveVan:
		return c.BuyVan()
	case MovePayroll:
		return c.RunPayroll()
	case MoveProperty:
		return c.PayProperty()
	case MoveFinish:
		return c.FinishMonth()
	}
	return fmt.Errorf("engine: %q is not a decision", m.Kind)
}

// Game is the example company together with the moves that led to its present state. The company is always the result of these moves, so undoing a move and
// loading a saved game are the same thing: a new company makes the moves again and asks every rule again.
type Game struct {
	company *Company
	moves   []Move
}

// NewGame starts with the example company in October.
func NewGame() (*Game, error) { return replay(nil) }

func replay(moves []Move) (*Game, error) {
	c, err := New(Example())
	if err != nil {
		return nil, err
	}
	g := &Game{company: c}
	for i, m := range moves {
		if err := g.Do(m); err != nil {
			return nil, fmt.Errorf("move %d: %w", i+1, err)
		}
	}
	return g, nil
}

// Company is the company after all moves. Do and Undo replace it, so an earlier result stays as it was.
func (g *Game) Company() *Company { return g.company }

// Moves is the number of moves made so far.
func (g *Game) Moves() int { return len(g.moves) }

// Last is the latest move; ok is false at the start.
func (g *Game) Last() (m Move, ok bool) {
	if len(g.moves) == 0 {
		return m, false
	}
	return g.moves[len(g.moves)-1], true
}

// Do carries out a move and remembers it. A refused move changes nothing.
func (g *Game) Do(m Move) error {
	next := g.company.Clone()
	if err := next.Do(m); err != nil {
		return err
	}
	g.company, g.moves = next, append(g.moves, m)
	return nil
}

// Undo takes the last move back and returns it.
func (g *Game) Undo() (Move, error) {
	last, ok := g.Last()
	if !ok {
		return last, ErrNotNow
	}
	before, err := replay(slices.Clone(g.moves[:len(g.moves)-1]))
	if err != nil {
		return last, err
	}
	*g = *before
	return last, nil
}

// saveVersion is the form of a saved game. Raise it when the meaning of a move or the example company changes: older games then start again.
const saveVersion = 1

type saved struct {
	Version int    `json:"version"`
	Moves   []Move `json:"moves"`
}

// ErrSaved reports a saved game that this version cannot play.
var ErrSaved = errors.New("engine: the saved game does not fit this version")

// Save writes the moves, and nothing that was computed from them.
func (g *Game) Save() (string, error) {
	b, err := json.Marshal(saved{saveVersion, g.moves})
	return string(b), err
}

// Load makes the moves of a saved game again. A game that does not fit, or in which a move is refused, is rejected as a whole.
func Load(text string) (*Game, error) {
	var s saved
	if err := json.Unmarshal([]byte(text), &s); err != nil {
		return nil, fmt.Errorf("%w: %v", ErrSaved, err)
	}
	if s.Version != saveVersion {
		return nil, fmt.Errorf("%w: version %d", ErrSaved, s.Version)
	}
	g, err := replay(s.Moves)
	if err != nil {
		return nil, fmt.Errorf("%w: %v", ErrSaved, err)
	}
	return g, nil
}
