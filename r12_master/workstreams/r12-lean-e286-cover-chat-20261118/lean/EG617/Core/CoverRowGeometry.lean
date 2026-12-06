module

public import EG617.Core.CoverPivotFloor

@[expose] public section
set_option autoImplicit false
attribute [local instance] Classical.propDecidable
open scoped BigOperators
namespace EG617
universe u
variable {V : Type u} [Fintype V]


/-- Section 11 of COVER. Distinct actual row triangles are disjoint and anticomplete.
The multiplicity in the degree formula counts pivots with precisely that row. -/
theorem cover_408_distinct_row_geometry (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (K : Finset V) (ck : K.card = 11) (cl : G.IsClique (K : Set V))
    (views : ∀ w ∈ K, G.degree w = 13 ∧
      (G.induce (G.neighborFinset w : Set V))ᶜ.edgeFinset.card +
        (∑ z ∈ G.neighborFinset w, (G.degree z - 13)) = 30) :
    let row := fun v => G.neighborFinset v \ K
    let rows := K.image row
    let owners := fun T => K.filter (fun w => row w = T)
    (∀ T ∈ rows, T.card = 3 ∧ 0 < (owners T).card ∧ (owners T).card ≤ 3 ∧
      ∀ x ∈ T, G.degree x = 12 + (owners T).card) ∧
    (∀ T ∈ rows, ∀ U ∈ rows, T ≠ U → Disjoint T U ∧ ∀ x ∈ T, ∀ y ∈ U, ¬ G.Adj x y) := by
  classical
  let row := fun v => G.neighborFinset v \ K
  let owners := fun T => K.filter (fun w => row w = T)
  have size (v : V) (vk : v ∈ K) : (row v).card = 3 :=
    (cover_408_clique_row G hv ha hd energy K ck cl v vk (views v vk).1 (views v vk).2).1
  have profile (v : V) (vk : v ∈ K) : 0 < (owners (row v)).card ∧ (owners (row v)).card ≤ 3 ∧
      ∀ h ∈ row v, K.filter (G.Adj h) = owners (row v) ∧ G.degree h = 12 + (owners (row v)).card := by
    obtain ⟨O,ok,vo,co,own⟩ := cover_408_row_owners G hv ha hd energy K ck cl v vk (views v vk).1 (views v vk).2
    have eqn : O = owners (row v) := by
      ext w
      constructor
      · intro wo
        have wk := ok wo
        refine Finset.mem_filter.mpr ⟨wk,?_⟩
        symm
        apply Finset.eq_of_subset_of_card_le _ ((size w wk).trans (size v vk).symm).le
        intro z zv
        have wz := wo
        rw [← (own z zv).1] at wz
        exact Finset.mem_sdiff.mpr ⟨(SimpleGraph.mem_neighborFinset G w z).mpr
          (Finset.mem_filter.mp wz).2.symm,(Finset.mem_sdiff.mp zv).2⟩
      · intro wh
        obtain ⟨wk,same⟩ := Finset.mem_filter.mp wh
        obtain ⟨z,zv⟩ := Finset.card_pos.mp (show 0 < (row v).card by rw [size v vk]; decide)
        have zw : z ∈ row w := same.symm ▸ zv
        rw [← (own z zv).1]
        exact Finset.mem_filter.mpr ⟨wk,((SimpleGraph.mem_neighborFinset G w z).mp (Finset.mem_sdiff.mp zw).1).symm⟩
    rw [← eqn]
    exact ⟨Finset.card_pos.mpr ⟨v,vo⟩,co,own⟩
  constructor
  · intro T ht
    obtain ⟨v,vk,rfl⟩ := Finset.mem_image.mp ht
    obtain ⟨pos,upper,deg⟩ := profile v vk
    exact ⟨size v vk,pos,upper,fun x hx => (deg x hx).2⟩
  · intro T ht U hu diff
    obtain ⟨v,vk,rfl⟩ := Finset.mem_image.mp ht
    obtain ⟨w,wk,rfl⟩ := Finset.mem_image.mp hu
    change row v ≠ row w at diff
    have prof := (profile v vk).2.2
    have absent (x : V) (xv : x ∈ row v) : ¬G.Adj w x := by
      intro wx
      have owns : w ∈ K.filter (G.Adj x) := Finset.mem_filter.mpr ⟨wk,wx.symm⟩
      rw [(prof x xv).1] at owns
      exact diff (Finset.mem_filter.mp owns).2.symm
    refine ⟨Finset.disjoint_left.mpr (fun x xv xw => absent x xv
      ((SimpleGraph.mem_neighborFinset G w x).mp (Finset.mem_sdiff.mp xw).1)),?_⟩
    intro x xv y yw e
    have xk := (Finset.mem_sdiff.mp xv).2
    have yk := (Finset.mem_sdiff.mp yw).2
    have wy := (SimpleGraph.mem_neighborFinset G w y).mp (Finset.mem_sdiff.mp yw).1
    let O := owners (row v)
    let C := Gᶜ.neighborFinset w
    have outs (z : V) (wz : G.Adj w z) : z ∉ C := fun h =>
      ((SimpleGraph.compl_adj G w z).mp ((SimpleGraph.mem_neighborFinset Gᶜ w z).mp h)).2 wz
    have xc : x ∈ C := (SimpleGraph.mem_neighborFinset Gᶜ w x).mpr ((SimpleGraph.compl_adj G w x).mpr
      ⟨fun h => xk (h ▸ wk),absent x xv⟩)
    have notO : y ∉ O := fun h => yk (Finset.mem_filter.mp h).1
    have dis : Disjoint (insert y O) C := Finset.disjoint_left.mpr (by
      intro z hz zc
      rcases Finset.mem_insert.mp hz with rfl|zo
      · exact outs _ wy zc
      · obtain ⟨zk,eqn⟩ := Finset.mem_filter.mp zo
        have wz : w ≠ z := fun h => diff (h ▸ eqn.symm)
        exact outs z (cl wk zk wz) zc)
    have inN : insert y O ⊆ G.neighborFinset x := by
      apply Finset.insert_subset ((SimpleGraph.mem_neighborFinset G x y).mpr e)
      intro z zo
      have hz : z ∈ K.filter (G.Adj x) := (prof x xv).1.symm ▸ zo
      exact (SimpleGraph.mem_neighborFinset G x z).mpr (Finset.mem_filter.mp hz).2
    obtain ⟨wr,q⟩ := views w wk
    obtain ⟨_,_,led⟩ := cover_h13_pivot_floor_ledger G hv ha hd w wr
    have he : coreInducedEdgeCount G (Gᶜ.neighborFinset w) ≤ 288 := by omega
    have lim := cover_small_core_outside_budget G hv ha w wr he x xc (insert y O) dis inN
    rw [Finset.card_insert_of_notMem notO] at lim
    have deg : G.degree x = 12 + O.card := (prof x xv).2
    omega


/-- The 408-edge layer has no regular pivot of charge 30. -/
theorem cover_h13_E408_no_charge_thirty (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) :
    (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) ≠ 30 := by
  classical
  intro q30
  obtain ⟨K,_,ck,cl,views⟩ := cover_408_q30_regular_views G hv ha hd energy p hp q30
  let row := fun v => G.neighborFinset v \ K
  let rows := K.image row
  let W := rows.biUnion id
  let bad := Finset.univ.filter (fun w : V => 13 < G.degree w)
  let used := (K ∪ W) ∪ bad
  let R := (Finset.univ : Finset V) \ used
  obtain ⟨geom,apart⟩ := cover_408_distinct_row_geometry G hv ha hd energy K ck cl views
  have sizes (T : Finset V) (ht : T ∈ rows) : T.card = 3 := (geom T ht).1
  have own := Finset.card_le_mul_card_image (f := row) K 3 (fun T ht => (geom T ht).2.2.1)
  change K.card ≤ 3 * rows.card at own
  have lo : 4 ≤ rows.card := by omega
  have hi : rows.card ≤ 5 := by
    have h := cover_row_transversal_budget G ha rows ∅ (by simp) apart (by
      intro T ht
      obtain ⟨x,hx⟩ := Finset.card_pos.mp (show 0 < T.card by rw [sizes T ht]; decide)
      exact ⟨x,hx,by simp,by simp⟩)
    simpa using h
  have cw : W.card ≤ 15 := by
    have bound := Finset.card_biUnion_le (s := rows) (t := id)
    change W.card ≤ ∑ T ∈ rows, T.card at bound
    have mx := Finset.sum_le_sum (s := rows) (fun T ht => (sizes T ht).le)
    simp only [Finset.sum_const,smul_eq_mul] at mx
    omega
  have cb : bad.card ≤ 23 := by
    have localBound (w : V) (_ : w ∈ (Finset.univ : Finset V)) :
        13 + (if w ∈ bad then 1 else 0) ≤ G.degree w := by
      split_ifs with h
      · exact (Finset.mem_filter.mp h).2
      · simpa using hd w
    have total := Finset.sum_le_sum localBound
    rw [Finset.sum_add_distrib] at total
    simp [hv] at total
    have deg := G.sum_degrees_eq_twice_card_edges
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at deg energy
    omega
  have cu := Finset.card_union_le (K ∪ W) bad
  have kw := Finset.card_union_le K W
  change used.card ≤ (K ∪ W).card + bad.card at cu
  have cardR := Finset.card_sdiff_add_card_eq_card (Finset.subset_univ used)
  change R.card + used.card = Fintype.card V at cardR
  have cr : 12 ≤ R.card := by omega
  have good (x : V) (xr : x ∈ R) : x ∉ K ∧ x ∉ W ∧ G.degree x = 13 := by
    have n := (Finset.mem_sdiff.mp xr).2
    have nk : x ∉ K := fun h => n (Finset.mem_union_left _ (Finset.mem_union_left _ h))
    have nw : x ∉ W := fun h => n (Finset.mem_union_left _ (Finset.mem_union_right _ h))
    have nb : ¬13 < G.degree x := fun h => n (Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩))
    exact ⟨nk,nw,le_antisymm (Nat.le_of_not_gt nb) (hd x)⟩
  have sparse (x : V) (xr : x ∈ R) (T : Finset V) (ht : T ∈ rows) :
      (T.filter (G.Adj x)).card ≤ 1 := by
    obtain ⟨v,vk,rfl⟩ := Finset.mem_image.mp ht
    let C := Gᶜ.neighborFinset v
    have outside := good x xr
    have vx : ¬G.Adj v x := fun e => outside.2.1 (Finset.mem_biUnion.mpr
      ⟨row v,Finset.mem_image_of_mem row vk,Finset.mem_sdiff.mpr ⟨(SimpleGraph.mem_neighborFinset G v x).mpr e,outside.1⟩⟩)
    have xc : x ∈ C := (SimpleGraph.mem_neighborFinset Gᶜ v x).mpr
      ((SimpleGraph.compl_adj G v x).mpr ⟨fun e => outside.1 (e ▸ vk),vx⟩)
    obtain ⟨reg,q⟩ := views v vk
    obtain ⟨_,_,led⟩ := cover_h13_pivot_floor_ledger G hv ha hd v reg
    have he : coreInducedEdgeCount G (Gᶜ.neighborFinset v) ≤ 288 := by omega
    let N := (row v).filter (G.Adj x)
    have dis : Disjoint N C := Finset.disjoint_left.mpr (by
      intro z zn zc
      exact ((SimpleGraph.compl_adj G v z).mp ((SimpleGraph.mem_neighborFinset Gᶜ v z).mp zc)).2
        ((SimpleGraph.mem_neighborFinset G v z).mp (Finset.mem_sdiff.mp (Finset.mem_filter.mp zn).1).1))
    have sub : N ⊆ G.neighborFinset x := fun z hz =>
      (SimpleGraph.mem_neighborFinset G x z).mpr (Finset.mem_filter.mp hz).2
    have bound := cover_small_core_outside_budget G hv ha v reg he x xc N dis sub
    change N.card ≤ 1
    omega
  have clique : G.IsClique (R : Set V) := by
    intro x xr y yr ne
    by_contra miss
    let J : Finset V := {x,y}
    have ind : G.IsIndepSet (J : Set V) := by
      intro a aa b bb ab e
      simp only [J,Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at aa bb
      rcases aa with rfl|rfl <;> rcases bb with rfl|rfl <;> first | contradiction | exact miss e | exact miss e.symm
    have avoids (T : Finset V) (ht : T ∈ rows) : ∃ z ∈ T, z ∉ J ∧ ∀ j ∈ J, ¬G.Adj j z := by
      let M := (T.filter (G.Adj x)) ∪ T.filter (G.Adj y)
      have bound := Finset.card_union_le (T.filter (G.Adj x)) (T.filter (G.Adj y))
      have sx := sparse x xr T ht
      have sy := sparse y yr T ht
      have size := sizes T ht
      have lack : ¬ T ⊆ M := fun h => by have upper := Finset.card_le_card h; change M.card ≤ _ at bound; omega
      obtain ⟨z,zt,zm⟩ := Finset.not_subset.mp lack
      have zw : z ∈ W := Finset.mem_biUnion.mpr ⟨T,ht,zt⟩
      have zx : z ≠ x := fun e => (good x xr).2.1 (e ▸ zw)
      have zy : z ≠ y := fun e => (good y yr).2.1 (e ▸ zw)
      refine ⟨z,zt,by simp [J,zx,zy],?_⟩
      intro j jj edge
      rcases Finset.mem_insert.mp jj with rfl|h
      · exact zm (Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨zt,edge⟩))
      · have eqn := Finset.mem_singleton.mp h
        exact zm (Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨zt,eqn ▸ edge⟩))
    have cap := cover_row_transversal_budget G ha rows J ind apart avoids
    change ({x,y} : Finset V).card + rows.card ≤ 5 at cap
    rw [Finset.card_pair ne] at cap
    omega
  have finalBound := ha.2.1 R clique
  omega


