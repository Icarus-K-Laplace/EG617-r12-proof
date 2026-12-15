module
public import EG617.Core.Core47Floor
import Mathlib.Tactic.Ring

@[expose] public section
set_option autoImplicit false
attribute [local instance] Classical.propDecidable
open scoped BigOperators
namespace EG617
universe u v
variable {V : Type u} {W : Type v} [Fintype V] [Fintype W]

/-- Relabel all three hereditary conditions, including the edge count on each subset. -/
theorem core_admissible_pull_iso {G : SimpleGraph V} {H : SimpleGraph W}
    (f : G ≃g H) (a : ℕ) (hH : CoreAdmissible a H) : CoreAdmissible a G := by
  classical
  constructor
  · intro S hi
    have h := hH.1 (S.image f) (by
      intro x hx y hy hxy hadj
      obtain ⟨s,hs,rfl⟩ := Finset.mem_image.mp hx
      obtain ⟨t,ht,rfl⟩ := Finset.mem_image.mp hy
      exact hi hs ht (fun he => hxy (congrArg f he)) (f.map_rel_iff.mp hadj))
    rwa [Finset.card_image_of_injective _ f.injective] at h
  constructor
  · intro S hc
    have h := hH.2.1 (S.image f) (by
      intro x hx y hy hxy
      obtain ⟨s,hs,rfl⟩ := Finset.mem_image.mp hx
      obtain ⟨t,ht,rfl⟩ := Finset.mem_image.mp hy
      exact f.map_rel_iff.mpr (hc hs ht (fun he => hxy (congrArg f he))))
    rwa [Finset.card_image_of_injective _ f.injective] at h
  · intro S
    let T := S.image f
    let g : S → T := fun s => ⟨f s.val, Finset.mem_image.mpr ⟨_,s.property,rfl⟩⟩
    have bij : Function.Bijective g := by
      constructor
      · intro s t h
        exact Subtype.ext (f.injective (congrArg Subtype.val h))
      · intro t
        obtain ⟨s,hs,h⟩ := Finset.mem_image.mp t.property
        exact ⟨⟨s,hs⟩,Subtype.ext h⟩
    let iso : G.induce (S : Set V) ≃g H.induce (T : Set W) :=
      { toEquiv := Equiv.ofBijective g bij
        map_rel_iff' := by intro x y; exact f.map_rel_iff }
    have count : coreInducedEdgeCount G S = coreInducedEdgeCount H T := iso.card_edgeFinset_eq
    have h := hH.2.2 T
    have card : T.card = S.card := Finset.card_image_of_injective _ f.injective
    rwa [count,← card]

theorem core47_floor_of_card (G : SimpleGraph V) (hn : Fintype.card V = 47)
    (h : CoreAdmissible 4 G) : 287 ≤ G.edgeFinset.card := by
  let iso := G.overFinIso hn
  have bound := core47_edge_floor_287 _ (core_admissible_pull_iso iso.symm 4 h)
  exact iso.card_edgeFinset_eq.symm ▸ bound

/-- Frozen COVER Section 1, every regular pivot has a 47-core of at least
287 edges and satisfies the exact shell charge identity. -/
theorem cover_h13_pivot_floor_ledger (G : SimpleGraph V) (hn : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ x, 13 ≤ G.degree x) (p : V) (hp : G.degree p = 13) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let q := (G.induce (A : Set V))ᶜ.edgeFinset.card + ∑ x ∈ A, (G.degree x - 13)
    C.card = 47 ∧ 287 ≤ coreInducedEdgeCount G C ∧
      G.edgeFinset.card = 91 + q + coreInducedEdgeCount G C := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree, G.degree_compl,hn,hp]
  have adm := core_admissible_nonNeighbors G 4 ha p C (by
    intro w hw
    have hm := (SimpleGraph.mem_neighborFinset Gᶜ p w).mp hw
    exact ⟨hm.ne.symm,((SimpleGraph.compl_adj G p w).mp hm).2⟩)
  have floor : 287 ≤ coreInducedEdgeCount G C :=
    core47_floor_of_card _ (by change Fintype.card C = 47; rwa [Fintype.card_coe]) adm
  have split := core_shell_edge_degree_ledger G p
  obtain ⟨allEdges,allDegrees⟩ := split
  change G.edgeFinset.card = coreInducedEdgeCount G C + G.degree p + coreInducedEdgeCount G A + adjCount G A C at allEdges
  change (∑ x ∈ A, G.degree x) = G.degree p + 2 * coreInducedEdgeCount G A + adjCount G A C at allDegrees
  have deficit : (∑ x ∈ A, (G.degree x-13)) + ∑ _x ∈ A, 13 = ∑ x ∈ A, G.degree x := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl (fun x _ => Nat.sub_add_cancel (hd x))
  simp only [Finset.sum_const,smul_eq_mul,ca] at deficit
  have shell := core_compl_edge_count (G.induce (A : Set V))
  change coreInducedEdgeCount G A + _ = (Fintype.card A).choose 2 at shell
  rw [Fintype.card_coe,ca] at shell
  norm_num [Nat.choose_two_right] at shell
  refine ⟨cc,floor,?_⟩
  change G.edgeFinset.card = 91 + ((G.induce (A : Set V))ᶜ.edgeFinset.card +
    ∑ x ∈ A, (G.degree x - 13)) + coreInducedEdgeCount G C
  simp only [SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard] at shell allEdges ⊢
  omega

/-- Frozen COVER upper bound at both energies, for every regular pivot. -/
theorem cover_h13_pivot_charge_upper (G : SimpleGraph V) (hn : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ x, 13 ≤ G.degree x) (p : V) (hp : G.degree p = 13) :
    let A := G.neighborFinset p
    let q := (G.induce (A : Set V))ᶜ.edgeFinset.card + ∑ x ∈ A, (G.degree x - 13)
    (G.edgeFinset.card = 407 → q ≤ 29) ∧ (G.edgeFinset.card = 408 → q ≤ 30) := by
  obtain ⟨_,floor,ledger⟩ := cover_h13_pivot_floor_ledger G hn ha hd p hp
  dsimp only
  constructor <;> intro he <;> omega

