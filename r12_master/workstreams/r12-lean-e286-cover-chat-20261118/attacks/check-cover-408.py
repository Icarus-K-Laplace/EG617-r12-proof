"""Independent small checks for the 408-edge row arguments. Run with Python 3."""
from itertools import combinations, product

# The first three labeled vertices form a missing triangle and the last two
# form a missing edge. Vary all six cross pairs, including both orientations.
triangle = tuple(range(3))
base = set(combinations(triangle, 2)) | {(3, 4)}
cross = list(product(triangle, (3, 4)))
survivors = []
for bits in product((False, True), repeat=len(cross)):
    edges = base | {e for e, present in zip(cross, bits) if present}
    if any(all(e in edges for e in combinations(Q, 2)) for Q in combinations(range(5), 4)):
        continue
    if 24 + 12 <= 28 + len(edges):
        common = [v for v in triangle if (v, 3) in edges and (v, 4) in edges]
        assert len(edges) == 8 and len(common) == 1
        survivors.append(common[0])
assert sorted(survivors) == [0, 0, 1, 1, 2, 2]

# Count vertices outside the clique, its row triangles, and the set of
# positive degree excess. Overlap between the last two only helps.
excess = 2 * 408 - 13 * 61
for rows in range(1, 12):
    if 3 * rows >= 11 and rows <= 5:
        assert rows in (4, 5)
        assert 61 - 11 - 3 * rows - excess >= 12
        assert 2 + rows > 5
print('PASS: 64 five-vertex graphs; six labeled equality patterns; both row counts.')
