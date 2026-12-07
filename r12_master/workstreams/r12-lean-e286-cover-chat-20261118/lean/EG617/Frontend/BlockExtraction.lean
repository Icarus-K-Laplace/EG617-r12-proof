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
      have h : I.card ≤ 0 := by simpa using Finset.card_le_univ I
      exact h.trans (Nat.zero_le 11)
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

/-- A twelve-clique can itself serve as the initial block in the regular
case. A twelve-set independent outside it would allow exchanging a point
for a vertex with no neighbor in the block and at most one in the set. -/
theorem front_regular_block_residual (G : SimpleGraph V) (hv : Fintype.card V = 145)
    (caps : ∀ S, coreInducedEdgeCount G S ≤ D S.card) (md : ∀ z, G.degree z ≤ 12)
    (indep : CoreIndependenceBound 12 G) (K : Finset V) (ck : K.card = 12)
    (cl : G.IsClique (K : Set V)) (I : Finset V) (ii : I ⊆ Kᶜ) (ind : G.IsIndepSet (I : Set V)) :
    I.card ≤ 11 := by
  classical
  by_contra! big
  have ci : I.card = 12 := by have := indep I ind; omega
  let R := (K ∪ I)ᶜ
  have dj : Disjoint K I := Finset.disjoint_left.mpr (fun x xk xi => Finset.mem_compl.mp (ii xi) xk)
  have cr : R.card = 121 := by
    dsimp only [R]; rw [Finset.card_compl,Finset.card_union_of_disjoint dj,ck,ci,hv]
  have total (U : Finset V) (cu : U.card = 12) : (∑ z ∈ U, G.degree z) ≤ 144 := by
    have h := Finset.sum_le_sum (s := U) (g := fun _ => 12) (fun z _ => md z)
    simpa only [Finset.sum_const,smul_eq_mul,cu] using h
  have smallK : adjCount G K Kᶜ ≤ 12 := by
    have led := adjCount_union_right G K K Kᶜ disjoint_compl_right
    rw [Finset.union_compl,adjCount_right_univ,adjCount_self] at led
    have ek := front_clique_edge_count G K cl
    rw [ck] at ek
    change coreInducedEdgeCount G K = 66 at ek
    have := total K ck
    omega
  have rk : R ⊆ Kᶜ := by
    intro w wr
    exact Finset.mem_compl.mpr (fun wk => Finset.mem_compl.mp wr (Finset.mem_union_left _ wk))
  have costK : adjCount G R K ≤ 12 := by
    rw [adjCount_symm]
    apply le_trans _ smallK
    rw [adjCount_eq_sum_filter,adjCount_eq_sum_filter]
    exact Finset.sum_le_sum (fun z _ => Finset.card_le_card (Finset.filter_subset_filter _ rk))
  have costI : adjCount G R I ≤ 144 := by
    rw [adjCount_symm]
    exact (adjCount_le_sum_degrees G I R).trans (total I ci)
  obtain ⟨w,wr,wk,wi⟩ : ∃ w ∈ R, (K.filter (G.Adj w)).card = 0 ∧ (I.filter (G.Adj w)).card ≤ 1 := by
    by_contra! no
    have each (z : V) (zr : z ∈ R) :
        2 ≤ (K.filter (G.Adj z)).card + (K.filter (G.Adj z)).card + (I.filter (G.Adj z)).card := by
      by_cases zero : (K.filter (G.Adj z)).card = 0
      · have := no z zr zero; omega
      · omega
    have count := Finset.sum_le_sum each
    simp only [Finset.sum_const,smul_eq_mul,cr,Finset.sum_add_distrib] at count
    rw [adjCount_eq_sum_filter] at costK costI
    omega
  let H := I.filter (G.Adj w)
  have hsub : H ⊆ I := Finset.filter_subset _ _
  have hcard := Finset.card_sdiff_add_card_eq_card hsub
  change H.card ≤ 1 at wi
  obtain ⟨T,ts,ct⟩ := Finset.exists_subset_card_eq (show 11 ≤ (I \ H).card by omega)
  have ti : T ⊆ I := fun z hz => (Finset.mem_sdiff.mp (ts hz)).1
  have ww : w ∉ I := fun h => Finset.mem_compl.mp wr (Finset.mem_union_right _ h)
  have wt : w ∉ T := fun h => ww (ti h)
  let J := insert w T
  have cj : J.card = 12 := by rw [Finset.card_insert_of_notMem wt,ct]
  have ji : G.IsIndepSet (J : Set V) := by
    intro x hx y hy xy
    have none (z : V) (zt : z ∈ T) : ¬ G.Adj w z := fun e =>
      (Finset.mem_sdiff.mp (ts zt)).2 (Finset.mem_filter.mpr ⟨ti zt,e⟩)
    by_cases eq : x = w
    · subst x
      exact none y (Finset.mem_of_mem_insert_of_ne hy xy.symm)
    · have xt := Finset.mem_of_mem_insert_of_ne hx eq
      by_cases eq' : y = w
      · subst y; exact fun e => none x xt e.symm
      · exact ind (ti xt) (ti (Finset.mem_of_mem_insert_of_ne hy eq')) xy
  let L := T.biUnion (fun z => K.filter (G.Adj z))
  have limit := Finset.card_biUnion_le (s := T) (t := fun z => K.filter (G.Adj z))
  have weight := Finset.sum_le_sum (s := T) (g := fun _ => 1) (fun z hz =>
    front_block_external_neighbors G caps K ck cl z (Finset.mem_compl.mp (ii (ti hz))))
  simp only [Finset.sum_const,smul_eq_mul,mul_one,ct] at weight
  obtain ⟨x,xk,xl⟩ : ∃ x ∈ K, x ∉ L := by
    by_contra! all
    have count := Finset.card_le_card (show K ⊆ L from fun z hz => all z hz)
    change L.card ≤ _ at limit
    omega
  have nwx : ¬G.Adj w x := by
    intro e
    have h := Finset.card_pos.mpr (show (K.filter (G.Adj w)).Nonempty from ⟨x,Finset.mem_filter.mpr ⟨xk,e⟩⟩)
    omega
  have non (z : V) (hz : z ∈ J) : z ≠ x ∧ ¬G.Adj x z := by
    rcases Finset.mem_insert.mp hz with rfl | zt
    · exact ⟨fun eq => Finset.mem_compl.mp (rk wr) (eq ▸ xk),fun e => nwx e.symm⟩
    · exact ⟨fun eq => Finset.mem_compl.mp (ii (ti zt)) (eq ▸ xk),
        fun e => xl (Finset.mem_biUnion.mpr ⟨z,zt,Finset.mem_filter.mpr ⟨xk,e.symm⟩⟩)⟩
  have contradiction := core_independence_nonNeighbors G 11 indep x J non ji
  omega

/-- Exact closed-neighborhood ledger for a minimum-degree pivot of any degree. -/
theorem front_pivot_energy (G : SimpleGraph V) (p : V) (hd : ∀ z, G.degree p ≤ G.degree z) :
    let h := G.degree p
    let A := G.neighborFinset p
    G.edgeFinset.card = (h+1).choose 2 + coreInducedEdgeCount Gᶜ A +
      (∑ z ∈ A, (G.degree z - h)) + coreInducedEdgeCount G (Gᶜ.neighborFinset p) := by
  classical
  let h := G.degree p
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  have ca : A.card = h := SimpleGraph.card_neighborFinset_eq_degree G p
  obtain ⟨e,d⟩ := core_shell_edge_degree_ledger G p
  change G.edgeFinset.card = coreInducedEdgeCount G C + h + coreInducedEdgeCount G A + adjCount G A C at e
  change (∑ z ∈ A, G.degree z) = h + 2*coreInducedEdgeCount G A + adjCount G A C at d
  have sum : (∑ z ∈ A, (G.degree z - h)) + ∑ _z ∈ A, h = ∑ z ∈ A, G.degree z := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl (fun z _ => Nat.sub_add_cancel (hd z))
  simp only [Finset.sum_const,smul_eq_mul,ca] at sum
  have comp := core_induced_compl_edge_count G A
  rw [ca] at comp
  have sq (m : ℕ) : m*m = 2*m.choose 2 + m := by
    induction m with
    | zero => decide
    | succ m ih =>
      simp only [Nat.succ_mul,Nat.mul_succ,Nat.choose_succ_succ,Nat.choose_one_right]
      omega
  have step : (h+1).choose 2 = h + h.choose 2 := by rw [Nat.choose_succ_succ,Nat.choose_one_right]
  have sqh := sq h
  change G.edgeFinset.card = (h+1).choose 2 + coreInducedEdgeCount Gᶜ A + (∑ z ∈ A, (G.degree z - h)) + coreInducedEdgeCount G C
  omega

theorem front_closed_shell_defect (G : SimpleGraph V) (p : V)
    (caps : ∀ U, coreInducedEdgeCount G U ≤ D U.card) :
    (G.degree p + 1).choose 2 ≤ D (G.degree p+1) + coreInducedEdgeCount Gᶜ (G.neighborFinset p) := by
  classical
  let A := G.neighborFinset p
  have ca : A.card = G.degree p := SimpleGraph.card_neighborFinset_eq_degree G p
  have dj : Disjoint ({p} : Finset V) A := Finset.disjoint_singleton_left.mpr (by simp [A])
  have cap := caps ({p} ∪ A)
  rw [Finset.card_union_of_disjoint dj,Finset.card_singleton,ca, Nat.add_comm 1] at cap
  have edges := core_edge_count_union G {p} A dj
  have row : adjCount G {p} A = G.degree p := by
    rw [adjCount_eq_sum_filter,Finset.sum_singleton,Finset.filter_eq_self.mpr
      (fun z hz => (SimpleGraph.mem_neighborFinset G p z).mp hz),ca]
  have comp := core_induced_compl_edge_count G A
  rw [ca] at comp
  change (G.degree p + 1).choose 2 ≤ D (G.degree p+1) + coreInducedEdgeCount Gᶜ A
  rw [Nat.choose_succ_succ,Nat.choose_one_right]
  omega

end EG617
