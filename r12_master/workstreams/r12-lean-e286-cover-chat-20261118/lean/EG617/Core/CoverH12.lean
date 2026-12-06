module
public import EG617.Core.CoverPivotFloor

@[expose] public section
set_option autoImplicit false
attribute [local instance] Classical.propDecidable
open scoped BigOperators
namespace EG617
universe u
variable {V : Type u} [Fintype V]

theorem cover_pivot_row_identity (G : SimpleGraph V) (p y : V) (py : G.Adj p y)
    {d : ℕ} (hp : G.degree p = d) (hy : d ≤ G.degree y) :
    ((Gᶜ.neighborFinset p).filter (G.Adj y)).card =
      ((G.neighborFinset p).filter (Gᶜ.Adj y)).card + (G.degree y - d) := by
  classical
  obtain ⟨ins,rem⟩ := cover_repivot_sets G p y py
  rw [← ins,← rem,Finset.card_sdiff,Finset.card_sdiff,Finset.inter_comm]
  have bound := Finset.card_le_card (Finset.inter_subset_left
    (s₂ := Gᶜ.neighborFinset p) (s₁ := Gᶜ.neighborFinset y))
  have ltY := G.degree_lt_card_verts y
  have ltP := G.degree_lt_card_verts p
  rw [Finset.inter_comm] at bound
  simp only [SimpleGraph.card_neighborFinset_eq_degree,SimpleGraph.degree_compl] at bound ⊢
  omega

