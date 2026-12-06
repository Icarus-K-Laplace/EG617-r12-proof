# COVER: FORMALIZATION_GAP

**E408 charge 30 excluded.** Under the full hereditary contract, `cover_h13_E408_no_charge_thirty` excludes both families. In Family I there are four or five distinct anticomplete row triangles. Of the 61 vertices, at most 11 belong to the original clique, at most 15 to its rows, and at most 23 have positive degree excess. At least twelve regular vertices remain. Each meets every row triangle at most once. Two nonadjacent ones extend to an independent six-set, so all twelve would form a clique. The compiled statement `cover_h13_E408_all_charges_le_28` also gives a 289-edge lower bound for every regular pivot core. Code `dfed36a5`, Linux CI 47626268359.

At every actual E408 pivot of charge 30, the missing shell is K4-free
(`cover_408_q30_no_missing_four`). The proof obtains a degree-two
repivot from the four-clique, proves the new core has at most 288 edges,
then applies its certified minimum-degree bound there. The two inserted
rows each have weight at least 12, leaving at most 12 for the other
pair in violation of EDGE13. The two middle-exchange realizations of
Family I also give a regular target eleven-clique containing the pivot
(`cover_408_family_I_regular_eleven`). Both passed Linux run 47077883306.

For the E408 middle exchanges, `cover_408_middle_family_I` proves the
complete bipartite missing-shell adjacency on the two actual parts. An
exchange of three gives 8, 9 or 10 active opposite vertices. An exchange
of ten gives all three opposite vertices active. This conditional
classification passed Linux run 47076380044 at commit `d0d42037`.

The entire E407 layer is excluded by `cover_h13_E407_empty` (Linux
47023034920). The argument uses EDGE12, the earlier promotion and the
four-endpoint subset budget. Two weight-ten rows force a four-set with
five missing edges. Its nine outside rows must all meet both heavy rows.
Inside the four-set each heavy row has at least two more incidences, which
contradicts its weight ten. The E407 proof bypasses the frozen finite list
of q27 and q28 states. E408 still needs terminal exclusions.

frozen/COVER.md proves only the h13 E407/E408 COVER under the full61-vertex
contract: minimum degree13, alpha<=5, omega<=11 and every D cap.
It explicitly does not prove h12 or the original EG617 root.

Section 2 now has the embedded R336 exclusion, the minimum-degree-eleven
theorem for actual pivot cores, the degree-eleven clique, and EDGE12
(Linux run 45659098716).

Section 3 has the exact vertex exchange, equal exchanged sizes, and the signed
charge balance for actual regular pivots (Linux run 45661580041, commit
`6b5e8a249b6320110e11eaa4910d5bfd2b36275e`). In the notation of the frozen
source, `cover_repivot_INS11` retains the removed-row term b and proves
11d + b + 2m ≤ t(S) + 2 choose(d,2). Its minimum-degree bound is derived on
the new core. The balance theorem uses degree sums; cancellation of equal
exchange sizes explains the equivalent signed excess formula for either beta.
The beta=12 applications still need degree witnesses. The charge lower bounds
and Q27/Q28/Q29/Q30 terminal classifications remain open.
The source's Section8 uses AES with a strict threshold; that theorem cannot
be introduced as an axiom. Both old and new core minimum-degree conditions
must be proved when licensing beta12 repivots, including the K4 degree2 branch.
Family I/II completeness and terminal exclusions remain open.

Linux run 45732491940 verifies the 24- and 36-point row union bounds, the
30-charge floor for a missing four-clique, the arbitrary shell subset identity,
and the exact repivot row charge. Section 8 now has the 211-edge R335 floor
(via Mathlib AES), the 131-edge R223 floor, the equality obstruction on the
actual 14-set and the minimum-degree-12 theorem for actual cores of at most
288 edges. The older 11-degree theorem continues to apply at all energies.
