# One scalar seed is sufficient

All 32 subsets of the five old scalar seeds were checked using the simplified recurrence. The lone (a,n)=(3,35) seed suffices; Lean already proves the stronger value 211 via cover_R335_edges_ge_211. With that one seed the exact replay still leaves only (d,j,a,n)=(11,6,5,61), lower 397 against cap 408, and gives 787 for n=132 against cap 781. Run node single_seed_replay.js. The Lean table declaration and endpoint arithmetic are separate from the still-required induction that validates that table against arbitrary admissible original-color graphs.
