# Noumenal: the scientific result after RC4

Research decision and completed work, 12 December 2026.

## Decision

**The published release is a stable baseline. The next priority is the exact scientific contribution and a demonstration that makes it understandable.** Another release-readiness cycle would not address the main uncertainty. The work completed here advances both the mathematics and the implementation evidence.

There are three substantive outcomes:

1. **A stronger construction now has a fresh Lean proof.** One fixed pair of attention layers computes parity at every input length, under one explicit positional rule, with an exact-real signed margin greater than one half. The literal matrices are connected to the scalar argument inside the original `HeadDepth.Model`.
2. **The previously unexecuted RC4 matrix construction has been run.** Exhaustive small cases pass. Full-network float32 failures are confirmed and explained; the theorem remains correct over exact reals.
3. **The closest prior work changes the novelty assessment.** A paper submitted on 8 December is much closer to RC4 than the earlier comparison captured. The new uniform construction has a more specific potential contribution, but historical priority and major-result significance remain unresolved.

The practical decision is to pursue the uniform attention-only result as the next research lead, use the precision experiment as supporting evidence and an explanatory demonstration, and keep the language about general LLM limitations tightly scoped. This is real progress beyond packaging. It is not yet evidence of a field-defining result or likely journal acceptance.

## 1. What is now proved

For every number n of input bits, the construction computes whether their number of ones is odd. It uses:

| Resource | Exact condition |
| --- | --- |
| Attention depth | Two layers, with different fixed matrices in the two layers |
| Heads | One per layer |
| Residual coordinates | Seven |
| Head coordinates | Two |
| Token embeddings, matrices, readout, threshold | Fixed across all lengths |
| Positional encoding | One fixed formula: quadratic and cubic position coordinates plus an alternating sign |
| Other processing | Residual addition; no MLP or layer normalization; linear readout |
| Softmax scaling | β = 1 in the checked new construction |
| Input format | n bit tokens followed by one distinguished query token |
| Mask | The final query sees all positions, including itself; full and causal attention satisfy this |
| Guarantee | For every input and every n, correct sign with exact-real signed output margin > 1/2 |

The two layers are the same pair at every length. They are not weight-tied to each other. Width seven is a sufficient construction; no minimal-width theorem is asserted.

### Why this is stronger than RC4

RC4 supplies a separate construction for each length and each symmetric Boolean target. It includes a query coefficient proportional to n+1 and stores the target's n+1 labels in positions. The new parity construction removes the length-dependent matrix coefficient. Its positional rule is also independent of the input length, so the length dependence has not merely been moved from weights into the embedding formula.

It still contains parity of the position as a fixed feature. That feature is not the parity of the input, but it is task-relevant structure. The phrase “task-independent positions” would be incorrect. The cubic positional magnitudes grow without bound as n grows.

### Mechanism and proof outline

Write N=n+1, k for the number of input ones, a=k+1, and r=j+1 for the one-based address of position j. The seven coordinates are

`[bit, query_marker, r², r³, positional_sign, reciprocal, output]`.

Bit tokens have query marker zero; the final query has bit and query marker both one. The positional sign is positive exactly at odd j. The first head uses

\[
Q=(8r^2,0),\quad K=(bit,0),\quad V=(query\_marker,0).
\]

It writes only the reciprocal coordinate. At the final query this is exactly

\[
t=\frac{1}{k+1+(n-k)e^{-8(n+1)^2}}.
\]

The second head uses Q=(12·query_marker,−8t), K=(r²,r³), and reads the positional sign as its value. Its logit is

\[
s_t(r)=12r^2-8tr^3.
\]

At the ideal reciprocal t₀=1/a, the target-relative gap factors as

\[
s_{t_0}(r)-s_{t_0}(a)
=-4(r-a)^2-\frac{8r}{a}(r-a)^2
\le -4(r-a)^2.
\]

The actual reciprocal differs slightly from t₀. Its contribution to any target-relative logit gap is bounded above by

\[
8N^4 e^{-8N^2}<\tfrac14.
\]

Every non-target integer address is at least one unit away, giving a gap at most −(15/4)(r−a)². A Gaussian-tail estimate bounds all competing mass together and yields the signed readout margin greater than one half. The empty input is included. The independent paper derivation also gives a stronger constant, but the advertised checked declaration is the >1/2 statement.

The useful mechanism is that the second head uses a reciprocal count directly for positional addressing. It does not need an intermediate MLP to invert the reciprocal.

### Matched resource consequence

The credited one-layer lower bound says that parity on n bits requires at least n heads in this additive-position, linear-readout model. Therefore any fixed finite one-layer head budget H fails once n>H, even if its dimensions and parameters may be redesigned for each length. The new fixed two-layer construction succeeds for every n under the stated positional rule.

