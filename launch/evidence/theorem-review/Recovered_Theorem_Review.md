# Noumenal: recovered theorem review and research decision

12 December 2026 · Assessment of the supplied sources and completed review-time work

## Decision

The recovered sources are materially stronger than the previously audited hard-routing witness. The best near-term scientific lead is an **exact attention head/depth characterization**, now strengthened with a **new Lean-checked constant-width realization and length-independent real decision margin**. The finite-pooling exchange law and fixed ModelStore development provide additional substantive formal results.

This is a credible basis for a carefully scoped research release. It is **not yet evidence of a field-defining discovery or a complete theory of transformer learning**. Historical novelty of the exact multilayer characterization is unresolved; the improved construction retains a target-dependent stored table and length-dependent numerical magnitudes; and there is no new learning experiment in this review. The remaining scientific work has become much more specific. Release engineering, proof count and stronger adjectives cannot settle those questions.

The source recovery gap is largely closed. The mixed formula is now explicitly mapped by a new downstream corollary, rather than being attributed to an unidentified historical declaration. The author's old unpublished working tree remains unknowable from this archive, but that does not prevent a new release from being based honestly on the supplied pinned sources and fresh checks.

## 1. Verification outcome

| Item | Fresh check result |
| --- | --- |
| Internal original source | 222 modules compiled with Lean 4.31.0 |
| Historical custom bridge closure | 12 original modules compiled with Lean 4.29.0 |
| New downstream proofs | Four files compiled: Gaussian margin, model bridge, constant-width realization and mixed exchange specialization |
| Selected axiom audit | 56 declarations; only `propext`, `Classical.choice`, `Quot.sound` where required |
| Original source fidelity | Every copied original source file remains byte-identical |
| Numerical checks | 43,690 small input/profile pairs; 2,568 selected conditions; one 16,385-logit independent arithmetic reconstruction |

The checks used two separate pinned Lean environments. Source bodies and original theorem statements were preserved. The internal build uses a scoped Lake wrapper because the supplied archive is not the complete private monorepo; it omits unrelated monorepo targets, documentation generation and native execution targets. Original library option overrides and the resolved public dependency pins were retained. Public Mathlib compiled dependencies were retrieved at their pinned versions; this review compiled the selected original local modules and new downstream proof files.

The axiom reports identify dependencies of the selected declarations. They are not a certification that every declaration in the entire source archive was audited. Compilation does not establish historical novelty, a correspondence with an unspecified manuscript revision, or that a formal model captures an intended deployed implementation.

### Source identity

- Uploaded source archive SHA-256: `065717835712b38fc2d9b359386bf681509ecfb69f3f314e90e23d348664f538`.
- Internal revision: `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`, Lean 4.31.0, Mathlib `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`.
- Historical customized TorchLean revision: `896f651255b0465c25cf4446e081139b9f98f571`, Lean 4.29.0, Mathlib `8a178386ffc0f5fef0b77738bb5449d50efeea95`.
- All 1,330 exported source/configuration files match their supplied byte counts, SHA-256 hashes, Git blob identities and path mappings. The historical subtree reconstructs Git tree `9737ea92a0e36729a9271e51856093d3fa901b55`.
- The 1,088 shared public-base blobs match; the two custom additions and fourteen omissions are explicitly recorded. The omissions do not intersect the historical public snapshot's 61-module NN import closure.

The content checks establish byte identity against supplied records. The public base's commit/tree correspondence was independently read. Private repository ownership and commit ancestry were not independently authenticated in this session, and the partial internal export does not reconstruct the entire private monorepo.

## 2. The strongest recovered result

The attention model has binary input tokens followed by a query position, additive token/position embeddings, real softmax, residual sums of attention heads and a final linear-threshold readout. The final query sees all positions. There are no MLP or normalization blocks, and dimensions and real parameters are unrestricted in the function-class definition.

For a symmetric Boolean function f(x)=F(|x|), let C count changes in F between adjacent Hamming weights. For every nonzero sharpness β, the recovered source establishes:

| Resource | Exact characterization |
| --- | --- |
| Minimum heads at depth one | C |
| Minimum maximum heads per layer at any depth ≥2 | min(C,1) |
| Minimum total heads at any allowed depth ≥2 | min(C,2) |
| Parity on n≥2 bits | n heads in one layer; one head in each of two layers suffices |

The original sources also connect the canonical attention-program grammar to the model and prove that zero sharpness collapses scores to affine functions, excluding parity on at least two bits in this no-MLP model.

