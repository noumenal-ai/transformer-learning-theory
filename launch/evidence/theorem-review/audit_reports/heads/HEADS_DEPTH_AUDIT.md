# HeadDepth source and significance audit

Prepared 12 December 2026. Source inspection of the six original HeadDepth modules at internal commit `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`; original files were not changed. After the parent rebuilt those modules, `AuditHeadDepth.lean` imported them under Lean 4.31.0 with `warningAsError=true` and successfully printed the selected signatures and axiom dependencies. The original module build remains documented by the parent audit; the selected declaration audit is documented here. New refinement work is clearly separated below.

## Assessment

This is a substantive improvement over the public hard-routing tent hierarchy as an attention-specific artifact. The model uses real softmax, additive embeddings, residual connections, matrix Q/K/V/O projections and a final linear threshold. The exact result is a head/depth tradeoff for symmetric Boolean functions. It does not establish a limitation of unrestricted transformers or deployed LLMs, and it is not a theorem about training.

The one-layer results are deliberately an independent formal reconstruction of Viswanathan, Dimitrov, Rocca and Sirikonda (2026), not a new result. The all-depth canonical grammar and the exact depth-at-least-two formulas are additional to the two closest inspected head-complexity papers. The two-layer upper bound itself is a count-and-positional-lookup construction; that mechanism has close precedents in transformer parity constructions. Historical novelty of this exact attention-only formulation remains unresolved. The defensible claim is an explicit, formal extension along the depth axis, with full resource qualifications, rather than first discovery of depth separation or parity computation.

Two refinements are now Lean-checked: a constant quadratic-logit coefficient with uniform signed margin, and a direct realization using seven residual coordinates and head dimension two. Both refine the supplied lookup witness without claiming new historical priority. The actual numerical arithmetic remains a separate question from these exact-real theorems.

## Exact model and declarations

All names below are in namespace `HeadDepth`. Input is `Cube n := Fin n → Bool`, followed by a dedicated query at `Fin.last n`; there are exactly n+1 positions. `Mask.query_sees` requires that final position to see every key. Other positions can have any fixed mask. Full attention and ordinary causal attention are included.

`Head.logit A β s i j = β * dot (WK * s_j) (WQ * s_i)`.

`Head.out` applies WO to the softmax-weighted WV values. `Layer.apply` adds all head outputs to the residual. There is no MLP, normalization, dropout or quantization. The readout is `dot w h_q - τ`, with label true iff the score is strictly positive.

`ScoreRealizable n β M hs S` existentially quantifies arbitrary finite residual/head spaces and a model of profile `hs` whose score is exactly S. Layer lists are top-first. `headPerLayer` minimizes the same number H in every layer; `headTotal` minimizes the sum over an arbitrary profile of the specified length. Zero projection heads are legal, so padding does not increase expressive power.

| Declaration | Exact content and scope |
|---|---|
| `Grammar.scoreRealizable_iff_prog` (namespace remains `HeadDepth`) | For `β ≠ 0`, any mask M and profile hs, `ScoreRealizable n β M hs S ↔ ∃ P r c, ∀x, S x = progScore M hs P r c x`. This is an exact canonical-feature normal form, allowing dimensions to grow. |
| `LinearFractional.scoreRealizable_one_iff` | For `β ≠ 0`, a one-layer H-head score is exactly a constant plus H admissible affine-fractional atoms. The admissibility conditions match the cited one-layer paper. |
| `ThresholdDegree.degSign_le_headPerLayer_one` | `degSign f ≤ headPerLayer β M 1 f`, including β=0. Positive denominators are cleared to obtain degree at most H. |
| `Symmetric.realizable_symm_two` | Given `hf : IsSymm f F`, `hβ : β ≠ 0`, and `M : Mask n`, concludes `Realizable n β M [1, 1] f`. |
| `Symmetric.headPerLayer_symm` | For symmetric f with C changes in F: depth 0 gives 0 for constants and infinity otherwise; depth 1 gives C; every depth ≥2 gives `min C 1`. |
| `Symmetric.headTotal_symm` | Same depth-0/1 cases, with `min C 2` total heads for depth ≥2. This distinguishes per-layer width from total active heads. |
| `Symmetric.headPerLayer_one_symm` | `headPerLayer β M 1 f = degSign f ∧ degSign f = changes n F`, under `β ≠ 0`. Explicitly identified in the source as Theorem 5 of arXiv:2610.25341. |
| `DepthAxis.headPerLayer_parity` | One-layer parity on n bits needs n heads; depth ≥2 needs `min n 1` per layer. Per-layer strictness starts at n=2; a strict total-head saving starts at n=3. |
| `DepthAxis.degSign_unbounded` | For any L≥2 and target m, there exist an input dimension k and f with one head per layer and `m ≤ degSign f`. The dimension grows with m; this does not assert unbounded complexity on a fixed input cube. |
| `DepthAxis.not_realizable_parity_beta_zero` | For n≥2, β=0 cannot realize parity at any depth/head profile. The proof uses the absence of MLP/nonlinear readout: all scores remain affine in the input bits. |

