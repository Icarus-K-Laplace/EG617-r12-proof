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

/-- Eleven neighbors of a pivot cannot form a clique under the size-11 bound. -/
theorem front_shell_missing_edge (G : SimpleGraph V) (cliques : CoreCliqueBound 11 G)
    (p : V) (I : Finset V) (sub : I ⊆ G.neighborFinset p) (ci : 11 ≤ I.card) :
    ∃ x ∈ I, ∃ y ∈ I, x ≠ y ∧ ¬G.Adj x y := by
  classical
  by_contra no
  have cl : G.IsClique (I : Set V) := by
    intro x hx y hy xy
    by_contra badly
    exact no ⟨x,hx,y,hy,xy,badly⟩
  have extended : G.IsClique (insert p (I : Set V)) :=
    cl.insert (fun x hx _ => (SimpleGraph.mem_neighborFinset G p x).mp (sub hx))
  have cap := cliques (insert p I) (by simpa only [Finset.coe_insert] using extended)
  have outside : p ∉ I := fun hp =>
    ((SimpleGraph.mem_neighborFinset G p p).mp (sub hp)).ne rfl
  rw [Finset.card_insert_of_notMem outside] at cap
  omega

/-- A twelve-vertex shell subset either has an independent triple in the
original graph or two disjoint missing pairs. No restriction on alpha is needed. -/
theorem front_shell_triangle_or_matching (G : SimpleGraph V) (cliques : CoreCliqueBound 11 G)
    (p : V) (B : Finset V) (cb : B.card = 12) (sub : B ⊆ G.neighborFinset p) :
    (∃ a ∈ B, ∃ b ∈ B, ∃ c ∈ B, a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
       ¬G.Adj a b ∧ ¬G.Adj b c ∧ ¬G.Adj a c) ∨
    ∃ a ∈ B, ∃ b ∈ B, ∃ c ∈ B, ∃ d ∈ B, a ≠ b ∧ c ≠ d ∧
       Disjoint ({a,b} : Finset V) {c,d} ∧ ¬G.Adj a b ∧ ¬G.Adj c d := by
  classical
  have edge (T : Finset V) (ts : T ⊆ B) (ct : 11 ≤ T.card) :=
    front_shell_missing_edge G cliques p T (ts.trans sub) ct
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


/-- Degree-sum lower bound in the minimum-pivot recurrence. -/
theorem front_minimum_degree_sum (G : SimpleGraph V) (p : V)
    (hd : ∀ v, G.degree p ≤ G.degree v) :
    Fintype.card V * G.degree p ≤ 2 * G.edgeFinset.card := by
  classical
  have sum := Finset.sum_le_sum (s := (Finset.univ : Finset V))
    (f := fun _ => G.degree p) (g := fun v => G.degree v) (fun v _ => hd v)
  simp only [Finset.sum_const, Finset.card_univ, smul_eq_mul] at sum
  rw [G.sum_degrees_eq_twice_card_edges] at sum
  simpa only [SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard] using sum

/-- In the triangle-free branch, two disjoint missing pairs pay two row
charges, and Mantel's four-vertex bound loses at most four. -/
theorem front_pivot_two_pair_mantel (G : SimpleGraph V) (p : V)
    (hd : ∀ z, G.degree p ≤ G.degree z) (I J : Finset V)
    (i2 : I.card = 2) (j2 : J.card = 2) (dis : Disjoint I J)
    (sub : I ∪ J ⊆ G.neighborFinset p)
    (cf : (Gᶜ.induce ((I ∪ J : Finset V) : Set V)).CliqueFree 3)
    (b : ℕ) (li : b ≤ adjCount G I (Gᶜ.neighborFinset p))
    (lj : b ≤ adjCount G J (Gᶜ.neighborFinset p)) :
    2 * b ≤ coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      (∑ z ∈ G.neighborFinset p, (G.degree z - G.degree p)) + 4 := by
  classical
  have ct : (I ∪ J).card = 4 := by rw [Finset.card_union_of_disjoint dis,i2,j2]
  have mantel := cf.card_edgeFinset_le
  rw [SimpleGraph.turanNumber_two] at mantel
  simp only [SimpleGraph.edgeFinset_card, Set.fintypeCard_eq_ncard, Set.ncard_coe_finset, ct] at mantel
  have arithmetic : (4 : ℕ) ^ 2 / 4 = 4 := by decide
  rw [arithmetic] at mantel
  have bound : coreInducedEdgeCount Gᶜ (I ∪ J) ≤ 4 := by
    simpa only [coreInducedEdgeCount,SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] using mantel
  have merge := adjCount_union_left G I J (Gᶜ.neighborFinset p) dis
  have led := cover_pivot_subset_charge G p rfl hd (I ∪ J) sub
  dsimp only at led
  omega