This is more directly relevant to attention than the earlier tent-map routing example. Its exact lower-bound quantification is valuable: it rules out every one-layer parameter choice in the stated class below the required head count. It still measures **head complexity**, not all computational resources.

### What the realization spends

The first head computes μ=k/(n+1), where k is the number of input ones. The second scores position j by

\[
z_j=2\lambda(n+1)j\mu-\lambda j^2
    =\lambda(2jk-j^2).
\]

It combines signed labels ν_j∈{−1,+1}, supplied according to the target F. In the checked canonical model, these labels are in the final readout of averaged positional features.

The **original canonical realization** has model and head dimensions **4(n+2)**. Its dense matrix slots and all-position activation coordinates are quadratic in n; sparse nonzero parameters should be counted separately. It stores n+1 target labels in the readout and has length-dependent parameters and positional structure. The new construction below removes the growing feature dimension while retaining a supplied target table and exact-real arithmetic.

The source's β≠0 equivalence absorbs β⁻¹ into weights. It is unrestricted reparameterization, not invariance of a fixed network under temperature changes. The result supplies a family indexed by n and F, not one learned model that generalizes to arbitrary new lengths or arbitrary unseen label profiles.

## 3. A strengthening completed during this review

The original construction chose λ=n+1. We used the particular quadratic score structure to prove a uniform bound. Subtracting the common logit λk² in exact real arithmetic leaves weights

\[
w_j=e^{-\lambda(j-k)^2},\qquad w_k=1.
\]

For λ>0, at most two positions occur at each positive integer distance, giving the tail estimate

\[
T=\sum_{j\ne k}w_j\leq\frac{2}{e^\lambda-1}.
\]

For every signed target table, the returned score satisfies

\[
\nu_k S\geq\frac{1-T}{1+T}
\geq\frac{e^\lambda-3}{e^\lambda+1}.
\]

Thus **λ=2 works at every input length, with signed margin greater than 1/2**. The more precise lower bound is approximately 0.5231883. The new files `GaussianMargin.lean` and `HeadDepthMarginBridge.lean` prove the bound and connect it to the unchanged `HeadDepth.ScoreRealizable` model. This is an actual strengthened formal statement, not a numerical extrapolation.

The margin argument reduces the coefficient choice and its induced growth relative to the source. Uncentered logits can still grow as O(n²). This is a new refinement **relative to the supplied witness**; no claim of historical priority for the concentration argument is made.

### A direct constant-width realization also passed

We then constructed the actual attention matrices with **seven residual coordinates and head dimension two**, retaining one head per layer. `HeadDepthRefinement.ConstantWidth.symmetric_model_seven` in `ConstantWidthLookup.lean` proves both exact classification and the margin above one half, for every symmetric target, allowed mask and nonzero β.

The seven coordinates hold the input bit, intermediate mean, position j, position squared, target label ν_j, a constant one and the output. The first layer writes the mean. The second uses the mean to form its query, with keys (j,j²), and reads the positional label. Under a causal mask, the other positions can have different intermediate means; the second layer's keys and values ignore them. This is proved against the unchanged `HeadDepth.Model`, not merely a scalar analogy.

| Witness | Residual dimension | Head dimension | Target-table location | Coefficient λ |
| --- | ---: | ---: | --- | --- |
| Recovered canonical construction | 4(n+2) | 4(n+2) | Final readout | n+1 |
| New margin refinement through that construction | 4(n+2) | 4(n+2) | Final readout | 2 |
| New direct matrix construction | **7** | **2** | **n+1 positional label entries** | **2** |

Seven is a proved upper bound, not an optimal-dimension claim. Constant feature width does not make total stored information constant: the positional table grows linearly with n and depends on the target F. Positions include j², and the query coefficient includes 4(n+1)/β. The proof does not establish task-independent positional encodings, learning of the label table, fixed-precision robustness or fixed weights across lengths.

## 4. A numerical result that protects the claim

We evaluated the source-supported reduced equations on CPU. This was not neural training and not a full canonical-network forward-pass certification.

- **43,690** exhaustive small input/profile pairs, for n=0,…,7 at λ=2 in float64, all had signed margin above one half.
- **2,568** additional numerical conditions varied size, count, bit arrangement, coefficient, arithmetic and dtype. All counts were tested at n∈{2,4,8,16,32,64,128}, using the prefix pattern only. The larger tested lengths used five specified counts and three patterns.
- A separate implementation reconstructed all **16,385** formed logits of one selected float32 case using exact rational binary32 round-to-nearest-even arithmetic.

