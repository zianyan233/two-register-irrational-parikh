module

public import Mathlib.Data.Finset.Max
public import Mathlib.Data.Finset.Card
public import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic

public section

namespace TaggedParikh
open Finset
open scoped BigOperators

/-- The two tags of an edge can only be paired within the same band. -/
theorem tagged_matching {m : ℕ} (n l r : Fin m → ℕ)
    (gap : ∀ i j, i < j → 2 * n i < n j)
    (hl : ∀ i, n i ≤ l i ∧ l i ≤ 2 * n i)
    (hr : ∀ i, n i ≤ r i ∧ r i ≤ 2 * n i)
    (paired : ∀ i, ∃ j, l i = r j) :
    ∀ i, l i = r i := by
  intro i
  obtain ⟨j, h⟩ := paired i
  rcases lt_trichotomy i j with hij | hij | hij
  · have := gap i j hij
    have := (hl i).2
    have := (hr j).1
    omega
  · simpa [hij] using h
  · have := gap j i hij
    have := (hl i).1
    have := (hr j).2
    omega

/-- At most one root and at most one exceptional node per marker need to be
excluded when looking for a duplicable base contributing to a tag. -/
theorem find_contributing_base {V : Type*} [DecidableEq V]
    (nodes exceptional : Finset V) (w : V → ℕ) (B M : ℕ)
    (hsize : exceptional.card ≤ M + 1)
    (hbound : ∀ x ∈ nodes, w x ≤ B)
    (htotal : (M + 1) * B < ∑ x ∈ nodes, w x) :
    ∃ x ∈ nodes, x ∉ exceptional ∧ 0 < w x := by
  by_contra! h
  have hsum : (∑ x ∈ nodes, w x) ≤ ∑ x ∈ nodes, if x ∈ exceptional then B else 0 := by
    apply sum_le_sum
    intro x hx
    by_cases he : x ∈ exceptional
    · simpa [he] using hbound x hx
    · simp [he, h x hx he]
  rw [← sum_filter, sum_const, smul_eq_mul] at hsum
  have hc : (nodes.filter (· ∈ exceptional)).card ≤ exceptional.card :=
    card_le_card (fun x hx => (mem_filter.mp hx).2)
  exact (not_lt_of_ge (hsum.trans (Nat.mul_le_mul_right B (hc.trans hsize)))) htotal

