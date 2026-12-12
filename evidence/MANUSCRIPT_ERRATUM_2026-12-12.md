# Presentation and Query: manuscript erratum, 12 December 2026

This dated erratum supplies the corrected passages for the next launch candidate.
The [archival PDF](../research/presentation-and-query.pdf) and [published article](../presentation-and-query/) retain their historical bytes.
The PDF SHA-256 is `7abf2614e3da61a95c59e5c9e29dc39ed4ee498a1e7ea1d7e76c372591b2dd98`.
The editable manuscript source is unavailable; the PDF has not been regenerated or corrected.
Read the archival manuscript together with this erratum.
RC3 remains the separately frozen earlier candidate.

The replacement passages below preserve the supplied review's wording, with sentence-per-line formatting and cross-references added for this release.
The detailed fixed-store corrections supplement the shorter ModelStore section.
They apply to the stated manuscript topics; the exact historical manuscript revision corresponding to the recovered private source has not been established.
See the [contribution and resource assessment](ATTENTION_RESULT_ASSESSMENT.md) and [updated claim ledger](CLAIM_LEDGER.csv).

## Evidence and verification scope

The imported review records successful compilation of 222 selected original modules with Lean 4.31.0 and 12 historical bridge modules with Lean 4.29.0, plus four new downstream proof files.
Its 56 selected declaration audits report only `propext`, `Classical.choice` and `Quot.sound` where required.
These are the supplied review's checks in its separate Linux environment, with their logs and hashes retained; importing the records is not a fresh whole-project build on this Mac.
The public evidence contains new proofs, signatures, source mappings and check records.
The original private source archive remains private, so reproducing its original-source build requires authorized access to that archive.
See the [verification summary](theorem-review/verification_summary.json), [scoped reproduction instructions](theorem-review/reproducible/README.md), [integration evidence index](theorem-review/CHECK_SCOPE.md) and [supplied consolidated review](theorem-review/Recovered_Theorem_Review.md).

| Result or correction | Precise declarations and public evidence |
| --- | --- |
| Original attention grammar and exact head laws | `HeadDepth.scoreRealizable_iff_prog`, `headPerLayer_one_symm`, `headPerLayer_symm`, `headTotal_symm`, `lookup_score`; [printed signatures and axioms](theorem-review/audit_reports/heads/AuditHeadDepth.check.log), [model/resource audit](theorem-review/audit_reports/heads/HEADS_DEPTH_AUDIT.md) |
| Uniform real margin | `HeadDepthRefinement.gaussian_margin_two`, `rawLookupScore_margin_two`, `realizable_symm_two_uniform_margin`; [Gaussian proof](theorem-review/reproducible/proofs/lean431/GaussianMargin.lean), [model-bridge proof](theorem-review/reproducible/proofs/lean431/HeadDepthMarginBridge.lean), [Gaussian check](theorem-review/audit_reports/heads/GaussianMargin.check.log), [bridge check](theorem-review/audit_reports/heads/HeadDepthMarginBridge.check.log) |
| Seven-coordinate realization | `HeadDepthRefinement.ConstantWidth.witness_score_eq_raw`, `witness_margin_two`, `symmetric_model_seven`; [direct matrix proof](theorem-review/reproducible/proofs/lean431/ConstantWidthLookup.lean), [check log](theorem-review/audit_reports/heads/ConstantWidthLookup.check.log) |
| Finite pooling and mixed capacity | `NeuralArtifacts.CutExchange.feasible_iff`, `CoupledWidth.feasible_iff`, `ExchangeWitness.QLA.exchange_height`, `Noumenal.MixedExchange.feasible_iff`, `capacity_attained`, `observational_height_le`, `descents_le`; [original audit](theorem-review/audit_reports/exchange/EXCHANGE_SOURCE_AUDIT.md), [original check](theorem-review/audit_reports/exchange/exchange-check.log), [new mixed proof](theorem-review/reproducible/proofs/lean431/MixedExchange.lean), [mixed check](theorem-review/audit_reports/exchange/mixed-check.log) |
| Fixed ModelStore | `TLT.TemperedDesignLaw.modelStore_characterized`, `mindChanges_le_length`, `mindChanges_killEnum`, `abduce_settles`, `limitAbduce_gold`, `limit_event_not_prefixDetermined`; `ReflectiveTower.pooledIndex_isLeast`, `pooledBehavior_killUnionExact`; [premise audit](theorem-review/audit_reports/modelstore_integrity/MODELSTORE_AUDIT.md), [actual signatures and axioms](theorem-review/audit_reports/modelstore_integrity/modelstore-check.log) |
| Historical custom numerical bridges | Five selected declarations in the two recovered staged modules; [Lean 4.29 audit log](theorem-review/audit_reports/historical/HistoricalAudit.log); no blanket execution transfer |
| Numerical boundary | [independent exact-rounding review](theorem-review/numerical_evidence/independent_review/INDEPENDENT_NUMERICAL_REVIEW.md), [main sweep data](theorem-review/numerical_evidence/gaussian_lookup_results.json), [figure and source-data caption](theorem-review/figures/caption.md) |
| Existing routing hierarchy | `TLT.TemperedDesignLaw.polyDepthGrade_ssubset_succ`; [scope](FORMAL_RESULT_ASSESSMENT.md), [extracted-subset check](formal-subset-checks/RESULT.json), [actual declarations and axioms](formal-subset-checks/report.log) |