theorem cover_h13_E408_all_charges_le_28 (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408) :
    ∀ p, G.degree p = 13 →
      (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
        (∑ z ∈ G.neighborFinset p, (G.degree z - 13)) ≤ 28 ∧
      289 ≤ coreInducedEdgeCount G (Gᶜ.neighborFinset p) := by
  rcases cover_h13_E408_remaining G hv ha hd energy with ⟨p,hp,hq,_⟩|bounded
  · exact (cover_h13_E408_no_charge_thirty G hv ha hd energy p hp hq).elim
  · exact bounded


/-- A missing edge disjoint from a missing triangle saturates the five-point
Turan bound in the low-charge channel. All other shell vertices are regular. -/
theorem cover_408_triangle_edge_equality (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (T : Finset V) (ts : T ⊆ G.neighborFinset p)
    (ct : T.card = 3) (ind : G.IsIndepSet (T : Set V)) (x y : V) (m : Gᶜ.Adj x y)
    (xa : x ∈ G.neighborFinset p) (ya : y ∈ G.neighborFinset p) (xt : x ∉ T) (yt : y ∉ T) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let I := T ∪ {x,y}
    coreInducedEdgeCount Gᶜ A + (∑ z ∈ A, (G.degree z - 13)) = 28 ∧
      adjCount G T C = 24 ∧ adjCount G {x,y} C = 12 ∧ coreInducedEdgeCount Gᶜ I = 8 ∧
      G.IsClique ((A \ I : Finset V) : Set V) ∧ ∀ w ∈ A \ I, G.degree w = 13 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let P : Finset V := {x,y}
  let I := T ∪ P
  have q := (cover_h13_E408_all_charges_le_28 G hv ha hd energy p hp).1
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  have upper := q
  rw [me] at upper
  change coreInducedEdgeCount Gᶜ A + (∑ z ∈ A, (G.degree z - 13)) ≤ 28 at upper
  have ps : P ⊆ A := by
    intro z hz
    rcases Finset.mem_insert.mp hz with rfl|h
    · exact xa
    · exact (Finset.mem_singleton.mp h).symm ▸ ya
  have sub : I ⊆ A := Finset.union_subset ts ps
  have dj : Disjoint T P := Finset.disjoint_left.mpr (by
    intro z zt zp
    rcases Finset.mem_insert.mp zp with rfl|h
    · exact xt zt
    · exact yt ((Finset.mem_singleton.mp h) ▸ zt))
  have ci : I.card = 5 := by rw [Finset.card_union_of_disjoint dj,ct,Finset.card_pair m.ne]
  have out (z : V) (za : z ∈ A) : z ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp za)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have tri := cover_triangle_row_union G ha T C (Finset.disjoint_left.mpr (fun z hz => out z (ts hz))) ind ct cc
  have bound := Finset.card_biUnion_le (s := T) (t := fun z => C.filter (G.Adj z))
  rw [← adjCount_eq_sum_filter] at bound
  have tl := tri.trans bound
  have pair := cover_h13_missing_edge_row_union G hv ha C cc x y m.ne ((SimpleGraph.compl_adj G x y).mp m).2
    (out x xa) (out y ya)
  have pl : 12 ≤ adjCount G P C := by
    rw [adjCount_eq_sum_filter,Finset.sum_pair m.ne]
    exact pair.trans (Finset.card_union_le _ _)
  have cap := cover_low_charge_shell_turan G hv ha hd p hp (upper.trans (by decide)) I sub
  rw [ci] at cap
  have whole : adjCount G I C = adjCount G T C + adjCount G P C := by
    rw [adjCount_eq_sum_filter,Finset.sum_union dj,adjCount_eq_sum_filter,adjCount_eq_sum_filter]
  have low : 36 ≤ adjCount G I C := by omega
  obtain ⟨ei,cl,reg⟩ := cover_shell_tight_subset G hd p hp 28 q I sub 8 (by omega) low
  have ledger := cover_shell_subset_charge G p hp hd I sub
  change coreInducedEdgeCount Gᶜ A + (∑ z ∈ A, (G.degree z - 13)) + coreInducedEdgeCount Gᶜ I =
    adjCount G I C + coreInducedEdgeCount Gᶜ (A \ I) + ∑ z ∈ A \ I, (G.degree z - 13) at ledger
  change coreInducedEdgeCount Gᶜ A + (∑ z ∈ A, (G.degree z - 13)) = 28 ∧
    adjCount G T C = 24 ∧ adjCount G P C = 12 ∧ _
  exact ⟨by omega,by omega,by omega,ei,cl,reg⟩


/-- A disjoint triangle and edge force a common missing neighbor within the
triangle. Its row has weight at least twelve. -/
theorem cover_408_triangle_edge_heavy_hub (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (T : Finset V) (ts : T ⊆ G.neighborFinset p)
    (ct : T.card = 3) (ind : G.IsIndepSet (T : Set V)) (x y : V) (m : Gᶜ.Adj x y)
    (xa : x ∈ G.neighborFinset p) (ya : y ∈ G.neighborFinset p) (xt : x ∉ T) (yt : y ∉ T) :
    ∃ z ∈ T, Gᶜ.Adj x z ∧ Gᶜ.Adj y z ∧ 12 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj z)).card := by
  classical
  let P : Finset V := {x,y}
  let I := T ∪ P
  let C := Gᶜ.neighborFinset p
  obtain ⟨_,_,pair,ei,_,_⟩ := cover_408_triangle_edge_equality G hv ha hd energy p hp T ts ct ind x y m xa ya xt yt
  have dj : Disjoint T P := Finset.disjoint_left.mpr (by
    intro z zt zp
    rcases Finset.mem_insert.mp zp with rfl|h
    · exact xt zt
    · exact yt (Finset.mem_singleton.mp h ▸ zt))
  have split := core_edge_count_union Gᶜ T P dj
  rw [adjCount_symm Gᶜ T P] at split
  have tCap := core_induced_edges_le_choose Gᶜ T
  rw [ct] at tCap
  norm_num [Nat.choose_two_right] at tCap
  have pCap := core_induced_edges_le_choose Gᶜ P
  rw [Finset.card_pair m.ne] at pCap
  norm_num [Nat.choose_two_right] at pCap
  change coreInducedEdgeCount Gᶜ I = 8 at ei
  change coreInducedEdgeCount Gᶜ I = _ at split
  let X := T.filter (Gᶜ.Adj x)
  let Y := T.filter (Gᶜ.Adj y)
  have cross : adjCount Gᶜ P T = X.card + Y.card := by
    rw [adjCount_eq_sum_filter,Finset.sum_pair m.ne]
    congr 1 <;> apply congrArg Finset.card <;> ext w <;> simp [X,Y]
  have common : ¬ Disjoint X Y := by
    intro dis
    have sub : X ∪ Y ⊆ T := Finset.union_subset (Finset.filter_subset _ _) (Finset.filter_subset _ _)
    have bound := Finset.card_le_card sub
    rw [Finset.card_union_of_disjoint dis,ct] at bound
    omega
  obtain ⟨z,zx,zy⟩ := Finset.not_disjoint_iff.mp common
  obtain ⟨zt,xz⟩ := Finset.mem_filter.mp zx
  have yz := (Finset.mem_filter.mp zy).2
  refine ⟨z,zt,xz,yz,?_⟩
  let J := insert z P
  have zp : z ∉ P := by simp [P,xz.ne.symm,yz.ne.symm]
  have cj : J.card = 3 := by rw [Finset.card_insert_of_notMem zp,Finset.card_pair m.ne]
  have out (v : V) (va : v ∈ G.neighborFinset p) : v ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p v).mp ((SimpleGraph.mem_neighborFinset Gᶜ p v).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p v).mp va)
  have dis : Disjoint J C := Finset.disjoint_left.mpr (by
    intro w hw
    simp only [J,P,Finset.mem_insert,Finset.mem_singleton] at hw
    rcases hw with rfl|rfl|rfl
    · exact out _ (ts zt)
    · exact out _ xa
    · exact out _ ya)
  have ji : G.IsIndepSet (J : Set V) := by
    intro a aa b bb ne edge
    have nxy := ((SimpleGraph.compl_adj G x y).mp m).2
    have nxz := ((SimpleGraph.compl_adj G x z).mp xz).2
    have nyz := ((SimpleGraph.compl_adj G y z).mp yz).2
    simp only [J,P,Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at aa bb
    rcases aa with rfl|rfl|rfl <;> rcases bb with rfl|rfl|rfl <;>
      first | contradiction | exact nxy edge | exact nxy edge.symm | exact nxz edge |
        exact nxz edge.symm | exact nyz edge | exact nyz edge.symm
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have lower := cover_triangle_row_union G ha J C dis ji cj cc
  have inc := Finset.card_biUnion_le (s := J) (t := fun a => C.filter (G.Adj a))
  change adjCount G P C = 12 at pair
  rw [adjCount_eq_sum_filter] at pair
  change _ ≤ ∑ a ∈ insert z P, (C.filter (G.Adj a)).card at inc
  rw [Finset.sum_insert zp,pair] at inc
  change 12 ≤ (C.filter (G.Adj z)).card
  omega


theorem cover_408_regular_swap_outside_middle (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13) :
    let d := ((G.neighborFinset p).filter (Gᶜ.Adj y)).card
    d ≤ 3 ∨ 9 ≤ d := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let R := C \ Y
  let S := Y \ C
  have point (z : V) (hz : z ∈ R) : 11 ≤ (C.filter (G.Adj z)).card := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_min_degree G hv ha p hp ⟨z,mem⟩
    have eqn := degree_induce_eq_filter G C ⟨z,mem⟩
    simp only [← SimpleGraph.ncard_neighborSet] at low eqn
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext w <;> simp
  have sum := Finset.sum_le_sum point
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul] at sum
  have same : S.card = R.card := cover_repivot_equal_exchange G p y (hp.trans hy.symm)
  rw [← same] at sum
  have charge := cover_repivot_exact_row_charge G hv ha hd p y py hp hy
  have cap := (cover_h13_E408_all_charges_le_28 G hv ha hd energy y hy).1
  dsimp only at charge
  dsimp only [S,R,C,Y] at sum
  have scalar (d : ℕ) (lo : 4 ≤ d) (hi : d ≤ 8) : 28 + 2 * d.choose 2 < d * 11 := by
    interval_cases d <;> decide
  dsimp only
  rw [← (cover_repivot_sets G p y py).1]
  by_contra! h
  have := scalar (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card (by omega) (by omega)
  omega

/-- Delete one vertex and count its neighbors inside the original finite set. -/
theorem cover_erase_edge_partition (M : SimpleGraph V) (I : Finset V) (z : V) (zi : z ∈ I) :
    coreInducedEdgeCount M I = coreInducedEdgeCount M (I.erase z) +
      (I.filter (M.Adj z)).card := by
  classical
  have dec : {z} ∪ I.erase z = I := by rw [Finset.singleton_union,Finset.insert_erase zi]
  have cut := core_edge_count_union M {z} (I.erase z)
    (Finset.disjoint_singleton_left.mpr (Finset.notMem_erase _ _))
  have single := core_induced_edges_le_choose M ({z} : Finset V)
  rw [Finset.card_singleton] at single
  norm_num [Nat.choose_two_right] at single
  have count : adjCount M {z} (I.erase z) = (I.filter (M.Adj z)).card := by
    rw [adjCount_eq_sum_filter,Finset.sum_singleton]
    apply congrArg Finset.card
    ext w
    simp only [Finset.mem_filter,Finset.mem_erase]
    exact ⟨fun h => ⟨h.1.2,h.2⟩,fun h => ⟨⟨h.2.ne.symm,h.1⟩,h.2⟩⟩
  rw [dec,count] at cut
  omega


/-- Local arithmetic for the five-vertex equality configuration. The heavy
hub and the two pairs account for every possible neighbor of a regular point. -/
theorem cover_five_weight_triple {X : Type*} (r : X → ℕ) (z a b x y : X)
    (h : 12 ≤ r z) (t : r z + r a + r b = 24) (p : r x + r y = 12)
    (la : 3 ≤ r a) (lb : 3 ≤ r b) (lx : 3 ≤ r x) (ly : 3 ≤ r y)
    (u v w : X) (uv : u ≠ v) (uw : u ≠ w) (vw : v ≠ w)
    (listed : ∀ i, i = u ∨ i = v ∨ i = w → i = z ∨ i = a ∨ i = b ∨ i = x ∨ i = y)
    (pu : 9 ≤ r u) (pv : 9 ≤ r v) (pw : 9 ≤ r w) :
    (u = z ∨ v = z ∨ w = z) ∧ r u + r v + r w ≤ 30 := by
  have hu := listed u (Or.inl rfl)
  have hv := listed v (Or.inr (Or.inl rfl))
  have hw := listed w (Or.inr (Or.inr rfl))
  clear listed
  have az : r a ≤ 9 := by omega
  have bz : r b ≤ 9 := by omega
  have xx : r x ≤ 9 := by omega
  have yy : r y ≤ 9 := by omega
  rcases hu with h1|h1|h1|h1|h1 <;>
    rcases hv with h2|h2|h2|h2|h2 <;>
    rcases hw with h3|h3|h3|h3|h3 <;>
    subst u <;> subst v <;> subst w <;> first | contradiction | (simp_all <;> omega)


/-- Every missing triangle at an actual E408 regular pivot has a target
clique as its exterior. In particular the positive-exterior-edge channel
of frozen COVER Section 5 cannot occur. -/
theorem cover_408_missing_triangle_exterior_clique (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (T : Finset V) (ts : T ⊆ G.neighborFinset p)
    (ct : T.card = 3) (ind : G.IsIndepSet (T : Set V)) :
    G.IsClique (((G.neighborFinset p) \ T : Finset V) : Set V) := by
  classical
  intro x hx y hy ne
  by_contra miss
  obtain ⟨xa,xt⟩ := Finset.mem_sdiff.mp hx
  obtain ⟨ya,yt⟩ := Finset.mem_sdiff.mp hy
  have m := (SimpleGraph.compl_adj G x y).mpr ⟨ne,miss⟩
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun v => (C.filter (G.Adj v)).card
  let P : Finset V := {x,y}
  let I := T ∪ P
  let B := A \ I
  obtain ⟨q,sumT,sumP,ei,bc,reg⟩ := cover_408_triangle_edge_equality G hv ha hd energy p hp T ts ct ind x y m xa ya xt yt
  obtain ⟨z,zt,xz,yz,heavy⟩ := cover_408_triangle_edge_heavy_hub G hv ha hd energy p hp T ts ct ind x y m xa ya xt yt
  change 12 ≤ t z at heavy
  have cRest : (T.erase z).card = 2 := by rw [Finset.card_erase_of_mem zt,ct]
  obtain ⟨a,b,ab,rest⟩ := Finset.card_eq_two.mp cRest
  have az : a ∈ T.erase z := by rw [rest]; simp
  have bz : b ∈ T.erase z := by rw [rest]; simp
  have xi : x ∈ I := Finset.mem_union_right _ (by simp [P])
  have yi : y ∈ I := Finset.mem_union_right _ (by simp [P])
  have ai : a ∈ I := Finset.mem_union_left _ (Finset.mem_erase.mp az).2
  have bi : b ∈ I := Finset.mem_union_left _ (Finset.mem_erase.mp bz).2
  have pts : P ⊆ A := by
    intro v h
    simp only [P,Finset.mem_insert,Finset.mem_singleton] at h
    rcases h with rfl|rfl <;> assumption
  have sub : I ⊆ A := Finset.union_subset ts pts
  have inT : insert z ({a,b} : Finset V) = T := by rw [← rest,Finset.insert_erase zt]
  have zpair : z ∉ ({a,b} : Finset V) := by rw [← rest]; exact Finset.notMem_erase _ _
  have tsum : t z + t a + t b = 24 := by
    change adjCount G T C = 24 at sumT
    rw [← inT,adjCount_eq_sum_filter,Finset.sum_insert zpair,Finset.sum_pair ab] at sumT
    change t z + (t a + t b) = 24 at sumT
    omega
  have psum : t x + t y = 12 := by
    change adjCount G P C = 12 at sumP
    rw [adjCount_eq_sum_filter,Finset.sum_pair ne] at sumP
    exact sumP
  have listI (v : V) (vi : v ∈ I) : v = z ∨ v = a ∨ v = b ∨ v = x ∨ v = y := by
    change v ∈ T ∪ {x,y} at vi
    rw [← inT] at vi
    simp only [Finset.mem_union,Finset.mem_insert,Finset.mem_singleton] at vi
    tauto
  have center (v : V) (vi : v ∈ I) (vz : v ≠ z) : Gᶜ.Adj z v := by
    rcases Finset.mem_union.mp vi with vt|vp
    · exact (SimpleGraph.compl_adj G z v).mpr ⟨vz.symm,ind zt vt vz.symm⟩
    · simp only [P,Finset.mem_insert,Finset.mem_singleton] at vp
      rcases vp with rfl|rfl
      · exact xz.symm
      · exact yz.symm
  have dj : Disjoint T P := Finset.disjoint_left.mpr (by
    intro v vt vp
    simp only [P,Finset.mem_insert,Finset.mem_singleton] at vp
    rcases vp with rfl|rfl <;> contradiction)
  have ci : I.card = 5 := by rw [Finset.card_union_of_disjoint dj,ct,Finset.card_pair ne]
  change coreInducedEdgeCount Gᶜ I = 8 at ei
  have minrow (v : V) (vi : v ∈ I) : 3 ≤ t v := by
    have cap := cover_low_charge_shell_turan G hv ha hd p hp (q.le.trans (by decide)) (I.erase v)
      ((Finset.erase_subset _ _).trans sub)
    rw [Finset.card_erase_of_mem vi,ci] at cap
    have cut : coreInducedEdgeCount Gᶜ I = coreInducedEdgeCount Gᶜ (I.erase v) + (I.filter (Gᶜ.Adj v)).card := by
      rw [cover_erase_edge_partition Gᶜ I v vi]
      apply congrArg (fun n : ℕ => coreInducedEdgeCount Gᶜ (I.erase v) + n)
      apply congrArg Finset.card
      ext u
      simp
    have inc : I.filter (Gᶜ.Adj v) ⊆ A.filter (Gᶜ.Adj v) := by
      intro w hw
      obtain ⟨wi,e⟩ := Finset.mem_filter.mp hw
      exact Finset.mem_filter.mpr ⟨sub wi,e⟩
    have count := Finset.card_le_card inc
    have row := cover_shell_row_identity G p v ((SimpleGraph.mem_neighborFinset G p v).mp (sub vi)) hp (hd v)
    change t v = (A.filter (Gᶜ.Adj v)).card + _ at row
    omega
  have la := minrow a ai
  have lb := minrow b bi
  have lx := minrow x xi
  have ly := minrow y yi
  have out (v : V) (va : v ∈ A) : v ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p v).mp ((SimpleGraph.mem_neighborFinset Gᶜ p v).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p v).mp va)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have small (w : V) (wb : w ∈ B) : (I.filter (Gᶜ.Adj w)).card ≤ 1 := by
    let N := A.filter (Gᶜ.Adj w)
    have wa := (Finset.mem_sdiff.mp wb).1
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp wa
    have ns : N ⊆ I := by
      intro v vn
      obtain ⟨va,e⟩ := Finset.mem_filter.mp vn
      by_contra n
      exact ((SimpleGraph.compl_adj G w v).mp e).2 (bc wb (Finset.mem_sdiff.mpr ⟨va,n⟩) e.ne)
    have r := cover_shell_row_identity G p w pw hp (hd w)
    rw [reg w wb,Nat.sub_self,Nat.add_zero] at r
    change t w = N.card at r
    have edge (v : V) (vn : v ∈ N) : 12 ≤ N.card + t v := by
      have e := (Finset.mem_filter.mp vn).2
      have l := cover_h13_missing_edge_row_union G hv ha C cc w v e.ne ((SimpleGraph.compl_adj G w v).mp e).2
        (out _ wa) (out _ (sub (ns vn)))
      exact r ▸ l.trans (Finset.card_union_le _ _)
    have low := Finset.card_le_card ns
    have alt := cover_408_regular_swap_outside_middle G hv ha hd energy p w pw hp (reg w wb)
    change N.card ≤ 3 ∨ 9 ≤ N.card at alt
    have atMost : N.card ≤ 3 := by omega
    have n3 : N.card ≠ 3 := by
      intro size
      obtain ⟨u,v,j,uv,uj,vj,nEq⟩ := Finset.card_eq_three.mp size
      have un : u ∈ N := by rw [nEq]; simp
      have vn : v ∈ N := by rw [nEq]; simp
      have jn : j ∈ N := by rw [nEq]; simp
      have wt (s : V) (sn : s ∈ N) : 9 ≤ t s := by have := edge s sn; omega
      have names (s : V) (h : s = u ∨ s = v ∨ s = j) : s = z ∨ s = a ∨ s = b ∨ s = x ∨ s = y := by
        apply listI _ 
        rcases h with rfl|rfl|rfl <;> exact ns (by assumption)
      obtain ⟨which,maxSum⟩ := cover_five_weight_triple t z a b x y heavy tsum psum la lb lx ly u v j uv uj vj names
        (wt _ un) (wt _ vn) (wt _ jn)
      have zn : z ∈ N := by rcases which with rfl|rfl|rfl <;> assumption
      have filterEq : N.filter (Gᶜ.Adj z) = N.erase z := by
        ext s
        simp only [Finset.mem_filter,Finset.mem_erase]
        exact ⟨fun h => ⟨h.2.ne.symm,h.1⟩,fun h => ⟨h.2,center s (ns h.2) h.1⟩⟩
      have cut : coreInducedEdgeCount Gᶜ N = coreInducedEdgeCount Gᶜ (N.erase z) + (N.filter (Gᶜ.Adj z)).card := by
        rw [cover_erase_edge_partition Gᶜ N z zn]
        apply congrArg (fun n : ℕ => coreInducedEdgeCount Gᶜ (N.erase z) + n)
        apply congrArg Finset.card
        ext u
        simp
      rw [filterEq,Finset.card_erase_of_mem zn,size] at cut
      have sum : adjCount G N C = t u + t v + t j := by
        rw [nEq,adjCount_eq_sum_filter,Finset.sum_insert (by simp [uv,uj]),Finset.sum_pair vj]
        exact (Nat.add_assoc _ _ _).symm
      have ins := cover_repivot_INS11 G hv ha p w pw hp (reg w wb)
      change 11 * N.card + _ + 2 * coreInducedEdgeCount Gᶜ N ≤ adjCount G N C + 2 * N.card.choose 2 at ins
      rw [size,sum] at ins
      norm_num [Nat.choose_two_right] at ins
      omega
    have d : N.card ≤ 2 := by omega
    have only (v : V) (vn : v ∈ N) : v = z := by
      have := edge v vn
      rcases listI v (ns vn) with h|rfl|rfl|rfl|rfl <;> first | exact h | omega
    have one : N.card ≤ 1 := Finset.card_le_one.mpr (fun u hu v hv' => (only u hu).trans (only v hv').symm)
    apply le_trans _ one
    apply Finset.card_le_card
    intro v h
    exact Finset.mem_filter.mpr ⟨sub (Finset.mem_filter.mp h).1,(Finset.mem_filter.mp h).2⟩
  have total : adjCount Gᶜ B I ≤ B.card := by
    rw [adjCount_eq_sum_filter]
    calc
      _ ≤ ∑ _w ∈ B, 1 := Finset.sum_le_sum (fun w wb => by
        trans (I.filter (Gᶜ.Adj w)).card
        · apply le_of_eq; apply congrArg Finset.card; ext v; simp
        · exact small w wb)
      _ = _ := by simp
  have eb := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr bc)
  rw [adjCount_self] at eb
  have split := core_edge_count_union Gᶜ I B Finset.disjoint_sdiff
  rw [Finset.union_sdiff_of_subset sub,adjCount_symm] at split
  change coreInducedEdgeCount Gᶜ A = coreInducedEdgeCount Gᶜ I + adjCount Gᶜ B I + coreInducedEdgeCount Gᶜ B at split
  have sizeB := Finset.card_sdiff_add_card_eq_card sub
  change B.card + I.card = (G.neighborFinset p).card at sizeB
  rw [SimpleGraph.card_neighborFinset_eq_degree,hp,ci] at sizeB
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  omega


