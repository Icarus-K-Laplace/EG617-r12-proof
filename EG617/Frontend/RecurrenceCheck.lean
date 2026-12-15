module
public import EG617.Frontend.RecurrenceData

@[expose] public section
set_option autoImplicit false
set_option maxRecDepth 8192
set_option maxHeartbeats 0
namespace EG617

def simpleOrderAt (a n : ℕ) : Prop :=
  match simpleResidualLower a n with
  | none => True
  | some _ => n ≤ simpleRecurrenceMaxOrder a

instance (a n : ℕ) : Decidable (simpleOrderAt a n) := by
  unfold simpleOrderAt
  split <;> infer_instance

theorem simpleOrderGrid : ∀ (a : Fin 12) (n : Fin 146), simpleOrderAt a.val n.val := by
  decide +kernel

theorem simpleOrdersVerified : SimpleTableOrderCheck := by
  intro a n E ah nh ent
  have h := simpleOrderGrid ⟨a,by omega⟩ ⟨n,by omega⟩
  change simpleOrderAt a n at h
  simpa only [simpleOrderAt,ent] using h

theorem simpleZeroGrid : ∀ a : Fin 12, simpleResidualLower a.val 0 = some 0 := by
  decide +kernel

theorem simpleZerosVerified : SimpleTableZeroCheck := by
  intro a ah
  exact simpleZeroGrid ⟨a,by omega⟩

def simpleRowAt (a n h : ℕ) : Prop :=
  if n ≤ frontMaxOrder a then
    match simpleResidualLower (a-1) (n-1-h) with
    | none => True
    | some E =>
      match simpleResidualLower a n with
      | none => D n < simpleRecurrenceRowBound a n h E
      | some L => L ≤ simpleRecurrenceRowBound a n h E
  else True

instance (a n h : ℕ) : Decidable (simpleRowAt a n h) := by
  unfold simpleRowAt
  split
  · split
    · infer_instance
    · split <;> infer_instance
  · infer_instance

theorem simpleRowGrid : ∀ (a : Fin 11) (n : Fin 146) (h : Fin n.val),
    simpleRowAt (a.val+1) n.val h.val := by
  intro a
  fin_cases a <;> decide +kernel

theorem simpleRowsVerified : SimpleTableRowCheck := by
  intro a n h E ap ah _ nh hn ent
  have nmax : n ≤ 145 := by
    have le : frontMaxOrder a ≤ 145 := by
      by_cases big : 5 ≤ a
      · obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le big
        rw [Nat.add_comm]
        change (145 : ℕ) ≤ 145
        exact le_rfl
      · interval_cases a <;> decide
    exact nh.trans le
  have ar : a-1+1=a := by omega
  have row := simpleRowGrid ⟨a-1,by omega⟩ ⟨n,by omega⟩ ⟨h,hn⟩
  change simpleRowAt (a-1+1) n h at row
  rw [ar] at row
  cases entry : simpleResidualLower a n <;>
    simpa only [simpleRowAt,ite_eq_left nh,ent,entry] using row

/-- Closing the authentic table, rather than trusting its stored numbers. -/
theorem simpleResidualTableSound : FrontResidualTableSound simpleResidualLower :=
  simpleTableSoundOfChecks simpleOrdersVerified simpleZerosVerified simpleRowsVerified

/-- Every 12-edge-coloring of K145 has a 13-set missing at least one color. -/
theorem eg617_r12 : EG617R12Statement :=
  front_R12_of_simple_table_sound simpleResidualTableSound

end EG617
