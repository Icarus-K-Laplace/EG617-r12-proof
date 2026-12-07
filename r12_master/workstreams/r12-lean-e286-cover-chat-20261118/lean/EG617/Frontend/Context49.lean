module
public import EG617.Core.CoverTerminal

@[expose] public section
set_option autoImplicit false
attribute [local instance] Classical.propDecidable
open scoped BigOperators
namespace EG617
universe u
variable {V : Type u} [Fintype V]

/-- At least eleven shell points and a 36-core would force two rows
of size at most three to cover thirteen points. -/
theorem core_R4_degree_gate (G : SimpleGraph V) (ha : CoreAdmissible 4 G) (hv : 48 ≤ Fintype.card V)
    (p : V) : Fintype.card V ≤ G.degree p + 36 := by
  classical
  by_contra! bad
  have upper := core_R4_card_le_degree_add_37 G ha p
  let S := Gᶜ.neighborFinset p
  let A := G.neighborFinset p
  have hs : S.card = 36 := by
    have h : S.card = Fintype.card V - 1 - G.degree p := G.degree_compl p
    omega
  have h := core_admissible_nonNeighbors G 3 ha p S (by
    intro z hz
    have h := (SimpleGraph.compl_adj G p z).mp ((SimpleGraph.mem_neighborFinset Gᶜ p z).mp hz)
    exact ⟨h.1.symm,h.2⟩)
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
  have out (x : V) (hx : x ∈ A) : x ∉ S := fun h =>
    ((SimpleGraph.compl_adj G p x).mp ((SimpleGraph.mem_neighborFinset Gᶜ p x).mp h)).2
      ((SimpleGraph.mem_neighborFinset G p x).mp hx)
  obtain ⟨x,hx,y,hy,ne,miss⟩ : ∃ x ∈ A, ∃ y ∈ A, x ≠ y ∧ ¬ G.Adj x y := by
    by_contra no
    have clique : G.IsClique (A : Set V) := by
      intro x hx y hy ne
      by_contra m
      exact no ⟨x,hx,y,hy,ne,m⟩
    have adm5 : CoreAdmissible 5 G := ⟨fun I hi => (ha.1 I hi).trans (by decide),ha.2⟩
    have cap := cover_shell_target_clique_cap G adm5 p A (fun _ h => h) clique
    have size : A.card = G.degree p := SimpleGraph.card_neighborFinset_eq_degree G p
    omega
  let R := S.filter (G.Adj x) ∪ S.filter (G.Adj y)
  have small := Finset.card_union_le (S.filter (G.Adj x)) (S.filter (G.Adj y))
  have a := row x (out x hx)
  have b := row y (out y hy)
  have sub : R ⊆ S := Finset.union_subset (Finset.filter_subset _ _) (Finset.filter_subset _ _)
  have remain := core_R4_common_nonneighbors_card_le_23 G ha x y ne miss (S \ R) (by
    intro z hz
    obtain ⟨ins,n⟩ := Finset.mem_sdiff.mp hz
    exact ⟨fun e => out x hx (e ▸ ins),fun e => out y hy (e ▸ ins),
      fun e => n (Finset.mem_union_left _ (Finset.mem_filter.mpr ⟨ins,e⟩)),
      fun e => n (Finset.mem_union_right _ (Finset.mem_filter.mpr ⟨ins,e⟩))⟩)
  have count := Finset.card_sdiff_add_card_eq_card sub
  change R.card ≤ _ at small
  omega

theorem core48_edge_floor_310 (G : SimpleGraph V) (hv : Fintype.card V = 48)
    (ha : CoreAdmissible 4 G) : 310 ≤ G.edgeFinset.card := by
  apply cover_min_twelve_R448_floor G hv ha
  intro w
  have h := core_R4_degree_gate G ha (by omega) w
  omega