/-- At energy 408 the missing shell of every regular pivot is triangle-free. -/
theorem cover_408_regular_shell_triangle_free (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (T : Finset V) (ts : T ⊆ G.neighborFinset p)
    (ct : T.card = 3) : ¬G.IsIndepSet (T : Set V) := by
  classical
  intro ind
  let A := G.neighborFinset p
  let B := A \ T
  let C := Gᶜ.neighborFinset p
  let N := fun z => A.filter (Gᶜ.Adj z)
  let t := fun z => (C.filter (G.Adj z)).card
  let g := fun z => G.degree z - 13
  have bc := cover_408_missing_triangle_exterior_clique G hv ha hd energy p hp T ts ct ind
  have cb : B.card = 10 := by
    have sum := Finset.card_sdiff_add_card_eq_card ts
    change B.card + T.card = (G.neighborFinset p).card at sum
    rw [SimpleGraph.card_neighborFinset_eq_degree,hp,ct] at sum
    omega
  have q := (cover_h13_E408_all_charges_le_28 G hv ha hd energy p hp).1
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at q
  change coreInducedEdgeCount Gᶜ A + (∑ z ∈ A, g z) ≤ 28 at q
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  have budget : (∑ z ∈ A, g z) ≤ 6 := by omega
  have dj : Disjoint T B := Finset.disjoint_sdiff
  have dec : T ∪ B = A := Finset.union_sdiff_of_subset ts
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (z : V) (za : z ∈ A) : z ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp za)
  have edge (u v : V) (ua : u ∈ A) (va : v ∈ A) (m : Gᶜ.Adj u v) : 12 ≤ t u + t v :=
    (cover_h13_missing_edge_row_union G hv ha C cc u v m.ne ((SimpleGraph.compl_adj G u v).mp m).2
      (out u ua) (out v va)).trans (Finset.card_union_le _ _)
  have row (w : V) (wa : w ∈ A) : t w = (N w).card + g w :=
    cover_shell_row_identity G p w ((SimpleGraph.mem_neighborFinset G p w).mp wa) hp (hd w)
  have ns (w : V) (wb : w ∈ B) : N w ⊆ T := by
    intro v h
    obtain ⟨va,m⟩ := Finset.mem_filter.mp h
    by_contra n
    exact ((SimpleGraph.compl_adj G w v).mp m).2 (bc wb (Finset.mem_sdiff.mpr ⟨va,n⟩) m.ne)
  have two (w : V) (wb : w ∈ B) : (N w).card ≤ 2 := by
    by_contra! big
    have same := Finset.eq_of_subset_of_card_le (ns w wb) (show T.card ≤ (N w).card by omega)
    obtain ⟨wa,wt⟩ := Finset.mem_sdiff.mp wb
    have four : (insert w T).card = 4 := by rw [Finset.card_insert_of_notMem wt,ct]
    have non (z : V) (zt : z ∈ T) : ¬G.Adj w z := by
      have zn : z ∈ N w := same.symm ▸ zt
      exact ((SimpleGraph.compl_adj G w z).mp (Finset.mem_filter.mp zn).2).2
    have ii : G.IsIndepSet ((insert w T : Finset V) : Set V) := by
      intro a aa b bb ab e
      rcases Finset.mem_insert.mp aa with rfl|at' <;> rcases Finset.mem_insert.mp bb with rfl|bt
      · exact ab rfl
      · exact non _ bt e
      · exact non _ at' e.symm
      · exact ind at' bt ab e
    have high := cover_K4_charge_floor G hv ha hd p hp (insert w T) (Finset.insert_subset wa ts) ii four
    change 30 ≤ coreInducedEdgeCount Gᶜ A + (∑ z ∈ A, g z) at high
    omega
  have heavy (h : V) (ht : h ∈ T) : 10 ≤ t h := by
    by_contra! light
    let S := B.filter (Gᶜ.Adj h)
    have hb : h ∉ B := fun mem => (Finset.mem_sdiff.mp mem).2 ht
    have pos : S.Nonempty := by
      by_contra empty
      have clique : G.IsClique ((insert h B : Finset V) : Set V) := by
        rw [Finset.coe_insert]
        apply bc.insert
        intro v vb ne
        by_contra n
        exact empty ⟨v,Finset.mem_filter.mpr ⟨vb,(SimpleGraph.compl_adj G h v).mpr ⟨ne,n⟩⟩⟩
      have lim := cover_shell_target_clique_cap G ha p (insert h B)
        (Finset.insert_subset (ts ht) Finset.sdiff_subset) clique
      rw [Finset.card_insert_of_notMem hb,cb] at lim
      omega
    obtain ⟨w,ws⟩ := pos
    have active (v : V) (vs : v ∈ S) : 1 ≤ g v := by
      obtain ⟨vb,e⟩ := Finset.mem_filter.mp vs
      have va := (Finset.mem_sdiff.mp vb).1
      have l := edge h v (ts ht) va e
      have d := two v vb
      have r := row v va
      omega
    have rest := Finset.sum_le_sum (s := S.erase w) (fun v hv' => active v (Finset.mem_of_mem_erase hv'))
    simp only [Finset.sum_const,smul_eq_mul,mul_one,Finset.card_erase_of_mem ws] at rest
    have sums := Finset.sum_erase_add S g ws
    have hs : h ∉ S := fun mem => hb (Finset.mem_filter.mp mem).1
    have sub : insert h S ⊆ A := Finset.insert_subset (ts ht) ((Finset.filter_subset _ _).trans Finset.sdiff_subset)
    have cost := Finset.sum_le_sum_of_subset_of_nonneg sub (f := g) (fun _ _ _ => Nat.zero_le _)
    rw [Finset.sum_insert hs] at cost
    have th : T.filter (Gᶜ.Adj h) ⊆ T.erase h := fun z hz =>
      Finset.mem_erase.mpr ⟨(Finset.mem_filter.mp hz).2.ne.symm,(Finset.mem_filter.mp hz).1⟩
    have cnt := Finset.card_le_card th
    rw [Finset.card_erase_of_mem ht,ct] at cnt
    have cut := Finset.card_union_le (T.filter (Gᶜ.Adj h)) S
    change ((T.filter (Gᶜ.Adj h)) ∪ B.filter (Gᶜ.Adj h)).card ≤ _ at cut
    rw [← Finset.filter_union,dec] at cut
    change (N h).card ≤ _ + S.card at cut
    obtain ⟨wb,e⟩ := Finset.mem_filter.mp ws
    have wa := (Finset.mem_sdiff.mp wb).1
    have hrow := row h (ts ht)
    have wrow := row w wa
    have d := two w wb
    have l := edge h w (ts ht) wa e
    have pos := Finset.card_pos.mpr ⟨w,ws⟩
    omega
  have tCap := core_induced_edges_le_choose Gᶜ T
  rw [ct] at tCap
  norm_num [Nat.choose_two_right] at tCap
  have led := cover_shell_subset_charge G p hp hd T ts
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, g w) + coreInducedEdgeCount Gᶜ T =
    adjCount G T C + coreInducedEdgeCount Gᶜ B + ∑ w ∈ B, g w at led
  have tmax : (∑ w ∈ T, t w) ≤ 31 := by
    have h : adjCount G T C ≤ 31 := by omega
    rw [adjCount_eq_sum_filter] at h
    exact h
  have eb := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr bc)
  rw [adjCount_self] at eb
  have cross : adjCount Gᶜ B T = ∑ w ∈ B, (N w).card := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_congr rfl
    intro w wb
    apply congrArg Finset.card
    ext v
    simp only [N,Finset.mem_filter]
    exact ⟨fun h => ⟨ts h.1,h.2⟩,fun h => ⟨ns w wb (Finset.mem_filter.mpr h),h.2⟩⟩
  have part := core_edge_count_union Gᶜ T B dj
  rw [dec,adjCount_symm,cross] at part
  obtain ⟨w,wb,deg,size⟩ : ∃ w ∈ B, G.degree w = 13 ∧ (N w).card = 2 := by
    by_contra no
    have bound := Finset.sum_le_sum (s := B) (f := fun w => (N w).card) (g := fun w => 1 + g w)
      (fun w wb => by
        have d := two w wb
        by_cases hw : G.degree w = 13
        · have h : (N w).card ≠ 2 := fun e => no ⟨w,wb,hw,e⟩
          omega
        · have l := hd w
          dsimp only [g]
          omega)
    rw [Finset.sum_add_distrib] at bound
    simp only [Finset.sum_const,smul_eq_mul,mul_one,cb] at bound
    have gb := Finset.sum_le_sum_of_subset_of_nonneg (show B ⊆ A from Finset.sdiff_subset)
      (f := g) (fun _ _ _ => Nat.zero_le _)
    omega
  let S := N w
  have sub : S ⊆ T := ns w wb
  have rest := Finset.card_sdiff_add_card_eq_card sub
  have one : (T \ S).card = 1 := by change S.card = 2 at size; omega
  obtain ⟨a,only⟩ := Finset.card_eq_one.mp one
  have ar : a ∈ T \ S := by rw [only]; simp
  have wt := heavy a (Finset.mem_sdiff.mp ar).1
  have split := Finset.sum_sdiff (f := t) sub
  rw [only,Finset.sum_singleton] at split
  have upper : adjCount G S C ≤ 21 := by
    rw [adjCount_eq_sum_filter]
    change (∑ z ∈ S, t z) ≤ 21
    omega
  have si : G.IsIndepSet (S : Set V) := fun _ a _ b ne => ind (sub a) (sub b) ne
  have es := adjCount_independent_zero G S si
  rw [adjCount_self] at es
  have compl := core_induced_compl_edge_count G S
  change S.card = 2 at size
  rw [size] at compl
  norm_num [Nat.choose_two_right] at compl
  have ins := cover_repivot_INS11 G hv ha p w ((SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp wb).1) hp deg
  change 11 * S.card + _ + 2 * coreInducedEdgeCount Gᶜ S ≤ adjCount G S C + 2 * S.card.choose 2 at ins
  rw [size] at ins
  norm_num [Nat.choose_two_right] at ins
  omega