/-- A hereditary 24-set contains three independent vertices, expressed in the
ambient vertex type so it can be combined with an independent set outside. -/
theorem cover_independent_three (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (S : Finset V) (hs : 24 ≤ S.card) :
    ∃ I : Finset V, I ⊆ S ∧ I.card = 3 ∧ G.IsIndepSet (I : Set V) := by
  classical
  obtain ⟨T,ht,ct⟩ := Finset.exists_subset_card_eq hs
  let H := G.induce (T : Set V)
  have hn : ¬ CoreIndependenceBound 2 H := by
    intro h
    exact core_R224_empty_of_card H
      (by change Fintype.card T = 24; rwa [Fintype.card_coe])
      ⟨h,(core_admissible_induce G 5 ha T).2⟩
  unfold CoreIndependenceBound at hn
  push_neg at hn
  obtain ⟨J,hJ,cJ⟩ := hn
  obtain ⟨K,hK,cK⟩ := Finset.exists_subset_card_eq (show 3 ≤ J.card by omega)
  refine ⟨K.image Subtype.val,?_,?_,?_⟩
  · intro x hx
    obtain ⟨z,_,rfl⟩ := Finset.mem_image.mp hx
    exact ht z.property
  · rwa [Finset.card_image_of_injective _ Subtype.val_injective]
  · intro x hx y hy hxy
    obtain ⟨z,hz,rfl⟩ := Finset.mem_image.mp hx
    obtain ⟨w,hw,rfl⟩ := Finset.mem_image.mp hy
    exact hJ (hK hz) (hK hw) (fun h => hxy (congrArg Subtype.val h))

theorem cover_no_embedded_R336 (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (S : Finset V) (hs : S.card = 36) :
    ¬ CoreAdmissible 3 (G.induce (S : Set V)) := by
  classical
  intro h
  have floor := core_R336_edges_ge_234 _ (by change Fintype.card S = 36; rwa [Fintype.card_coe]) h
  have eS : 234 ≤ coreInducedEdgeCount G S := by
    simpa only [coreInducedEdgeCount, SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard] using floor
  have row (v : V) (hn : v ∉ S) : (S.filter (G.Adj v)).card ≤ 3 := by
    have dj : Disjoint ({v} : Finset V) S := Finset.disjoint_singleton_left.mpr hn
    have eqn := core_edge_count_union G {v} S dj
    have cap := ha.2.2 ({v} ∪ S)
    rw [Finset.card_union_of_disjoint dj,Finset.card_singleton,hs] at cap
    have val : D (1+36) = 237 := by decide
    rw [val] at cap
    rw [adjCount_eq_sum_filter] at eqn
    simp only [Finset.sum_singleton] at eqn
    omega
  have outside : 24 ≤ Sᶜ.card := by rw [Finset.card_compl,hs,hv]; decide
  obtain ⟨I,hi,ci,indI⟩ := cover_independent_three G ha Sᶜ outside
  let R := I.biUnion (fun v => S.filter (G.Adj v))
  have cr : R.card ≤ 9 := by
    have cr := Finset.card_biUnion_le (s := I) (t := fun v => S.filter (G.Adj v))
    have sum := Finset.sum_le_sum (s := I) (g := fun _ => 3)
      (fun v hv => row v (Finset.mem_compl.mp (hi hv)))
    simp only [Finset.sum_const,smul_eq_mul,ci] at sum
    exact cr.trans sum
  have sub : R ⊆ S := by
    intro z hz
    obtain ⟨v,_,hz⟩ := Finset.mem_biUnion.mp hz
    exact (Finset.mem_filter.mp hz).1
  have remain : 24 ≤ (S \ R).card := by
    have := Finset.card_sdiff_add_card_eq_card sub
    omega
  obtain ⟨J,hj,cj,indJ⟩ := cover_independent_three G ha _ remain
  have cross (x) (hx : x ∈ I) (y) (hy : y ∈ J) : ¬ G.Adj x y := by
    intro adj
    have mem := Finset.mem_sdiff.mp (hj hy)
    exact mem.2 (Finset.mem_biUnion.mpr ⟨x,hx,Finset.mem_filter.mpr ⟨mem.1,adj⟩⟩)
  have dj : Disjoint I J := Finset.disjoint_left.mpr (fun x hx hy =>
    Finset.mem_compl.mp (hi hx) (Finset.mem_sdiff.mp (hj hy)).1)
  have total := ha.1 (I ∪ J) (by
    intro x hx y hy ne
    rcases Finset.mem_union.mp hx with hx|hx <;> rcases Finset.mem_union.mp hy with hy|hy
    · exact indI hx hy ne
    · exact cross _ hx _ hy
    · exact fun adj => cross _ hy _ hx adj.symm
    · exact indJ hx hy ne)
  rw [Finset.card_union_of_disjoint dj,ci,cj] at total
  omega

theorem cover_common_nonNeighbors_le_35 (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (x y : V) (ne : x ≠ y) (hn : ¬G.Adj x y)
    (U : Finset V) (hu : ∀ z ∈ U, z ≠ x ∧ z ≠ y ∧ ¬G.Adj x z ∧ ¬G.Adj y z) :
    U.card ≤ 35 := by
  classical
  by_contra! h
  obtain ⟨S,sub,cs⟩ := Finset.exists_subset_card_eq (show 36 ≤ U.card by omega)
  exact cover_no_embedded_R336 G hv ha S cs
    (core_admissible_common_nonNeighbors G 3 ha x y ne hn S (fun z hz => hu z (sub hz)))

theorem cover_h13_missing_edge_row_union (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (C : Finset V) (hc : C.card = 47)
    (x y : V) (ne : x ≠ y) (hn : ¬G.Adj x y) (hx : x ∉ C) (hy : y ∉ C) :
    12 ≤ ((C.filter (G.Adj x)) ∪ (C.filter (G.Adj y))).card := by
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
  change 12 ≤ R.card
  omega

theorem cover_h13_core_min_degree (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (p : V) (hp : G.degree p = 13)
    (v : (Gᶜ.neighborFinset p : Set V)) :
    11 ≤ (G.induce (Gᶜ.neighborFinset p : Set V)).degree v := by
  classical
  let C := Gᶜ.neighborFinset p
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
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
  change 11 ≤ R.card
  have := Finset.card_sdiff_add_card_eq_card sub
  omega

theorem cover_core_degree_eleven_clique (G : SimpleGraph V) (hv : Fintype.card V = 47)
    (ha : CoreAdmissible 4 G) : G.IsClique {x | G.degree x = 11} := by
  classical
  intro x hx y hy ne
  change G.degree x = 11 at hx
  change G.degree y = 11 at hy
  by_contra hn
  let S := Gᶜ.neighborFinset x
  have cs : S.card = 35 := by
    change (Gᶜ.neighborFinset x).card = 35
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hx]
  have mem : y ∈ S := (SimpleGraph.mem_neighborFinset Gᶜ x y).mpr
    ((SimpleGraph.compl_adj G x y).mpr ⟨ne,hn⟩)
  have adm := core_admissible_nonNeighbors G 3 ha x S (by
    intro z hz
    have h := (SimpleGraph.compl_adj G x z).mp ((SimpleGraph.mem_neighborFinset Gᶜ x z).mp hz)
    exact ⟨h.1.symm,h.2⟩)
  have low := core_R335_degree_ge_twelve _ (by change Fintype.card S = 35; rwa [Fintype.card_coe]) adm ⟨y,mem⟩
  have eqn := degree_induce_eq_filter G S ⟨y,mem⟩
  simp only [← SimpleGraph.ncard_neighborSet] at eqn low
  rw [eqn] at low
  have sub : S.filter (G.Adj y) ⊆ G.neighborFinset y := fun z hz =>
    (SimpleGraph.mem_neighborFinset G y z).mpr (Finset.mem_filter.mp hz).2
  have size := Finset.card_le_card sub
  rw [SimpleGraph.card_neighborFinset_eq_degree,hy] at size
  have same : 12 ≤ (S.filter (G.Adj y)).card := by
    convert low using 1 <;> congr 1 <;> ext z <;> simp
  omega

/-- Vertices inserted into the new core are exactly old shell vertices
missing the repivot. The removed vertices form its old exterior row. -/
theorem cover_repivot_sets (G : SimpleGraph V) (p y : V) (py : G.Adj p y) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    Y \ C = (G.neighborFinset p).filter (Gᶜ.Adj y) ∧
      C \ Y = C.filter (G.Adj y) := by
  classical
  dsimp only
  constructor <;> ext z <;>
    simp only [Finset.mem_sdiff,Finset.mem_filter,SimpleGraph.mem_neighborFinset,
      SimpleGraph.compl_adj]
  · by_cases h : p = z
    · subst z; simp [py.symm]
    · simp [h] <;> tauto
  · by_cases h : y = z
    · subst z; simp [py]
    · simp [h]

theorem cover_repivot_equal_exchange (G : SimpleGraph V) (p y : V)
    (hp : G.degree p = G.degree y) :
    ((Gᶜ.neighborFinset y) \ (Gᶜ.neighborFinset p)).card =
      ((Gᶜ.neighborFinset p) \ (Gᶜ.neighborFinset y)).card := by
  classical
  have eqn : (Gᶜ.neighborFinset p).card = (Gᶜ.neighborFinset y).card := by
    simp only [SimpleGraph.card_neighborFinset_eq_degree,SimpleGraph.degree_compl,hp]
  rw [Finset.card_sdiff,Finset.card_sdiff,Finset.inter_comm]
  omega

/-- The exact inserted-degree ledger counts the retained and removed parts
of the old exterior separately. It uses no degree threshold. -/
theorem cover_inserted_degree_ledger (G : SimpleGraph V) (C Y : Finset V) :
    let S := Y \ C
    let Drow := C \ Y
    adjCount G S Y + adjCount G S Drow + 2 * coreInducedEdgeCount Gᶜ S =
      adjCount G S C + 2 * S.card.choose 2 := by
  classical
  let S := Y \ C
  let T := C ∩ Y
  let Drow := C \ Y
  have cy : T ∪ S = Y := by ext z; simp [T,S]; tauto
  have cc : T ∪ Drow = C := by ext z; simp [T,Drow]; tauto
  have dy : Disjoint T S := Finset.disjoint_left.mpr (fun z ht hs =>
    (Finset.mem_sdiff.mp hs).2 (Finset.mem_inter.mp ht).1)
  have dc : Disjoint T Drow := Finset.disjoint_left.mpr (fun z ht hs =>
    (Finset.mem_sdiff.mp hs).2 (Finset.mem_inter.mp ht).2)
  have newSum := adjCount_union_right G S T S dy
  have oldSum := adjCount_union_right G S T Drow dc
  rw [cy,adjCount_self] at newSum
  rw [cc] at oldSum
  have missing := core_induced_compl_edge_count G S
  change adjCount G S Y + adjCount G S Drow + 2 * coreInducedEdgeCount Gᶜ S =
    adjCount G S C + 2 * S.card.choose 2
  omega

/-- INS11 in additive form, retaining the nonnegative removed-row charge.
The degree bound belongs to the actual new core of the regular pivot y. -/
theorem cover_repivot_INS11 (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (p y : V) (py : G.Adj p y)
    (hp : G.degree p = 13) (hy : G.degree y = 13) :
    let C := Gᶜ.neighborFinset p
    let S := (G.neighborFinset p).filter (Gᶜ.Adj y)
    let Drow := C.filter (G.Adj y)
    11 * S.card + adjCount G S Drow + 2 * coreInducedEdgeCount Gᶜ S ≤
      adjCount G S C + 2 * S.card.choose 2 := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let S := Y \ C
  have point (z : V) (hz : z ∈ S) : 11 ≤ (Y.filter (G.Adj z)).card := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_min_degree G hv ha y hy ⟨z,mem⟩
    have eqn := degree_induce_eq_filter G Y ⟨z,mem⟩
    simp only [← SimpleGraph.ncard_neighborSet] at low eqn
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext w <;> simp
  have total := Finset.sum_le_sum point
  rw [← adjCount_eq_sum_filter] at total
  simp only [Finset.sum_const,smul_eq_mul] at total
  have ledger := cover_inserted_degree_ledger G C Y
  obtain ⟨hs,hr⟩ := cover_repivot_sets G p y py
  dsimp only
  rw [← hs,← hr]
  change 11 * S.card + adjCount G S (C \ Y) + 2 * coreInducedEdgeCount Gᶜ S ≤
    adjCount G S C + 2 * S.card.choose 2
  change adjCount G S Y + adjCount G S (C \ Y) + 2 * coreInducedEdgeCount Gᶜ S =
    adjCount G S C + 2 * S.card.choose 2 at ledger
  rw [Nat.mul_comm S.card 11] at total
  omega

/-- Exact exchange identity for two equally large cores. All incidence counts
use the graph induced on the corresponding old or new vertex set. -/
theorem cover_equal_exchange_identity (G : SimpleGraph V) (C Y : Finset V)
    (sizes : (Y \ C).card = (C \ Y).card) :
    let S := Y \ C
    let R := C \ Y
    coreInducedEdgeCount G C + adjCount G S Y + coreInducedEdgeCount Gᶜ S =
      coreInducedEdgeCount G Y + adjCount G R C + coreInducedEdgeCount Gᶜ R := by
  classical
  let S := Y \ C
  let R := C \ Y
  let T := C ∩ Y
  have cy : T ∪ S = Y := by ext z; simp [T,S]; tauto
  have cc : T ∪ R = C := by ext z; simp [T,R]; tauto
  have dy : Disjoint T S := Finset.disjoint_left.mpr (fun z ht hs =>
    (Finset.mem_sdiff.mp hs).2 (Finset.mem_inter.mp ht).1)
  have dc : Disjoint T R := Finset.disjoint_left.mpr (fun z ht hs =>
    (Finset.mem_sdiff.mp hs).2 (Finset.mem_inter.mp ht).2)
  have ey := core_edge_count_union G T S dy
  have ec := core_edge_count_union G T R dc
  have sy := adjCount_union_right G S T S dy
  have rc := adjCount_union_right G R T R dc
  rw [cy] at ey
  rw [cc] at ec
  rw [cy,adjCount_self,adjCount_symm G S T] at sy
  rw [cc,adjCount_self,adjCount_symm G R T] at rc
  have ms := core_induced_compl_edge_count G S
  have mr := core_induced_compl_edge_count G R
  change S.card = R.card at sizes
  rw [sizes] at ms
  change coreInducedEdgeCount G C + adjCount G S Y + coreInducedEdgeCount Gᶜ S =
    coreInducedEdgeCount G Y + adjCount G R C + coreInducedEdgeCount Gᶜ R
  omega

/-- Frozen Section 3 signed charge difference in balance form. Subtracting
the same beta times the exchange size on both sides yields the excess version. -/
theorem cover_repivot_charge_identity (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p y : V)
    (hp : G.degree p = 13) (hy : G.degree y = 13) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let S := Y \ C
    let R := C \ Y
    let q := fun z : V => (G.induce (G.neighborFinset z : Set V))ᶜ.edgeFinset.card +
      ∑ w ∈ G.neighborFinset z, (G.degree w - 13)
    q y + adjCount G S Y + coreInducedEdgeCount Gᶜ S =
      q p + adjCount G R C + coreInducedEdgeCount Gᶜ R := by
  obtain ⟨_,_,oldLedger⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  obtain ⟨_,_,newLedger⟩ := cover_h13_pivot_floor_ledger G hv ha hd y hy
  have exchange := cover_equal_exchange_identity G _ _ (cover_repivot_equal_exchange G p y (hp.trans hy.symm))
  dsimp only at exchange ⊢
  omega

/-- Independent choices from the uncovered core can be appended to the
independent shell set without introducing a cross edge. -/
theorem cover_uncovered_independent_budget (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (I C : Finset V) (dis : Disjoint I C) (hi : G.IsIndepSet (I : Set V))
    (J : Finset V) (hj : J ⊆ C \ I.biUnion (fun x => C.filter (G.Adj x)))
    (ind : G.IsIndepSet (J : Set V)) : I.card + J.card ≤ 5 := by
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

theorem cover_triangle_row_union (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (I C : Finset V) (dis : Disjoint I C) (hi : G.IsIndepSet (I : Set V))
    (ci : I.card = 3) (cc : C.card = 47) :
    24 ≤ (I.biUnion (fun x => C.filter (G.Adj x))).card := by
  classical
  let R := I.biUnion (fun x => C.filter (G.Adj x))
  have sub : R ⊆ C := by
    intro z hz
    obtain ⟨_,_,h⟩ := Finset.mem_biUnion.mp hz
    exact (Finset.mem_filter.mp h).1
  have eqn := Finset.card_sdiff_add_card_eq_card sub
  change 24 ≤ R.card
  by_contra! small
  obtain ⟨J,hj,cj,ind⟩ := cover_independent_three G ha (C \ R) (by omega)
  have cap := cover_uncovered_independent_budget G ha I C dis hi J hj ind
  omega

theorem cover_K4_row_union (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (I C : Finset V) (dis : Disjoint I C) (hi : G.IsIndepSet (I : Set V))
    (ci : I.card = 4) (cc : C.card = 47) :
    36 ≤ (I.biUnion (fun x => C.filter (G.Adj x))).card := by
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
    have cap := cover_uncovered_independent_budget G ha I C dis hi J sub ind
    have cj : J.card = 2 := Finset.card_pair ne
    omega
  have cap := ha.2.1 (C \ R) clique
  have sub : R ⊆ C := by
    intro z hz
    obtain ⟨_,_,h⟩ := Finset.mem_biUnion.mp hz
    exact (Finset.mem_filter.mp h).1
  have eqn := Finset.card_sdiff_add_card_eq_card sub
  change 36 ≤ R.card
  omega

theorem cover_shell_row_identity (G : SimpleGraph V) (p y : V) (py : G.Adj p y)
    (hp : G.degree p = 13) (hy : 13 ≤ G.degree y) :
    ((Gᶜ.neighborFinset p).filter (G.Adj y)).card =
      ((G.neighborFinset p).filter (Gᶜ.Adj y)).card + (G.degree y - 13) := by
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

/-- Frozen COVER (1), in additive form on arbitrary subsets of the actual shell. -/
theorem cover_shell_subset_charge (G : SimpleGraph V) (p : V) (hp : G.degree p = 13)
    (hd : ∀ y, 13 ≤ G.degree y) (I : Finset V) (sub : I ⊆ G.neighborFinset p) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let B := A \ I
    let g := fun y => G.degree y - 13
    coreInducedEdgeCount Gᶜ A + (∑ y ∈ A, g y) + coreInducedEdgeCount Gᶜ I =
      adjCount G I C + coreInducedEdgeCount Gᶜ B + ∑ y ∈ B, g y := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := A \ I
  let g := fun y => G.degree y - 13
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have decomp : I ∪ B = A := Finset.union_sdiff_of_subset sub
  have row : adjCount G I C = adjCount Gᶜ I A + ∑ y ∈ I, g y := by
    rw [adjCount_eq_sum_filter,adjCount_eq_sum_filter,← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro y hy
    have eqn := cover_shell_row_identity G p y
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

/-- A missing four-clique in a regular shell forces charge at least 30. -/
theorem cover_K4_charge_floor (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (I : Finset V) (sub : I ⊆ G.neighborFinset p) (hi : G.IsIndepSet (I : Set V))
    (ci : I.card = 4) :
    30 ≤ coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      ∑ z ∈ G.neighborFinset p, (G.degree z - 13) := by
  classical
  let C := Gᶜ.neighborFinset p
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have dj : Disjoint I C := Finset.disjoint_left.mpr (by
    intro z hz hc
    exact ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp (sub hz)))
  have cap := cover_K4_row_union G ha I C dj hi ci cc
  have total := Finset.card_biUnion_le (s := I) (t := fun z => C.filter (G.Adj z))
  rw [← adjCount_eq_sum_filter] at total
  have small := core_induced_edges_le_choose Gᶜ I
  rw [ci] at small
  norm_num [Nat.choose_two_right] at small
  have led := cover_shell_subset_charge G p hp hd I sub
  dsimp only at led
  change 36 ≤ _ at cap
  dsimp only [C] at total cap
  omega

/-- Section 3 equation (3) before subtracting a degree threshold. This
natural-number identity also applies when the removed degrees have deficits. -/
theorem cover_repivot_exact_row_charge (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p y : V)
    (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let S := Y \ C
    let R := C \ Y
    let B := A \ S
    let qy := (G.induce (G.neighborFinset y : Set V))ᶜ.edgeFinset.card +
      ∑ z ∈ G.neighborFinset y, (G.degree z - 13)
    qy + 2 * S.card.choose 2 =
      coreInducedEdgeCount Gᶜ B + (∑ z ∈ B, (G.degree z - 13)) +
      adjCount G R C + coreInducedEdgeCount Gᶜ R + adjCount G S R := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let S := Y \ C
  have sub : S ⊆ A := by
    change Y \ C ⊆ A
    rw [(cover_repivot_sets G p y py).1]
    exact Finset.filter_subset _ _
  have shell := cover_shell_subset_charge G p hp hd S sub
  have balance := cover_repivot_charge_identity G hv ha hd p y hp hy
  have insertLedger := cover_inserted_degree_ledger G C Y
  have oldMissing : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,
      core_induce_compl]
  dsimp only at shell balance insertLedger ⊢
  dsimp only [S,Y,C,A] at oldMissing shell insertLedger
  rw [oldMissing] at balance
  omega

/-- Frozen COVER Section 8 strict 211-edge floor, via the kernel-checked
Andrasfai--Erdos--Sos theorem applied to the complement. -/
theorem cover_R335_edges_ge_211 (G : SimpleGraph V) (hv : Fintype.card V = 35)
    (ha : CoreAdmissible 3 G) : 211 ≤ G.edgeFinset.card := by
  classical
  by_contra! he
  have md (v : V) : G.degree v ≤ 12 := by
    have rest := Finset.sum_le_sum (s := (Finset.univ : Finset V).erase v)
      (f := fun _ => 12) (g := fun w => G.degree w) (fun w _ => core_R335_degree_ge_twelve G hv ha w)
    simp [hv] at rest
    have total := Finset.sum_erase_add (Finset.univ : Finset V) (fun w => G.degree w) (Finset.mem_univ v)
    rw [G.sum_degrees_eq_twice_card_edges] at total
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at total he
    omega
  have cf : Gᶜ.CliqueFree 4 := by
    intro S hS
    have i := (SimpleGraph.isNClique_compl G).mp hS
    have cap := ha.1 S i.isIndepSet
    rw [i.card_eq] at cap
    omega
  haveI : Nonempty V := Fintype.card_pos_iff.mp (by omega)
  have lower : 22 ≤ Gᶜ.minDegree := Gᶜ.le_minDegree_of_forall_le_degree 22 (by
    intro v
    rw [G.degree_compl,hv]
    have := md v
    omega)
  obtain ⟨col⟩ := SimpleGraph.colorable_of_cliqueFree_lt_minDegree (G := Gᶜ) (r := 3) cf
    (by norm_num [hv]; omega)
  let fiber := fun i : Fin 3 => Finset.univ.filter (fun z : V => col z = i)
  have cap (i : Fin 3) : (fiber i).card ≤ 11 := by
    apply ha.2.1
    apply (SimpleGraph.isIndepSet_compl G).mp
    intro x hx y hy _
    exact col.not_adj_of_mem_colorClass (Finset.mem_filter.mp hx).2 (Finset.mem_filter.mp hy).2
  have total : (∑ i, (fiber i).card) = 35 := by
    simpa only [fiber,Finset.sum_const,smul_eq_mul,mul_one,Finset.card_univ,hv] using
      Finset.sum_fiberwise' (Finset.univ : Finset V) (fun z => col z) (fun _ => (1 : ℕ))
  have upper := Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 3)))
    (fun i _ => cap i)
  norm_num at upper
  omega

theorem cover_R223_edges_ge_131 (G : SimpleGraph V) (hv : Fintype.card V = 23)
    (ha : CoreAdmissible 2 G) : 131 ≤ G.edgeFinset.card := by
  classical
  have total := core_compl_edge_count G
  norm_num [Nat.choose_two_right,hv] at total
  by_contra! he
  have high : 121 ≤ Gᶜ.edgeFinset.card := by
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at total he ⊢
    omega
  have cf : Gᶜ.CliqueFree 3 := by
    intro S hS
    have h := (SimpleGraph.isNClique_compl G).mp hS
    have cap := ha.1 S h.isIndepSet
    rw [h.card_eq] at cap
    omega
  have bound : CoreIndependenceBound 11 Gᶜ := fun S h => ha.2.1 S ((SimpleGraph.isIndepSet_compl G).mp h)
  obtain ⟨_,_,_,_,_,ledger⟩ := r23_exact_neighbor_ledger Gᶜ hv cf bound (by
    simpa only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] using high)
  have upper := ledger.2.2.2.2.2.2.2.1
  simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at total upper he
  omega

/-- Removing twelve vertices of degree at least twelve from a 288-edge
graph leaves at most 210 edges, with every edge inside the removed set
counted exactly twice in the degree sum. -/
theorem cover_delete_twelve_cap (G : SimpleGraph V) (he : G.edgeFinset.card ≤ 288)
    (hd : ∀ z, 12 ≤ G.degree z) (U : Finset V) (cu : U.card = 12) :
    coreInducedEdgeCount G Uᶜ ≤ 210 := by
  classical
  have part := edge_partition G U
  have degree := adjCount_union_right G U U Uᶜ disjoint_compl_right
  rw [Finset.union_compl,adjCount_right_univ,adjCount_self] at degree
  have low := Finset.sum_le_sum (s := U) (f := fun _ => 12) (g := fun z => G.degree z) (fun z _ => hd z)
  simp only [Finset.sum_const,smul_eq_mul,cu] at low
  have small := core_induced_edges_le_choose G U
  rw [cu] at small
  norm_num [Nat.choose_two_right] at small
  simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at he part
  omega

/-- Equality case of the 288-core gate: a 12-vertex union of the two rows
forces a 14-set over its hereditary cap. -/
theorem cover_211_pair_union_ne_twelve (G : SimpleGraph V) (ha : CoreAdmissible 4 G)
    (C : Finset V) (cc : C.card = 35) (hc : CoreAdmissible 3 (G.induce (C : Set V)))
    (ec : coreInducedEdgeCount G C = 211) (x y : V) (ne : x ≠ y) (hn : ¬G.Adj x y)
    (hx : x ∉ C) (hy : y ∉ C) :
    ((C.filter (G.Adj x)) ∪ (C.filter (G.Adj y))).card ≠ 12 := by
  classical
  let U := C.filter (G.Adj x) ∪ C.filter (G.Adj y)
  let W := C \ U
  intro cu
  change U.card = 12 at cu
  have sub : U ⊆ C := Finset.union_subset (Finset.filter_subset _ _) (Finset.filter_subset _ _)
  have decomp : U ∪ W = C := Finset.union_sdiff_of_subset sub
  have dj : Disjoint U W := Finset.disjoint_sdiff
  have cw : W.card = 23 := by
    have := Finset.card_sdiff_add_card_eq_card sub
    change (C \ U).card = 23
    omega
  have adm := core_admissible_common_nonNeighbors G 2 ha x y ne hn W (by
    intro z hz
    obtain ⟨hz,out⟩ := Finset.mem_sdiff.mp hz
    exact ⟨fun e => hx (e ▸ hz),fun e => hy (e ▸ hz),
      fun e => out (Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨hz,e⟩)),
      fun e => out (Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨hz,e⟩))⟩)
  have ew := cover_R223_edges_ge_131 _ (by change Fintype.card W = 23; rwa [Fintype.card_coe]) adm
  change 131 ≤ coreInducedEdgeCount G W at ew
  have sum : 144 ≤ adjCount G U C := by
    rw [adjCount_eq_sum_filter]
    have point (z : V) (hz : z ∈ U) : 12 ≤ (C.filter (G.Adj z)).card := by
      have low := core_R335_degree_ge_twelve _ (by change Fintype.card C = 35; rwa [Fintype.card_coe]) hc ⟨z,sub hz⟩
      have eqn := degree_induce_eq_filter G C ⟨z,sub hz⟩
      simp only [← SimpleGraph.ncard_neighborSet] at low eqn
      rw [eqn] at low
      convert low using 1 <;> congr 1 <;> ext w <;> simp
    have sum := Finset.sum_le_sum point
    simpa only [Finset.sum_const,smul_eq_mul,cu] using sum
  have cross := adjCount_union_right G U U W dj
  rw [decomp,adjCount_self] at cross
  have edges := core_edge_count_union G U W dj
  rw [decomp] at edges
  have dense : 64 ≤ coreInducedEdgeCount G U := by omega
  have anti : U.filter (fun z => ¬G.Adj x z ∧ ¬G.Adj y z) = ∅ := by
    apply Finset.eq_empty_iff_forall_notMem.mpr
    intro z hz
    obtain ⟨hz,h1,h2⟩ := Finset.mem_filter.mp hz
    rcases Finset.mem_union.mp hz with hz | hz
    · exact h1 (Finset.mem_filter.mp hz).2
    · exact h2 (Finset.mem_filter.mp hz).2
  apply core_fourteen_cost_obstruction G ha.2.2 U cu x y ne (fun h => hx (sub h)) (fun h => hy (sub h))
  have comp := core_induced_compl_edge_count G U
  rw [cu] at comp
  norm_num [Nat.choose_two_right] at comp
  rw [anti,Finset.card_empty]
  omega

theorem cover_pair_row_charge (M : SimpleGraph V) (r : V → ℕ)
    (hrow : ∀ a, M.degree a ≤ r a) (a b : V) (hab : a ≠ b)
    : M.edgeFinset.card + r a + r b ≤ (∑ x : V, r x) + 1 := by
  classical
  let U := (Finset.univ.erase a).erase b
  have ha : a ∈ (Finset.univ : Finset V) := Finset.mem_univ _
  have hb : b ∈ (Finset.univ : Finset V).erase a := Finset.mem_erase.mpr ⟨hab.symm, Finset.mem_univ _⟩
  have hr1 := Finset.sum_erase_add (s := Finset.univ) (f := r) ha
  have hr2 := Finset.sum_erase_add (s := Finset.univ.erase a) (f := r) hb
  have hm1 := Finset.sum_erase_add (s := Finset.univ) (f := fun x => M.degree x) ha
  have hm2 := Finset.sum_erase_add (s := Finset.univ.erase a) (f := fun x => M.degree x) hb
  have hrest : (∑ x ∈ U, M.degree x) ≤ ∑ x ∈ U, r x := Finset.sum_le_sum (fun x _ => hrow x)
  have hinc := core_two_degrees_le_edges_add_one M a b hab
  have he := M.sum_degrees_eq_twice_card_edges
  simp only [SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard] at he hinc ⊢
  dsimp only [U] at hrest
  omega


theorem cover_degree_eleven_edges_ge_289 (G : SimpleGraph V)
    (hV : Fintype.card V = 47) (hG : CoreAdmissible 4 G) (v : V)
    (hd : G.degree v = 11) (hmin : ∀ w, 11 ≤ G.degree w) :
    289 ≤ G.edgeFinset.card := by
  classical
  by_contra! small
  let S := G.neighborFinset v
  let C := Gᶜ.neighborFinset v
  let M := (G.induce (S : Set V))ᶜ
  let r : ↥(S : Set V) → ℕ := fun a => (C.filter (G.Adj a)).card
  have hS : S.card = 11 := by
    simpa only [S, SimpleGraph.card_neighborFinset_eq_degree, ← SimpleGraph.ncard_neighborSet] using hd
  have hC : C.card = 35 := by
    have hc : C.card = Fintype.card V - 1 - G.degree v := G.degree_compl v
    omega
  have ha : CoreAdmissible 3 (G.induce (C : Set V)) :=
    core_admissible_nonNeighbors G 3 hG v C (by
      intro w hw
      have h := (SimpleGraph.mem_neighborFinset Gᶜ v w).mp hw
      exact ⟨h.ne.symm, ((SimpleGraph.compl_adj G v w).mp h).2⟩)
  have heC : 211 ≤ coreInducedEdgeCount G C := by
    have h := cover_R335_edges_ge_211 (G.induce (C : Set V))
      (by simpa only [Set.fintypeCard_eq_ncard, Set.ncard_coe_finset] using hC) ha
    simpa only [coreInducedEdgeCount, SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard] using h
  obtain ⟨x, hx, y, hy, hxy, hnxy⟩ := core_degree_eleven_neighbor_nonedge G hG.2.1 v hd
  have hSC : Disjoint S C := by
    rw [Finset.disjoint_left]
    intro z hz hzC
    exact ((SimpleGraph.compl_adj G v z).mp
      ((SimpleGraph.mem_neighborFinset Gᶜ v z).mp hzC)).2
      ((SimpleGraph.mem_neighborFinset G v z).mp hz)
  have hxC : x ∉ C := fun hxC => Finset.disjoint_left.mp hSC hx hxC
  have hyC : y ∉ C := fun hyC => Finset.disjoint_left.mp hSC hy hyC
  have hrow : ∀ a, M.degree a ≤ r a := fun a => core_shell_row_missing_degree_le G v hd hmin a
  have hpair : 12 ≤ r ⟨x, hx⟩ + r ⟨y, hy⟩ := by
    have hu := core_R4_row_union_ge_twelve G hG C hC x y hxy hnxy hxC hyC
    have hc := Finset.card_union_le (C.filter (G.Adj x)) (C.filter (G.Adj y))
    exact hu.trans hc
  have hrows := cover_pair_row_charge M r (by
    intro a
    simpa only [← SimpleGraph.ncard_neighborSet] using hrow a) ⟨x, hx⟩ ⟨y, hy⟩
    (fun he => hxy (congrArg Subtype.val he))
  have hcross : (∑ a : (S : Set V), r a) = adjCount G S C := by
    rw [adjCount_eq_sum_filter, ← Finset.sum_coe_sort S]
    rfl
  rw [hcross] at hrows
  have hcomp := core_compl_edge_count (G.induce (S : Set V))
  simp only [SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard,
    Set.ncard_coe_finset, hS] at hcomp
  norm_num only [Nat.choose_two_right] at hcomp
  have he := (core_shell_edge_degree_ledger G v).1
  dsimp only [M] at hrows
  have over : 212 ≤ coreInducedEdgeCount G C ∨ 13 ≤ r ⟨x,hx⟩ + r ⟨y,hy⟩ := by
    by_cases big : 212 ≤ coreInducedEdgeCount G C
    · exact Or.inl big
    · right
      have eqn : coreInducedEdgeCount G C = 211 := by omega
      have not12 := cover_211_pair_union_ne_twelve G hG C hC ha eqn x y hxy hnxy hxC hyC
      have lower := core_R4_row_union_ge_twelve G hG C hC x y hxy hnxy hxC hyC
      have upper := Finset.card_union_le (C.filter (G.Adj x)) (C.filter (G.Adj y))
      change 13 ≤ (C.filter (G.Adj x)).card + (C.filter (G.Adj y)).card
      omega
  simp only [coreInducedEdgeCount, SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard]
    at he heC hrows hcomp over small
  simp only [S,C,SimpleGraph.neighborFinset_def,← Set.toFinite_toFinset,
    ← SimpleGraph.ncard_neighborSet] at he heC hrows hcomp hd over hpair
  omega

theorem cover_h13_core_288_min_degree (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (p : V) (hp : G.degree p = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288)
    (z : (Gᶜ.neighborFinset p : Set V)) :
    12 ≤ (G.induce (Gᶜ.neighborFinset p : Set V)).degree z := by
  classical
  let C := Gᶜ.neighborFinset p
  let H := G.induce (C : Set V)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have adm := core_admissible_nonNeighbors G 4 ha p C (by
    intro w hw
    have h := (SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hw)
    exact ⟨h.1.symm,h.2⟩)
  have md (w : (C : Set V)) : 11 ≤ H.degree w := cover_h13_core_min_degree G hv ha p hp w
  change 12 ≤ H.degree z
  by_contra! low
  have dz : H.degree z = 11 := by have := md z; omega
  have big := cover_degree_eleven_edges_ge_289 H (by change Fintype.card C = 47; rwa [Fintype.card_coe]) adm z dz md
  change coreInducedEdgeCount G C ≤ 288 at he
  simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at he
  dsimp only [H] at big
  simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at big
  omega

/-- EDGE13 for every missing-shell edge of an actual regular-pivot core in
the licensed at-most-288 edge range. -/
theorem cover_h13_EDGE13 (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (p : V) (hp : G.degree p = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288)
    (x y : V) (ne : x ≠ y) (hn : ¬G.Adj x y)
    (hx : x ∉ Gᶜ.neighborFinset p) (hy : y ∉ Gᶜ.neighborFinset p) :
    let C := Gᶜ.neighborFinset p
    13 ≤ ((C.filter (G.Adj x)) ∪ (C.filter (G.Adj y))).card := by
  classical
  let C := Gᶜ.neighborFinset p
  let R := C.filter (G.Adj x) ∪ C.filter (G.Adj y)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have sub : R ⊆ C := Finset.union_subset (Finset.filter_subset _ _) (Finset.filter_subset _ _)
  change 13 ≤ R.card
  by_contra! small
  have card := Finset.card_sdiff_add_card_eq_card sub
  obtain ⟨W,hw,cw⟩ := Finset.exists_subset_card_eq (show 35 ≤ (C \ R).card by omega)
  have wc : W ⊆ C := fun z hz => (Finset.mem_sdiff.mp (hw hz)).1
  let X := C \ W
  have cx : X.card = 12 := by
    have := Finset.card_sdiff_add_card_eq_card wc
    change (C \ W).card = 12
    omega
  have adm := core_admissible_common_nonNeighbors G 3 ha x y ne hn W (by
    intro z hz
    obtain ⟨hz,out⟩ := Finset.mem_sdiff.mp (hw hz)
    exact ⟨fun e => hx (e ▸ hz),fun e => hy (e ▸ hz),
      fun e => out (Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨hz,e⟩)),
      fun e => out (Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨hz,e⟩))⟩)
  have ew := cover_R335_edges_ge_211 _ (by change Fintype.card W = 35; rwa [Fintype.card_coe]) adm
  change 211 ≤ coreInducedEdgeCount G W at ew
  have deg (z : V) (hz : z ∈ X) : 12 ≤ (C.filter (G.Adj z)).card := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_288_min_degree G hv ha p hp he ⟨z,mem⟩
    have eqn := degree_induce_eq_filter G C ⟨z,mem⟩
    simp only [← SimpleGraph.ncard_neighborSet] at low eqn
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext w <;> simp
  have sum := Finset.sum_le_sum deg
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul,cx] at sum
  have dj : Disjoint W X := Finset.disjoint_sdiff
  have decomp : W ∪ X = C := Finset.union_sdiff_of_subset wc
  have incid := adjCount_union_right G X W X dj
  rw [decomp,adjCount_self,adjCount_symm G X W] at incid
  have edges := core_edge_count_union G W X dj
  rw [decomp] at edges
  have cap := core_induced_edges_le_choose G X
  rw [cx] at cap
  norm_num [Nat.choose_two_right] at cap
  change coreInducedEdgeCount G C ≤ 288 at he
  omega

theorem cover_middle_degree_promotes (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p y : V)
    (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288) :
    let C := Gᶜ.neighborFinset p
    let S := Gᶜ.neighborFinset y \ C
    let qy := (G.induce (G.neighborFinset y : Set V))ᶜ.edgeFinset.card +
      ∑ z ∈ G.neighborFinset y, (G.degree z - 13)
    (3 ≤ S.card ∧ S.card ≤ 10 → 30 ≤ qy) ∧
      (4 ≤ S.card ∧ S.card ≤ 9 → 36 ≤ qy) := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let R := C \ Y
  let S := Y \ C
  have point (z : V) (hz : z ∈ R) : 12 ≤ (C.filter (G.Adj z)).card := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_288_min_degree G hv ha p hp he ⟨z,mem⟩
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
  dsimp only at charge ⊢
  dsimp only [S,R,Y,C] at sum
  have arith (d : ℕ) : (3 ≤ d ∧ d ≤ 10 → 30 + 2*d.choose 2 ≤ d*12) ∧
      (4 ≤ d ∧ d ≤ 9 → 36 + 2*d.choose 2 ≤ d*12) := by
    constructor <;> rintro ⟨h1,h2⟩ <;> interval_cases d <;> decide
  constructor
  · intro h
    have := (arith _).1 h
    omega
  · intro h
    have := (arith _).2 h
    omega

theorem cover_shell_missing_edges_ge_22 (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (p : V) (hp : G.degree p = 13) : 22 ≤ coreInducedEdgeCount Gᶜ (G.neighborFinset p) := by
  classical
  let A := G.neighborFinset p
  have cp : p ∉ A := by simp [A]
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have dj : Disjoint ({p} : Finset V) A := Finset.disjoint_singleton_left.mpr cp
  have cap := ha.2.2 ({p} ∪ A)
  rw [Finset.card_union_of_disjoint dj,Finset.card_singleton,ca] at cap
  have d14 : D (1+13) = 69 := by decide
  rw [d14] at cap
  have edges := core_edge_count_union G {p} A dj
  have row : adjCount G {p} A = 13 := by
    rw [adjCount_eq_sum_filter,Finset.sum_singleton,Finset.filter_eq_self.mpr
      (fun z hz => (SimpleGraph.mem_neighborFinset G p z).mp hz),ca]
  have comp := core_induced_compl_edge_count G A
  rw [ca] at comp
  norm_num [Nat.choose_two_right] at comp
  change 22 ≤ coreInducedEdgeCount Gᶜ A
  omega

theorem cover_shell_target_clique_cap (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (p : V) (I : Finset V) (sub : I ⊆ G.neighborFinset p) (cl : G.IsClique (I : Set V)) :
    I.card ≤ 10 := by
  classical
  have extCl : G.IsClique (insert p (I : Set V)) :=
    cl.insert (fun w hw _ => (SimpleGraph.mem_neighborFinset G p w).mp (sub hw))
  have bound := ha.2.1 (insert p I) (by simpa only [Finset.coe_insert] using extCl)
  have outside : p ∉ I := fun hp => ((SimpleGraph.mem_neighborFinset G p p).mp (sub hp)).ne rfl
  rw [Finset.card_insert_of_notMem outside] at bound
  omega

/-- At energy 408, an extreme middle degree of 3 or 10 saturates the old
core inequality and forces all four nonnegative corrections individually. -/
theorem cover_408_repivot_equality (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p y : V)
    (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (energy : G.edgeFinset.card = 408)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let S := Y \ C
    let R := C \ Y
    let B := A \ S
    let qy := (G.induce (G.neighborFinset y : Set V))ᶜ.edgeFinset.card +
      ∑ z ∈ G.neighborFinset y, (G.degree z - 13)
    S.card = 3 ∨ S.card = 10 →
      qy = 30 ∧ coreInducedEdgeCount Gᶜ B = 0 ∧ (∑ z ∈ B, (G.degree z - 13)) = 0 ∧
      adjCount G R C = 12 * S.card ∧ coreInducedEdgeCount Gᶜ R = 0 ∧ adjCount G S R = 0 ∧
      coreInducedEdgeCount G Y = 287 := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let R := C \ Y
  let S := Y \ C
  have point (z : V) (hz : z ∈ R) : 12 ≤ (C.filter (G.Adj z)).card := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_288_min_degree G hv ha p hp he ⟨z,mem⟩
    have eqn := degree_induce_eq_filter G C ⟨z,mem⟩
    simp only [← SimpleGraph.ncard_neighborSet] at low eqn
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext w <;> simp
  have sum := Finset.sum_le_sum point
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul] at sum
  have same : S.card = R.card := cover_repivot_equal_exchange G p y (hp.trans hy.symm)
  rw [← same] at sum
  dsimp only [R,S,C,Y] at sum
  have charge := cover_repivot_exact_row_charge G hv ha hd p y py hp hy
  obtain ⟨_,newFloor,newLedger⟩ := cover_h13_pivot_floor_ledger G hv ha hd y hy
  dsimp only at charge ⊢
  intro cs
  have scalar (d : ℕ) (hc : d = 3 ∨ d = 10) : 30 + 2 * d.choose 2 = d * 12 := by
    rcases hc with rfl | rfl <;> decide
  have val := scalar _ cs
  have upper := (cover_h13_pivot_charge_upper G hv ha hd y hy).2 energy
  simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at energy newLedger upper charge ⊢
  omega

/-- The inserted vertices in the energy-408 equality channel are a target
clique. Minimum degree 12 is obtained anew on the repivoted 287-edge core. -/
theorem cover_408_inserted_missing_zero (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p y : V)
    (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (energy : G.edgeFinset.card = 408)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let S := Y \ C
    S.card = 3 ∨ S.card = 10 → coreInducedEdgeCount Gᶜ S = 0 := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let S := Y \ C
  dsimp only
  intro h
  obtain ⟨qy,_,_,removed,kappa,_,newSize⟩ := cover_408_repivot_equality G hv ha hd p y py hp hy energy he h
  have point (z : V) (hz : z ∈ S) : 12 ≤ (Y.filter (G.Adj z)).card := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_288_min_degree G hv ha y hy (by omega) ⟨z,mem⟩
    have eqn := degree_induce_eq_filter G Y ⟨z,mem⟩
    simp only [← SimpleGraph.ncard_neighborSet] at low eqn
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext w <;> simp
  have sum := Finset.sum_le_sum point
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul] at sum
  have cap := (cover_h13_pivot_charge_upper G hv ha hd p hp).2 energy
  have balance := cover_repivot_charge_identity G hv ha hd p y hp hy
  dsimp only [S,C,Y] at sum
  dsimp only at balance ⊢
  omega

/-- Matching bound for a triangle-free set of endpoints in the actual shell.
The matching is supplied as two injective lists of disjoint endpoints. -/
theorem cover_shell_matching_charge (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (k : ℕ) (l r : Fin k ↪ V)
    (hl : ∀ i, l i ∈ G.neighborFinset p) (hr : ∀ i, r i ∈ G.neighborFinset p)
    (dis : ∀ i j, l i ≠ r j) (miss : ∀ i, ¬G.Adj (l i) (r i)) :
    let I := Finset.univ.map l ∪ Finset.univ.map r
    let q := coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      ∑ z ∈ G.neighborFinset p, (G.degree z - 13)
    (Gᶜ.induce (I : Set V)).CliqueFree 3 → 12*k ≤ q + k*k := by
  classical
  let L := Finset.univ.map l
  let R := Finset.univ.map r
  let I := L ∪ R
  let C := Gᶜ.neighborFinset p
  have dj : Disjoint L R := Finset.disjoint_left.mpr (by
    intro z hz hw
    obtain ⟨i,_,rfl⟩ := Finset.mem_map.mp hz
    obtain ⟨j,_,e⟩ := Finset.mem_map.mp hw
    exact dis i j e.symm)
  have sub : I ⊆ G.neighborFinset p := by
    intro z hz
    rcases Finset.mem_union.mp hz with h | h
    · obtain ⟨i,_,rfl⟩ := Finset.mem_map.mp h
      exact hl i
    · obtain ⟨i,_,rfl⟩ := Finset.mem_map.mp h
      exact hr i
  have out (z : V) (hz : z ∈ G.neighborFinset p) : z ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p z).mp hz)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have pair (i : Fin k) : 12 ≤ (C.filter (G.Adj (l i))).card + (C.filter (G.Adj (r i))).card :=
    (cover_h13_missing_edge_row_union G hv ha C cc _ _ (dis i i) (miss i) (out _ (hl i))
      (out _ (hr i))).trans (Finset.card_union_le _ _)
  have low := Finset.sum_le_sum (s := Finset.univ) (fun i _ => pair i)
  simp only [Finset.sum_const,Finset.card_univ,Fintype.card_fin,smul_eq_mul,Finset.sum_add_distrib] at low
  have eqn : adjCount G I C = (∑ i, (C.filter (G.Adj (l i))).card) +
      ∑ i, (C.filter (G.Adj (r i))).card := by
    rw [adjCount_eq_sum_filter,Finset.sum_union dj]
    simp [L,R,Finset.sum_map]
  have ci : I.card = k+k := by rw [Finset.card_union_of_disjoint dj]; simp [L,R]
  dsimp only
  intro cf
  have m : coreInducedEdgeCount Gᶜ I ≤ k*k := by
    change (Gᶜ.induce (I : Set V)).CliqueFree 3 at cf
    have h := cf.card_edgeFinset_le
    rw [SimpleGraph.turanNumber_two] at h
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,Set.ncard_coe_finset,ci] at h
    have ar : (k+k)^2 = (k*k)*4 := by ring
    rw [ar,Nat.mul_div_cancel _ (by decide : 0 < 4)] at h
    simpa only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] using h
  have ledger := cover_shell_subset_charge G p hp hd I sub
  dsimp only at ledger ⊢
  change coreInducedEdgeCount Gᶜ (G.neighborFinset p) + _ + coreInducedEdgeCount Gᶜ I =
    adjCount G I C + coreInducedEdgeCount Gᶜ _ + _ at ledger
  rw [eqn] at ledger
  rw [Nat.mul_comm 12 k]
  omega

/-- Any subset of a shell below charge 30 obeys the sharp K4-free Turan
cap. The four-clique obstruction is derived on the original parent. -/
theorem cover_low_charge_shell_turan (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (hq : coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      (∑ z ∈ G.neighborFinset p, (G.degree z - 13)) ≤ 29)
    (T : Finset V) (sub : T ⊆ G.neighborFinset p) :
    coreInducedEdgeCount Gᶜ T ≤ T.card^2 / 3 := by
  classical
  have cf : (Gᶜ.induce (T : Set V)).CliqueFree 4 := by
    intro S hs
    let I := S.image (fun z : (T : Set V) => z.val)
    have ci : I.card = 4 := (Finset.card_image_of_injective _ Subtype.val_injective).trans hs.card_eq
    have incl : I ⊆ G.neighborFinset p := by
      intro z hz
      obtain ⟨w,_,rfl⟩ := Finset.mem_image.mp hz
      exact sub w.property
    have ind : G.IsIndepSet (I : Set V) := by
      intro x hx y hy ne
      obtain ⟨u,hu,rfl⟩ := Finset.mem_image.mp hx
      obtain ⟨v,hv',rfl⟩ := Finset.mem_image.mp hy
      have edge := hs.isClique hu hv' (fun h => ne (congrArg Subtype.val h))
      exact ((SimpleGraph.compl_adj G u.val v.val).mp edge).2
    have cap := cover_K4_charge_floor G hv ha hd p hp I incl ind ci
    omega
  have cap := cf.card_edgeFinset_le
  rw [SimpleGraph.turanNumber_three] at cap
  simpa only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,
    Set.ncard_coe_finset] using cap

/-- Three shell rows of size at least eleven already force charge thirty. -/
theorem cover_three_heavy_rows (G : SimpleGraph V) (hd : ∀ z, 13 ≤ G.degree z)
    (p : V) (hp : G.degree p = 13)
    (hq : coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      (∑ z ∈ G.neighborFinset p, (G.degree z - 13)) ≤ 29) :
    ((G.neighborFinset p).filter (fun z => 11 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj z)).card)).card ≤ 2 := by
  classical
  let C := Gᶜ.neighborFinset p
  let X := (G.neighborFinset p).filter (fun z => 11 ≤ (C.filter (G.Adj z)).card)
  change X.card ≤ 2
  by_contra! big
  obtain ⟨T,sub,ct⟩ := Finset.exists_subset_card_eq (show 3 ≤ X.card by omega)
  have low := Finset.sum_le_sum (s := T) (f := fun _ => 11) (g := fun z => (C.filter (G.Adj z)).card)
    (fun z hz => (Finset.mem_filter.mp (sub hz)).2)
  rw [← adjCount_eq_sum_filter] at low
  simp only [Finset.sum_const,smul_eq_mul,ct] at low
  have ledger := cover_shell_subset_charge G p hp hd T
    (fun z hz => (Finset.mem_filter.mp (sub hz)).1)
  have cap := core_induced_edges_le_choose Gᶜ T
  rw [ct] at cap
  norm_num [Nat.choose_two_right] at cap
  dsimp only at ledger
  dsimp only [C] at low
  omega