File prefixes in this table describe modules, not additional Lean namespaces. The real declaration is, for example, `HeadDepth.realizable_symm_two`, not `HeadDepth.Symmetric.realizable_symm_two`.

The eight core declarations from the final review—`scoreRealizable_iff_prog`, `headPerLayer_one_symm`, `realizable_symm_two`, `headPerLayer_symm`, `headTotal_symm`, `headPerLayer_parity`, `degSign_unbounded`, and `not_realizable_parity_beta_zero`—plus `exists_layers_of_prog` and `lookup_score` all passed an explicit dependency audit: only `propext`, `Classical.choice`, and `Quot.sound`. `AuditHeadDepth.check.log` also records the model contracts, dimension bridge definitions and lookup equations. `AuditHeadDepth.summary.json` contains the ten checked signatures and axiom lists; `AuditHeadDepth.check.json` records the command, version, source hash and successful exit status. No original dependency was rebuilt or modified during this audit invocation.

## What the witness actually computes

In `Symmetric.lean`:

1. `bottomProg` has a zero bilinear score. `lookup_bottom_query` proves that the query's averaged bit feature is μ=k/(n+1), where k is Hamming weight. The query contributes bit 0 to this average.
2. `topForm lam` gives each position j the score

   z_j = [2 λ (n+1) j] μ - λ j² = λ(2jk-j²).

   Only retained positional features of the keys are used. Consequently the construction works even when other positions' first-layer averages differ under a causal mask.
3. `lookupRead ν` stores ν_j=+1 when F(j)=true, and −1 otherwise. `lookup_score` proves

   S = Σ_j ν_j softmax(z)_j.

4. `realizable_symm_two` sets λ=n+1. `sign_sum_softmax` uses a generic gap bound: n exp(−λ)<1 ensures that the target position's exponential weight exceeds the sum of all non-target weights.

This is exact sign classification with a finite λ, not an infinite-temperature limit. It does not output ν_k exactly. It outputs a mixture with the correct sign.

The target labels are supplied as parameters. They are not learned inside this proof. The first layer computes a sufficient statistic; the second applies a target-specific nonlinear lookup through attention, while the final readout itself stays linear.

## Resource costs that must remain visible

### Width and memory of the checked construction

`Feat n []` has cardinality n+2: n+1 one-hot position indicators and one bit coordinate. Each layer with H heads multiplies the number of canonical coordinates by H+1. Hence

`card (Feat n hs) = (n+2) * Π_(H in hs) (H+1)`.

For profile [1,1], the supplied grammar-to-model converse chooses both residual and head spaces equal to `Feat n [1,1]`: **d_model=d_head=4(n+2)**. The exact `headPerLayer` theorem does not claim constant width.

Storing the canonical state at every token uses O(n²) coordinates. A dense representation of the two heads' four projection matrices has `8 * [4(n+2)]²` scalar slots, although this particular construction is highly sparse and has only O(n) nonzero prescribed entries. Dense slot count, free target parameters and nonzero count should not be conflated.

The n+1 target labels occur in the final readout on averaged one-hot positional features. It is fair to call this a positional answer table, but in the actual code the labels are readout coefficients, not initially copied into the positional embeddings. There are 2^(n+1) possible symmetric Boolean profiles, so arbitrary such profiles inherently require n+1 bits to specify. These bits are available to the construction.

### Parameter magnitudes and temperature

The grammar converse realizes each bilinear form by placing a β⁻¹-scaled form in WQ. Thus nonzero-β invariance is an unrestricted-parameter reparameterization statement. As β approaches zero the construction can use diverging weights. It is not invariance of a fixed model, not a finite-norm theorem, and not a behavioral phase transition.

