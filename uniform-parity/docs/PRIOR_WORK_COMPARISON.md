# Focused comparison of uniform attention-only parity

Reviewed 12 December 2026 against the five version-pinned primary sources requested in `Next_Codex_Research_Task.md`.
This consolidates the supplied [completed comparison](../evidence/received/novelty/UNIFORM_CANDIDATE_PRIOR_COMPARISON.md) and checks the construction details that could change a direct-subsumption judgment.
It is not a general literature survey or a priority certificate.

## Judgment

**Recommended category: a defensible new simultaneous resource statement, within this focused comparison.**
The inspected constructions do not directly supply the whole fixed-parameter, two-layer, one-head-per-layer, no-MLP, linear-readout, constant-margin statement.
The defensible mathematical contribution is the direct reciprocal-to-cubic-address composition and its all-length error bound, rather than either ingredient alone.
The composition is simple and closely related to existing counting and lookup ideas, so the comparison does not establish a large conceptual advance or first-ever priority.

## Matched resource comparison

Here `n` counts input bits, except that the CountAttend paper counts its query within the input sequence.
Our construction adds one dedicated query token, giving `N = n + 1` positions; Xie's parity constructions use the final input token as the output position.
“Fixed” means one choice works across all lengths, including embeddings, matrices and readout, with positions obtained by restricting one fixed function of position.
Head widths below are the published parameterizations, not claimed minimal implementations; sparse projections can often be compressed.
“Unspecified” is a reporting limit, not an impossibility result.
Description cost separates a finite symbolic rule from storing its values and executing real arithmetic.