/-- The saturation sets of sibling children are disjoint. Every marked
child has a saturated vertex. A non-terminal saturated vertex forces the
child to use its successor; a used but unsaturated vertex must be fixed by
the common star body. These facts bound the marked siblings by 2|C|+1. -/
theorem sibling_bound {J : Type*} [DecidableEq J]
    (children : Finset J) (C : Finset ℕ) (sat used : J → Finset ℕ) (m : ℕ)
    (hne : ∀ j ∈ children, (sat j).Nonempty)
    (hdis : ∀ j ∈ children, ∀ k ∈ children, j ≠ k → Disjoint (sat j) (sat k))
    (hbound : ∀ j ∈ children, ∀ x ∈ sat j, x ≤ m)
    (hnext : ∀ j ∈ children, ∀ x ∈ sat j, x < m → x + 1 ∈ used j)
    (hfix : ∀ j ∈ children, ∀ x ∈ used j, x ∉ sat j → x ∈ C) :
    children.card ≤ 2 * C.card + 1 := by
  classical
  let bad := children.filter fun j => (sat j ∩ C).Nonempty
  let good := children.filter fun j => ¬(sat j ∩ C).Nonempty
  have hb (j : J) (hj : j ∈ bad) : (sat j ∩ C).Nonempty := (mem_filter.mp hj).2
  let pick (j : J) : ℕ := if h : j ∈ bad then (hb j h).choose else 0
  have hp (j : J) (hj : j ∈ bad) : pick j ∈ sat j ∩ C := by
    simpa [pick, hj] using (hb j hj).choose_spec
  have cb : bad.card ≤ C.card := by
    apply card_le_card_of_injOn pick
    · exact fun j hj => (mem_inter.mp (hp j hj)).2
    · intro j hj k hk eq
      by_contra ne
      exact (Finset.disjoint_left.mp
        (hdis j (mem_filter.mp hj).1 k (mem_filter.mp hk).1 ne))
        (mem_inter.mp (hp j hj)).1 (eq ▸ (mem_inter.mp (hp k hk)).1)
  have hg (j : J) (hj : j ∈ good) : (sat j).Nonempty := hne j (mem_filter.mp hj).1
  let top (j : J) : ℕ := if h : j ∈ good then (sat j).max' (hg j h) else 0
  have ht (j : J) (hj : j ∈ good) : top j ∈ sat j := by
    simpa [top, hj] using max'_mem (sat j) (hg j hj)
  have hc : good.card ≤ (insert (m + 1) C).card := by
    apply card_le_card_of_injOn (fun j => top j + 1)
    · intro j hj
      have hchild := (mem_filter.mp hj).1
      rcases lt_or_eq_of_le (hbound j hchild _ (ht j hj)) with hlt | heq
      · apply mem_insert_of_mem
        apply hfix j hchild _ (hnext j hchild _ (ht j hj) hlt)
        intro hcontra
        have hmax : top j + 1 ≤ top j := calc
          _ ≤ (sat j).max' (hg j hj) := le_max' (sat j) _ hcontra
          _ = top j := by
            have hj' : j ∈ good := hj
            symm
            exact dite_eq_left hj'
        omega
      · simp [heq]
    · intro j hj k hk eq
      change top j + 1 = top k + 1 at eq
      have e : top j = top k := Nat.add_right_cancel eq
      by_contra ne
      exact (Finset.disjoint_left.mp
        (hdis j (mem_filter.mp hj).1 k (mem_filter.mp hk).1 ne))
        (ht j hj) (e ▸ ht k hk)
  have hu : bad ∪ good = children := by
    ext j
    simp only [mem_union, bad, good, mem_filter]
    tauto
  have hd : Disjoint bad good := by
    apply Finset.disjoint_left.mpr
    intro j hj hk
    exact (mem_filter.mp hk).2 (hb j hj)
  have ha := card_union_of_disjoint hd
  rw [hu] at ha
  have hi := card_insert_le (s := C) (a := m + 1)
  omega

/-- If each parent has at most K marked children, the marked-node
counts are bounded by powers of K. The last inequality is the capacity
bound for the marker mass of an entire derivation tree. -/
theorem level_marker_bound (D K h : ℕ) (count mass : ℕ → ℕ)
    (hroot : count 0 ≤ 1)
    (hstep : ∀ j, count (j + 1) ≤ K * count j)
    (hmass : ∀ j, mass j ≤ D * count j) :
    (∑ j ∈ range (h + 1), mass j) ≤ D * (∑ j ∈ range (h + 1), K ^ j) := by
  have hpow (j : ℕ) : count j ≤ K ^ j := by
    induction j with
    | zero => simpa using hroot
    | succ j ih =>
      simpa [pow_succ, Nat.mul_comm] using (hstep j).trans (Nat.mul_le_mul_left K ih)
  rw [mul_sum]
  exact sum_le_sum fun j _ => (hmass j).trans (Nat.mul_le_mul_left D (hpow j))

/-- Deleting a child with a marker from a maximally diverse witness
must erase at least as many endpoint atoms as markers. -/
theorem marked_child_saturates (m marker erased : ℕ)
    (hm : marker ≤ m)
    (hbudget : (m + 1) - erased ≤ (m - marker) + 1) :
    marker ≤ erased := by omega

end TaggedParikh

#print axioms TaggedParikh.tagged_matching
#print axioms TaggedParikh.find_contributing_base
#print axioms TaggedParikh.sibling_bound
#print axioms TaggedParikh.level_marker_bound
#print axioms TaggedParikh.marked_child_saturates
