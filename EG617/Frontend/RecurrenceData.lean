module
public import EG617.Frontend.ResidualBounds

@[expose] public section
set_option autoImplicit false
attribute [local instance] Classical.propDecidable
namespace EG617
universe u
variable {V : Type u} [Fintype V]

/-- Re-embed an abstract graph induced in the original color as an actual
original-color vertex set, preserving the rank, order and edge count. This
allows induction on independence rank after passing to a subtype. -/
theorem front_context_transport (c : EdgeColoring) (i : Color) (G : SimpleGraph V)
    (f : V → Vertex) (inj : Function.Injective f)
    (adj : ∀ x y, G.Adj x y ↔ (colorGraph c i).Adj (f x) (f y))
    (a : ℕ) (ha : CoreAdmissible a G) :
    ∃ R : Finset Vertex, R.card = Fintype.card V ∧
      colorEdgeCount c i R = G.edgeFinset.card ∧ CoreAdmissible a (inducedColorGraph c i R) := by
  classical
  let R := (Finset.univ : Finset V).image f
  obtain ⟨e⟩ := front_context_iso c i G f inj adj
  have count : R.card = Fintype.card V := (Finset.card_image_of_injective _ inj).trans Finset.card_univ
  have edges : colorEdgeCount c i R = G.edgeFinset.card := e.card_edgeFinset_eq.symm
  exact ⟨R,count,edges,core_admissible_pull_iso e.symm a ha⟩

/-- The only scalar seed used by the reduced finite recurrence. -/
theorem simpleResidualSingleSeed (G : SimpleGraph V) (h : Fintype.card V = 35)
    (ha : CoreAdmissible 3 G) : 211 ≤ G.edgeFinset.card :=
  cover_R335_edges_ge_211 G h ha