The exact lower-bound mapping is documented in `direction/RESOURCE_CONSEQUENCE.md`: `HeadDepth.degSign_parity`, `HeadDepth.degSign_le_headPerLayer_one`, and `HeadDepth.headPerLayer_le`; the exact nonzero-β minimum is `HeadDepth.headPerLayer_parity`. The lower bound is prior work, not a new contribution of this turn. The combined consequence is a mathematical deduction; no extra Lean wrapper for that deduction was added.

## 2. Verification completed here

The official Lean 4.31.0 distribution was hash-verified. Mathlib is pinned to `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`. Eight unchanged original source modules were recovered from the supplied source archive and freshly compiled. The three existing RC4 refinement modules were also freshly compiled. Finally, both new modules passed with warnings treated as errors.

**Thirteen selected modules passed in total.** This is a selected dependency closure, not a fresh build of the entire Transformer Learning Theory or historical TorchLean library.

| New file | Final SHA-256 |
| --- | --- |
| `UniformScalar.lean` | `a865b353bc38846fc402a556d22ed07fd635f2253a3c676c6a3f1b94f29cc02e` |
| `UniformModel.lean` | `a1bb487bd7f280b53eca7c20d23da95ca38acf2636c7256397f7f471b1e8bab3` |

The audited scalar gap/margin declarations and the matrix reciprocal, score-equivalence, margin and representation declarations depend only on `propext`, `Classical.choice`, and `Quot.sound`. Successful final logs contain no `sorryAx`. The archive retains earlier unsuccessful elaboration attempts as development history, clearly separated by their nonzero exit codes. Those failed attempts do not support any result claim.

The proof bridge establishes equality between the original model's score and the analyzed scalar score. A separate definition-level audit matched all eight numerical projection matrices, positional indices, token/query conventions, masks, residuals and readout to the final Lean source. The matrices have 112 dense slots and ten nonzero entries. The experiment's recorded matrix byte hashes match independent reconstruction.

## 3. Actual numerical execution and its limits

All new numerical work used local CPU. No Azure training, paid model calls or GPU runs were needed.

| Construction | Completed exhaustive full-network execution | Selected larger observations |
| --- | --- | --- |
| Published RC4 lookup | 10,920 forwards: n=0…5, every bit string and every symmetric target profile, full/causal masks, float32/float64; all correct | At n=8192, k=4096, a full float32 parity forward has the wrong sign; float64 is correct. Additional failures and reduction-order effects are recorded. |
| New uniform parity construction | 8,188 forwards: n=0…10, every bit string, both masks and dtypes; all correct | At n=k=4096, the all-ones float32 forward has the wrong sign; float64 is correct. Eight large full-network confirmations were performed. |

The new construction's minimum small-case signed margin was approximately 0.999329. All its projection matrix bytes were identical across tested lengths within each dtype. Selected float64 sweeps passed. These are finite execution observations, not an all-length floating-point guarantee or training result.

For the published construction's selected parity case, the signed margin changes from approximately +0.574197 in float64 to −0.063045 in float32. A rounded squared position creates a tie at the top of the attention distribution. All 8,193 formed top logits were independently reconstructed using rational binary32 rounding, conditional on the recorded first-layer mean. The BLAS mean accumulation and complete exponential/readout kernel were not independently certified by that reconstruction.

For the new construction's all-ones case, the raw score should be negative. It is approximately −0.999988 in float64 and +0.999329 in float32. The reciprocal is already accurate; large polynomial position terms and dot-product rounding move the maximum to the wrong adjacent position. This is a distinct implementation failure mechanism.

The long exploratory sweeps use explicitly labelled query-dependency pruning; the decisive examples were subsequently confirmed with every token state evaluated. Counts in the reports are forward-pass counts, not independent statistical samples. Repeated arrangement labels for the all-ones input describe one input, not several independent failures.

These results close the old “matrix program not executed” gap. They also establish that an exact-real output margin alone does not certify the stated floating-point implementation. They do not prove that every float32 algorithm or every transformer fails at these lengths.

## 4. Novelty: what the closest papers change

The primary-source comparison is in `novelty/DECISIVE_NOVELTY_REVIEW.md` and `novelty/UNIFORM_CANDIDATE_PRIOR_COMPARISON.md`. Its main conclusions are:

