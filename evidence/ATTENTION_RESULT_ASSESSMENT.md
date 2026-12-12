# Exact attention head/depth results and their resource contract

Reviewed for the 12 December 2026 integration candidate.
This assessment supersedes the earlier launch's source-availability status for the recovered attention, exchange and ModelStore results.
It leaves the previously checked routing hierarchy and frozen RC3 intact.
The [dated manuscript erratum](MANUSCRIPT_ERRATUM_2026-12-12.md) supplies corrections to the unchanged archival PDF.
The [claim ledger](CLAIM_LEDGER.csv) preserves C01-C20 and their original candidate wording.
Availability updates are explicitly marked in C02, C03, C11 and C15; C21-C33 record the reviewed claims and their present scope.
An earlier source gap becoming resolved does not promote the broader historical wording beyond the new row's stated premises.

## Contribution paragraph

We give Lean developments for exact resource tradeoffs in specified attention and pooled-memory programs.
The attention result extends a one-layer symmetric-function characterization along the depth axis, identifying exact per-layer and total-head complexity.
New constructive refinements realize every symmetric target with two layers, one head per layer, seven residual coordinates, head dimension two and a length-independent real decision margin above one half.
The pooled-memory result identifies an exact chain capacity through finite arithmetic idempotents, and an explicit mixed-budget corollary separates independent updates from a jointly updated block.
We expose the remaining stored-label, numerical-magnitude, update and precision costs, including a reproducible failure of the original lookup equations under one direct float32 evaluation.

The one-layer characterization is credited prior work.
The recovered all-depth development is an exact formal extension whose historical novelty remains unresolved.
The uniform margin, direct seven-coordinate construction and explicit mixed-budget theorem are new refinements relative to the supplied source, developed during the supplied review.
Neither kernel checking nor this bounded literature comparison establishes first-ever status.

## Model and exact head counts

The model takes n binary input tokens followed by a query token, with additive token and position embeddings, real softmax, residual sums of heads and a linear-threshold readout.
The query sees all n+1 positions, including itself.
There are no feed-forward blocks or normalization layers.
The function-class definition permits unrestricted dimensions and real parameters.
The theorem applies for nonzero sharpness β and the source's allowed masks.
Reparameterization may use β⁻¹; it does not hold a network's weights fixed while changing temperature.

For a symmetric Boolean target f(x)=F(|x|), let C(F) count adjacent Hamming counts at which the label changes.

| Allowed depth | Exact minimum maximum heads in any layer | Exact minimum total heads |
| --- | ---: | ---: |
| One | C(F) | C(F) |
| At least two | min(C(F),1) | min(C(F),2) |

Thus parity on n≥2 bits requires n heads at one layer, while one head in each of two layers suffices.
The lower bound quantifies over every one-layer parameter choice in the stated class.
It is a head-complexity result, with the resource costs below still present.
The zero-sharpness result is separate: in this no-MLP model scores collapse to affine functions and parity on at least two bits is excluded.

Precise evidence: `HeadDepth.scoreRealizable_iff_prog`, `headPerLayer_one_symm`, `headPerLayer_symm`, `headTotal_symm`, `headPerLayer_parity` and `not_realizable_parity_beta_zero` in the [actual signature/axiom log](theorem-review/audit_reports/heads/AuditHeadDepth.check.log).
The [model audit](theorem-review/audit_reports/heads/HEADS_DEPTH_AUDIT.md) records the canonical witness and its definitions.

## Constructive witness and resource comparison

The first head computes μ=k/(n+1), where k is the number of input ones.
The second head scores position j by z_j=2λ(n+1)jμ−λj²=λ(2jk−j²).
It combines the supplied signed label table ν_j∈{−1,+1}.
The lookup logit z_j is largest at j=k.
Subtracting the common λk² in exact real arithmetic leaves weights proportional to exp(−λ(j−k)²).
Bounding their off-target tail proves ν_k S≥(exp(2)−3)/(exp(2)+1)>1/2 at λ=2, uniformly over length and label profile.

| Resource | Recovered canonical witness | New margin bridge using the canonical witness | New direct matrix witness |
| --- | --- | --- | --- |
| Layers and heads | Two layers, profile [1,1] | Two layers, profile [1,1] | Two layers, profile [1,1] |
| Residual dimension | 4(n+2) | 4(n+2) | 7 |
| Head dimension | 4(n+2) | 4(n+2) | 2 |
| Lookup coefficient λ | n+1 | 2 | 2 |
| Signed real margin | Source's positive classification guarantee | Greater than 1/2 | Greater than 1/2 |
| Target-dependent table | n+1 labels in final readout | n+1 labels in final readout | n+1 labels in positional embeddings |
| Length dependence | Feature dimensions, positions and parameters | Feature dimensions, positions and parameters | Positions include j and j²; coefficient includes 4(n+1)/β |
| Numerical contract | Exact reals | Exact reals | Exact reals |
| Computation | Attention over n+1 positions | Attention over n+1 positions | Attention over n+1 positions |