/-- Mantel's bound on every induced subset of an actual E408 missing shell. -/
theorem cover_408_shell_mantel (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (U : Finset V) (sub : U ⊆ G.neighborFinset p) :
    coreInducedEdgeCount Gᶜ U ≤ U.card ^ 2 / 4 := by
  classical
  have cf : (Gᶜ.induce (U : Set V)).CliqueFree 3 := by
    intro S hs
    let T := S.image (fun z : (U : Set V) => z.val)
    have ct : T.card = 3 := (Finset.card_image_of_injective _ Subtype.val_injective).trans hs.card_eq
    have ts : T ⊆ G.neighborFinset p := by
      intro w hw
      obtain ⟨v,_,rfl⟩ := Finset.mem_image.mp hw
      exact sub v.property
    apply cover_408_regular_shell_triangle_free G hv ha hd energy p hp T ts ct
    intro x hx y hy ne
    obtain ⟨a,aa,rfl⟩ := Finset.mem_image.mp hx
    obtain ⟨b,bb,rfl⟩ := Finset.mem_image.mp hy
    exact ((SimpleGraph.compl_adj G a.val b.val).mp (hs.isClique aa bb (fun e => ne (congrArg Subtype.val e)))).2
  have cap := cf.card_edgeFinset_le
  rw [SimpleGraph.turanNumber_two] at cap
  simpa only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,
    Set.ncard_coe_finset] using cap


