# Next Codex task: integrate the completed uniform result and prepare its scientific explanation

## Objective and authority

RC4 is already published. The next outcome is a reproducible, accurately positioned research supplement and one compelling demonstration. Use the completed research in `Noumenal_Research_Package.zip`; do not restart a general audit or create another release candidate merely to show activity.

Proceed autonomously with reversible local work, a separate branch/worktree, proof checks, CPU experiments and draft writing. Keep existing authorship and source history. Return a concrete contribution paragraph and reviewable demonstration for Ayush's review. No paid compute is needed for this task. No external messages have been authorized by this handoff.

## Completed input: use it

- `uniform_formal/UniformScalar.lean` and `UniformModel.lean` are already freshly checked with Lean 4.31.0, exact Mathlib pin `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`, and warnings treated as errors.
- Scalar SHA: `a865b353bc38846fc402a556d22ed07fd635f2253a3c676c6a3f1b94f29cc02e`.
- Model SHA: `a1bb487bd7f280b53eca7c20d23da95ca38acf2636c7256397f7f471b1e8bab3`.
- The result is for every input length and every bit input. It uses the same pair of fixed attention layers at every length, one head per layer, residual dimension seven, head dimension two, no MLP/LN, linear readout, β=1, and exact-real signed margin >1/2.
- PE is explicit and fixed: quadratic/cubic position coordinates and an alternating parity feature. It grows without bound and contains task structure.
- Final receipts and source mappings are included. Thirteen selected modules, including eight original modules and the three RC4 refinement files, were freshly checked. This is not a build of the entire historical library.
- Both the old and new literal matrix programs have been executed, including full all-token forwards. Float32 failures are actual observations. See the two numerical reports and the source-alignment audit.

## 1. Integrate a minimal reproducible proof subset

Use the recovered exact internal revision `54ab74cfc5c3b905f36efe60740b3f5531fe7d42` and the source mapping in the package. The original eight source modules are dependencies, not newly authored files; preserve their bytes and credit.

The new upper bound depends on `GaussianMargin`, `HeadDepth.Model`, its two Lipschitz/softmax dependency modules, and public Mathlib. The broader one-layer consequence additionally uses the remaining five `HeadDepth` modules. The three existing refinement files can be taken byte-for-byte from the frozen RC4 archive. A portable staging script is included so those source inputs can remain separate rather than copying the private repository into this handoff.

Prepare the smallest public-source export needed for reproduction in a reviewable branch. Include exact dependency pins, license/credit, source hashes, a build command, printed axioms for the advertised statements, and the input-format/position/mask conventions. Do not describe a successful selected subset as a full-library verification. Keep the RC4 archived PDF and frozen history intact.

## 2. Use the completed comparison to finalize the contribution

Start with these primary sources and locations:

| Source | Required comparison |
| --- | --- |
| Xie et al., <https://arxiv.org/html/2612.12433v1>, E.4 | Fixed-weight, length-independent two-loop parity with MLPs and logarithmic-growth positions |
| Same, E.5 | Attention-only Gaussian count lookup with length-dependent positions and final ReLU |
| Yehudai et al., <https://arxiv.org/html/2407.15160v3>, Appendix B | Reciprocal-count attention followed by inversion MLP |
| Hsu–Xu, <https://arxiv.org/html/2608.04243v1>, §1.2 and §5 | Reciprocal-affine count representations |
| Kozachinskiy–Steifer–Wałęga, <https://arxiv.org/html/2602.05896v3> | Current multihead one-layer obstruction; uniform polynomial-PE construction with FFNs |
| Viswanathan et al., <https://arxiv.org/html/2610.25341v1> | Credit the exact one-layer head law and existing formalization |

The package already contains the primary-source comparison and a reviewable contribution paragraph in `Contribution_and_Demo_Draft.md`. Use those as the starting point. Consolidate one matched table with the same fields in every row: fixed parameters across n, positional rule/growth/task features, heads, layers, residual width, head width, MLP/readout, masks, arithmetic, margin and total description cost. Resolve a specific mismatch only if it could change the judgment about a direct adaptation yielding the whole statement. Treat an absence of an identical theorem statement as insufficient to establish novelty; do not restart an open-ended general search.

The defensible potential contribution is the direct reciprocal-to-cubic-address composition under the simultaneous no-MLP and uniformity constraints. Do not claim reciprocal counting, parity in two layers, or count-to-position lookup was invented here.

Return a specific novelty judgment: directly subsumed; useful independent refinement; or a defensible new simultaneous resource statement. Support the chosen judgment with the actual constructions. If another close proof settles it, stop adding parity experiments and update the contribution paragraph.

## 3. Reproduce only the decisive numerical cases and prepare one demonstration

Use `matrix/matrix_lookup.py`, `matrix/confirm_mechanism.py` and `uniform_numeric/uniform_matrix.py`. They retain the exact hashes of the executed versions; their original source-path assumptions are recorded. If adapting paths, save a small diff and new implementation hash. Do not silently rewrite historical receipts.

Reproduce the full all-token RC4 case n=8192, k=4096, parity, β=1, λ=2, in float32 and float64, including the two highest attention addresses. Reproduce the new uniform all-ones case n=k=4096 in both dtypes. Record NumPy/BLAS/kernel versions and reduction settings. The previous outputs are observed references, not universal platform-independent required numbers.

The long exploratory sweeps are explicitly query-dependency-pruned. Present the decisive full-network results as such. The new experiment's `ideal_cubic_reference` omits the exponentially small contamination term; it is an ideal diagnostic, not an arbitrary-precision implementation of the exact formal scalar expression.

Prepare one local visual demonstration using the supplied 55–65 second storyboard: show the seven-coordinate architecture, fixed matrices across n, the statement and proof status, correct parity output, then the recorded or newly executed float32/64 divergence with the attention maximum visibly shifting. Label stored results and live computations. The included plot depicts the RC4 n=8192 case; the new construction's n=4096 demonstration must use its own saved trace. Keep the full assumptions one click away and the most material ones on the demonstration itself.

## Reviewable output

Return:

1. One contribution paragraph, with explicit attribution and scope.
2. A minimal proof export and one-command reproduction, with final successful logs and hashes.
3. The precise prior-work comparison and your selected novelty judgment.
4. One working local demonstration plus a short proposed post/video script linked to evidence.
5. A compact list of actual unresolved scientific questions; distinguish those from routine integration tasks.

The campaign should explain a concrete result and what it changes. Suggested starting question: “What does a proof of a transformer's capability actually guarantee?” Do not use “LLMs cannot reason,” “we solved the limits of intelligence,” predicted viral reach, or journal acceptance as conclusions from this result.

No large training sweep is justified by this handoff. A training experiment would need a question that these constructed weights do not already answer, matched resources, predefined evaluation and a bounded budget. Further release work is justified when the scientific supplement is ready for review.