The recovered internal source revision is `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`, with Mathlib `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f` and Lean 4.31.0.
The historical customized TorchLean revision is `896f651255b0465c25cf4446e081139b9f98f571`, with Mathlib `8a178386ffc0f5fef0b77738bb5449d50efeea95` and Lean 4.29.0.
The source archive digest is `065717835712b38fc2d9b359386bf681509ecfb69f3f314e90e23d348664f538`.
Source byte identity, selected kernel checking, historical priority and deployed implementation correctness are separate questions.

## Replacement passages

### 1. Section 8 opening: identify the arithmetic contract

Replace the blanket assertion that the bounds hold for the float32 program that runs with:

> The design results below concern several explicitly defined models: finite pooled memory, real-valued attention, exact routing programs, and conditional error certificates for specified numerical executions.
> Each theorem states its own arithmetic and resource assumptions.
> The real-valued head/depth construction, for example, establishes expressivity and a decision margin; a floating-point implementation additionally needs bounds on its stored parameters, formed logits, reductions and readout.
> We identify the corresponding Lean declarations and the scope of the checks beside each result.

The recovered TorchLean bridge additions are useful evidence for their own declarations.
Their successful compilation does not transfer every real-arithmetic theorem to an arbitrary float32 kernel.

### 2. Width and the mixed exchange law: say what changes

Replace the example comparing parts read separately with parts merely read together with:

> Consider an ordered inference task in which each observation can refine a state along a finite chain.
> A memory with W independent b-state commutative update channels can support at most W(b−1) strict observable refinements, and this bound is attained.
> If k of those channels are replaced by one jointly updated channel with b^k available states, while the other W−k channels remain independent, the sharp bound becomes
>
> \[
> (b^k-1)+(W-k)(b-1),\qquad 0\leq k\leq W,
> \]
>
> for positive b.
> The improvement comes from the permitted update operation on the joint block.
> Both representations have b^W raw state combinations.
> An unrestricted decoder inspecting the same independently updated tuple does not by itself create the longer chain.

> With b=4, two independent channels support six strict refinements; one joint 16-state channel supports fifteen.
> Eight independent channels support twenty-four; one joint 65,536-state channel supports 65,535.
> These are exact chain-capacity statements under correctness on every finite history.
> The independent and joint interfaces need the same number of binary coordinates for the separate task of representing arbitrary survivor sets, so the chain separation is not universal across inference tasks.

Support: original `NeuralArtifacts.CutExchange.feasible_iff`, `CoupledWidth.feasible_iff`, and the two `GeneralWidth.boolean_*_exact` theorems; the explicit mixed-budget specialization is a **new downstream corollary** in `MixedExchange.lean`.
Do not claim that it was already a named declaration in the historical manuscript source.

Replace the proposed construction based on one key per joint value with:

> A corresponding neural design would need to implement the joint update operation while accounting for its keys, values, decoder and computation.
> A table of joint keys alone does not establish that implementation.
> The finite-state theorem specifies the required capacity and update algebra; constructing a constrained attention realization is a further problem.

### 3. Arithmetic: retain the all-history premise and observable state

