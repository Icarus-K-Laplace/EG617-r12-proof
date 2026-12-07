module
public import EG617.Core.CoverTerminal

@[expose] public section
set_option autoImplicit false
attribute [local instance] Classical.propDecidable
open scoped BigOperators

namespace EG617
universe u
variable {V : Type u} [Fintype V]

theorem front_clique_edge_count (G : SimpleGraph V) (K : Finset V) (cl : G.IsClique (K : Set V)) :
    coreInducedEdgeCount G K = K.card.choose 2 := by
  unfold coreInducedEdgeCount
  have top := SimpleGraph.induce_eq_top.mpr cl
  simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard]
  rw [top]
  have h := SimpleGraph.card_edgeFinset_top_eq_card_choose_two (V := (K : Set V))
  simpa only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,Set.ncard_coe_finset] using h

theorem front_block_external_neighbors (G : SimpleGraph V)
    (caps : ∀ S, coreInducedEdgeCount G S ≤ D S.card)
    (K : Finset V) (ck : K.card = 12) (cl : G.IsClique (K : Set V)) (w : V) (wk : w ∉ K) :
    (K.filter (G.Adj w)).card ≤ 1 := by
  classical
  have dj : Disjoint ({w} : Finset V) K := Finset.disjoint_singleton_left.mpr wk
  have split := core_edge_count_union G {w} K dj
  have cap := caps ({w} ∪ K)
  rw [Finset.card_union_of_disjoint dj,Finset.card_singleton,ck] at cap
  have edges := front_clique_edge_count G K cl
  rw [ck] at edges
  rw [adjCount_eq_sum_filter,Finset.sum_singleton] at split
  change _ ≤ 67 at cap
  change _ = 66 at edges
  omega

theorem front_block_independence_drop (G : SimpleGraph V) (U K : Finset V) (sub : K ⊆ U)
    (caps : ∀ S, coreInducedEdgeCount G S ≤ D S.card)
    (ck : K.card = 12) (cl : G.IsClique (K : Set V)) (a : ℕ) (small : a ≤ 11)
    (bound : ∀ I ⊆ U, G.IsIndepSet (I : Set V) → I.card ≤ a)
    (I : Finset V) (ii : I ⊆ U \ K) (ind : G.IsIndepSet (I : Set V)) : I.card + 1 ≤ a := by
  classical
  have iu : I ⊆ U := fun z hz => (Finset.mem_sdiff.mp (ii hz)).1
  have ci := bound I iu ind
  let R := I.biUnion (fun z => K.filter (G.Adj z))
  have budget := Finset.card_biUnion_le (s := I) (t := fun z => K.filter (G.Adj z))
  have rs := Finset.sum_le_sum (s := I) (g := fun _ => 1)
    (fun z hz => front_block_external_neighbors G caps K ck cl z (Finset.mem_sdiff.mp (ii hz)).2)
  simp only [Finset.sum_const,smul_eq_mul,mul_one] at rs
  obtain ⟨x,xk,xr⟩ : ∃ x ∈ K, x ∉ R := by
    by_contra! all
    have h := Finset.card_le_card (show K ⊆ R from fun z hz => all z hz)
    change R.card ≤ _ at budget
    omega
  have xi : x ∉ I := fun h => (Finset.mem_sdiff.mp (ii h)).2 xk
  have plus : G.IsIndepSet ((insert x I : Finset V) : Set V) := by
    have non (z : V) (hz : z ∈ I) : ¬ G.Adj z x := fun e =>
      xr (Finset.mem_biUnion.mpr ⟨z,hz,Finset.mem_filter.mpr ⟨xk,e⟩⟩)
    intro z hz w hw zw
    by_cases zx : z = x
    · subst z
      exact fun e => non w (Finset.mem_of_mem_insert_of_ne hw zw.symm) e.symm
    · have zi := Finset.mem_of_mem_insert_of_ne hz zx
      by_cases wx : w = x
      · subst w; exact non z zi
      · exact ind zi (Finset.mem_of_mem_insert_of_ne hw wx) zw
  have h := bound (insert x I) (Finset.insert_subset (sub xk) iu) plus
  rwa [Finset.card_insert_of_notMem xi] at h