The supplied λ=n+1 yields matrix coefficients of order λn² and logit ranges of order λn², thus order n³. A constant-λ refinement reduces this growth to order n²; it does not bound scores or Q/K norms independently of n.

### Precision and uniformity

The source works over exact real arithmetic. It makes no finite-bit guarantee for exponentials, accumulation, mean, logits, or the final score. The count is obtained from a mean whose adjacent possible values differ by 1/(n+1); preserving a constant error in the reconstructed count requires O(log n) fractional bits at this stage. This is only one stage of a numerical implementation.

The witness depends on n through dimensions, positional indexing, λ and coefficients, and on F through the answer table. It establishes a family of finite-length realizations, not one fixed parameter set that generalizes to arbitrary unseen lengths.

### Computation and training

There are n+1 input/query positions, no added reasoning tokens, and two attention layers. The formal model updates all positions. A specialized evaluator could prune unused computation, but no runtime, FLOP or equal-compute result is proved by these declarations.

Existence of the hand-designed weights says nothing about optimization, sample complexity, learning from examples, robustness of SGD or length generalization. A theorem with arbitrary f-specific positional/readout parameters should not be described as learning the table.

## Closest primary prior work

1. **Viswanathan et al. 2026**, https://arxiv.org/html/2610.25341v1. Full text inspected. Theorem 1 is the exact affine-fractional normal form for one layer with additive positional embeddings and unrestricted dimensions; Theorem 5 is H*(f)=threshold-degree(f)=C(F) for symmetric functions. The source expressly reproduces these results. The paper states its current scope is one layer, with multi-layer feature abstractions as a broader program. No two-layer theorem was found in that text. This supports describing the new library as an extension of that framework, while not establishing historical novelty over all literature.

2. **Hsu and Xu 2026**, https://arxiv.org/html/2608.04243v1. Full text inspected. Theorems 2–3 give the sharp head-count × polynomial-readout-degree threshold-degree tradeoff for symmetric Boolean functions in a position-free, fixed-query attention model. The depth-two lookup is not a direct instance of their polynomial-readout theorem, but their work already quantifies replacing heads with subsequent nonlinear computation. The restriction to a final linear threshold is therefore central to what is additional here.

3. **Chiang and Cholak 2022**, https://aclanthology.org/2022.acl-long.527.pdf. Primary Proposition 1 and construction inspected. They give a two-layer parity transformer using count information and positional structure; the construction uses feed-forward ReLU operations and length-dependent positional coordinates. Thus “two layers compute parity” and “count then position-indexed decision” are not new. HeadDepth's all-symmetric, attention-only, one-head-each statement has different restrictions.

4. **Kozachinskiy and Steifer, A completely uniform transformer for parity**, https://kozmath.github.io/papers/tran_parity.pdf. Primary construction inspected. Three layers, constant dimension, input-length-independent matrices and positional encoding; uses FFN operations and a positional ±1 answer pattern. It directly illustrates count-selected positional lookup. **Kozachinskiy, Steifer and Wałęga 2026**, https://arxiv.org/html/2602.05896v1, Theorem 2 gives four layers with polynomially bounded, length-independent positional encodings and both causal/full attention, using FFNs. These are stronger uniformity conditions than HeadDepth, not equivalent theorems.

5. **Sanford, Hsu and Telgarsky 2024**, https://proceedings.mlr.press/v235/sanford24a.html; https://arxiv.org/html/2402.09268v1. Full text previously inspected. Theorem 4.2 gives constant-width, one-head logarithmic-depth pointer doubling with logarithmic precision; Corollary 5.6 gives a depth/CoT/resource separation. These establish that sequential attention can save architectural resources, but do not state this exact symmetric-function head-count formula.

## New bounded refinement: constant coefficient and uniform margin

The following derivation is new work in this session, refining the supplied witness. Historical novelty is unresolved. **Both `GaussianMargin.lean` and `HeadDepthMarginBridge.lean` passed Lean 4.31.0 with `warningAsError=true`**. Their audited declarations depend only on `propext`, `Classical.choice` and `Quot.sound`. The reproducible commands, source SHA-256 hashes and output are in their respective `.check.json` and `.check.log` files. They do not change the original library. The bridge imports the unchanged original model/program definitions and proves the strengthened actual realization statement, rather than leaving it at a scalar-function calculation.

