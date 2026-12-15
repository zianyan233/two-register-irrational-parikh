# Reproduction and scope

The [paper](paper/main.pdf) uses Danieli’s Definitions 6 and 15. The grammar carries the marker in its second register and uses equality constraints only among slots of one production. The derivation proof establishes both inclusions for the same language. Five Lean 4.33.1 [axiom probes](lean/axioms.log) cover tagged matching, finding a contributing base, the marked-sibling bound, the level count and marker saturation, with standard axioms only. They do not mechanize either language model or the orbit-finite normal form. The standard-library Python replay checks both finite presentations against a word predicate on 301,771 words, plus 6,792 tag perturbations and 37,448 sibling configurations. Finite checks are not proofs of nonrationality.

From the repository root:

```sh
python3 -I -B verification/verify.py
(cd lean && lake exe cache get)
bash lean/verify.sh
(cd paper && pdflatex -halt-on-error main.tex && pdflatex -halt-on-error main.tex)
```

The manuscript is not externally peer reviewed.