/-- On a low-charge pivot whose core has at most 288 edges, two distinct
heavy rows force an outside missing edge. EDGE13 and the five-edge Turan
bound on those four endpoints contradict the subset charge identity. -/
theorem cover_low_charge_heavy_rows_unique (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288)
    (hq : coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      (∑ z ∈ G.neighborFinset p, (G.degree z - 13)) ≤ 29)
    (x y : V) (hx : x ∈ G.neighborFinset p) (hy : y ∈ G.neighborFinset p)
    (wx : 11 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj x)).card)
    (wy : 11 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj y)).card) : x = y := by
  classical
  by_contra ne
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := (A.erase x).erase y
  have ymem : y ∈ A.erase x := Finset.mem_erase.mpr ⟨Ne.symm ne,hy⟩
  have cb : B.card = 11 := by
    change ((A.erase x).erase y).card = 11
    rw [Finset.card_erase_of_mem ymem,Finset.card_erase_of_mem hx]
    change (G.neighborFinset p).card - 1 - 1 = 11
    rw [SimpleGraph.card_neighborFinset_eq_degree,hp]
  have ba : B ⊆ A := (Finset.erase_subset _ _).trans (Finset.erase_subset _ _)
  obtain ⟨a,ham,b,hbm,ab,miss⟩ : ∃ a ∈ B, ∃ b ∈ B, a ≠ b ∧ ¬G.Adj a b := by
    by_contra no
    have cl : G.IsClique (B : Set V) := by
      intro a ham b hbm ab
      by_contra miss
      exact no ⟨a,ham,b,hbm,ab,miss⟩
    have bound := cover_shell_target_clique_cap G ha p B ba cl
    omega
  let I := ({x,y} : Finset V) ∪ {a,b}
  have inner (w : V) (hw : w ∈ B) : w ≠ x ∧ w ≠ y := by
    obtain ⟨hwy,hw⟩ := Finset.mem_erase.mp hw
    exact ⟨(Finset.mem_erase.mp hw).1,hwy⟩
  obtain ⟨ax,ay⟩ := inner a ham
  obtain ⟨bx,by'⟩ := inner b hbm
  have dj : Disjoint ({x,y} : Finset V) {a,b} := by
    simp [Finset.disjoint_left,ax,ay,bx,by',Ne.symm ax,Ne.symm ay,Ne.symm bx,Ne.symm by']
  have size : I.card = 4 := by
    rw [Finset.card_union_of_disjoint dj,Finset.card_pair ne,Finset.card_pair ab]
  have sub : I ⊆ A := by
    intro w hw
    rcases Finset.mem_union.mp hw with h|h
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl <;> assumption
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl
      · exact ba ham
      · exact ba hbm
  have outside (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have edge := cover_h13_EDGE13 G hv ha p hp he a b ab miss (outside _ (ba ham)) (outside _ (ba hbm))
  have pair := Finset.card_union_le (C.filter (G.Adj a)) (C.filter (G.Adj b))
  change 13 ≤ ((C.filter (G.Adj a)) ∪ (C.filter (G.Adj b))).card at edge
  have cap := cover_low_charge_shell_turan G hv ha hd p hp hq I sub
  rw [size] at cap
  norm_num at cap
  have led := cover_shell_subset_charge G p hp hd I sub
  dsimp only at led
  rw [adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ne,Finset.sum_pair ab] at led
  dsimp only [C] at edge pair
  omega

/-- A set left after deleting one shell vertex contains a missing triangle
or two disjoint missing edges: every further one-vertex deletion still
leaves eleven points and hence contains a missing edge. -/
theorem cover_twelve_triangle_or_matching (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (p : V) (B : Finset V) (cb : B.card = 12) (sub : B ⊆ G.neighborFinset p) :
    (∃ a ∈ B, ∃ b ∈ B, ∃ c ∈ B, a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
       ¬G.Adj a b ∧ ¬G.Adj b c ∧ ¬G.Adj a c) ∨
    ∃ a ∈ B, ∃ b ∈ B, ∃ c ∈ B, ∃ d ∈ B, a ≠ b ∧ c ≠ d ∧
       Disjoint ({a,b} : Finset V) {c,d} ∧ ¬G.Adj a b ∧ ¬G.Adj c d := by
  classical
  have edge (T : Finset V) (ts : T ⊆ B) (ct : 11 ≤ T.card) :
      ∃ a ∈ T, ∃ b ∈ T, a ≠ b ∧ ¬G.Adj a b := by
    by_contra no
    have cap := cover_shell_target_clique_cap G ha p T (ts.trans sub) (by
      intro a ha b hb ab
      by_contra miss
      exact no ⟨a,ha,b,hb,ab,miss⟩)
    omega
  have erased (u : V) (hu : u ∈ B) := edge (B.erase u) (Finset.erase_subset _ _)
    (by rw [Finset.card_erase_of_mem hu,cb])
  obtain ⟨a,aa,b,bb,ab,mab⟩ := edge B (fun _ h => h) (by omega)
  by_cases matching : ∃ u ∈ B, ∃ v ∈ B, ∃ w ∈ B, ∃ t ∈ B, u ≠ v ∧ w ≠ t ∧
       Disjoint ({u,v} : Finset V) {w,t} ∧ ¬G.Adj u v ∧ ¬G.Adj w t
  · exact Or.inr matching
  left
  have meet (u v w t : V) (hu : u ∈ B) (hv : v ∈ B) (hw : w ∈ B) (ht : t ∈ B)
      (uv : u ≠ v) (wt : w ≠ t) (m1 : ¬G.Adj u v) (m2 : ¬G.Adj w t) :
      u = w ∨ u = t ∨ v = w ∨ v = t := by
    by_contra! h
    exact matching ⟨u,hu,v,hv,w,hw,t,ht,uv,wt,by
      simp [Finset.disjoint_left,h.1,h.2.1,h.2.2.1,h.2.2.2,
        Ne.symm h.1,Ne.symm h.2.1,Ne.symm h.2.2.1,Ne.symm h.2.2.2],m1,m2⟩
  have other (u v : V) (hu : u ∈ B) (hv : v ∈ B) (uv : u ≠ v) (muv : ¬G.Adj u v) :
      ∃ w ∈ B, w ≠ u ∧ w ≠ v ∧ ¬G.Adj v w := by
    obtain ⟨s,hs,t,ht,st,mst⟩ := erased u hu
    obtain ⟨su,hs⟩ := Finset.mem_erase.mp hs
    obtain ⟨tu,ht⟩ := Finset.mem_erase.mp ht
    rcases meet u v s t hu hv hs ht uv st muv mst with eq|eq|eq|eq
    · exact (su eq.symm).elim
    · exact (tu eq.symm).elim
    · subst s; exact ⟨t,ht,tu,st.symm,mst⟩
    · subst t; exact ⟨s,hs,su,st,fun e => mst e.symm⟩
  obtain ⟨s,hs,sa,sb,mbs⟩ := other a b aa bb ab mab
  obtain ⟨t,ht,tb,ta,mat⟩ := other b a bb aa ab.symm (fun e => mab e.symm)
  have st : s = t := by
    rcases meet b s a t bb hs aa ht sb.symm ta.symm mbs mat with eq|eq|eq|eq
    · exact (ab eq.symm).elim
    · exact (tb eq.symm).elim
    · exact (sa eq).elim
    · exact eq
  subst t
  exact ⟨a,aa,b,bb,s,hs,ab,sb.symm,sa.symm,mab,mbs,mat⟩

/-- Add a separate hub to a group of shell rows and charge their exact
incidences against the K4-free capacity of the resulting set. -/
theorem cover_hub_row_budget (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (hq : coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      (∑ z ∈ G.neighborFinset p, (G.degree z - 13)) ≤ 29)
    (x : V) (hx : x ∈ G.neighborFinset p) (T : Finset V) (xt : x ∉ T)
    (sub : T ⊆ G.neighborFinset p) :
    ((Gᶜ.neighborFinset p).filter (G.Adj x)).card + adjCount G T (Gᶜ.neighborFinset p) ≤
      29 + (T.card + 1)^2 / 3 := by
  classical
  have incl : insert x T ⊆ G.neighborFinset p := Finset.insert_subset hx sub
  have cap := cover_low_charge_shell_turan G hv ha hd p hp hq _ incl
  rw [Finset.card_insert_of_notMem xt] at cap
  have led := cover_shell_subset_charge G p hp hd _ incl
  dsimp only at led
  rw [adjCount_eq_sum_filter,Finset.sum_insert xt] at led
  rw [adjCount_eq_sum_filter]
  omega

theorem cover_low_charge_row_le_eleven (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288)
    (hq : coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      (∑ z ∈ G.neighborFinset p, (G.degree z - 13)) ≤ 29)
    (x : V) (hx : x ∈ G.neighborFinset p) :
    ((Gᶜ.neighborFinset p).filter (G.Adj x)).card ≤ 11 := by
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
      (C.filter (G.Adj x)).card + adjCount G T C ≤ 29 + (T.card+1)^2 / 3 :=
    cover_hub_row_budget G hv ha hd p hp hq x hx T
      (fun h => (Finset.mem_erase.mp (ts h)).1 rfl) (ts.trans sub)
  change (C.filter (G.Adj x)).card ≤ 11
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
    have union := cover_triangle_row_union G ha T C dj ind ct cc
    have incid := Finset.card_biUnion_le (s := T) (t := fun z => C.filter (G.Adj z))
    rw [← adjCount_eq_sum_filter] at incid
    have lim := budget T ts
    rw [ct] at lim
    omega
  · obtain ⟨a,aa,b,bb,c,cc',d,dd,ab,cd,dj,mab,mcd⟩ := matching
    let T := ({a,b} : Finset V) ∪ {c,d}
    have ts : T ⊆ B := by
      intro z hz
      simp only [T,Finset.mem_union,Finset.mem_insert,Finset.mem_singleton] at hz
      rcases hz with (rfl|rfl)|(rfl|rfl) <;> assumption
    have ct : T.card = 4 := by rw [Finset.card_union_of_disjoint dj,Finset.card_pair ab,Finset.card_pair cd]
    have pair (u v : V) (hu : u ∈ B) (hvv : v ∈ B) (ne : u ≠ v) (m : ¬G.Adj u v) :
        13 ≤ (C.filter (G.Adj u)).card + (C.filter (G.Adj v)).card :=
      (cover_h13_EDGE13 G hv ha p hp he u v ne m (out u (sub hu)) (out v (sub hvv))).trans
        (Finset.card_union_le _ _)
    have first := pair a b aa bb ab mab
    have second := pair c d cc' dd cd mcd
    have lim := budget T ts
    rw [ct,adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ab,Finset.sum_pair cd] at lim
    omega

/-- Frozen Section 9. Every actual low-charge, low-edge core has a regular
shell vertex of middle missing degree. EDGE13 isolates every regular row of
weight at most two; uniqueness then also excludes a regular weight-eleven hub. -/
theorem cover_low_charge_middle_vertex (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288)
    (hq : coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      (∑ z ∈ G.neighborFinset p, (G.degree z - 13)) ≤ 29) :
    ∃ y, G.Adj p y ∧ G.degree y = 13 ∧
      3 ≤ (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card ∧
      (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card ≤ 10 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun y : V => (C.filter (G.Adj y)).card
  let N := fun y : V => A.filter (Gᶜ.Adj y)
  let g := fun y : V => G.degree y - 13
  let P := A.filter (fun y => 0 < g y)
  have ps : P ⊆ A := Finset.filter_subset _ _
  have countP : P.card ≤ 7 := by
    have positive := Finset.sum_le_sum (s := P) (f := fun _ => 1) (g := g)
      (fun y hy => (Finset.mem_filter.mp hy).2)
    have subset := Finset.sum_le_sum_of_subset_of_nonneg ps (f := g) (fun _ _ _ => Nat.zero_le _)
    have floor := cover_shell_missing_edges_ge_22 G ha p hp
    simp only [Finset.sum_const,smul_eq_mul,mul_one] at positive
    change coreInducedEdgeCount Gᶜ A + (∑ y ∈ A, g y) ≤ 29 at hq
    change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
    omega
  have reg (y : V) (hy : y ∈ A) (ny : y ∉ P) : G.degree y = 13 := by
    have h : ¬ 0 < g y := fun pos => ny (Finset.mem_filter.mpr ⟨hy,pos⟩)
    dsimp only [g] at h
    have := hd y
    omega
  have row (y : V) (hy : y ∈ A) (yr : G.degree y = 13) : t y = (N y).card := by
    have eqn := cover_shell_row_identity G p y ((SimpleGraph.mem_neighborFinset G p y).mp hy) hp (hd y)
    simpa only [t,C,N,A,yr,Nat.sub_self,Nat.add_zero] using eqn
  have high (y : V) (hy : y ∈ A) : t y ≤ 11 :=
    cover_low_charge_row_le_eleven G hv ha hd p hp he hq y hy
  have outside (y : V) (hy : y ∈ A) : y ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p y).mp ((SimpleGraph.mem_neighborFinset Gᶜ p y).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p y).mp hy)
  have edge (u v : V) (hu : u ∈ A) (hv' : v ∈ A) (m : Gᶜ.Adj u v) : 13 ≤ t u + t v := by
    obtain ⟨ne,hn⟩ := (SimpleGraph.compl_adj G u v).mp m
    exact (cover_h13_EDGE13 G hv ha p hp he u v ne hn (outside _ hu) (outside _ hv')).trans
      (Finset.card_union_le _ _)
  by_contra no
  have cases' (y : V) (hy : y ∈ A) (yr : G.degree y = 13) : t y ≤ 2 ∨ t y = 11 := by
    have py := (SimpleGraph.mem_neighborFinset G p y).mp hy
    have swap := (cover_repivot_sets G p y py).1
    have bound := high y hy
    by_contra! h
    apply no
    refine ⟨y,py,yr,?_,?_⟩ <;> rw [swap] <;> have eqn := row y hy yr <;> dsimp only [N,A] at eqn <;> omega
  have iso (y : V) (hy : y ∈ A) (yr : G.degree y = 13) (small : t y ≤ 2) : (N y).card = 0 := by
    have one : (N y).card ≤ 1 := Finset.card_le_one.mpr (by
      intro u hu v hv'
      obtain ⟨ua,um⟩ := Finset.mem_filter.mp hu
      obtain ⟨va,vm⟩ := Finset.mem_filter.mp hv'
      have eu := edge y u hy ua um
      have ev := edge y v hy va vm
      exact cover_low_charge_heavy_rows_unique G hv ha hd p hp he hq u v ua va
        (show 11 ≤ t u by omega) (show 11 ≤ t v by omega))
    have eqn := row y hy yr
    by_contra nz
    obtain ⟨u,hu⟩ := Finset.card_pos.mp (Nat.pos_of_ne_zero nz)
    obtain ⟨ua,um⟩ := Finset.mem_filter.mp hu
    have := edge y u hy ua um
    have := high u ua
    omega
  have allZero (y : V) (hy : y ∈ A) (yr : G.degree y = 13) : (N y).card = 0 := by
    rcases cases' y hy yr with small|big
    · exact iso y hy yr small
    · have contained : N y ⊆ P := by
        intro u hu
        obtain ⟨ua,um⟩ := Finset.mem_filter.mp hu
        by_contra np
        have ur := reg u ua np
        rcases cases' u ua ur with small|heavy
        · have zero := iso u ua ur small
          have pos := Finset.card_pos.mpr (show (N u).Nonempty from
            ⟨y,Finset.mem_filter.mpr ⟨hy,um.symm⟩⟩)
          omega
        · have eqn := cover_low_charge_heavy_rows_unique G hv ha hd p hp he hq y u hy ua
            (show 11 ≤ t y by omega) (show 11 ≤ t u by omega)
          exact um.ne eqn
      have size := Finset.card_le_card contained
      have eqn := row y hy yr
      omega
  let B := A \ P
  have dj : Disjoint P B := Finset.disjoint_sdiff
  have decomp : P ∪ B = A := Finset.union_sdiff_of_subset ps
  have zero (w : V) (hw : w ∈ B) (z : V) (hz : z ∈ A) : ¬Gᶜ.Adj w z := by
    obtain ⟨wa,wp⟩ := Finset.mem_sdiff.mp hw
    have eqn := allZero w wa (reg w wa wp)
    intro adj
    have pos := Finset.card_pos.mpr (show (N w).Nonempty from ⟨z,Finset.mem_filter.mpr ⟨hz,adj⟩⟩)
    omega
  have cross : adjCount Gᶜ B P = 0 := by
    apply Finset.sum_eq_zero
    intro w hw
    apply Finset.sum_eq_zero
    intro z hz
    simp [zero w hw z (ps hz)]
  have internal := adjCount_independent_zero Gᶜ B (fun {w} hw {z} hz _ =>
    zero w hw z (Finset.mem_sdiff.mp hz).1)
  rw [adjCount_self] at internal
  have split := core_edge_count_union Gᶜ P B dj
  rw [decomp,adjCount_symm Gᶜ P B,cross] at split
  have cap := core_induced_edges_le_choose Gᶜ P
  have lim : P.card.choose 2 ≤ 21 := by
    exact (Nat.choose_le_choose 2 countP : P.card.choose 2 ≤ (7 : ℕ).choose 2)
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  omega

/-- Every actual regular pivot in the 407-edge layer has at least 289
core edges. Thus the exact ledger already rules out charges 28 and 29. -/
theorem cover_407_regular_charge_le_27 (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p : V) (hp : G.degree p = 13) :
    let A := G.neighborFinset p
    289 ≤ coreInducedEdgeCount G (Gᶜ.neighborFinset p) ∧
      (G.induce (A : Set V))ᶜ.edgeFinset.card + (∑ z ∈ A, (G.degree z - 13)) ≤ 27 := by
  classical
  have bounded (w : V) (hw : G.degree w = 13) :
      (G.induce (G.neighborFinset w : Set V))ᶜ.edgeFinset.card +
        (∑ x ∈ G.neighborFinset w, (G.degree x - 13)) ≤ 29 := by
    obtain ⟨_,floor,ledger⟩ := cover_h13_pivot_floor_ledger G hv ha hd w hw
    omega
  have upper := bounded p hp
  have missing : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card =
      coreInducedEdgeCount Gᶜ (G.neighborFinset p) := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [missing] at upper
  have floor : 289 ≤ coreInducedEdgeCount G (Gᶜ.neighborFinset p) := by
    by_contra! low
    obtain ⟨y,py,hy,h1,h2⟩ := cover_low_charge_middle_vertex G hv ha hd p hp (by omega) upper
    have lower := (cover_middle_degree_promotes G hv ha hd p y py hp hy (by omega)).1 ⟨h1,h2⟩
    have cap := bounded y hy
    omega
  obtain ⟨_,_,ledger⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  exact ⟨floor,by omega⟩

theorem cover_407_repivot_equality (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p y : V)
    (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (energy : G.edgeFinset.card ≤ 407) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let S := Y \ C
    let R := C \ Y
    let B := A \ S
    let qy := (G.induce (G.neighborFinset y : Set V))ᶜ.edgeFinset.card +
      ∑ z ∈ G.neighborFinset y, (G.degree z - 13)
    S.card = 3 ∨ S.card = 9 →
      qy = 27 ∧ coreInducedEdgeCount Gᶜ B = 0 ∧ (∑ z ∈ B, (G.degree z - 13)) = 0 ∧
      adjCount G R C = 11 * S.card ∧ coreInducedEdgeCount Gᶜ R = 0 ∧ adjCount G S R = 0 ∧
      coreInducedEdgeCount G Y = 289 := by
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
  dsimp only [R,S,C,Y] at sum
  have charge := cover_repivot_exact_row_charge G hv ha hd p y py hp hy
  obtain ⟨_,newFloor,newLedger⟩ := cover_h13_pivot_floor_ledger G hv ha hd y hy
  dsimp only at charge ⊢
  intro cs
  have scalar (d : ℕ) (hc : d = 3 ∨ d = 9) : 27 + 2 * d.choose 2 = d * 11 := by
    rcases hc with rfl | rfl <;> decide
  have val := scalar _ cs
  obtain ⟨strongFloor,upper⟩ := cover_407_regular_charge_le_27 G hv ha hd energy y hy
  change 289 ≤ coreInducedEdgeCount G Y at strongFloor
  dsimp only [Y] at strongFloor
  simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at energy newLedger upper charge ⊢
  omega

theorem cover_408_pivot_promotes_to_30 (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13)
    (q29 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ z ∈ G.neighborFinset p, (G.degree z - 13)) = 29) :
    ∃ y, G.Adj p y ∧ G.degree y = 13 ∧ coreInducedEdgeCount G (Gᶜ.neighborFinset y) = 287 ∧
      (G.induce (G.neighborFinset y : Set V))ᶜ.edgeFinset.card +
        (∑ z ∈ G.neighborFinset y, (G.degree z - 13)) = 30 := by
  classical
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
  have missing : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card =
      coreInducedEdgeCount Gᶜ (G.neighborFinset p) := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [missing] at q29
  obtain ⟨y,py,hy,h1,h2⟩ := cover_low_charge_middle_vertex G hv ha hd p hp he q29.le
  have lower := (cover_middle_degree_promotes G hv ha hd p y py hp hy he).1 ⟨h1,h2⟩
  obtain ⟨_,floor,ledger⟩ := cover_h13_pivot_floor_ledger G hv ha hd y hy
  exact ⟨y,py,hy,by omega,by omega⟩

theorem cover_407_inserted_missing_zero (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p y : V)
    (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (energy : G.edgeFinset.card ≤ 407) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let S := Y \ C
    S.card = 3 ∨ S.card = 9 → coreInducedEdgeCount Gᶜ S = 0 := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let S := Y \ C
  dsimp only
  intro h
  obtain ⟨qy,_,_,removed,kappa,_,newSize⟩ := cover_407_repivot_equality G hv ha hd p y py hp hy energy h
  have point (z : V) (hz : z ∈ S) : 11 ≤ (Y.filter (G.Adj z)).card := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_min_degree G hv ha y hy ⟨z,mem⟩
    have eqn := degree_induce_eq_filter G Y ⟨z,mem⟩
    simp only [← SimpleGraph.ncard_neighborSet] at low eqn
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext w <;> simp
  have sum := Finset.sum_le_sum point
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul] at sum
  have cap := (cover_407_regular_charge_le_27 G hv ha hd energy p hp).2
  have balance := cover_repivot_charge_identity G hv ha hd p y hp hy
  dsimp only [S,C,Y] at sum
  dsimp only at balance ⊢
  omega

/-- Every inserted vertex attains its individual EDGE12 lower bound in the
407-edge equality case. The proof counts all inserted rows before isolating one. -/
theorem cover_407_inserted_row_weights (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let S := Gᶜ.neighborFinset y \ C
    S.card = 3 ∨ S.card = 9 →
      ∀ z ∈ S, (C.filter (G.Adj z)).card + S.card = 12 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let S := Gᶜ.neighborFinset y \ C
  change S.card = 3 ∨ S.card = 9 → ∀ z ∈ S, (C.filter (G.Adj z)).card + S.card = 12
  intro cs z hz
  have sets : S = A.filter (Gᶜ.Adj y) := (cover_repivot_sets G p y py).1
  have sub : S ⊆ A := by rw [sets]; exact Finset.filter_subset _ _
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have row := cover_shell_row_identity G p y py hp (hd y)
  rw [hy,Nat.sub_self,Nat.add_zero] at row
  have d : (C.filter (G.Adj y)).card = S.card := row.trans (congrArg Finset.card sets.symm)
  let t := fun w : V => (C.filter (G.Adj w)).card
  have point (w : V) (hw : w ∈ S) : 12 - S.card ≤ t w := by
    have m := (Finset.mem_filter.mp (sets ▸ hw)).2
    obtain ⟨ne,miss⟩ := (SimpleGraph.compl_adj G y w).mp m
    have union := cover_h13_missing_edge_row_union G hv ha C cc y w ne miss
      (out _ ((SimpleGraph.mem_neighborFinset G p y).mpr py)) (out _ (sub hw))
    have pairs := Finset.card_union_le (C.filter (G.Adj y)) (C.filter (G.Adj w))
    dsimp only [t]
    omega
  have zero := cover_407_inserted_missing_zero G hv ha hd p y py hp hy energy cs
  change coreInducedEdgeCount Gᶜ S = 0 at zero
  have total := cover_shell_subset_charge G p hp hd S sub
  have cap := (cover_407_regular_charge_le_27 G hv ha hd energy p hp).2
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at cap
  have lim : adjCount G S C ≤ 27 := by
    dsimp only at total
    change coreInducedEdgeCount Gᶜ A + _ + coreInducedEdgeCount Gᶜ S =
      adjCount G S C + coreInducedEdgeCount Gᶜ _ + _ at total
    omega
  rw [adjCount_eq_sum_filter] at lim
  change (∑ w ∈ S, t w) ≤ 27 at lim
  have rest := Finset.sum_le_sum (s := S.erase z) (fun w hw => point w (Finset.mem_of_mem_erase hw))
  simp only [Finset.sum_const,smul_eq_mul,Finset.card_erase_of_mem hz] at rest
  have allRows := Finset.sum_erase_add S t hz
  have single := point z hz
  change t z + S.card = 12
  rcases cs with h|h <;> rw [h] at rest single ⊢ <;> omega


/-- A deficient vertex retained by a regular repivot cannot lose any old
neighbor if it sees no inserted vertex. -/
theorem cover_repivot_deficient_retains_neighbors (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (p y : V) (hy : G.degree y = 13) (w : V) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    w ∈ Y → (C.filter (G.Adj w)).card = 11 →
      (∀ z ∈ Y \ C, ¬G.Adj w z) → ∀ z ∈ C \ Y, ¬G.Adj w z := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  dsimp only
  intro member deg anti z removed adj
  have low := cover_h13_core_min_degree G hv ha y hy ⟨w,member⟩
  have eqn := degree_induce_eq_filter G Y ⟨w,member⟩
  simp only [← SimpleGraph.ncard_neighborSet] at low eqn
  rw [eqn] at low
  have bound : 11 ≤ (Y.filter (G.Adj w)).card := by
    convert low using 1 <;> congr 1 <;> ext v <;> simp
  have sub : Y.filter (G.Adj w) ⊆ C.filter (G.Adj w) := by
    intro v hm
    obtain ⟨vY,e⟩ := Finset.mem_filter.mp hm
    refine Finset.mem_filter.mpr ⟨?_,e⟩
    by_contra h
    exact anti v (Finset.mem_sdiff.mpr ⟨vY,h⟩) e
  have same := Finset.eq_of_subset_of_card_le sub (by change (C.filter (G.Adj w)).card ≤ _; change (C.filter (G.Adj w)).card = 11 at deg; omega)
  have mz : z ∈ C.filter (G.Adj w) := Finset.mem_filter.mpr ⟨(Finset.mem_sdiff.mp removed).1,adj⟩
  rw [← same] at mz
  exact (Finset.mem_sdiff.mp removed).2 (Finset.mem_filter.mp mz).1


/-- Four vertices of a target eleven-clique cannot all complete the same
disjoint target triangle: their fourteen-vertex union already has 70 edges. -/
theorem cover_K11_triangle_completers_le_three (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (K T : Finset V) (ck : K.card = 11) (ct : T.card = 3) (dj : Disjoint K T)
    (hk : G.IsClique (K : Set V)) (ht : G.IsClique (T : Set V)) :
    (K.filter (fun x => ∀ v ∈ T, G.Adj x v)).card ≤ 3 := by
  classical
  let F := K.filter (fun x => ∀ v ∈ T, G.Adj x v)
  have cliqueCount (U : Finset V) (cl : G.IsClique (U : Set V)) :
      coreInducedEdgeCount G U = U.card.choose 2 := by
    unfold coreInducedEdgeCount
    have top := SimpleGraph.induce_eq_top.mpr cl
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard]
    rw [top]
    have h := SimpleGraph.card_edgeFinset_top_eq_card_choose_two (V := (U : Set V))
    simpa only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,Set.ncard_coe_finset] using h
  have ek := cliqueCount K hk
  have et := cliqueCount T ht
  rw [ck] at ek
  rw [ct] at et
  have cap := ha.2.2 (K ∪ T)
  rw [Finset.card_union_of_disjoint dj,ck,ct] at cap
  have val : D (11+3) = 69 := by decide
  rw [val] at cap
  have total := core_edge_count_union G K T dj
  have each (x : V) (hx : x ∈ F) : (T.filter (G.Adj x)).card = 3 := by
    rw [Finset.filter_eq_self.mpr (Finset.mem_filter.mp hx).2,ct]
  have count := Finset.sum_congr (s₁ := F) rfl each
  have lower := Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset (fun x => ∀ v ∈ T, G.Adj x v) K)
    (f := fun x => (T.filter (G.Adj x)).card) (fun _ _ _ => Nat.zero_le _)
  rw [adjCount_eq_sum_filter] at total
  simp only [Finset.sum_const,smul_eq_mul] at count
  change F.card ≤ 3
  change (∑ x ∈ F, (T.filter (G.Adj x)).card) ≤ _ at lower
  norm_num [Nat.choose_two_right] at ek et
  omega


theorem cover_407_removed_degree_eleven (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let R := C \ Y
    (Y \ C).card = 3 ∨ (Y \ C).card = 9 →
      ∀ w ∈ R, (C.filter (G.Adj w)).card = 11 := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let R := C \ Y
  let t := fun z : V => (C.filter (G.Adj z)).card
  dsimp only
  intro cases' w hw
  obtain ⟨_,_,_,sum,_,_,_⟩ := cover_407_repivot_equality G hv ha hd p y py hp hy energy cases'
  have same := cover_repivot_equal_exchange G p y (hp.trans hy.symm)
  rw [same,adjCount_eq_sum_filter] at sum
  change (∑ z ∈ R, t z) = 11 * R.card at sum
  have point (z : V) (hz : z ∈ R) : 11 ≤ t z := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_min_degree G hv ha p hp ⟨z,mem⟩
    have eqn := degree_induce_eq_filter G C ⟨z,mem⟩
    simp only [← SimpleGraph.ncard_neighborSet] at low eqn
    rw [eqn] at low
    dsimp only [t]
    convert low using 1 <;> congr 1 <;> ext v <;> simp
  change w ∈ R at hw
  have rest := Finset.sum_le_sum (s := R.erase w) (fun z hz => point z (Finset.mem_of_mem_erase hz))
  simp only [Finset.sum_const,smul_eq_mul,Finset.card_erase_of_mem hw] at rest
  have allRows := Finset.sum_erase_add R t hw
  have own := point w hw
  have pos := Finset.card_pos.mpr (show R.Nonempty from ⟨w,hw⟩)
  change t w = 11
  omega


theorem cover_407_same_insertions_same_removed_rows (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p y z : V) (py : G.Adj p y) (pz : G.Adj p z)
    (hp : G.degree p = 13) (hy : G.degree y = 13) (hz : G.degree z = 13) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let Z := Gᶜ.neighborFinset z
    Y \ C = Z \ C → ((Y \ C).card = 3 ∨ (Y \ C).card = 9) → C \ Z = C \ Y := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let Z := Gᶜ.neighborFinset z
  change Y \ C = Z \ C → _ → C \ Z = C \ Y
  intro same cases'
  change (Y \ C).card = 3 ∨ (Y \ C).card = 9 at cases'
  have cz : (Z \ C).card = 3 ∨ (Z \ C).card = 9 := same ▸ cases'
  have sy : (Y \ C).card = (C \ Y).card := cover_repivot_equal_exchange G p y (hp.trans hy.symm)
  have sz : (Z \ C).card = (C \ Z).card := cover_repivot_equal_exchange G p z (hp.trans hz.symm)
  have equal : (C \ Z).card = (C \ Y).card := sz.symm.trans ((congrArg Finset.card same.symm).trans sy)
  have pos : 0 < (C \ Y).card := by omega
  obtain ⟨v,vr⟩ := Finset.card_pos.mp pos
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have adm := core_admissible_nonNeighbors G 4 ha p C (by
    intro w hw
    have h := (SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hw)
    exact ⟨h.1.symm,h.2⟩)
  have clique := cover_core_degree_eleven_clique _ (by change Fintype.card C = 47; rwa [Fintype.card_coe]) adm
  obtain ⟨_,_,_,_,_,cross,_⟩ := cover_407_repivot_equality G hv ha hd p z pz hp hz energy cz
  change adjCount G (Z \ C) (C \ Z) = 0 at cross
  rw [adjCount_eq_sum_filter] at cross
  apply Finset.eq_of_subset_of_card_le _ equal.ge
  intro w hw
  by_contra no
  obtain ⟨wc,_⟩ := Finset.mem_sdiff.mp hw
  have wy : w ∈ Y := by by_contra h; exact no (Finset.mem_sdiff.mpr ⟨wc,h⟩)
  have vw : w ≠ v := fun h => no (h ▸ vr)
  have vc := (Finset.mem_sdiff.mp vr).1
  have dw := cover_407_removed_degree_eleven G hv ha hd energy p z pz hp hz cz w hw
  have dv := cover_407_removed_degree_eleven G hv ha hd energy p y py hp hy cases' v vr
  have deg (b : V) (bc : b ∈ C) (eq : (C.filter (G.Adj b)).card = 11) :
      (G.induce (C : Set V)).degree ⟨b,bc⟩ = 11 := by
    have d := degree_induce_eq_filter G C ⟨b,bc⟩
    simp only [← SimpleGraph.ncard_neighborSet] at d ⊢
    rw [d]
    convert eq using 1 <;> congr 1 <;> ext u <;> simp
  have edge : G.Adj w v := @clique ⟨w,wc⟩ (deg w wc dw) ⟨v,vc⟩ (deg v vc dv) (fun h => vw (congrArg Subtype.val h))
  apply cover_repivot_deficient_retains_neighbors G hv ha p y hy w wy dw _ v vr edge
  intro u hu adj
  have uS : u ∈ Z \ C := same ▸ hu
  have sum := Finset.single_le_sum (f := fun b => ((C \ Z).filter (G.Adj b)).card)
    (fun b _ => Nat.zero_le _) uS
  have pos' := Finset.card_pos.mpr (show ((C \ Z).filter (G.Adj u)).Nonempty from
    ⟨w,Finset.mem_filter.mpr ⟨hw,adj.symm⟩⟩)
  omega


theorem cover_zero_missing_clique (G : SimpleGraph V) (B : Finset V)
    (missing : coreInducedEdgeCount Gᶜ B = 0) : G.IsClique (B : Set V) := by
  classical
  intro u hu v hv ne
  by_contra m
  have adj := (SimpleGraph.compl_adj G u v).mpr ⟨ne,m⟩
  have eqn := adjCount_self Gᶜ B
  simp only [adjCount,missing,Nat.mul_zero,Finset.sum_eq_zero_iff] at eqn
  have zero := eqn u hu v hv
  simp [adj] at zero


/-- At energy 407 a regular repivot exchanging three vertices forces too
many vertices of a single eleven-clique to complete the same triangle. -/
theorem cover_407_no_exchange_three (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13) :
    (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card ≠ 3 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let S := Y \ C
  let R := C \ Y
  let B := A \ S
  let K := insert p B
  intro cs
  change S.card = 3 at cs
  have sets : S = A.filter (Gᶜ.Adj y) := (cover_repivot_sets G p y py).1
  have sub : S ⊆ A := by rw [sets]; exact Finset.filter_subset _ _
  have dj : Disjoint S B := Finset.disjoint_sdiff
  have dec : S ∪ B = A := Finset.union_sdiff_of_subset sub
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have cb : B.card = 10 := by have h := Finset.card_union_of_disjoint dj; rw [dec] at h; omega
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have cr : R.card = 3 := (cover_repivot_equal_exchange G p y (hp.trans hy.symm)).symm.trans cs
  obtain ⟨_,eb,gb,_,er,_,_⟩ := cover_407_repivot_equality G hv ha hd p y py hp hy energy (Or.inl cs)
  change coreInducedEdgeCount Gᶜ B = 0 at eb
  change (∑ w ∈ B, (G.degree w - 13)) = 0 at gb
  have es := cover_407_inserted_missing_zero G hv ha hd p y py hp hy energy (Or.inl cs)
  change coreInducedEdgeCount Gᶜ S = 0 at es
  have cliqueB := cover_zero_missing_clique G B eb
  have pb : p ∉ B := fun h => ((SimpleGraph.mem_neighborFinset G p p).mp (Finset.mem_sdiff.mp h).1).ne rfl
  have ck : K.card = 11 := by rw [Finset.card_insert_of_notMem pb,cb]
  have hk : G.IsClique (K : Set V) := by
    change G.IsClique (↑(insert p B) : Set V)
    rw [Finset.coe_insert]
    exact cliqueB.insert (fun w hw _ => (SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp hw).1)
  have out (w : V) (hw : w ∈ A) : w ∉ C := fun h =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp h)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have kr : Disjoint K R := Finset.disjoint_left.mpr (by
    intro w wk wr
    have wc := (Finset.mem_sdiff.mp wr).1
    rcases Finset.mem_insert.mp wk with rfl|wb
    · exact ((SimpleGraph.mem_neighborFinset Gᶜ w w).mp wc).ne rfl
    · exact out w (Finset.mem_sdiff.mp wb).1 wc)
  have lim := cover_K11_triangle_completers_le_three G ha K R ck cr kr hk (cover_zero_missing_clique G R er)
  let F := K.filter (fun w => ∀ v ∈ R, G.Adj w v)
  change F.card ≤ 3 at lim
  let N := fun w : V => S.filter (Gᶜ.Adj w)
  have active (w : V) (wb : w ∈ B) (pos : 0 < (N w).card) : w ∈ F := by
    have wa := (Finset.mem_sdiff.mp wb).1
    have py' := (SimpleGraph.mem_neighborFinset G p w).mp wa
    have one := Finset.single_le_sum (f := fun v => G.degree v - 13) (fun v _ => Nat.zero_le _) wb
    have reg : G.degree w = 13 := by have := hd w; omega
    have onlyS : A.filter (Gᶜ.Adj w) = N w := by
      ext u
      constructor
      · intro hm
        obtain ⟨ua,wu⟩ := Finset.mem_filter.mp hm
        refine Finset.mem_filter.mpr ⟨?_,wu⟩
        by_contra ns
        exact ((SimpleGraph.compl_adj G w u).mp wu).2 (cliqueB wb (Finset.mem_sdiff.mpr ⟨ua,ns⟩) wu.ne)
      · intro hm
        obtain ⟨us,wu⟩ := Finset.mem_filter.mp hm
        exact Finset.mem_filter.mpr ⟨sub us,wu⟩
    obtain ⟨u,um⟩ := Finset.card_pos.mp pos
    obtain ⟨us,wu⟩ := Finset.mem_filter.mp um
    have weight := cover_407_inserted_row_weights G hv ha hd energy p y py hp hy (Or.inl cs) u us
    change (C.filter (G.Adj u)).card + S.card = 12 at weight
    have row := cover_shell_row_identity G p w py' hp (hd w)
    rw [reg,Nat.sub_self,Nat.add_zero,onlyS] at row
    have low := cover_h13_missing_edge_row_union G hv ha C cc w u wu.ne
      ((SimpleGraph.compl_adj G w u).mp wu).2 (out w wa) (out u (sub us))
    have bound := Finset.card_union_le (C.filter (G.Adj w)) (C.filter (G.Adj u))
    change (C.filter (G.Adj w)).card = (N w).card at row
    have full : N w = S := Finset.eq_of_subset_of_card_le (Finset.filter_subset _ _) (by omega)
    have same : S = Gᶜ.neighborFinset w \ C := by
      rw [(cover_repivot_sets G p w py').1,onlyS,full]
    have coinc := cover_407_same_insertions_same_removed_rows G hv ha hd energy p y w py py' hp hy reg same (Or.inl cs)
    refine Finset.mem_filter.mpr ⟨Finset.mem_insert_of_mem wb,?_⟩
    intro v vr
    have m : v ∈ Gᶜ.neighborFinset p \ Gᶜ.neighborFinset w := by rw [coinc]; exact vr
    rw [(cover_repivot_sets G p w py').2] at m
    exact (Finset.mem_filter.mp m).2
  let P := B.filter (fun w => 0 < (N w).card)
  have pf : P ⊆ F := fun _ h => active _ (Finset.mem_filter.mp h).1 (Finset.mem_filter.mp h).2
  have size := Finset.card_le_card pf
  have reduced : (∑ w ∈ P, (N w).card) = ∑ w ∈ B, (N w).card := by
    apply Finset.sum_subset (Finset.filter_subset _ _)
    intro w wb np
    by_contra! nz
    exact np (Finset.mem_filter.mpr ⟨wb,by omega⟩)
  have ub := Finset.sum_le_sum (s := P) (f := fun w => (N w).card) (g := fun _ => S.card)
    (fun w _ => Finset.card_le_card (Finset.filter_subset _ _))
  simp only [Finset.sum_const,smul_eq_mul,cs] at ub
  have part := core_edge_count_union Gᶜ S B dj
  rw [dec,es,eb,adjCount_symm,adjCount_eq_sum_filter] at part
  have counted : coreInducedEdgeCount Gᶜ A = 0 + (∑ w ∈ B, (N w).card) + 0 := by
    rw [part]
    congr 1
    apply congrArg (fun n : ℕ => 0 + n)
    apply Finset.sum_congr rfl
    intro w _
    apply congrArg Finset.card
    ext u
    simp [N]
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  omega


theorem cover_407_no_exchange_nine (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13) :
    (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card ≠ 9 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let S := Gᶜ.neighborFinset y \ C
  intro cs
  change S.card = 9 at cs
  have sub : S ⊆ A := by
    change Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p ⊆ _
    rw [(cover_repivot_sets G p y py).1]
    exact Finset.filter_subset _ _
  have cap := (cover_407_regular_charge_le_27 G hv ha hd energy p hp).2
  have missing : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [missing] at cap
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  obtain ⟨z,zs,zreg⟩ : ∃ z ∈ S, G.degree z = 13 := by
    by_contra! neg
    have each (z : V) (hz : z ∈ S) : 1 ≤ G.degree z - 13 := by
      have := hd z
      have := neg z hz
      omega
    have low := Finset.sum_le_sum each
    simp only [Finset.sum_const,smul_eq_mul,mul_one,cs] at low
    have incl := Finset.sum_le_sum_of_subset_of_nonneg sub (f := fun z => G.degree z - 13)
      (fun _ _ _ => Nat.zero_le _)
    change coreInducedEdgeCount Gᶜ A + (∑ z ∈ A, (G.degree z - 13)) ≤ 27 at cap
    omega
  have pz := (SimpleGraph.mem_neighborFinset G p z).mp (sub zs)
  have w := cover_407_inserted_row_weights G hv ha hd energy p y py hp hy (Or.inr cs) z zs
  change (C.filter (G.Adj z)).card + S.card = 12 at w
  have row := cover_shell_row_identity G p z pz hp (hd z)
  rw [zreg,Nat.sub_self,Nat.add_zero,← (cover_repivot_sets G p z pz).1] at row
  apply cover_407_no_exchange_three G hv ha hd energy p z pz hp zreg
  change (C.filter (G.Adj z)).card = _ at row
  omega


theorem cover_407_regular_exchange_extremes (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13) :
    let d := (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card
    d ≤ 2 ∨ 10 ≤ d := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let R := C \ Y
  let S := Y \ C
  have point (z : V) (hz : z ∈ R) : 11 ≤ (C.filter (G.Adj z)).card := by
    have mem := (Finset.mem_sdiff.mp hz).1
    have low := cover_h13_core_min_degree G hv ha p hp ⟨z,mem⟩
    have eqn := degree_induce_eq_filter G C ⟨z,mem⟩
    simp only [← SimpleGraph.ncard_neighborSet] at eqn low
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext w <;> simp
  have sum := Finset.sum_le_sum point
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul] at sum
  have same : S.card = R.card := cover_repivot_equal_exchange G p y (hp.trans hy.symm)
  rw [← same] at sum
  have charge := cover_repivot_exact_row_charge G hv ha hd p y py hp hy
  have cap := (cover_407_regular_charge_le_27 G hv ha hd energy y hy).2
  dsimp only at charge
  dsimp only [S,R,C,Y] at sum
  have n3 := cover_407_no_exchange_three G hv ha hd energy p y py hp hy
  have n9 := cover_407_no_exchange_nine G hv ha hd energy p y py hp hy
  have scalar (d : ℕ) (lo : 4 ≤ d) (hi : d ≤ 8) : 27 + 2 * d.choose 2 < d * 11 := by
    interval_cases d <;> decide
  dsimp only
  by_contra! h
  have := scalar (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card (by omega) (by omega)
  omega


/-- The surviving 407-edge shell has a row of weight at least eleven,
or two distinct rows of weight ten. All row weights count actual neighbors. -/
theorem cover_407_heavy_row_alternative (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p : V) (hp : G.degree p = 13) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let t := fun z => (C.filter (G.Adj z)).card
    (∃ z ∈ A, 11 ≤ t z) ∨ (∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ t x = 10 ∧ t y = 10) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun z => (C.filter (G.Adj z)).card
  let g := fun z => G.degree z - 13
  let P := A.filter (fun z => 0 < g z)
  let B := A \ P
  let N := fun z => A.filter (Gᶜ.Adj z)
  change (∃ z ∈ A, 11 ≤ t z) ∨ (∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ t x = 10 ∧ t y = 10)
  by_contra no
  have maxw (z : V) (za : z ∈ A) : t z ≤ 10 := by
    by_contra! h
    exact no (Or.inl ⟨z,za,h⟩)
  have unique (x y : V) (xa : x ∈ A) (ya : y ∈ A) (tx : t x = 10) (ty : t y = 10) : x = y := by
    by_contra ne
    exact no (Or.inr ⟨x,xa,y,ya,ne,tx,ty⟩)
  have ps : P ⊆ A := Finset.filter_subset _ _
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  have cap := (cover_407_regular_charge_le_27 G hv ha hd energy p hp).2
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at cap
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, g w) ≤ 27 at cap
  have count := Finset.sum_le_sum (s := P) (f := fun _ => 1) (g := g)
    (fun w hw => (Finset.mem_filter.mp hw).2)
  simp only [Finset.sum_const,smul_eq_mul,mul_one] at count
  have incl := Finset.sum_le_sum_of_subset_of_nonneg ps (f := g) (fun _ _ _ => Nat.zero_le _)
  have cp : P.card ≤ 5 := by omega
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have edge (u v : V) (ua : u ∈ A) (va : v ∈ A) (m : Gᶜ.Adj u v) : 12 ≤ t u + t v :=
    (cover_h13_missing_edge_row_union G hv ha C cc u v m.ne ((SimpleGraph.compl_adj G u v).mp m).2
      (out _ ua) (out _ va)).trans (Finset.card_union_le _ _)
  have regular (w : V) (wb : w ∈ B) : t w = (N w).card ∧ (t w ≤ 2 ∨ t w = 10) := by
    obtain ⟨wa,np⟩ := Finset.mem_sdiff.mp wb
    have h : ¬ 0 < g w := fun h => np (Finset.mem_filter.mpr ⟨wa,h⟩)
    dsimp only [g] at h
    have reg : G.degree w = 13 := by have := hd w; omega
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp wa
    have row := cover_shell_row_identity G p w pw hp (hd w)
    rw [reg,Nat.sub_self,Nat.add_zero] at row
    have re : t w = (N w).card := row
    have ex := cover_407_regular_exchange_extremes G hv ha hd energy p w pw hp reg
    dsimp only at ex
    rw [(cover_repivot_sets G p w pw).1] at ex
    change (N w).card ≤ 2 ∨ 10 ≤ (N w).card at ex
    exact ⟨re,by have := maxw w wa; omega⟩
  have nonisolated (w : V) (wb : w ∈ B) (v : V) (va : v ∈ A) (m : Gᶜ.Adj w v) : t w = 10 := by
    obtain ⟨row,small|big⟩ := regular w wb
    · have wa := (Finset.mem_sdiff.mp wb).1
      have bound : (N w).card ≤ 1 := Finset.card_le_one.mpr (by
        intro x hx y hy
        obtain ⟨xa,ex⟩ := Finset.mem_filter.mp hx
        obtain ⟨ya,ey⟩ := Finset.mem_filter.mp hy
        have := edge w x wa xa ex
        have := edge w y wa ya ey
        exact unique x y xa ya (by have := maxw x xa; omega) (by have := maxw y ya; omega))
      have := edge w v wa va m
      have := maxw v va
      omega
    · exact big
  have isolated (w : V) (wb : w ∈ B) (v : V) (va : v ∈ A) : ¬Gᶜ.Adj w v := by
    intro m
    have wa := (Finset.mem_sdiff.mp wb).1
    have heavy := nonisolated w wb v va m
    have sub : N w ⊆ P := by
      intro z hz
      obtain ⟨za,adj⟩ := Finset.mem_filter.mp hz
      by_contra np
      have zh := nonisolated z (Finset.mem_sdiff.mpr ⟨za,np⟩) w wa adj.symm
      exact adj.ne (unique w z wa za heavy zh)
    have := Finset.card_le_card sub
    have := (regular w wb).1
    omega
  have dj : Disjoint P B := Finset.disjoint_sdiff
  have dec : P ∪ B = A := Finset.union_sdiff_of_subset ps
  have cross : adjCount Gᶜ B P = 0 := by
    apply Finset.sum_eq_zero
    intro w wb
    apply Finset.sum_eq_zero
    intro z zp
    simp [isolated w wb z (ps zp)]
  have internal := adjCount_independent_zero Gᶜ B (fun {w} wb {z} zb _ =>
    isolated w wb z (Finset.mem_sdiff.mp zb).1)
  rw [adjCount_self] at internal
  have part := core_edge_count_union Gᶜ P B dj
  rw [dec,adjCount_symm Gᶜ P B,cross] at part
  have limit := core_induced_edges_le_choose Gᶜ P
  have bound : P.card.choose 2 ≤ 10 := Nat.choose_le_choose 2 cp
  omega

theorem cover_407_two_row_budget (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p : V) (hp : G.degree p = 13) (x y : V) (ne : x ≠ y)
    (hx : x ∈ G.neighborFinset p) (hy : y ∈ G.neighborFinset p) :
    let C := Gᶜ.neighborFinset p
    (C.filter (G.Adj x)).card + (C.filter (G.Adj y)).card ≤ 20 := by
  classical
  dsimp only
  have hq := (cover_407_regular_charge_le_27 G hv ha hd energy p hp).2
  have me : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card =
      coreInducedEdgeCount Gᶜ (G.neighborFinset p) := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at hq
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := (A.erase x).erase y
  have ymem : y ∈ A.erase x := Finset.mem_erase.mpr ⟨Ne.symm ne,hy⟩
  have cb : B.card = 11 := by
    change ((A.erase x).erase y).card = 11
    rw [Finset.card_erase_of_mem ymem,Finset.card_erase_of_mem hx]
    change (G.neighborFinset p).card - 1 - 1 = 11
    rw [SimpleGraph.card_neighborFinset_eq_degree,hp]
  have ba : B ⊆ A := (Finset.erase_subset _ _).trans (Finset.erase_subset _ _)
  obtain ⟨a,ham,b,hbm,ab,miss⟩ : ∃ a ∈ B, ∃ b ∈ B, a ≠ b ∧ ¬G.Adj a b := by
    by_contra no
    have cl : G.IsClique (B : Set V) := by
      intro a ham b hbm ab
      by_contra miss
      exact no ⟨a,ham,b,hbm,ab,miss⟩
    have bound := cover_shell_target_clique_cap G ha p B ba cl
    omega
  let I := ({x,y} : Finset V) ∪ {a,b}
  have inner (w : V) (hw : w ∈ B) : w ≠ x ∧ w ≠ y := by
    obtain ⟨hwy,hw⟩ := Finset.mem_erase.mp hw
    exact ⟨(Finset.mem_erase.mp hw).1,hwy⟩
  obtain ⟨ax,ay⟩ := inner a ham
  obtain ⟨bx,by'⟩ := inner b hbm
  have dj : Disjoint ({x,y} : Finset V) {a,b} := by
    simp [Finset.disjoint_left,ax,ay,bx,by',Ne.symm ax,Ne.symm ay,Ne.symm bx,Ne.symm by']
  have size : I.card = 4 := by
    rw [Finset.card_union_of_disjoint dj,Finset.card_pair ne,Finset.card_pair ab]
  have sub : I ⊆ A := by
    intro w hw
    rcases Finset.mem_union.mp hw with h|h
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl <;> assumption
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl
      · exact ba ham
      · exact ba hbm
  have outside (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have edge := cover_h13_missing_edge_row_union G hv ha C cc a b ab miss (outside _ (ba ham)) (outside _ (ba hbm))
  have pair := Finset.card_union_le (C.filter (G.Adj a)) (C.filter (G.Adj b))
  change 12 ≤ ((C.filter (G.Adj a)) ∪ (C.filter (G.Adj b))).card at edge
  have cap := cover_low_charge_shell_turan G hv ha hd p hp (by omega) I sub
  rw [size] at cap
  norm_num at cap
  have led := cover_shell_subset_charge G p hp hd I sub
  dsimp only at led
  rw [adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ne,Finset.sum_pair ab] at led
  dsimp only [C] at edge pair
  omega
/-- No E407 shell row has more than ten exterior neighbors. Deleting a
putative heavy vertex leaves missing edges only among the decorated vertices. -/
theorem cover_407_row_le_ten (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p : V) (hp : G.degree p = 13) (x : V) (hx : x ∈ G.neighborFinset p) :
    ((Gᶜ.neighborFinset p).filter (G.Adj x)).card ≤ 10 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let T := A.erase x
  let g := fun u => G.degree u - 13
  let P := T.filter (fun u => 0 < g u)
  let B := T \ P
  let t := fun u : V => (C.filter (G.Adj u)).card
  change t x ≤ 10
  by_contra! high
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have ct : T.card = 12 := by rw [Finset.card_erase_of_mem hx,ca]
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have ta : T ⊆ A := Finset.erase_subset _ _
  have ps : P ⊆ T := Finset.filter_subset _ _
  have hq := (cover_407_regular_charge_le_27 G hv ha hd energy p hp).2
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at hq
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, g w) ≤ 27 at hq
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  have count := Finset.sum_le_sum (s := P) (f := fun _ => 1) (g := g)
    (fun w hw => (Finset.mem_filter.mp hw).2)
  simp only [Finset.sum_const,smul_eq_mul,mul_one] at count
  have incl := Finset.sum_le_sum_of_subset_of_nonneg (ps.trans ta) (f := g) (fun _ _ _ => Nat.zero_le _)
  have cp : P.card ≤ 5 := by omega
  have upper (z : V) (zt : z ∈ T) : t z ≤ 9 := by
    have b := cover_407_two_row_budget G hv ha hd energy p hp x z
      (Ne.symm (Finset.mem_erase.mp zt).1) hx (ta zt)
    change t x + t z ≤ 20 at b
    omega
  have outside (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have isolated (w : V) (wb : w ∈ B) (z : V) (zt : z ∈ T) : ¬Gᶜ.Adj w z := by
    intro adj
    obtain ⟨wt,np⟩ := Finset.mem_sdiff.mp wb
    have h : ¬ 0 < g w := fun pos => np (Finset.mem_filter.mpr ⟨wt,pos⟩)
    dsimp only [g] at h
    have reg : G.degree w = 13 := by have := hd w; omega
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp (ta wt)
    have row := cover_shell_row_identity G p w pw hp (hd w)
    rw [reg,Nat.sub_self,Nat.add_zero,← (cover_repivot_sets G p w pw).1] at row
    change t w = _ at row
    have ex := cover_407_regular_exchange_extremes G hv ha hd energy p w pw hp reg
    dsimp only at ex
    have bound : 12 ≤ t w + t z :=
      (cover_h13_missing_edge_row_union G hv ha C cc w z adj.ne ((SimpleGraph.compl_adj G w z).mp adj).2
        (outside w (ta wt)) (outside z (ta zt))).trans (Finset.card_union_le _ _)
    have := upper w wt
    have := upper z zt
    omega
  have dj : Disjoint P B := Finset.disjoint_sdiff
  have eqT : P ∪ B = T := Finset.union_sdiff_of_subset ps
  have cross : adjCount Gᶜ B P = 0 := by
    apply Finset.sum_eq_zero
    intro w wb
    apply Finset.sum_eq_zero
    intro z zp
    simp [isolated w wb z (ps zp)]
  have internal := adjCount_independent_zero Gᶜ B (fun {w} wb {z} zb _ =>
    isolated w wb z (Finset.mem_sdiff.mp zb).1)
  rw [adjCount_self] at internal
  have part := core_edge_count_union Gᶜ P B dj
  rw [eqT,adjCount_symm Gᶜ P B,cross] at part
  have lim := cover_low_charge_shell_turan G hv ha hd p hp (by exact le_trans hq (by decide)) P (ps.trans ta)
  have cap : P.card ^ 2 ≤ 25 := by simpa only [pow_two] using Nat.mul_le_mul cp cp
  have del : Disjoint ({x} : Finset V) T := Finset.disjoint_singleton_left.mpr (Finset.notMem_erase _ _)
  have eqA : {x} ∪ T = A := by rw [Finset.singleton_union]; exact Finset.insert_erase hx
  have one := core_induced_edges_le_choose Gᶜ ({x} : Finset V)
  rw [Finset.card_singleton] at one
  norm_num [Nat.choose_two_right] at one
  have countRow : adjCount Gᶜ {x} T ≤ 12 := by
    rw [adjCount_eq_sum_filter,Finset.sum_singleton]
    rw [← ct]
    apply Finset.card_le_card
    intro u hu
    simp only [Finset.mem_filter] at hu
    exact hu.1
  rw [← eqA] at floor
  rw [core_edge_count_union Gᶜ {x} T del] at floor
  omega

/-- A regular row meeting at most four shell vertices either meets none
or meets two weight-ten vertices adjacent in the target graph. -/
theorem cover_407_small_regular_row (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card ≤ 407)
    (p y : V) (hp : G.degree p = 13) (hy : G.degree y = 13) (py : G.Adj p y) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let S := A.filter (Gᶜ.Adj y)
    S.card ≤ 4 → S.card = 0 ∨ (S.card = 2 ∧ G.IsClique (S : Set V) ∧
      ∀ z ∈ S, (C.filter (G.Adj z)).card = 10) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let S := A.filter (Gᶜ.Adj y)
  let t := fun z => (C.filter (G.Adj z)).card
  change S.card ≤ 4 → S.card = 0 ∨ (S.card = 2 ∧ G.IsClique (S : Set V) ∧ ∀ z ∈ S, t z = 10)
  intro small
  by_cases zero : S.card = 0
  · exact Or.inl zero
  right
  have ex := cover_407_regular_exchange_extremes G hv ha hd energy p y py hp hy
  dsimp only at ex
  rw [(cover_repivot_sets G p y py).1] at ex
  change S.card ≤ 2 ∨ 10 ≤ S.card at ex
  have two : S.card ≤ 2 := by omega
  have row := cover_shell_row_identity G p y py hp (hd y)
  rw [hy,Nat.sub_self,Nat.add_zero] at row
  change t y = S.card at row
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have point (z : V) (zs : z ∈ S) : S.card = 2 ∧ t z = 10 := by
    obtain ⟨za,adj⟩ := Finset.mem_filter.mp zs
    have cap : t z ≤ 10 := cover_407_row_le_ten G hv ha hd energy p hp z za
    have bound : 12 ≤ t y + t z :=
      (cover_h13_missing_edge_row_union G hv ha C cc y z adj.ne ((SimpleGraph.compl_adj G y z).mp adj).2
        (out _ ((SimpleGraph.mem_neighborFinset G p y).mpr py)) (out _ za)).trans (Finset.card_union_le _ _)
    omega
  obtain ⟨w,ws⟩ := Finset.card_pos.mp (Nat.pos_of_ne_zero zero)
  have cs := (point w ws).1
  refine ⟨cs,?_,fun z zs => (point z zs).2⟩
  have sum : adjCount G S C = 20 := by
    rw [adjCount_eq_sum_filter]
    calc
      _ = ∑ _z ∈ S, 10 := Finset.sum_congr rfl (fun z zs => (point z zs).2)
      _ = 20 := by simp [cs]
  have ins := cover_repivot_INS11 G hv ha p y py hp hy
  change 11*S.card + _ + 2*coreInducedEdgeCount Gᶜ S ≤ adjCount G S C + 2*S.card.choose 2 at ins
  rw [cs,sum] at ins
  norm_num [Nat.choose_two_right] at ins
  apply cover_zero_missing_clique
  omega

theorem cover_407_tight_subset (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card ≤ 407)
    (p : V) (hp : G.degree p = 13) (I : Finset V) (sub : I ⊆ G.neighborFinset p) (k : ℕ)
    (upper : coreInducedEdgeCount Gᶜ I ≤ k)
    (lower : 27 + k ≤ adjCount G I (Gᶜ.neighborFinset p)) :
    let A := G.neighborFinset p
    let B := A \ I
    coreInducedEdgeCount Gᶜ I = k ∧ G.IsClique (B : Set V) ∧
      ∀ w ∈ B, G.degree w = 13 := by
  classical
  let A := G.neighborFinset p
  let B := A \ I
  have cap := (cover_407_regular_charge_le_27 G hv ha hd energy p hp).2
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at cap
  have ledger := cover_shell_subset_charge G p hp hd I sub
  dsimp only at ledger
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w - 13)) ≤ 27 at cap
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w - 13)) + coreInducedEdgeCount Gᶜ I =
    adjCount G I (Gᶜ.neighborFinset p) + coreInducedEdgeCount Gᶜ B + ∑ w ∈ B, (G.degree w - 13) at ledger
  refine ⟨by omega,cover_zero_missing_clique G B (by omega),?_⟩
  intro w wb
  have each := Finset.single_le_sum (f := fun u => G.degree u - 13) (fun _ _ => Nat.zero_le _) (show w ∈ B from wb)
  have := hd w
  omega

theorem cover_407_no_three_heavy (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card ≤ 407)
    (p : V) (hp : G.degree p = 13) (I : Finset V) (sub : I ⊆ G.neighborFinset p)
    (ci : I.card = 3) :
    ¬ ∀ w ∈ I, 10 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj w)).card := by
  classical
  intro heavy
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := A \ I
  have sum := Finset.sum_le_sum heavy
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul,ci] at sum
  have upper := core_induced_edges_le_choose Gᶜ I
  rw [ci] at upper
  norm_num [Nat.choose_two_right] at upper
  obtain ⟨ei,cl,reg⟩ := cover_407_tight_subset G hv ha hd energy p hp I sub 3 (by omega) (by omega)
  have both := core_induced_compl_edge_count G I
  rw [ci,ei] at both
  norm_num [Nat.choose_two_right] at both
  have ind : G.IsIndepSet (I : Set V) := by
    have eqn : coreInducedEdgeCount (Gᶜ)ᶜ I = 0 := by rw [compl_compl]; omega
    have missing := cover_zero_missing_clique Gᶜ I eqn
    exact (SimpleGraph.isClique_compl G).mp missing
  have iso (w : V) (wb : w ∈ B) : (A.filter (Gᶜ.Adj w)).card = 0 := by
    let N := A.filter (Gᶜ.Adj w)
    have ns : N ⊆ I := by
      intro z hz
      obtain ⟨za,adj⟩ := Finset.mem_filter.mp hz
      by_contra n
      exact ((SimpleGraph.compl_adj G w z).mp adj).2 (cl wb (Finset.mem_sdiff.mpr ⟨za,n⟩) adj.ne)
    have size := Finset.card_le_card ns
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp wb).1
    rcases cover_407_small_regular_row G hv ha hd energy p w hp (reg w wb) pw
      (show N.card ≤ 4 by omega) with zero|⟨ct,cli,_⟩
    · exact zero
    · have one : N.card ≤ 1 := Finset.card_le_one.mpr (by
        intro u hu v hv'
        by_contra ne
        exact ind (ns hu) (ns hv') ne (cli hu hv' ne))
      change N.card = 2 at ct
      omega
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have part := core_edge_count_union Gᶜ I B dj
  rw [Finset.union_sdiff_of_subset sub,adjCount_symm] at part
  have eb := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr cl)
  rw [adjCount_self] at eb
  have cross : adjCount Gᶜ B I = 0 := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_eq_zero
    intro w wb
    apply Nat.eq_zero_of_le_zero
    rw [← iso w wb]
    apply Finset.card_le_card
    intro z hz
    simp only [Finset.mem_filter] at hz ⊢
    exact ⟨sub hz.1,hz.2⟩
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  omega

theorem cover_407_four_endpoint_witness (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (p : V) (hp : G.degree p = 13) (x y : V) (ne : x ≠ y)
    (hx : x ∈ G.neighborFinset p) (hy : y ∈ G.neighborFinset p)
    (wx : 10 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj x)).card)
    (wy : 10 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj y)).card) :
    ∃ I : Finset V, I ⊆ G.neighborFinset p ∧ x ∈ I ∧ y ∈ I ∧ I.card = 4 ∧
      32 ≤ adjCount G I (Gᶜ.neighborFinset p) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := (A.erase x).erase y
  have ymem : y ∈ A.erase x := Finset.mem_erase.mpr ⟨Ne.symm ne,hy⟩
  have cb : B.card = 11 := by
    change ((A.erase x).erase y).card = 11
    rw [Finset.card_erase_of_mem ymem,Finset.card_erase_of_mem hx]
    change (G.neighborFinset p).card - 1 - 1 = 11
    rw [SimpleGraph.card_neighborFinset_eq_degree,hp]
  have ba : B ⊆ A := (Finset.erase_subset _ _).trans (Finset.erase_subset _ _)
  obtain ⟨a,ham,b,hbm,ab,miss⟩ : ∃ a ∈ B, ∃ b ∈ B, a ≠ b ∧ ¬G.Adj a b := by
    by_contra no
    have cl : G.IsClique (B : Set V) := by
      intro a ham b hbm ab
      by_contra miss
      exact no ⟨a,ham,b,hbm,ab,miss⟩
    have bound := cover_shell_target_clique_cap G ha p B ba cl
    omega
  let I := ({x,y} : Finset V) ∪ {a,b}
  have inner (w : V) (hw : w ∈ B) : w ≠ x ∧ w ≠ y := by
    obtain ⟨hwy,hw⟩ := Finset.mem_erase.mp hw
    exact ⟨(Finset.mem_erase.mp hw).1,hwy⟩
  obtain ⟨ax,ay⟩ := inner a ham
  obtain ⟨bx,by'⟩ := inner b hbm
  have dj : Disjoint ({x,y} : Finset V) {a,b} := by
    simp [Finset.disjoint_left,ax,ay,bx,by',Ne.symm ax,Ne.symm ay,Ne.symm bx,Ne.symm by']
  have size : I.card = 4 := by
    rw [Finset.card_union_of_disjoint dj,Finset.card_pair ne,Finset.card_pair ab]
  have sub : I ⊆ A := by
    intro w hw
    rcases Finset.mem_union.mp hw with h|h
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl <;> assumption
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl
      · exact ba ham
      · exact ba hbm
  have outside (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have edge := cover_h13_missing_edge_row_union G hv ha C cc a b ab miss (outside _ (ba ham)) (outside _ (ba hbm))
  have pair := Finset.card_union_le (C.filter (G.Adj a)) (C.filter (G.Adj b))
  refine ⟨I,sub,by simp [I],by simp [I],size,?_⟩
  change 32 ≤ adjCount G I C
  rw [adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ne,Finset.sum_pair ab]
  change 10 ≤ (C.filter (G.Adj x)).card at wx
  change 10 ≤ (C.filter (G.Adj y)).card at wy
  omega

/-- All h13 energy layers up to 407 are empty under the hereditary contract. -/
theorem cover_h13_edges_le_407_empty (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card ≤ 407) :
    False := by
  classical
  obtain ⟨p,hp⟩ : ∃ p, G.degree p = 13 := by
    by_contra! h
    have sum := Finset.sum_le_sum (s := (Finset.univ : Finset V)) (f := fun _ => 14)
      (g := fun w => G.degree w) (fun w _ => show 14 ≤ G.degree w by have := h w; have := hd w; omega)
    simp only [Finset.sum_const,Finset.card_univ,smul_eq_mul,hv] at sum
    rw [G.sum_degrees_eq_twice_card_edges] at sum
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at sum energy
    omega
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun w => (C.filter (G.Adj w)).card
  obtain ⟨x,xa,y,ya,ne,tx,ty⟩ : ∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ t x = 10 ∧ t y = 10 := by
    rcases cover_407_heavy_row_alternative G hv ha hd energy p hp with ⟨w,wa,hw⟩|h
    · have := cover_407_row_le_ten G hv ha hd energy p hp w wa
      dsimp only at hw
      omega
    · exact h
  have only (w : V) (wa : w ∈ A) (hw : t w = 10) : w = x ∨ w = y := by
    by_contra! h
    let J : Finset V := {w,x,y}
    have sub : J ⊆ A := by
      intro u hu
      simp only [J,Finset.mem_insert,Finset.mem_singleton] at hu
      rcases hu with rfl|rfl|rfl <;> assumption
    have size : J.card = 3 := by simp [J,h.1,h.2,ne]
    apply cover_407_no_three_heavy G hv ha hd energy p hp J sub size
    intro u hu
    change 10 ≤ t u
    simp only [J,Finset.mem_insert,Finset.mem_singleton] at hu
    rcases hu with rfl|rfl|rfl <;> omega
  obtain ⟨I,sub,xi,yi,ci,rows⟩ := cover_407_four_endpoint_witness G hv ha p hp x y ne xa ya tx.ge ty.ge
  let B := A \ I
  have cap := (cover_407_regular_charge_le_27 G hv ha hd energy p hp).2
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at cap
  have tur := cover_low_charge_shell_turan G hv ha hd p hp (by exact cap.trans (by decide)) I sub
  rw [ci] at tur
  obtain ⟨ei,cl,reg⟩ := cover_407_tight_subset G hv ha hd energy p hp I sub 5 (by omega) rows
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have dec : I ∪ B = A := Finset.union_sdiff_of_subset sub
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have cb : B.card = 9 := by have h := Finset.card_union_of_disjoint dj; rw [dec] at h; omega
  let N := fun w => A.filter (Gᶜ.Adj w)
  have ns (w : V) (wb : w ∈ B) : N w ⊆ I := by
    intro z hz
    obtain ⟨za,m⟩ := Finset.mem_filter.mp hz
    by_contra no
    exact ((SimpleGraph.compl_adj G w z).mp m).2 (cl wb (Finset.mem_sdiff.mpr ⟨za,no⟩) m.ne)
  have profile (w : V) (wb : w ∈ B) : (N w).card = 0 ∨ N w = {x,y} := by
    have sz := Finset.card_le_card (ns w wb)
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp wb).1
    rcases cover_407_small_regular_row G hv ha hd energy p w hp (reg w wb) pw (by change (N w).card ≤ 4; omega)
      with zero|⟨two,_,heavy⟩
    · exact Or.inl zero
    · right
      apply Finset.eq_of_subset_of_card_le
      · intro u hu
        simpa only [Finset.mem_insert,Finset.mem_singleton] using only u (sub (ns w wb hu)) (heavy u hu)
      · rw [Finset.card_pair ne]; exact two.ge
  have eb := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr cl)
  rw [adjCount_self] at eb
  have total : adjCount Gᶜ B I = ∑ w ∈ B, (N w).card := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_congr rfl
    intro w wb
    apply congrArg Finset.card
    ext u
    simp only [Finset.mem_filter,N]
    constructor
    · intro h; exact ⟨sub h.1,h.2⟩
    · intro h; exact ⟨ns w wb (Finset.mem_filter.mpr h),h.2⟩
  have split := core_edge_count_union Gᶜ I B dj
  rw [dec,ei,adjCount_symm,total] at split
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  have active (w : V) (wb : w ∈ B) : N w = {x,y} := by
    rcases profile w wb with zero|eq
    · have upper := Finset.sum_le_sum (s := B.erase w) (f := fun u => (N u).card) (g := fun _ => 2)
        (fun u hu => by
          rcases profile u (Finset.mem_of_mem_erase hu) with h|h
          · omega
          · rw [h,Finset.card_pair ne])
      simp only [Finset.sum_const,smul_eq_mul,Finset.card_erase_of_mem wb,cb] at upper
      have := Finset.sum_erase_add B (fun u => (N u).card) wb
      omega
    · exact eq
  have toB : B.filter (Gᶜ.Adj x) = B := Finset.filter_eq_self.mpr (by
    intro w wb
    have m : x ∈ N w := by rw [active w wb]; simp
    exact (Finset.mem_filter.mp m).2.symm)
  have row := cover_shell_row_identity G p x ((SimpleGraph.mem_neighborFinset G p x).mp xa) hp (hd x)
  change t x = (N x).card + _ at row
  have recI : {x} ∪ I.erase x = I := by rw [Finset.singleton_union]; exact Finset.insert_erase xi
  have er := core_induced_edges_le_choose Gᶜ (I.erase x)
  rw [Finset.card_erase_of_mem xi,ci] at er
  have single := core_induced_edges_le_choose Gᶜ ({x} : Finset V)
  rw [Finset.card_singleton] at single
  have compatible (U : Finset V) : adjCount Gᶜ {x} U = (U.filter (Gᶜ.Adj x)).card := by
    rw [adjCount_eq_sum_filter,Finset.sum_singleton]
    all_goals apply congrArg Finset.card <;> ext u <;> simp
  have cut' := adjCount_union_right Gᶜ {x} I B dj
  rw [dec,compatible,compatible,compatible,toB,cb] at cut'
  have inner : (I.erase x).filter (Gᶜ.Adj x) ⊆ I.filter (Gᶜ.Adj x) := fun u hu =>
    Finset.mem_filter.mpr ⟨Finset.mem_of_mem_erase (Finset.mem_filter.mp hu).1,(Finset.mem_filter.mp hu).2⟩
  have bound := Finset.card_le_card inner
  have ix' := core_edge_count_union Gᶜ {x} (I.erase x)
    (Finset.disjoint_singleton_left.mpr (Finset.notMem_erase _ _))
  rw [recI,ei,compatible] at ix'
  change (A.filter (Gᶜ.Adj x)).card = _ at cut'
  dsimp only [N] at row
  norm_num [Nat.choose_two_right] at single er
  omega

