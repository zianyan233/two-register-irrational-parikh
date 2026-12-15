# An Irrational Parikh Image with Two Registers

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25224299.svg)](https://doi.org/10.5281/zenodo.25224299)

A deterministic two-register finite-memory automaton has a nonrational Parikh image in the orbit-finite sense. A two-register finite-memory grammar generates the same language. Distinct left and right labels force the required matching of endpoint counts.

**Problem source:** [LICS 2026 · Yoav Danieli, §7, p. 35:24, rationality with two registers](https://drops.dagstuhl.de/storage/00lipics/lipics-vol380-lics2026/LIPIcs.LICS.2026.35/LIPIcs.LICS.2026.35.pdf#page=24). This refutes universal rationality for both two-register models with a finite label set. It does not settle equality of the two full classes of Parikh images, nor the case restricted to a single label. In the grammar the marker atom is passed as a register, not tested as an atom constant in a production.

[PDF](paper/main.pdf) · [LaTeX](paper/main.tex) · [Lean](lean/TaggedParikh.lean) · [Verification scope](STATUS.md)

By Yuanhongde Wang ([ORCID](https://orcid.org/0009-0002-0915-1481)). AI tools assisted research, writing and verification.