Subtract the common score λk². In exact arithmetic the relative weights are

`w_j = exp(−λ(j−k)²)`, with `w_k=1`.

For each positive integer distance r there are at most two positions. Since r²≥r,

`T = Σ_(j≠k) w_j ≤ 2 Σ_(r≥1) exp(−λr²) ≤ 2/(exp λ−1)`.

For any label profile ν_j∈{−1,+1},

`ν_k S ≥ (1−T)/(1+T) ≥ (exp λ−3)/(exp λ+1)`.

Therefore **λ=2 suffices for every n and every profile, with signed margin greater than 1/2** (the sharper displayed lower bound is approximately 0.523). This improves the witness's quantitative bound; it does not create a different function class or a new generic depth separation.

The checked core declarations are `HeadDepthRefinement.gaussian_tail_le`, `signed_margin_of_tail`, `gaussian_signed_margin`, `gaussian_margin_two`, `gaussian_sign_two`, `rawLookupScore_eq_gaussianScore` and `rawLookupScore_margin_two`. The last two prove exact-real equivalence to the original uncentered quadratic-logit formula and transfer the margin to that formula. They do not assert equivalence of floating-point evaluation orders.

The directly connected new model theorem is:

```lean
theorem HeadDepthRefinement.realizable_symm_two_uniform_margin
    {n : ℕ} {f : Cube n → Bool} {F : ℕ → Bool}
    (hf : IsSymm f F) {beta : ℝ} (hbeta : beta ≠ 0) (M : Mask n) :
    ∃ S : Cube n → ℝ, ScoreRealizable n beta M [1, 1] S ∧
      ∀ x, (1 / 2 : ℝ) < (if f x then 1 else -1) * S x
```

Its proof chooses `lookupProg 2`; uses `lookup_program_margin_two`; and invokes the source's unchanged `scoreRealizable_iff_prog`. This bridge retains d_model=d_head=4(n+2). The separately checked direct construction below gives the same score with smaller dimensions.

Final source hashes: `GaussianMargin.lean` SHA-256 `883b7caff77c37673fb46c6754e279597acb50294fbef9154bf1a0f0a3a6846c`; `HeadDepthMarginBridge.lean` SHA-256 `47896c0320b67f3f57a845e451bc8a589c03d58f54485da8fe262fa9ff19bafa`. Check durations were 4.462 seconds and 4.350 seconds respectively, excluding dependency preparation owned by the parent audit.

### Controlled count and logit error (mathematical derivation)

Suppose the count is k+δ, |δ|≤ε<1/2, and each logit acquires error e_j with |e_j|≤η. Relative to the target logit,

`z_j−z_k = −λ[(j−k)²−2δ(j−k)] + e_j−e_k`.

Let `a=λ(1−2ε)>0`. The non-target/target exponential-mass ratio satisfies

`R ≤ 2 exp(2η)/(exp a−1)`.

Whenever R<1, the signed score remains at least `(1−R)/(1+R)`. This is a sufficient certificate for explicitly bounded errors, not a blanket float32/float64 guarantee. The actual staged bilinear arithmetic may suffer cancellation; algebraically centering the logits changes floating-point evaluation order.

If only the mean μ=k/(n+1) is rounded to the nearest multiple of 2^(−p), then |δ|≤(n+1)2^(−p−1). Choosing `p ≥ ceil(log2(2(n+1)))` gives ε≤1/4. For λ=4 and η=0, the same >1/2 margin certificate applies. Other rounding stages require their own bounds.

### Checked direct constant-width realization

**`ConstantWidthLookup.lean` passed Lean 4.31.0 with `warningAsError=true`, exit 0**, in 5.234 seconds. Its three audited result declarations use only `propext`, `Classical.choice` and `Quot.sound`. SHA-256: `842c5e1e74a02f5f0058215f1d899b6cf9c76bb87630c6841babec24273b79e1`. The `.check.json` and `.check.log` record the command and result. No original source or dependency was changed or rebuilt for this check.

The model uses residual coordinates `[bit, mean, j, j², ν_j, 1, output]` and head dimension two. The first head has zero Q/K, reads the bit and writes its masked mean. At the last query this is exactly k/(n+1). Means at other positions may differ; the second keys and values ignore them. The second head uses key `(j,j²)`, query `(2λ(n+1)mean/β,−λ/β)`, value `(ν_j,0)`, and writes to `output`. Readout selects that coordinate at threshold 0. Layers are stored top first, as required by the original model.

