# EG617 r=12 root verified twice

Proof: `EG617.eg617_r12 : EG617.EG617R12Statement` with no premises. The proposition is precisely that no 12-coloring of the edges of K145 has every 13-set containing all 12 colors.

- [First clean run](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/47799668675), proof commit `7e2cd9003b0acb82b72cdf26da9300a130963d5f`: success.
- [Second clean run](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/47801519091/job/146568515482), audit commit `144a197af947420a0ef57d2bfe0866abe2d67d0f`: success. The full typed root and transitive axiom step executed successfully. The three pinned proof-source hashes match the first build.
- Exact transitive axioms returned by Lean: `propext`, `Classical.choice`, `Quot.sound`. The lexical scan and transitive audit each covered 557 declarations. No project axiom, bypass, or proof placeholder was accepted.
- Machine-readable stdout capture: [lean_root_reproduction.json](lean_root_reproduction.json).

This closes the fixed r=12 Lean source/kernel scope on the isolated branch. A release ZIP and a revised manuscript can now be audited from a fixed base. This is not a human peer review, publication, merge, or an extension to other r.
