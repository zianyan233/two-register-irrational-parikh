#!/usr/bin/env python3
"""Deterministic finite checks. The universal proof is in paper/main.tex."""
from collections import Counter
from itertools import product

MARK = ("M", 0)
L = lambda a: ("L", a)
R = lambda a: ("R", a)


def machine(word):
    state, x, z = "start", 1, 0
    for label, y in word:
        if state == "start" and (label, y) == MARK:
            state = "first"
        elif state == "first" and label == "L" and y != 0:
            state, x, z = "new", y, 0
        elif state == "new" and label == "R" and y not in (0, x):
            state, z = "between", y
        elif state == "between" and label == "L" and y == x:
            state = "repeat"
        elif state == "repeat" and label == "R" and y == z:
            state = "between"
        elif state == "between" and (label, y) == MARK:
            state, x, z = "carry", z, 0
        elif state == "carry" and label == "L" and y == x:
            state = "new"
        else:
            return False
        assert x != z
    return state == "between"


def direct_word_oracle(word):
    starts = [i for i, symbol in enumerate(word) if symbol == MARK]
    if not starts or starts[0] != 0:
        return False
    previous_right = None
    for a, b in zip(starts, starts[1:] + [len(word)]):
        block = word[a + 1 : b]
        if len(block) < 2 or len(block) % 2:
            return False
        (tag1, left), (tag2, right) = block[:2]
        if (tag1, tag2) != ("L", "R") or 0 in (left, right) or left == right:
            return False
        if previous_right is not None and left != previous_right:
            return False
        if block != block[:2] * (len(block) // 2):
            return False
        previous_right = right
    return True


def word(vertices, exponents):
    return sum(
        ((MARK,) + (L(a), R(b)) * n
         for a, b, n in zip(vertices, vertices[1:], exponents)),
        (),
    )


def image_oracle(vector):
    """Search every legal walk and bounded positive exponent choice exactly."""
    tags = sorted({a for (h, a), count in vector.items() if count and h in ("L", "R")})
    m = vector[MARK]
    if m == 0:
        return False

    def rec(counts, remaining, start):
        if remaining == 0:
            return not any(counts.values())
        for a in (tags if start is None else (start,)):
            for b in tags:
                if a == b or 0 in (a, b):
                    continue
                for n in range(1, min(counts[L(a)], counts[R(b)]) + 1):
                    nxt = counts - Counter({L(a): n, R(b): n})
                    if rec(nxt, remaining - 1, b):
                        return True
        return False

    counts = vector.copy()
    del counts[MARK]
    return rec(counts, m, None)


def grammar(word):
    """Membership by S, G and B' derivations, independent of the machine."""
    # S's second register supplies the marker throughout; a first G
    # child is legal iff its first register differs from this marker.
    t = 0

    def chain(j, a):
        if a == t or j + 3 > len(word) or word[j] != ("M", t):
            return False
        # At G(a,t) the second letter of the first pair fixes b.
        right, b = word[j + 2]
        if right != "R" or b in (a, t):
            return False
        j += 1
        # A B' derivation consists of a nonempty run of the same pair.
        while word[j:j + 2] == (L(a), R(b)):
            j += 2
            if j == len(word) or chain(j, b):
                return True
        return False

    return len(word) >= 3 and chain(0, word[1][1])


def test_machine():
    alph = (MARK, ("M", 1), L(0), R(0), L(1), R(1), L(2), R(2))
    tested = accepted = 0
    for length in range(7):
        for candidate in product(alph, repeat=length):
            expected = direct_word_oracle(candidate)
            assert machine(candidate) == grammar(candidate) == expected, candidate
            accepted += expected
            tested += 1
    for k in range(1, 6):
        for atoms in product((1, 2, 3), repeat=k + 1):
            for exponents in ((1,) * k, tuple(range(1, k + 1))):
                candidate = word(atoms, exponents)
                assert machine(candidate) == grammar(candidate) == all(a != b for a, b in zip(atoms, atoms[1:]))
                tested += 1
    print(f"Automaton and grammar: {tested} checks; {accepted} accepted in the exhaustive short-word sweep")


def test_matching():
    checked = feasible = 0
    for n in ((1,), (1, 3), (2, 5), (1, 3, 9)):
        a = tuple(range(1, len(n) + 2))
        v = Counter(word(a, n))
        tags = tuple(t for t in v if t != MARK)
        for increments in product(*(range(v[t] + 1) for t in tags)):
            inc = Counter(dict(zip(tags, increments)))
            paired = all(inc[L(x)] == inc[R(y)] for x, y in zip(a, a[1:]))
            possible = image_oracle(v + inc)
            assert possible == paired, (n, inc)
            checked += 1
            feasible += possible
    print(f"Tag matching: {checked} perturbations tested against exhaustive walk search; {feasible} realizable")
    v = Counter(word((1, 2, 3, 4), (1, 1, 1)))
    assert v == Counter(word((1, 3, 2, 4), (1, 1, 1)))
    inc = Counter({L(1): 1, R(3): 1})
    assert image_oracle(v + inc) and inc[L(1)] != inc[R(2)]
    print("Negative control: overlapping bands allow a perturbed edge to be re-paired")


def test_star_moves():
    v = Counter(word((1, 2, 3), (2, 5)))
    assert image_oracle(v)
    # Child using both a saturated endpoint and just part of a shared endpoint.
    u = Counter(word((1, 2), (2,)))
    assert image_oracle(v - u)
    a, fresh = 2, 4
    moved = Counter({(h, fresh if t == a else t): k for (h, t), k in u.items()})
    renamed = v - u + moved
    assert renamed[MARK] == 2
    assert {t for h, t in renamed if h in ("L", "R")} == {1, 2, 3, 4}
    assert not image_oracle(renamed)
    copy = Counter({L(1): 1, R(2): 1})
    assert image_oracle(v + copy)
    assert not image_oracle(v + Counter({L(1): 1}))
    print("Star moves: valid deletion and paired duplication; atom split and unpaired duplication rejected")


def components_without_fixed(vertices, fixed):
    components = []
    for v in sorted(vertices - fixed):
        if not components or v != components[-1][-1] + 1:
            components.append([])
        components[-1].append(v)
    return [set(component) for component in components]


def test_counting():
    tested = valid = tight = 0
    # Each vertex is saturated in child 0, 1, 2, or in no child (-1).
    # Minimal used sets contain saturated vertices and their successors.
    # Adding unsaturated uses cannot repair an invalid support.
    for m in range(5):
        vertices = set(range(m + 1))
        for bitmask in range(1 << (m + 1)):
            fixed = {i for i in vertices if bitmask & (1 << i)}
            components = components_without_fixed(vertices, fixed)
            for owner in product(range(-1, 3), repeat=m + 1):
                sats = [{i for i in vertices if owner[i] == j} for j in range(3)]
                sats = [s for s in sats if s]
                tested += 1
                if not all({i + 1 for i in s if i < m} <= s | fixed for s in sats):
                    continue
                valid += 1
                assert len(sats) <= 2 * len(fixed) + 1
                tight += len(sats) == 2 * len(fixed) + 1
                # A second counting proof: a clean child touches a component
                # of the path minus fixed vertices and owns its terminal vertex.
                clean = [s for s in sats if not s & fixed]
                identities = [next(j for j, p in enumerate(components) if min(s) in p)
                              for s in clean]
                assert all(max(components[j]) in s for s, j in zip(clean, identities))
                assert len(set(identities)) == len(clean)
    assert tight
    print(f"Sibling bound: {tested} configurations, {valid} admissible, {tight} tight")


if __name__ == "__main__":
    test_machine()
    test_matching()
    test_star_moves()
    test_counting()
    print("PASS: all finite exact checks")
