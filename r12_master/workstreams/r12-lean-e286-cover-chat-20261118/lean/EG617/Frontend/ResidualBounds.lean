module
public import EG617.Frontend.Context49
public import EG617.Frontend.BlockExtraction

@[expose] public section
set_option autoImplicit false
attribute [local instance] Classical.propDecidable
open scoped BigOperators
namespace EG617
universe u
variable {V : Type u} [Fintype V]

/-- Numerical maximum orders used in the recurrence. The last case
uses only the 145 vertices of the original graph. -/
def frontMaxOrder : ℕ → ℕ
  | 0 => 0
  | 1 => 11
  | 2 => 23
  | 3 => 36
  | 4 => 48
  | _ => 145

theorem front_context_iso (c : EdgeColoring) (i : Color) (G : SimpleGraph V)
    (f : V → Vertex) (inj : Function.Injective f)
    (adj : ∀ x y, G.Adj x y ↔ (colorGraph c i).Adj (f x) (f y)) :
    let S := (Finset.univ : Finset V).image f
    Nonempty (G ≃g inducedColorGraph c i S) := by
  classical
  let S := (Finset.univ : Finset V).image f
  let g : V → S := fun x => ⟨f x,Finset.mem_image.mpr ⟨x,Finset.mem_univ _,rfl⟩⟩
  have bij : Function.Bijective g := by
    constructor
    · intro x y h; exact inj (congrArg (fun w : S => w.val) h)
    · intro y
      obtain ⟨x,_,e⟩ := Finset.mem_image.mp y.property
      exact ⟨x,Subtype.ext e⟩
  exact ⟨{toEquiv := Equiv.ofBijective g bij, map_rel_iff' := by intro x y; exact (adj x y).symm}⟩

theorem front_context_order (c : EdgeColoring) (hc : ValidColoring c) (i : Color)
    (G : SimpleGraph V) (f : V → Vertex) (inj : Function.Injective f)
    (adj : ∀ x y, G.Adj x y ↔ (colorGraph c i).Adj (f x) (f y))
    (a : ℕ) (ha : CoreAdmissible a G) : Fintype.card V ≤ frontMaxOrder a := by
  classical
  by_cases large : 5 ≤ a
  · have val : frontMaxOrder a = 145 := by
      obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le large
      rw [Nat.add_comm]; rfl
    rw [val]; exact Fintype.card_le_of_injective _ inj
  have one (T : Finset V) : T.card ≤ Fintype.card V := Finset.card_le_univ T
  interval_cases a
  · by_contra! bad
    have pos : 0 < Fintype.card V := bad
    obtain ⟨w⟩ := Fintype.card_pos_iff.mp pos
    have h := ha.1 {w} (by
      intro x hx y hy ne
      simp only [Finset.coe_singleton,Set.mem_singleton_iff] at hx hy
      exact (ne (hx.trans hy.symm)).elim)
    simp at h
  · have cl : G.IsClique ((Finset.univ : Finset V) : Set V) := by
      intro x _ y _ ne
      by_contra m
      have h := ha.1 {x,y} (by
        intro u hu v hv uv
        simp only [Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at hu hv
        rcases hu with rfl|rfl <;> rcases hv with rfl|rfl <;> first | contradiction | exact m | exact fun e => m e.symm)
      rw [Finset.card_pair ne] at h
      omega
    simpa only [Finset.card_univ, frontMaxOrder] using ha.2.1 Finset.univ cl
  · by_contra! big
    obtain ⟨T,_,ct⟩ := Finset.exists_subset_card_eq (show 24 ≤ (Finset.univ : Finset V).card by
      rw [Finset.card_univ]; exact big)
    exact core_R224_empty_of_card _ ((Fintype.card_coe T).trans ct) (core_admissible_induce G 2 ha T)
  · by_contra! big
    obtain ⟨T,_,ct⟩ := Finset.exists_subset_card_eq (show 37 ≤ (Finset.univ : Finset V).card by
      rw [Finset.card_univ]; exact big)
    exact core_R337_empty_of_card _ ((Fintype.card_coe T).trans ct) (core_admissible_induce G 3 ha T)
  · by_contra! big
    obtain ⟨T,_,ct⟩ := Finset.exists_subset_card_eq (show 49 ≤ (Finset.univ : Finset V).card by
      rw [Finset.card_univ]; exact big)
    let emb := fun x : T => f x.val
    have ei : Function.Injective emb := inj.comp Subtype.val_injective
    obtain ⟨iso⟩ := front_context_iso c i (G.induce (T : Set V)) emb ei (fun x y => adj x y)
    let S := (Finset.univ : Finset T).image emb
    have cs : S.card = 49 := (Finset.card_image_of_injective _ ei).trans
      (Finset.card_univ.trans ((Fintype.card_coe T).trans ct))
    exact contextual_R449_empty c hc i S cs (core_admissible_pull_iso iso.symm 4 (core_admissible_induce G 4 ha T))

theorem front_row_capacity_of_induced_bound
    (G : SimpleGraph V) (a M : ℕ) (ha : CoreAdmissible a G) (I C : Finset V)
    (dis : Disjoint I C) (ind : G.IsIndepSet (I : Set V))
    (bound : ∀ U : Finset V, CoreAdmissible (a - I.card) (G.induce (U : Set V)) → U.card ≤ M) :
    C.card ≤ adjCount G I C + M := by
  classical
  let R := I.biUnion (fun z => C.filter (G.Adj z))
  let U := C \ R
  have sub : R ⊆ C := by
    intro z hz
    obtain ⟨_,_,h⟩ := Finset.mem_biUnion.mp hz
    exact (Finset.mem_filter.mp h).1
  have adm : CoreAdmissible (a-I.card) (G.induce (U : Set V)) := by
    refine ⟨?_,(core_admissible_induce G a ha U).2⟩
    intro T hi
    let J := T.image (fun z : U => z.val)
    have js : J ⊆ U := by
      intro z hz
      obtain ⟨w,_,rfl⟩ := Finset.mem_image.mp hz
      exact w.property
    have ji : G.IsIndepSet (J : Set V) := by
      intro x hx y hy xy e
      obtain ⟨v,hv,rfl⟩ := Finset.mem_image.mp hx
      obtain ⟨w,hw,rfl⟩ := Finset.mem_image.mp hy
      exact hi hv hw (fun eq => xy (congrArg Subtype.val eq)) e
    have h := cover_uncovered_independent_bound G ha I C dis ind J js ji
    have cj : J.card = T.card := Finset.card_image_of_injective _ Subtype.val_injective
    omega
  have cap := bound U adm
  have edges := Finset.card_biUnion_le (s := I) (t := fun z => C.filter (G.Adj z))
  rw [← adjCount_eq_sum_filter] at edges
  change R.card ≤ _ at edges
  have eqn := Finset.card_sdiff_add_card_eq_card sub
  change U.card + R.card = _ at eqn
  omega

theorem front_context_row_capacity (c : EdgeColoring) (hc : ValidColoring c) (i : Color)
    (G : SimpleGraph V) (f : V → Vertex) (inj : Function.Injective f)
    (adj : ∀ x y, G.Adj x y ↔ (colorGraph c i).Adj (f x) (f y))
    (a : ℕ) (ha : CoreAdmissible a G) (I C : Finset V) (dis : Disjoint I C)
    (ind : G.IsIndepSet (I : Set V)) :
    C.card ≤ adjCount G I C + frontMaxOrder (a-I.card) := by
  classical
  apply front_row_capacity_of_induced_bound G a _ ha I C dis ind
  intro U adm
  have cap := front_context_order c hc i (G.induce (U : Set V)) (fun z => f z.val)
    (inj.comp Subtype.val_injective) (fun x y => adj x y) (a-I.card) adm
  change Fintype.card U ≤ _ at cap
  simpa only [Fintype.card_coe] using cap

/-- A small independent set consumes capacity in the core and forces enough
cross-edges to be paid by the hereditary cap on the enlarged core. -/
theorem front_row_constraints_of_induced_bound
    (G : SimpleGraph V) (a M : ℕ) (ha : CoreAdmissible a G) (I C : Finset V) (dis : Disjoint I C)
    (ind : G.IsIndepSet (I : Set V))
    (bound : ∀ U : Finset V, CoreAdmissible (a - I.card) (G.induce (U : Set V)) → U.card ≤ M) :
    let b := C.card - M
    b ≤ adjCount G I C ∧ coreInducedEdgeCount G C + b ≤ D (I.card + C.card) := by
  classical
  dsimp only
  have row := front_row_capacity_of_induced_bound G a M ha I C dis ind bound
  have lower : C.card - M ≤ adjCount G I C := by omega
  have split := core_edge_count_union G I C dis
  have cap := ha.2.2 (I ∪ C)
  rw [Finset.card_union_of_disjoint dis] at cap
  exact ⟨lower, by omega⟩

/-- Recurrence input from a missing shell edge or triangle. The same theorem
handles both sizes. The smaller-order bound is supplied explicitly. -/
theorem front_pivot_constraints_of_induced_bound
    (G : SimpleGraph V) (a M : ℕ) (ha : CoreAdmissible a G) (p : V) (hd : ∀ z, G.degree p ≤ G.degree z)
    (I : Finset V) (sub : I ⊆ G.neighborFinset p) (ind : G.IsIndepSet (I : Set V))
    (bound : ∀ U : Finset V, CoreAdmissible (a - I.card) (G.induce (U : Set V)) → U.card ≤ M) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let b := C.card - M
    let q := coreInducedEdgeCount Gᶜ A + ∑ z ∈ A, (G.degree z - G.degree p)
    b ≤ q + coreInducedEdgeCount Gᶜ I ∧
      coreInducedEdgeCount G C + b ≤ D (I.card + C.card) := by
  classical
  dsimp only
  let C := Gᶜ.neighborFinset p
  have dis : Disjoint I C := Finset.disjoint_left.mpr (fun v hin hc' =>
    ((SimpleGraph.compl_adj G p v).mp ((SimpleGraph.mem_neighborFinset Gᶜ p v).mp hc')).2
      ((SimpleGraph.mem_neighborFinset G p v).mp (sub hin)))
  obtain ⟨row, cap⟩ := front_row_constraints_of_induced_bound G a M ha I C dis ind bound
  have charge := cover_pivot_subset_charge G p rfl hd I sub
  dsimp only at charge row cap
  refine ⟨?_, cap⟩
  dsimp only [C] at row ⊢
  omega

end EG617