- **Xie et al., arXiv:2612.12433v1, submitted 8 December 2026**, Appendix E.5, already give two single-head attention-only loops using count-to-position Gaussian lookup, with length-dependent positions and a final ReLU. Our assessment is that RC4's broad existence result is plausibly a routine adaptation. The paper does not literally state the exact seven-coordinate, linear-readout theorem; that distinction is preserved.
- Their Appendix E.4 gives uniform parity with two single-head loops and logarithmic-growth positions, using MLPs. The new result trades those MLPs for a specific polynomial positional formula and direct reciprocal addressing. It is not an improvement in every resource.
- **Yehudai et al., arXiv:2407.15160v3**, Appendix B, already use a reciprocal-count attention mechanism followed by an inversion MLP. **Hsu–Xu, arXiv:2608.04243v1**, also discuss reciprocal-affine count representations. The reciprocal first stage itself is established technique.
- **Kozachinskiy–Steifer–Wałęga, arXiv:2602.05896v3**, strengthens the earlier version's one-layer obstruction to any constant number of heads and gives a uniform construction with polynomially bounded positions in a model with feed-forward processing. Comparisons should use v3, not the stale v1.

The inspected nearest proofs do not directly supply the complete new combination: fixed matrices and one length-independent explicit positional rule, two one-head blocks, no MLP or normalization, linear readout, and a constant exact-real margin. That supports a specific contribution candidate. It does not certify “first ever,” settle priority, or establish major-result significance. The meaning of a contribution depends on the simultaneous assumptions and costs, not only the number of checked declarations.

Primary links:

1. <https://arxiv.org/html/2612.12433v1>
2. <https://arxiv.org/html/2407.15160v3>
3. <https://arxiv.org/html/2608.04243v1>
4. <https://arxiv.org/html/2602.05896v3>
5. <https://arxiv.org/html/2610.25341v1> — credited exact one-layer result and formalization.

## 5. Priorities and decisions from here

### First: finish the exact novelty and significance case

The research question is now concrete: which assumption does the uniform no-MLP construction remove, and does that produce a previously unavailable resource statement? The comparison must align token conventions, positional growth/features, parameter uniformity, readout, masks, precision and margin. Merely searching for the theorem's wording is insufficient.

Prepare a contribution paragraph that remains true if the construction is an independent refinement. Then ask for focused expert criticism of the exact simultaneous statement. No outreach message has been sent. User authorization is required before sending messages to others; drafting the request and its attached proof summary is routine work.

If a direct prior construction is found, retain the checked formal artifact and numerical evidence, revise the novelty wording, and stop expanding parity demonstrations. The larger mathematical fallback is an explicit nonsymmetric superlinear head-versus-depth separation with polynomial total description size. That is a higher-risk research target, not a promised result or the immediate launch dependency.

### Second: make the existing proof and evidence easy to reproduce

Integrate the two checked modules with their exact dependency closure, source credit, fixed revisions and one-command checks. Reproduce the decisive full-network float comparisons once in the target environment. Different BLAS arithmetic may change a numerical boundary; record that difference instead of enforcing the previous failure length as a universal expected output.

The original eight source modules are already backed by the company's source repository and the supplied source ZIP. They should be exported deliberately with provenance when preparing the public proof subset. No unrelated private repository content belongs in that export.

### Third: build one clear demonstration and test its message

The strongest available demonstration is a transparent sequence: the tiny fixed construction, the all-length exact-real theorem, a working full-network forward, and a controlled float32/float64 divergence. A precise opening question is: **“What does a proof of a transformer's capability actually guarantee?”**

Show the assumptions and the measured computation together. The reason for numerical failure should be visible as attention shifting to a neighboring address. Label replayed measured results and freshly executed results accurately. The proof, code, complete counterexample and prior-work comparison should be directly accessible.

Virality is still untested. Use a small clarity test before a large campaign: ask readers to explain the result, identify its limiting assumption, and state what they found surprising. Engagement testing can guide presentation; it cannot validate novelty. A few enthusiastic reactions do not establish a predicted reach.

Journal work proceeds from the same scientific record. JMLR and Nature Machine Intelligence remain ambitions; neither the proof checker nor a launch page predicts acceptance. Avoid holding the public explanation hostage to a journal timetable, but match the public claim to the evidence already available.

## 6. Operating agreement

Routine source inspection, proofs, bounded CPU experiments, comparisons, draft writing and reproducibility work should proceed without repeated approval requests. The user reviews a small number of concrete outcomes: the final contribution claim, a reviewable campaign asset, and any material spending or external commitment.

Every iteration should either strengthen a theorem, eliminate a scientific ambiguity, measure a relevant behavior, or improve communication of an established result. Additional release mechanics only enter when an actual scientific update is ready to ship.

### Publication state

The live manifest and GitHub main commit were independently spot-checked and match source commit `3c51b56924c066da1188bb25447e2a9c73b42a62`. The user's complete deployment verification remains the publication record. This turn did not replay all hosted checks or mutate the public repository. The new uniform theorem and experiments are an unpublished research supplement in this package.