/-- The original exact 407-edge interface. -/
theorem cover_h13_E407_empty (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 407) :
    False := cover_h13_edges_le_407_empty G hv ha hd energy.le

/-- At energy 408, either a regular pivot has a 287-edge core and charge
30, or every regular pivot has charge at most 28 and at least 289 core edges. -/
theorem cover_h13_E408_remaining (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408) :
    let q := fun z : V => (G.induce (G.neighborFinset z : Set V))ᶜ.edgeFinset.card +
      ∑ w ∈ G.neighborFinset z, (G.degree w - 13)
    (∃ z, G.degree z = 13 ∧ q z = 30 ∧ coreInducedEdgeCount G (Gᶜ.neighborFinset z) = 287) ∨
      (∀ z, G.degree z = 13 → q z ≤ 28 ∧ 289 ≤ coreInducedEdgeCount G (Gᶜ.neighborFinset z)) := by
  classical
  dsimp only
  by_contra! no
  obtain ⟨z,reg,bad⟩ := no.2
  obtain ⟨_,floor,ledger⟩ := cover_h13_pivot_floor_ledger G hv ha hd z reg
  let q := (G.induce (G.neighborFinset z : Set V))ᶜ.edgeFinset.card +
    ∑ w ∈ G.neighborFinset z, (G.degree w - 13)
  have vals : q = 29 ∨ q = 30 := by
    dsimp only [q]
    omega
  rcases vals with v|v
  · obtain ⟨y,_,yr,ycore,yq⟩ := cover_408_pivot_promotes_to_30 G hv ha hd energy z reg v
    exact (no.1 y yr yq) ycore
  · exact (no.1 z reg v) (by dsimp only [q] at v; omega)

