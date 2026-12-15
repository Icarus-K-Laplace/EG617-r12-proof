module

public import Mathlib.Combinatorics.SimpleGraph.Basic

@[expose] public section

set_option autoImplicit false

namespace EG617Palomar

/-- Every edge coloring of the complete graph on 145 vertices with 12 colors
has a 13-vertex subset whose induced edges omit at least one color.
Edges are unordered pairs of distinct vertices. -/
theorem r12 :
    ∀ c : ({e : Sym2 (Fin 145) // ¬ e.IsDiag} → Fin 12),
      ∃ S : Finset (Fin 145), S.card = 13 ∧
        ∃ i : Fin 12, ∀ e : {e : Sym2 (Fin 145) // ¬ e.IsDiag},
          (∀ v, v ∈ e.val → v ∈ S) → c e ≠ i := by
  sorry

end EG617Palomar
