module
public import EG617.Core.CoverRowGeometry
public import EG617.Core.CoverH12

@[expose] public section
set_option autoImplicit false
attribute [local instance] Classical.propDecidable
open scoped BigOperators
namespace EG617
universe u
variable {V : Type u} [Fintype V]

/-- Frozen COVER, expressed with an actual maximizing regular pivot and the
original charge at every regular pivot. -/
theorem COVER_verified (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w)
    (energy : G.edgeFinset.card = 407 ∨ G.edgeFinset.card = 408) :
    let q := fun w : V => (G.induce (G.neighborFinset w : Set V))ᶜ.edgeFinset.card +
      ∑ z ∈ G.neighborFinset w, (G.degree z - 13)
    ∃ p, G.degree p = 13 ∧ (∀ w, G.degree w = 13 → q w ≤ q p) ∧
      (G.edgeFinset.card = 407 → 30 ≤ q p) ∧ (G.edgeFinset.card = 408 → 31 ≤ q p) :=
  (cover_h13_verified G hv ha hd energy).elim

/-- Every admissible 61-point graph with at most 408 edges has a vertex of degree at most eleven. -/
theorem cover_61_low_degree (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (energy : G.edgeFinset.card ≤ 408) :
    ∃ w, G.degree w ≤ 11 := by
  by_contra! no
  have hd (w : V) : 12 ≤ G.degree w := no w
  by_cases reg : ∃ p, G.degree p = 12
  · exact cover_h12_verified G hv ha hd reg energy
  have min13 (w : V) : 13 ≤ G.degree w := by
    have := hd w
    have neq (h : G.degree w = 12) := reg ⟨w,h⟩
    omega
  by_cases eqn : G.edgeFinset.card = 408
  · exact cover_h13_E408_empty G hv ha min13 eqn
  · exact cover_h13_edges_le_407_empty G hv ha min13 (by omega)

end EG617