In that independently reconstructed case, n=16,384, k=8,192 and λ=n+1. Five indices, j=8,190,…,8,194, share the maximum formed logit. Even exact real softmax of those rounded logits gives the target less than one fifth of the mass. The valid symmetric label profile +1 at k and −1 elsewhere therefore produces a negative answer; the executed float32 score is about **−0.600000024**.

The main sweep also records a failure at the new λ=2 for the same n, k and prefix input: four maximum logits and a score about **−0.500041962**. The separate rational reconstruction covers the λ=n+1 case. These observations show why a strong exact-real margin alone does not certify a direct floating-point implementation.

The error occurs while forming large logits: distinctions have already been lost before stable softmax is applied. A centered reference succeeds, but it uses a different sequence of floating-point operations. That control must not be described as the unchanged program. The new seven-coordinate matrix realization is also an exact-real theorem, and its dot products can group operations differently from the tested reduced equations. These numerical results are not a full-network benchmark of that new realization.

The numerical audit also corrected an initially misleading measurement. Multiplying the stored mean by n+1 in float32 can round to the exact integer k while concealing a small effective count error. The final records compute that effective count with an exact rational representation of the stored mean. The worst label margin uses w_k−Σ_{j≠k}w_j rather than assuming returned floating weights sum exactly to one.

The separate computational reviewer was another audit agent, not an external human referee. The full check code and exact intermediate values are included so that the arithmetic result can be inspected independently.

## 5. Exchange law and the mixed formula

The recovered exchange theorem is a coherent, constructive result for finite commutative pooled inference. Its bound concerns the height of an **observational quotient**: two states are equivalent only when every future continuation produces the same readout. With a generated finite meet task and correctness on all finite histories, the height minus one is bounded by the sum of coordinate idempotent heights minus one.

The mixed expression is now explicit:

\[
\mathrm{Feasible}(n,b,W,k)
\iff k\leq W\ \land\ n\leq(b^k-1)+(W-k)(b-1),\quad b\geq1.
\]

The new `MixedExchange.lean` instantiates the original heterogeneous-channel theorem with one channel of budget b^k and W−k channels of budget b. It also supplies attainment and observable-refinement bounds.

The key correction is architectural: **the joint block may change its update operation**. Merely reading k independently updated coordinates together does not produce the larger chain. Both designs have b^W raw storage combinations. The source itself proves that arbitrary survivor-set tasks need the same number of binary coordinates in independent and coupled interfaces, so the exponential difference is specific to the chain task.

The QLA bridge does prove that its specified left-fold recurrence equals pooled aggregation under lawful stored arithmetic. But “lawful” includes associativity and commutativity, and correctness covers every finite history. Exact real addition is not finite; ordinary floating addition is not generally associative. The abstract attaining QLA construction also permits arbitrary feature writes, products and readout. These are meaningful scope conditions, not an error in the theorem.

## 6. ModelStore: what the characterization means

The ModelStore program concerns a fixed finite ordered list of candidates, a fixed decoder and first-consistent selection. Its nine-property record combines pooled implementations, state minimality, revision bounds and stabilization. Several conditions occur inside record fields even though the final packaging theorem has no top-level hypotheses.

The strongest constructive item is an **exact minimum pooled state cardinality** with a matching explicit construction under presentation and candidate-separation conditions. The encoder receives all candidate predictions for the current observation. The theorem does not charge for computing that tuple, designing the encoder or reading out the state. It is therefore not yet a neural-width, compute or latency optimum.

The store changes its answer at most k times for k candidate-list entries, including possible transition to `none`; an isolating kill family attains the bound. Eventual stabilization does not give a uniform computable stopping certificate. Identification concerns consistency with the whole observed stream under its premise, not truth on unobserved inputs without further identifiability assumptions. The hypothesis family is fixed rather than expanded by the learner.

The limit-event development gives an upper representation and a witness with no fixed-prefix decision. It does not prove Sigma-2 completeness; the supplied witness's relevant event is already closed in the standard product topology. The replacement passages make these distinctions explicit.

## 7. Novelty and significance