/-- Finite candidate table only. 65535 marks an impossible entry. Its graph
soundness is a separate theorem, not a consequence of the data definition. -/
def simpleResidualTable : List (List ℕ) := [
  [0, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 1, 3, 6, 10, 15, 21, 28, 36, 45, 55, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 0, 1, 2, 4, 6, 9, 12, 16, 20, 25, 30, 36, 42, 49, 56, 64, 72, 81, 90, 100, 110, 131, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 0, 0, 1, 2, 3, 5, 7, 9, 12, 15, 18, 22, 26, 30, 35, 40, 45, 51, 57, 63, 70, 77, 84, 92, 100, 108, 117, 126, 135, 145, 155, 165, 186, 211, 229, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 0, 0, 0, 1, 2, 3, 4, 6, 8, 10, 12, 15, 18, 21, 24, 28, 32, 36, 40, 45, 50, 55, 60, 66, 72, 78, 84, 91, 98, 105, 112, 120, 128, 136, 144, 153, 162, 171, 180, 190, 200, 210, 220, 241, 262, 282, 307, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 7, 9, 11, 13, 15, 18, 21, 24, 27, 30, 34, 38, 42, 46, 50, 55, 60, 65, 70, 75, 81, 87, 93, 99, 105, 112, 119, 126, 133, 140, 148, 156, 164, 172, 180, 189, 198, 207, 216, 225, 235, 245, 255, 265, 275, 296, 315, 337, 356, 378, 397, 420, 445, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 16, 18, 21, 24, 27, 30, 33, 36, 40, 44, 48, 52, 56, 60, 65, 70, 75, 80, 85, 90, 96, 102, 108, 114, 120, 126, 133, 140, 147, 154, 161, 168, 176, 184, 192, 200, 208, 216, 225, 234, 243, 252, 261, 270, 280, 290, 300, 310, 320, 330, 351, 370, 389, 411, 431, 452, 475, 491, 510, 534, 558, 583, 609, 640, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 9, 11, 13, 15, 17, 19, 21, 24, 27, 30, 33, 36, 39, 42, 46, 50, 54, 58, 62, 66, 70, 75, 80, 85, 90, 95, 100, 105, 111, 117, 123, 129, 135, 141, 147, 154, 161, 168, 175, 182, 189, 196, 204, 212, 220, 228, 236, 244, 252, 261, 270, 279, 288, 297, 306, 315, 325, 335, 345, 355, 365, 375, 385, 406, 425, 440, 460, 483, 500, 521, 544, 565, 587, 604, 623, 647, 672, 696, 721, 747, 773, 800, 828, 859, 891, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 12, 14, 16, 18, 20, 22, 24, 27, 30, 33, 36, 39, 42, 45, 48, 52, 56, 60, 64, 68, 72, 76, 80, 85, 90, 95, 100, 105, 110, 115, 120, 126, 132, 138, 144, 150, 156, 162, 168, 175, 182, 189, 196, 203, 210, 217, 224, 232, 240, 248, 256, 264, 272, 280, 288, 297, 306, 315, 324, 333, 342, 351, 360, 370, 380, 390, 400, 410, 420, 430, 440, 461, 480, 495, 506, 526, 550, 568, 589, 610, 633, 654, 676, 694, 715, 736, 760, 785, 809, 834, 859, 885, 911, 937, 964, 991, 1019, 1047, 1076, 1107, 1137, 1169, 1200, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535, 65535],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 30, 33, 36, 39, 42, 45, 48, 51, 54, 58, 62, 66, 70, 74, 78, 82, 86, 90, 95, 100, 105, 110, 115, 120, 125, 130, 135, 141, 147, 153, 159, 165, 171, 177, 183, 189, 196, 203, 210, 217, 224, 231, 238, 245, 252, 260, 268, 276, 284, 292, 300, 308, 316, 324, 333, 342, 351, 360, 369, 378, 387, 396, 405, 415, 425, 435, 445, 455, 465, 475, 485, 495, 516, 535, 550, 561, 572, 592, 616, 634, 655, 676, 699, 720, 742, 761, 783, 804, 825, 849, 873, 898, 922, 947, 972, 997, 1023, 1049, 1075, 1101, 1128, 1155, 1182, 1210, 1238, 1266, 1295, 1324, 1354, 1385, 1415, 1446, 1478, 1509, 1541, 65535, 65535, 65535],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 33, 36, 39, 42, 45, 48, 51, 54, 57, 60, 64, 68, 72, 76, 80, 84, 88, 92, 96, 100, 105, 110, 115, 120, 125, 130, 135, 140, 145, 150, 156, 162, 168, 174, 180, 186, 192, 198, 204, 210, 217, 224, 231, 238, 245, 252, 259, 266, 273, 280, 288, 296, 304, 312, 320, 328, 336, 344, 352, 360, 369, 378, 387, 396, 405, 414, 423, 432, 441, 450, 460, 470, 480, 490, 500, 510, 520, 530, 540, 550, 571, 590, 605, 616, 627, 638, 658, 682, 700, 721, 742, 765, 786, 808, 827, 849, 870, 891, 914, 938, 962, 986, 1011, 1035, 1060, 1085, 1110, 1135, 1161, 1187, 1213, 1239, 1265, 1292, 1319],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 36, 39, 42, 45, 48, 51, 54, 57, 60, 63, 66, 70, 74, 78, 82, 86, 90, 94, 98, 102, 106, 110, 115, 120, 125, 130, 135, 140, 145, 150, 155, 160, 165, 171, 177, 183, 189, 195, 201, 207, 213, 219, 225, 231, 238, 245, 252, 259, 266, 273, 280, 287, 294, 301, 308, 316, 324, 332, 340, 348, 356, 364, 372, 380, 388, 396, 405, 414, 423, 432, 441, 450, 459, 468, 477, 486, 495, 505, 515, 525, 535, 545, 555, 565, 575, 585, 595, 605, 626, 645, 660, 671, 682, 693, 704, 724, 748, 766, 787, 808, 831, 852, 874, 893, 915, 936, 957, 980, 1003, 1027, 1051, 1075]
]

def simpleResidualLower (a n : ℕ) : Option ℕ := do
  let row ← simpleResidualTable[a]?
  let v ← row[n]?
  if v = 65535 then none else some v

