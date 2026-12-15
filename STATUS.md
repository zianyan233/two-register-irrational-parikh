STATUS: SOLVED

**Target:** Danieli, LICS 2026, §7, two-register rationality for
finite-memory automata and context-free grammars.

**Result:** No in both models. A deterministic two-register machine
and its right-linear two-register grammar generate the same language,
whose Parikh image is irrational in the paper's sense.

**Proof and artifacts:** [Paper](paper/main.pdf) ·
[LaTeX](paper/main.tex) · [Target audit](TARGET.md) ·
[Adversarial review](REVIEW.md) · [Lean source](lean/TaggedParikh.lean) ·
[Locked build](lean/build.log) · [Exact Python replay](verification/verify.log).

- The proof includes the two-register construction, tag matching,
  and the contradiction for arbitrary finite-depth rational expressions.
- The local adversarial review found no unresolved proof gap. No external
  peer review is claimed.
- The deterministic replay matched its recorded output byte for byte:
  301,771 automaton checks, 6,792 perturbations, and 37,448 sibling
  configurations, plus targeted star-operation checks.
- The locked Lake build exited 0, with zero errors and zero warnings.
  Five core theorems were axiom-audited: only `propext`,
  `Classical.choice`, and `Quot.sound` occur. The nominal normal form
  and the automaton/grammar correspondence are handled in the paper,
  not claimed to be formalized end to end.
- The three-page PDF was compiled from `paper/main.tex`, reopened,
  rendered, and visually checked on each page.

Local files only; nothing was pushed or sent.