theorem cover_408_low_row_le_ten (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (energy : G.edgeFinset.card = 408)
    (x : V) (hx : x ∈ G.neighborFinset p) :
    ((Gᶜ.neighborFinset p).filter (G.Adj x)).card ≤ 10 := by
  classical
  let A := G.neighborFinset p
  let B := A.erase x
  let C := Gᶜ.neighborFinset p
  have cb : B.card = 12 := by
    change (A.erase x).card = 12
    rw [Finset.card_erase_of_mem hx]
    change (G.neighborFinset p).card - 1 = 12
    rw [SimpleGraph.card_neighborFinset_eq_degree,hp]
  have sub : B ⊆ A := Finset.erase_subset _ _
  have out (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have budget (T : Finset V) (ts : T ⊆ B) :
      (C.filter (G.Adj x)).card + adjCount G T C ≤ 28 + (T.card+1)^2 / 4 := by
    have xt : x ∉ T := fun h => (Finset.mem_erase.mp (ts h)).1 rfl
    have incl : insert x T ⊆ A := Finset.insert_subset hx (ts.trans sub)
    have cap := cover_408_shell_mantel G hv ha hd energy p hp _ incl
    rw [Finset.card_insert_of_notMem xt] at cap
    have led := cover_shell_subset_charge G p hp hd _ incl
    dsimp only at led
    rw [adjCount_eq_sum_filter,Finset.sum_insert xt] at led
    have q := (cover_h13_E408_all_charges_le_28 G hv ha hd energy p hp).1
    have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
      simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
    rw [me] at q
    rw [adjCount_eq_sum_filter]
    dsimp only [C,A] at q led cap ⊢
    omega
  change (C.filter (G.Adj x)).card ≤ 10
  rcases cover_twelve_triangle_or_matching G ha p B cb sub with tri|matching
  · obtain ⟨a,aa,b,bb,c,cc',ab,bc,ac,mab,mbc,mac⟩ := tri
    let T : Finset V := {a,b,c}
    have ts : T ⊆ B := by
      intro z hz
      simp only [T,Finset.mem_insert,Finset.mem_singleton] at hz
      rcases hz with rfl|rfl|rfl <;> assumption
    have ct : T.card = 3 := by simp [T,ab,bc,ac]
    have dj : Disjoint T C := Finset.disjoint_left.mpr (fun z hz => out z (sub (ts hz)))
    have ind : G.IsIndepSet (T : Set V) := by
      intro u hu v hv' ne
      simp only [T,Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at hu hv'
      rcases hu with rfl|rfl|rfl <;> rcases hv' with rfl|rfl|rfl <;>
        first | contradiction | assumption | exact fun e => mab e.symm |
          exact fun e => mbc e.symm | exact fun e => mac e.symm
    exact (cover_408_regular_shell_triangle_free G hv ha hd energy p hp T (ts.trans sub) ct ind).elim
  · obtain ⟨a,aa,b,bb,c,cc',d,dd,ab,cd,dj,mab,mcd⟩ := matching
    let T := ({a,b} : Finset V) ∪ {c,d}
    have ts : T ⊆ B := by
      intro z hz
      simp only [T,Finset.mem_union,Finset.mem_insert,Finset.mem_singleton] at hz
      rcases hz with (rfl|rfl)|(rfl|rfl) <;> assumption
    have ct : T.card = 4 := by rw [Finset.card_union_of_disjoint dj,Finset.card_pair ab,Finset.card_pair cd]
    have pair (u v : V) (hu : u ∈ B) (hvv : v ∈ B) (ne : u ≠ v) (m : ¬G.Adj u v) :
        12 ≤ (C.filter (G.Adj u)).card + (C.filter (G.Adj v)).card :=
      (cover_h13_missing_edge_row_union G hv ha C cc u v ne m (out u (sub hu)) (out v (sub hvv))).trans
        (Finset.card_union_le _ _)
    have first := pair a b aa bb ab mab
    have second := pair c d cc' dd cd mcd
    have lim := budget T ts
    rw [ct,adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ab,Finset.sum_pair cd] at lim
    omega



/-- Missing neighbors of one shell vertex form a target clique. -/
theorem cover_408_missing_neighbor_clique (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (z : V) (za : z ∈ G.neighborFinset p) :
    G.IsClique ((((G.neighborFinset p).filter (Gᶜ.Adj z) : Finset V) : Set V)) := by
  classical
  intro x hx y hy xy
  obtain ⟨xa,zx⟩ := Finset.mem_filter.mp hx
  obtain ⟨ya,zy⟩ := Finset.mem_filter.mp hy
  by_contra n
  let T : Finset V := {z,x,y}
  have ts : T ⊆ G.neighborFinset p := by
    intro w hw
    simp only [T,Finset.mem_insert,Finset.mem_singleton] at hw
    rcases hw with rfl|rfl|rfl <;> assumption
  have ct : T.card = 3 := by simp [T,zx.ne,zy.ne,xy]
  apply cover_408_regular_shell_triangle_free G hv ha hd energy p hp T ts ct
  intro u hu v hv' ne e
  have nx := ((SimpleGraph.compl_adj G z x).mp zx).2
  have ny := ((SimpleGraph.compl_adj G z y).mp zy).2
  simp only [T,Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at hu hv'
  rcases hu with rfl|rfl|rfl <;> rcases hv' with rfl|rfl|rfl <;>
    first | contradiction | exact n e | exact n e.symm | exact nx e | exact nx e.symm |
      exact ny e | exact ny e.symm

/-- The outside of a saturated set is a regular target clique. Its missing
degrees count exactly the edges back into the saturated set. -/
theorem cover_tight_exterior_rows (G : SimpleGraph V) (p : V) (hp : G.degree p = 13)
    (hd : ∀ z, 13 ≤ G.degree z) (I : Finset V) (sub : I ⊆ G.neighborFinset p)
    (cl : G.IsClique (((G.neighborFinset p) \ I : Finset V) : Set V))
    (reg : ∀ w ∈ (G.neighborFinset p) \ I, G.degree w = 13) :
    let A := G.neighborFinset p
    let B := A \ I
    let N := fun w => A.filter (Gᶜ.Adj w)
    (∀ w ∈ B, N w ⊆ I ∧ ((Gᶜ.neighborFinset p).filter (G.Adj w)).card = (N w).card) ∧
      coreInducedEdgeCount Gᶜ A = coreInducedEdgeCount Gᶜ I + ∑ w ∈ B, (N w).card := by
  classical
  let A := G.neighborFinset p
  let B := A \ I
  let N := fun w => A.filter (Gᶜ.Adj w)
  have ns (w : V) (wb : w ∈ B) : N w ⊆ I := by
    intro z hz
    obtain ⟨za,e⟩ := Finset.mem_filter.mp hz
    by_contra n
    exact ((SimpleGraph.compl_adj G w z).mp e).2 (cl wb (Finset.mem_sdiff.mpr ⟨za,n⟩) e.ne)
  constructor
  · intro w wb
    have r := cover_shell_row_identity G p w ((SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp wb).1) hp (hd w)
    rw [reg w wb,Nat.sub_self,Nat.add_zero] at r
    exact ⟨ns w wb,r⟩
  · have eb := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr cl)
    rw [adjCount_self] at eb
    have total : adjCount Gᶜ B I = ∑ w ∈ B, (N w).card := by
      rw [adjCount_eq_sum_filter]
      apply Finset.sum_congr rfl
      intro w wb
      apply congrArg Finset.card
      ext v
      simp only [N,Finset.mem_filter]
      exact ⟨fun h => ⟨sub h.1,h.2⟩,fun h => ⟨ns w wb (Finset.mem_filter.mpr h),h.2⟩⟩
    have part := core_edge_count_union Gᶜ I B Finset.disjoint_sdiff
    rw [Finset.union_sdiff_of_subset sub,adjCount_symm,total] at part
    have zero : coreInducedEdgeCount Gᶜ B = 0 := by omega
    rwa [zero,Nat.add_zero] at part


theorem cover_408_no_three_tens (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (I : Finset V) (sub : I ⊆ G.neighborFinset p)
    (ci : I.card = 3) : ¬∀ x ∈ I, ((Gᶜ.neighborFinset p).filter (G.Adj x)).card = 10 := by
  classical
  intro high
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := A \ I
  let N := fun w => A.filter (Gᶜ.Adj w)
  have sum := Finset.sum_le_sum (s := I) (fun x hx => (high x hx).ge)
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul,ci] at sum
  have upper := cover_408_shell_mantel G hv ha hd energy p hp I sub
  rw [ci] at upper
  have q := (cover_h13_E408_all_charges_le_28 G hv ha hd energy p hp).1
  obtain ⟨ei,cl,reg⟩ := cover_shell_tight_subset G hd p hp 28 q I sub 2 (by omega) (by omega)
  have profiles := (cover_tight_exterior_rows G p hp hd I sub cl reg).1
  have total : adjCount Gᶜ I I = ∑ x ∈ I, (I.filter (Gᶜ.Adj x)).card := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_congr rfl
    intro x _
    apply congrArg Finset.card
    ext v
    simp
  rw [adjCount_self,ei] at total
  obtain ⟨h,hi,big⟩ : ∃ h ∈ I, 2 ≤ (I.filter (Gᶜ.Adj h)).card := by
    by_contra! neg
    have bound := Finset.sum_le_sum (s := I) (g := fun _ => 1)
      (fun x hx => show (I.filter (Gᶜ.Adj x)).card ≤ 1 by have := neg x hx; omega)
    simp only [Finset.sum_const,smul_eq_mul,mul_one,ci] at bound
    omega
  have every : I.filter (Gᶜ.Adj h) = I.erase h := Finset.eq_of_subset_of_card_le
    (fun x hx => Finset.mem_erase.mpr ⟨(Finset.mem_filter.mp hx).2.ne.symm,(Finset.mem_filter.mp hx).1⟩)
    (by rw [Finset.card_erase_of_mem hi,ci]; exact big)
  have cb : B.card = 10 := by
    have eqn := Finset.card_sdiff_add_card_eq_card sub
    change B.card + I.card = (G.neighborFinset p).card at eqn
    rw [SimpleGraph.card_neighborFinset_eq_degree,hp,ci] at eqn
    omega
  have out (z : V) (za : z ∈ A) : z ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp za)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have larger : G.IsClique ((insert h B : Finset V) : Set V) := by
    rw [Finset.coe_insert]
    apply cl.insert
    intro w wb hw
    by_contra miss
    have wa := (Finset.mem_sdiff.mp wb).1
    have m := (SimpleGraph.compl_adj G h w).mpr ⟨hw,miss⟩
    have hn : h ∈ N w := Finset.mem_filter.mpr ⟨sub hi,m.symm⟩
    have cli := cover_408_missing_neighbor_clique G hv ha hd energy p hp w wa
    have only (u : V) (un : u ∈ N w) : u = h := by
      by_contra diff
      have inside : u ∈ I.filter (Gᶜ.Adj h) := every.symm ▸ Finset.mem_erase.mpr ⟨diff,(profiles w wb).1 un⟩
      exact ((SimpleGraph.compl_adj G h u).mp (Finset.mem_filter.mp inside).2).2 (cli hn un (Ne.symm diff))
    have one : (N w).card ≤ 1 := Finset.card_le_one.mpr fun u hu v hv' => (only u hu).trans (only v hv').symm
    have edge := (cover_h13_missing_edge_row_union G hv ha C cc h w hw miss (out _ (sub hi)) (out _ wa)).trans
      (Finset.card_union_le _ _)
    have wh := (profiles w wb).2
    change (C.filter (G.Adj w)).card = (N w).card at wh
    have hh : (C.filter (G.Adj h)).card = 10 := high h hi
    change 12 ≤ (C.filter (G.Adj h)).card + (C.filter (G.Adj w)).card at edge
    omega
  have cap := cover_shell_target_clique_cap G ha p (insert h B)
    (Finset.insert_subset (sub hi) Finset.sdiff_subset) larger
  have hb : h ∉ B := fun mem => (Finset.mem_sdiff.mp mem).2 hi
  rw [Finset.card_insert_of_notMem hb,cb] at cap
  omega


theorem cover_408_low_unique_ten (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (x y : V) (xa : x ∈ G.neighborFinset p) (ya : y ∈ G.neighborFinset p)
    (tx : ((Gᶜ.neighborFinset p).filter (G.Adj x)).card = 10)
    (ty : ((Gᶜ.neighborFinset p).filter (G.Adj y)).card = 10) : x = y := by
  classical
  by_contra ne
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun w => (C.filter (G.Adj w)).card
  let N := fun w => A.filter (Gᶜ.Adj w)
  change t x = 10 at tx
  change t y = 10 at ty
  have only (w : V) (wa : w ∈ A) (hw : t w = 10) : w = x ∨ w = y := by
    by_contra! h
    let J : Finset V := {w,x,y}
    have sub : J ⊆ A := by
      intro u hu
      simp only [J,Finset.mem_insert,Finset.mem_singleton] at hu
      rcases hu with rfl|rfl|rfl <;> assumption
    have size : J.card = 3 := by simp [J,h.1,h.2,ne]
    apply cover_408_no_three_tens G hv ha hd energy p hp J sub size
    intro u hu
    change t u = 10
    simp only [J,Finset.mem_insert,Finset.mem_singleton] at hu
    rcases hu with rfl|rfl|rfl <;> omega
  obtain ⟨I,sub,xi,yi,ci,rows⟩ := cover_407_four_endpoint_witness G hv ha p hp x y ne xa ya tx.ge ty.ge
  let B := A \ I
  have cap := cover_408_shell_mantel G hv ha hd energy p hp I sub
  rw [ci] at cap
  have q := (cover_h13_E408_all_charges_le_28 G hv ha hd energy p hp).1
  obtain ⟨ei,cl,reg⟩ := cover_shell_tight_subset G hd p hp 28 q I sub 4 (by omega) rows
  obtain ⟨prof,total⟩ := cover_tight_exterior_rows G p hp hd I sub cl reg
  change coreInducedEdgeCount Gᶜ A = coreInducedEdgeCount Gᶜ I + ∑ w ∈ B, (N w).card at total
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have dec : I ∪ B = A := Finset.union_sdiff_of_subset sub
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have cb : B.card = 9 := by have h := Finset.card_union_of_disjoint dj; rw [dec] at h; omega
  have atMost (w : V) (wb : w ∈ B) : (N w).card ≤ 2 := by
    by_contra! big
    obtain ⟨J,js,cj⟩ := Finset.exists_subset_card_eq (show 3 ≤ (N w).card by omega)
    have ji : J ⊆ I := js.trans (prof w wb).1
    have cr := Finset.card_sdiff_add_card_eq_card ji
    obtain ⟨c,rest⟩ := Finset.card_eq_one.mp (show (I \ J).card = 1 by omega)
    have cm : c ∈ I \ J := by rw [rest]; simp
    have cI := (Finset.mem_sdiff.mp cm).1
    have plus := Finset.union_sdiff_of_subset ji
    rw [rest] at plus
    have zer := adjCount_independent_zero Gᶜ J ((SimpleGraph.isIndepSet_compl G).mpr (by
      intro a aa b bb ab
      exact cover_408_missing_neighbor_clique G hv ha hd energy p hp w (Finset.mem_sdiff.mp wb).1 (js aa) (js bb) ab))
    rw [adjCount_self] at zer
    have er : I.erase c = J := by
      rw [← plus]
      ext z
      simp only [Finset.mem_erase,Finset.mem_union,Finset.mem_singleton]
      constructor
      · rintro ⟨zc,h|h⟩
        · exact h
        · contradiction
      · intro h
        exact ⟨fun e => (Finset.mem_sdiff.mp cm).2 (e ▸ h),Or.inl h⟩
    have cut : coreInducedEdgeCount Gᶜ I = coreInducedEdgeCount Gᶜ (I.erase c) + (I.filter (Gᶜ.Adj c)).card := by
        rw [cover_erase_edge_partition Gᶜ I c cI]
        apply congrArg (fun n : ℕ => coreInducedEdgeCount Gᶜ (I.erase c) + n)
        apply congrArg Finset.card
        ext u
        simp
    have ns : I.filter (Gᶜ.Adj c) ⊆ I.erase c := fun z hz =>
      Finset.mem_erase.mpr ⟨(Finset.mem_filter.mp hz).2.ne.symm,(Finset.mem_filter.mp hz).1⟩
    have small := Finset.card_le_card ns
    rw [er] at cut small
    omega
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (z : V) (za : z ∈ A) : z ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp za)
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  have active (w : V) (wb : w ∈ B) : N w = {x,y} := by
    have rest := Finset.sum_le_sum (s := B.erase w) (fun v hv' => atMost v (Finset.mem_of_mem_erase hv'))
    simp only [Finset.sum_const,smul_eq_mul,Finset.card_erase_of_mem wb,cb] at rest
    have sums := Finset.sum_erase_add B (fun v => (N v).card) wb
    have d := atMost w wb
    have size : (N w).card = 2 := by omega
    apply Finset.eq_of_subset_of_card_le _ (by rw [Finset.card_pair ne,size])
    intro v vn
    obtain ⟨va,m⟩ := Finset.mem_filter.mp vn
    have h := (cover_h13_missing_edge_row_union G hv ha C cc w v m.ne ((SimpleGraph.compl_adj G w v).mp m).2
      (out _ (Finset.mem_sdiff.mp wb).1) (out _ va)).trans (Finset.card_union_le _ _)
    have vr : t v ≤ 10 := cover_408_low_row_le_ten G hv ha hd p hp energy v va
    have wr : t w = (N w).card := (prof w wb).2
    change 12 ≤ t w + t v at h
    simpa only [Finset.mem_insert,Finset.mem_singleton] using only v va (by omega)
  have toB : B.filter (Gᶜ.Adj x) = B := Finset.filter_eq_self.mpr (by
    intro w wb
    have m : x ∈ N w := by rw [active w wb]; simp
    exact (Finset.mem_filter.mp m).2.symm)
  have row := cover_shell_row_identity G p x ((SimpleGraph.mem_neighborFinset G p x).mp xa) hp (hd x)
  change t x = (N x).card + _ at row
  have eqn : coreInducedEdgeCount Gᶜ I = coreInducedEdgeCount Gᶜ (I.erase x) + (I.filter (Gᶜ.Adj x)).card := by
    rw [cover_erase_edge_partition Gᶜ I x xi]
    apply congrArg (fun n : ℕ => coreInducedEdgeCount Gᶜ (I.erase x) + n)
    apply congrArg Finset.card
    ext u
    simp
  have upper := cover_408_shell_mantel G hv ha hd energy p hp (I.erase x) ((Finset.erase_subset _ _).trans sub)
  rw [Finset.card_erase_of_mem xi,ci] at upper
  have part : (N x).card = (I.filter (Gᶜ.Adj x)).card + B.card := by
    change (A.filter (Gᶜ.Adj x)).card = _
    rw [← dec,Finset.filter_union,Finset.card_union_of_disjoint (dj.mono (Finset.filter_subset _ _) (Finset.filter_subset _ _)),toB]
  omega


theorem cover_408_exists_regular_three_row (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) :
    ∃ w ∈ G.neighborFinset p, G.degree w = 13 ∧ ((G.neighborFinset p).filter (Gᶜ.Adj w)).card = 3 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun w => (C.filter (G.Adj w)).card
  let N := fun w => A.filter (Gᶜ.Adj w)
  let P := A.filter (fun w => 13 < G.degree w)
  let H := A.filter (fun w => 9 ≤ t w)
  let B := A \ P
  have q := (cover_h13_E408_all_charges_le_28 G hv ha hd energy p hp).1
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at q
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w - 13)) ≤ 28 at q
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  have ps : P ⊆ A := Finset.filter_subset _ _
  have cp : P.card ≤ 6 := by
    have cost := Finset.sum_le_sum (s := P) (f := fun _ => 1) (g := fun w => G.degree w - 13)
      (fun w hw => by have h : 13 < G.degree w := (Finset.mem_filter.mp hw).2; omega)
    simp only [Finset.sum_const,smul_eq_mul,mul_one] at cost
    have bound := Finset.sum_le_sum_of_subset_of_nonneg ps (f := fun w => G.degree w - 13) (fun _ _ _ => Nat.zero_le _)
    omega
  have ch : H.card ≤ 3 := by
    by_contra! big
    obtain ⟨I,ih,ci⟩ := Finset.exists_subset_card_eq (show 4 ≤ H.card by omega)
    have sub := ih.trans (show H ⊆ A from Finset.filter_subset _ _)
    have row := Finset.sum_le_sum (s := I) (f := fun _ => 9) (g := t) (fun w hw => (Finset.mem_filter.mp (ih hw)).2)
    simp only [Finset.sum_const,smul_eq_mul,ci] at row
    have sum : adjCount G I C = ∑ w ∈ I, t w := adjCount_eq_sum_filter G I C
    have cap := cover_408_shell_mantel G hv ha hd energy p hp I sub
    rw [ci] at cap
    have led := cover_shell_subset_charge G p hp hd I sub
    change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w - 13)) + coreInducedEdgeCount Gᶜ I =
      adjCount G I C + coreInducedEdgeCount Gᶜ (A \ I) + (∑ w ∈ A \ I, (G.degree w - 13)) at led
    omega
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (z : V) (za : z ∈ A) : z ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp za)
  have edge (u v : V) (ua : u ∈ A) (va : v ∈ A) (m : Gᶜ.Adj u v) : 12 ≤ t u + t v :=
    (cover_h13_missing_edge_row_union G hv ha C cc u v m.ne ((SimpleGraph.compl_adj G u v).mp m).2
      (out u ua) (out v va)).trans (Finset.card_union_le _ _)
  by_contra no
  have heavy (w : V) (wb : w ∈ B) (v : V) (vn : v ∈ N w) : 9 ≤ (N w).card ∧ w ∈ H := by
    obtain ⟨wa,np⟩ := Finset.mem_sdiff.mp wb
    have wr : G.degree w = 13 := by
      have h : ¬13 < G.degree w := fun h => np (Finset.mem_filter.mpr ⟨wa,h⟩)
      have := hd w
      omega
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp wa
    have r := cover_shell_row_identity G p w pw hp (hd w)
    rw [wr,Nat.sub_self,Nat.add_zero] at r
    change t w = (N w).card at r
    have alt := cover_408_regular_swap_outside_middle G hv ha hd energy p w pw hp wr
    change (N w).card ≤ 3 ∨ 9 ≤ (N w).card at alt
    have n3 : (N w).card ≠ 3 := fun e => no ⟨w,wa,wr,e⟩
    have large : 9 ≤ (N w).card := by
      by_contra! small
      have two : (N w).card ≤ 2 := by omega
      have maxrow (u : V) (un : u ∈ N w) : t u = 10 := by
        obtain ⟨ua,m⟩ := Finset.mem_filter.mp un
        have lo := edge w u wa ua m
        have hi : t u ≤ 10 := cover_408_low_row_le_ten G hv ha hd p hp energy u ua
        omega
      have one : (N w).card ≤ 1 := Finset.card_le_one.mpr (fun u hu s hs =>
        cover_408_low_unique_ten G hv ha hd energy p hp u s (Finset.mem_filter.mp hu).1
          (Finset.mem_filter.mp hs).1 (maxrow u hu) (maxrow s hs))
      have l := edge w v wa (Finset.mem_filter.mp vn).1 (Finset.mem_filter.mp vn).2
      have h := maxrow v vn
      omega
    exact ⟨large,Finset.mem_filter.mpr ⟨wa,r.symm ▸ large⟩⟩
  have isolated (w : V) (wb : w ∈ B) (v : V) (va : v ∈ A) : ¬Gᶜ.Adj w v := by
    intro m
    obtain ⟨d,wh⟩ := heavy w wb v (Finset.mem_filter.mpr ⟨va,m⟩)
    have incl : N w ⊆ P ∪ H.erase w := by
      intro z hz
      obtain ⟨za,e⟩ := Finset.mem_filter.mp hz
      by_cases zp : z ∈ P
      · exact Finset.mem_union_left _ zp
      · have zh := (heavy z (Finset.mem_sdiff.mpr ⟨za,zp⟩) w
          (Finset.mem_filter.mpr ⟨(Finset.mem_sdiff.mp wb).1,e.symm⟩)).2
        exact Finset.mem_union_right _ (Finset.mem_erase.mpr ⟨e.ne.symm,zh⟩)
    have count := (Finset.card_le_card incl).trans (Finset.card_union_le _ _)
    rw [Finset.card_erase_of_mem wh] at count
    omega
  have dj : Disjoint P B := Finset.disjoint_sdiff
  have dec : P ∪ B = A := Finset.union_sdiff_of_subset ps
  have cross : adjCount Gᶜ B P = 0 := by
    apply Finset.sum_eq_zero
    intro w wb
    apply Finset.sum_eq_zero
    intro z zp
    simp [isolated w wb z (ps zp)]
  have eb := adjCount_independent_zero Gᶜ B (fun {w} wb {z} zb _ => isolated w wb z (Finset.mem_sdiff.mp zb).1)
  rw [adjCount_self] at eb
  have part := core_edge_count_union Gᶜ P B dj
  rw [dec,adjCount_symm,cross] at part
  have lim := cover_408_shell_mantel G hv ha hd energy p hp P ps
  have sq : P.card^2 ≤ 36 := by simpa only [pow_two] using Nat.mul_le_mul cp cp
  omega