theorem cover_408_inserted_row_weights (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let S := Gᶜ.neighborFinset y \ C
    S.card = 3 ∨ S.card = 10 →
      ∀ z ∈ S, (C.filter (G.Adj z)).card + S.card = 13 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let S := Gᶜ.neighborFinset y \ C
  change S.card = 3 ∨ S.card = 10 → ∀ z ∈ S, (C.filter (G.Adj z)).card + S.card = 13
  intro cs z hz
  have sets : S = A.filter (Gᶜ.Adj y) := (cover_repivot_sets G p y py).1
  have sub : S ⊆ A := by rw [sets]; exact Finset.filter_subset _ _
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have row := cover_shell_row_identity G p y py hp (hd y)
  rw [hy,Nat.sub_self,Nat.add_zero] at row
  have d : (C.filter (G.Adj y)).card = S.card := row.trans (congrArg Finset.card sets.symm)
  let t := fun w : V => (C.filter (G.Adj w)).card
  have point (w : V) (hw : w ∈ S) : 13 - S.card ≤ t w := by
    have m := (Finset.mem_filter.mp (sets ▸ hw)).2
    obtain ⟨ne,miss⟩ := (SimpleGraph.compl_adj G y w).mp m
    have union := cover_h13_EDGE13 G hv ha p hp he y w ne miss
      (out _ ((SimpleGraph.mem_neighborFinset G p y).mpr py)) (out _ (sub hw))
    change 13 ≤ ((C.filter (G.Adj y)) ∪ (C.filter (G.Adj w))).card at union
    have pairs := Finset.card_union_le (C.filter (G.Adj y)) (C.filter (G.Adj w))
    dsimp only [t]
    omega
  have zero := cover_408_inserted_missing_zero G hv ha hd p y py hp hy energy he cs
  change coreInducedEdgeCount Gᶜ S = 0 at zero
  have total := cover_shell_subset_charge G p hp hd S sub
  have cap := (cover_h13_pivot_charge_upper G hv ha hd p hp).2 energy
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at cap
  have lim : adjCount G S C ≤ 30 := by
    dsimp only at total
    change coreInducedEdgeCount Gᶜ A + _ + coreInducedEdgeCount Gᶜ S =
      adjCount G S C + coreInducedEdgeCount Gᶜ _ + _ at total
    omega
  rw [adjCount_eq_sum_filter] at lim
  change (∑ w ∈ S, t w) ≤ 30 at lim
  have rest := Finset.sum_le_sum (s := S.erase z) (fun w hw => point w (Finset.mem_of_mem_erase hw))
  simp only [Finset.sum_const,smul_eq_mul,Finset.card_erase_of_mem hz] at rest
  have allRows := Finset.sum_erase_add S t hz
  have single := point z hz
  change t z + S.card = 13
  rcases cs with h|h <;> rw [h] at rest single ⊢ <;> omega
/-- In both middle-degree E408 equality branches the actual missing shell
is complete bipartite between the inserted set and the active opposite rows.
The two leftover parts have no missing internal edges. -/
theorem cover_408_middle_family_I (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288) :
    let A := G.neighborFinset p
    let S := Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p
    let B := A \ S
    S.card = 3 ∨ S.card = 10 → ∃ F : Finset V, F ⊆ B ∧
      G.IsClique (S : Set V) ∧ G.IsClique (B : Set V) ∧
      (∀ w ∈ B, G.degree w = 13 ∧ ∀ u ∈ S, Gᶜ.Adj w u ↔ w ∈ F) ∧
      coreInducedEdgeCount Gᶜ A = F.card * S.card ∧
      ((S.card = 3 ∧ 8 ≤ F.card ∧ F.card ≤ 10) ∨ (S.card = 10 ∧ F = B ∧ F.card = 3)) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let S := Gᶜ.neighborFinset y \ C
  let B := A \ S
  let N := fun w : V => S.filter (Gᶜ.Adj w)
  let F := B.filter (fun w => (N w).Nonempty)
  dsimp only
  intro cs
  change S.card = 3 ∨ S.card = 10 at cs
  obtain ⟨_,eb,gb,_,_,_,_⟩ := cover_408_repivot_equality G hv ha hd p y py hp hy energy he cs
  have es := cover_408_inserted_missing_zero G hv ha hd p y py hp hy energy he cs
  change coreInducedEdgeCount Gᶜ S = 0 at es
  change coreInducedEdgeCount Gᶜ B = 0 at eb
  change (∑ z ∈ B, (G.degree z - 13)) = 0 at gb
  have cl := cover_zero_missing_clique G B eb
  have reg (w : V) (wb : w ∈ B) : G.degree w = 13 := by
    have each := Finset.single_le_sum (f := fun z => G.degree z - 13) (fun z _ => Nat.zero_le _) wb
    have := hd w
    omega
  have ss : S ⊆ A := by
    change Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p ⊆ _
    rw [(cover_repivot_sets G p y py).1]
    exact Finset.filter_subset _ _
  have fs : F ⊆ B := Finset.filter_subset _ _
  have dj : Disjoint S B := Finset.disjoint_sdiff
  have split : S ∪ B = A := Finset.union_sdiff_of_subset ss
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have cb := Finset.card_union_of_disjoint dj
  rw [split] at cb
  have profile (w : V) (wf : w ∈ F) : N w = S := by
    obtain ⟨wb,⟨u,un⟩⟩ := Finset.mem_filter.mp wf
    obtain ⟨us,miss⟩ := Finset.mem_filter.mp un
    have wa := (Finset.mem_sdiff.mp wb).1
    have out (v : V) (va : v ∈ A) : v ∉ C := fun h =>
      ((SimpleGraph.compl_adj G p v).mp ((SimpleGraph.mem_neighborFinset Gᶜ p v).mp h)).2
        ((SimpleGraph.mem_neighborFinset G p v).mp va)
    have edge := cover_h13_EDGE13 G hv ha p hp he w u miss.ne
      ((SimpleGraph.compl_adj G w u).mp miss).2 (out w wa) (out u (ss us))
    have pairs := Finset.card_union_le (C.filter (G.Adj w)) (C.filter (G.Adj u))
    change 13 ≤ ((C.filter (G.Adj w)) ∪ (C.filter (G.Adj u))).card at edge
    have wt := cover_408_inserted_row_weights G hv ha hd energy p y py hp hy he cs u us
    change (C.filter (G.Adj u)).card + S.card = 13 at wt
    have same : A.filter (Gᶜ.Adj w) = N w := by
      ext z
      constructor
      · intro h
        obtain ⟨za,e⟩ := Finset.mem_filter.mp h
        refine Finset.mem_filter.mpr ⟨?_,e⟩
        by_contra ns
        exact ((SimpleGraph.compl_adj G w z).mp e).2 (cl wb (Finset.mem_sdiff.mpr ⟨za,ns⟩) e.ne)
      · intro h
        obtain ⟨zs,e⟩ := Finset.mem_filter.mp h
        exact Finset.mem_filter.mpr ⟨ss zs,e⟩
    have row := cover_shell_row_identity G p w ((SimpleGraph.mem_neighborFinset G p w).mp wa) hp (hd w)
    rw [reg w wb,Nat.sub_self,Nat.add_zero,same] at row
    change (C.filter (G.Adj w)).card = (N w).card at row
    exact Finset.eq_of_subset_of_card_le (Finset.filter_subset _ _) (by omega)
  have total : adjCount Gᶜ B S = ∑ w ∈ B, (N w).card := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_congr rfl
    intro w _
    apply congrArg Finset.card
    ext u
    simp [N]
  have reduced : (∑ w ∈ F, (N w).card) = ∑ w ∈ B, (N w).card := by
    apply Finset.sum_subset fs
    intro w wb nf
    by_contra nz
    exact nf (Finset.mem_filter.mpr ⟨wb,Finset.card_pos.mp (Nat.pos_of_ne_zero nz)⟩)
  have sum := Finset.sum_congr (s₁ := F) rfl (fun w wf => congrArg Finset.card (profile w wf))
  simp only [Finset.sum_const,smul_eq_mul] at sum
  have part := core_edge_count_union Gᶜ S B dj
  rw [split,es,eb,adjCount_symm,total,← reduced,sum,zero_add,Nat.add_zero] at part
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  have size := Finset.card_le_card fs
  refine ⟨F,fs,cover_zero_missing_clique G S es,cl,?_,part,?_⟩
  · intro w wb
    refine ⟨reg w wb,?_⟩
    intro u us
    constructor
    · intro m
      exact Finset.mem_filter.mpr ⟨wb,⟨u,Finset.mem_filter.mpr ⟨us,m⟩⟩⟩
    · intro wf
      have un : u ∈ N w := (profile w wf).symm ▸ us
      exact (Finset.mem_filter.mp un).2
  · rcases cs with h|h
    · left; exact ⟨h,by rw [h] at part cb; omega,by rw [h] at cb; omega⟩
    · right
      rw [h] at part cb
      have full : F = B := Finset.eq_of_subset_of_card_le fs (by omega)
      have count : F.card = 3 := by omega
      exact ⟨h,full,count⟩

/-- Both middle-exchange realizations of Family I give an actual regular
eleven-clique containing the old pivot, including the ten-vertex exchange. -/
theorem cover_408_family_I_regular_eleven (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288)
    (cs : (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card = 3 ∨
      (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card = 10) :
    ∃ K : Finset V, p ∈ K ∧ K.card = 11 ∧ G.IsClique (K : Set V) ∧ ∀ w ∈ K, G.degree w = 13 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let S := Gᶜ.neighborFinset y \ C
  let B := A \ S
  have sub : S ⊆ A := by
    change Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p ⊆ _
    rw [(cover_repivot_sets G p y py).1]
    exact Finset.filter_subset _ _
  obtain ⟨F,fs,sc,bc,regular,_,cases'⟩ := cover_408_middle_family_I G hv ha hd energy p y py hp hy he cs
  have lift (L : Finset V) (ls : L ⊆ A) (size : L.card = 10) (cl : G.IsClique (L : Set V))
      (reg : ∀ w ∈ L, G.degree w = 13) :
      ∃ K : Finset V, p ∈ K ∧ K.card = 11 ∧ G.IsClique (K : Set V) ∧ ∀ w ∈ K, G.degree w = 13 := by
    have out : p ∉ L := fun h => ((SimpleGraph.mem_neighborFinset G p p).mp (ls h)).ne rfl
    refine ⟨insert p L,Finset.mem_insert_self _ _,?_,?_,?_⟩
    · rw [Finset.card_insert_of_notMem out,size]
    · rw [Finset.coe_insert]
      exact cl.insert (fun w hw _ => (SimpleGraph.mem_neighborFinset G p w).mp (ls hw))
    · intro w hw
      rcases Finset.mem_insert.mp hw with rfl|h
      · exact hp
      · exact reg w h
  rcases cases' with ⟨three,_,_⟩|⟨ten,full,three⟩
  · change S.card = 3 at three
    have dj : Disjoint S B := Finset.disjoint_sdiff
    have parts := Finset.card_union_of_disjoint dj
    rw [Finset.union_sdiff_of_subset sub] at parts
    have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
    exact lift B (fun _ hw => (Finset.mem_sdiff.mp hw).1) (by omega) bc (fun w hw => (regular w hw).1)
  · change F = B at full
    change S.card = 10 at ten
    apply lift S sub ten sc
    intro w hw
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp (sub hw)
    have weights := cover_408_inserted_row_weights G hv ha hd energy p y py hp hy he cs w hw
    change (C.filter (G.Adj w)).card + S.card = 13 at weights
    have row := cover_shell_row_identity G p w pw hp (hd w)
    change (C.filter (G.Adj w)).card = (A.filter (Gᶜ.Adj w)).card + (G.degree w - 13) at row
    have inc : F ⊆ A.filter (Gᶜ.Adj w) := by
      intro v vf
      have vb : v ∈ B := fs vf
      exact Finset.mem_filter.mpr ⟨(Finset.mem_sdiff.mp vb).1,((regular v vb).2 w hw |>.mpr vf).symm⟩
    have := Finset.card_le_card inc
    have := hd w
    omega

/-- License the beta=12 step of the missing-K4 argument on the new core.
When the two inserted vertices miss one another, their new-core neighbors
are all old exterior neighbors. -/
theorem cover_408_pair_repivot_degree_gate (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p y : V) (py : G.Adj p y) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let S := Y \ C
    S.card = 2 → G.IsIndepSet (S : Set V) → adjCount G S C ≤ 24 →
      coreInducedEdgeCount G Y ≤ 288 ∧ ∀ w ∈ S, 12 ≤ (C.filter (G.Adj w)).card := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let S := Y \ C
  let R := C \ Y
  change S.card = 2 → G.IsIndepSet (S : Set V) → adjCount G S C ≤ 24 →
    coreInducedEdgeCount G Y ≤ 288 ∧ ∀ w ∈ S, 12 ≤ (C.filter (G.Adj w)).card
  intro cs ind cap
  have sub (w : V) (ws : w ∈ S) : Y.filter (G.Adj w) ⊆ C.filter (G.Adj w) := by
    intro v hm
    obtain ⟨vy,m⟩ := Finset.mem_filter.mp hm
    refine Finset.mem_filter.mpr ⟨?_,m⟩
    by_contra outside
    exact ind ws (Finset.mem_sdiff.mpr ⟨vy,outside⟩) m.ne m
  have upper : adjCount G S Y ≤ adjCount G S C := by
    rw [adjCount_eq_sum_filter,adjCount_eq_sum_filter]
    exact Finset.sum_le_sum (fun w ws => Finset.card_le_card (sub w ws))
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have oldCore : coreInducedEdgeCount G C ≤ 288 := by
    change coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288
    omega
  have cr : R.card = 2 := (cover_repivot_equal_exchange G p y (hp.trans hy.symm)).symm.trans cs
  have point (w : V) (wr : w ∈ R) : 12 ≤ (C.filter (G.Adj w)).card := by
    have wc := (Finset.mem_sdiff.mp wr).1
    have low := cover_h13_core_288_min_degree G hv ha p hp oldCore ⟨w,wc⟩
    have eqn := degree_induce_eq_filter G C ⟨w,wc⟩
    simp only [← SimpleGraph.ncard_neighborSet] at eqn low
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext v <;> simp
  have total := Finset.sum_le_sum point
  rw [← adjCount_eq_sum_filter] at total
  simp only [Finset.sum_const,smul_eq_mul,cr] at total
  have m := core_induced_edges_le_choose Gᶜ S
  rw [cs] at m
  norm_num [Nat.choose_two_right] at m
  have bal := cover_repivot_charge_identity G hv ha hd p y hp hy
  obtain ⟨_,_,newLedger⟩ := cover_h13_pivot_floor_ledger G hv ha hd y hy
  have newCore : coreInducedEdgeCount G Y ≤ 288 := by
    dsimp only at bal
    dsimp only [S,C,R,Y] at total upper m cap ⊢
    omega
  refine ⟨newCore,?_⟩
  intro w ws
  have wy := (Finset.mem_sdiff.mp ws).1
  have low := cover_h13_core_288_min_degree G hv ha y hy newCore ⟨w,wy⟩
  have eqn := degree_induce_eq_filter G Y ⟨w,wy⟩
  simp only [← SimpleGraph.ncard_neighborSet] at eqn low
  rw [eqn] at low
  apply le_trans _ (Finset.card_le_card (sub w ws))
  convert low using 1 <;> congr 1 <;> ext v <;> simp

/-- No missing four-clique occurs at a charge-thirty E408 pivot. The
degree-two repivot is licensed on its new core through the pair gate. -/
theorem cover_408_q30_no_missing_four (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (I : Finset V) (sub : I ⊆ G.neighborFinset p) (ci : I.card = 4) :
    ¬ G.IsIndepSet (I : Set V) := by
  classical
  intro ind
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := A \ I
  let t := fun z : V => (C.filter (G.Adj z)).card
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (w : V) (wa : w ∈ A) : w ∉ C := fun h =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp h)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp wa)
  have dis : Disjoint I C := Finset.disjoint_left.mpr (fun w wi => out w (sub wi))
  have lower := cover_K4_row_union G ha I C dis ind ci cc
  have count := Finset.card_biUnion_le (s := I) (t := fun z => C.filter (G.Adj z))
  rw [← adjCount_eq_sum_filter] at count
  have lim := core_induced_edges_le_choose Gᶜ I
  rw [ci] at lim
  norm_num [Nat.choose_two_right] at lim
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  have q := q30
  rw [me] at q
  have ledger := cover_shell_subset_charge G p hp hd I sub
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w-13)) + coreInducedEdgeCount Gᶜ I =
    adjCount G I C + coreInducedEdgeCount Gᶜ B + ∑ w ∈ B, (G.degree w-13) at ledger
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w-13)) = 30 at q
  have eb : coreInducedEdgeCount Gᶜ B = 0 := by omega
  have cl := cover_zero_missing_clique G B eb
  have reg (w : V) (wb : w ∈ B) : G.degree w = 13 := by
    have each := Finset.single_le_sum (f := fun z => G.degree z - 13) (fun _ _ => Nat.zero_le _) wb
    have := hd w
    omega
  have sum : (∑ w ∈ I, t w) = 36 := by
    change (∑ w ∈ I, (C.filter (G.Adj w)).card) = 36
    rw [← adjCount_eq_sum_filter]
    omega
  have small (w : V) (wi : w ∈ I) : t w ≤ 12 := by
    let T := I.erase w
    have ts : T ⊆ I := Finset.erase_subset _ _
    have ct : T.card = 3 := by rw [Finset.card_erase_of_mem wi,ci]
    have tri := cover_triangle_row_union G ha T C (dis.mono_left ts)
      (fun _ hu _ hv' ne => ind (ts hu) (ts hv') ne) ct cc
    have bound := Finset.card_biUnion_le (s := T) (t := fun z => C.filter (G.Adj z))
    change _ ≤ ∑ z ∈ T, t z at bound
    have split := Finset.sum_erase_add I t wi
    change (∑ z ∈ T, t z) + t w = _ at split
    omega
  let N := fun w => I.filter (Gᶜ.Adj w)
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have dec : I ∪ B = A := Finset.union_sdiff_of_subset sub
  have cb : B.card = 9 := by have h := Finset.card_union_of_disjoint dj; rw [dec] at h; omega
  have part := core_edge_count_union Gᶜ I B dj
  rw [dec,eb,adjCount_symm] at part
  have total : adjCount Gᶜ B I = ∑ w ∈ B, (N w).card := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_congr rfl
    intro w _
    apply congrArg Finset.card
    ext u
    simp [N]
  rw [total] at part
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  obtain ⟨y,yb,two⟩ : ∃ y ∈ B, 2 ≤ (N y).card := by
    by_contra! no
    have bound := Finset.sum_le_sum (s := B) (f := fun w => (N w).card) (g := fun _ => 1)
      (fun w wb => show (N w).card ≤ 1 by have := no w wb; omega)
    simp only [Finset.sum_const,smul_eq_mul,mul_one,cb] at bound
    omega
  have ya := (Finset.mem_sdiff.mp yb).1
  have py := (SimpleGraph.mem_neighborFinset G p y).mp ya
  have same : A.filter (Gᶜ.Adj y) = N y := by
    ext u
    constructor
    · intro h
      obtain ⟨ua,e⟩ := Finset.mem_filter.mp h
      refine Finset.mem_filter.mpr ⟨?_,e⟩
      by_contra n
      exact ((SimpleGraph.compl_adj G y u).mp e).2 (cl yb (Finset.mem_sdiff.mpr ⟨ua,n⟩) e.ne)
    · intro h
      obtain ⟨ui,e⟩ := Finset.mem_filter.mp h
      exact Finset.mem_filter.mpr ⟨sub ui,e⟩
  have swap : Gᶜ.neighborFinset y \ C = N y := (cover_repivot_sets G p y py).1.trans same
  have ns : N y ⊆ I := Finset.filter_subset _ _
  have upper := Finset.card_le_card ns
  have ni : G.IsIndepSet (N y : Set V) := fun _ hu _ hv' ne => ind (ns hu) (ns hv') ne
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G C ≤ 288 := by
    change coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288
    omega
  have four : (N y).card ≠ 4 := by
    intro eqn
    have prom := (cover_middle_degree_promotes G hv ha hd p y py hp (reg y yb) he).2
    have b := prom (by rw [swap,eqn]; decide)
    have cap := (cover_h13_pivot_charge_upper G hv ha hd y (reg y yb)).2 energy
    omega
  have three : (N y).card ≠ 3 := by
    intro eqn
    have ez := cover_408_inserted_missing_zero G hv ha hd p y py hp (reg y yb) energy he
      (Or.inl ((congrArg Finset.card swap).trans eqn))
    rw [swap] at ez
    have clique := cover_zero_missing_clique G (N y) ez
    have one : (N y).card ≤ 1 := Finset.card_le_one.mpr (by
      intro u hu v hv'
      by_contra ne
      exact ni hu hv' ne (clique hu hv' ne))
    omega
  have ct : (N y).card = 2 := by omega
  have inc : adjCount G (N y) C ≤ 24 := by
    rw [adjCount_eq_sum_filter]
    have h := Finset.sum_le_sum (s := N y) (g := fun _ => 12) (fun w hw => small w (ns hw))
    simp only [Finset.sum_const,smul_eq_mul,ct] at h
    exact h
  have gate := cover_408_pair_repivot_degree_gate G hv ha hd energy p y py hp (reg y yb) q30
  dsimp only at gate
  change (Gᶜ.neighborFinset y \ C).card = 2 → G.IsIndepSet (↑(Gᶜ.neighborFinset y \ C) : Set V) →
    adjCount G (Gᶜ.neighborFinset y \ C) C ≤ 24 → _ at gate
  rw [swap] at gate
  have low := (gate ct ni inc).2
  have low' (w : V) (hw : w ∈ N y) : 12 ≤ t w := by
    exact low w hw
  have spent := Finset.sum_le_sum low'
  simp only [Finset.sum_const,smul_eq_mul,ct] at spent
  let J := I \ N y
  have split := Finset.sum_sdiff (f := t) ns
  have cj : J.card = 2 := by have := Finset.card_sdiff_add_card_eq_card ns; dsimp only [J]; omega
  obtain ⟨a,b,ab,eqn⟩ := Finset.card_eq_two.mp cj
  have aj : a ∈ J := by rw [eqn]; simp
  have bj : b ∈ J := by rw [eqn]; simp
  have ai := (Finset.mem_sdiff.mp aj).1
  have bi := (Finset.mem_sdiff.mp bj).1
  have rows := cover_h13_EDGE13 G hv ha p hp he a b ab (ind ai bi ab)
    (out a (sub ai)) (out b (sub bi))
  change 13 ≤ ((C.filter (G.Adj a)) ∪ (C.filter (G.Adj b))).card at rows
  have pair := Finset.card_union_le (C.filter (G.Adj a)) (C.filter (G.Adj b))
  change _ ≤ t a + t b at pair
  change (∑ z ∈ J, t z) + (∑ z ∈ N y, t z) = _ at split
  rw [eqn,Finset.sum_pair ab] at split
  omega

