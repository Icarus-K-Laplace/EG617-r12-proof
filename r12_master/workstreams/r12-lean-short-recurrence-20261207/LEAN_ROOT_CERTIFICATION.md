# EG617 r=12 Lean root: first successful clean execution

Fixed proof commit: `7e2cd9003b0acb82b72cdf26da9300a130963d5f`.

- [GitHub Actions 47799668675](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/47799668675), job 146562185793, attempt 1, completed successfully 2026-12-07 10:29:08 UTC.
- The workflow extracted only the standalone Lean project from the exact Git commit with no preexisting project .lake or .git. Lean 4.35.0 release bytes were checked; the project dependency manifest and nine dependency revisions were checked before the build.
- The actual build reached `KERNEL_AND_AXIOM_CHECKS_PASS; ORIGINAL_MAIN_THEOREM_PROVED`. This signal is gated on successful Lake build, placeholder scan, the transitive axiom audit and the exact typed statement `EG617.eg617_r12 : EG617.EG617R12Statement`, not just a manifest or CI badge. Only standard Lean axioms are allowed by the audit.
- `EG617R12Statement` is the negation of existence of a valid 12-coloring of K145 in which every 13-set contains all colors. The root requires no graph or table hypotheses as arguments. The finite endpoint checks and the table's graph-theoretic induction are both in Lean; the numerical replay scripts are cross-checks, not proof premises.
- A second separate clean run records the actual root axiom array and checks its core proof-source bytes against the first run. This is machine reproducibility, not independent human peer review. It does not extend to general r or claim a change to the main branch.

First-run source hashes:

- `EG617/Frontend/ResidualBounds.lean`: `dfb42bb1ddce8d1ef0f65ee6c986bcd9b1749314c5099e62ac4bdf979ea9ac64`
- `EG617/Frontend/RecurrenceData.lean`: `7c9809b51b8191c8f77685cccdf2ddf7af5316dd24ce7284de3315eba6e8d520`
- `EG617/Frontend/RecurrenceCheck.lean`: `1de6947c65d932c24bdac80701e13918f8d1c5eb13c6ffe50223e70a45f40eed`
