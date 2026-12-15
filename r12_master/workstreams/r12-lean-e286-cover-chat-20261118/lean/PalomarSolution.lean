module

public import EG617.Frontend.RecurrenceCheck
public import Mathlib.Combinatorics.SimpleGraph.Basic

@[expose] public section

set_option autoImplicit false

namespace EG617Palomar

/-- Candidate public statement wrapper for the audited fixed r=12 theorem. -/
theorem r12 :
    ∀ c : ({e : Sym2 (Fin 145) // ¬ e.IsDiag} → Fin 12),
      ∃ S : Finset (Fin 145), S.card = 13 ∧
        ∃ i : Fin 12, ∀ e : {e : Sym2 (Fin 145) // ¬ e.IsDiag},
          (∀ v, v ∈ e.val → v ∈ S) → c e ≠ i := by
  exact EG617.originalProblem_iff_missingColor.mp EG617.eg617_r12

end EG617Palomar