/-- A charge-at-most-28 shell has three hubs and ten lows. At least seven
regular lows miss every hub. At most one low is decorated. -/
theorem cover_408_low_shell_parts (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    ∃ S ⊆ A, S.card = 3 ∧ G.IsClique (S : Set V) ∧
      let B := A \ S
      B.card = 10 ∧ G.IsClique (B : Set V) ∧
      (∑ z ∈ B, (G.degree z - 13)) ≤ 1 ∧
      (∀ h ∈ S, 9 ≤ (C.filter (G.Adj h)).card) ∧
      adjCount G S C ≤ 28 ∧
      ∃ F ⊆ B, 7 ≤ F.card ∧
        (∀ w ∈ F, G.degree w = 13 ∧ ∀ h ∈ S, Gᶜ.Adj w h) ∧
        (∀ w ∈ B, G.degree w = 13 → ∀ h ∈ S, Gᶜ.Adj w h ↔ w ∈ F) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun w => (C.filter (G.Adj w)).card
  let g := fun w => G.degree w - 13
  let N := fun w => A.filter (Gᶜ.Adj w)
  obtain ⟨y,ya,hy,cs⟩ := cover_408_exists_regular_three_row G hv ha hd energy p hp
  let S := N y
  let B := A \ S
  change S.card = 3 at cs
  have ss : S ⊆ A := Finset.filter_subset _ _
  have sc := cover_408_missing_neighbor_clique G hv ha hd energy p hp y ya
  have es := adjCount_independent_zero Gᶜ S ((SimpleGraph.isIndepSet_compl G).mpr sc)
  rw [adjCount_self] at es
  have cb : B.card = 10 := by
    have h := Finset.card_sdiff_add_card_eq_card ss
    change B.card + S.card = A.card at h
    have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
    omega
  have row (w : V) (wa : w ∈ A) : t w = (N w).card + g w :=
    cover_shell_row_identity G p w ((SimpleGraph.mem_neighborFinset G p w).mp wa) hp (hd w)
  have r := row y ya
  change t y = S.card + (G.degree y - 13) at r
  rw [hy,Nat.sub_self,Nat.add_zero,cs] at r
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (z : V) (za : z ∈ A) : z ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp za)
  have edge (u v : V) (ua : u ∈ A) (va : v ∈ A) (m : Gᶜ.Adj u v) : 12 ≤ t u + t v :=
    (cover_h13_missing_edge_row_union G hv ha C cc u v m.ne ((SimpleGraph.compl_adj G u v).mp m).2
      (out u ua) (out v va)).trans (Finset.card_union_le _ _)
  have weights (w : V) (ws : w ∈ S) : 9 ≤ t w := by
    have h := edge y w ya (ss ws) (Finset.mem_filter.mp ws).2
    omega
  have low := Finset.sum_le_sum weights
  simp only [Finset.sum_const,smul_eq_mul,cs] at low
  have sum : adjCount G S C = ∑ w ∈ S, t w := adjCount_eq_sum_filter G S C
  have q := (cover_h13_E408_all_charges_le_28 G hv ha hd energy p hp).1
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at q
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, g w) ≤ 28 at q
  have ledger := cover_shell_subset_charge G p hp hd S ss
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, g w) + coreInducedEdgeCount Gᶜ S =
    adjCount G S C + coreInducedEdgeCount Gᶜ B + ∑ w ∈ B, g w at ledger
  have slack : coreInducedEdgeCount Gᶜ B + (∑ w ∈ B, g w) ≤ 1 := by omega
  have eb : coreInducedEdgeCount Gᶜ B = 0 := by
    by_contra non
    have deg (w : V) (wb : w ∈ B) : t w ≤ 4 := by
      have u := Finset.single_le_sum (f := g) (fun _ _ => Nat.zero_le _) wb
      have er : coreInducedEdgeCount Gᶜ B = coreInducedEdgeCount Gᶜ (B.erase w) + (B.filter (Gᶜ.Adj w)).card := by
        rw [cover_erase_edge_partition Gᶜ B w wb]
        apply congrArg (fun n : ℕ => coreInducedEdgeCount Gᶜ (B.erase w) + n)
        apply congrArg Finset.card
        ext z
        simp
      have dec : S ∪ B = A := Finset.union_sdiff_of_subset ss
      have cut := Finset.card_union_le (S.filter (Gᶜ.Adj w)) (B.filter (Gᶜ.Adj w))
      rw [← Finset.filter_union,dec] at cut
      have cap := Finset.card_le_card (Finset.filter_subset (Gᶜ.Adj w) S)
      change (N w).card ≤ _ at cut
      have rw' := row w (Finset.mem_sdiff.mp wb).1
      omega
    have bc : G.IsClique (B : Set V) := by
      intro u ub v vb uv
      by_contra n
      have h := edge u v (Finset.mem_sdiff.mp ub).1 (Finset.mem_sdiff.mp vb).1 ((SimpleGraph.compl_adj G u v).mpr ⟨uv,n⟩)
      have := deg u ub
      have := deg v vb
      omega
    have zero := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr bc)
    rw [adjCount_self] at zero
    omega
  have bc := cover_zero_missing_clique G B eb
  let F := B.filter (fun w => G.degree w = 13 ∧ N w = S)
  have fs : F ⊆ B := Finset.filter_subset _ _
  have ns (w : V) (wb : w ∈ B) : N w ⊆ S := by
    intro z hz
    obtain ⟨za,m⟩ := Finset.mem_filter.mp hz
    by_contra n
    exact ((SimpleGraph.compl_adj G w z).mp m).2 (bc wb (Finset.mem_sdiff.mpr ⟨za,n⟩) m.ne)
  have full (w : V) (wb : w ∈ B) (wr : G.degree w = 13) (v : V) (vn : v ∈ N w) : N w = S := by
    have wa := (Finset.mem_sdiff.mp wb).1
    have rw' := row w wa
    change t w = (N w).card + (G.degree w - 13) at rw'
    rw [wr,Nat.sub_self,Nat.add_zero] at rw'
    apply Finset.eq_of_subset_of_card_le (ns w wb)
    by_contra! small
    have two : (N w).card ≤ 2 := by omega
    have maxrow (u : V) (un : u ∈ N w) : t u = 10 := by
      obtain ⟨ua,m⟩ := Finset.mem_filter.mp un
      have h := edge w u wa ua m
      have l : t u ≤ 10 := cover_408_low_row_le_ten G hv ha hd p hp energy u ua
      omega
    have one : (N w).card ≤ 1 := Finset.card_le_one.mpr (fun u hu z hz =>
      cover_408_low_unique_ten G hv ha hd energy p hp u z (Finset.mem_filter.mp hu).1
        (Finset.mem_filter.mp hz).1 (maxrow u hu) (maxrow z hz))
    have h := edge w v wa (Finset.mem_filter.mp vn).1 (Finset.mem_filter.mp vn).2
    have := maxrow v vn
    omega
  have flo : 7 ≤ F.card := by
    have limb (w : V) (wb : w ∈ B) : (N w).card ≤ (if w ∈ F then 3 else 0) + 3 * g w := by
      have cap := Finset.card_le_card (ns w wb)
      by_cases wf : w ∈ F
      · simp only [if_pos wf]; omega
      simp only [if_neg wf,Nat.zero_add]
      by_cases wr : G.degree w = 13
      · have empty : N w = ∅ := Finset.eq_empty_iff_forall_notMem.mpr (fun v vn =>
          wf (Finset.mem_filter.mpr ⟨wb,wr,full w wb wr v vn⟩))
        rw [empty,Finset.card_empty]
        exact Nat.zero_le _
      · have := hd w
        dsimp only [g]
        omega
    have sumB := Finset.sum_le_sum limb
    rw [Finset.sum_add_distrib,← Finset.mul_sum] at sumB
    have cond : (∑ w ∈ B, (if w ∈ F then 3 else 0 : ℕ)) = F.card * 3 := by
      rw [← Finset.sum_filter]
      simp [Finset.filter_mem_eq_inter,Finset.inter_eq_right.mpr fs]
    rw [cond] at sumB
    have total : adjCount Gᶜ B S = ∑ w ∈ B, (N w).card := by
      rw [adjCount_eq_sum_filter]
      apply Finset.sum_congr rfl
      intro w wb
      apply congrArg Finset.card
      ext z
      simp only [N,Finset.mem_filter]
      exact ⟨fun h => ⟨ss h.1,h.2⟩,fun h => ⟨ns w wb (Finset.mem_filter.mpr h),h.2⟩⟩
    have part := core_edge_count_union Gᶜ S B Finset.disjoint_sdiff
    rw [Finset.union_sdiff_of_subset ss,adjCount_symm,total,eb,Nat.add_zero] at part
    change coreInducedEdgeCount Gᶜ A = _ at part
    have floor := cover_shell_missing_edges_ge_22 G ha p hp
    change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
    omega
  refine ⟨S,ss,cs,sc,cb,bc,by change (∑ w ∈ B, g w) ≤ 1; omega,weights,by change adjCount G S C ≤ 28; omega,F,fs,flo,?_,?_⟩
  · intro w wf
    obtain ⟨_,wr,eqn⟩ := Finset.mem_filter.mp wf
    refine ⟨wr,fun h hs => ?_⟩
    have mem : h ∈ N w := eqn.symm ▸ hs
    exact (Finset.mem_filter.mp mem).2
  · intro w wb wr h hs
    constructor
    · intro m
      exact Finset.mem_filter.mpr ⟨wb,wr,full w wb wr h (Finset.mem_filter.mpr ⟨ss hs,m⟩)⟩
    · intro wf
      have eqn : N w = S := (Finset.mem_filter.mp wf).2.2
      have mem : h ∈ N w := eqn.symm ▸ hs
      exact (Finset.mem_filter.mp mem).2