theorem context_independence_nonNeighbors (G : SimpleGraph V) (a : ℕ)
    (hG : CoreIndependenceBound (a+1) G) (v : V) (S : Finset V)
    (hS : ∀ w ∈ S, w ≠ v ∧ ¬ G.Adj v w) :
    CoreIndependenceBound a (G.induce (S : Set V)) := by
  classical
  intro T hT
  let U := T.image fun x : S => (x : V)
  have hU : ∀ w ∈ U, w ≠ v ∧ ¬ G.Adj v w := by
    intro w hw
    obtain ⟨x, _, rfl⟩ := Finset.mem_image.mp hw
    exact hS x x.property
  have hi : G.IsIndepSet (U : Set V) := by
    intro x hx y hy hxy
    obtain ⟨x', hx', rfl⟩ := Finset.mem_image.mp hx
    obtain ⟨y', hy', rfl⟩ := Finset.mem_image.mp hy
    exact hT hx' hy' (fun h => hxy (congrArg Subtype.val h))
  have hb := core_independence_nonNeighbors G a hG v U hU hi
  have he : Function.Injective (fun x : S => (x : V)) := Subtype.val_injective
  change (T.image fun x : S => (x : V)).card ≤ a at hb
  rw [Finset.card_image_of_injective T he] at hb
  exact hb

