import EG617
import Lean.Elab.Command

/- Legacy import mode deliberately loads private proof bodies transitively.
Ordinary public module imports expose theorem types but erase imported bodies.
This audit contributes no mathematical assumptions. -/
run_cmd do
  let env := (← Lean.getEnv).setExporting false
  let mut pending := #[``EG617.E286_verified, ``EG617.cover_h13_pivot_charge_upper,
    ``EG617.cover_h13_missing_edge_row_union, ``EG617.cover_repivot_INS11,
    ``EG617.cover_core_degree_eleven_clique, ``EG617.cover_repivot_exact_row_charge,
    ``EG617.cover_K4_charge_floor, ``EG617.cover_triangle_row_union,
    ``EG617.cover_h13_EDGE13, ``EG617.cover_middle_degree_promotes,
    ``EG617.cover_408_repivot_equality, ``EG617.cover_shell_missing_edges_ge_22,
    ``EG617.cover_h13_E407_empty, ``EG617.cover_h13_E408_remaining,
    ``EG617.cover_408_family_I_regular_eleven, ``EG617.cover_408_q30_two_row_budget,
    ``EG617.cover_h13_verified, ``EG617.cover_408_exists_regular_three_row, ``EG617.cover_408_shell_mantel,
    ``EG617.cover_408_missing_triangle_exterior_clique, ``EG617.cover_408_triangle_edge_heavy_hub,
    ``EG617.cover_h13_E408_all_charges_le_28,
    ``EG617.cover_h12_verified, ``EG617.cover_61_low_degree, ``EG617.COVER_verified,
    ``EG617.contextual_T61_empty, ``EG617.core48_edge_floor_310, ``EG617.front_pack_to_admissible,
    ``EG617.front_regular_block_residual, ``EG617.front_pivot_energy,
    ``EG617.front_coloring_residual, ``EG617.front_context_row_capacity,
    ``EG617.cover_408_row_owners, ``EG617.cover_408_q30_regular_views,
    ``EG617.cover_row_transversal_budget, ``EG617.cover_small_core_outside_budget,
    ``EG617.cover_408_q30_has_middle, ``EG617.cover_408_q30_shell_classification, ``EG617.cover_408_q30_family_II,
    ``EG617.cover_408_q30_nine_common_lows, ``EG617.cover_408_q30_no_three_elevens,
    ``EG617.cover_408_q30_heavy_or_middle, ``EG617.cover_408_q30_twelve_forces_middle,
    ``EG617.cover_408_q30_row_le_twelve, ``EG617.cover_408_family_II_pair_exchange,
    ``EG617.cover_408_pivot_promotes_to_30,
    ``EG617.cover_repivot_deficient_retains_neighbors, ``EG617.cover_K11_triangle_completers_le_three]
  let mut seen : Lean.NameSet := {}
  while !pending.isEmpty do
    let name := pending.back!
    pending := pending.pop
    if seen.contains name then continue
    seen := seen.insert name
    let some ci := env.checked.get.find? name
      | throwError "Missing dependency {name}"
    let bodyDeps := match ci with
      | .defnInfo v => v.value.getUsedConstants
      | .thmInfo v => v.value.getUsedConstants
      | .opaqueInfo v => v.value.getUsedConstants
      | .axiomInfo _ => #[]
      | _ => #[]
    let deps := (ci.type.getUsedConstants ++ bodyDeps).filter fun n =>
      n.toString.startsWith "EG617." || n.toString.startsWith "_private.EG617."
    Lean.logInfo m!"PROJECT_DEPENDENCIES {name}: {deps}"
    pending := pending ++ deps
  for required in #[``EG617.e286_actual_oriented_support_orbit,
      ``EG617.core47_sparse_nonedge,
      ``EG617.core47_add_sparse_edge_clique,
      ``EG617.gate47_verified,
      ``EG617.e286_h5_C_impossible,
      ``EG617.e286_h5_D_impossible,
      ``EG617.e286_shared_ten_charge,
      ``EG617.e286_h4_star_orbit_impossible,
      ``EG617.e286_center_lane_bound,
      ``EG617.e286_h5_nine_or_B_impossible,
      ``EG617.e286_shared_leaf_forces_completion,
      ``EG617.e286_h5_P_impossible,
      ``EG617.e286_doubled_mixed_charge_five,
      ``EG617.e286_doubled_pair_completion,
      ``EG617.e286_threshold_scalar_rigidity,
      ``EG617.e286_h4_second_orbit_impossible,
      ``EG617.e286_extra_completer_split,
      ``EG617.e286_f10_11_extra_completer_minimum,
      ``EG617.e286_shared_leaf_pair_charge,
      ``EG617.e286_shared_leaf_pointwise,
      ``EG617.e286_first_support_orbit_impossible,
      ``EG617.e286_finite_support_orbit_check,
      ``EG617.e286_weighted_profiles_complete,
      ``EG617.e286_pair_blocker_complete,
      ``EG617.e286_k11_pair_local_charge,
      ``EG617.e286_excess_sum,
      ``EG617.e286_private_mixed_pair_dichotomy,
      ``EG617.e286_k10_k11_pair_local_charge,
      ``EG617.e286_f10_11_minimum,
      ``EG617.e286_double_count_actual_witnesses,
      ``EG617.e286_ten_clique_completers_excess,
      ``EG617.e286_third_support_orbit_impossible,
      ``EG617.e286_three_k11_local_charge,
      ``EG617.e286_ordered_three_cliques_obstruction,
      ``EG617.e286_private_pair_concentrated_charge,
      ``EG617.e286_second_support_orbit_impossible] do
    unless seen.contains required do
      throwError "Proof-body dependency missing: {required}"
  Lean.logInfo "E286_ELABORATED_DEPENDENCY_AUDIT_PASS"
