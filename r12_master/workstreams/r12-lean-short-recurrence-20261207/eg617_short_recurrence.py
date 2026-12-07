#!/usr/bin/env python3
"""EG617 r=12: deterministic arithmetic replay for a shortened recurrence.

This is NOT a proof kernel or a full graph proof. Intended for the fixed original
colour and vertex sets induced in that same colour of a hypothetical valid K145
colouring. The five seeds and four order cutoffs are the frozen ones, not new
hypotheses about arbitrary graphs. Full Lean proof needs the independently proved
geometric rules. Compare frozen recurrence proof at c5f05f5868ed4d1347dc6d16f9d5b5be230ac7e2.

Proof interface:
* For a minimum-degree pivot, use the non-neighbour core (alpha drops by one),
  and lift its induced-subgraph contract and original colour context. The shell
  missing-edge pair and triangle lower bounds use alpha drops by two and three.
* h=11 has at least one missing edge. h>=12 has two disjoint missing edges:
  12 neighbours together with the pivot force >=78-D(13)=11 missing edges.
  A pairwise-intersecting family of edges is either a star or has <=3 edges.
  The star case gives >=11 pairwise-adjacent neighbours, so a forbidden K12
  with the pivot. This replaces any general maximum-matching calculation.
* Retain both triangle channels. For each h take the smaller remaining
  certified row bound, not the larger. Across h also take the minimum.
* No quantitative deletion averaging or earlier-n empty inheritance used.
  All true recursive inputs have smaller alpha. Maximizing over the finite
  possible orders for that earlier alpha is valid even without monotonicity.
* Once the row rules are proved in Lean, compute and check the finite table
  there; connect the two cases in front_coloring_residual to the terminal.
"""
from __future__ import annotations

import argparse
import json

N = 145
CUTOFF = {1: 12, 2: 24, 3: 37, 4: 49}
SEED = {(2, 23): 131, (3, 35): 210, (3, 36): 234, (4, 47): 284, (4, 48): 308}


def c2(n: int) -> int:
    return n * (n - 1) // 2


def partition_bound(k: int, n: int) -> int:
    q, rem = divmod(n, k)
    return k * c2(q) + q * rem


def cap(n: int) -> int:
    return c2(n) - 11 * partition_bound(12, n)


def replay(*, limit: int = 2, triangles: bool = True) -> dict:
    bounds: list[list[int | None]] = [[0] + [None] * N for _ in range(13)]
    max_n = [0] * 13
    for a in range(1, 13):
        for n in range(1, min(CUTOFF.get(a, N + 1), N + 1)):
            rows = []
            for h in range(n):
                m = n - 1 - h
                core = bounds[a - 1][m]
                if core is None:
                    continue
                defect = max(partition_bound(10, h), c2(h + 1) - cap(h + 1), c2(h) - cap(h))
                if h >= 11:
                    # The a=1 cutoff makes h>=11 impossible in this loop.
                    assert a >= 2
                    beta = max(0, m - max_n[a - 2])
                    if core + beta > cap(m + 2):
                        continue
                    k = min(limit, 1 if h == 11 else 2)
                    t_values = range(1, k + 1)
                    common = max(defect, beta - 1,
                                 *(t * beta - c2(2 * t) + partition_bound(a, 2 * t) for t in t_values))
                    no_triangle = max(common, *(t * (beta - t) for t in t_values))
                    if not triangles:
                        defect = common
                    elif a == 2:
                        defect = no_triangle
                    else:
                        gamma = max(0, m - max_n[a - 3])
                        defect = (min(no_triangle, max(common, gamma - 3))
                                  if core + gamma <= cap(m + 3) else no_triangle)
                rows.append(max((n * h + 1) // 2, core + c2(h + 1) + defect))
            if not rows:
                continue
            lo = max(partition_bound(a, n), SEED.get((a, n), 0), min(rows))
            if lo <= cap(n):
                bounds[a][n] = lo
        max_n[a] = max(n for n, lo in enumerate(bounds[a]) if lo is not None)
    candidates = []
    for d in range(12):
        for j in range(12):
            a, n = 11 - j, 144 - d - 12 * j
            wallet, lower = 870 - c2(d + 1) - 66 * j, bounds[a][n]
            candidates.append(dict(d=d, j=j, alpha=a, n=n, cap=wallet, lower=lower,
                                   survives=lower is not None and lower <= wallet))
    return dict(nodes=12 * (N + 1), outer_comparisons=len(candidates),
                outer_survivors=[x for x in candidates if x["survives"]],
                regular_132=dict(alpha=11, n=132, cap=781, lower=bounds[11][132]),
                maximum_orders=max_n, bounds=bounds, outer=candidates)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="include entire table and outer comparisons")
    args = parser.parse_args()
    base = replay()
    assert base["nodes"] == 1752 and base["outer_comparisons"] == 144
    assert base["outer_survivors"] == [dict(d=11, j=6, alpha=5, n=61, cap=408, lower=397, survives=True)]
    assert base["regular_132"]["lower"] == 790 > 781
    for key, opts in (("single_edge_control", {"limit": 1}), ("no_triangle_control", {"triangles": False})):
        control = replay(**opts)
        assert len(control["outer_survivors"]) > 1
        base[key] = control["outer_survivors"]
    if not args.full:
        del base["bounds"], base["outer"]
    print(json.dumps(base, indent=2))


if __name__ == "__main__":
    main()
