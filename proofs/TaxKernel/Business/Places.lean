import TaxKernel.MiamiDade.Property
import TaxKernel.MiamiDade.Local
import TaxKernel.Names
/-!
# One list of places

Miami-Dade County has 34 municipalities and an unincorporated area. The sources spell them in different ways ("Bay Harbor Islands", "BAY HARBOR ISLAND", "1300 Bay Harbor Island"), order them differently and
leave some out, and the Property Appraiser's chart has two rows for three of them. Here every place is listed once, with every spelling that any source or the API uses. The theorems say that a
label names one place only and that in every rate table the label of a row and the name inside the quoted law belong to the same place. The Go lookup is printed from this list; a label that is not in it is
an error, and so is a place that has two rows when the label does not say which.
-/
namespace TaxKernel.Business
open TaxKernel

structure Place where
  name : String
  /-- every other spelling: state tables, county chart, API -/
  labels : List String
  /-- 0 = county taxes on rooms and food; 1, 2, 3 = Miami Beach, Bal Harbour, Surfside, which have their own (the position in the rules' `place` input) -/
  zone : Nat := 0
  /-- rows of the Property Appraiser's chart, by position in `MiamiDade.areas` -/
  rows : List Nat
  deriving Repr, Inhabited
def Place.all (p : Place) : List String := p.name :: p.labels

def Places : List Place :=
  [⟨"Unincorporated Miami-Dade", ["UNINCORPORATED MIAMI-DADE", "MIAMI-DADE (UNICORPORATED)", "3000 Uninc. County", "unincorporated"], 0, [31]⟩,
   ⟨"Aventura", ["AVENTURA", "2800 Aventura"], 0, [30]⟩,
   ⟨"Bal Harbour", ["BAL HARBOUR", "BAL HARBOUR VILLAGE", "1200 Bal Harbour", "bal-harbour"], 2, [14]⟩,
   ⟨"Bay Harbor Islands", ["BAY HARBOR ISLANDS", "BAY HARBOR ISLAND", "1300 Bay Harbor Island"], 0, [15]⟩,
   ⟨"Biscayne Park", ["BISCAYNE PARK", "1700 Biscayne Park"], 0, [19]⟩,
   ⟨"Coral Gables", ["CORAL GABLES", "0300 Coral Gables"], 0, [4]⟩,
   ⟨"Cutler Bay", ["CUTLER BAY", "3600 Cutler Bay"], 0, [37]⟩,
   ⟨"Doral", ["DORAL", "3500 Doral"], 0, [36]⟩,
   ⟨"El Portal", ["EL PORTAL", "EL PORTAL VILLAGE", "1800 El Portal"], 0, [20]⟩,
   ⟨"Florida City", ["FLORIDA CITY", "1600 Florida City"], 0, [18]⟩,
   ⟨"Golden Beach", ["GOLDEN BEACH", "1900 Golden Beach"], 0, [21]⟩,
   ⟨"Hialeah", ["HIALEAH", "0400 Hialeah"], 0, [5]⟩,
   ⟨"Hialeah Gardens", ["HIALEAH GARDENS", "2700 Hialeah Gardens"], 0, [29]⟩,
   ⟨"Homestead", ["HOMESTEAD", "1000 Homestead"], 0, [12]⟩,
   ⟨"Indian Creek", ["INDIAN CREEK", "INDIAN CREEK VILLAGE", "2100 Indian Creek"], 0, [23]⟩,
   ⟨"Key Biscayne", ["KEY BISCAYNE", "2400 Key Biscayne"], 0, [26]⟩,
   ⟨"Medley", ["MEDLEY", "2200 Medley"], 0, [24]⟩,
   ⟨"Miami", ["MIAMI", "0100 Miami", "0101 Miami (DDA)"], 0, [0, 1]⟩,
   ⟨"Miami Beach", ["MIAMI BEACH", "0200 Miami Beach", "0201 Miami Beach (special district)", "0201 Miami Beach", "miami-beach"], 1, [2, 3]⟩,
   ⟨"Miami Gardens", ["MIAMI GARDENS", "3400 Miami Gardens"], 0, [35]⟩,
   ⟨"Miami Lakes", ["MIAMI LAKES", "3200 Miami Lakes"], 0, [33]⟩,
   ⟨"Miami Shores", ["MIAMI SHORES", "MIAMI SHORES VILLAGE", "1100 Miami Shores"], 0, [13]⟩,
   ⟨"Miami Springs", ["MIAMI SPRINGS", "0500 Miami Springs"], 0, [6]⟩,
   ⟨"North Bay Village", ["NORTH BAY VILLAGE", "2300 North Bay Village"], 0, [25]⟩,
   ⟨"North Miami", ["NORTH MIAMI", "0600 North Miami"], 0, [7]⟩,
   ⟨"North Miami Beach", ["NORTH MIAMI BEACH", "0700 North Miami Beach", "0701 North Miami Beach (city debt levy only)", "0701 North Miami Beach"], 0, [8, 9]⟩,
   ⟨"Opa-Locka", ["OPA-LOCKA", "0800 Opa-Locka"], 0, [10]⟩,
   ⟨"Palmetto Bay", ["PALMETTO BAY", "3300 Palmetto Bay"], 0, [34]⟩,
   ⟨"Pinecrest", ["PINECREST", "2000 Pinecrest"], 0, [22]⟩,
   ⟨"South Miami", ["SOUTH MIAMI", "0900 South Miami"], 0, [11]⟩,
   ⟨"Sunny Isles Beach", ["SUNNY ISLES BEACH", "3100 Sunny Isles"], 0, [32]⟩,
   ⟨"Surfside", ["SURFSIDE", "1400 Surfside", "surfside"], 3, [16]⟩,
   ⟨"Sweetwater", ["SWEETWATER", "2500 Sweetwater"], 0, [27]⟩,
   ⟨"Virginia Gardens", ["VIRGINIA GARDENS", "VIRGINIA GARDENS VILLAGE", "2600 Virginia Gardens"], 0, [28]⟩,
   ⟨"West Miami", ["WEST MIAMI", "1500 West Miami"], 0, [17]⟩]

/-- What the lookup knows about a label: the zone for room and food taxes and, when the label leaves no doubt, the row of the property tax chart. -/
structure Found where
  label : String
  zone : Nat
  row : Option Nat
/-- The label of the API for "in the county, but in none of the three cities with a resort tax". It names no single place, so it has no row of the chart. -/
def elsewhere : Found := ⟨"elsewhere", 0, none⟩
/-- The first five characters: for a label with an official code, the four digits of the code and a space. A name without a code never starts like that. -/
def codeOf (l : String) : Nat := bytesKey (l.toByteArray.data.toList.take 5)
/-- The row for one label of a place: the row with the same official code, else the only row of the place, else none. -/
def Place.rowFor (p : Place) (l : String) : Option Nat := match p.rows.find? fun k => match MiamiDade.areas[k]? with | some a => Nat.beq (codeOf a) (codeOf l) | none => false with
  | some k => some k
  | none => match p.rows with | [k] => some k | _ => none
/-- The table that is printed as Go. -/
def Lookup : List Found := elsewhere :: Places.flatMap fun p => p.all.map fun l => ⟨l, p.zone, p.rowFor l⟩

/-! ## Names inside the quoted sources -/

def nameBytes (s : String) : List UInt8 := s.toByteArray.data.toList
def wordsOf (l : List UInt8) : List (List UInt8) :=
  let (w, ws) := l.foldr (fun c (w, ws) => if c.toNat = 32 then ([], w :: ws) else (c :: w, ws)) ([], [])
  w :: ws
/-- The name ends at the first number, or at the asterisk of a footnote. -/
def endsName : List UInt8 → Bool
  | c :: _ => decide (48 ≤ c.toNat ∧ c.toNat ≤ 57 ∨ c.toNat = 42)
  | [] => false
def unwords : List (List UInt8) → List UInt8
  | [] => []
  | [w] => w
  | w :: ws => w ++ 32 :: unwords ws
/-- "45025 MIAMI BEACH 5.220% ..." names MIAMI BEACH. -/
def afterCode (q : String) : List UInt8 := unwords ((wordsOf (nameBytes q)).tail.takeWhile fun w => !endsName w)
/-- "0201 Miami Beach 5.8060 ..." names 0201 Miami Beach. -/
def withCode (q : String) : List UInt8 := match wordsOf (nameBytes q) with
  | c :: ws => unwords (c :: ws.takeWhile fun w => !endsName w)
  | [] => []
/-- "MIAMI BEACH | MIAMI-DADE | ELECTRIC | ..." names MIAMI BEACH. -/
def beforeBar (q : String) : List UInt8 := unwords ((wordsOf (nameBytes q)).takeWhile fun w => match w with | [c] => decide (c.toNat ≠ 124) | _ => true)

/-- A row of a rate table: its label and the name in its quoted source, as numbers. -/
abbrev Named := Nat × Nat
def databaseRows (r : Item × List Item) : List Named := (r.1 :: r.2).map fun i => (key i.label, bytesKey (beforeBar i.first.quote))
def namedRows : List Named :=
  MiamiDade.cstRows.map (fun r => (key r.1, bytesKey (afterCode r.2.1.quote))) ++
  [MiamiDade.electricRows, MiamiDade.waterRows, MiamiDade.naturalGasRows, MiamiDade.lpGasRows, MiamiDade.madeGasRows, MiamiDade.fuelOilRows, MiamiDade.fuelOilGallonRows].flatMap databaseRows ++
  (MiamiDade.areas.zip MiamiDade.totals26).map (fun r => (key r.1, bytesKey (withCode r.2.quote))) ++
  (MiamiDade.areas.zip MiamiDade.totals25).map (fun r => (key r.1, bytesKey (withCode r.2.quote)))
/-- Both numbers are labels of the same place. -/
def samePlace (r : Named) : Bool := Places.any fun p => p.all.any (fun l => Nat.beq (key l) r.1) && p.all.any fun l => Nat.beq (key l) r.2

/-! ## Theorems -/

/-- **A label names exactly one place.**
Law: none; the names come from the state's and the county's rate tables.
Says: no label occurs twice in the whole list, neither within a place nor in two places, and "elsewhere" is not the name of a place.
Why: the business layer once looked up a millage by label, did not find it and used the first row, the City of Miami. With unique labels a lookup has one answer or none, and none is an error. -/
theorem labels_are_unique : (Lookup.map (·.label)).Nodup := nodup_of_keys 5 (by decide +kernel)

/-- **Every row of the city charts belongs to one place.**
Law: Property Appraiser, 2026 Adopted Millage Rates: 38 rows for 35 places, because Miami, Miami Beach and North Miami Beach have a second row for a special district.
Says: the rows assigned to the 35 places are the rows 0 to 37, each once, and the label of each row is one of the labels of its place.
Why: a row without a place could not be found, and a row with two places would give one of them the wrong millage. -/
theorem rows_have_places : (Places.flatMap (·.rows)).Nodup ∧ (Places.flatMap (·.rows)).length = MiamiDade.areas.length ∧
    ∀ p ∈ Places, ∀ k ∈ p.rows, ∃ a, MiamiDade.areas[k]? = some a ∧ a ∈ p.all := by
  refine ⟨by decide +kernel, by decide +kernel, fun p hp k hk => ?_⟩
  have h : Places.all (fun p => p.rows.all fun k => match MiamiDade.areas[k]? with | some a => p.all.any (fun l => Nat.beq (key l) (key a)) | none => false) = true := by decide +kernel
  have := List.all_eq_true.1 (List.all_eq_true.1 h p hp) k hk
  split at this
  · rename_i a ha
    obtain ⟨l, hl, e⟩ := List.any_eq_true.1 this
    exact ⟨a, ha, key_injective (Nat.eq_of_beq_eq_true e) ▸ hl⟩
  · cases this

/-- **In every rate table, the label of a row and the name in its quoted source are the same place.**
Law: Department of Revenue tables of local communications tax rates and of municipal utility taxes; Property Appraiser's charts for 2025 and 2026.
Says: for each of the rows of the ten tables, one place of the list carries both the label shown to the user and the name printed in the archived source next to the rate.
Why: the rates were copied from tables with different orders and spellings. A rate that slipped by one row would sit next to the name of another place, and this would fail. -/
theorem table_rows_name_their_place : (∀ r ∈ namedRows, samePlace r = true) ∧ namedRows.length = 305 := by
  refine ⟨fun r h => List.all_eq_true.1 (by decide +kernel : namedRows.all samePlace = true) r h, by decide +kernel⟩

/-- **Only Miami Beach, Bal Harbour and Surfside have their own room and food taxes.**
Law: s. 125.0104(3)(b) and s. 212.0306(2)(d), Fla. Stat.: the county's taxes do not apply in cities that impose the municipal resort tax.
Says: in the list, exactly these three places have a zone other than 0, and the zone is the position of the same name in the `place` input of the room and food tax rules.
Why: the rules take a number from 0 to 3. This ties the number to the name on both sides. -/
theorem zones_are_the_resort_cities :
    (Places.filter fun p => !Nat.beq p.zone 0).map (fun p => (p.name, p.zone)) = [("Bal Harbour", 2), ("Miami Beach", 1), ("Surfside", 3)] ∧
    MiamiDade.placeInput.unit = "choice:Elsewhere in the county,Miami Beach,Bal Harbour,Surfside" := by
  constructor <;> rfl

/-- **Every spelling of a place gets the room and food taxes of that place.**
Law: as above.
Says: for each of the 35 places and each of its spellings, the lookup has an entry with this spelling, and every entry with this spelling has the zone of the place.
Why: a planted fault that gave zone 0 to the one spelling "miami-beach" passed all proofs, and a room there was taxed as if it stood outside the city (review 005, planted faults). -/
theorem spellings_share_the_zone : ∀ p ∈ Places, ∀ l ∈ p.all, (∃ f ∈ Lookup, f.label = l) ∧ ∀ f ∈ Lookup, f.label = l → f.zone = p.zone := by
  have zones : Lookup.map (fun f => (key f.label, f.zone)) = (key "elsewhere", 0) :: Places.flatMap (fun p => p.all.map fun l => (key l, p.zone)) := by decide +kernel
  intro p hp l hl
  have here : (key l, p.zone) ∈ Lookup.map (fun f => (key f.label, f.zone)) := by
    rw [zones]; exact List.mem_cons_of_mem _ (List.mem_flatMap.2 ⟨p, hp, List.mem_map.2 ⟨l, hl, rfl⟩⟩)
  obtain ⟨g, hg, e⟩ := List.mem_map.1 here
  simp only [Prod.mk.injEq] at e
  have gl : g.label = l := key_injective e.1
  refine ⟨⟨g, hg, gl⟩, fun f hf fl => ?_⟩
  have u : ∀ (xs : List Found), (xs.map (·.label)).Nodup → ∀ x ∈ xs, ∀ y ∈ xs, x.label = y.label → x = y := by
    intro xs
    induction xs with
    | nil => intro _ x hx; cases hx
    | cons z zs ih =>
      intro n x hx y hy k
      rw [List.map_cons, List.nodup_cons] at n
      rcases List.mem_cons.1 hx with ex | mx <;> rcases List.mem_cons.1 hy with ey | my
      · rw [ex, ey]
      · refine absurd ?_ n.1; rw [← ex, k]; exact List.mem_map_of_mem my
      · refine absurd ?_ n.1; rw [← ey, ← k]; exact List.mem_map_of_mem mx
      · exact ih n.2 x mx y my k
  rw [u _ labels_are_unique f hf g hg (fl.trans gl.symm), e.2]

/-- **The lookup never guesses.**
Law: none.
Says: whenever the lookup gives a row of the property tax chart for a label, some place carries that label and has that row. For the labels "Miami", "Miami Beach" and "North Miami Beach", which have
two rows each, and for "elsewhere" it gives none. A label with an official code always gives the row with this code.
Why: the Go function returns an error where this table has no row. The first version compared whole labels and refused "0201 Miami Beach", the code and name exactly as the county prints them (review 005, finding 5). -/
theorem lookup_is_right : (∀ f ∈ Lookup, ∀ k, f.row = some k → ∃ p ∈ Places, f.label ∈ p.all ∧ k ∈ p.rows) ∧
    (∀ f ∈ Lookup, ∀ a ∈ MiamiDade.areas.zipIdx, codeOf f.label = codeOf a.1 → f.row = some a.2) ∧ (Lookup.filter fun f => f.row.isNone).map (·.label) = ["elsewhere", "Miami", "MIAMI", "Miami Beach", "MIAMI BEACH", "miami-beach", "North Miami Beach", "NORTH MIAMI BEACH"] := by
  refine ⟨fun f hf k hk => ?_, by decide +kernel, by decide +kernel⟩
  rcases List.mem_cons.1 hf with rfl | hf
  · cases hk
  · obtain ⟨p, hp, h⟩ := List.mem_flatMap.1 hf
    obtain ⟨l, hl, rfl⟩ := List.mem_map.1 h
    refine ⟨p, hp, hl, ?_⟩
    simp only [Place.rowFor] at hk
    split at hk
    · cases hk; exact List.mem_of_find?_eq_some (by assumption)
    · split at hk
      · cases hk; simp [*]
      · cases hk

end TaxKernel.Business
