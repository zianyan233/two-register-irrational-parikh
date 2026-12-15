# An Irrational Parikh Image with Two Registers

A deterministic two-register automaton has a Parikh image that is not
rational in the orbit-finite sense. A right-linear two-register grammar
generates the same language. This gives a negative answer to the
two-register **rationality** question for each model in [Danieli, LICS
2026, §7](https://doi.org/10.4230/LIPIcs.LICS.2026.35). It does not
classify all two-register Parikh images or settle whether the two models'
classes of images coincide.

The witness uses blocks consisting of a marker followed by repetitions
of a left-tagged atom and a right-tagged atom. Successive blocks share an
endpoint. At maximum atom diversity, spaced multiplicities make the
two tags of every edge recoverable after a bounded perturbation. This
forces any rational parse to have too many marked children under a
single finitely supported star.

## Artifacts

- [Paper (PDF)](paper/main.pdf) and [LaTeX source](paper/main.tex)
- [Exact source question and eligibility audit](TARGET.md)
- [Adversarial referee audit](REVIEW.md)
- [Lean 4 + Mathlib proofs](lean/TaggedParikh.lean) and [build log](lean/build.log)
- [Deterministic Python verifier](verification/verify.py) and [replay](verification/verify.log)

## Reproduce

```sh
python3 verification/verify.py
./lean/build.sh
(cd paper && pdflatex -halt-on-error main.tex && pdflatex -halt-on-error main.tex)
```

On a fresh Lean checkout, run `./lean/build.sh update` if dependencies
are missing. Both Lake operations acquire the same build lock.
The Lean audit covers the new finite-combinatorial core; the manuscript
contains the automaton/grammar proof and applies the published orbit-finite
normal form. The exact Python checks need only the standard library and
are not used in place of the universal proof.