theorem cover_408_q30_shell_turan (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (energy : G.edgeFinset.card = 408)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (T : Finset V) (sub : T ⊆ G.neighborFinset p) :
    coreInducedEdgeCount Gᶜ T ≤ T.card^2 / 3 := by
  classical
  have cf : (Gᶜ.induce (T : Set V)).CliqueFree 4 := by
    intro S hs
    let I := S.image (fun z : (T : Set V) => z.val)
    have ci : I.card = 4 := (Finset.card_image_of_injective _ Subtype.val_injective).trans hs.card_eq
    have incl : I ⊆ G.neighborFinset p := by
      intro z hz
      obtain ⟨w,_,rfl⟩ := Finset.mem_image.mp hz
      exact sub w.property
    have ind : G.IsIndepSet (I : Set V) := by
      intro x hx y hy ne
      obtain ⟨u,hu,rfl⟩ := Finset.mem_image.mp hx
      obtain ⟨v,hv',rfl⟩ := Finset.mem_image.mp hy
      have edge := hs.isClique hu hv' (fun h => ne (congrArg Subtype.val h))
      exact ((SimpleGraph.compl_adj G u.val v.val).mp edge).2
    exact cover_408_q30_no_missing_four G hv ha hd energy p hp q30 I incl ci ind
  have cap := cf.card_edgeFinset_le
  rw [SimpleGraph.turanNumber_three] at cap
  simpa only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,
    Set.ncard_coe_finset] using cap
theorem cover_408_q30_hub_budget (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (energy : G.edgeFinset.card = 408)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (x : V) (hx : x ∈ G.neighborFinset p) (T : Finset V) (xt : x ∉ T)
    (sub : T ⊆ G.neighborFinset p) :
    ((Gᶜ.neighborFinset p).filter (G.Adj x)).card + adjCount G T (Gᶜ.neighborFinset p) ≤
      30 + (T.card + 1)^2 / 3 := by
  classical
  have incl : insert x T ⊆ G.neighborFinset p := Finset.insert_subset hx sub
  have cap := cover_408_q30_shell_turan G hv ha hd p hp energy q30 _ incl
  rw [Finset.card_insert_of_notMem xt] at cap
  have led := cover_shell_subset_charge G p hp hd _ incl
  dsimp only at led
  rw [adjCount_eq_sum_filter,Finset.sum_insert xt] at led
  rw [adjCount_eq_sum_filter]
  have me : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card =
      coreInducedEdgeCount Gᶜ (G.neighborFinset p) := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at q30
  omega

theorem cover_408_q30_row_le_twelve (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (energy : G.edgeFinset.card = 408)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (x : V) (hx : x ∈ G.neighborFinset p) :
    ((Gᶜ.neighborFinset p).filter (G.Adj x)).card ≤ 12 := by
  classical
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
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
      (C.filter (G.Adj x)).card + adjCount G T C ≤ 30 + (T.card+1)^2 / 3 :=
    cover_408_q30_hub_budget G hv ha hd p hp energy q30 x hx T
      (fun h => (Finset.mem_erase.mp (ts h)).1 rfl) (ts.trans sub)
  change (C.filter (G.Adj x)).card ≤ 12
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
    have union := cover_triangle_row_union G ha T C dj ind ct cc
    have incid := Finset.card_biUnion_le (s := T) (t := fun z => C.filter (G.Adj z))
    rw [← adjCount_eq_sum_filter] at incid
    have lim := budget T ts
    rw [ct] at lim
    omega
  · obtain ⟨a,aa,b,bb,c,cc',d,dd,ab,cd,dj,mab,mcd⟩ := matching
    let T := ({a,b} : Finset V) ∪ {c,d}
    have ts : T ⊆ B := by
      intro z hz
      simp only [T,Finset.mem_union,Finset.mem_insert,Finset.mem_singleton] at hz
      rcases hz with (rfl|rfl)|(rfl|rfl) <;> assumption
    have ct : T.card = 4 := by rw [Finset.card_union_of_disjoint dj,Finset.card_pair ab,Finset.card_pair cd]
    have pair (u v : V) (hu : u ∈ B) (hvv : v ∈ B) (ne : u ≠ v) (m : ¬G.Adj u v) :
        13 ≤ (C.filter (G.Adj u)).card + (C.filter (G.Adj v)).card :=
      (cover_h13_EDGE13 G hv ha p hp he u v ne m (out u (sub hu)) (out v (sub hvv))).trans
        (Finset.card_union_le _ _)
    have first := pair a b aa bb ab mab
    have second := pair c d cc' dd cd mcd
    have lim := budget T ts
    rw [ct,adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ab,Finset.sum_pair cd] at lim
    omega

theorem cover_408_q30_two_row_budget (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (x y : V) (ne : x ≠ y)
    (hx : x ∈ G.neighborFinset p) (hy : y ∈ G.neighborFinset p) :
    let C := Gᶜ.neighborFinset p
    (C.filter (G.Adj x)).card + (C.filter (G.Adj y)).card ≤ 22 := by
  classical
  dsimp only
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
  have hq := q30
  have me : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card =
      coreInducedEdgeCount Gᶜ (G.neighborFinset p) := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at hq
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := (A.erase x).erase y
  have ymem : y ∈ A.erase x := Finset.mem_erase.mpr ⟨Ne.symm ne,hy⟩
  have cb : B.card = 11 := by
    change ((A.erase x).erase y).card = 11
    rw [Finset.card_erase_of_mem ymem,Finset.card_erase_of_mem hx]
    change (G.neighborFinset p).card - 1 - 1 = 11
    rw [SimpleGraph.card_neighborFinset_eq_degree,hp]
  have ba : B ⊆ A := (Finset.erase_subset _ _).trans (Finset.erase_subset _ _)
  obtain ⟨a,ham,b,hbm,ab,miss⟩ : ∃ a ∈ B, ∃ b ∈ B, a ≠ b ∧ ¬G.Adj a b := by
    by_contra no
    have cl : G.IsClique (B : Set V) := by
      intro a ham b hbm ab
      by_contra miss
      exact no ⟨a,ham,b,hbm,ab,miss⟩
    have bound := cover_shell_target_clique_cap G ha p B ba cl
    omega
  let I := ({x,y} : Finset V) ∪ {a,b}
  have inner (w : V) (hw : w ∈ B) : w ≠ x ∧ w ≠ y := by
    obtain ⟨hwy,hw⟩ := Finset.mem_erase.mp hw
    exact ⟨(Finset.mem_erase.mp hw).1,hwy⟩
  obtain ⟨ax,ay⟩ := inner a ham
  obtain ⟨bx,by'⟩ := inner b hbm
  have dj : Disjoint ({x,y} : Finset V) {a,b} := by
    simp [Finset.disjoint_left,ax,ay,bx,by',Ne.symm ax,Ne.symm ay,Ne.symm bx,Ne.symm by']
  have size : I.card = 4 := by
    rw [Finset.card_union_of_disjoint dj,Finset.card_pair ne,Finset.card_pair ab]
  have sub : I ⊆ A := by
    intro w hw
    rcases Finset.mem_union.mp hw with h|h
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl <;> assumption
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl
      · exact ba ham
      · exact ba hbm
  have outside (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have edge := cover_h13_EDGE13 G hv ha p hp he a b ab miss (outside _ (ba ham)) (outside _ (ba hbm))
  have pair := Finset.card_union_le (C.filter (G.Adj a)) (C.filter (G.Adj b))
  change 13 ≤ ((C.filter (G.Adj a)) ∪ (C.filter (G.Adj b))).card at edge
  have cap := cover_408_q30_shell_turan G hv ha hd p hp energy q30 I sub
  rw [size] at cap
  norm_num at cap
  have led := cover_shell_subset_charge G p hp hd I sub
  dsimp only at led
  rw [adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ne,Finset.sum_pair ab] at led
  dsimp only [C] at edge pair
  omega
theorem cover_408_q30_heavy_or_middle (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let t := fun z => (C.filter (G.Adj z)).card
    (∃ w ∈ A, G.degree w = 13 ∧ 3 ≤ (A.filter (Gᶜ.Adj w)).card ∧ (A.filter (Gᶜ.Adj w)).card ≤ 10) ∨
    (∃ z ∈ A, 12 ≤ t z) ∨ (∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ t x = 11 ∧ t y = 11) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun z => (C.filter (G.Adj z)).card
  let g := fun z => G.degree z - 13
  let P := A.filter (fun z => 0 < g z)
  let B := A \ P
  let N := fun z => A.filter (Gᶜ.Adj z)
  change (∃ w ∈ A, G.degree w = 13 ∧ 3 ≤ (N w).card ∧ (N w).card ≤ 10) ∨ _
  by_cases middle : ∃ w ∈ A, G.degree w = 13 ∧ 3 ≤ (N w).card ∧ (N w).card ≤ 10
  · exact Or.inl middle
  right
  change (∃ z ∈ A, 12 ≤ t z) ∨ (∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ t x = 11 ∧ t y = 11)
  by_contra no
  have maxw (z : V) (za : z ∈ A) : t z ≤ 11 := by
    by_contra! h
    exact no (Or.inl ⟨z,za,h⟩)
  have unique (x y : V) (xa : x ∈ A) (ya : y ∈ A) (tx : t x = 11) (ty : t y = 11) : x = y := by
    by_contra ne
    exact no (Or.inr ⟨x,xa,y,ya,ne,tx,ty⟩)
  have ps : P ⊆ A := Finset.filter_subset _ _
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G C ≤ 288 := by
    change coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288
    omega
  have cap := q30
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at cap
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, g w) = 30 at cap
  have count := Finset.sum_le_sum (s := P) (f := fun _ => 1) (g := g)
    (fun w hw => (Finset.mem_filter.mp hw).2)
  simp only [Finset.sum_const,smul_eq_mul,mul_one] at count
  have incl := Finset.sum_le_sum_of_subset_of_nonneg ps (f := g) (fun _ _ _ => Nat.zero_le _)
  have cp : P.card ≤ 8 := by omega
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  have out (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have edge (u v : V) (ua : u ∈ A) (va : v ∈ A) (m : Gᶜ.Adj u v) : 13 ≤ t u + t v :=
    (cover_h13_EDGE13 G hv ha p hp he u v m.ne ((SimpleGraph.compl_adj G u v).mp m).2
      (out _ ua) (out _ va)).trans (Finset.card_union_le _ _)
  have regular (w : V) (wb : w ∈ B) : t w = (N w).card ∧ (t w ≤ 2 ∨ t w = 11) := by
    obtain ⟨wa,np⟩ := Finset.mem_sdiff.mp wb
    have h : ¬ 0 < g w := fun h => np (Finset.mem_filter.mpr ⟨wa,h⟩)
    dsimp only [g] at h
    have reg : G.degree w = 13 := by have := hd w; omega
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp wa
    have row := cover_shell_row_identity G p w pw hp (hd w)
    rw [reg,Nat.sub_self,Nat.add_zero] at row
    have re : t w = (N w).card := row
    have ex : ¬ (3 ≤ (N w).card ∧ (N w).card ≤ 10) := fun h =>
      middle ⟨w,wa,reg,h⟩
    exact ⟨re,by have := maxw w wa; omega⟩
  have nonisolated (w : V) (wb : w ∈ B) (v : V) (va : v ∈ A) (m : Gᶜ.Adj w v) : t w = 11 := by
    obtain ⟨row,small|big⟩ := regular w wb
    · have wa := (Finset.mem_sdiff.mp wb).1
      have bound : (N w).card ≤ 1 := Finset.card_le_one.mpr (by
        intro x hx y hy
        obtain ⟨xa,ex⟩ := Finset.mem_filter.mp hx
        obtain ⟨ya,ey⟩ := Finset.mem_filter.mp hy
        have := edge w x wa xa ex
        have := edge w y wa ya ey
        exact unique x y xa ya (by have := maxw x xa; omega) (by have := maxw y ya; omega))
      have := edge w v wa va m
      have := maxw v va
      omega
    · exact big
  have isolated (w : V) (wb : w ∈ B) (v : V) (va : v ∈ A) : ¬Gᶜ.Adj w v := by
    intro m
    have wa := (Finset.mem_sdiff.mp wb).1
    have heavy := nonisolated w wb v va m
    have sub : N w ⊆ P := by
      intro z hz
      obtain ⟨za,adj⟩ := Finset.mem_filter.mp hz
      by_contra np
      have zh := nonisolated z (Finset.mem_sdiff.mpr ⟨za,np⟩) w wa adj.symm
      exact adj.ne (unique w z wa za heavy zh)
    have := Finset.card_le_card sub
    have := (regular w wb).1
    omega
  have dj : Disjoint P B := Finset.disjoint_sdiff
  have dec : P ∪ B = A := Finset.union_sdiff_of_subset ps
  have cross : adjCount Gᶜ B P = 0 := by
    apply Finset.sum_eq_zero
    intro w wb
    apply Finset.sum_eq_zero
    intro z zp
    simp [isolated w wb z (ps zp)]
  have internal := adjCount_independent_zero Gᶜ B (fun {w} wb {z} zb _ =>
    isolated w wb z (Finset.mem_sdiff.mp zb).1)
  rw [adjCount_self] at internal
  have part := core_edge_count_union Gᶜ P B dj
  rw [dec,adjCount_symm Gᶜ P B,cross] at part
  have limit := cover_408_q30_shell_turan G hv ha hd p hp energy q30 P ps
  have sq : P.card ^ 2 ≤ 64 := by simpa only [pow_two] using Nat.mul_le_mul cp cp
  omega

theorem cover_shell_tight_subset (G : SimpleGraph V)
    (hd : ∀ w, 13 ≤ G.degree w)
    (p : V) (hp : G.degree p = 13) (q : ℕ)
    (cap : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) ≤ q)
    (I : Finset V) (sub : I ⊆ G.neighborFinset p) (k : ℕ)
    (upper : coreInducedEdgeCount Gᶜ I ≤ k)
    (lower : q + k ≤ adjCount G I (Gᶜ.neighborFinset p)) :
    let A := G.neighborFinset p
    let B := A \ I
    coreInducedEdgeCount Gᶜ I = k ∧ G.IsClique (B : Set V) ∧
      ∀ w ∈ B, G.degree w = 13 := by
  classical
  let A := G.neighborFinset p
  let B := A \ I
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at cap
  have ledger := cover_shell_subset_charge G p hp hd I sub
  dsimp only at ledger
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w - 13)) ≤ q at cap
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w - 13)) + coreInducedEdgeCount Gᶜ I =
    adjCount G I (Gᶜ.neighborFinset p) + coreInducedEdgeCount Gᶜ B + ∑ w ∈ B, (G.degree w - 13) at ledger
  refine ⟨by omega,cover_zero_missing_clique G B (by omega),?_⟩
  intro w wb
  have each := Finset.single_le_sum (f := fun u => G.degree u - 13) (fun _ _ => Nat.zero_le _) (show w ∈ B from wb)
  have := hd w
  omega

theorem cover_408_q30_twelve_witness (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (p : V) (hp : G.degree p = 13)
    (energy : G.edgeFinset.card = 408)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (x : V) (hx : x ∈ G.neighborFinset p)
    (wt : 12 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj x)).card) :
    ∃ I ⊆ G.neighborFinset p, x ∈ I ∧ I.card = 5 ∧
      38 ≤ adjCount G I (Gᶜ.neighborFinset p) := by
  classical
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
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
      (C.filter (G.Adj x)).card + adjCount G T C ≤ 30 + (T.card+1)^2 / 3 :=
    cover_408_q30_hub_budget G hv ha hd p hp energy q30 x hx T
      (fun h => (Finset.mem_erase.mp (ts h)).1 rfl) (ts.trans sub)
  change 12 ≤ (C.filter (G.Adj x)).card at wt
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
    have union := cover_triangle_row_union G ha T C dj ind ct cc
    have incid := Finset.card_biUnion_le (s := T) (t := fun z => C.filter (G.Adj z))
    rw [← adjCount_eq_sum_filter] at incid
    have lim := budget T ts
    rw [ct] at lim
    omega
  · obtain ⟨a,aa,b,bb,c,cc',d,dd,ab,cd,dj,mab,mcd⟩ := matching
    let T := ({a,b} : Finset V) ∪ {c,d}
    have ts : T ⊆ B := by
      intro z hz
      simp only [T,Finset.mem_union,Finset.mem_insert,Finset.mem_singleton] at hz
      rcases hz with (rfl|rfl)|(rfl|rfl) <;> assumption
    have ct : T.card = 4 := by rw [Finset.card_union_of_disjoint dj,Finset.card_pair ab,Finset.card_pair cd]
    have pair (u v : V) (hu : u ∈ B) (hvv : v ∈ B) (ne : u ≠ v) (m : ¬G.Adj u v) :
        13 ≤ (C.filter (G.Adj u)).card + (C.filter (G.Adj v)).card :=
      (cover_h13_EDGE13 G hv ha p hp he u v ne m (out u (sub hu)) (out v (sub hvv))).trans
        (Finset.card_union_le _ _)
    have first := pair a b aa bb ab mab
    have second := pair c d cc' dd cd mcd
    have xt : x ∉ T := fun h => (Finset.mem_erase.mp (ts h)).1 rfl
    refine ⟨insert x T, Finset.insert_subset hx (ts.trans sub), Finset.mem_insert_self _ _, by
      rw [Finset.card_insert_of_notMem xt,ct], ?_⟩
    change 38 ≤ adjCount G (insert x T) C
    rw [adjCount_eq_sum_filter,Finset.sum_insert xt,Finset.sum_union dj,Finset.sum_pair ab,Finset.sum_pair cd]
    omega


theorem cover_408_q30_twelve_forces_middle (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (x : V) (hx : x ∈ G.neighborFinset p) (heavy : 12 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj x)).card) :
    ∃ w ∈ G.neighborFinset p, G.degree w = 13 ∧
      3 ≤ ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ∧
      ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ≤ 5 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  obtain ⟨I,sub,xi,ci,sum⟩ := cover_408_q30_twelve_witness G hv ha hd p hp energy q30 x hx heavy
  let B := A \ I
  have tur := cover_408_q30_shell_turan G hv ha hd p hp energy q30 I sub
  rw [ci] at tur
  obtain ⟨ei,cl,reg⟩ := cover_shell_tight_subset G hd p hp 30 q30.le I sub 8 (by omega) sum
  have ac : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have bc : B.card = 8 := by
    change (A \ I).card = 8
    rw [Finset.card_sdiff_of_subset sub,ac,ci]
  have eb := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr cl)
  rw [adjCount_self] at eb
  have part := core_edge_count_union Gᶜ I B Finset.disjoint_sdiff
  rw [Finset.union_sdiff_of_subset sub,adjCount_symm] at part
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
  have out (v : V) (va : v ∈ A) : v ∉ C := fun h =>
    ((SimpleGraph.compl_adj G p v).mp ((SimpleGraph.mem_neighborFinset Gᶜ p v).mp h)).2
      ((SimpleGraph.mem_neighborFinset G p v).mp va)
  by_contra no
  have small (w : V) (wb : w ∈ B) : (I.filter (Gᶜ.Adj w)).card ≤ 1 := by
    let N := A.filter (Gᶜ.Adj w)
    have wa := (Finset.mem_sdiff.mp wb).1
    have ns : N ⊆ I := by
      intro z hz
      obtain ⟨za,m⟩ := Finset.mem_filter.mp hz
      by_contra n
      exact ((SimpleGraph.compl_adj G w z).mp m).2 (cl wb (Finset.mem_sdiff.mpr ⟨za,n⟩) m.ne)
    have upper : N.card ≤ 5 := (Finset.card_le_card ns).trans ci.le
    have lo : N.card ≤ 2 := by
      by_contra! h
      exact no ⟨w,wa,reg w wb,h,upper⟩
    have row := cover_shell_row_identity G p w ((SimpleGraph.mem_neighborFinset G p w).mp wa) hp (hd w)
    rw [reg w wb,Nat.sub_self,Nat.add_zero] at row
    change (C.filter (G.Adj w)).card = N.card at row
    have only (u : V) (hu : u ∈ I.filter (Gᶜ.Adj w)) : u = x := by
      obtain ⟨ui,m⟩ := Finset.mem_filter.mp hu
      have ua := sub ui
      by_contra ne
      have pair := cover_408_q30_two_row_budget G hv ha hd energy p hp q30 u x ne ua hx
      have edge := (cover_h13_EDGE13 G hv ha p hp he w u m.ne ((SimpleGraph.compl_adj G w u).mp m).2
        (out _ wa) (out _ ua)).trans (Finset.card_union_le _ _)
      change (C.filter (G.Adj u)).card + (C.filter (G.Adj x)).card ≤ 22 at pair
      change 13 ≤ (C.filter (G.Adj w)).card + (C.filter (G.Adj u)).card at edge
      change 12 ≤ (C.filter (G.Adj x)).card at heavy
      omega
    exact Finset.card_le_one.mpr fun u hu v hv' => (only u hu).trans (only v hv').symm
  have cross := Finset.sum_le_sum small
  have total : adjCount Gᶜ B I = ∑ w ∈ B, (I.filter (Gᶜ.Adj w)).card := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_congr rfl
    intro w _
    apply congrArg Finset.card
    ext u
    simp
  simp only [Finset.sum_const,smul_eq_mul,mul_one,bc] at cross
  have ce : adjCount Gᶜ B I ≤ 8 := total.le.trans cross
  change coreInducedEdgeCount Gᶜ A = coreInducedEdgeCount Gᶜ I + adjCount Gᶜ B I + coreInducedEdgeCount Gᶜ B at part
  have bot : coreInducedEdgeCount Gᶜ B = 0 := by omega
  rw [ei,bot,Nat.add_zero] at part
  exact (by decide : ¬22 ≤ 8 + 8) ((floor.trans part.le).trans (Nat.add_le_add_left ce 8))