theorem cover_408_low_clique_row (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (K : Finset V) (ck : K.card = 11) (cl : G.IsClique (K : Set V))
    (p : V) (pk : p ∈ K) (hp : G.degree p = 13) :
    let T := G.neighborFinset p \ K
    T.card = 3 ∧ G.IsClique (T : Set V) ∧
      (∃ x ∈ T, ((G.neighborFinset x) \ K).card = 11) ∧
      ∃ F ⊆ K.erase p, 7 ≤ F.card ∧
        ∀ w ∈ K.erase p, G.degree w = 13 → ∀ h ∈ T, Gᶜ.Adj w h ↔ w ∈ F := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let T := A \ K
  obtain ⟨H,hs,ch,hc,_,_,_,wt,cap,F,fs,flo,full,prof⟩ := cover_408_low_shell_parts G hv ha hd energy p hp
  have ka : K.erase p ⊆ A := by
    intro w hw
    obtain ⟨wp,wk⟩ := Finset.mem_erase.mp hw
    exact (SimpleGraph.mem_neighborFinset G p w).mpr (cl pk wk wp.symm)
  have inside : A \ K.erase p = T := by
    ext w
    simp only [T,Finset.mem_sdiff,Finset.mem_erase]
    constructor
    · rintro ⟨wa,n⟩
      exact ⟨wa,fun wk => n ⟨((SimpleGraph.mem_neighborFinset G p w).mp wa).ne.symm,wk⟩⟩
    · rintro ⟨wa,n⟩
      exact ⟨wa,fun h => n h.2⟩
  have sizes := Finset.card_sdiff_add_card_eq_card ka
  rw [inside,Finset.card_erase_of_mem pk,ck] at sizes
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have ct : T.card = 3 := by omega
  have eqn : H = T := by
    apply Finset.eq_of_subset_of_card_le _ (ct.trans ch.symm).le
    intro h hh
    refine Finset.mem_sdiff.mpr ⟨hs hh,?_⟩
    intro hk
    have subF : F ⊆ T := by
      intro w wf
      have wa := (Finset.mem_sdiff.mp (fs wf)).1
      have e := (full w wf).2 h hh
      exact Finset.mem_sdiff.mpr ⟨wa,fun wk => ((SimpleGraph.compl_adj G w h).mp e).2 (cl wk hk e.ne)⟩
    have := Finset.card_le_card subF
    omega
  have back : A \ H = K.erase p := by
    rw [eqn,← inside]
    ext w
    simp only [Finset.mem_sdiff]
    by_cases h : w ∈ K.erase p
    · simp [h,ka h]
    · simp [h]
  obtain ⟨x,xh,weight⟩ : ∃ x ∈ H, (C.filter (G.Adj x)).card = 9 := by
    by_contra! no
    have tot := Finset.sum_le_sum (s := H) (f := fun _ => 10) (g := fun z => (C.filter (G.Adj z)).card)
      (fun z hz => by have low : 9 ≤ (C.filter (G.Adj z)).card := wt z hz; have n := no z hz; omega)
    rw [← adjCount_eq_sum_filter] at tot
    simp only [Finset.sum_const,smul_eq_mul,ch] at tot
    change adjCount G H C ≤ 28 at cap
    omega
  change G.IsClique (H : Set V) at hc
  change F ⊆ A \ H at fs
  rw [back] at fs
  rw [eqn] at hc xh
  have dj : Disjoint (T.erase x) (C.filter (G.Adj x)) := Finset.disjoint_left.mpr (by
    intro z zt zc
    have za := (Finset.mem_sdiff.mp (Finset.mem_erase.mp zt).2).1
    exact ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp (Finset.mem_filter.mp zc).1)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp za))
  have dec : G.neighborFinset x \ K = T.erase x ∪ C.filter (G.Adj x) := by
    ext z
    constructor
    · intro hz
      obtain ⟨zx,zk⟩ := Finset.mem_sdiff.mp hz
      have e := (SimpleGraph.mem_neighborFinset G x z).mp zx
      by_cases za : z ∈ A
      · exact Finset.mem_union_left _ (Finset.mem_erase.mpr ⟨e.ne.symm,Finset.mem_sdiff.mpr ⟨za,zk⟩⟩)
      · have zp : p ≠ z := fun h => zk (h ▸ pk)
        have zc := (SimpleGraph.mem_neighborFinset Gᶜ p z).mpr ((SimpleGraph.compl_adj G p z).mpr
          ⟨zp,fun h => za ((SimpleGraph.mem_neighborFinset G p z).mpr h)⟩)
        exact Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨zc,e⟩)
    · intro hz
      rcases Finset.mem_union.mp hz with zt|zc
      · obtain ⟨ne,zt⟩ := Finset.mem_erase.mp zt
        exact Finset.mem_sdiff.mpr ⟨(SimpleGraph.mem_neighborFinset G x z).mpr (hc xh zt ne.symm),
          (Finset.mem_sdiff.mp zt).2⟩
      · obtain ⟨zc,e⟩ := Finset.mem_filter.mp zc
        have m := (SimpleGraph.mem_neighborFinset Gᶜ p z).mp zc
        exact Finset.mem_sdiff.mpr ⟨(SimpleGraph.mem_neighborFinset G x z).mpr e,
          fun zk => ((SimpleGraph.compl_adj G p z).mp m).2 (cl pk zk m.ne)⟩
  refine ⟨ct,hc,⟨x,xh,?_⟩,F,fs,flo,?_⟩
  · rw [dec,Finset.card_union_of_disjoint dj,Finset.card_erase_of_mem xh,ct,weight]
  · intro w wk wr
    have inc := prof w (show w ∈ A \ H by rwa [back]) wr
    rwa [eqn] at inc