/-- For n > 4k, a graph with independence number at most k and clique
number at most four satisfies e + 6k ≥ 3n + 3. At n=49,k=12 this yields
the 78 edges per other color needed for the contextual contradiction. -/
theorem four_clique_independence_edge_bound (n : ℕ) :
    ∀ {X : Type u} [Fintype X] (G : SimpleGraph X) (k : ℕ), Fintype.card X = n →
      4*k < n → CoreIndependenceBound k G → CoreCliqueBound 4 G →
      3*n + 3 ≤ G.edgeFinset.card + 6*k := by
  classical
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro X _ G k nx excess ind clique
    have pos : 0 < Fintype.card X := by omega
    letI : Nonempty X := Fintype.card_pos_iff.mp pos
    obtain ⟨p,hp⟩ := G.exists_minimal_degree_vertex
    have md (w : X) : G.degree p ≤ G.degree w := hp ▸ G.minDegree_le_degree w
    cases k with
    | zero =>
      have impossible := ind {p} (by
        intro x hx y hy ne
        simp only [Finset.coe_singleton,Set.mem_singleton_iff] at hx hy
        exact (ne (hx.trans hy.symm)).elim)
      simp at impossible
    | succ k =>
      let d := G.degree p
      let A := G.neighborFinset p
      let C := Gᶜ.neighborFinset p
      have ca : A.card = d := SimpleGraph.card_neighborFinset_eq_degree G p
      have cc : C.card + d + 1 = n := by
        have h : C.card = Fintype.card X - 1 - d := G.degree_compl p
        have := G.degree_lt_card_verts p
        dsimp only [d] at *
        omega
      by_cases small : d ≤ 3
      · have iC := context_independence_nonNeighbors G k ind p C (by
          intro w hw
          have a := (SimpleGraph.compl_adj G p w).mp ((SimpleGraph.mem_neighborFinset Gᶜ p w).mp hw)
          exact ⟨a.1.symm,a.2⟩)
        have h := ih C.card (by omega) (G.induce (C : Set X)) k (Fintype.card_coe C)
          (by omega) iC (core_cliqueBound_induce G 4 clique C)
        change 3*C.card+3 ≤ coreInducedEdgeCount G C + 6*k at h
        have floor := Finset.sum_le_sum (s := A) (f := fun _ => d) (g := fun w => G.degree w)
          (fun w _ => md w)
        simp only [Finset.sum_const,smul_eq_mul,ca] at floor
        have cap := core_induced_edges_le_choose G A
        rw [ca] at cap
        obtain ⟨edges,degrees⟩ := core_shell_edge_degree_ledger G p
        change G.edgeFinset.card = coreInducedEdgeCount G C + d + coreInducedEdgeCount G A + adjCount G A C at edges
        change (∑ w ∈ A, G.degree w) = d + 2*coreInducedEdgeCount G A + adjCount G A C at degrees
        have vals : d = 0 ∨ d = 1 ∨ d = 2 ∨ d = 3 := by omega
        rcases vals with v|v|v|v <;> rw [v] at cc floor cap degrees edges <;>
          norm_num [Nat.choose_two_right] at cap floor <;> omega
      · by_cases more : 4*(k+1)+1 < n
        · let S := (Finset.univ : Finset X).erase p
          have cs : S.card+1 = n := by
            dsimp only [S]
            rw [Finset.card_erase_of_mem (Finset.mem_univ p),Finset.card_univ]
            omega
          have h := ih S.card (by omega) (G.induce (S : Set X)) (k+1) (Fintype.card_coe S) (by omega)
            (core_independenceBound_induce G (k+1) ind S) (core_cliqueBound_induce G 4 clique S)
          change 3*S.card+3 ≤ coreInducedEdgeCount G S + 6*(k+1) at h
          have edges := cover_erase_edge_partition G Finset.univ p (Finset.mem_univ p)
          rw [core_induced_edge_count_univ] at edges
          have ds : ((Finset.univ : Finset X).filter (G.Adj p)).card = d := by
            change _ = G.degree p
            rw [← SimpleGraph.card_neighborFinset_eq_degree]
            congr 1
            ext z
            simp
          rw [ds] at edges
          change G.edgeFinset.card = coreInducedEdgeCount G S + d at edges
          omega
        · have sum := Finset.sum_le_sum (s := (Finset.univ : Finset X)) (f := fun _ => 4)
            (g := fun w => G.degree w) (fun w _ => (show 4 ≤ d by omega).trans (md w))
          simp only [Finset.sum_const,Finset.card_univ,smul_eq_mul,nx] at sum
          rw [G.sum_degrees_eq_twice_card_edges] at sum
          by_cases first : k = 0
          · subst k
            have cl : G.IsClique ((Finset.univ : Finset X) : Set X) := by
              intro a _ b _ ab
              by_contra miss
              have t := ind {a,b} (by
                intro x hx y hy xy
                simp only [Finset.mem_coe,Finset.mem_insert,Finset.mem_singleton] at hx hy
                rcases hx with rfl|rfl <;> rcases hy with rfl|rfl <;>
                  first | contradiction | exact miss | exact fun e => miss e.symm)
              rw [Finset.card_pair ab] at t
              omega
            have bound := clique Finset.univ cl
            rw [Finset.card_univ,nx] at bound
            omega
          · simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at sum ⊢
            omega