| Construction and exact location | Fixed parameters across n | Positional rule, growth and task features | Heads per layer | Layers | Residual width | Head width | MLP and readout | Masks | Arithmetic | Margin | Total description cost |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| This supplement: [UniformModel](../proof/UniformModel.lean), `witness`, `witness_layers_uniform`, `witness_margin` | Yes; two distinct fixed blocks, fixed embeddings and readout | `PE(j) = (0,0,(j+1)^2,(j+1)^3,(-1)^(j+1),0,0)`; cubic growth; parity feature | 1 | 2 | 7 | 2 | None; no LN; linear readout, threshold 0 | Any defined `Mask` with final query seeing every position, including itself; full and causal included | Exact reals; β = 1 | Signed score > 1/2, every n and input | O(1) symbolic matrices/rule; materialized integer PE O(N log N) bits; exact-softmax bit cost unspecified |
| [Xie et al. v1](https://arxiv.org/html/2612.12433v1), Theorem 3, E.4 | Yes; shared block | `log(2⌈j/2⌉−1)`, position markers; optional `j^-2`; logarithmic growth, odd-count candidates | 1 | 2 loops | 18 or 19 | 18 or 19 nominal | ReLU tents; linear final coordinate | Full | Exact reals | ≥ 1/(100n²) | Fixed formulas/weights; finite-bit cost unspecified |
| [Xie et al. v1](https://arxiv.org/html/2612.12433v1), Proposition 2, E.5 first construction | Matrices shared/fixed; PE depends on n | `72ni`, `−36i²`, `(-1)^i/n`, `1/(2n)`, `−μ_n`; quadratic maximum | 1 | 2 loops | 9 | 9 nominal; two active Q/K coordinates | No intermediate MLP; final one-ReLU readout | Full | Exact reals | Stated ≥ 0.9999/n | Fixed formula using n; finite-bit cost unspecified |
| [Yehudai et al. v3](https://arxiv.org/html/2407.15160v3), §3.1, §4.2, Appendix B, CountAttend | No fixed all-length construction; inversion width/logits grow | Tagged last occurrence `1[i=n]`; bounded marker, query-specific | 1 | 1 | d > log m; numeric width unspecified | Q/K d; value D = d | Inversion MLP, O(n) width; count output | Full query attention | p-bit model; large-logit approximation | Count recovery, not parity margin; numerical bound unspecified | O(n) MLP width; logits scale log n; complete bit cost unspecified |
| [Hsu and Xu v1](https://arxiv.org/html/2608.04243v1), §1.2, §5, Theorems 2–3, Lemma 9 | Fixed-n construction; reciprocal values explicitly use 1/n | None in this binary symmetric representation | H, with DH ≥ n for parity | 1 | Unspecified; head-output representation, not a residual architecture | Value d ≤ min(D, 2 max(1,⌈log₂H⌉)+2); Q/K dimension unspecified | Degree-D polynomial threshold readout | Query attends all inputs | Exact reals in XOR result | Sign representation; uniform numerical margin unspecified | H or D grows; polynomial coefficients/bit cost unspecified |
| [Kozachinskiy, Steifer and Wałęga v3](https://arxiv.org/html/2602.05896v3), §2, Theorem 8 and its final proof paragraphs | Yes | Polynomially bounded; includes log i, i¹⁰, reciprocal/correction coordinates, alternating signs and modular indicators | Fixed even M > 2/c; numeric M unspecified | 4 | Fixed d; numeric d unspecified | d in the stated model; numeric d unspecified | Input and final ReLU FFNs; final classification | Full or causal | Exact reals | Correct classification; all-n numerical bound unspecified | Fixed construction; M and numeric dimensions unspecified; finite-bit cost unspecified |
| [Viswanathan et al. v1](https://arxiv.org/html/2610.25341v1), §2.2 Theorem 5/Corollary 2, Appendix D | Fixed-n representation; no common all-n parameter set asserted | Additive token/position embeddings; unrestricted position values, no common growth formula | n necessary and sufficient for n-bit parity | 1 | Unrestricted; exact numeric width unspecified | Unrestricted; exact numeric width unspecified | None; linear threshold, no LN | Dedicated final query sees all n+1 positions | Exact reals | Exact classification; numerical bound unspecified | n heads; embedding/width/bit costs unrestricted |

The PE storage estimate in our row is an accounting inference: integer coordinates bounded by N³ need O(log N) bits each when stored explicitly.
It is not an execution precision theorem, a claim of constant total memory, or a claim of constant runtime.
In particular, the alternating sign is task structure supplied by the positional rule, and cubic coordinates grow without bound.

## Does an inspected construction directly adapt to the whole statement?

The closest direct lookup uses the count average and length-scaled keys; moving length dependence between matrices and PE does not remove it.
Removing a final zero-count correction or rescaling labels is also insufficient to establish the whole uniform statement.
The uniform alternative instead uses nonlinear tents, so deleting those operations does not preserve its proof.
These are construction-level differences, not a proof that every possible adaptation fails. [Xie, E.4–E.5](https://arxiv.org/html/2612.12433v1).

Reciprocal count information is established prior work: CountAttend follows it with an inversion MLP, while Hsu and Xu explicitly realize reciprocal-affine count functions and then polynomial postprocessing.
Those results deserve credit for the representation mechanism; neither supplies this two-layer cubic-address composition. [Yehudai, Appendix B](https://arxiv.org/html/2407.15160v3), [Hsu and Xu, §1.2 and §5.3](https://arxiv.org/html/2608.04243v1).

The proposed replacement can be assessed directly in the [scalar source](../proof/UniformScalar.lean), rather than inferred from the absence of matching theorem wording.
For `k` ones, let `a = k + 1`, `N = n + 1`, and let the first head return

\[
t = \frac{1}{a+(N-a)e^{-8N^2}}.
\]

The second head's two-coordinate dot product is

\[
s_t(r) = 12r^2-8tr^3, \qquad r\in\{1,\ldots,N\}.
\]

At the ideal reciprocal, direct algebra gives

\[
s_{1/a}(r)-s_{1/a}(a)
= -4(r-a)^2-\frac{8r}{a}(r-a)^2
\le -4(r-a)^2.
\]

Thus the reciprocal addresses `r = a` without first constructing `a` by inversion or a nonlinear readout.
The actual proof bounds the nonzero reciprocal contamination uniformly, preserves a quadratic gap, and bounds the entire softmax tail independently of sequence length.
`UniformAttention.MatrixModel.witness_score` connects this scalar argument to the literal matrices; `witness_margin` supplies the advertised >1/2 margin.
This composition and its simultaneous constraints are the specific refinement being evaluated.

The four-layer uniform construction already combines counting, positional lookup and polynomially bounded positions.
Its final parallel-head and FFN combination matters to the comparison: it is not the same two-layer, one-head, no-MLP construction.
In v3, Theorem 8 is that upper bound; Theorem 3 and Corollary 4 give the multihead one-layer obstruction. [Kozachinskiy, Steifer and Wałęga, §3–4](https://arxiv.org/html/2602.05896v3).

The exact one-layer head law and its Lean formalization must also be credited.
They already establish that symmetric functions have head complexity equal to threshold degree, including n heads for n-bit parity, in their stated architecture.
The new upper bound does not make that lower bound or the existence of machine-checked attention theory new. [Viswanathan et al., §2.2–2.3 and Appendix D](https://arxiv.org/html/2610.25341v1).

## Scope of the conclusion

The result does not dominate every resource choice: the positional growth is larger than the logarithmic uniform comparator, and the two blocks do not share weights with each other.
It is an exact-real capability construction with a supplied parity feature, not a statement about learned weights, task-independent positions, bounded numerical state, or arbitrary-length float32/float64 correctness.
The supplied proofs and the exported subset should be judged separately from historical priority; a successful selected-subset build is not a build of the entire historical library.

The unresolved scientific questions are whether an equivalent simultaneous construction already exists outside this bounded comparison, how far the positional/task-feature assumptions can be reduced, and what finite-precision guarantee can replace exact arithmetic.
None is resolved by more parity examples alone.
No additional literature search or parity sweep was used to manufacture a novelty claim.

The version/location record and input hashes are in [the literature review receipt](../checks/literature/primary-source-review.json).