/-- Soundness of a candidate lower-bound table over actual induced subgraphs.
A none entry means impossibility, not a zero bound. -/
def FrontResidualTableSound (lower : ℕ → ℕ → Option ℕ) : Prop :=
  ∀ (c : EdgeColoring), ValidColoring c → ∀ (i : Color) (R : Finset Vertex) (a : ℕ),
    a ≤ 11 → CoreAdmissible a (inducedColorGraph c i R) →
    ∃ L : ℕ, lower a R.card = some L ∧ L ≤ colorEdgeCount c i R

/-- The arithmetic gate for the 144 ordinary outer stops. -/
def FrontOrdinaryStops (lower : ℕ → ℕ → Option ℕ) : Prop :=
  ∀ a n d j L : ℕ, d ≤ 11 → j ≤ 11 → a+j=11 → n+12*j+d=144 →
    lower a n = some L →
    (d=11 ∧ j=6) ∨ 870 < L+66*j+(d+1).choose 2

/-- The arithmetic gate for the extra regular branch. -/
def FrontRegularStop (lower : ℕ → ℕ → Option ℕ) : Prop :=
  ∀ L : ℕ, lower 11 132 = some L → 781 < L

/-- End-to-end wiring from an actually proved numerical certificate. The
three premises remain proof obligations; this is not the root theorem. -/
theorem front_R12_of_residual_table (lower : ℕ → ℕ → Option ℕ)
    (sound : FrontResidualTableSound lower)
    (ordinary : FrontOrdinaryStops lower) (regular : FrontRegularStop lower) :
    EG617R12Statement := by
  intro bad
  obtain ⟨c,hc⟩ := bad
  obtain ⟨i,R,a,adm,stop⟩ := front_coloring_residual c hc
  rcases stop with ⟨d,dl,j,jl,aj,size,e⟩ | ⟨aa,size,e⟩
  · obtain ⟨L,entry,lb⟩ := sound c hc i R a (by omega) adm
    rcases ordinary a R.card d j L dl jl aj size entry with ⟨hd,hj⟩ | over
    · have ca : a = 5 := by omega
      have cn : R.card = 61 := by omega
      have choose : (11+1 : ℕ).choose 2 = 66 := by decide
      rw [hd,hj,choose] at e
      have budget : colorEdgeCount c i R ≤ 408 := by omega
      exact contextual_T61_empty c hc i R cn (ca ▸ adm) budget
    · omega
  · obtain ⟨L,entry,lb⟩ := sound c hc i R a (by omega) adm
    rw [aa,size] at entry
    have impossible := regular L entry
    omega


