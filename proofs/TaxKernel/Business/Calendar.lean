import TaxKernel.Business.Plans
import TaxKernel.Business.Days
/-!
# The calendar of returns and payments

For each return that goes with the yearly plan: the day the law names, the passage that moves it off a weekend or holiday, and the lines of the plan it reports. The Go code prints nothing of its own; it picks the entries whose lines are in
the answer.
-/
namespace TaxKernel.Business
open TaxKernel

/-- What happens when the day of the law is a Saturday, Sunday or legal holiday. -/
inductive Move where
  /-- the next day that is none of these, with the holidays of the District of Columbia (IRC 7503) -/
  | federal (p : Passage)
  /-- the same with the holidays of federal and Florida agencies -/
  | florida (p : Passage)
  /-- as `florida`, but a payment due on June 30 that would fall on a Saturday or Sunday is due on the Friday before -/
  | floridaEstimate (p june : Passage)
  /-- no passage was found that moves the day, so the day of the law stands -/
  | stays (note : String)

/-- When an entry belongs to the calendar of a business. -/
inductive Applies where
  | always
  /-- the answer has a line for one of these rules -/
  | lines (rules : List String)
  /-- an input of the yearly plan has one of these values -/
  | choice (input : String) (values : List Int)
  /-- an amount of the yearly plan is not zero -/
  | given (input : String)

structure Entry where
  form : String
  what : String
  gov : Gov
  applies : Applies
  /-- the days the law names, for the taxes of year y -/
  days : Int → List Day
  move : Move
  /-- Florida must have an electronic payment one business day earlier (Form DR-659). -/
  online : Bool := false
  law : Passage

def june30 (x : Day) : Bool := decide (x.m = 6 ∧ x.d = 30 ∧ (x.weekday = 0 ∨ x.weekday = 6))
def Move.apply : Move → Day → Day
  | .federal _, x => onOrAfter dcHolidays x
  | .florida _, x => onOrAfter floridaHolidays x
  | .floridaEstimate _ _, x => if june30 x then lastBefore floridaHolidays x else onOrAfter floridaHolidays x
  | .stays _, x => x
def Move.passages : Move → List Passage
  | .federal p | .florida p => [p]
  | .floridaEstimate p q => [p, q]
  | .stays _ => []
def Move.note : Move → String
  | .stays n => n
  | _ => ""

/-! ## The days that the law names -/