Use this introductory passage for the quantized-linear-attention discussion:

> The formal QLA recurrence accumulates fixed token writes coordinate by coordinate and applies a fixed readout.
> Its exchange bound assumes finitely many coordinates, finite stored carriers, associative and commutative addition with a zero identity, and exact correctness for every finite history of a generated finite meet-based inference task.
> Under those assumptions, the maximum chain of observable refinements is controlled by the heights of the coordinate idempotents.
> The observable state identifies two stored histories only when no future continuation can distinguish their readouts.

Replace the saturating-counter statement with:

> A one-sided nonnegative saturating coordinate with positive ceiling N has two idempotents, 0 and N.
> Under the stated all-history retrieval contract, d such coordinates support at most d strict observable refinements and at most 2^d observable inference states.
> Their physical storage still has (N+1)^d combinations.
> Raising the ceiling does not increase the relevant idempotent capacity for this task class.

Replace the fixed-query-softmax transition with:

> For an input-independent query, softmax can be written using accumulated numerator and normalization contributions.
> The source defines this write pattern.
> To apply the finite-pooling theorem to an implementation, its stored arithmetic and all-history correctness premises must also be supplied.
> Exact real addition has an infinite carrier; ordinary rounded floating addition is generally non-associative.
> Neither setting automatically supplies both requirements of the finite commutative theorem.

Use “strict observable refinements” in place of a bound on runtime, number of questions or total search steps.
Arbitrarily many uninformative observations may occur between refinements.

### 4. Heads and depth: exact theorem, constant-width realization and margin

Replace the current heads/depth paragraph with:

> Consider the specified attention-only model on n input bits followed by a query token: additive token and position embeddings, real softmax attention, residual sums of heads, and a linear-threshold readout.
> The query token sees all n+1 positions, including itself.
> There are no feed-forward blocks or normalization layers.
> Dimensions and real parameters are unrestricted in the function-class definition.
>
> For a symmetric Boolean function f(x)=F(|x|), let C(F) be the number of adjacent Hamming counts at which the label changes.
> For every nonzero sharpness β, the one-layer head complexity is exactly C(F), as in the cited one-layer characterization.
> For any allowed depth of at least two, the exact minimum heads per layer is min(C(F),1), and the exact minimum total number of heads is min(C(F),2).
> In particular, parity requires n heads in one layer and can be computed with one head in each of two layers.
> This compares head counts in the stated model; it is not a constant-total-resource or learned-generalization result.
>
> The first head computes the fraction of input bits that are one, including the zero-valued query position in its normalization.
> The second uses the resulting count k to score positions j with a quadratic lookup:
>
> \[
> \mu=\frac{k}{n+1},\qquad z_j=2\lambda(n+1)j\mu-\lambda j^2.
> \]
>
> The score is largest at j=k.
> A supplied table of labels F(0),…,F(n) determines the answer.
> In the checked canonical realization, those labels occur in the final linear readout of averaged positional features.
> The construction uses model and head dimensions 4(n+2); its parameters and positions depend on n, and its label table depends on F.
>
> A separate refinement of this construction proves that the coefficient λ can be fixed at 2 for every n and every Boolean label profile.
> Writing ν_j=+1 or −1 for the label at count j, the signed output obeys
>
> \[
> \nu_k S\geq\frac{e^2-3}{e^2+1}>\frac12.
> \]
>
> This follows by subtracting the common logit λk² in exact arithmetic, leaving weights proportional to exp(−λ(j−k)²), and bounding the off-target Gaussian tail.
> The proof is connected to the original attention model.
> It improves the source's choice λ=n+1.
> Uncentered logits can still grow quadratically with n.
>
> A further direct matrix construction realizes every such symmetric target with seven residual coordinates, head dimension two, and one head in each of two layers, retaining the signed real margin above one half.
> Its coordinates store the input bit, intermediate mean, j, j², the positional label ν_j, a constant one and the output.
> This construction is checked against the same attention-model definition.
> Seven is a sufficient dimension, not a proved minimum.
>
> The new realization removes the canonical witness's growing feature dimension.
> It still stores n+1 target-dependent labels in positional embeddings, uses length-dependent coefficients including 4(n+1)/β, and evaluates attention over the input sequence.
> It is a family indexed by length and target, not one fixed model with task-independent position encodings.
> Exact-real correctness does not certify a particular floating-point implementation or establish that training discovers the construction.

