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

end EG617
