# Adversarial referee audit

**Disposition:** The counterexample answers the two-register rationality
question for both models. No unresolved mathematical gap was found in the
argument below. This is a local adversarial re-derivation with independent
Python and Lean checks, not a claim of external peer review. The separate
question of equality of the models' full Parikh-image classes is outside this
disposition.

## Model check

- **Unlicensed alphabet enrichment?** No. The published Definition 6 uses
  the product of a finite label set with the atoms. Three labels are allowed.
  They do not encode extra atom-valued memory. The marker has a fixed atom,
  and no endpoint can equal it.
- **Third register, nondeterministic global freshness, or an end test?** No.
  Check the table from each state: at a first or new block the unused slot
  can hold the marker atom. All updates produce a distinct pair, and there
  is no need to distinguish an atom from ones not currently in the pair.
  Only the completed-pair state accepts. The all-distinct condition is
  imposed on the proof witness, not on the recognized language.
- **Grammar model mismatch?** Each table row expands into exactly one
  labelled terminal and one registered nonterminal, with only equality
  constraints on the old registers, terminal atom, and new registers.
  The sole erasing production comes from acceptance. This fits Definition
  15 without an extra parameter or a stack holding extra registers.

## Irrationality check

1. **Count distinct atoms, not distinct tagged letters.** With (m)
   markers there are exactly (m+1) endpoint positions. An internal
   vertex may appear under two tags, but occupies one endpoint position.
   Equality in the support bound forces distinctness in *every* realization.
2. **Can the new realization re-pair counts?** Without disjoint bands, yes.
   With distinct endpoints, each tag present in the vector is fully
   contributed by a unique block. Every block contributes the same
   multiplicity to both of its tags. In the perturbation the original pair
   is the only possible pair in its band, regardless of the order in
   which the realizing word traverses the blocks. The exact walk
   enumerator includes a deliberate overlapping-band control that does
   re-pair tags.
3. **Why can only one base be added?** The original non-root node was a
   summand selected from its parent's star body. Its base alone is
   another allowed summand of that same body: keep the union index and take
   an empty repetition at the selected node. Add it without modifying its
   existing copy, siblings, or the root. This is stronger than simply
   duplicating a whole subtree; the latter could add markers.
4. **Can the star resupport itself after a rename?** Support is for the
   *fixed body*, not merely the set of atoms named in the child. The
   transposition fixes that support pointwise and fixes the marker atom.
   The surrounding derivation and other children are unchanged. A partially
   owned atom outside the support would be split into two atoms, contradicting
   maximal endpoint diversity. There is no assumption that the whole
   rational expression is equivariant under the transposition.
5. **Can deletion erase a marker without saturating an atom?** If the
   derived vector still belongs to the image, its support must fall by
   at least the marker reduction. If it has no markers at all, it is
   already outside the language. Saturation is equality of both tag counts,
   not just the positive count of a chosen label.
6. **What if all occurrences supporting an edge are in uncopyable nodes?**
   At most (m) bases have any marker because the total marker count is
   (m); add at most one root. These exceptional nodes account for at
   most ((m+1)D) copies of a letter. Each witness left tag has strictly more
   copies. Saturation then places a contributing copyable base inside the
   child in question. This is why both the root and base-size scaling
   are included in the proof.
7. **Independent counting argument.** Remove the fixed atoms from the
   linearly ordered witness path. There are at most (|C|+1) consecutive
   components left. A marked child saturating no fixed atom saturates at
   least one atom in some remaining component. It then saturates the
   component's rightmost atom, since a saturated atom forces use of its
   successor, and a used atom outside (C) must be saturated. No two
   such children can own the same component's rightmost atom. The other
   children consume distinct saturated fixed atoms, giving a total of
   at most (2|C|+1). This component proof is independent of the choice
   of the largest saturated index used in the paper and Lean.
8. **Do depth and width apply to precisely the right nodes?** Count only
   subtrees with positive marker mass. They form an ancestor-closed tree.
   With at most (2S+1) marked children per node and depth (h), the
   total marker count has the asserted geometric upper bound, irrespective
   of how many unmarked children there are. The witness is chosen after the
   expression's uniform (D,S,h) bounds, not before them.

9. **Are the support bounds uniform over infinitely many choices?**
   At each union, adjoin the finite support of its choice function to
   an orbit cover of its index set. Danieli's Lemma 2 preserves finiteness
   of the refined orbit cover. Choices in one refined orbit have equal base
   mass and their body expressions are carried into each other by atom
   permutations. Take a maximum over one representative of each refined
   orbit, inducting on the remaining height. This bounds the support sizes
   of the *actual selected bodies*, not just that of the top-level set.
   The argument uses a finite number of orbit types, not a finite number
   of atoms.

## Verification boundaries

- The Python recognizer is compared to a separate direct word parser.
  Vector membership is then checked by a separate exhaustive walk and
  exponent search. Finite tests also cover pruning, splitting,
  duplicating, repeated atoms and the alternate component argument.
- Lean checks tag matching, the exceptional-base budget, marked-child
  saturation, the sibling bound, and the per-level marker bound.
  It verifies unbounded mathematical statements, not just the test cases.
  The automaton/grammar correspondence and the instantiation of the published
  nominal normal form are proved in the manuscript, not formalized.
- The result does not depend on correcting any printing error, or on
  accepting a narrower interpretation of rationality than in the source.
