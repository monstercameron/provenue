import TaxKernel.Rule
/-!
# Days, weekdays and holidays

A due date that falls on a Saturday, Sunday or legal holiday moves to the next day that is none of these (IRC 7503 and its Florida counterparts). This file defines the days of the calendar, their weekdays, the holidays and the move.
The weekday comes from a formula. It is proved against plain counting: go to the next day, and the weekday goes one step on.
-/
namespace TaxKernel.Business

structure Day where
  y : Int
  m : Int
  d : Int
  deriving DecidableEq, Repr, Inhabited

def Leap (y : Int) : Prop := y % 4 = 0 ∧ (y % 100 ≠ 0 ∨ y % 400 = 0)
instance (y : Int) : Decidable (Leap y) := inferInstanceAs (Decidable (_ ∧ _))
def daysIn (y m : Int) : Int := if m = 2 then (if Leap y then 29 else 28) else if m = 4 ∨ m = 6 ∨ m = 9 ∨ m = 11 then 30 else 31
def Day.valid (x : Day) : Prop := 1 ≤ x.m ∧ x.m ≤ 12 ∧ 1 ≤ x.d ∧ x.d ≤ daysIn x.y x.m
instance (x : Day) : Decidable x.valid := inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))
def Day.next (x : Day) : Day := if x.d < daysIn x.y x.m then ⟨x.y, x.m, x.d + 1⟩ else if x.m < 12 then ⟨x.y, x.m + 1, 1⟩ else ⟨x.y + 1, 1, 1⟩
def Day.prev (x : Day) : Day := if 1 < x.d then ⟨x.y, x.m, x.d - 1⟩ else if 1 < x.m then ⟨x.y, x.m - 1, daysIn x.y (x.m - 1)⟩ else ⟨x.y - 1, 12, 31⟩
/-- The day n days later, by counting. -/
def Day.after (x : Day) : Nat → Day
  | 0 => x
  | n + 1 => x.next.after n

/-- Number of the day, by formula: January 1 of the year 1 has number 1. -/
def Day.number (x : Day) : Int :=
  365 * (x.y - 1) + (x.y - 1) / 4 - (x.y - 1) / 100 + (x.y - 1) / 400 + (367 * x.m - 362) / 12 + (if x.m ≤ 2 then 0 else if Leap x.y then -1 else -2) + x.d
/-- 0 is Sunday, 1 Monday, 6 Saturday. -/
def Day.weekday (x : Day) : Int := x.number % 7
def Day.iso (x : Day) : String :=
  let two := fun n : Int => (if n < 10 then "0" else "") ++ toString n
  s!"{x.y}-{two x.m}-{two x.d}"

theorem daysIn_pos (y m : Int) : 1 ≤ daysIn y m := by
  unfold daysIn
  repeat' split
  all_goals omega

theorem valid_next (x : Day) (h : x.valid) : x.next.valid := by
  obtain ⟨y, m, d⟩ := x
  obtain ⟨h1, h2, h3, h4⟩ := h
  simp only at h1 h2 h3 h4
  unfold Day.next
  simp only
  split
  · exact ⟨h1, h2, by show 1 ≤ d + 1; omega, by show d + 1 ≤ daysIn y m; omega⟩
  · split
    · exact ⟨by show 1 ≤ m + 1; omega, by show m + 1 ≤ 12; omega, by show (1 : Int) ≤ 1; omega, daysIn_pos _ _⟩
    · exact ⟨by show (1 : Int) ≤ 1; omega, by show (1 : Int) ≤ 12; omega, by show (1 : Int) ≤ 1; omega, daysIn_pos _ _⟩

theorem number_next (x : Day) (h : x.valid) : x.next.number = x.number + 1 := by
  obtain ⟨y, m, d⟩ := x
  obtain ⟨h1, h2, h3, h4⟩ := h
  simp only at h1 h2 h3 h4
  have c : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by omega
  by_cases q : d < daysIn y m
  · have e : Day.next ⟨y, m, d⟩ = ⟨y, m, d + 1⟩ := ite_eq_left q
    rw [e]; simp only [Day.number]; omega
  · have l : d = daysIn y m := by omega
    subst l
    by_cases r : m < 12
    · have e : Day.next ⟨y, m, daysIn y m⟩ = ⟨y, m + 1, 1⟩ := by unfold Day.next; rw [ite_eq_right q, ite_eq_left r]
      rw [e]
      by_cases f : Leap y <;> rcases c with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [Day.number, daysIn, f] at r ⊢ <;> omega
    · have z : m = 12 := by omega
      subst z
      have e : Day.next ⟨y, 12, daysIn y 12⟩ = ⟨y + 1, 1, 1⟩ := by unfold Day.next; rw [ite_eq_right q, ite_eq_right r]
      rw [e]
      by_cases f : Leap y <;> simp [Day.number, daysIn, f] <;> unfold Leap at f <;> omega