/-- Extraction in the actual vertex type. The removed blocks are disjoint
by successive set difference and each costs 66 actual target edges. -/
theorem front_pack_to_admissible (G : SimpleGraph V)
    (caps : ∀ S, coreInducedEdgeCount G S ≤ D S.card) (a : ℕ) (small : a ≤ 11)
    (U : Finset V) (bound : ∀ I ⊆ U, G.IsIndepSet (I : Set V) → I.card ≤ a) :
    ∃ j ≤ a, ∃ R ⊆ U, R.card + 12*j = U.card ∧
      CoreAdmissible (a-j) (G.induce (R : Set V)) ∧
      coreInducedEdgeCount G R + 66*j ≤ coreInducedEdgeCount G U := by
  classical
  induction a generalizing U with
  | zero =>
    have eu : U = ∅ := by
      apply Finset.eq_empty_iff_forall_notMem.mpr
      intro z hz
      have h := bound {z} (Finset.singleton_subset_iff.mpr hz) (by
        intro x hx y hy ne
        simp only [Finset.coe_singleton,Set.mem_singleton_iff] at hx hy
        exact (ne (hx.trans hy.symm)).elim)
      simp at h
    subst U
    refine ⟨0,by decide,∅,Finset.Subset.rfl,by simp,?_,by simp⟩
    refine ⟨?_,?_,?_⟩
    · intro I _
      have h := Finset.card_le_univ I
      simpa using h
    · intro I _
      have h := Finset.card_le_univ I
      simp at h
      omega
    · intro T
      rw [core_induced_edge_count_image]
      have h := caps (T.image (fun x => x.val))
      rwa [Finset.card_image_of_injective _ Subtype.val_injective] at h
  | succ a ih =>
    by_cases found : ∃ K ⊆ U, K.card = 12 ∧ G.IsClique (K : Set V)
    · obtain ⟨K,sub,ck,cl⟩ := found
      have next (I : Finset V) (ii : I ⊆ U \ K) (ind : G.IsIndepSet (I : Set V)) : I.card ≤ a := by
        have h := front_block_independence_drop G U K sub caps ck cl (a+1) small bound I ii ind
        omega
      obtain ⟨j,ja,R,rs,cr,adm,er⟩ := ih (by omega) (U \ K) next
      have count := Finset.card_sdiff_add_card_eq_card sub
      have dj : Disjoint K (U \ K) := Finset.disjoint_sdiff
      have split := core_edge_count_union G K (U \ K) dj
      rw [Finset.union_sdiff_of_subset sub] at split
      have block := front_clique_edge_count G K cl
      rw [ck] at block
      change coreInducedEdgeCount G K = 66 at block
      exact ⟨j+1,by omega,R,fun w hw => (Finset.mem_sdiff.mp (rs hw)).1,by omega,
        by simpa using adm,by omega⟩
    · refine ⟨0,by omega,U,Finset.Subset.rfl,by simp,?_,by simp⟩
      simp only [Nat.sub_zero]
      refine ⟨?_,?_,?_⟩
      · intro I hi
        let J := I.image (fun x : U => x.val)
        have ju : J ⊆ U := by
          intro z hz
          obtain ⟨w,_,rfl⟩ := Finset.mem_image.mp hz
          exact w.property
        have h := bound J ju (by
          intro x hx y hy xy e
          obtain ⟨v,hv,rfl⟩ := Finset.mem_image.mp hx
          obtain ⟨w,hw,rfl⟩ := Finset.mem_image.mp hy
          exact hi hv hw (fun eq => xy (congrArg Subtype.val eq)) e)
        rwa [show J.card = I.card from Finset.card_image_of_injective _ Subtype.val_injective] at h
      · intro I cl
        by_contra! big
        obtain ⟨T,ti,ct⟩ := Finset.exists_subset_card_eq (show 12 ≤ I.card by omega)
        let K := T.image (fun x : U => x.val)
        have sub : K ⊆ U := by
          intro z hz
          obtain ⟨w,_,rfl⟩ := Finset.mem_image.mp hz
          exact w.property
        apply found
        refine ⟨K,sub,(Finset.card_image_of_injective _ Subtype.val_injective).trans ct,?_⟩
        intro x hx y hy xy
        obtain ⟨v,hv,rfl⟩ := Finset.mem_image.mp hx
        obtain ⟨w,hw,rfl⟩ := Finset.mem_image.mp hy
        exact cl (ti hv) (ti hw) (fun eq => xy (congrArg Subtype.val eq))
      · intro T
        rw [core_induced_edge_count_image]
        have h := caps (T.image (fun x : U => x.val))
        rwa [Finset.card_image_of_injective _ Subtype.val_injective] at h

end EG617