def simpleStopAt (d j : ℕ) : Prop :=
  match simpleResidualLower (11-j) (144-d-12*j) with
  | none => True
  | some L => (d=11 ∧ j=6) ∨ 870 < L+66*j+(d+1).choose 2

private instance (d j : ℕ) : Decidable (simpleStopAt d j) := by
  unfold simpleStopAt
  split <;> infer_instance

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
theorem simpleStopGrid :
    ∀ d j : Fin 12, simpleStopAt d.val j.val := by
  decide +kernel

theorem simpleResidualOrdinaryStops : FrontOrdinaryStops simpleResidualLower := by
  intro a n d j L dl jl hₐ hₙ entry
  have ae : a=11-j := by omega
  have ne : n=144-d-12*j := by omega
  subst a
  subst n
  have h := simpleStopGrid ⟨d,by omega⟩ ⟨j,by omega⟩
  change simpleStopAt d j at h
  unfold simpleStopAt at h
  rw [entry] at h
  exact h

set_option maxRecDepth 8192 in
set_option maxHeartbeats 0 in
theorem simpleResidualRegularStop : FrontRegularStop simpleResidualLower := by
  intro L entry
  have actual : simpleResidualLower 11 132 = some 787 := by decide +kernel
  rw [actual] at entry
  cases entry
  decide

theorem front_R12_of_simple_table_sound
    (sound : FrontResidualTableSound simpleResidualLower) : EG617R12Statement :=
  front_R12_of_residual_table simpleResidualLower sound
    simpleResidualOrdinaryStops simpleResidualRegularStop


/-- Maximum orders in the candidate table. Their adequacy is checked separately. -/
def simpleRecurrenceMaxOrder (a : ℕ) : ℕ :=
  ([0,11,23,36,48,63,80,99,120,142,145,145] : List ℕ)[a]?.getD 145

def simpleRecurrenceRowBound (a n h E : ℕ) : ℕ :=
  max (if a=3 ∧ n=35 then 211 else 0)
    (max ((n*h+1)/2)
      (E + (h+1).choose 2 +
        simpleShellFloor a h (n-1-h) E
          (simpleRecurrenceMaxOrder (a-2)) (simpleRecurrenceMaxOrder (a-3))))

def SimpleTableOrderCheck : Prop :=
  ∀ a n E : ℕ, a ≤ 11 → n ≤ 145 → simpleResidualLower a n = some E →
    n ≤ simpleRecurrenceMaxOrder a

def SimpleTableZeroCheck : Prop :=
  ∀ a : ℕ, a ≤ 11 → simpleResidualLower a 0 = some 0

def SimpleTableRowCheck : Prop :=
  ∀ a n h E : ℕ, 0 < a → a ≤ 11 → 0 < n → n ≤ frontMaxOrder a →
    h < n → simpleResidualLower (a-1) (n-1-h) = some E →
    match simpleResidualLower a n with
    | none => D n < simpleRecurrenceRowBound a n h E
    | some L => L ≤ simpleRecurrenceRowBound a n h E