theorem number_after (n : Nat) : ∀ x : Day, x.valid → (x.after n).number = x.number + n := by
  induction n with
  | zero => intro x _; show x.number = x.number + ((0 : Nat) : Int); omega
  | succ n ih => intro x h; show (x.next.after n).number = _; rw [ih _ (valid_next x h), number_next x h]; omega

/-- **The weekday formula agrees with counting, for every day from January 1, 2026 on.**
Law: none; IRC 7503 needs to know which days are Saturdays and Sundays.
Says: start on January 1, 2026, a Thursday, and go n days forward one day at a time, with 28 or 29 days in February by the leap year rule. The weekday that the formula gives for that day is Thursday plus n, counted in sevens. This holds
for every n, so for all of 2026 and 2027 and every later year.
Why: a wrong weekday would move deadlines that should stay, or leave a Sunday as a due date. The formula is needed for the generated table; counting is the definition a reader can check.
Limits: that January 1, 2026 is a Thursday is a fact about the world. `weekdays_printed` compares with days printed by the IRS. -/
theorem weekday_counts (n : Nat) : ((⟨2026, 1, 1⟩ : Day).after n).weekday = (4 + n) % 7 := by
  unfold Day.weekday
  rw [number_after n _ (by decide), show (⟨2026, 1, 1⟩ : Day).number = 739617 by decide +kernel]
  omega

/-- **Weekdays that the IRS prints.**
Law: IRS Pub. 15 (2026), section 11, "Example": "July 1, 2026 (Wednesday)", "June 26, 2026 (Friday)", "May 15, 2026 (Friday)", "August 19, 2026 (Wednesday)".
Says: the formula gives these four weekdays.
Why: it ties the count to the real calendar with dates that come from outside this project. -/
theorem weekdays_printed : ([⟨2026, 7, 1⟩, ⟨2026, 6, 26⟩, ⟨2026, 5, 15⟩, ⟨2026, 8, 19⟩] : List Day).map Day.weekday = [3, 5, 5, 3] := by decide +kernel

/-! ## Holidays -/

/-- A passage of the law, with the archived file it is quoted from. -/
structure Passage where
  cite : String
  source : String
  quote : String
  deriving Inhabited

inductive When where
  /-- the k-th weekday w of month m -/
  | nth (k w m : Int)
  /-- the last weekday w of month m, which must have 31 days -/
  | last (w m : Int)
  /-- the day after the k-th weekday w of month m -/
  | dayAfter (k w m : Int)
  /-- a day of the month; on a Saturday the Friday before is a holiday too, on a Sunday the Monday after -/
  | fixed (m d : Int)
structure Holiday where
  name : String
  falls : When
  law : Passage

def When.on : When → Day → Bool
  | .nth k w m, x => decide (x.m = m ∧ x.weekday = w ∧ (x.d - 1) / 7 + 1 = k)
  | .last w m, x => decide (x.m = m ∧ x.weekday = w ∧ 31 < x.d + 7)
  | .dayAfter k w m, x => decide (x.m = m ∧ x.weekday = (w + 1) % 7 ∧ 1 < x.d ∧ (x.d - 2) / 7 + 1 = k)
  | .fixed m d, x => decide ((x.m = m ∧ x.d = d) ∨ (x.weekday = 5 ∧ x.next.m = m ∧ x.next.d = d) ∨ (x.weekday = 1 ∧ x.m = m ∧ x.d = d + 1))