theorem cover_pivot_subset_charge (G : SimpleGraph V) (p : V) {d : ℕ} (hp : G.degree p = d)
    (hd : ∀ y, d ≤ G.degree y) (I : Finset V) (sub : I ⊆ G.neighborFinset p) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let B := A \ I
    let g := fun y => G.degree y - d
    coreInducedEdgeCount Gᶜ A + (∑ y ∈ A, g y) + coreInducedEdgeCount Gᶜ I =
      adjCount G I C + coreInducedEdgeCount Gᶜ B + ∑ y ∈ B, g y := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := A \ I
  let g := fun y => G.degree y - d
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have decomp : I ∪ B = A := Finset.union_sdiff_of_subset sub
  have row : adjCount G I C = adjCount Gᶜ I A + ∑ y ∈ I, g y := by
    rw [adjCount_eq_sum_filter,adjCount_eq_sum_filter,← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro y hy
    have eqn := cover_pivot_row_identity G p y
      ((SimpleGraph.mem_neighborFinset G p y).mp (sub hy)) hp (hd y)
    dsimp only [A,C,g]
    convert eqn using 2 <;> congr 1 <;> ext z <;> simp
  have edges := core_edge_count_union Gᶜ I B dj
  have adj := adjCount_union_right Gᶜ I I B dj
  have sums := Finset.sum_union (f := g) dj
  rw [decomp] at edges sums
  rw [decomp,adjCount_self] at adj
  change coreInducedEdgeCount Gᶜ A + (∑ y ∈ A, g y) + coreInducedEdgeCount Gᶜ I =
    adjCount G I C + coreInducedEdgeCount Gᶜ B + ∑ y ∈ B, g y
  omega

theorem cover_h12_core_min_degree (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (p : V) (hp : G.degree p = 12)
    (v : (Gᶜ.neighborFinset p : Set V)) :
    12 ≤ (G.induce (Gᶜ.neighborFinset p : Set V)).degree v := by
  classical
  let C := Gᶜ.neighborFinset p
  have cc : C.card = 48 := by
    change (Gᶜ.neighborFinset p).card = 48
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have avoid (z : V) (hz : z ∈ C) : p ≠ z ∧ ¬G.Adj p z :=
    (SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hz)
  let R := C.filter (G.Adj v.val)
  have sub : R ⊆ C := Finset.filter_subset _ _
  have inside : v.val ∈ C \ R := Finset.mem_sdiff.mpr ⟨v.property,fun h =>
    (Finset.mem_filter.mp h).2.ne rfl⟩
  have cap := cover_common_nonNeighbors_le_35 G hv ha p v.val (avoid _ v.property).1
    (avoid _ v.property).2 ((C \ R).erase v.val) (by
      intro z hz
      obtain ⟨hne,hz⟩ := Finset.mem_erase.mp hz
      obtain ⟨hz,hr⟩ := Finset.mem_sdiff.mp hz
      exact ⟨(avoid _ hz).1.symm,hne,(avoid _ hz).2,fun h => hr (Finset.mem_filter.mpr ⟨hz,h⟩)⟩)
  rw [Finset.card_erase_of_mem inside] at cap
  have eqn := degree_induce_eq_filter G C v
  simp only [← SimpleGraph.ncard_neighborSet] at eqn ⊢
  rw [eqn]
  change 12 ≤ R.card
  have := Finset.card_sdiff_add_card_eq_card sub
  omega


theorem cover_h12_missing_edge_row_union (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (C : Finset V) (hc : C.card = 48)
    (x y : V) (ne : x ≠ y) (hn : ¬G.Adj x y) (hx : x ∉ C) (hy : y ∉ C) :
    13 ≤ ((C.filter (G.Adj x)) ∪ (C.filter (G.Adj y))).card := by
  classical
  let R := C.filter (G.Adj x) ∪ C.filter (G.Adj y)
  have sub : R ⊆ C := Finset.union_subset (Finset.filter_subset _ _) (Finset.filter_subset _ _)
  have cap := cover_common_nonNeighbors_le_35 G hv ha x y ne hn (C \ R) (by
    intro z hz
    obtain ⟨hz,hr⟩ := Finset.mem_sdiff.mp hz
    exact ⟨fun e => hx (e ▸ hz),fun e => hy (e ▸ hz),
      fun e => hr (Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨hz,e⟩)),
      fun e => hr (Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨hz,e⟩))⟩)
  have := Finset.card_sdiff_add_card_eq_card sub
  change 13 ≤ R.card
  omega

theorem cover_outer_triangle_union (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (I C : Finset V) (dis : Disjoint I C) (hi : G.IsIndepSet (I : Set V))
    (ci : I.card = 3) (cc : C.card = 48) :
    25 ≤ (I.biUnion (fun x => C.filter (G.Adj x))).card := by
  classical
  let R := I.biUnion (fun x => C.filter (G.Adj x))
  have sub : R ⊆ C := by
    intro z hz
    obtain ⟨_,_,h⟩ := Finset.mem_biUnion.mp hz
    exact (Finset.mem_filter.mp h).1
  have eqn := Finset.card_sdiff_add_card_eq_card sub
  change 25 ≤ R.card
  by_contra! small
  obtain ⟨J,hj,cj,ind⟩ := cover_independent_three G ha (C \ R) (by omega)
  have cap := cover_uncovered_independent_budget G ha I C dis hi J hj ind
  omega

theorem cover_uncovered_independent_bound (G : SimpleGraph V) {k : ℕ} (ha : CoreAdmissible k G)
    (I C : Finset V) (dis : Disjoint I C) (hi : G.IsIndepSet (I : Set V))
    (J : Finset V) (hj : J ⊆ C \ I.biUnion (fun x => C.filter (G.Adj x)))
    (ind : G.IsIndepSet (J : Set V)) : I.card + J.card ≤ k := by
  classical
  have dj := dis.mono_right (show J ⊆ C from fun z hz => (Finset.mem_sdiff.mp (hj hz)).1)
  have cross (x) (hx : x ∈ I) (z) (hz : z ∈ J) : ¬G.Adj x z := by
    intro h
    obtain ⟨inC,out⟩ := Finset.mem_sdiff.mp (hj hz)
    exact out (Finset.mem_biUnion.mpr ⟨x,hx,Finset.mem_filter.mpr ⟨inC,h⟩⟩)
  have bound := ha.1 (I ∪ J) (by
    intro x hx y hy ne
    rcases Finset.mem_union.mp hx with hx|hx <;> rcases Finset.mem_union.mp hy with hy|hy
    · exact hi hx hy ne
    · exact cross _ hx _ hy
    · exact fun e => cross _ hy _ hx e.symm
    · exact ind hx hy ne)
  rwa [Finset.card_union_of_disjoint dj] at bound

theorem cover_inner_triangle_union (G : SimpleGraph V) (ha : CoreAdmissible 4 G)
    (I C : Finset V) (dis : Disjoint I C) (hi : G.IsIndepSet (I : Set V))
    (ci : I.card = 3) (cc : C.card = 35) :
    24 ≤ (I.biUnion (fun x => C.filter (G.Adj x))).card := by
  classical
  let R := I.biUnion (fun x => C.filter (G.Adj x))
  have clique : G.IsClique ((C \ R : Finset V) : Set V) := by
    intro x hx y hy ne
    by_contra h
    let J : Finset V := {x,y}
    have sub : J ⊆ C \ R := by
      intro z hz
      rcases Finset.mem_insert.mp hz with rfl | hz
      · exact hx
      · obtain rfl := Finset.mem_singleton.mp hz
        exact hy
    have ind : G.IsIndepSet (J : Set V) := by
      intro u hu v hv uv
      simp only [J,Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at hu hv
      rcases hu with rfl|rfl <;> rcases hv with rfl|rfl <;> first | contradiction | exact h | exact fun e => h e.symm
    have cap := cover_uncovered_independent_bound G ha I C dis hi J sub ind
    have cj : J.card = 2 := Finset.card_pair ne
    omega
  have cap := ha.2.1 (C \ R) clique
  have sub : R ⊆ C := by
    intro z hz
    obtain ⟨_,_,h⟩ := Finset.mem_biUnion.mp hz
    exact (Finset.mem_filter.mp h).1
  have eqn := Finset.card_sdiff_add_card_eq_card sub
  change 24 ≤ R.card
  omega

theorem cover_twelve_pivot_edges (G : SimpleGraph V) (p : V) (hp : G.degree p = 12)
    (hd : ∀ w, 12 ≤ G.degree w) :
    let A := G.neighborFinset p
    G.edgeFinset.card = 78 + (coreInducedEdgeCount Gᶜ A + ∑ w ∈ A, (G.degree w - 12)) +
      coreInducedEdgeCount G (Gᶜ.neighborFinset p) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  have ca : A.card = 12 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have split := core_shell_edge_degree_ledger G p
  obtain ⟨allEdges,allDegrees⟩ := split
  change G.edgeFinset.card = coreInducedEdgeCount G C + G.degree p + coreInducedEdgeCount G A + adjCount G A C at allEdges
  change (∑ x ∈ A, G.degree x) = G.degree p + 2 * coreInducedEdgeCount G A + adjCount G A C at allDegrees
  have deficit : (∑ x ∈ A, (G.degree x-12)) + ∑ _x ∈ A, 12 = ∑ x ∈ A, G.degree x := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl (fun x _ => Nat.sub_add_cancel (hd x))
  simp only [Finset.sum_const,smul_eq_mul,ca] at deficit
  have shell := core_compl_edge_count (G.induce (A : Set V))
  change coreInducedEdgeCount G A + _ = (Fintype.card A).choose 2 at shell
  rw [Fintype.card_coe,ca] at shell
  norm_num [Nat.choose_two_right] at shell
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  dsimp only
  change G.edgeFinset.card = 78 + (coreInducedEdgeCount Gᶜ A + _) + _
  rw [← me]
  change G.edgeFinset.card = 78 + ((G.induce (A : Set V))ᶜ.edgeFinset.card +
    ∑ x ∈ A, (G.degree x - 12)) + coreInducedEdgeCount G C
  simp only [SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard] at shell allEdges ⊢
  omega

theorem cover_twelve_shell_charge (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (p : V) (hp : G.degree p = 12) (hd : ∀ w, 12 ≤ G.degree w) (n m : ℕ)
    (nm : n + 4 ≤ 2*m)
    (pair : ∀ x ∈ G.neighborFinset p, ∀ y ∈ G.neighborFinset p, x ≠ y → ¬G.Adj x y →
      m ≤ ((Gᶜ.neighborFinset p).filter (G.Adj x)).card + ((Gᶜ.neighborFinset p).filter (G.Adj y)).card)
    (triangle : ∀ I ⊆ G.neighborFinset p, I.card = 3 → G.IsIndepSet (I : Set V) →
      n + 3 ≤ adjCount G I (Gᶜ.neighborFinset p)) :
    n ≤ coreInducedEdgeCount Gᶜ (G.neighborFinset p) + ∑ z ∈ G.neighborFinset p, (G.degree z - 12) := by
  classical
  let B := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  have cb : B.card = 12 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  by_contra! low
  have noTri (T : Finset V) (ts : T ⊆ B) (ct : T.card = 3) (ind : G.IsIndepSet (T : Set V)) : False := by
    have h := triangle T ts ct ind
    have small := core_induced_edges_le_choose Gᶜ T
    rw [ct] at small
    norm_num [Nat.choose_two_right] at small
    have led := cover_pivot_subset_charge G p hp hd T ts
    dsimp only at led
    omega
  have budget (U : Finset V) (sub : U ⊆ B) : adjCount G U C < n + U.card ^ 2 / 4 := by
    have cf : (Gᶜ.induce (U : Set V)).CliqueFree 3 := by
      intro S hs
      let T := S.image (fun z : (U : Set V) => z.val)
      have ct : T.card = 3 := (Finset.card_image_of_injective _ Subtype.val_injective).trans hs.card_eq
      have ts : T ⊆ G.neighborFinset p := by
        intro w hw
        obtain ⟨v,_,rfl⟩ := Finset.mem_image.mp hw
        exact sub v.property
      apply noTri T ts ct
      intro x hx y hy ne
      obtain ⟨a,aa,rfl⟩ := Finset.mem_image.mp hx
      obtain ⟨b,bb,rfl⟩ := Finset.mem_image.mp hy
      exact ((SimpleGraph.compl_adj G a.val b.val).mp (hs.isClique aa bb (fun e => ne (congrArg Subtype.val e)))).2
    have cap := cf.card_edgeFinset_le
    rw [SimpleGraph.turanNumber_two] at cap
    have upper : coreInducedEdgeCount Gᶜ U ≤ U.card ^ 2 / 4 := by
      simpa only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,
      Set.ncard_coe_finset] using cap
    have led := cover_pivot_subset_charge G p hp hd U sub
    dsimp only at led
    dsimp only [C]
    omega
  rcases cover_twelve_triangle_or_matching G ha p B cb (fun _ h => h) with tri|matching
  · obtain ⟨a,aa,b,bb,c,cc',ab,bc,ac,mab,mbc,mac⟩ := tri
    let T : Finset V := {a,b,c}
    have ts : T ⊆ B := by
      intro z hz
      simp only [T,Finset.mem_insert,Finset.mem_singleton] at hz
      rcases hz with rfl|rfl|rfl <;> assumption
    have ct : T.card = 3 := by simp [T,ab,bc,ac]
    have ind : G.IsIndepSet (T : Set V) := by
      intro u hu v hv' ne
      simp only [T,Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at hu hv'
      rcases hu with rfl|rfl|rfl <;> rcases hv' with rfl|rfl|rfl <;>
        first | contradiction | assumption | exact fun e => mab e.symm |
          exact fun e => mbc e.symm | exact fun e => mac e.symm
    exact noTri T ts ct ind
  · obtain ⟨a,aa,b,bb,c,cc',d,dd,ab,cd,dj,mab,mcd⟩ := matching
    let T := ({a,b} : Finset V) ∪ {c,d}
    have ts : T ⊆ B := by
      intro z hz
      simp only [T,Finset.mem_union,Finset.mem_insert,Finset.mem_singleton] at hz
      rcases hz with (rfl|rfl)|(rfl|rfl) <;> assumption
    have ct : T.card = 4 := by rw [Finset.card_union_of_disjoint dj,Finset.card_pair ab,Finset.card_pair cd]
    have first := pair a aa b bb ab mab
    have second := pair c cc' d dd cd mcd
    have lim := budget T ts
    rw [ct,adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ab,Finset.sum_pair cd] at lim
    change _ < n + 4 at lim
    dsimp only [C] at lim
    omega

/-- A 48-core of minimum degree at least twelve has at least 310 edges.
At inner energy 211 the strict two-row union bound raises the shell charge. -/
theorem cover_min_twelve_R448_floor (G : SimpleGraph V) (hv : Fintype.card V = 48)
    (ha : CoreAdmissible 4 G) (hd : ∀ z, 12 ≤ G.degree z) : 310 ≤ G.edgeFinset.card := by
  classical
  by_contra! small
  have reg : ∃ p, G.degree p = 12 := by
    by_contra! no
    have sum := Finset.sum_le_sum (s := (Finset.univ : Finset V)) (f := fun _ => 13)
      (g := fun z => G.degree z) (fun z _ => show 13 ≤ G.degree z by have := hd z; have := no z; omega)
    simp only [Finset.sum_const,Finset.card_univ,smul_eq_mul,hv] at sum
    rw [G.sum_degrees_eq_twice_card_edges] at sum
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at sum small
    omega
  obtain ⟨p,hp⟩ := reg
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  have cc : C.card = 35 := by
    change (Gᶜ.neighborFinset p).card = 35
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have adm := core_admissible_nonNeighbors G 3 ha p C (by
    intro w hw
    have h := (SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hw)
    exact ⟨h.1.symm,h.2⟩)
  have floor : 211 ≤ coreInducedEdgeCount G C :=
    cover_R335_edges_ge_211 _ (by change Fintype.card C = 35; rwa [Fintype.card_coe]) adm
  have out (w : V) (wa : w ∈ A) : w ∉ C := fun wc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp wc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp wa)
  have tri (I : Finset V) (sub : I ⊆ A) (ci : I.card = 3) (ind : G.IsIndepSet (I : Set V)) :
      24 ≤ adjCount G I C := by
    have lo := cover_inner_triangle_union G ha I C (Finset.disjoint_left.mpr (fun z hz => out z (sub hz))) ind ci cc
    have hi := Finset.card_biUnion_le (s := I) (t := fun z => C.filter (G.Adj z))
    rw [← adjCount_eq_sum_filter] at hi
    exact lo.trans hi
  have adm5 : CoreAdmissible 5 G := ⟨fun I hi => (ha.1 I hi).trans (by decide),ha.2⟩
  have ledger := cover_twelve_pivot_edges G p hp hd
  dsimp only at ledger
  by_cases eqn : coreInducedEdgeCount G C = 211
  · have q := cover_twelve_shell_charge G adm5 p hp hd 21 13 (by decide) (by
      intro x hx y hy xy non
      have lo := core_R4_row_union_ge_twelve G ha C cc x y xy non (out x hx) (out y hy)
      have neq := cover_211_pair_union_ne_twelve G ha C cc adm eqn x y xy non (out x hx) (out y hy)
      have hi := Finset.card_union_le (C.filter (G.Adj x)) (C.filter (G.Adj y))
      change 13 ≤ (C.filter (G.Adj x)).card + (C.filter (G.Adj y)).card
      omega) tri
    dsimp only [C] at eqn
    omega
  · have q := cover_twelve_shell_charge G adm5 p hp hd 20 12 (by decide) (by
      intro x hx y hy xy non
      exact (core_R4_row_union_ge_twelve G ha C cc x y xy non (out x hx) (out y hy)).trans (Finset.card_union_le _ _))
      (fun I h c i => (by decide : 20+3 ≤ 24).trans (tri I h c i))
    dsimp only [C] at eqn floor
    omega

/-- The degree-twelve terminal for the full hereditary 61-vertex contract. -/
theorem cover_h12_verified (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 12 ≤ G.degree z)
    (reg : ∃ p, G.degree p = 12) (energy : G.edgeFinset.card ≤ 408) : False := by
  classical
  obtain ⟨p,hp⟩ := reg
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  have cc : C.card = 48 := by
    change (Gᶜ.neighborFinset p).card = 48
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have adm := core_admissible_nonNeighbors G 4 ha p C (by
    intro w hw
    have h := (SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hw)
    exact ⟨h.1.symm,h.2⟩)
  have floor : 310 ≤ coreInducedEdgeCount G C := cover_min_twelve_R448_floor _
    (by change Fintype.card C = 48; rwa [Fintype.card_coe]) adm (cover_h12_core_min_degree G hv ha p hp)
  have out (w : V) (wa : w ∈ A) : w ∉ C := fun wc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp wc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp wa)
  have q := cover_twelve_shell_charge G ha p hp hd 22 13 (by decide) (by
    intro x hx y hy xy non
    exact (cover_h12_missing_edge_row_union G hv ha C cc x y xy non (out x hx) (out y hy)).trans (Finset.card_union_le _ _))
    (by
      intro I sub ci ind
      have lo := cover_outer_triangle_union G ha I C (Finset.disjoint_left.mpr (fun z hz => out z (sub hz))) ind ci cc
      have hi := Finset.card_biUnion_le (s := I) (t := fun z => C.filter (G.Adj z))
      rw [← adjCount_eq_sum_filter] at hi
      exact lo.trans hi)
  have ledger := cover_twelve_pivot_edges G p hp hd
  dsimp only at ledger
  dsimp only [C] at floor
  omega

end EG617