theorem cover_408_q30_no_three_elevens (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (I : Finset V) (sub : I ⊆ G.neighborFinset p) (ci : I.card = 3) :
    ¬ ∀ w ∈ I, ((Gᶜ.neighborFinset p).filter (G.Adj w)).card = 11 := by
  classical
  intro heavy
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := A \ I
  have sum := Finset.sum_le_sum (s := I) (fun w hw => (heavy w hw).ge)
  rw [← adjCount_eq_sum_filter] at sum
  simp only [Finset.sum_const,smul_eq_mul,ci] at sum
  have upper := core_induced_edges_le_choose Gᶜ I
  rw [ci] at upper
  norm_num [Nat.choose_two_right] at upper
  obtain ⟨ei,cl,reg⟩ := cover_shell_tight_subset G hd p hp 30 q30.le I sub 3 (by omega) (by omega)
  have both := core_induced_compl_edge_count G I
  rw [ci,ei] at both
  norm_num [Nat.choose_two_right] at both
  have ind : G.IsIndepSet (I : Set V) := by
    have eqn : coreInducedEdgeCount (Gᶜ)ᶜ I = 0 := by rw [compl_compl]; omega
    have missing := cover_zero_missing_clique Gᶜ I eqn
    exact (SimpleGraph.isClique_compl G).mp missing
  have clB : coreInducedEdgeCount Gᶜ B = 0 := by
    have h := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr cl)
    rw [adjCount_self] at h
    omega
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  let N := fun w => I.filter (Gᶜ.Adj w)
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have dec : I ∪ B = A := Finset.union_sdiff_of_subset sub
  have cb : B.card = 10 := by have h := Finset.card_union_of_disjoint dj; rw [dec] at h; omega
  have part := core_edge_count_union Gᶜ I B dj
  rw [dec,clB,adjCount_symm] at part
  have total : adjCount Gᶜ B I = ∑ w ∈ B, (N w).card := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_congr rfl
    intro w _
    apply congrArg Finset.card
    ext u
    simp [N]
  rw [total] at part
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  obtain ⟨y,yb,two⟩ : ∃ y ∈ B, 2 ≤ (N y).card := by
    by_contra! no
    have bound := Finset.sum_le_sum (s := B) (f := fun w => (N w).card) (g := fun _ => 1)
      (fun w wb => show (N w).card ≤ 1 by have := no w wb; omega)
    simp only [Finset.sum_const,smul_eq_mul,mul_one,cb] at bound
    omega
  have ya := (Finset.mem_sdiff.mp yb).1
  have py := (SimpleGraph.mem_neighborFinset G p y).mp ya
  have same : A.filter (Gᶜ.Adj y) = N y := by
    ext u
    constructor
    · intro h
      obtain ⟨ua,e⟩ := Finset.mem_filter.mp h
      refine Finset.mem_filter.mpr ⟨?_,e⟩
      by_contra n
      exact ((SimpleGraph.compl_adj G y u).mp e).2 (cl yb (Finset.mem_sdiff.mpr ⟨ua,n⟩) e.ne)
    · intro h
      obtain ⟨ui,e⟩ := Finset.mem_filter.mp h
      exact Finset.mem_filter.mpr ⟨sub ui,e⟩
  have swap : Gᶜ.neighborFinset y \ C = N y := (cover_repivot_sets G p y py).1.trans same
  have ns : N y ⊆ I := Finset.filter_subset _ _
  have upper := Finset.card_le_card ns
  have ni : G.IsIndepSet (N y : Set V) := fun _ hu _ hv' ne => ind (ns hu) (ns hv') ne
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G C ≤ 288 := by
    change coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288
    omega
  have three : (N y).card ≠ 3 := by
    intro eqn
    have ez := cover_408_inserted_missing_zero G hv ha hd p y py hp (reg y yb) energy he
      (Or.inl ((congrArg Finset.card swap).trans eqn))
    rw [swap] at ez
    have clique := cover_zero_missing_clique G (N y) ez
    have one : (N y).card ≤ 1 := Finset.card_le_one.mpr (by
      intro u hu v hv'
      by_contra ne
      exact ni hu hv' ne (clique hu hv' ne))
    omega
  have ct : (N y).card = 2 := by omega
  have inc : adjCount G (N y) C ≤ 24 := by
    rw [adjCount_eq_sum_filter]
    have h := Finset.sum_le_sum (s := N y) (g := fun _ => 12) (fun w hw => show (C.filter (G.Adj w)).card ≤ 12 by
      have h : (C.filter (G.Adj w)).card = 11 := heavy w (ns hw)
      omega)
    simp only [Finset.sum_const,smul_eq_mul,ct] at h
    exact h
  have gate := cover_408_pair_repivot_degree_gate G hv ha hd energy p y py hp (reg y yb) q30
  dsimp only at gate
  change (Gᶜ.neighborFinset y \ C).card = 2 → G.IsIndepSet (↑(Gᶜ.neighborFinset y \ C) : Set V) →
    adjCount G (Gᶜ.neighborFinset y \ C) C ≤ 24 → _ at gate
  rw [swap] at gate
  have low := (gate ct ni inc).2
  obtain ⟨w,hw⟩ := Finset.card_pos.mp (show 0 < (N y).card by omega)
  have h := low w hw
  have h' := heavy w (ns hw)
  rw [h'] at h
  omega


theorem cover_408_q30_four_endpoint_witness (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) (x y : V) (ne : x ≠ y)
    (hx : x ∈ G.neighborFinset p) (hy : y ∈ G.neighborFinset p)
    (wx : 11 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj x)).card)
    (wy : 11 ≤ ((Gᶜ.neighborFinset p).filter (G.Adj y)).card) :
    ∃ I : Finset V, I ⊆ G.neighborFinset p ∧ x ∈ I ∧ y ∈ I ∧ I.card = 4 ∧
      35 ≤ adjCount G I (Gᶜ.neighborFinset p) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let B := (A.erase x).erase y
  have ymem : y ∈ A.erase x := Finset.mem_erase.mpr ⟨Ne.symm ne,hy⟩
  have cb : B.card = 11 := by
    change ((A.erase x).erase y).card = 11
    rw [Finset.card_erase_of_mem ymem,Finset.card_erase_of_mem hx]
    change (G.neighborFinset p).card - 1 - 1 = 11
    rw [SimpleGraph.card_neighborFinset_eq_degree,hp]
  have ba : B ⊆ A := (Finset.erase_subset _ _).trans (Finset.erase_subset _ _)
  obtain ⟨a,ham,b,hbm,ab,miss⟩ : ∃ a ∈ B, ∃ b ∈ B, a ≠ b ∧ ¬G.Adj a b := by
    by_contra no
    have cl : G.IsClique (B : Set V) := by
      intro a ham b hbm ab
      by_contra miss
      exact no ⟨a,ham,b,hbm,ab,miss⟩
    have bound := cover_shell_target_clique_cap G ha p B ba cl
    omega
  let I := ({x,y} : Finset V) ∪ {a,b}
  have inner (w : V) (hw : w ∈ B) : w ≠ x ∧ w ≠ y := by
    obtain ⟨hwy,hw⟩ := Finset.mem_erase.mp hw
    exact ⟨(Finset.mem_erase.mp hw).1,hwy⟩
  obtain ⟨ax,ay⟩ := inner a ham
  obtain ⟨bx,by'⟩ := inner b hbm
  have dj : Disjoint ({x,y} : Finset V) {a,b} := by
    simp [Finset.disjoint_left,ax,ay,bx,by',Ne.symm ax,Ne.symm ay,Ne.symm bx,Ne.symm by']
  have size : I.card = 4 := by
    rw [Finset.card_union_of_disjoint dj,Finset.card_pair ne,Finset.card_pair ab]
  have sub : I ⊆ A := by
    intro w hw
    rcases Finset.mem_union.mp hw with h|h
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl <;> assumption
    · simp only [Finset.mem_insert,Finset.mem_singleton] at h
      rcases h with rfl|rfl
      · exact ba ham
      · exact ba hbm
  have outside (w : V) (hw : w ∈ A) : w ∉ C := fun hc =>
    ((SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hc)).2
      ((SimpleGraph.mem_neighborFinset G p w).mp hw)
  have cc : C.card = 47 := by
    change (Gᶜ.neighborFinset p).card = 47
    rw [SimpleGraph.card_neighborFinset_eq_degree,G.degree_compl,hv,hp]
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
  have edge := cover_h13_EDGE13 G hv ha p hp he a b ab miss (outside _ (ba ham)) (outside _ (ba hbm))
  have pair := Finset.card_union_le (C.filter (G.Adj a)) (C.filter (G.Adj b))
  refine ⟨I,sub,by simp [I],by simp [I],size,?_⟩
  change 35 ≤ adjCount G I C
  rw [adjCount_eq_sum_filter,Finset.sum_union dj,Finset.sum_pair ne,Finset.sum_pair ab]
  change 11 ≤ (C.filter (G.Adj x)).card at wx
  change 11 ≤ (C.filter (G.Adj y)).card at wy
  change 13 ≤ ((C.filter (G.Adj a)) ∪ (C.filter (G.Adj b))).card at edge
  have pairLower := edge.trans pair
  omega



theorem cover_408_q30_nine_common_lows (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (no : ¬ ∃ w ∈ G.neighborFinset p, G.degree w = 13 ∧
      3 ≤ ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ∧
      ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ≤ 10) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    ∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ (C.filter (G.Adj x)).card = 11 ∧
      (C.filter (G.Adj y)).card = 11 ∧ ∃ I ⊆ A, x ∈ I ∧ y ∈ I ∧ I.card = 4 ∧
      coreInducedEdgeCount Gᶜ I = 5 ∧ (A \ I).card = 9 ∧
      ∀ w ∈ A \ I, G.degree w = 13 ∧ A.filter (Gᶜ.Adj w) = {x,y} := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let t := fun w => (C.filter (G.Adj w)).card
  have cap (w : V) (wa : w ∈ A) : t w ≤ 11 := by
    by_contra! large
    obtain ⟨z,za,reg,lo,hi⟩ := cover_408_q30_twelve_forces_middle G hv ha hd energy p hp q30 w wa large
    exact no ⟨z,za,reg,lo,by omega⟩
  obtain ⟨x,xa,y,ya,ne,tx,ty⟩ : ∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ t x = 11 ∧ t y = 11 := by
    rcases cover_408_q30_heavy_or_middle G hv ha hd energy p hp q30 with mid|⟨w,wa,h⟩|h
    · exact (no mid).elim
    · change 12 ≤ t w at h
      have := cap w wa
      omega
    · exact h
  have only (w : V) (wa : w ∈ A) (hw : t w = 11) : w = x ∨ w = y := by
    by_contra! h
    let J : Finset V := {w,x,y}
    have sub : J ⊆ A := by
      intro u hu
      simp only [J,Finset.mem_insert,Finset.mem_singleton] at hu
      rcases hu with rfl|rfl|rfl <;> assumption
    have size : J.card = 3 := by simp [J,h.1,h.2,ne]
    apply cover_408_q30_no_three_elevens G hv ha hd energy p hp q30 J sub size
    intro u hu
    change t u = 11
    simp only [J,Finset.mem_insert,Finset.mem_singleton] at hu
    rcases hu with rfl|rfl|rfl <;> omega
  obtain ⟨I,sub,xi,yi,ci,rows⟩ := cover_408_q30_four_endpoint_witness G hv ha hd energy p hp q30 x y ne xa ya tx.ge ty.ge
  let B := A \ I
  have tur := cover_408_q30_shell_turan G hv ha hd p hp energy q30 I sub
  rw [ci] at tur
  obtain ⟨ei,cl,reg⟩ := cover_shell_tight_subset G hd p hp 30 q30.le I sub 5 (by omega) rows
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have dec : I ∪ B = A := Finset.union_sdiff_of_subset sub
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have cb : B.card = 9 := by have h := Finset.card_union_of_disjoint dj; rw [dec] at h; omega
  let N := fun w => A.filter (Gᶜ.Adj w)
  have ns (w : V) (wb : w ∈ B) : N w ⊆ I := by
    intro z hz
    obtain ⟨za,m⟩ := Finset.mem_filter.mp hz
    by_contra no
    exact ((SimpleGraph.compl_adj G w z).mp m).2 (cl wb (Finset.mem_sdiff.mpr ⟨za,no⟩) m.ne)
  have profile (w : V) (wb : w ∈ B) : (N w).card = 0 ∨ N w = {x,y} := by
    have sz := Finset.card_le_card (ns w wb)
    have pw := (SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp wb).1
    have wa := (Finset.mem_sdiff.mp wb).1
    have low : (N w).card ≤ 2 := by
      by_contra! three
      exact no ⟨w,wa,reg w wb,three,by change (N w).card ≤ 10; omega⟩
    by_cases zero : (N w).card = 0
    · exact Or.inl zero
    right
    have row := cover_shell_row_identity G p w pw hp (hd w)
    rw [reg w wb,Nat.sub_self,Nat.add_zero] at row
    change t w = (N w).card at row
    obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
    have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
    have out (z : V) (za : z ∈ A) : z ∉ C := fun h =>
      ((SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp h)).2
        ((SimpleGraph.mem_neighborFinset G p z).mp za)
    have pair (u : V) (hu : u ∈ N w) : 13 ≤ t w + t u :=
      (cover_h13_EDGE13 G hv ha p hp he w u (Finset.mem_filter.mp hu).2.ne
        ((SimpleGraph.compl_adj G w u).mp (Finset.mem_filter.mp hu).2).2
        (out _ wa) (out _ (Finset.mem_filter.mp hu).1)).trans (Finset.card_union_le _ _)
    apply Finset.eq_of_subset_of_card_le
    · intro u hu
      have ua := (Finset.mem_filter.mp hu).1
      have := cap u ua
      have := pair u hu
      simpa only [Finset.mem_insert,Finset.mem_singleton] using only u ua (by omega)
    · rw [Finset.card_pair ne]
      obtain ⟨u,hu⟩ := Finset.card_pos.mp (Nat.pos_of_ne_zero zero)
      have := pair u hu
      have := cap u (Finset.mem_filter.mp hu).1
      omega
  have eb := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr cl)
  rw [adjCount_self] at eb
  have total : adjCount Gᶜ B I = ∑ w ∈ B, (N w).card := by
    rw [adjCount_eq_sum_filter]
    apply Finset.sum_congr rfl
    intro w wb
    apply congrArg Finset.card
    ext u
    simp only [Finset.mem_filter,N]
    constructor
    · intro h; exact ⟨sub h.1,h.2⟩
    · intro h; exact ⟨ns w wb (Finset.mem_filter.mpr h),h.2⟩
  have split := core_edge_count_union Gᶜ I B dj
  rw [dec,ei,adjCount_symm,total] at split
  have floor := cover_shell_missing_edges_ge_22 G ha p hp
  change 22 ≤ coreInducedEdgeCount Gᶜ A at floor
  have active (w : V) (wb : w ∈ B) : N w = {x,y} := by
    rcases profile w wb with zero|eq
    · have upper := Finset.sum_le_sum (s := B.erase w) (f := fun u => (N u).card) (g := fun _ => 2)
        (fun u hu => by
          rcases profile u (Finset.mem_of_mem_erase hu) with h|h
          · omega
          · rw [h,Finset.card_pair ne])
      simp only [Finset.sum_const,smul_eq_mul,Finset.card_erase_of_mem wb,cb] at upper
      have := Finset.sum_erase_add B (fun u => (N u).card) wb
      omega
    · exact eq
  exact ⟨x,xa,y,ya,ne,tx,ty,I,sub,xi,yi,ci,ei,cb,fun w wb => ⟨reg w wb,active w wb⟩⟩