def dc (quote : String) : Passage := ⟨"D.C. Code § 28-2701", "federal/dc/dc-28-2701.txt", quote⟩
/-- The legal holidays in the District of Columbia, which IRC 7503 refers to. -/
def dcHolidays : List Holiday :=
  [⟨"New Year's Day", .fixed 1 1, dc "New Year’s Day, January 1"⟩, ⟨"Birthday of Martin Luther King, Jr.", .nth 3 1 1, dc "Dr. Martin Luther King, Jr.’s Birthday, the third Monday in January"⟩,
   ⟨"Washington's Birthday", .nth 3 1 2, dc "Washington’s Birthday, the third Monday in February"⟩, ⟨"District of Columbia Emancipation Day", .fixed 4 16, dc "District of Columbia Emancipation Day, April 16"⟩,
   ⟨"Memorial Day", .last 1 5, dc "Memorial Day, the last Monday in May"⟩, ⟨"Juneteenth National Independence Day", .fixed 6 19, dc "Juneteenth National Independence Day, June 19"⟩,
   ⟨"Independence Day", .fixed 7 4, dc "Independence Day, July 4"⟩, ⟨"Labor Day", .nth 1 1 9, dc "Labor Day, the first Monday in September"⟩,
   ⟨"Indigenous Peoples' Day (Columbus Day)", .nth 2 1 10, dc "Indigenous Peoples' Day, the second Monday in October"⟩, ⟨"Veterans Day", .fixed 11 11, dc "Veteran’s Day, November 11"⟩,
   ⟨"Thanksgiving Day", .nth 4 4 11, dc "Thanksgiving Day, the fourth Thursday in November"⟩, ⟨"Christmas Day", .fixed 12 25, dc "Christmas Day, December 25"⟩]

def us (quote : String) : Passage := ⟨"5 U.S.C. 6103(a)", "federal/usc/t5-s6103.txt", quote⟩
/-- Holidays observed by federal or Florida agencies. Florida's own are the same days, without three of the federal ones, and the Friday after Thanksgiving. -/
def floridaHolidays : List Holiday :=
  [⟨"New Year's Day", .fixed 1 1, us "New Year's Day, January 1."⟩, ⟨"Birthday of Martin Luther King, Jr.", .nth 3 1 1, us "Birthday of Martin Luther King, Jr., the third Monday in January."⟩,
   ⟨"Washington's Birthday", .nth 3 1 2, us "Washington's Birthday, the third Monday in February."⟩, ⟨"Memorial Day", .last 1 5, us "Memorial Day, the last Monday in May."⟩,
   ⟨"Juneteenth National Independence Day", .fixed 6 19, us "Juneteenth National Independence Day, June 19."⟩, ⟨"Independence Day", .fixed 7 4, us "Independence Day, July 4."⟩,
   ⟨"Labor Day", .nth 1 1 9, us "Labor Day, the first Monday in September."⟩, ⟨"Columbus Day", .nth 2 1 10, us "Columbus Day, the second Monday in October."⟩,
   ⟨"Veterans Day", .fixed 11 11, us "Veterans Day, November 11."⟩, ⟨"Thanksgiving Day", .nth 4 4 11, us "Thanksgiving Day, the fourth Thursday in November."⟩,
   ⟨"Friday after Thanksgiving", .dayAfter 4 4 11, ⟨"s. 110.117(1)(h), Fla. Stat. (2026)", "florida/statutes/txt/ch110.txt", "(h) Friday after Thanksgiving."⟩⟩, ⟨"Christmas Day", .fixed 12 25, us "Christmas Day, December 25."⟩]

/-- Saturday, Sunday or a holiday. -/
def closed (hs : List Holiday) (x : Day) : Bool := decide (x.weekday = 0) || decide (x.weekday = 6) || hs.any (·.falls.on x)

def year (y : Int) (n : Nat) : List Day := (List.range n).map fun k => (⟨y, 1, 1⟩ : Day).after k
/-- The weekdays of a year that are holidays. -/
def holidaysOf (hs : List Holiday) (y : Int) (n : Nat) : List (Int × Int) := ((year y n).filter fun x => hs.any (·.falls.on x) && !decide (x.weekday = 0) && !decide (x.weekday = 6)).map fun x => (x.m, x.d)