The exact one-layer head characterization is explicitly credited to [Viswanathan et al. (2026)](https://arxiv.org/html/2610.25341v1). The recovered all-depth grammar and formulas extend what is proved in that inspected one-layer paper. [Hsu and Xu (2026)](https://arxiv.org/html/2608.04243v1) separately quantify the tradeoff between heads and polynomial readout degree in their model.

Earlier [Chiang–Cholak parity constructions](https://aclanthology.org/2022.acl-long.527/) already use two layers with different architectural ingredients. [Kozachinskiy–Steifer](https://kozmath.github.io/papers/tran_parity.pdf) explicitly use count-indexed positional lookup with stronger length uniformity and feed-forward operations; [further 2026 results](https://arxiv.org/html/2602.05896v1) develop that line. Therefore neither two-layer parity nor count-to-position lookup alone is an adequate novelty claim.

The defensible contribution case is the **exact attention-only model, all-depth grammar, matching head characterization, constructive formal development, and newly verified constant-width and margin refinements**. The unresolved question is whether this precise package adds a substantial theorem beyond the closest literature, and which resource-accounted consequence matters for learning systems. A new formal proof can be valuable without being a new mathematical phenomenon.

The finite algebra and ModelStore work similarly need theorem-level comparison with the finite-semigroup, version-space, Myhill–Nerode and Gold-learning literature. The source itself names parts of that lineage. This review does not award first-proof or first-formalization status.

The expanded comparison also includes [Hu et al.](https://proceedings.mlr.press/v306/hu26af.html), whose attention-only universal-approximation construction uses different linear maps and growing head resources, and [Rajaraman et al.](https://arxiv.org/html/2609.04046v1), whose one-layer head bounds include dimension and rational-parameter accounting. See `LITERATURE_ADDITION.md` for the inspected versions and exact distinctions.

## 8. What remains and what to do next

**For a trustworthy near-term release:** use the supplied replacement text, exact source pins, new proof files and the numerical negative case to prepare a new candidate. Align the linked manuscript as well as the landing page. The old PDF's broad claims cannot be repaired only by a qualified website. The scoped contribution can be released from that verified candidate without waiting for journal review.

**For the stronger scientific case:** the new proof closes the growing-feature-width issue for this real construction. The next decisive theorem should account jointly for remaining resources—especially target-table storage, coefficient magnitudes, computation and reliable precision—and compare the resulting tradeoff with prior work. The next numerical implementation should instantiate the seven-coordinate matrices and connect its arithmetic error bounds to the margin. The controlled perturbation inequality derived in the detailed audit is a starting point, not a completed kernel certificate.

**For a claim about learning:** one small matched experiment is appropriate after that implementation is fixed. Compare architectures on symmetric target profiles with the same input information and explicit parameter/precision budgets; distinguish a hand-built witness from a trained model. Hold out new bit arrangements within supported Hamming counts. Arbitrary unseen target labels cannot be inferred from a free answer table, so a supposed generalization test must not conceal that information difference. No broad GPU campaign is justified by the current evidence.

The manuscript's historical LLM run claims remain separate: their raw prompts, responses, model/environment versions, selection protocol and complete run records were not recovered by this theorem-source package. Either provide that evidence before making comparative empirical claims or label those passages as reported illustrations. This formal audit does not independently reproduce them.

Those tasks are distinct from proving the current source correct. A journal submission should explain the theorem-level difference from prior work and its consequence; the next public release can already expose the corrected, auditable result. JMLR or Nature Machine Intelligence ambitions remain reasonable goals, but neither the journal fit nor acceptance follows from these checks.

## 9. Launch recommendation and handoff

Recommended lead:

> **What can one more attention layer buy?** For a precisely defined attention-only model, parity of n bits needs n heads in one layer and one head in each of two layers. Our checked construction uses seven state coordinates and a constant real decision margin. We publish its stored-information costs and a numerical stress test of the original lookup equations.

The larger editorial question “What can thinking build?” can remain, with this concrete result giving visitors something precise to inspect. Keep a broader LLM-limits or intelligence claim as motivation, not as the theorem's conclusion.

The deliverable bundle includes the manuscript replacements, detailed source audits, new Lean proofs, axiom/signature logs, CPU diagnostics, the independently reconstructed arithmetic case and a static figure. A portable reproduction helper verifies the provided source ZIP and prepares the selected original modules without modifying the archive or requiring another source recovery round.

RC3 and original source files remain unchanged. No company repository, public page, message or journal submission was created by this review. The RC3 commit, archive hash and release-engineering results in the conversation remain user-reported because the RC3 archive was not supplied here. All work in this review used local CPU and public proof dependencies; no Azure or paid model calls were used.