theorem cover_408_q30_family_II (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (no : ¬ ∃ w ∈ G.neighborFinset p, G.degree w = 13 ∧
      3 ≤ ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ∧
      ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ≤ 10) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    ∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ G.Adj x y ∧
      ∃ U ⊆ A, Disjoint ({x,y} : Finset V) U ∧ U.card = 2 ∧
      (∀ h ∈ ({x,y} : Finset V), G.degree h = 13 ∧ (C.filter (G.Adj h)).card = 11 ∧
        A.filter (Gᶜ.Adj h) = A \ {x,y}) ∧
      (∀ z ∈ U, 13 < G.degree z ∧ A.filter (Gᶜ.Adj z) = ({x,y} ∪ U).erase z) ∧
      (∑ z ∈ U, (G.degree z - 13)) = 7 ∧
      (A \ ({x,y} ∪ U)).card = 9 ∧
      ∀ z ∈ A \ ({x,y} ∪ U), G.degree z = 13 ∧ A.filter (Gᶜ.Adj z) = {x,y} := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let N := fun w => A.filter (Gᶜ.Adj w)
  let t := fun w => (C.filter (G.Adj w)).card
  obtain ⟨x,xa,y,ya,ne,tx,ty,I,sub,xi,yi,ci,ei,cb,active⟩ :=
    cover_408_q30_nine_common_lows G hv ha hd energy p hp q30 no
  let H : Finset V := {x,y}
  let U := I \ H
  let B := A \ I
  have hs : H ⊆ I := by
    intro z hz
    simp only [H,Finset.mem_insert,Finset.mem_singleton] at hz
    rcases hz with rfl|rfl <;> assumption
  have ch : H.card = 2 := Finset.card_pair ne
  have cu : U.card = 2 := by have := Finset.card_sdiff_add_card_eq_card hs; dsimp only [U]; omega
  have dHU : Disjoint H U := Finset.disjoint_sdiff
  have splitI : H ∪ U = I := Finset.union_sdiff_of_subset hs
  have dj : Disjoint I B := Finset.disjoint_sdiff
  have dec : I ∪ B = A := Finset.union_sdiff_of_subset sub
  have hi (h : V) (hh : h ∈ H) : t h = 11 := by
    simp only [H,Finset.mem_insert,Finset.mem_singleton] at hh
    rcases hh with rfl|rfl <;> assumption
  have hub (h : V) (hh : h ∈ H) : G.degree h = 13 ∧ (N h).card = 11 ∧
      G.IsIndepSet ((I.erase h : Finset V) : Set V) := by
    have hi' := hs hh
    have ha' := sub hi'
    have toB : B.filter (Gᶜ.Adj h) = B := Finset.filter_eq_self.mpr (by
      intro w wb
      have m : h ∈ N w := by change h ∈ A.filter (Gᶜ.Adj w); rw [(active w wb).2]; exact hh
      exact (Finset.mem_filter.mp m).2.symm)
    have row := cover_shell_row_identity G p h ((SimpleGraph.mem_neighborFinset G p h).mp ha') hp (hd h)
    change t h = (N h).card + _ at row
    have recI : {h} ∪ I.erase h = I := by rw [Finset.singleton_union]; exact Finset.insert_erase hi'
    have er := core_induced_edges_le_choose Gᶜ (I.erase h)
    rw [Finset.card_erase_of_mem hi',ci] at er
    have single := core_induced_edges_le_choose Gᶜ ({h} : Finset V)
    rw [Finset.card_singleton] at single
    have compatible (U : Finset V) : adjCount Gᶜ {h} U = (U.filter (Gᶜ.Adj h)).card := by
      rw [adjCount_eq_sum_filter,Finset.sum_singleton]
      all_goals apply congrArg Finset.card <;> ext u <;> simp
    have cut' := adjCount_union_right Gᶜ {h} I B dj
    rw [dec,compatible,compatible,compatible,toB,cb] at cut'
    have inner : (I.erase h).filter (Gᶜ.Adj h) ⊆ I.filter (Gᶜ.Adj h) := fun u hu =>
      Finset.mem_filter.mpr ⟨Finset.mem_of_mem_erase (Finset.mem_filter.mp hu).1,(Finset.mem_filter.mp hu).2⟩
    have bound := Finset.card_le_card inner
    have ix' := core_edge_count_union Gᶜ {h} (I.erase h)
      (Finset.disjoint_singleton_left.mpr (Finset.notMem_erase _ _))
    rw [recI,ei,compatible] at ix'
    change (A.filter (Gᶜ.Adj h)).card = _ at cut'
    dsimp only [N] at row
    norm_num [Nat.choose_two_right] at single er
    have wt := hi h hh
    have floor := hd h
    have innerMax : coreInducedEdgeCount Gᶜ (I.erase h) = 3 := by omega
    have ec := core_induced_compl_edge_count G (I.erase h)
    rw [Finset.card_erase_of_mem hi',ci,innerMax] at ec
    norm_num [Nat.choose_two_right] at ec
    have e : coreInducedEdgeCount (Gᶜ)ᶜ (I.erase h) = 0 := by rw [compl_compl]; omega
    exact ⟨by omega,by change (A.filter (Gᶜ.Adj h)).card = 11; omega,
      (SimpleGraph.isClique_compl G).mp (cover_zero_missing_clique Gᶜ _ e)⟩
  have xh : x ∈ H := by simp [H]
  have yh : y ∈ H := by simp [H]
  have only (a b : V) (ai : a ∈ I) (bi : b ∈ I) (e : G.Adj a b) : a ∈ H ∧ b ∈ H := by
    have hits (h : V) (hh : h ∈ H) : a = h ∨ b = h := by
      by_contra! hn
      exact (hub h hh).2.2 (Finset.mem_erase.mpr ⟨hn.1,ai⟩) (Finset.mem_erase.mpr ⟨hn.2,bi⟩) e.ne e
    rcases hits x xh with ax|bx <;> rcases hits y yh with ay|by'
    · exact (ne (ax.symm.trans ay)).elim
    · exact ⟨ax.symm ▸ xh,by'.symm ▸ yh⟩
    · exact ⟨ay.symm ▸ yh,bx.symm ▸ xh⟩
    · exact (ne (bx.symm.trans by')).elim
  have xy : G.Adj x y := by
    by_contra missing
    have ind : G.IsIndepSet (I : Set V) := by
      intro a ai b bi ab e
      obtain ⟨ah,bh⟩ := only a b ai bi e
      simp only [H,Finset.mem_insert,Finset.mem_singleton] at ah bh
      rcases ah with rfl|rfl <;> rcases bh with rfl|rfl <;> first | contradiction | exact missing e | exact missing e.symm
    have ec := adjCount_independent_zero G I ind
    rw [adjCount_self] at ec
    have total := core_induced_compl_edge_count G I
    rw [ei,ci] at total
    norm_num [Nat.choose_two_right] at total
    omega
  have hrow (h : V) (hh : h ∈ H) : N h = A \ H := by
    apply Finset.eq_of_subset_of_card_le
    · intro w hw
      obtain ⟨wa,m⟩ := Finset.mem_filter.mp hw
      refine Finset.mem_sdiff.mpr ⟨wa,?_⟩
      intro wh
      have e := ((SimpleGraph.compl_adj G h w).mp m).2
      have hn := m.ne
      simp only [H,Finset.mem_insert,Finset.mem_singleton] at hh wh
      rcases hh with rfl|rfl <;> rcases wh with rfl|rfl <;> first | contradiction | exact e xy | exact e xy.symm
    · have hsA := hs.trans sub
      have sz := Finset.card_sdiff_add_card_eq_card hsA
      have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
      change (A \ H).card + H.card = A.card at sz
      rw [ch,ca] at sz
      rw [(hub h hh).2.1]
      omega
  have urow (z : V) (zu : z ∈ U) : N z = I.erase z := by
    obtain ⟨zi,zh⟩ := Finset.mem_sdiff.mp zu
    ext w
    constructor
    · intro hw
      obtain ⟨wa,m⟩ := Finset.mem_filter.mp hw
      refine Finset.mem_erase.mpr ⟨m.ne.symm,?_⟩
      by_contra wi
      have e : z ∈ N w := Finset.mem_filter.mpr ⟨sub zi,m.symm⟩
      change z ∈ A.filter (Gᶜ.Adj w) at e
      rw [(active w (Finset.mem_sdiff.mpr ⟨wa,wi⟩)).2] at e
      exact zh e
    · intro hw
      obtain ⟨wn,wi⟩ := Finset.mem_erase.mp hw
      exact Finset.mem_filter.mpr ⟨sub wi,(SimpleGraph.compl_adj G z w).mpr
        ⟨wn.symm,fun e => zh (only z w zi wi e).1⟩⟩
  have udeg (z : V) (zu : z ∈ U) : 13 < G.degree z := by
    have zi := (Finset.mem_sdiff.mp zu).1
    have n := congrArg Finset.card (urow z zu)
    rw [Finset.card_erase_of_mem zi,ci] at n
    by_contra! small
    exact no ⟨z,sub zi,le_antisymm small (hd z),by change 3 ≤ (N z).card; omega,
      by change (N z).card ≤ 10; omega⟩
  have zeroB := Finset.sum_eq_zero (s := B) (f := fun z => G.degree z - 13)
    (fun z hz => by rw [(active z hz).1,Nat.sub_self])
  have zeroH := Finset.sum_eq_zero (s := H) (f := fun z => G.degree z - 13)
    (fun z hz => by rw [(hub z hz).1,Nat.sub_self])
  have cnt : adjCount Gᶜ B I = 18 := by
    rw [adjCount_eq_sum_filter]
    calc
      _ = ∑ _w ∈ B, 2 := by
        apply Finset.sum_congr rfl
        intro w wb
        have same : I.filter (Gᶜ.Adj w) = H := by
          ext z
          constructor
          · intro hz
            obtain ⟨zi,m⟩ := Finset.mem_filter.mp hz
            have h : z ∈ A.filter (Gᶜ.Adj w) := Finset.mem_filter.mpr ⟨sub zi,m⟩
            rwa [(active w wb).2] at h
          · intro hz
            have h : z ∈ A.filter (Gᶜ.Adj w) := by rw [(active w wb).2]; exact hz
            exact Finset.mem_filter.mpr ⟨hs hz,(Finset.mem_filter.mp h).2⟩
        trans (I.filter (Gᶜ.Adj w)).card
        · apply congrArg Finset.card; ext z; simp
        · rw [same,ch]
      _ = 18 := by simp [show B.card = 9 from cb]
  have indepB : G.IsClique (B : Set V) := by
    intro w wb z zb wz
    by_contra miss
    have h : z ∈ A.filter (Gᶜ.Adj w) := Finset.mem_filter.mpr
      ⟨(Finset.mem_sdiff.mp zb).1,(SimpleGraph.compl_adj G w z).mpr ⟨wz,miss⟩⟩
    rw [(active w wb).2] at h
    exact (Finset.mem_sdiff.mp zb).2 (hs h)
  have eb := adjCount_independent_zero Gᶜ B ((SimpleGraph.isIndepSet_compl G).mpr indepB)
  rw [adjCount_self] at eb
  have part := core_edge_count_union Gᶜ I B dj
  rw [dec,ei,adjCount_symm,cnt] at part
  have q := q30
  have me : (G.induce (A : Set V))ᶜ.edgeFinset.card = coreInducedEdgeCount Gᶜ A := by
    simp only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard,core_induce_compl]
  rw [me] at q
  change coreInducedEdgeCount Gᶜ A + (∑ w ∈ A, (G.degree w - 13)) = 30 at q
  have ledger : (∑ w ∈ A, (G.degree w - 13)) = ∑ w ∈ U, (G.degree w - 13) := by
    calc
      _ = (∑ w ∈ I, (G.degree w - 13)) + ∑ w ∈ B, (G.degree w - 13) := by
        rw [← Finset.sum_union dj,dec]
      _ = ∑ w ∈ U, (G.degree w - 13) := by rw [zeroB,Nat.add_zero,← splitI,Finset.sum_union dHU,zeroH,Nat.zero_add]
  rw [ledger] at q
  refine ⟨x,xa,y,ya,ne,xy,U,(fun z hz => sub (Finset.mem_sdiff.mp hz).1),dHU,cu,?_,?_,?_,?_,?_⟩
  · exact fun h hh => ⟨(hub h hh).1,hi h hh,hrow h hh⟩
  · intro z zu
    exact ⟨udeg z zu,by change N z = (H ∪ U).erase z; rw [splitI,urow z zu]⟩
  · omega
  · change (A \ (H ∪ U)).card = 9
    rwa [splitI]
  · intro z hz
    change z ∈ A \ (H ∪ U) at hz
    rw [splitI] at hz
    exact active z hz


theorem cover_408_q30_shell_classification (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ z, 13 ≤ G.degree z) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13) (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    (∃ y ∈ A, G.degree y = 13 ∧
      let S := Gᶜ.neighborFinset y \ C
      let B := A \ S
      ∃ F ⊆ B, G.IsClique (S : Set V) ∧ G.IsClique (B : Set V) ∧
        (∀ w ∈ B, G.degree w = 13 ∧ ∀ u ∈ S, Gᶜ.Adj w u ↔ w ∈ F) ∧
        coreInducedEdgeCount Gᶜ A = F.card * S.card ∧
        ((S.card = 3 ∧ 8 ≤ F.card ∧ F.card ≤ 10) ∨ (S.card = 10 ∧ F = B ∧ F.card = 3))) ∨
    ∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ G.Adj x y ∧
      ∃ U ⊆ A, Disjoint ({x,y} : Finset V) U ∧ U.card = 2 ∧
      (∀ h ∈ ({x,y} : Finset V), G.degree h = 13 ∧ (C.filter (G.Adj h)).card = 11 ∧
        A.filter (Gᶜ.Adj h) = A \ {x,y}) ∧
      (∀ z ∈ U, 13 < G.degree z ∧ A.filter (Gᶜ.Adj z) = ({x,y} ∪ U).erase z) ∧
      (∑ z ∈ U, (G.degree z - 13)) = 7 ∧
      (A \ ({x,y} ∪ U)).card = 9 ∧
      ∀ z ∈ A \ ({x,y} ∪ U), G.degree z = 13 ∧ A.filter (Gᶜ.Adj z) = {x,y} := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  by_cases mid : ∃ w ∈ A, G.degree w = 13 ∧
    3 ≤ (A.filter (Gᶜ.Adj w)).card ∧ (A.filter (Gᶜ.Adj w)).card ≤ 10
  · obtain ⟨y,ya,hy,lo,hi⟩ := mid
    have py := (SimpleGraph.mem_neighborFinset G p y).mp ya
    have swap := (cover_repivot_sets G p y py).1
    obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
    have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
    have upper := (cover_h13_pivot_charge_upper G hv ha hd y hy).2 energy
    have bound := (cover_middle_degree_promotes G hv ha hd p y py hp hy he).2
    rw [swap] at bound
    have cs : (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card = 3 ∨
        (Gᶜ.neighborFinset y \ Gᶜ.neighborFinset p).card = 10 := by
      rw [swap]
      change (A.filter (Gᶜ.Adj y)).card = 3 ∨ (A.filter (Gᶜ.Adj y)).card = 10
      by_contra! hn
      have h := bound ⟨by change 4 ≤ (A.filter (Gᶜ.Adj y)).card; omega,
        by change (A.filter (Gᶜ.Adj y)).card ≤ 9; omega⟩
      omega
    exact Or.inl ⟨y,ya,hy,cover_408_middle_family_I G hv ha hd energy p y py hp hy he cs⟩
  · exact Or.inr (cover_408_q30_family_II G hv ha hd energy p hp q30 mid)


theorem cover_408_family_II_pair_exchange (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p y : V) (hp : G.degree p = 13) (hy : G.degree y = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    let C := Gᶜ.neighborFinset p
    let Y := Gᶜ.neighborFinset y
    let S := Y \ C
    let R := C \ Y
    S.card = 2 → adjCount G S C ≤ 22 →
      ((G.induce (G.neighborFinset y : Set V))ᶜ.edgeFinset.card +
        (∑ w ∈ G.neighborFinset y, (G.degree w - 13)) = 30) ∧
      coreInducedEdgeCount G Y = 287 ∧ G.IsClique (R : Set V) ∧ G.IsClique (S : Set V) ∧
        adjCount G S R = 0 ∧ adjCount G R C = 24 := by
  classical
  let C := Gᶜ.neighborFinset p
  let Y := Gᶜ.neighborFinset y
  let S := Y \ C
  let R := C \ Y
  dsimp only
  intro cs cap
  change S.card = 2 at cs
  change adjCount G S C ≤ 22 at cap
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have oldCore : coreInducedEdgeCount G C ≤ 288 := by
    change coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288
    omega
  have cr : R.card = 2 := (cover_repivot_equal_exchange G p y (hp.trans hy.symm)).symm.trans cs
  have point (w : V) (wr : w ∈ R) : 12 ≤ (C.filter (G.Adj w)).card := by
    have wc := (Finset.mem_sdiff.mp wr).1
    have low := cover_h13_core_288_min_degree G hv ha p hp oldCore ⟨w,wc⟩
    have eqn := degree_induce_eq_filter G C ⟨w,wc⟩
    simp only [← SimpleGraph.ncard_neighborSet] at eqn low
    rw [eqn] at low
    convert low using 1 <;> congr 1 <;> ext v <;> simp
  have total := Finset.sum_le_sum point
  rw [← adjCount_eq_sum_filter] at total
  simp only [Finset.sum_const,smul_eq_mul,cr] at total
  let qy := (G.induce (G.neighborFinset y : Set V))ᶜ.edgeFinset.card +
      ∑ w ∈ G.neighborFinset y, (G.degree w - 13)
  have bal := cover_repivot_charge_identity G hv ha hd p y hp hy
  change qy + adjCount G S Y + coreInducedEdgeCount Gᶜ S =
    ((G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card + (∑ w ∈ G.neighborFinset p, (G.degree w - 13))) + adjCount G R C + coreInducedEdgeCount Gᶜ R at bal
  rw [q30] at bal
  have ledger := cover_inserted_degree_ledger G C Y
  change adjCount G S Y + adjCount G S R + 2 * coreInducedEdgeCount Gᶜ S =
    adjCount G S C + 2 * S.card.choose 2 at ledger
  rw [cs] at ledger
  norm_num [Nat.choose_two_right] at ledger
  have upper : qy ≤ 30 := (cover_h13_pivot_charge_upper G hv ha hd y hy).2 energy
  obtain ⟨_,_,newLedger⟩ := cover_h13_pivot_floor_ledger G hv ha hd y hy
  change G.edgeFinset.card = 91 + qy + coreInducedEdgeCount G Y at newLedger
  exact ⟨by change qy = 30; omega,by change coreInducedEdgeCount G Y = 287; omega,
    cover_zero_missing_clique G R (by omega),cover_zero_missing_clique G S (by omega),
    by change adjCount G S R = 0; omega,by change adjCount G R C = 24; omega⟩


/-- Two nonadjacent decorated neighbors force the second family at a maximal pivot. -/
theorem cover_408_decorated_pair_no_middle (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30)
    (a b : V) (pa : G.Adj p a) (pb : G.Adj p b) (ab : Gᶜ.Adj a b)
    (ga : 13 < G.degree a) (gb : 13 < G.degree b) :
    ¬ ∃ w ∈ G.neighborFinset p, G.degree w = 13 ∧
      3 ≤ ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ∧
      ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ≤ 10 := by
  classical
  rintro ⟨w,wa,hw,lo,hi⟩
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let S := Gᶜ.neighborFinset w \ C
  have pw := (SimpleGraph.mem_neighborFinset G p w).mp wa
  have swap := (cover_repivot_sets G p w pw).1
  obtain ⟨_,_,led⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
  have cap := (cover_h13_pivot_charge_upper G hv ha hd w hw).2 energy
  have bound := (cover_middle_degree_promotes G hv ha hd p w pw hp hw he).2
  have sz : S.card = (A.filter (Gᶜ.Adj w)).card := congrArg Finset.card swap
  change 3 ≤ (A.filter (Gᶜ.Adj w)).card at lo
  change (A.filter (Gᶜ.Adj w)).card ≤ 10 at hi
  have cs : S.card = 3 ∨ S.card = 10 := by
    by_contra! h
    have q := bound ⟨by change 4 ≤ S.card; omega,by change S.card ≤ 9; omega⟩
    omega
  obtain ⟨_,_,cl,_,reg,_⟩ := cover_408_middle_family_I G hv ha hd energy p w pw hp hw he cs
  have mem (z : V) (pz : G.Adj p z) (gz : 13 < G.degree z) : z ∈ S := by
    by_contra n
    have h := (reg z (Finset.mem_sdiff.mpr ⟨(SimpleGraph.mem_neighborFinset G p z).mpr pz,n⟩)).1
    omega
  exact ((SimpleGraph.compl_adj G a b).mp ab).2 (cl (mem a pa ga) (mem b pb gb) ab.ne)


/-- Private regular neighbors of distinct pivots form an independent transversal
when the cores of the pivots have certified minimum degree twelve. -/
theorem cover_private_regular_transversal (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (K : Finset V)
    (cl : G.IsClique (K : Set V))
    (cores : ∀ v ∈ K, G.degree v = 13 ∧ coreInducedEdgeCount G (Gᶜ.neighborFinset v) ≤ 288)
    (privateRow : ∀ v ∈ K, ∃ z ∉ K, G.degree z = 13 ∧ G.Adj v z ∧
      ∀ w ∈ K, w ≠ v → ¬G.Adj w z) : K.card ≤ 5 := by
  classical
  choose f outside degree attached unique using fun (v : K) => privateRow v v.property
  have inj : Function.Injective f := by
    intro v w eqn
    by_contra ne
    have diff : (w : V) ≠ v := fun h => ne (Subtype.ext h.symm)
    exact unique v w w.property diff (eqn.symm ▸ attached w)
  let J := Finset.univ.image f
  have cj : J.card = K.card := by
    rw [Finset.card_image_of_injective _ inj,Finset.card_univ,Fintype.card_coe]
  rw [← cj]
  apply ha.1 J
  intro a af b bf ab edge
  obtain ⟨v,_,rfl⟩ := Finset.mem_image.mp af
  obtain ⟨w,_,rfl⟩ := Finset.mem_image.mp bf
  have ne : (w : V) ≠ v := fun h => ab (congrArg f (Subtype.ext h.symm))
  let C := Gᶜ.neighborFinset (w : V)
  have fc : f v ∈ C := (SimpleGraph.mem_neighborFinset Gᶜ w _).mpr
    ((SimpleGraph.compl_adj G _ _).mpr ⟨fun h => outside v (h ▸ w.property),unique v w w.property ne⟩)
  have low := cover_h13_core_288_min_degree G hv ha w (cores w w.property).1 (cores w w.property).2 ⟨f v,fc⟩
  have eqn := degree_induce_eq_filter G C ⟨f v,fc⟩
  simp only [← SimpleGraph.ncard_neighborSet] at low eqn
  rw [eqn] at low
  let X := C.filter (G.Adj (f v))
  have floor : 12 ≤ X.card := by convert low using 1 <;> congr 1 <;> ext z <;> simp [X]
  have missing (u : V) (wu : G.Adj w u) : u ∉ C := fun h =>
    ((SimpleGraph.compl_adj G w u).mp ((SimpleGraph.mem_neighborFinset Gᶜ w u).mp h)).2 wu
  have vx : (v : V) ∉ X := fun h => missing v (cl w.property v.property ne) (Finset.mem_filter.mp h).1
  have wx : f w ∉ X := fun h => missing (f w) (attached w) (Finset.mem_filter.mp h).1
  have vf : (v : V) ≠ f w := fun h => outside w (h ▸ v.property)
  have sub : insert (v : V) (insert (f w) X) ⊆ G.neighborFinset (f v) := by
    apply Finset.insert_subset ((SimpleGraph.mem_neighborFinset G _ _).mpr (attached v).symm)
    apply Finset.insert_subset ((SimpleGraph.mem_neighborFinset G _ _).mpr edge)
    intro z hz
    exact (SimpleGraph.mem_neighborFinset G _ _).mpr (Finset.mem_filter.mp hz).2
  have budget := Finset.card_le_card sub
  rw [Finset.card_insert_of_notMem (fun h => (Finset.mem_insert.mp h).elim vf vx),
    Finset.card_insert_of_notMem wx,SimpleGraph.card_neighborFinset_eq_degree,degree] at budget
  omega


theorem cover_408_decorated_common_neighbors_bound (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (a b : V) (ab : Gᶜ.Adj a b) (ga : 13 < G.degree a) (gb : 13 < G.degree b)
    (K : Finset V) (cl : G.IsClique (K : Set V))
    (pivots : ∀ v ∈ K, G.degree v = 13 ∧ G.Adj v a ∧ G.Adj v b ∧
      (G.induce (G.neighborFinset v : Set V))ᶜ.edgeFinset.card +
        (∑ w ∈ G.neighborFinset v, (G.degree w - 13)) = 30) : K.card ≤ 5 := by
  classical
  apply cover_private_regular_transversal G hv ha K cl
  · intro v vk
    obtain ⟨reg,_,_,q⟩ := pivots v vk
    obtain ⟨_,_,led⟩ := cover_h13_pivot_floor_ledger G hv ha hd v reg
    exact ⟨reg,by omega⟩
  intro v vk
  obtain ⟨reg,va,vb,q⟩ := pivots v vk
  have no := cover_408_decorated_pair_no_middle G hv ha hd energy v reg q a b va vb ab ga gb
  obtain ⟨x,xa,y,ya,ne,_,U,us,dj,cu,hubs,decs,_,_,lows⟩ :=
    cover_408_q30_family_II G hv ha hd energy v reg q no
  let H : Finset V := {x,y}
  have xh : x ∈ H := by simp [H]
  have aa := (SimpleGraph.mem_neighborFinset G v a).mpr va
  have ah : a ∉ H := fun h => (Nat.ne_of_gt ga) (hubs a h).1
  have miss (h : V) (hh : h ∈ H) : ¬ G.Adj h a := by
    have m : a ∈ (G.neighborFinset v).filter (Gᶜ.Adj h) := by
      rw [(hubs h hh).2.2]
      exact Finset.mem_sdiff.mpr ⟨aa,ah⟩
    exact ((SimpleGraph.compl_adj G h a).mp (Finset.mem_filter.mp m).2).2
  have free (w : V) (wk : w ∈ K) : w ∉ H := fun wh => miss w wh (pivots w wk).2.1
  refine ⟨x,fun xk => free x xk xh,(hubs x xh).1,(SimpleGraph.mem_neighborFinset G v x).mp xa,?_⟩
  intro w wk wv
  have wa := (SimpleGraph.mem_neighborFinset G v w).mpr (cl vk wk wv.symm)
  have m : w ∈ (G.neighborFinset v).filter (Gᶜ.Adj x) := by
    rw [(hubs x xh).2.2]
    exact Finset.mem_sdiff.mpr ⟨wa,free w wk⟩
  exact fun e => ((SimpleGraph.compl_adj G x w).mp (Finset.mem_filter.mp m).2).2 e.symm


/-- Section 12. A regular charge-thirty pivot cannot realize the no-middle family. -/
theorem cover_408_q30_has_middle (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    ∃ w ∈ G.neighborFinset p, G.degree w = 13 ∧
      3 ≤ ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ∧
      ((G.neighborFinset p).filter (Gᶜ.Adj w)).card ≤ 10 := by
  classical
  by_contra no
  obtain ⟨x,xa,y,ya,ne,_,U,us,dj,cu,hubs,decs,_,cb,lows⟩ :=
    cover_408_q30_family_II G hv ha hd energy p hp q30 no
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  let H : Finset V := {x,y}
  let B := A \ (H ∪ U)
  obtain ⟨a,b,ab,ue⟩ := Finset.card_eq_two.mp cu
  have au : a ∈ U := by rw [ue]; simp
  have bu : b ∈ U := by rw [ue]; simp
  have ba : b ∈ A.filter (Gᶜ.Adj a) := by
    rw [(decs a au).2]
    exact Finset.mem_erase.mpr ⟨ab.symm,Finset.mem_union_right _ bu⟩
  have m := (Finset.mem_filter.mp ba).2
  have out (w : V) (wb : w ∈ B) : w ∈ A ∧ w ∉ H ∧ w ∉ U := by
    obtain ⟨wa,other⟩ := Finset.mem_sdiff.mp wb
    exact ⟨wa,fun h => other (Finset.mem_union_left _ h),fun h => other (Finset.mem_union_right _ h)⟩
  have sees (w : V) (wb : w ∈ B) (z : V) (za : z ∈ A) (zh : z ∉ H) (wz : w ≠ z) : G.Adj w z := by
    by_contra miss
    have zin : z ∈ A.filter (Gᶜ.Adj w) :=
      Finset.mem_filter.mpr ⟨za,(SimpleGraph.compl_adj G w z).mpr ⟨wz,miss⟩⟩
    rw [(lows w wb).2] at zin
    exact zh zin
  have bz (w : V) (wb : w ∈ B) (z : V) (zu : z ∈ U) : G.Adj w z :=
    sees w wb z (us zu) (fun h => Finset.disjoint_left.mp dj h zu)
      (fun e => (out w wb).2.2 (e.symm ▸ zu))
  have cl : G.IsClique (B : Set V) := fun w hw z hz wz => sees w hw z (out z hz).1 (out z hz).2.1 wz
  have pk : p ∉ B := fun h => ((SimpleGraph.mem_neighborFinset G p p).mp (out p h).1).ne rfl
  let K := insert p B
  have ck : K.card = 10 := by
    change B.card = 9 at cb
    change (insert p B).card = 10
    rw [Finset.card_insert_of_notMem pk,cb]
  have clique : G.IsClique (K : Set V) := by
    change G.IsClique ((insert p B : Finset V) : Set V)
    rw [Finset.coe_insert]
    exact cl.insert fun w wb _ => (SimpleGraph.mem_neighborFinset G p w).mp (out w wb).1
  have bound := cover_408_decorated_common_neighbors_bound G hv ha hd energy a b m (decs a au).1 (decs b bu).1 K clique
  apply (by decide : ¬ 10 ≤ 5)
  rw [← ck]
  apply bound
  intro w wk
  rcases Finset.mem_insert.mp wk with rfl|wb
  · exact ⟨hp,(SimpleGraph.mem_neighborFinset G _ a).mp (us au),(SimpleGraph.mem_neighborFinset G _ b).mp (us bu),q30⟩
  · have pw := (SimpleGraph.mem_neighborFinset G p w).mp (out w wb).1
    have swap : Gᶜ.neighborFinset w \ C = H := (cover_repivot_sets G p w pw).1.trans (lows w wb).2
    have total : adjCount G H C = 22 := by
      rw [adjCount_eq_sum_filter,Finset.sum_pair ne]
      have wx := (hubs x (by simp)).2.1
      have wy := (hubs y (by simp)).2.1
      change (C.filter (G.Adj x)).card + (C.filter (G.Adj y)).card = 22
      change (C.filter (G.Adj x)).card = 11 at wx
      change (C.filter (G.Adj y)).card = 11 at wy
      omega
    have ex := cover_408_family_II_pair_exchange G hv ha hd energy p w hp (lows w wb).1 q30
    dsimp only at ex
    have cs : (Gᶜ.neighborFinset w \ C).card = 2 := by rw [swap,Finset.card_pair ne]
    have cap : adjCount G (Gᶜ.neighborFinset w \ C) C ≤ 22 := by rw [swap,total]
    exact ⟨(lows w wb).1,bz w wb a au,bz w wb b bu,(ex cs cap).1⟩


theorem cover_408_q30_three_hubs (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    ∃ H ⊆ A, H.card = 3 ∧ G.IsClique (H : Set V) ∧ G.IsClique ((A \ H : Finset V) : Set V) ∧
      ∃ F ⊆ A \ H, 8 ≤ F.card ∧ F.card ≤ 10 ∧
      (∀ h ∈ H, (C.filter (G.Adj h)).card = 10) ∧
      (∀ z ∈ A \ H, G.degree z = 13 ∧ ∀ h ∈ H, Gᶜ.Adj z h ↔ z ∈ F) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  obtain ⟨y,ya,hy,lo,hi⟩ := cover_408_q30_has_middle G hv ha hd energy p hp q30
  have py := (SimpleGraph.mem_neighborFinset G p y).mp ya
  let S := Gᶜ.neighborFinset y \ C
  let B := A \ S
  have swap : S = A.filter (Gᶜ.Adj y) := (cover_repivot_sets G p y py).1
  have sub : S ⊆ A := by rw [swap]; exact Finset.filter_subset _ _
  obtain ⟨_,_,led⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
  have cap := (cover_h13_pivot_charge_upper G hv ha hd y hy).2 energy
  have bound := (cover_middle_degree_promotes G hv ha hd p y py hp hy he).2
  have cs : S.card = 3 ∨ S.card = 10 := by
    by_contra! n
    have d := congrArg Finset.card swap
    change 3 ≤ (A.filter (Gᶜ.Adj y)).card at lo
    change (A.filter (Gᶜ.Adj y)).card ≤ 10 at hi
    have h := bound ⟨by change 4 ≤ S.card; omega,by change S.card ≤ 9; omega⟩
    omega
  obtain ⟨F,fs,sc,bc,regular,_,cases'⟩ := cover_408_middle_family_I G hv ha hd energy p y py hp hy he cs
  have weight (w : V) (ws : w ∈ S) : (C.filter (G.Adj w)).card + S.card = 13 :=
    cover_408_inserted_row_weights G hv ha hd energy p y py hp hy he cs w ws
  rcases cases' with ⟨three,flo,fhi⟩|⟨ten,full,three⟩
  · change S.card = 3 at three
    refine ⟨S,sub,three,sc,bc,F,fs,flo,fhi,?_,regular⟩
    intro w hw
    change (C.filter (G.Adj w)).card = 10
    have eqn := weight w hw
    rw [three] at eqn
    omega
  · change F = B at full
    change S.card = 10 at ten
    have cb : B.card = 3 := full ▸ three
    have ba : B ⊆ A := Finset.sdiff_subset
    have rest : A \ B = S := by
      ext z
      simp only [B,Finset.mem_sdiff]
      constructor
      · rintro ⟨za,h⟩
        by_contra zs
        exact h ⟨za,zs⟩
      · intro zs
        exact ⟨sub zs,fun h => h.2 zs⟩
    have all (b : V) (bb : b ∈ B) (w : V) (ws : w ∈ S) : Gᶜ.Adj b w :=
      ((regular b bb).2 w ws).mpr (full.symm ▸ bb)
    refine ⟨B,ba,cb,bc,?_,S,?_,by omega,ten.le,?_,?_⟩
    · change G.IsClique ((A \ B : Finset V) : Set V)
      rwa [rest]
    · change S ⊆ A \ B
      rw [rest]
    · intro b bb
      have exactN : A.filter (Gᶜ.Adj b) = S := by
        ext w
        constructor
        · intro hw
          obtain ⟨wa,m⟩ := Finset.mem_filter.mp hw
          by_contra ws
          exact ((SimpleGraph.compl_adj G b w).mp m).2 (bc bb (Finset.mem_sdiff.mpr ⟨wa,ws⟩) m.ne)
        · intro ws
          exact Finset.mem_filter.mpr ⟨sub ws,all b bb w ws⟩
      have row := cover_shell_row_identity G p b ((SimpleGraph.mem_neighborFinset G p b).mp (ba bb)) hp (hd b)
      change (C.filter (G.Adj b)).card = (A.filter (Gᶜ.Adj b)).card + (G.degree b - 13) at row
      rw [exactN,ten,(regular b bb).1] at row
      exact row
    · intro w hw
      change w ∈ A \ B at hw
      rw [rest] at hw
      have inc : B ⊆ A.filter (Gᶜ.Adj w) := fun b bb => Finset.mem_filter.mpr ⟨ba bb,(all b bb w hw).symm⟩
      have size := Finset.card_le_card inc
      have wh := weight w hw
      have row := cover_shell_row_identity G p w ((SimpleGraph.mem_neighborFinset G p w).mp (sub hw)) hp (hd w)
      change (C.filter (G.Adj w)).card = (A.filter (Gᶜ.Adj w)).card + (G.degree w - 13) at row
      exact ⟨by have := hd w; omega,fun b bb => ⟨fun _ => hw,fun _ => (all b bb w hw).symm⟩⟩


/-- The three hubs are uniquely determined relative to any target eleven-clique through the pivot. -/
theorem cover_408_clique_row (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (K : Finset V) (ck : K.card = 11) (cl : G.IsClique (K : Set V))
    (p : V) (pk : p ∈ K) (hp : G.degree p = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    let A := G.neighborFinset p
    let T := A \ K
    T.card = 3 ∧ G.IsClique (T : Set V) ∧
      ∃ F ⊆ K.erase p, 8 ≤ F.card ∧ F.card ≤ 10 ∧
        (∀ h ∈ T, ((Gᶜ.neighborFinset p).filter (G.Adj h)).card = 10) ∧
        (∀ w ∈ K.erase p, G.degree w = 13 ∧ ∀ h ∈ T, Gᶜ.Adj w h ↔ w ∈ F) := by
  classical
  let A := G.neighborFinset p
  let T := A \ K
  obtain ⟨H,hs,ch,hc,_,F,fs,flo,fhi,wt,prof⟩ := cover_408_q30_three_hubs G hv ha hd energy p hp q30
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
      have e := ((prof w (fs wf)).2 h hh).mpr wf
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
  change G.IsClique (H : Set V) at hc
  change F ⊆ A \ H at fs
  rw [back] at fs
  rw [eqn] at hc wt
  refine ⟨ct,hc,F,fs,flo,fhi,wt,?_⟩
  intro w hw
  have mem : w ∈ A \ H := back.symm ▸ hw
  obtain ⟨deg,inc⟩ := prof w mem
  rw [eqn] at inc
  exact ⟨deg,inc⟩


/-- A charge-thirty pivot supplies a regular eleven-clique all of whose pivots have charge thirty. -/
theorem cover_408_q30_regular_views (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (p : V) (hp : G.degree p = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    ∃ K : Finset V, p ∈ K ∧ K.card = 11 ∧ G.IsClique (K : Set V) ∧
      ∀ w ∈ K, G.degree w = 13 ∧
        (G.induce (G.neighborFinset w : Set V))ᶜ.edgeFinset.card +
          (∑ z ∈ G.neighborFinset w, (G.degree z - 13)) = 30 := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  obtain ⟨H,hs,ch,hcl,lowcl,F,fs,_,_,_,prof⟩ := cover_408_q30_three_hubs G hv ha hd energy p hp q30
  let B := A \ H
  have sizes := Finset.card_sdiff_add_card_eq_card hs
  change B.card + H.card = A.card at sizes
  have ca : A.card = 13 := (SimpleGraph.card_neighborFinset_eq_degree G p).trans hp
  have pin : p ∉ B := fun h =>
    ((SimpleGraph.mem_neighborFinset G p p).mp (Finset.mem_sdiff.mp h).1).ne rfl
  refine ⟨insert p B,Finset.mem_insert_self _ _,by rw [Finset.card_insert_of_notMem pin]; omega,?_,?_⟩
  · rw [Finset.coe_insert]
    exact lowcl.insert fun w wb _ => (SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp wb).1
  intro w wk
  rcases Finset.mem_insert.mp wk with rfl|wb
  · exact ⟨hp,q30⟩
  have hw := (prof w wb).1
  have pw := (SimpleGraph.mem_neighborFinset G p w).mp (Finset.mem_sdiff.mp wb).1
  let Y := Gᶜ.neighborFinset w
  let S := Y \ C
  have swap : S = A.filter (Gᶜ.Adj w) := (cover_repivot_sets G p w pw).1
  have only (z : V) (zs : z ∈ S) : z ∈ H := by
    rw [swap] at zs
    obtain ⟨za,m⟩ := Finset.mem_filter.mp zs
    by_contra n
    exact ((SimpleGraph.compl_adj G w z).mp m).2 (lowcl wb (Finset.mem_sdiff.mpr ⟨za,n⟩) m.ne)
  obtain ⟨_,_,old⟩ := cover_h13_pivot_floor_ledger G hv ha hd p hp
  have he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288 := by omega
  refine ⟨hw,?_⟩
  by_cases wf : w ∈ F
  · have eqn : S = H := Finset.Subset.antisymm (fun z hz => only z hz) (by
      intro z zh
      rw [swap]
      exact Finset.mem_filter.mpr ⟨hs zh,((prof w wb).2 z zh).mpr wf⟩)
    exact (cover_408_repivot_equality G hv ha hd p w pw hp hw energy he (Or.inl
      (show S.card = 3 by rw [eqn,ch]))).1
  · have empty : S = ∅ := Finset.eq_empty_iff_forall_notMem.mpr (by
      intro z zs
      have zh := only z zs
      rw [swap] at zs
      exact wf (((prof w wb).2 z zh).mp (Finset.mem_filter.mp zs).2))
    have sc : S.card = 0 := by rw [empty]; rfl
    have same : S.card = (C \ Y).card := cover_repivot_equal_exchange G p w (hp.trans hw.symm)
    have eqn : Y = C := by
      apply Finset.Subset.antisymm
      · intro z zy
        by_contra n
        have mem : z ∈ S := Finset.mem_sdiff.mpr ⟨zy,n⟩
        simp [empty] at mem
      · intro z zc
        by_contra n
        have mem : z ∈ C \ Y := Finset.mem_sdiff.mpr ⟨zc,n⟩
        have h := Finset.card_pos.mpr ⟨z,mem⟩
        omega
    obtain ⟨_,_,newLedger⟩ := cover_h13_pivot_floor_ledger G hv ha hd w hw
    have count : coreInducedEdgeCount G (Gᶜ.neighborFinset w) =
        coreInducedEdgeCount G (Gᶜ.neighborFinset p) := congrArg (coreInducedEdgeCount G) eqn
    rw [count] at newLedger
    omega


/-- Extend an independent set by one avoiding vertex from each disjoint anticomplete row. -/
theorem cover_row_transversal_budget (G : SimpleGraph V) (ha : CoreAdmissible 5 G)
    (rows : Finset (Finset V)) (J : Finset V) (ind : G.IsIndepSet (J : Set V))
    (apart : ∀ T ∈ rows, ∀ U ∈ rows, T ≠ U → Disjoint T U ∧
      ∀ x ∈ T, ∀ y ∈ U, ¬G.Adj x y)
    (avoids : ∀ T ∈ rows, ∃ x ∈ T, x ∉ J ∧ ∀ y ∈ J, ¬G.Adj y x) :
    J.card + rows.card ≤ 5 := by
  classical
  choose f mem outside anti using fun (T : rows) => avoids T T.property
  have inj : Function.Injective f := by
    intro T U eqn
    by_contra ne
    have diff : (T : Finset V) ≠ U := fun h => ne (Subtype.ext h)
    exact Finset.disjoint_left.mp (apart T T.property U U.property diff).1 (mem T) (eqn.symm ▸ mem U)
  let W := Finset.univ.image f
  have cw : W.card = rows.card := by
    change (Finset.univ.image f).card = rows.card
    rw [Finset.card_image_of_injective _ inj,Finset.card_univ,Fintype.card_coe]
  have dj : Disjoint J W := Finset.disjoint_left.mpr (by
    intro x xj xw
    obtain ⟨T,_,rfl⟩ := Finset.mem_image.mp xw
    exact outside T xj)
  have full : G.IsIndepSet ((J ∪ W : Finset V) : Set V) := by
    intro x xh y yh ne e
    rcases Finset.mem_union.mp xh with xj|xw <;> rcases Finset.mem_union.mp yh with yj|yw
    · exact ind xj yj ne e
    · obtain ⟨T,_,rfl⟩ := Finset.mem_image.mp yw
      exact anti T x xj e
    · obtain ⟨T,_,rfl⟩ := Finset.mem_image.mp xw
      exact anti T y yj e.symm
    · obtain ⟨T,_,rfl⟩ := Finset.mem_image.mp xw
      obtain ⟨U,_,rfl⟩ := Finset.mem_image.mp yw
      have diff : (T : Finset V) ≠ U := fun h => ne (congrArg f (Subtype.ext h))
      exact (apart T T.property U U.property diff).2 _ (mem T) _ (mem U) e
  have bound := ha.1 _ full
  rwa [Finset.card_union_of_disjoint dj,cw] at bound


theorem cover_small_core_outside_budget (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (p : V) (hp : G.degree p = 13)
    (he : coreInducedEdgeCount G (Gᶜ.neighborFinset p) ≤ 288)
    (x : V) (xc : x ∈ Gᶜ.neighborFinset p) (Z : Finset V)
    (out : Disjoint Z (Gᶜ.neighborFinset p)) (sub : Z ⊆ G.neighborFinset x) :
    12 + Z.card ≤ G.degree x := by
  classical
  let C := Gᶜ.neighborFinset p
  let N := C.filter (G.Adj x)
  have low := cover_h13_core_288_min_degree G hv ha p hp he ⟨x,xc⟩
  have eqn := degree_induce_eq_filter G C ⟨x,xc⟩
  simp only [← SimpleGraph.ncard_neighborSet] at eqn low
  rw [eqn] at low
  have floor : 12 ≤ N.card := by convert low using 1 <;> congr 1 <;> ext z <;> simp [N]
  have ns : N ⊆ G.neighborFinset x := fun z hz => (SimpleGraph.mem_neighborFinset G x z).mpr (Finset.mem_filter.mp hz).2
  have dj : Disjoint Z N := out.mono_right (Finset.filter_subset _ _)
  have upper := Finset.card_le_card (Finset.union_subset sub ns)
  rw [Finset.card_union_of_disjoint dj,SimpleGraph.card_neighborFinset_eq_degree] at upper
  omega


/-- For one row triangle, all its vertices have the same owners in K and
the same degree, twelve plus the number of those owners. -/
theorem cover_408_row_owners (G : SimpleGraph V) (hv : Fintype.card V = 61)
    (ha : CoreAdmissible 5 G) (hd : ∀ w, 13 ≤ G.degree w) (energy : G.edgeFinset.card = 408)
    (K : Finset V) (ck : K.card = 11) (cl : G.IsClique (K : Set V))
    (p : V) (pk : p ∈ K) (hp : G.degree p = 13)
    (q30 : (G.induce (G.neighborFinset p : Set V))ᶜ.edgeFinset.card +
      (∑ w ∈ G.neighborFinset p, (G.degree w - 13)) = 30) :
    let T := G.neighborFinset p \ K
    ∃ O ⊆ K, p ∈ O ∧ O.card ≤ 3 ∧
      ∀ h ∈ T, K.filter (G.Adj h) = O ∧ G.degree h = 12 + O.card := by
  classical
  let A := G.neighborFinset p
  let T := A \ K
  obtain ⟨ct,tri,F,fs,flo,fhi,wt,reg⟩ := cover_408_clique_row G hv ha hd energy K ck cl p pk hp q30
  let O := K \ F
  have fk : F ⊆ K := fs.trans (Finset.erase_subset _ _)
  have oc := Finset.card_sdiff_add_card_eq_card fk
  change O.card + F.card = K.card at oc
  have owner : p ∈ O := Finset.mem_sdiff.mpr ⟨pk,fun pf => (Finset.mem_erase.mp (fs pf)).1 rfl⟩
  refine ⟨O,Finset.sdiff_subset,owner,by omega,?_⟩
  intro h ht
  obtain ⟨ha',hk⟩ := Finset.mem_sdiff.mp ht
  have ph := (SimpleGraph.mem_neighborFinset G p h).mp ha'
  have cut (z : V) (zk : z ∈ K) : G.Adj h z ↔ z ∉ F := by
    by_cases zp : z = p
    · subst z
      exact ⟨fun _ => (Finset.mem_sdiff.mp owner).2,fun _ => ph.symm⟩
    have miss := (reg z (Finset.mem_erase.mpr ⟨zp,zk⟩)).2 h ht
    constructor
    · exact fun e f => ((SimpleGraph.compl_adj G z h).mp (miss.mpr f)).2 e.symm
    · intro nf
      by_contra no
      exact nf (miss.mp ((SimpleGraph.compl_adj G z h).mpr ⟨fun e => hk (e ▸ zk),fun e => no e.symm⟩))
  have missing : A.filter (Gᶜ.Adj h) = F := by
    ext z
    constructor
    · intro hz
      obtain ⟨za,e⟩ := Finset.mem_filter.mp hz
      by_contra nf
      by_cases zk : z ∈ K
      · exact ((SimpleGraph.compl_adj G h z).mp e).2 ((cut z zk).mpr nf)
      · exact ((SimpleGraph.compl_adj G h z).mp e).2 (tri ht (Finset.mem_sdiff.mpr ⟨za,zk⟩) e.ne)
    · intro zf
      obtain ⟨zp,zk⟩ := Finset.mem_erase.mp (fs zf)
      exact Finset.mem_filter.mpr ⟨(SimpleGraph.mem_neighborFinset G p z).mpr (cl pk zk zp.symm),
        (((reg z (fs zf)).2 h ht).mpr zf).symm⟩
  constructor
  · ext z
    simp only [O,Finset.mem_filter,Finset.mem_sdiff]
    exact ⟨fun h' => ⟨h'.1,(cut z h'.1).mp h'.2⟩,fun h' => ⟨h'.1,(cut z h'.1).mpr h'.2⟩⟩
  · have row := cover_shell_row_identity G p h ph hp (hd h)
    change ((Gᶜ.neighborFinset p).filter (G.Adj h)).card =
      (A.filter (Gᶜ.Adj h)).card + (G.degree h - 13) at row
    rw [missing,wt h ht] at row
    have := hd h
    omega

end EG617