/-- **The holidays of 2026 and 2027 are the ones that the IRS and Florida print.**
Law: IRS Pub. 509 (2026) and (2027), "Legal holidays"; Form DR-659 (R. 01/26), "State of Florida Holiday Schedule for 2026".
Says: the rules for the holidays (such as "third Monday in January", and Friday or Monday for a holiday on a weekend) give exactly the twelve weekdays that the IRS lists for 2026 and the thirteen for 2027, and for Florida exactly the
days on the Department of Revenue's schedule for 2026.
Why: the lists were typed from the two publications. In 2027, June 19, July 4 and December 25 fall on weekends and are observed on another day, and January 1, 2028 is observed on December 31, 2027. -/
theorem holidays_printed :
    holidaysOf dcHolidays 2026 365 = [(1, 1), (1, 19), (2, 16), (4, 16), (5, 25), (6, 19), (7, 3), (9, 7), (10, 12), (11, 11), (11, 26), (12, 25)] ∧
    holidaysOf dcHolidays 2027 365 = [(1, 1), (1, 18), (2, 15), (4, 16), (5, 31), (6, 18), (7, 5), (9, 6), (10, 11), (11, 11), (11, 25), (12, 24), (12, 31)] ∧
    holidaysOf floridaHolidays 2026 365 = [(1, 1), (1, 19), (2, 16), (5, 25), (6, 19), (7, 3), (9, 7), (10, 12), (11, 11), (11, 26), (11, 27), (12, 25)] := by decide +kernel

/-! ## The next and the last business day -/

/-- The first day from x on that is not closed; looks at most n days ahead. -/
def roll (c : Day → Bool) : Nat → Day → Day
  | 0, x => x
  | n + 1, x => if c x then roll c n x.next else x
/-- The last day before or on x that is not closed; looks at most n days back. -/
def rollBack (c : Day → Bool) : Nat → Day → Day
  | 0, x => x
  | n + 1, x => if c x then rollBack c n x.prev else x
def onOrAfter (hs : List Holiday) (x : Day) : Day := roll (closed hs) 9 x
def lastBefore (hs : List Holiday) (x : Day) : Day := rollBack (closed hs) 9 x.prev

theorem roll_spec (c : Day → Bool) (n : Nat) : ∀ x, ∃ k, roll c n x = x.after k ∧ ∀ i, i < k → c (x.after i) = true := by
  induction n with
  | zero => intro x; exact ⟨0, rfl, fun i h => absurd h (Nat.not_lt_zero i)⟩
  | succ n ih =>
    intro x
    cases h : c x with
    | false => exact ⟨0, by show (if c x then _ else x) = x; rw [h]; rfl, fun i h => absurd h (Nat.not_lt_zero i)⟩
    | true =>
      obtain ⟨k, e, a⟩ := ih x.next
      refine ⟨k + 1, by show (if c x then _ else x) = _; rw [h]; exact e, fun i hi => ?_⟩
      cases i with
      | zero => exact h
      | succ i => exact a i (by omega)

theorem prev_next (x : Day) (h : x.valid) : x.prev.next = x := by
  obtain ⟨y, m, d⟩ := x
  obtain ⟨h1, h2, h3, h4⟩ := h
  simp only at h1 h2 h3 h4
  unfold Day.prev
  simp only
  split
  · unfold Day.next; simp only
    rw [ite_eq_left (by omega)]; congr 1; omega
  · have d1 : d = 1 := by omega
    subst d1
    split
    · unfold Day.next; simp only
      rw [ite_eq_right (by omega), ite_eq_left (by omega)]; congr 1; omega
    · have m1 : m = 1 := by omega
      subst m1
      show (if (31 : Int) < daysIn (y - 1) 12 then _ else if (12 : Int) < 12 then _ else (⟨y - 1 + 1, 1, 1⟩ : Day)) = _
      rw [ite_eq_right (by unfold daysIn; simp), ite_eq_right (by omega)]; congr 1; omega
theorem valid_prev (x : Day) (h : x.valid) : x.prev.valid := by
  obtain ⟨y, m, d⟩ := x
  obtain ⟨h1, h2, h3, h4⟩ := h
  simp only at h1 h2 h3 h4
  unfold Day.prev
  simp only
  split
  · exact ⟨h1, h2, by show 1 ≤ d - 1; omega, by show d - 1 ≤ daysIn y m; omega⟩
  · split
    · exact ⟨by show 1 ≤ m - 1; omega, by show m - 1 ≤ 12; omega, daysIn_pos _ _, Int.le_refl _⟩
    · exact ⟨by show (1 : Int) ≤ 12; omega, Int.le_refl _, by show (1 : Int) ≤ 31; omega, by show (31 : Int) ≤ daysIn (y - 1) 12; unfold daysIn; simp⟩

theorem after_succ (k : Nat) : ∀ x : Day, x.after (k + 1) = (x.after k).next := by
  induction k with
  | zero => intro x; rfl
  | succ k ih => intro x; show x.next.after (k + 1) = (x.next.after k).next; exact ih x.next