The canonical dense matrix slots and all-position activation coordinates grow quadratically with n; sparse nonzero parameters are a separate count.
The direct construction removes the growing feature dimension, while retaining linear target-table storage and length-dependent magnitudes.
Its seven coordinates hold the input bit, intermediate mean, j, j², the positional label, a constant one and the output.
Seven is a sufficient dimension, with no optimality claim.
For the constant-coefficient constructions, uncentered logits can still grow quadratically with n.
The theorem gives a family indexed by length and target, rather than a learned task-independent position table or fixed weights across lengths.
No equal-compute, finite-precision, learning or unseen-target-label generalization result follows from the construction.

The [Gaussian proof](theorem-review/reproducible/proofs/lean431/GaussianMargin.lean) and [model bridge](theorem-review/reproducible/proofs/lean431/HeadDepthMarginBridge.lean) establish `HeadDepthRefinement.realizable_symm_two_uniform_margin`.
Their successful checks are the [margin log](theorem-review/audit_reports/heads/GaussianMargin.check.log) and [bridge log](theorem-review/audit_reports/heads/HeadDepthMarginBridge.check.log).
The [direct matrix proof](theorem-review/reproducible/proofs/lean431/ConstantWidthLookup.lean) establishes `HeadDepthRefinement.ConstantWidth.symmetric_model_seven` for an actual `HeadDepth.Model n (Fin 7) (Fin 2)`; see its [signature/axiom log](theorem-review/audit_reports/heads/ConstantWidthLookup.check.log).

## Numerical boundary

The supplied CPU diagnostics evaluate reduced lookup equations, without training or a full network execution.
All 43,690 enumerated input/profile pairs for n=0,…,7 at λ=2 had signed margins above one half in float64.
Another 2,568 selected numerical conditions varied length, count, pattern, coefficient and arithmetic; this selected sweep is not a population accuracy estimate.

| Case | Recorded finding | Evidence scope |
| --- | --- | --- |
| n=16,384, k=8,192, λ=16,385, prefix input | Five equal maximum formed logits at j=8,190,…,8,194; executed float32 score about −0.600000024 for +1 at k and −1 elsewhere | Main diagnostic and a separate exact rational binary32 round-to-nearest-even reconstruction of all 16,385 formed logits |
| Same n, k and prefix input, λ=2 | Four maximum formed logits; executed score about −0.500041962 | Main numerical sweep; not the separately reconstructed case |
| Centered-logit control | Succeeds in the selected comparison | Different floating-point operation sequence |

In the independently reconstructed case, even exact real softmax of the rounded logits gives the correct position less than one fifth of the mass.
The failure arises during logit formation, before a stable softmax can recover lost differences.
The original label profile is a valid symmetric target.
This leaves the exact-real theorem intact while showing that its margin alone is insufficient to certify the chosen numerical evaluation.
The diagnostics do not execute the new seven-coordinate matrices, whose operation grouping can differ.
The centered control is not a certified repair of the unchanged program.
The separate computational reviewer was another audit agent, not an external human referee.

See the [independent arithmetic review](theorem-review/numerical_evidence/independent_review/INDEPENDENT_NUMERICAL_REVIEW.md), [main sweep data](theorem-review/numerical_evidence/gaussian_lookup_results.json) and [figure caption with source data](theorem-review/figures/caption.md).
The recorded worst label margin is w_k−Σ_{j≠k}w_j; using 2w_k−1 would additionally require the returned weights to sum exactly to one.
The records distinguish the stored mean's exact effective count from a rounded reconstruction.

## Supporting exchange and ModelStore results

`Noumenal.MixedExchange.feasible_iff` specializes the recovered heterogeneous-channel theorem to one jointly updated b^k-state channel plus W−k independent b-state channels.
For b≥1 and k≤W, the sharp chain capacity is (b^k−1)+(W−k)(b−1), with an attaining construction.
Changing the joint update algebra supplies the separation; unrestricted joint readout of unchanged independent coordinates does not.
Both representations have b^W raw state combinations.
The theorem measures strict observable refinements under correctness on every finite history of the stated generated chain task.
It does not bound runtime or prove a universal inference-task advantage.
Evidence: [new mixed proof](theorem-review/reproducible/proofs/lean431/MixedExchange.lean), [mixed signature/axiom check](theorem-review/audit_reports/exchange/mixed-check.log) and [original exchange audit](theorem-review/audit_reports/exchange/EXCHANGE_SOURCE_AUDIT.md).