`HeadDepthRefinement.ConstantWidth.witness_score_eq_raw` proves equality of this actual `HeadDepth.Model` score to the existing uncentered scalar formula for every λ, β≠0 and allowed mask. `witness_margin_two` imports the checked Gaussian margin at λ=2. The main result is:

```lean
theorem HeadDepthRefinement.ConstantWidth.symmetric_model_seven
    {n : ℕ} {f : Cube n → Bool} {F : ℕ → Bool}
    (hf : IsSymm f F) {beta : ℝ} (hbeta : beta ≠ 0) (M : Mask n) :
    ∃ A : Model n (Fin 7) (Fin 2), A.profile = [1,1] ∧
      (∀ x, (1/2 : ℝ) < (if f x then 1 else -1) * A.score beta M x) ∧
      Represents (A.score beta M) f
```

| Resource | Direct construction |
|---|---|
| Residual/head dimensions | Exactly 7 and 2, independent of n |
| Depth and head profile | Two layers, [1,1] |
| Attention projection storage | 112 dense scalar slots across both heads; eight are nonzero at λ=2 |
| Positional storage | n+1 vectors; ν_j stores the entire target's symmetric profile in one coordinate |
| Magnitudes | Positional j² grows as n²; query matrix coefficient is 4(n+1)/β at λ=2 |
| Count resolution | Adjacent means differ by 1/(n+1) |
| Uniformity | A separately constructed model for each n and target profile; no length-generalization theorem |
| Arithmetic | Exact real softmax and sums; no floating-point or training theorem |

The label table moves from the canonical readout into the positional embedding. This is a genuine dimension refinement of that witness, but constant width does not mean constant total storage or target-independent positions. At β=1, the displayed stored coefficients are integers of O(log(n+2)) bit length; this observation concerns parameters, not exact evaluation of exponentials and intermediate arithmetic. The existing reduced-equation CPU diagnostics are not automatically a benchmark of this new matrix construction: its floating-point multiplication grouping may differ.

## One bounded experiment / significance test

Run the exact recovered score program with λ=n+1 and λ=2, including its actual staged mean and bilinear arithmetic. For the nonnegative weights returned by a numerical softmax implementation, the worst-case signed linear readout over all label tables is `w_k − sum(j ≠ k, w_j)`. This reduces to `2*w_k − 1` only when the returned weights sum exactly to one; floating-point weights need not satisfy that equality. Use the former expression in numerical diagnostics, with the summation/evaluation arithmetic stated separately. It describes the mathematical readout of those returned weights; a subsequent floating-point value/readout reduction can introduce additional error. This profile bound avoids exponential label enumeration; a small exhaustive profile check can validate the implementation. Sweep declared n, all k for small n, and explicitly identified sampled k for large n; compare float32/64. Centered logits are a separately labeled arithmetic control. Apply controlled count/logit perturbations only under the stated certificate.

This experiment answers a falsifiable question: **does the newly certified exact-real margin survive the numerical arithmetic program, and what precision/magnitude costs are needed?** It directly strengthens the existing theorem, costs little compute, and can expose failure rather than merely displaying a selected success. It does not test learnability.

## Claim language

Safe after the parent build checks succeed: “We extend a recent exact one-layer head-complexity characterization to a layered attention-only model. For symmetric Boolean functions, a target-dependent construction reduces the required heads per layer from the profile's number of sign changes to one in each of two layers. The proof exposes its positional table, dimensions, real-arithmetic assumptions and readout restrictions.”

Safe after the new proof checks succeed: “For the explicit quadratic-lookup witness, we prove that a constant coefficient suffices with a uniform signed output margin, and test the actual arithmetic implementation.”

Now checked: “The same lookup score has a two-layer realization with one head per layer, seven residual coordinates and head dimension two, with signed margin greater than one half in exact real arithmetic. The target-dependent positional table and length-dependent coefficients are explicit.”

Avoid: first proof that two-layer transformers compute parity; general impossibility for shallow LLMs; depth beats arbitrary width; constant resources; finite precision verified merely because λ is finite; temperature-independent behavior of a fixed model; or training/learning guarantees.
