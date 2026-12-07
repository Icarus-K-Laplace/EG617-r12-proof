# Short recurrence for EG617 r=12 (arithmetic verified, not formalized)

This isolated development branch adds a standalone replay and its complete output. The upstream residual-extraction baseline is `4b5c1d555abda3f1ef2aafd8703ada3a7a85ad1a`; that Lean build failed in run [47758225295](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/47758225295). This commit changes no Lean declarations, paper assertions, or CI workflow. The previous passing terminal proof at `30a445d` remains separate.

Run with Python 3.12 (standard library only):

```bash
python3 -B eg617_short_recurrence.py --full > reproduced.json
cmp reproduced.json eg617_short_recurrence_result.json
```

Actual reproduction used Python 3.12.16. File identities:

- Python script SHA-256 `5dba5c037e470312ed3776c6482568a91e851fd6b73e32897dc9b13eb4d5c04e`.
- Full JSON SHA-256 `7c811f31dca0117e473500505ddad8c42695751ce29ecbdea4d37537472900de`.

The 1,752 table entries and 144 outer comparisons leave only (d=11,j=6,a=5,n=61), with 397≤408. The other extracted root, (a=11,n=132), has a lower bound 790, above its cap of 781. Dropping the two-edge requirement leaves eight rather than one ordinary stops; dropping the triangle branch leaves three. The reduced dependency chain needs no n-deletion averaging, no preceding-n emptiness propagation, and no general maximum-matching theorem. Every recursive bound or maximum-order reference decreases alpha.

Next: repair the pinned front end, derive the shell/row/triangle rules in Lean under the preserved colour context, kernel-check arithmetic, and connect to the already-checked T61 terminal. The replay does **not** prove the rules, discharge the original Lean statement, or establish external mathematical review.