set_option maxRecDepth 4096 in
set_option maxHeartbeats 4000000 in
set_option pp.explicit true in
/-- The graph induction. Only explicit finite arithmetic checks are premises.
It never assumes that an unverified table entry bounds any actual graph. -/
theorem simpleTableSoundOfChecks (orders : SimpleTableOrderCheck)
    (zeros : SimpleTableZeroCheck) (rows : SimpleTableRowCheck) :
    FrontResidualTableSound simpleResidualLower := by
  classical
  intro c hc i R a
  induction a using Nat.strong_induction_on generalizing R with
  | h a ih =>
    intro hal adm
    let G := inducedColorGraph c i R
    letI : DecidableEq R := fun x y => Classical.propDecidable (x = y)
    letI : DecidableRel G.Adj := fun x y => Classical.propDecidable (G.Adj x y)
    have induceLower (b : ℕ) (ba : b < a) (U : Finset R)
        (hU : CoreAdmissible b (G.induce (U : Set R))) :
        ∃ L : ℕ, simpleResidualLower b U.card = some L ∧ L ≤ coreInducedEdgeCount G U := by
      obtain ⟨S,cs,ce,hS⟩ := front_context_transport c i (G.induce (U : Set R))
        (fun v : U => v.val.val) (Subtype.val_injective.comp Subtype.val_injective)
        (fun _ _ => Iff.rfl) b hU
      have cs' : S.card = U.card := cs.trans (Fintype.card_coe U)
      obtain ⟨L,ent,le⟩ := ih b ba S (by omega) hS
      rw [cs'] at ent
      rw [ce] at le
      exact ⟨L,ent,le⟩
    have small (b : ℕ) (ba : b < a) (U : Finset R)
        (hU : CoreAdmissible b (G.induce (U : Set R))) : U.card ≤ simpleRecurrenceMaxOrder b := by
      obtain ⟨L,ent,_⟩ := induceLower b ba U hU
      have size := Finset.card_le_univ U
      rw [Fintype.card_coe] at size
      have nR : R.card ≤ 145 := by
        simpa only [Vertex,Fintype.card_fin] using Finset.card_le_univ R
      exact orders b U.card L (by omega) (by omega) ent
    by_cases n0 : R.card = 0
    · exact ⟨0,by rw [n0]; exact zeros a hal,Nat.zero_le _⟩
    have ord := front_context_order c hc i G (fun v : R => v.val)
      Subtype.val_injective (fun _ _ => Iff.rfl) a adm
    rw [Fintype.card_coe] at ord
    have apos : 0 < a := by
      by_contra! h
      have aa : a = 0 := by omega
      rw [aa] at ord
      change R.card ≤ 0 at ord
      omega
    have en : 0 < R.card := by omega
    have hn : 0 < Fintype.card R := by rwa [Fintype.card_coe]
    letI : Nonempty R := Fintype.card_pos_iff.mp hn
    obtain ⟨p,hp⟩ := G.exists_minimal_degree_vertex
    have md (v : R) : G.degree p ≤ G.degree v := hp.symm.le.trans (G.minDegree_le_degree v)
    have hl : G.degree p < R.card := by
      simpa only [Fintype.card_coe] using G.degree_lt_card_verts p
    let C := Gᶜ.neighborFinset p
    have cm : C.card = R.card - 1 - G.degree p := by
      change (Gᶜ.neighborFinset p).card = _
      rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,Fintype.card_coe]
    have aeq : a-1+1 = a := by omega
    have ca := core_admissible_nonNeighbors G (a-1) (aeq.symm ▸ adm) p C (by
      intro z hz
      have h := (SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hz)
      exact ⟨h.1.symm,h.2⟩)
    obtain ⟨E,ee,cl⟩ := induceLower (a-1) (by omega) C ca
    rw [cm] at ee
    have chart := rows a R.card (G.degree p) E apos hal en ord hl ee
    have row := simplePivotRowSound G a E
      (simpleRecurrenceMaxOrder (a-2)) (simpleRecurrenceMaxOrder (a-3))
      adm p md cl (small (a-2) (by omega)) (small (a-3) (by omega))
    have bound : simpleRecurrenceRowBound a R.card (G.degree p) E ≤ colorEdgeCount c i R := by
      unfold simpleRecurrenceRowBound
      apply max_le
      · split
        · rename_i h
          have cg : Fintype.card R = 35 := (Fintype.card_coe R).trans h.2
          exact simpleResidualSingleSeed G cg (h.1 ▸ adm)
        · exact Nat.zero_le _
      · have mEq : (Gᶜ.neighborFinset p).card = R.card - 1 - G.degree p := cm
        change _ ≤ G.edgeFinset.card
        rw [← mEq]
        simpa only [Fintype.card_coe] using row
    cases enter : simpleResidualLower a R.card with
    | none =>
      simp only [enter] at chart
      have cap : colorEdgeCount c i R ≤ D R.card := hereditary_color_cap c hc i R
      exact (not_lt_of_ge (bound.trans cap) chart).elim
    | some L =>
      simp only [enter] at chart
      first | exact ⟨L,enter,chart.trans bound⟩ | exact ⟨L,rfl,chart.trans bound⟩

end EG617