/-- The last day of the month after each quarter of year y. -/
def afterQuarters (y : Int) : List Day := [⟨y, 4, 30⟩, ⟨y, 7, 31⟩, ⟨y, 10, 31⟩, ⟨y + 1, 1, 31⟩]
/-- Day d, or the last day of a shorter month, in each month after a month of year y. -/
def monthly (d : Int) (y : Int) : List Day :=
  ([2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map fun m => (⟨y, m, min d (daysIn y m)⟩ : Day)) ++ [⟨y + 1, 1, min d (daysIn (y + 1) 1)⟩]
/-- The later of the 1st day of the 5th month after the year and the 15th day after the federal due date. -/
def floridaReturn (y : Int) : Day :=
  let a : Day := ⟨y + 1, 5, 1⟩
  let b := (onOrAfter dcHolidays ⟨y + 1, 4, 15⟩).after 15
  if a.number < b.number then b else a

def irc (s : String) (sub quote : String) : Passage := ⟨"IRC " ++ s ++ sub, usc s, quote⟩
def flStat (ch cite quote : String) : Passage := ⟨cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ ch ++ ".txt", quote⟩
def weekendFederal : Move := .federal (irc "7503" "" "the performance of such act shall be considered timely if it is performed on the next succeeding day which is not a Saturday, Sunday, or a legal holiday.")
def weekendSales : Move := .florida (flStat "212" "s. 212.11(1)(e)" "if the 20th day falls on a Saturday, Sunday, or federal or state legal holiday, returns shall be accepted as timely if postmarked on the next succeeding workday.")
def countyOrdinance := "miami-dade/ordinances/fy2024-25-agenda-item-h.txt"
def noWeekendRule := "No rule for weekends and holidays was found, so this is the strict date."

/-- The rules behind the tax lines of the yearly plan that are reported on a form. -/
def linesOn (form : String) : List String :=
  ((yearPlan.steps.filter fun s => s.shown.isTax && Nat.beq (key s.form) (key form)).filterMap fun s => s.source.map (·.rule.fn)).eraseDups
def surfsideRules : List String := [MiamiDade.surfRooms.rule.fn, MiamiDade.surfFood.rule.fn]
def cityRules : List String := [MiamiDade.beachRooms.rule.fn, MiamiDade.beachFood.rule.fn, MiamiDade.balRooms.rule.fn, MiamiDade.balFood.rule.fn]

def returnsPayroll : List Entry :=
  [{ form := form941, what := "Quarterly payroll tax return", gov := .federal, applies := .lines (linesOn form941), days := afterQuarters, move := weekendFederal
     law := ⟨"26 CFR 31.6071(a)-1(a)(1)", "federal/cfr/t26/part31.txt", "in respect of income tax withheld, shall be filed on or before the last day of the first calendar month following the period for which it is made."⟩ },
   { form := form940, what := "Yearly unemployment tax return", gov := .federal, applies := .lines (linesOn form940), days := fun y => [⟨y + 1, 1, 31⟩], move := weekendFederal
     law := ⟨"26 CFR 31.6071(a)-1(c)", "federal/cfr/t26/part31.txt",
       "Each return of the tax imposed by the Federal Unemployment Tax Act required to be made under § 31.6011(a)-3 shall be filed on or before the last day of the first calendar month following the period for which it is made."⟩ },
   { form := "Form W-2", what := "Give employees their wage statements and send copies to the government", gov := .federal, applies := .lines (linesOn form941), days := fun y => [⟨y + 1, 1, 31⟩], move := weekendFederal
     law := irc "6071" "(c)" "shall be filed on or before January 31 of the year following the calendar year to which such returns relate." },
   { form := formRt6, what := "Quarterly reemployment tax report", gov := .florida, applies := .lines (linesOn formRt6), days := afterQuarters, online := true
     move := .florida ⟨"Form RT-6N, Due Dates", "florida/pubs/rt6n.raw.txt", "If the last day of the month falls on a Saturday, Sunday, or state or federal holiday, your report must be filed and the tax due paid on the next business day."⟩
     law := ⟨"Form RT-6N, Due Dates", "florida/pubs/rt6n.raw.txt", "no later than the last day of the month following the end of the quarter (Penalty After Date): April 30, July 31, October 31, and January 31."⟩ }]

def returnsSales : List Entry :=
  [{ form := formSales, what := "Sales tax return for the month before", gov := .florida, applies := .lines (linesOn formSales), days := monthly 20, move := weekendSales, online := true
     law := flStat "212" "s. 212.11(1)(b)1." "it shall be the duty of all dealers to file a return and remit the tax, on or before the 20th day of the month" },
   { form := formTourist, what := "County return for the month before", gov := .miamiDade, applies := .lines (linesOn formTourist), days := monthly 20
     move := .florida ⟨"Miami-Dade County Code s. 29-51.1(a)", countyOrdinance, "if the twentieth day falls on a Saturday, Sunday, or federal or State legal holiday, returns shall be accepted if postmarked on the next succeeding work day."⟩
     law := ⟨"Miami-Dade County Code s. 29-51.1(a)", countyOrdinance, "it shall be the duty of all lessors to make a return, on or before the twentieth day of the month"⟩ },
   { form := formResort, what := "City return for the month before", gov := .miamiDade, applies := .lines cityRules, days := monthly 20, move := .stays noWeekendRule
     law := ⟨"City of Miami Beach, resort tax report for 2024; Bal Harbour Village has the same day", "miami-dade/pubs/miamibeach-resort-tax-2024.raw.txt", "before the twentieth day of the month following the close of each calendar month"⟩ },
   { form := formResort, what := "Town return for the month before", gov := .miamiDade, applies := .lines surfsideRules, days := monthly 30, move := .stays noWeekendRule
     law := ⟨"Surfside Town Code s. 70-116", "miami-dade/ordinances/surfside-charter-69A.txt", "Each operator shall, on or before the 30th day of the month following the close of each calendar month"⟩ }]

def lateTax : Move := .florida (flStat "197" "s. 197.162(4)" "If the discount period ends on a Saturday, Sunday, or legal holiday, the discount period, including the zero percent period, extends to the next working day")
def returnsProperty : List Entry :=
  [{ form := "Form DR-405", what := "Report equipment, furniture and tools owned on January 1", gov := .miamiDade, applies := .given "equipment", days := fun y => [⟨y, 4, 1⟩], move := .stays noWeekendRule
     law := flStat "193" "s. 193.062(1)" "Tangible personal property—April 1." },
   { form := "Tax bill", what := "Property tax bill arrives; 4% discount if paid this month", gov := .miamiDade, applies := .lines (linesOn billForm), days := fun y => [⟨y, 11, 1⟩], move := .stays "The bill comes on about this day."
     law := flStat "197" "s. 197.333" "All taxes shall be due and payable on November 1 of each year or as soon thereafter as the certified tax roll is received by the tax collector." },
   { form := "Tax bill", what := "Last day to pay the property tax before it is late", gov := .miamiDade, applies := .lines (linesOn billForm), days := fun y => [⟨y + 1, 3, 31⟩], move := lateTax
     law := flStat "197" "s. 197.333" "Taxes shall become delinquent on April 1 following the year in which they are assessed" },
   { form := "Local business tax receipt", what := "Renew the local business tax receipt", gov := .miamiDade, applies := .always, days := fun y => [⟨y, 9, 30⟩]
     move := .florida (flStat "205" "s. 205.053(1)" "If September 30 falls on a weekend or holiday, the tax is due and payable on or before the first working day following September 30.")
     law := flStat "205" "s. 205.053(1)" "are due and payable on or before September 30 of each year" }]

def estimatedForms := "florida/pubs/f1120n.raw.txt"
def returnsIncome : List Entry :=
  [{ form := "Estimated tax", what := "Pay a quarter of the year's estimated income tax", gov := .federal, applies := .choice "entity" [2], days := fun y => [⟨y, 4, 15⟩, ⟨y, 6, 15⟩, ⟨y, 9, 15⟩, ⟨y, 12, 15⟩], move := weekendFederal
     law := irc "6655" "(c)(2)" "1st | April 15 | 2nd | June 15 | 3rd | September 15 | 4th | December 15." },
   { form := "Form F-1120ES", what := "Pay a quarter of the year's estimated income tax", gov := .florida, applies := .choice "entity" [2], days := fun y => [⟨y, 5, 31⟩, ⟨y, 6, 30⟩, ⟨y, 9, 30⟩, ⟨y, 12, 31⟩], online := true
     move := .floridaEstimate (flStat "220" "s. 220.33(7)" "allows estimated payments otherwise due on a Saturday, Sunday, or legal holiday to be paid on the next succeeding day that is not a Saturday, Sunday, or legal holiday")
       (flStat "220" "s. 220.33(7)" "would otherwise be due on the last Saturday or Sunday of June shall be paid on or before the last Friday of June.")
     law := ⟨"s. 220.33(1), Fla. Stat. (2026); Form F-1120N", estimatedForms, "For calendar year filers payments are due on May 31, June 30, September 30, and December 31."⟩ },
   { form := "Form 1120", what := "Corporate income tax return", gov := .federal, applies := .lines (linesOn "Form 1120"), days := fun y => [⟨y + 1, 4, 15⟩], move := weekendFederal
     law := irc "6072" "(a)" "returns made on the basis of the calendar year shall be filed on or before the 15th day of April following the close of the calendar year" },
   { form := "Form F-1120", what := "Florida corporate income tax return", gov := .florida, applies := .lines (linesOn "Form F-1120"), days := fun y => [floridaReturn y], online := true
     move := .florida ⟨"Rule 12C-1.0222(1)(a), F.A.C.", "florida/rules/12C-1.0222.txt", "on the next succeeding day that is not a Saturday, Sunday, or legal holiday."⟩
     law := flStat "220" "s. 220.222(1)(a)" "shall be filed on or before the 1st day of the 5th month after the close of the taxable year or the 15th day after the due date, without extension, for the filing of the related federal return for the taxable year" },
   { form := "Form 1120-S", what := "S corporation return, with Schedule K-1 for the owner", gov := .federal, applies := .choice "entity" [1], days := fun y => [⟨y + 1, 3, 15⟩], move := weekendFederal
     law := irc "6072" "(b)" "made on the basis of the calendar year shall be filed on or before the 15th day of March following the close of the calendar year" },
   { form := "Form 1040-ES", what := "Owner pays a quarter of the year's estimated tax", gov := .federal, applies := .choice "entity" [0, 1], days := fun y => [⟨y, 4, 15⟩, ⟨y, 6, 15⟩, ⟨y, 9, 15⟩, ⟨y + 1, 1, 15⟩], move := weekendFederal
     law := irc "6654" "(c)(2)" "1st | April 15 | 2nd | June 15 | 3rd | September 15 | 4th | January 15 of the following taxable year." },
   { form := "Form 1040", what := "Owner's income tax return", gov := .federal, applies := .choice "entity" [0, 1], days := fun y => [⟨y + 1, 4, 15⟩], move := weekendFederal
     law := irc "6072" "(a)" "returns made on the basis of the calendar year shall be filed on or before the 15th day of April following the close of the calendar year" }]

def Returns : List Entry := returnsPayroll ++ returnsSales ++ returnsProperty ++ returnsIncome

/-- The day of the law, the day after moving, and the last day to start an electronic payment (the same day where no earlier one is known). -/
def Entry.dates (e : Entry) (y : Int) : List (Day × Day × Day) := (e.days y).map fun x =>
  let due := e.move.apply x
  (x, due, if e.online then lastBefore floridaHolidays due else due)

/-! ## Theorems -/

/-- **A date moves exactly as its passage says.**
Law: IRC 7503; ss. 212.11(1)(e), 205.053(1), 197.162(4) and 220.33(7), Fla. Stat.; Rule 12C-1.0222(1)(a), F.A.C.; Form RT-6N; Miami-Dade County Code s. 29-51.1(a).
Says: take a day x of 2026, 2027 or 2028. A federal date becomes the first day from x on that is no Saturday, Sunday or holiday in the District of Columbia. A Florida date does the same with the holidays of federal and state agencies.
Florida's estimated tax due on a June 30 that is a Saturday or Sunday becomes the last business day before it instead. A date without such a passage does not move.
Why: the earlier table was typed by hand, and it left seven Florida and three county deadlines on a Saturday or Sunday. A rule that is applied to every date cannot forget one.
Limits: that each return has the right passage is a reading of the law; `return_dates` compares the results. -/
theorem moves_correct (n : Nat) (hn : n < 1096) (p q : Passage) (s : String) :
    let x := (⟨2026, 1, 1⟩ : Day).after n
    (closed dcHolidays ((Move.federal p).apply x) = false ∧ ∃ k, (Move.federal p).apply x = x.after k ∧ ∀ i, i < k → closed dcHolidays (x.after i) = true) ∧
    (closed floridaHolidays ((Move.florida p).apply x) = false ∧ ∃ k, (Move.florida p).apply x = x.after k ∧ ∀ i, i < k → closed floridaHolidays (x.after i) = true) ∧
    (june30 x = false → (Move.floridaEstimate p q).apply x = (Move.florida p).apply x) ∧
    (june30 x = true → (Move.floridaEstimate p q).apply x = lastBefore floridaHolidays x) ∧ (Move.stays s).apply x = x := by
  intro x
  refine ⟨(moved_dates_correct _ (.inl rfl) n hn).1, (moved_dates_correct _ (.inr rfl) n hn).1, fun h => ?_, fun h => ?_, rfl⟩
  · show (if june30 x then _ else _) = _; rw [h]; rfl
  · show (if june30 x then _ else _) = _; rw [h]; rfl

/-- **Florida's estimated tax and a June 30 on a weekend: Friday, June 29, 2029 and Friday, June 28, 2030.**
Law: s. 220.33(7), Fla. Stat.: a payment that "would otherwise be due on the last Saturday or Sunday of June shall be paid on or before the last Friday of June".
Says: in 2029 (June 30 is a Saturday) and 2030 (a Sunday) the payment is due on the Friday before. In 2026, June 30 is a Tuesday and the date stays.
Why: everywhere else a weekend gives more time. Here it takes time away, because Florida's budget year ends on June 30. -/
theorem june_payment (p q : Passage) : [(⟨2029, 6, 30⟩ : Day), ⟨2030, 6, 30⟩, ⟨2026, 6, 30⟩].map (Move.floridaEstimate p q).apply = [⟨2029, 6, 29⟩, ⟨2030, 6, 28⟩, ⟨2026, 6, 30⟩] := by
  show [_, _, _] = _; simp only [Move.apply]; decide +kernel

/-- The due dates of a list of returns. -/
def dueDates (es : List Entry) (y : Int) : List (List (Int × Int × Int)) := es.map fun e => (e.dates y).map fun t => (t.2.1.y, t.2.1.m, t.2.1.d)

/-- **The due dates for the tax year 2026, one by one.**
Law: the passages quoted with each return in this file; IRS Pub. 509 (2026) and (2027) for the federal dates.
Says: these are all dates of the calendar, in the order of the returns: payroll; sales, county and city; property; income. The federal ones were typed from the two editions of Pub. 509, the others from the passages and a printed calendar.
Why: this fixes the whole answer. Ten dates of the earlier Florida and county table were on a Saturday or Sunday: the reemployment reports for the third and fourth quarter, the state's and the county's
returns due in June, September and December, the first estimated payment and the income tax return.
Limits: later changes, for example after a storm, are not known here. The date of the property tax bill is approximate. -/
theorem return_dates :
    dueDates returnsPayroll 2026 = [[(2026, 4, 30), (2026, 7, 31), (2026, 11, 2), (2027, 2, 1)], [(2027, 2, 1)], [(2027, 2, 1)], [(2026, 4, 30), (2026, 7, 31), (2026, 11, 2), (2027, 2, 1)]] ∧
    dueDates returnsSales 2026 =
      (let moved := [(2026, 2, 20), (2026, 3, 20), (2026, 4, 20), (2026, 5, 20), (2026, 6, 22), (2026, 7, 20), (2026, 8, 20), (2026, 9, 21), (2026, 10, 20), (2026, 11, 20), (2026, 12, 21), (2027, 1, 20)]
      [moved, moved,
       [(2026, 2, 20), (2026, 3, 20), (2026, 4, 20), (2026, 5, 20), (2026, 6, 20), (2026, 7, 20), (2026, 8, 20), (2026, 9, 20), (2026, 10, 20), (2026, 11, 20), (2026, 12, 20), (2027, 1, 20)],
       [(2026, 2, 28), (2026, 3, 30), (2026, 4, 30), (2026, 5, 30), (2026, 6, 30), (2026, 7, 30), (2026, 8, 30), (2026, 9, 30), (2026, 10, 30), (2026, 11, 30), (2026, 12, 30), (2027, 1, 30)]]) ∧
    dueDates returnsProperty 2026 = [[(2026, 4, 1)], [(2026, 11, 1)], [(2027, 3, 31)], [(2026, 9, 30)]] ∧
    dueDates returnsIncome 2026 = [[(2026, 4, 15), (2026, 6, 15), (2026, 9, 15), (2026, 12, 15)], [(2026, 6, 1), (2026, 6, 30), (2026, 9, 30), (2026, 12, 31)], [(2027, 4, 15)], [(2027, 5, 3)], [(2027, 3, 15)],
      [(2026, 4, 15), (2026, 6, 15), (2026, 9, 15), (2027, 1, 15)], [(2027, 4, 15)]] := by decide +kernel

/-- Last days to start an electronic payment to Florida that is due on the given day of the law. -/
def payBy (days : List (Int × Int)) : List (Int × Int) := days.map fun (m, d) =>
  let x := lastBefore floridaHolidays (onOrAfter floridaHolidays ⟨2026, m, d⟩); (x.m, x.d)

/-- **Every deadline for electronic payment that Florida prints for these taxes in 2026.**
Law: Form DR-659 (R. 01/26), Florida eServices Calendar of Electronic Payment Deadlines: "deadlines for electronic payments are moved back to the previous business day to ensure the funds are received by the state on the payment due
date."
Says: move the 20th of each month off weekends and holidays, then go back to the last business day before it: this gives the twelve printed deadlines for sales tax. The ends of April, July, October and January give the four for reemployment
tax, and the ends of all months give the twelve for estimated corporate income tax.
Why: 28 dates typed from a table that the state publishes. Two are hard to guess: June 18, because Friday, June 19 is a federal holiday; and November 25, because the state is closed on the Friday after Thanksgiving. A business that pays
online on the due date itself is late, so the calendar shows this day too. -/
theorem florida_payment_deadlines :
    payBy ([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map fun m => (m, 20)) = [(1, 16), (2, 19), (3, 19), (4, 17), (5, 19), (6, 18), (7, 17), (8, 19), (9, 18), (10, 19), (11, 19), (12, 18)] ∧
    payBy [(1, 31), (4, 30), (7, 31), (10, 31)] = [(1, 30), (4, 29), (7, 30), (10, 30)] ∧
    payBy [(1, 31), (2, 28), (3, 31), (4, 30), (5, 31), (6, 30), (7, 31), (8, 31), (9, 30), (10, 31), (11, 30), (12, 31)] =
      [(1, 30), (2, 27), (3, 30), (4, 29), (5, 29), (6, 29), (7, 30), (8, 28), (9, 29), (10, 30), (11, 25), (12, 30)] := by decide +kernel

/-- Day d of every month of a year, moved off weekends and federal holidays. -/
def federalMonthly (y d : Int) : List (Int × Int) := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map fun m => let x := onOrAfter dcHolidays ⟨y, m, d⟩; (x.m, x.d)

/-- **The 10th and the 15th of every month in 2026 and 2027, as the IRS moves them.**
Law: IRS Pub. 509 (2026) and (2027), General Tax Calendar and Employer's Tax Calendar, which "make the adjustments for Saturdays, Sundays, and legal holidays".
Says: the rule gives the printed dates for employees' tip reports (due on the 10th) and for monthly deposits (due on the 15th), among them October 13, 2026, October 12, 2027 and February 17, 2026, which skip a weekend and a Monday holiday.
Why: 48 dates from outside the project, for the same rule that moves the returns. -/
theorem irs_calendar :
    federalMonthly 2026 10 = [(1, 12), (2, 10), (3, 10), (4, 10), (5, 11), (6, 10), (7, 10), (8, 10), (9, 10), (10, 13), (11, 10), (12, 10)] ∧
    federalMonthly 2027 10 = [(1, 11), (2, 10), (3, 10), (4, 12), (5, 10), (6, 10), (7, 12), (8, 10), (9, 10), (10, 12), (11, 10), (12, 10)] ∧
    federalMonthly 2026 15 = [(1, 15), (2, 17), (3, 16), (4, 15), (5, 15), (6, 15), (7, 15), (8, 17), (9, 15), (10, 15), (11, 16), (12, 15)] ∧
    federalMonthly 2027 15 = [(1, 15), (2, 16), (3, 15), (4, 15), (5, 17), (6, 15), (7, 15), (8, 16), (9, 15), (10, 15), (11, 15), (12, 15)] := by decide +kernel

/-- Forms of the yearly plan without an entry of their own: two schedules go with Form 1040, and the IRS sends Letter 226-J by itself. -/
def withoutEntry : List String := ["Schedule SE", "Form 8959", "Letter 226-J"]
def Entry.reports (e : Entry) (s : Step) : Bool := match e.applies, s.source with
  | .lines rs, some t => rs.any fun r => Nat.beq (key r) (key t.rule.fn)
  | .choice _ _, _ => Nat.beq (key e.form) (key s.form)
  | _, _ => false

/-- **No tax line of the business year is without a date.**
Law: none; this ties the calendar to the plan.
Says: for every tax line of the yearly plan there is a return in the calendar that reports it, except for the lines on Schedule SE and Form 8959, which go with Form 1040, and a payment for missing health coverage, which the IRS bills. The
inputs that an entry names exist in the plan.
Why: a tax added to the plan without its return would show an amount and no deadline. Now the proof fails.
Limits: returns without a tax line, such as Form 1120-S, must be thought of; information returns such as Form 1099 are not in the calendar. -/
theorem every_line_has_a_date :
    (∀ s ∈ yearPlan.steps, s.shown.isTax = true → (withoutEntry.any fun f => Nat.beq (key f) (key s.form)) = true ∨ ∃ e ∈ Returns, e.reports s = true) ∧
    (∀ e ∈ Returns, match e.applies with | .choice i _ | .given i => yearPlan.pos i < yearPlan.inputs.length | _ => True) := by
  constructor
  · have h : yearPlan.steps.all (fun s => !s.shown.isTax || (withoutEntry.any fun f => Nat.beq (key f) (key s.form)) || Returns.any fun e => e.reports s) = true := by decide +kernel
    intro s hs t
    have := List.all_eq_true.1 h s hs
    rw [t] at this
    simp only [Bool.not_true, Bool.false_or, Bool.or_eq_true, List.any_eq_true (l := Returns)] at this
    exact this
  · have h : Returns.all (fun e => match e.applies with | .choice i _ | .given i => decide (yearPlan.pos i < yearPlan.inputs.length) | _ => true) = true := by decide +kernel
    intro e he
    have := List.all_eq_true.1 h e he
    revert this
    cases e.applies <;> simp

end TaxKernel.Business