The QLA recurrence inherits finite-pooling bounds under finite coordinate carriers, associative and commutative stored addition with zero, task generation and all-history correctness.
Exact real addition is infinite and ordinary rounded floating addition is generally non-associative.
One-sided positive saturating coordinates have two idempotents: d coordinates support at most d strict observable refinements and 2^d observable inference states, while physical storage has (N+1)^d combinations.
These are conditional semantic bounds, not blanket limits on finite-precision attention.

The fixed finite ModelStore theorem packages nine properties with some premises nested in the record fields.
Its exact minimum pooled state cardinality has a matching construction under presentation completeness, soundness and candidate-separation premises.
The encoder receives all candidate predictions; their computation and the encoder/readout cost are outside that cardinality measure.
The output changes at most k times for k list entries, including a possible transition to `none`; tightness requires an isolating kill family.
Eventual stabilization supplies no uniform computable stopping certificate, and identification requires a stream-consistent candidate rather than proving truth on unobserved inputs.
The limit-event upper representation and no-fixed-prefix witness do not establish Sigma-2 completeness.
See the [premise audit](theorem-review/audit_reports/modelstore_integrity/MODELSTORE_AUDIT.md) and [actual signatures and axioms](theorem-review/audit_reports/modelstore_integrity/modelstore-check.log).

## Prior credit and unresolved novelty

| Primary comparison | What must be credited or distinguished |
| --- | --- |
| [Viswanathan et al. (2026), v1](https://arxiv.org/html/2610.25341v1) | Exact one-layer symmetric-function head characterization, explicitly credited in the recovered source. |
| [Hsu and Xu (2026), v1](https://arxiv.org/html/2608.04243v1) | Quantitative tradeoffs between attention heads and polynomial readout degree in their model. |
| [Chiang and Cholak (ACL 2022)](https://aclanthology.org/2022.acl-long.527/) | Earlier two-layer parity construction with different architectural ingredients. |
| [Kozachinskiy and Steifer](https://kozmath.github.io/papers/tran_parity.pdf), and [Kozachinskiy, Steifer and Wałęga (2026), v1](https://arxiv.org/html/2602.05896v1) | Count-indexed positional lookup and stronger length-uniform constructions with additional architectural operations; lookup and two-layer parity alone cannot carry a novelty claim. |
| [Hu et al. (ICML 2026)](https://proceedings.mlr.press/v306/hu26af.html) | Attention-only universal approximation with linear connections; the reviewed constructions have different positional mixing and head resources. |
| [Rajaraman, Sundaram and Tesfaye (2026), v1](https://arxiv.org/html/2609.04046v1) | Exact single-layer parity head bounds plus dimension and rational-parameter accounting; bounded rational parameters do not certify a particular floating-point execution. |

The precise package to compare is the attention-only grammar, matching all-depth head formulas, constructive realization bridge and review-time resource/margin refinements.
The [expanded literature comparison](theorem-review/audit_reports/heads/LITERATURE_ADDITION.md) records inspected versions and architectural distinctions.
It is not a proof that equivalent earlier results do not exist.
The exchange and ModelStore results likewise require theorem-level comparison with finite-semigroup, version-space, Myhill-Nerode and Gold-learning literature.

## Verification and next scientific check

The supplied review records 222 selected original Lean 4.31 modules, 12 historical Lean 4.29 modules, four downstream proof files and 56 selected declaration audits with only standard foundational axioms where required.
These successful checks were performed in the review's separate Linux environment; local import integrity is recorded separately in the [integration evidence index](theorem-review/CHECK_SCOPE.md).
See [the verification summary](theorem-review/verification_summary.json) for exact counts, hashes and exclusions.
The two toolchains and Mathlib pins remain separate.
Neither a full private-monorepo build nor a native/GPU backend certificate is claimed.
Original private source remains outside this public payload; the [reproduction helper](theorem-review/reproducible/README.md) requires authorized access to the pinned source ZIP for those imports.

The next implementation check should run the actual seven-coordinate matrices and relate its arithmetic error to the proved margin.
A further resource theorem should account for target-table storage, parameter magnitudes, computation and required precision together.
A later matched learning experiment must distinguish a supplied witness from training, and new bit arrangements from unknown arbitrary target labels.
Historical LLM demonstrations remain reported, with complete run records still needed.
These scientific follow-ups can proceed alongside publication of the reviewed, explicitly scoped release candidate.