Sources: `HeadDepth.scoreRealizable_iff_prog`, `headPerLayer_one_symm`, `headPerLayer_symm`, `headTotal_symm`, `lookup_score`; new `HeadDepthRefinement.realizable_symm_two_uniform_margin` in `HeadDepthMarginBridge.lean` and `HeadDepthRefinement.ConstantWidth.symmetric_model_seven` in `ConstantWidthLookup.lean`.

For nonzero sharpness β, state explicitly that the realization can reparameterize its weights using β⁻¹.
This is an expressivity equivalence with unrestricted parameters, not a claim that varying temperature leaves a fixed network unchanged.

### 5. Depth hierarchy: correct the meaning of the index

Replace the degree-d polynomial-routing sentence with:

> In the checked routing family, each layer has q≥2 affine branches, least-index argmax tie handling, and gate scores whose shared quadratic term cancels in pairwise comparisons.
> With one-dimensional real state and a binary affine readout, the realizable classes form a strict hierarchy at every depth.
> Specifically chosen repeated folding layers construct a deeper witness that no parameter choice in the preceding class represents exactly.
> The parameter q counts branches; this theorem does not quantify over arbitrary polynomial score degree.

Support: previously reviewed `polyDepthGrade_ssubset_succ`, its model definitions and witness declarations.
Keep the previously corrected sentence that the witness composes **specifically chosen** layers.
The existing RC3 witness proof is unchanged by this review.

### 6. Numerical evidence: report a failure as carefully as a success

> We tested the reduced lookup equations on CPU, without training a model.
> All 43,690 enumerated input/profile pairs for n=0,…,7 at λ=2 had positive signed margins exceeding one half in float64.
> A further 2,568 selected numerical conditions varied length, Hamming count, input pattern, coefficient and arithmetic.
> These checks illustrate the construction; the Lean theorem supplies the universal exact-real statement.
>
> The literal staged float32 calculation can lose the separating score differences at larger lengths.
> In one independently checked case with n=16,384, k=8,192 and λ=n+1, five positions share the maximum formed logit.
> Exact rational round-to-nearest-even reconstruction matches all 16,385 formed logits.
> Even exact real softmax of those rounded logits assigns the target position less than one fifth of the mass.
> The valid symmetric label profile with +1 at k and −1 elsewhere therefore gives the wrong sign; the executed float32 score is about −0.600000024.
> A centered reference succeeds, but it is a different floating-point program.
>
> This is a numerical boundary of the specified reduced-equation evaluation.
> It neither contradicts the real-arithmetic existence theorem nor certifies every stage of a full transformer or a GPU kernel.
> These diagnostics do not execute the new seven-coordinate matrix program: its arithmetic can be grouped differently.
> They motivate an explicit implementation error budget before transferring the margin guarantee to finite precision.

The sweep also reports a failure for the same n, k and prefix input at λ=2: four maximum formed logits and an executed score of approximately −0.500041962.
That record comes from the main numerical sweep; the independent exact-rounding reimplementation described above covers the λ=n+1 case.
The new real-margin proof therefore must not be described as a completed floating-point repair.

For returned nonnegative floating weights w, the worst label margin before readout rounding is w_k−Σ_{j≠k}w_j.
Use 2w_k−1 only when the weights sum exactly to one.
Distinguish the stored mean's exact effective count from a rounded reconstruction of that count.

### 7. ModelStore and the broader claim

