# Frozen-paper theorem mapping

Full theorem names and earlier reductions are detailed in THEOREM_MAPPING.md.
Exact source declarations are in DECLARATION_STATEMENTS.md; the successful CI log
contains elaborated statements with all implicit binders.

| Frozen E286 part | Lean result | Coverage |
|---|---|---|
| Introduction, degree excess8 | e286_excess_sum | Complete |
| Section1, no alpha2 set of25 | e286_no_induced_alpha_two_25 | Complete |
| Section1, common-neighbor bound | e286_common_neighbors_excess_bound | Complete |
| Section2, actual regular seeds | e286_exists_regular_independent_four | Complete |
| Section2, actual partition/surplus | e286_seed_support_reduction | Complete |
| Section2, complete ten count orbits | e286_support_counts_complete | Complete |
| Section2, graph realization | e286_actual_oriented_support_orbit | Complete |
| Section3, pair blocker | e286_pair_blocker_complete | Complete |
| Section3, f11 local charge | e286_k11_pair_local_charge | Complete |
| Section3, concentrated equation2 | e286_private_pair_concentrated_charge | Complete |
| Section3, mixed K10/K11 charge4 | e286_k10_k11_pair_local_charge | Complete |
| Section3, actual mixed dichotomy | e286_private_mixed_pair_dichotomy | Complete |
| Section3, shared-center / overlap charges | No complete theorem | Open |
| Section4, triple on three K11s | e286_private_triple_k11_charge | Complete |
| Section5, first h3 orbit | e286_first_support_orbit_impossible | Complete |
| Section5, second h3 orbit | e286_second_support_orbit_impossible | Complete |
| Section2, actual multiplicity2 witnesses | e286_double_count_actual_witnesses | Complete |
| Section6, first h4 orbit | e286_third_support_orbit_impossible | Complete |
| Sections2+5+6, exhaustive residual cases | e286_actual_support_seven_remaining | Complete |
| Section3, equation (5) | e286_k10_k11_extra_completer_charge | Complete |
| Section3, shared leaf | e286_shared_leaf_pair_charge | Complete |
| Section6, second h4 orbit | e286_h4_second_orbit_impossible | Complete |
| Sections2+5+6, six remaining | e286_actual_support_six_remaining | Complete |
| Section 6, h4 star | e286_h4_star_orbit_impossible | Complete |
| Section 7, doubled pair | e286_doubled_pair_completion | Complete |
| Sections 8–12, remaining support exclusions and E286 | E286_verified | Complete |
| Consequent 287-edge floor | core47_edge_floor_287 | Complete |
| COVER §§7–9 and 13, 407 edges | cover_h13_E407_empty | Complete |
| COVER §10, both maximal shell families | cover_408_q30_shell_classification | Complete |
| COVER §§11–12, Family I and Family II exclusions | cover_h13_E408_no_charge_thirty, cover_408_q30_has_middle | Complete |
| COVER §13, residual 408-edge bound | cover_h13_E408_all_charges_le_28 | Complete |
| COVER §§4–7, globally bounded charge | See THEOREM_MAPPING.md | Partial |
| h12 terminal, full COVER, K145 root | COVER_verified and MainTheorem absent | Open |

Code db9f2848d77da0e484c9ba35ee965fe8cd683230, clean Linux CI 45555580430. All graph correspondences retain
actual vertex sets and adjacency; compatible types are never assumed adjacent.
The inherited GATE47 theorem keeps its full CoreAdmissible4 contract.