theorem rollBack_spec (c : Day → Bool) (n : Nat) : ∀ x : Day, x.valid → ∃ k, (rollBack c n x).after k = x ∧ ∀ i, 0 < i → i ≤ k → c ((rollBack c n x).after i) = true := by
  induction n with
  | zero => intro x _; exact ⟨0, rfl, fun i a b => by omega⟩
  | succ n ih =>
    intro x v
    cases h : c x with
    | false =>
      have e : rollBack c (n + 1) x = x := by show (if c x then _ else x) = x; rw [h]; rfl
      rw [e]; exact ⟨0, rfl, fun i a b => by omega⟩
    | true =>
      have e : rollBack c (n + 1) x = rollBack c n x.prev := by show (if c x then _ else x) = _; rw [h]; rfl
      rw [e]
      obtain ⟨k, a, b⟩ := ih x.prev (valid_prev x v)
      have t : (rollBack c n x.prev).after (k + 1) = x := by rw [after_succ, a, prev_next x v]
      refine ⟨k + 1, t, fun i p q => ?_⟩
      by_cases z : i = k + 1
      · subst z; rw [t]; exact h
      · exact b i p (by omega)

/-- `p` holds for x and the n - 1 days after it. -/
def eachDay (p : Day → Bool) : Nat → Day → Bool
  | 0, _ => true
  | n + 1, x => p x && eachDay p n x.next
theorem eachDay_spec (p : Day → Bool) (n : Nat) : ∀ x, eachDay p n x = true → ∀ k, k < n → p (x.after k) = true := by
  induction n with
  | zero => intro x _ k h; exact absurd h (Nat.not_lt_zero k)
  | succ n ih =>
    intro x h k hk
    simp only [eachDay, Bool.and_eq_true] at h
    cases k with
    | zero => exact h.1
    | succ k => exact ih x.next h.2 k (by omega)

/-- **The next business day, and the last one before a date, for every day of 2026, 2027 and 2028.**
Law: IRC 7503: an act is timely "if it is performed on the next succeeding day which is not a Saturday, Sunday, or a legal holiday"; s. 212.11(1)(e), Fla. Stat.: "the next succeeding workday"; Form DR-659: "deadlines for
electronic payments are moved back to the previous business day".
Says: take any of the 1,096 days x of the three years and either list of holidays. The moved date is x or a later day that is no Saturday, Sunday or holiday, and all days from x up to it are. The last business day before x is an earlier
day that is none of these, and all days between it and x are.
Why: together the two parts leave one answer each. "The Monday after" is not enough: December 31, 2027 is an observed holiday on a Friday, so a deadline on that day moves to January 3, 2028.
Limits: a holiday that the President or the Governor proclaims for one year is not known here, nor a disaster extension. -/
theorem moved_dates_correct (hs : List Holiday) (h : hs = dcHolidays ∨ hs = floridaHolidays) (n : Nat) (hn : n < 1096) :
    let x := (⟨2026, 1, 1⟩ : Day).after n
    (closed hs (onOrAfter hs x) = false ∧ ∃ k, onOrAfter hs x = x.after k ∧ ∀ i, i < k → closed hs (x.after i) = true) ∧
    (closed hs (lastBefore hs x) = false ∧ ∃ k, (lastBefore hs x).after (k + 1) = x ∧ ∀ i, 0 < i → i ≤ k → closed hs ((lastBefore hs x).after i) = true) := by
  intro x
  have a : eachDay (fun x => decide x.valid && !closed hs (onOrAfter hs x) && !closed hs (lastBefore hs x)) 1096 ⟨2026, 1, 1⟩ = true := by
    rcases h with rfl | rfl <;> decide +kernel
  have b := eachDay_spec _ _ _ a n hn
  simp only [Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at b
  obtain ⟨⟨v, o⟩, l⟩ := b
  obtain ⟨k, e, f⟩ := roll_spec (closed hs) 9 x
  obtain ⟨k', e', f'⟩ := rollBack_spec (closed hs) 9 x.prev (valid_prev x v)
  exact ⟨⟨o, k, e, f⟩, l, k', by show (rollBack (closed hs) 9 x.prev).after (k' + 1) = x; rw [after_succ, e', prev_next x v], f'⟩

end TaxKernel.Business