Adopt the detailed fixed-store passages in [the detailed ModelStore corrections below](#detailed-modelstore-corrections).
Their essentials are:

- The hypothesis list is fixed and finite, and the decoder is a fixed function; first-consistent selection is specified.
- Exact state cardinality, revision tightness and stream identification retain their separate hypotheses inside the characterization record.
- The pooled encoder receives the whole tuple of candidate predictions. Its state-size theorem does not account for evaluating those candidates.
- Eventual stabilization supplies no computable generic stopping certificate. Stream consistency does not establish truth at unseen inputs without further assumptions.
- A countable-union/intersection representation plus failure of fixed-prefix determination does not establish a sharp Borel complexity class.

These corrections preserve the constructive state-minimization result while making its measure and conditions inspectable.

### 8. Contribution paragraph and launch wording

#### Technical contribution paragraph

> We give Lean developments for exact resource tradeoffs in specified attention and pooled-memory programs.
> The attention result extends a one-layer symmetric-function characterization along the depth axis, identifying exact per-layer and total-head complexity.
> New constructive refinements realize every symmetric target with two layers, one head per layer, seven residual coordinates, head dimension two and a length-independent real decision margin above one half.
> The pooled-memory result identifies an exact chain capacity through finite arithmetic idempotents, and an explicit mixed-budget corollary separates independent updates from a jointly updated block.
> We expose the remaining stored-label, numerical-magnitude, update and precision costs, including a reproducible failure of the original lookup equations under one direct float32 evaluation.

Historical priority of the exact multilayer theorem and assembled exchange characterization remains a comparison task.
Use “formal extension” and “refinement of the supplied construction” until that task is settled.

#### Short public lead

**What can one more attention layer buy?**

> For a precisely defined attention-only model, parity of n bits needs n heads in one layer and only one head in each of two layers.
> Our checked construction uses seven state coordinates and a constant real decision margin.
> We publish its stored-information costs and a numerical stress test of the original lookup equations.

Place the architecture scope immediately below this lead: real softmax, linear-threshold readout, dimensions and stored labels accounted for, no training claim.
Keep “What can thinking build?” as an editorial question if desired; the concrete theorem should provide the answer visitors can inspect.

#### Evidence card

The card should link to the exact original declaration, new margin and constant-width theorems, source pins, successful build/axiom logs, resource table and the negative numerical case.
Distinguish formal existence, numerical diagnostics and measured learning.
Leave the latter unclaimed until an experiment supplies it.

### 9. Relation to primary prior work

- [Viswanathan et al., Formally Verified Autoresearch for Analyzing the Expressivity of Multi-Head Attention, 2026](https://arxiv.org/html/2610.25341v1): exact one-layer characterization; explicitly credited in the recovered source.
- [Hsu and Xu, Attention-based representations for multi-task computation, 2026](https://arxiv.org/html/2608.04243v1): quantitative head/readout-degree tradeoff in its specified model.
- [Chiang and Cholak, Overcoming a Theoretical Limitation of Self-Attention, ACL 2022](https://aclanthology.org/2022.acl-long.527/): an earlier two-layer parity construction with different architectural ingredients.
- [Kozachinskiy and Steifer, A completely uniform transformer for parity](https://kozmath.github.io/papers/tran_parity.pdf): count-indexed positional lookup in a stronger length-uniform setting, with feed-forward operations.
- [Kozachinskiy, Steifer and Wałęga, Parity, Sensitivity, and Transformers, 2026](https://arxiv.org/html/2602.05896v1): further uniform parity constructions and distinctions in model assumptions.
- [Hu et al., Universal Approximation with Softmax Attention](https://proceedings.mlr.press/v306/hu26af.html), and [Rajaraman et al., The Head Complexity of Boolean Functions in Single-Layer Attention](https://arxiv.org/html/2609.04046v1): additional attention-only expressivity and resource comparisons, detailed in [the detailed literature comparison](theorem-review/audit_reports/heads/LITERATURE_ADDITION.md).

“A second layer computes parity” and “use count to select a position” are therefore not sufficient novelty claims.
The exact model, matching lower bound, resource accounting and any new verified quantitative guarantee must carry the contribution.

### 10. Filler-token complexity: keep the inference conditional

In the earlier filler-token paragraph, a circuit-class upper bound by itself does not prove that a particular named problem lies outside that class.
A precise replacement is:

> Under the stated depth, precision and uniformity assumptions, polynomially many filler positions still admit a constant-depth threshold-circuit simulation.
> The result therefore excludes functions outside the corresponding TC⁰ class.
> Applying that exclusion to a named problem additionally requires its non-membership in the same class, or an explicitly stated separation assumption.
> This theoretical containment and the reported finite experimental accuracies are different forms of evidence.

The original source is [Pfau, Merrill and Bowman (2024)](https://arxiv.org/html/2404.15758v1).
For a current model-sensitive comparison, see [Svete et al. (2026)](https://proceedings.mlr.press/v306/svete26a.html), which separately treats constant versus growing precision, padding and looping.
Do not transplant a complexity class across different arithmetic or uniformity conventions.

## Detailed ModelStore corrections

### 1. Contribution statement  -  replace an unrestricted “complete theory of transformer learning” claim

> We formalize selected exact results for fixed finite candidate learning and specified pooling and attention programs.
> For a fixed candidate list, decoder, and first-consistent selection rule, the ModelStore development connects sequential and commutative pooled implementations, selection, memory-state cardinality, revision bounds, and eventual stabilization.
> Its central state-minimality result gives a matching lower bound and an explicit attaining pooled construction under stated presentation and separation assumptions.
> A separate attention development identifies the arithmetic and correctness conditions under which quantized linear-attention recurrences inherit finite-pooling bounds. [S1–S4]

This wording preserves the substantive constructive result without treating one learner grammar as all of transformer learning.

### 2. ModelStore theorem  -  replace “zero hypotheses,” unconditional exact revision, or truth-identification wording

> A model store consists of a fixed finite ordered list of candidates and a fixed decoder.
> After each labeled observation, it returns the first candidate consistent with the observed sample, or `none` if no candidate survives.
> `modelStore_characterized` packages nine properties of this object.
> Some properties are unconditional; others retain premises inside the corresponding record fields.
> In particular, exact state minimality assumes complete and sound presentation patterns and pairwise separation, tightness of the revision bound assumes an individually isolating kill family, and identification in the limit assumes a candidate consistent with the entire observed stream. [S1]

> With k candidate-list entries, the number of output changes is at most k, including a possible final transition to `none`.
> An isolating kill family attains this bound.
> Every infinite observation stream eventually produces a constant output.
> When a candidate remains consistent with the whole stream, the eventual output is consistent with every observed prefix.
> Predictive correctness on unobserved inputs requires additional coverage or identifiability assumptions.
> The generic settling time is defined by noncomputable choice; these results do not supply a uniform stopping time or an online certificate that no future revision will occur. [S2]

Repeated or observationally equivalent candidates may make the tightness/separation premises impossible.
The empty store still settles at `none`.
These are valid cases of the formal theorem and should remain compatible with the prose.

### 3. Exact pooled state price  -  replace neural-width or compute claims

> Under complete and sound presentation patterns and pairwise candidate separation, the least cardinality of a finite commutative pooled state space computing first-consistent abduction equals the reachable version-space index.
> The lower bound ranges over the declared `PooledCode` grammar, and `killUnionExact` constructs a machine attaining it.
> At each observation, the embedding receives the full tuple of all candidate predictions and the observed label.
> The theorem measures pooled state cardinality.
> It leaves the cost of evaluating the decoder on every candidate, producing that tuple, computing the embedding, and reading out the state outside this measure. [S3]

Use “exact pooled state cardinality” for this theorem.
Any conversion to bits, neural feature width, parameters, FLOPs, or latency needs its own encoding and cost argument.
Candidate generation, learned decoder changes, and expansion of the hypothesis family are separate operations from the fixed-store dynamics.

### 4. QLA and arithmetic  -  replace “all finite-precision attention obeys the bound”

> The QLA object performs a left-to-right recurrence with fixed token-write maps and a readout of its final stored state.
> When each coordinate’s stored addition is associative, commutative, and has a zero identity (`Arith.Lawful`), the recurrence equals a commutative pooled aggregate.
> With finitely many coordinates, finite coordinate carriers, a finite task meet-semilattice with top, generation of that task by the token map, and correctness on every finite history, its inference-state height obeys
>
> \[
> h(\mathrm{State}_\rho)-1\leq
> \sum_c\bigl(h(\mathrm{Idem}(A_c))-1\bigr).
> \]
>
> Here the resource is the ordered structure of idempotents in the coordinate monoids.
> The theorem quantifies over all histories, not a bounded benchmark.
> Input-independent-query softmax has a corresponding numerator/denominator write construction; applying the bound to an implementation still requires its arithmetic laws and the stated correctness hypotheses. [S4]

> The arithmetic assumptions are substantive.
> One-sided saturating counters satisfy them.
> Two-sided signed clamping can fail associativity; the source exhibits a three-write order-sensitive layer and proves that it has no commutative pooled representation of the specified kind.
> For generated meet-based inference tasks with correctness on every finite history, all-wraparound coordinates allow only a constant semantic readout.
> These statements have different arithmetic and task scopes. [S5]

Ordinary rounded floating addition must not be silently supplied as a lawful monoid.
Nor does the fixed-query construction establish a reduction for arbitrary input-dependent queries that reread retained keys and values.
If a token already contains contextualized information, the work and information used to prepare that token remain outside this recurrence’s accounting.

### 5. Limit-event claim  -  replace “tight Sigma-2 floor” or hierarchy-completeness wording

> Eventual constancy yields a representation of each limit-output event as a countable union of countable intersections of finite-prefix output events.
> A separate two-candidate witness shows that a limit event need not be determined by any fixed finite prefix.
> This is an upper representation together with a failure of uniform finite-prefix determination.
> It does not prove Sigma-2 completeness or a sharp Borel lower bound. [S1, S2]

In the supplied witness, selecting the first candidate in the limit is equivalent to every observed label being zero; under the usual discrete product topology that event is already closed.
The along-stream statement and the across-parameter analytic-event statements also remain separate formal contexts; the source explicitly leaves their common ambient-frame theorem as future work.


## Remaining manuscript and evidence limits

The numerical passage above incorporates the detailed ModelStore review's numerical corrections; the main sweep's λ=2 failure remains separate from the independently reconstructed λ=n+1 case.
The limit-event witness's relevant event is already closed in the usual discrete product topology.
No Sigma-2 completeness, general computable stopping rule, neural state-width optimum or complete transformer-learning theory is established.
The original conditional float32 generalization certificate still requires its own operating-regime and implementation-premise review; checking the recovered bridge additions does not discharge those obligations.

The historical LLM examples remain reported illustrations.
Their complete prompts, responses, model and environment versions, selection protocol and run records have not been recovered by this theorem review.
The CPU diagnostics contain no training, held-out learning test or GPU-kernel certificate.
The earlier symbolic demonstration remains an independently reproduced, explicitly scoped program illustration.
Its dump condition preserves maximum reach while increasing answer counts; this distinction from the archival prose remains in [the demo audit](DEMO_AUDIT.md).

### Source-reference key for the detailed corrections

The labels below refer to paths within the private `internal-54ab74c/` source export, mapped by [the source manifest](theorem-review/reproducible/metadata/source_mapping431.json).
They do not imply that the original private Lean files have been published.
The public links expose the declared premises and successful check logs.

- S1: `transformers/TLT_Proofs/ModelStore/Machine/Characterization.lean`, including `StoreCharacterization`, `modelStore_characterized` and `limit_event_not_prefixDetermined`; [ModelStore audit](theorem-review/audit_reports/modelstore_integrity/MODELSTORE_AUDIT.md).
- S2: `Machine/GoldSettling.lean` and `Machine/Omega.lean`, including settling, mind-change and limit-identification declarations; [ModelStore signatures and axioms](theorem-review/audit_reports/modelstore_integrity/modelstore-check.log).
- S3: `Machine/WidthLaw.lean` and `Machine/WidthLawSatellites.lean`, including `PooledCode`, `pooledIndex_isLeast` and `pooledBehavior_killUnionExact`; [same signature and premise record](theorem-review/audit_reports/modelstore_integrity/modelstore-check.log).
- S4: `transformer-program/exchange-witness/ExchangeWitness/Arithmetic.lean` and `LinearAttention.lean`, including `Arith.Lawful`, `QLA.Correct`, `QLA.state_eq_aggregate`, `QLA.exchange_height` and `QLA.softmax`; [exchange source audit](theorem-review/audit_reports/exchange/EXCHANGE_SOURCE_AUDIT.md).
- S5: `ExchangeWitness/Clamped.lean` and `Wraparound.lean`, including `clamp_lawful_iff`, `clampWitness_not_pooled`, `saturating_lawful`, `wrap_readout_const` and `wrap_computable_iff`; [exchange check](theorem-review/audit_reports/exchange/exchange-check.log).

The exact supplied editorial texts remain available as [replacement passages](theorem-review/Manuscript_Replacement_Text.md) and [detailed ModelStore corrections](theorem-review/Manuscript_Corrections_ModelStore.md).
