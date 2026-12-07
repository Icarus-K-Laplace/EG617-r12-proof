# EG617 (\(r=12\)) — exact mathematical and publication status

## 1. Main theorem

**Status: PROVED** in the frozen integrated mathematical proof, with finite computational verification and an independent AI-assisted audit.

For every edge-coloring \(c:E(K_{145})\to\{1,\ldots,12\}\), there is a 13-vertex subset \(S\) such that the colors on the edges induced by \(S\) are not all twelve colors:
\[
\exists S\subseteq V(K_{145}),\quad |S|=13,\quad
\{c(e):e\in E(K_{145}[S])\}\ne\{1,\ldots,12\}.
\]

Integrated proof source: commit **c5f05f5868ed4d1347dc6d16f9d5b5be230ac7e2**.

Independent informal certification: commit **09a88cc4fe1e2cf1f3a87475d6484f681910b23e**.

## 2. Independent finite verification

The independent audit records:

- 58 analytic/computational obligations in the obligation matrix;
- Q27 and Q28 finite-state sets reproduced (2 and 8 canonical states);
- 81,920 subset identities checked;
- 1,752 recurrence nodes replayed;
- all 144 outer-stop comparisons checked;
- the unique \((d,j)=(11,6)\) T61 stop eliminated by the integrated terminal argument;
- provenance and dependency-DAG checks.

The audit distinguishes analytic derivations from finite computation. Finite replay is not an exhaustive search over all 61-vertex graphs and does not replace the analytic proof.

## 3. Important theorem-domain distinctions

- **Fixed \(r=12\), original \(K_{145}\) coloring theorem:** PROVED in the integrated proof and formalized at the Lean root theorem.
- **47-vertex low-edge obstruction:** PROVED under its exact five graph hypotheses.
- **286-edge equality classification:** PROVED under the exact 47-vertex contract.
- **COVER Q30 terminal:** PROVED under its exact 61-vertex E408 parent contract; it is not a classification of arbitrary decorated shells.
- **Q32 and Q33:** distinct 285-edge and 284-edge contracts; do not conflate their labels.
- **Abstract uncolored high-energy \(R(4,49)\) layers E333–E340:** OPEN / not claimed solved. The fixed-coloring proof uses a contextual obstruction in the original full-color setting.
- **General \(r\):** OPEN / outside this fixed-parameter theorem.

## 4. Lean 4 formalization and external review

| Item | Status |
|---|---|
| Informal analytic proof | PROVED in pinned integrated package |
| Finite replay / certificate checks | COMPUTATIONALLY VERIFIED as described in the audit |
| Independent AI-assisted audit of the informal proof | PASS |
| Lean 4 / Mathlib root theorem EG617.eg617_r12 | FORMALIZED; clean-source and final-ZIP builds PASS |
| Root theorem transitive axioms | propext, Classical.choice, Quot.sound |
| Full manuscript line-by-line formalization | NOT CLAIMED |
| External human combinatorics specialist review | PENDING |
| Journal peer review / acceptance | NOT YET |
| Public arXiv identifier | NOT YET ASSIGNED |

The Lean audit concerns the root theorem and its transitive dependency closure. It does not imply that every expository statement or alternative manuscript route is formalized. The trust boundary includes the Lean kernel, the pinned dependencies, and the recorded use of the official Mathlib precompiled cache.

## 5. Approved public wording

> We prove the fixed twelve-color case of the Erdős–Gyárfás balanced-coloring conjecture: no balanced 12-edge-coloring of \(K_{145}\) exists. The fixed-parameter root theorem is formalized in Lean 4 and has passed clean-source and final-archive build audits.

Always state that the result is for the fixed case \(r=12\). Do not say that the full conjecture for all \(r\geq3\) has been solved. State that external human specialist review remains pending.

## 6. Fixed source identifiers

- Integrated informal proof: **c5f05f5868ed4d1347dc6d16f9d5b5be230ac7e2**
- Independent informal certification: **09a88cc4fe1e2cf1f3a87475d6484f681910b23e**
- Lean proof source: **144a197af947420a0ef57d2bfe0866abe2d67d0f**
- Final independent delivery/audit snapshot: **81ca1023751a3961f2abf69d100e4b7d03162522**
- Q30 independent report source: **a0f922ad09af99575bae581864b673aa4d41f00d**
- 286-edge equality source: **c3d07b2ca5912b1b0c1c6998303c19c3c2911340**
- COVER source: **531e41c79e08dd2bb3892ca9ba8a491a56678565**
- 47-point low-edge source: **783c72090205d4bd1a6eefce1dec09e15f78e319**