/-- The 49 vertices are a subset of the original coloring. All eleven
other colors are counted on exactly this same subset. -/
theorem contextual_R449_empty (c : EdgeColoring) (hc : ValidColoring c) (i : Color)
    (S : Finset Vertex) (cs : S.card = 49) : ¬CoreAdmissible 4 (inducedColorGraph c i S) := by
  classical
  intro ha
  let F := inducedColorGraph c i S
  have size : Fintype.card S = 49 := (Fintype.card_coe S).trans cs
  have deg (w : S) : 13 ≤ F.degree w := by
    have h := core_R4_degree_gate F ha (by omega) w
    omega
  have sum := Finset.sum_le_sum (s := (Finset.univ : Finset S)) (f := fun _ => 13)
    (g := fun w => F.degree w) (fun w _ => deg w)
  simp only [Finset.sum_const,Finset.card_univ,smul_eq_mul,size] at sum
  rw [F.sum_degrees_eq_twice_card_edges] at sum
  have target : 319 ≤ colorEdgeCount c i S := by
    change 319 ≤ F.edgeFinset.card
    simp only [SimpleGraph.edgeFinset_card,Set.fintypeCard_eq_ncard] at sum ⊢
    omega
  have other (j : Color) (ne : j ≠ i) : 78 ≤ colorEdgeCount c j S := by
    let H := inducedColorGraph c j S
    have ind : CoreIndependenceBound 12 (colorGraph c j) := by
      intro T hi
      apply independent_card_le_twelve c hc T j
      intro x hx y hy adj
      exact hi hx hy adj.ne adj
    have cl : CoreCliqueBound 4 H := by
      intro T ht
      apply ha.1 T
      intro x hx y hy xy bad
      obtain ⟨_,hj⟩ := (inducedColorGraph_adj_iff c j S x y).mp (ht hx hy xy)
      obtain ⟨_,hi⟩ := (inducedColorGraph_adj_iff c i S x y).mp bad
      exact ne (hj.symm.trans hi)
    have e := four_clique_independence_edge_bound 49 H 12 size (by decide)
      (core_independenceBound_induce _ 12 ind S) cl
    change 78 ≤ H.edgeFinset.card
    omega
  have rest := Finset.sum_le_sum (s := (Finset.univ : Finset Color).erase i)
    (f := fun _ => 78) (g := fun j => colorEdgeCount c j S)
    (fun j hj => other j (Finset.mem_erase.mp hj).1)
  have total := Finset.sum_erase_add (Finset.univ : Finset Color) (fun j => colorEdgeCount c j S) (Finset.mem_univ i)
  rw [sum_colorEdgeCount,cs] at total
  have card : ((Finset.univ : Finset Color).erase i).card = 11 := by simp [Color]
  simp only [Finset.sum_const,smul_eq_mul,card] at rest
  norm_num [Nat.choose_two_right] at total
  omega

/-- The actual T61 residual is impossible at every energy up to 408. -/
theorem contextual_T61_empty (c : EdgeColoring) (hc : ValidColoring c) (i : Color)
    (S : Finset Vertex) (cs : S.card = 61) (ha : CoreAdmissible 5 (inducedColorGraph c i S))
    (energy : colorEdgeCount c i S ≤ 408) : False := by
  classical
  let F := inducedColorGraph c i S
  have size : Fintype.card S = 61 := (Fintype.card_coe S).trans cs
  obtain ⟨w,hw⟩ := cover_61_low_degree F size ha energy
  let C := Fᶜ.neighborFinset w
  have cc : C.card = Fintype.card S - 1 - F.degree w := F.degree_compl w
  obtain ⟨T,sub,ct⟩ := Finset.exists_subset_card_eq (show 49 ≤ C.card by omega)
  have adm := core_admissible_nonNeighbors F 4 ha w T (by
    intro z hz
    have h := (SimpleGraph.compl_adj F w z).mp ((SimpleGraph.mem_neighborFinset Fᶜ w z).mp (sub hz))
    exact ⟨h.1.symm,h.2⟩)
  let U := T.image (fun a : S => a.val)
  have cu : U.card = 49 := (Finset.card_image_of_injective _ Subtype.val_injective).trans ct
  let f : T → U := fun x => ⟨x.val.val,Finset.mem_image.mpr ⟨x.val,x.property,rfl⟩⟩
  have bij : Function.Bijective f := by
    constructor
    · intro x y eqn
      have same : x.val.val = y.val.val := congrArg (fun w : U => w.val) eqn
      exact Subtype.ext (Subtype.ext same)
    · intro y
      obtain ⟨x,hx,eqn⟩ := Finset.mem_image.mp y.property
      exact ⟨⟨x,hx⟩,Subtype.ext eqn⟩
  let iso : F.induce (T : Set S) ≃g inducedColorGraph c i U :=
    { toEquiv := Equiv.ofBijective f bij
      map_rel_iff' := by intro x y; rfl }
  exact contextual_R449_empty c hc i U cu (core_admissible_pull_iso iso.symm 4 adm)

end EG617