theorem front_independent_two (G : SimpleGraph V) (x y : V) (miss : ¬G.Adj x y) :
    G.IsIndepSet (({x,y} : Finset V) : Set V) := by
  classical
  intro u hu v hv ne
  simp only [Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at hu hv
  rcases hu with rfl|rfl <;> rcases hv with rfl|rfl <;>
    first | contradiction | exact miss | exact fun e => miss e.symm

/-- One missing pair gives the baseline charge for every shell of size at least 11. -/
theorem front_recurrence_one_pair (G : SimpleGraph V) (a M : ℕ)
    (ha : CoreAdmissible a G) (p : V) (hd : ∀ z, G.degree p ≤ G.degree z)
    (hh : 11 ≤ G.degree p)
    (small : ∀ U : Finset V, CoreAdmissible (a-2) (G.induce (U : Set V)) → U.card ≤ M) :
    let b := (Gᶜ.neighborFinset p).card - M
    let q := coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
      ∑ z ∈ G.neighborFinset p, (G.degree z - G.degree p)
    b - 1 ≤ q := by
  classical
  let A := G.neighborFinset p
  have cardA : 11 ≤ A.card := by
    change 11 ≤ (G.neighborFinset p).card
    rwa [SimpleGraph.card_neighborFinset_eq_degree]
  obtain ⟨x,hx,y,hy,ne,miss⟩ := front_shell_missing_edge G ha.2.1 p A (fun _ h => h) cardA
  let I : Finset V := {x,y}
  have ci : I.card = 2 := Finset.card_pair ne
  have si : I ⊆ A := by
    intro u hu
    simp only [I,Finset.mem_insert,Finset.mem_singleton] at hu
    rcases hu with rfl|rfl <;> assumption
  have subBound (U : Finset V) : CoreAdmissible (a-I.card) (G.induce (U : Set V)) → U.card ≤ M := by
    rw [ci]
    exact small U
  have led := (front_pivot_constraints_of_induced_bound G a M ha p hd I si
    (front_independent_two G x y miss) subBound).1
  have tiny := core_induced_edges_le_choose Gᶜ I
  rw [ci] at tiny
  change coreInducedEdgeCount Gᶜ I ≤ 1 at tiny
  dsimp only
  omega

/-- For shell size >=12, the two channels used by the simplified recurrence.
The triangle channel keeps the enlarged-core hereditary cap; the other
channel uses two disjoint pairs and Mantel on their four endpoints. -/
theorem front_recurrence_triangle_split (G : SimpleGraph V) (a M₂ M₃ : ℕ)
    (ha : CoreAdmissible a G) (p : V) (hd : ∀ z, G.degree p ≤ G.degree z)
    (hh : 12 ≤ G.degree p)
    (small₂ : ∀ U : Finset V, CoreAdmissible (a-2) (G.induce (U : Set V)) → U.card ≤ M₂)
    (small₃ : ∀ U : Finset V, CoreAdmissible (a-3) (G.induce (U : Set V)) → U.card ≤ M₃) :
    let A := G.neighborFinset p
    let C := Gᶜ.neighborFinset p
    let q := coreInducedEdgeCount Gᶜ A + ∑ z ∈ A, (G.degree z - G.degree p)
    2 * (C.card - M₂ - 2) ≤ q ∨
      (3 ≤ a ∧ (C.card - M₃ - 3) ≤ q ∧
      coreInducedEdgeCount G C + (C.card - M₃) ≤ D (C.card + 3)) := by
  classical
  let A := G.neighborFinset p
  let C := Gᶜ.neighborFinset p
  by_cases tri : ∃ T : Finset V, T ⊆ A ∧ T.card = 3 ∧ G.IsIndepSet (T : Set V)
  · obtain ⟨T,ts,ct,ind⟩ := tri
    have bound (U : Finset V) : CoreAdmissible (a-T.card) (G.induce (U : Set V)) → U.card ≤ M₃ := by
      rw [ct]
      exact small₃ U
    obtain ⟨lb,cap⟩ := front_pivot_constraints_of_induced_bound G a M₃ ha p hd T ts ind bound
    have tiny := core_induced_edges_le_choose Gᶜ T
    rw [ct] at tiny cap
    change coreInducedEdgeCount Gᶜ T ≤ 3 at tiny
    dsimp only
    have minA : 3 ≤ a := by simpa only [ct] using ha.1 T ind
    exact Or.inr ⟨minA, by omega, by simpa only [Nat.add_comm] using cap⟩
  · have cardA : 12 ≤ A.card := by rw [SimpleGraph.card_neighborFinset_eq_degree]; exact hh
    obtain ⟨B,bs,bc⟩ := Finset.exists_subset_card_eq cardA
    rcases front_shell_triangle_or_matching G ha.2.1 p B bc bs with tr|mat
    · obtain ⟨x,hx,y,hy,z,hz,xy,yz,xz,mxy,myz,mxz⟩ := tr
      let T : Finset V := {x,y,z}
      have ts : T ⊆ A := by
        intro v vT
        simp only [T,Finset.mem_insert,Finset.mem_singleton] at vT
        rcases vT with rfl|rfl|rfl <;> exact bs (by assumption)
      have ti : G.IsIndepSet (T : Set V) := by
        intro u hu v hv ne
        simp only [T,Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at hu hv
        rcases hu with rfl|rfl|rfl <;> rcases hv with rfl|rfl|rfl <;>
          first | contradiction | assumption | exact fun e => mxy e.symm |
            exact fun e => myz e.symm | exact fun e => mxz e.symm
      exact (tri ⟨T,ts,by simp [T,xy,yz,xz],ti⟩).elim
    · obtain ⟨x,hx,y,hy,z,hz,w,hw,xy,zw,dis,mxy,mzw⟩ := mat
      let I : Finset V := {x,y}
      let J : Finset V := {z,w}
      have i2 : I.card = 2 := Finset.card_pair xy
      have j2 : J.card = 2 := Finset.card_pair zw
      have iA : I ⊆ A := by
        intro v hv
        simp only [I,Finset.mem_insert,Finset.mem_singleton] at hv
        rcases hv with rfl|rfl <;> exact bs (by assumption)
      have jA : J ⊆ A := by
        intro v hv
        simp only [J,Finset.mem_insert,Finset.mem_singleton] at hv
        rcases hv with rfl|rfl <;> exact bs (by assumption)
      have li := (front_row_constraints_of_induced_bound G a M₂ ha I C
        (Finset.disjoint_left.mpr (fun v vi vc =>
          ((SimpleGraph.compl_adj G p v).mp ((SimpleGraph.mem_neighborFinset Gᶜ p v).mp vc)).2
            ((SimpleGraph.mem_neighborFinset G p v).mp (iA vi))))
        (front_independent_two G x y mxy) (by simpa only [i2] using small₂)).1
      have lj := (front_row_constraints_of_induced_bound G a M₂ ha J C
        (Finset.disjoint_left.mpr (fun v vj vc =>
          ((SimpleGraph.compl_adj G p v).mp ((SimpleGraph.mem_neighborFinset Gᶜ p v).mp vc)).2
            ((SimpleGraph.mem_neighborFinset G p v).mp (jA vj))))
        (front_independent_two G z w mzw) (by simpa only [j2] using small₂)).1
      have cf : (Gᶜ.induce ((I ∪ J : Finset V) : Set V)).CliqueFree 3 := by
        intro U hu
        let T := U.image (fun v : (↑(I ∪ J) : Set V) => v.val)
        have ct : T.card = 3 := (Finset.card_image_of_injective _ Subtype.val_injective).trans hu.card_eq
        have ts : T ⊆ A := by
          intro v vT
          obtain ⟨u,_,rfl⟩ := Finset.mem_image.mp vT
          exact (Finset.union_subset iA jA) u.property
        have ti : G.IsIndepSet (T : Set V) := by
          intro u hu' v hv' ne
          obtain ⟨s,hs,rfl⟩ := Finset.mem_image.mp hu'
          obtain ⟨t,ht,rfl⟩ := Finset.mem_image.mp hv'
          exact ((SimpleGraph.compl_adj G s.val t.val).mp
            (hu.isClique hs ht (fun e => ne (congrArg Subtype.val e)))).2
        exact tri ⟨T,ts,ct,ti⟩
      have lower := front_pivot_two_pair_mantel G p hd I J i2 j2 dis (Finset.union_subset iA jA)
        cf (C.card-M₂) li lj
      dsimp only [C] at lower
      dsimp only
      exact Or.inl (by omega)


/-- Shell contribution in the single-seed recurrence. The core lower bound
E is used only to rule out a triangle by its enlarged-core hereditary cap. -/
def simpleShellFloor (a h m E M₂ M₃ : ℕ) : ℕ :=
  let defect := (h+1).choose 2 - D (h+1)
  let one := if 11 ≤ h then m - M₂ - 1 else 0
  let base := max defect one
  if 12 ≤ h then
    let pair := max base (2 * (m - M₂ - 2))
    if 3 ≤ a ∧ E + (m - M₃) ≤ D (m+3) then
      min pair (max base (m - M₃ - 3))
    else pair
  else base

/-- Soundness of one row of the simplified recurrence for an actual pivot. -/
theorem simplePivotRowSound (G : SimpleGraph V) (a E M₂ M₃ : ℕ)
    (ha : CoreAdmissible a G) (p : V) (hd : ∀ z, G.degree p ≤ G.degree z)
    (coreFloor : E ≤ coreInducedEdgeCount G (Gᶜ.neighborFinset p))
    (small₂ : ∀ U : Finset V, CoreAdmissible (a-2) (G.induce (U : Set V)) → U.card ≤ M₂)
    (small₃ : ∀ U : Finset V, CoreAdmissible (a-3) (G.induce (U : Set V)) → U.card ≤ M₃) :
    max ((Fintype.card V * G.degree p + 1) / 2)
      (E + (G.degree p+1).choose 2 +
        simpleShellFloor a (G.degree p) (Gᶜ.neighborFinset p).card E M₂ M₃) ≤ G.edgeFinset.card := by
  classical
  let h := G.degree p
  let C := Gᶜ.neighborFinset p
  let m := C.card
  let q := coreInducedEdgeCount Gᶜ (G.neighborFinset p) +
    ∑ z ∈ G.neighborFinset p, (G.degree z - G.degree p)
  have d := front_closed_shell_defect G p ha.2.2
  have dq : (h+1).choose 2 - D (h+1) ≤ q := by
    dsimp only [h,q]
    omega
  let base := max ((h+1).choose 2 - D (h+1)) (if 11 ≤ h then m-M₂-1 else 0)
  have baseQ : base ≤ q := by
    dsimp only [base]
    apply max_le dq
    split
    · rename_i hi
      exact front_recurrence_one_pair G a M₂ ha p hd hi small₂
    · exact Nat.zero_le _
  have floorQ : simpleShellFloor a h m E M₂ M₃ ≤ q := by
    unfold simpleShellFloor
    change (if 12 ≤ h then
      (if 3 ≤ a ∧ E + (m-M₃) ≤ D (m+3) then
        min (max base (2*(m-M₂-2))) (max base (m-M₃-3))
       else max base (2*(m-M₂-2))) else base) ≤ q
    split
    · rename_i hh
      have channels := front_recurrence_triangle_split G a M₂ M₃ ha p hd hh small₂ small₃
      rcases channels with pair | ⟨amin,tr,cap⟩
      · have pairQ : max base (2*(m-M₂-2)) ≤ q := max_le baseQ pair
        split
        · exact (min_le_left _ _).trans pairQ
        · exact pairQ
      · have fit : E + (m-M₃) ≤ D (m+3) := by
          change E + ((Gᶜ.neighborFinset p).card - M₃) ≤ D ((Gᶜ.neighborFinset p).card + 3)
          exact (Nat.add_le_add_right coreFloor _).trans cap
        rw [ite_eq_left ⟨amin,fit⟩]
        exact (min_le_right _ _).trans (max_le baseQ tr)
    · exact baseQ
  have ledger := front_pivot_energy G p hd
  have e : E ≤ coreInducedEdgeCount G C := coreFloor
  have degree := front_minimum_degree_sum G p hd
  have row : E+(h+1).choose 2+simpleShellFloor a h m E M₂ M₃ ≤ G.edgeFinset.card := by
    have eq : G.edgeFinset.card = (h+1).choose 2 + q + coreInducedEdgeCount G C := by
      dsimp only [h,q,C]
      dsimp only at ledger
      omega
    omega
  have half : (Fintype.card V * G.degree p + 1)/2 ≤ G.edgeFinset.card := by omega
  exact max_le half row

end EG617