theorem cover_base_row_retained (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (K : Finset V) (cl : G.IsClique (K : Set V))
    (v : V) (vk : v ∈ K) (reg : G.degree v = 13) (x : V) (xk : x ∉ K)
    (absent : x ∉ G.neighborFinset v \ K) (size : (G.neighborFinset x \ K).card = 11) :
    let C := Gᶜ.neighborFinset v
    ∃ hx : x ∈ C, (G.induce (C : Set V)).degree ⟨x,hx⟩ = 11 ∧ G.neighborFinset x \ K ⊆ C := by
  classical
  let C := Gᶜ.neighborFinset v
  have xc : x ∈ C := (SimpleGraph.mem_neighborFinset Gᶜ v x).mpr ((SimpleGraph.compl_adj G v x).mpr
    ⟨fun h => xk (h ▸ vk),fun e => absent (Finset.mem_sdiff.mpr ⟨(SimpleGraph.mem_neighborFinset G v x).mpr e,xk⟩)⟩)
  have low := cover_h13_core_min_degree G hv ha v reg ⟨x,xc⟩
  have eqn := degree_induce_eq_filter G C ⟨x,xc⟩
  simp only [← SimpleGraph.ncard_neighborSet] at low eqn
  rw [eqn] at low
  have floor : 11 ≤ (C.filter (G.Adj x)).card := by convert low using 1 <;> congr 1 <;> ext w <;> simp
  have incl : C.filter (G.Adj x) ⊆ G.neighborFinset x \ K := by
    intro w hw
    obtain ⟨wc,e⟩ := Finset.mem_filter.mp hw
    have m := (SimpleGraph.mem_neighborFinset Gᶜ v w).mp wc
    exact Finset.mem_sdiff.mpr ⟨(SimpleGraph.mem_neighborFinset G x w).mpr e,
      fun wk => ((SimpleGraph.compl_adj G v w).mp m).2 (cl vk wk m.ne)⟩
  have same := Finset.eq_of_subset_of_card_le incl (size.le.trans floor)
  refine ⟨xc,?_,?_⟩
  · change (G.induce (C : Set V)).degree ⟨x,xc⟩ = 11
    have cd : (C.filter (G.Adj x)).card = 11 := (congrArg Finset.card same).trans size
    simp only [← SimpleGraph.ncard_neighborSet] at eqn ⊢
    rw [eqn]
    convert cd using 1 <;> congr 1 <;> ext w <;> simp
  · rw [← same]
    exact Finset.filter_subset _ _


/-- At most one low vertex of the eleven-clique can have degree above thirteen. -/
theorem cover_408_low_regular_clique (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) :
    ∃ K : Finset V, K.card = 11 ∧ G.IsClique (K : Set V) ∧ 10 ≤ (K.filter (fun w => G.degree w = 13)).card := by
  classical
  let A := G.neighborFinset p
  obtain ⟨S,ss,_,_,cb,bc,budget,_⟩ := cover_408_low_shell_parts G hv ha hd energy p hp
  let B := A \ S
  let K := insert p B
  let R := K.filter (fun w => G.degree w = 13)
  have pb : p ∉ B := fun h => ((SimpleGraph.mem_neighborFinset G p p).mp (Finset.mem_sdiff.mp h).1).ne rfl
  have ck : K.card = 11 := by change (insert p B).card = 11; rw [Finset.card_insert_of_notMem pb]; exact congrArg (· + 1) cb
  have sum : (∑ w ∈ K, (G.degree w - 13)) ≤ 1 := by
    change (∑ w ∈ insert p B, (G.degree w - 13)) ≤ 1
    rw [Finset.sum_insert pb,hp,Nat.sub_self,Nat.zero_add]
    exact budget
  have pos (w : V) (hw : w ∈ K \ R) : 1 ≤ G.degree w - 13 := by
    obtain ⟨wk,n⟩ := Finset.mem_sdiff.mp hw
    have ne : G.degree w ≠ 13 := fun e => n (Finset.mem_filter.mpr ⟨wk,e⟩)
    have := hd w
    omega
  have cnt := Finset.sum_le_sum pos
  simp only [Finset.sum_const,smul_eq_mul,mul_one] at cnt
  have cap := Finset.sum_le_sum_of_subset_of_nonneg (show K \ R ⊆ K from Finset.sdiff_subset)
    (f := fun w => G.degree w - 13) (fun _ _ _ => Nat.zero_le _)
  have cards := Finset.card_sdiff_add_card_eq_card (show R ⊆ K from Finset.filter_subset _ _)
  refine ⟨K,ck,?_,by change 10 ≤ R.card; omega⟩
  change G.IsClique ((insert p B : Finset V) : Set V)
  rw [Finset.coe_insert]
  exact bc.insert (fun w wb _ => (SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp wb).1)

/-- Deficient vertices in a third core exclude all the low-charge row profiles,
including a possible decorated low. -/
theorem cover_h13_E408_empty (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408) : False := by
  classical
  obtain ⟨p,hp⟩ : ∃ w, G.degree w = 13 := by
    by_contra! neg
    have sum := Finset.sum_le_sum (s := (Finset.univ : Finset V)) (f := fun _ => 14)
      (g := fun w => G.degree w) (fun w _ => show 14 ≤ G.degree w by have := hd w; have := neg w; omega)
    simp only [Finset.sum_const,Finset.card_univ,smul_eq_mul,hv] at sum
    rw [G.sum_degrees_eq_twice_card_edges] at sum
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at energy sum
    omega
  obtain ⟨K,ck,cl,num⟩ := cover_408_low_regular_clique G hv ha hd energy p hp
  let R := K.filter (fun w => G.degree w = 13)
  let row := fun w => G.neighborFinset w \ K
  let rows := R.image row
  have profile (w : V) (wr : w ∈ R) := cover_408_low_clique_row G hv ha hd energy K ck cl w
    (Finset.mem_filter.mp wr).1 (Finset.mem_filter.mp wr).2
  have size (w : V) (wr : w ∈ R) : (row w).card = 3 := (profile w wr).1
  have apart (v w : V) (vr : v ∈ R) (wr : w ∈ R) (ne : row v ≠ row w) : Disjoint (row v) (row w) := by
    apply Finset.disjoint_left.mpr
    intro x xv xw
    have wv : w ≠ v := fun h => ne (congrArg row h.symm)
    have wk := Finset.mem_erase.mpr ⟨wv,(Finset.mem_filter.mp wr).1⟩
    obtain ⟨F,_,_,act⟩ := (profile v vr).2.2.2
    have nf : w ∉ F := fun h => ((SimpleGraph.compl_adj G w x).mp
      ((act w wk (Finset.mem_filter.mp wr).2 x xv).mpr h)).2 ((SimpleGraph.mem_neighborFinset G w x).mp (Finset.mem_sdiff.mp xw).1)
    apply ne (Finset.eq_of_subset_of_card_le _ ((size w wr).trans (size v vr).symm).le)
    intro z zv
    have zk := (Finset.mem_sdiff.mp zv).2
    have wz : G.Adj w z := by
      by_contra miss
      exact nf ((act w wk (Finset.mem_filter.mp wr).2 z zv).mp
        ((SimpleGraph.compl_adj G w z).mpr ⟨fun h => zk (h ▸ (Finset.mem_filter.mp wr).1),miss⟩))
    exact Finset.mem_sdiff.mpr ⟨(SimpleGraph.mem_neighborFinset G w z).mpr wz,zk⟩
  have fibers (T : Finset V) (ht : T ∈ rows) : (R.filter (fun w => row w = T)).card ≤ 4 := by
    obtain ⟨v,vr,rfl⟩ := Finset.mem_image.mp ht
    obtain ⟨F,fs,seven,act⟩ := (profile v vr).2.2.2
    have fk : F ⊆ K := fs.trans (Finset.erase_subset _ _)
    have sub : R.filter (fun w => row w = row v) ⊆ K \ F := by
      intro w hw
      obtain ⟨wr,eqn⟩ := Finset.mem_filter.mp hw
      refine Finset.mem_sdiff.mpr ⟨(Finset.mem_filter.mp wr).1,?_⟩
      intro wf
      obtain ⟨x,xv⟩ := Finset.card_pos.mp (show 0 < (row v).card by rw [size v vr]; decide)
      have xw : x ∈ row w := eqn.symm ▸ xv
      exact ((SimpleGraph.compl_adj G w x).mp ((act w (fs wf) (Finset.mem_filter.mp wr).2 x xv).mpr wf)).2
        ((SimpleGraph.mem_neighborFinset G w x).mp (Finset.mem_sdiff.mp xw).1)
    have bound := Finset.card_le_card sub
    have sum := Finset.card_sdiff_add_card_eq_card fk
    omega
  have cnt := Finset.card_le_mul_card_image R 4 fibers
  change R.card ≤ 4 * rows.card at cnt
  change 10 ≤ R.card at num
  obtain ⟨J,js,cj⟩ := Finset.exists_subset_card_eq (show 3 ≤ rows.card by omega)
  obtain ⟨T,U,W,tu,tw,uw,eqJ⟩ := Finset.card_eq_three.mp cj
  obtain ⟨v,vr,ev⟩ := Finset.mem_image.mp (js (show T ∈ J by rw [eqJ]; simp))
  obtain ⟨w,wr,ew⟩ := Finset.mem_image.mp (js (show U ∈ J by rw [eqJ]; simp))
  obtain ⟨u,ur,eu⟩ := Finset.mem_image.mp (js (show W ∈ J by rw [eqJ]; simp))
  change row v = T at ev
  change row w = U at ew
  change row u = W at eu
  have dvw := apart v w vr wr (fun h => tu (ev.symm.trans (h.trans ew)))
  have dvu := apart v u vr ur (fun h => tw (ev.symm.trans (h.trans eu)))
  have dwu := apart w u wr ur (fun h => uw (ew.symm.trans (h.trans eu)))
  obtain ⟨a,at',adeg⟩ := (profile v vr).2.2.1
  obtain ⟨b,bt,bdeg⟩ := (profile w wr).2.2.1
  have ak := (Finset.mem_sdiff.mp at').2
  have bk := (Finset.mem_sdiff.mp bt).2
  have ax : a ∉ row w := Finset.disjoint_left.mp dvw at'
  have au : a ∉ row u := Finset.disjoint_left.mp dvu at'
  have bu : b ∉ row u := Finset.disjoint_left.mp dwu bt
  have wk := (Finset.mem_filter.mp wr).1
  have hw := (Finset.mem_filter.mp wr).2
  have uk := (Finset.mem_filter.mp ur).1
  have hu := (Finset.mem_filter.mp ur).2
  have ab : a ≠ b := fun h => ax (h.symm ▸ bt)
  obtain ⟨_,_,ret⟩ := cover_base_row_retained G hv ha K cl w wk hw a ak ax adeg
  have non : ¬G.Adj a b := by
    intro e
    have m := (SimpleGraph.mem_neighborFinset Gᶜ w b).mp (ret (Finset.mem_sdiff.mpr
      ⟨(SimpleGraph.mem_neighborFinset G a b).mpr e,bk⟩))
    exact ((SimpleGraph.compl_adj G w b).mp m).2 ((SimpleGraph.mem_neighborFinset G w b).mp (Finset.mem_sdiff.mp bt).1)
  let C := Gᶜ.neighborFinset u
  obtain ⟨ac,da,_⟩ := cover_base_row_retained G hv ha K cl u uk hu a ak au adeg
  obtain ⟨bc,db,_⟩ := cover_base_row_retained G hv ha K cl u uk hu b bk bu bdeg
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset u).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hu]
  have adm := core_admissible_nonNeighbors G 4 ha u C (by
    intro z hz
    have m := (SimpleGraph.mem_neighborFinset Gᶜ u z).mp hz
    exact ⟨m.ne.symm,((SimpleGraph.compl_adj G u z).mp m).2⟩)
  have clique := cover_core_degree_eleven_clique _ (by change Fintype.card C = 47; rwa [Fintype.card_coe]) adm
  exact non (@clique ⟨a,ac⟩ da ⟨b,bc⟩ db (fun h => ab (congrArg Subtype.val h)))

/-- Frozen h13 COVER theorem, for both original edge counts. -/
theorem cover_h13_verified (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w)
    (energy : G.edgeFinset.card = 407 ∨ G.edgeFinset.card = 408) : False := by
  rcases energy with h|h
  · exact cover_h13_E407_empty G hv ha hd h
  · exact cover_h13_E408_empty G hv ha hd h

end EG617
