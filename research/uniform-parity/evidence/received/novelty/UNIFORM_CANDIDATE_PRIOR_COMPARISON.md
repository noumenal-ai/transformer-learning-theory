# Focused prior comparison for the reciprocal-count candidate

12 December 2026. This note concerns the new construction developed during this research turn, not the theorem already published in RC4. The scalar proof and literal matrix bridge have now passed fresh Lean 4.31.0 checks with warnings treated as errors. Historical novelty remains a candidate claim; no priority or practical learning claim is made here.

## Candidate being compared

The model fixes both attention blocks across all sequence lengths, with residual coordinates for bit, query marker, r^2, r^3, a fixed positional sign, reciprocal count, and output. The first head sharply selects the one-bits plus the query marker. At the final query it produces

\[
t=\frac{1}{k+1+(n-k)e^{-8(n+1)^2}}.
\]

The second head uses the score

\[
12r^2-8tr^3.
\]

At the ideal reciprocal t=1/a, a=k+1, its difference from the score at r=a is

\[
-12(r-a)^2-8(r-a)^3/a\le -4(r-a)^2,
\]

for the admissible positive integer addresses. A fixed alternating positional feature supplies parity labels. The kernel-checked statement has fixed weights, an explicit length-independent polynomially growing encoding, two one-head blocks, no MLP or layer normalization, linear readout, and a uniform exact-real margin greater than one half.

## Closest mechanisms and what is distinct

| Prior | Relevant mechanism | Relation to this candidate |
|---|---|---|
| [Yehudai et al., 2407.15160v3](https://arxiv.org/html/2407.15160v3), Appendix B | Match the query token, read the weight on a tagged occurrence, and obtain approximately the reciprocal of its count. Their next operation uses an inversion MLP. | The first head is closely related to this established mechanism. The potential new step is directly using the reciprocal to address a count-indexed position, avoiding explicit inversion and an MLP. This is a different task and set of positional assumptions, not a refutation of their lower bounds. |
| [Hsu and Xu, 2608.04243v1](https://arxiv.org/html/2608.04243v1), Section 1.2 and Section 5 | Attention representations using reciprocals of affine functions of Hamming weight, with polynomial postprocessing. | Reciprocals of counts are explicitly standard in the literature. Novelty must concern the full uniform attention-only composition, not the reciprocal representation in isolation. |
| [Xie et al., 2612.12433v1](https://arxiv.org/html/2612.12433v1), Appendix E.4 and E.5 | The length-independent two-loop construction uses MLP tents; the no-intermediate-MLP construction uses length-dependent Gaussian keys and a final ReLU. | The candidate appears to remove both of these particular dependencies simultaneously. The prior does not, in the inspected statements/proofs, directly supply the reciprocal-to-cubic address construction. |
| [Kozachinskiy and Steifer, 2501.02535](https://kozmath.github.io/papers/tran_parity.pdf); [Kozachinskiy et al., 2602.05896v3](https://arxiv.org/html/2602.05896v3) | Uniform count-to-position constructions in models with ReLU processing; polynomial-growth positional encodings in the latter. | These already establish uniform parity more broadly. The candidate's potential contribution is the more restrictive no-MLP architecture and explicit simultaneous resource bounds. |
| [Chiang, Cholak and Pillay, 2301.10743v3](https://arxiv.org/pdf/2301.10743), Section 3 and constructive proof | General logical counting simulations in standard attention plus ReLU feedforward models. | Their theorems do not immediately provide the proposed two-block no-MLP construction. Generic logical expressivity is not an exact resource match. |
| [Salzer et al., The Counting Power of Transformers, ICLR 2026](https://proceedings.iclr.cc/paper_files/paper/2026/file/2d663ddbad415a8105473a9e7f048da1-Paper-Conference.pdf), model definition and polynomial multiplication gadgets | Semialgebraic counting constructions use ReLU processing; the relevant no-position characterization is not a theorem for this positional model. | No direct subsumption located. Do not claim to overturn their no-position or hard-attention results. |
| [Hu et al., 2504.15956v2](https://arxiv.org/html/2504.15956v2) | Attention-only approximation for finite-length compact domains, with resource growth. | Does not automatically yield one fixed finite architecture with a quantitative margin at every length; a uniform compilation argument would be required. |

## Assessment

**This is a materially stronger theorem than the published RC4 refinement.** The mathematics and literal architecture bridge passed the fresh checks. The simultaneous uniformity, no-MLP restriction, simple growth bound and constant margin could support a defensible specific contribution. The inspected closest papers do not state that combination, and the exact reciprocal-to-cubic composition was not located by the targeted searches.

That is a bounded finding, not evidence that no one has published it, and not enough to call it a major result. Both ingredients are connected to established counting and lookup techniques. The strongest research story would explain precisely which earlier assumptions the construction removes, why that changes the interpretation, and which costs remain.

The positional sign is a fixed parity feature. It is not an arbitrary per-length target table, but it is still a task-relevant positional feature. Describe it explicitly. Do not say the candidate has no encoded labels or that it uses wholly task-independent positions. Likewise, fixed matrices do not imply bounded activations: cubic position coordinates grow with length. A constant exact-real output margin is not a finite-precision execution theorem or proof of trainability.

## Verification completed and remaining research questions

The fresh scalar proof handles the actual reciprocal error and a uniform tail bound. The matrix proof handles every input length and count, including zero, uses literal fixed matrices, and works for every `Mask` whose query sees the sequence (including full and causal attention). The checked sharpness parameter is beta = 1. The first head changes only the reciprocal coordinate, so the second head's key/value coordinates remain available under either masking convention.

Final matrix source hash: `a1bb487bd7f280b53eca7c20d23da95ca38acf2636c7256397f7f471b1e8bab3`. Receipt: `research_next/formal_checks/UniformModel.attempt-004.json`; log: `UniformModel.attempt-004.log`. The audited reciprocal, score-equivalence, margin and representation declarations use only `propext`, `Classical.choice`, and `Quot.sound`.

Before any first-ever wording, complete the exact E.4/E.5 comparison and obtain an external theory assessment; absence of a keyword match is insufficient. Keep the mathematical contribution claim distinct from the useful new Lean artifact. A subsequent equivalent prior construction would change priority and significance without negating the checked theorem. Finite-precision execution and learning remain separate questions.

## Retrieval record

- Yehudai primary HTML: `turn832471080view2`; Appendix B retrieval: `turn395736724view1` / `turn395736724view2`; current-version metadata: `turn156839875view3`.
- Hsu–Xu reciprocal-count discussion: `turn238665089view0`.
- Xie primary HTML: `turn561894277view1`; E.4/E.5 retrieval: `turn219937345view0`; metadata: `turn561894277view0`.
- Chiang–Cholak–Pillay PDF: `turn832471080view0`; FFN model retrieval: `turn663198515view2`.
- Counting Power proceedings PDF: `turn395736724view0`; ReLU model and gadgets: `turn366676710view1`.
- Earlier version-pinned references are in `SOURCE_REFERENCES.json`.

Searches included reciprocal/count/parity, inverse-count/parity, cubic/parity/attention, uniform/attention-only, plus direct inspection of the nearest existing proofs. No formal novelty certificate is implied.
