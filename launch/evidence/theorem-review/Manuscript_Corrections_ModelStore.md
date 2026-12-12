# Manuscript corrections: ModelStore, finite pooling, and arithmetic

Prepared 12 December 2026 against recovered internal revision `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`. These are proposed replacement passages for author review; the original manuscript and sources remain unchanged. The selected 222-module Lean 4.31 build, including the ModelStore closure, and the separate twelve-declaration ModelStore signature/axiom audit passed. This is not a full private-monorepo build. The exact historical manuscript revision has not been established. Source references below identify the declarations supporting each passage.

## 1. Contribution statement — replace an unrestricted “complete theory of transformer learning” claim

> We formalize selected exact results for fixed finite candidate learning and specified pooling and attention programs. For a fixed candidate list, decoder, and first-consistent selection rule, the ModelStore development connects sequential and commutative pooled implementations, selection, memory-state cardinality, revision bounds, and eventual stabilization. Its central state-minimality result gives a matching lower bound and an explicit attaining pooled construction under stated presentation and separation assumptions. A separate attention development identifies the arithmetic and correctness conditions under which quantized linear-attention recurrences inherit finite-pooling bounds. [S1–S4]

This wording preserves the substantive constructive result without treating one learner grammar as all of transformer learning.

## 2. ModelStore theorem — replace “zero hypotheses,” unconditional exact revision, or truth-identification wording

> A model store consists of a fixed finite ordered list of candidates and a fixed decoder. After each labeled observation, it returns the first candidate consistent with the observed sample, or `none` if no candidate survives. `modelStore_characterized` packages nine properties of this object. Some properties are unconditional; others retain premises inside the corresponding record fields. In particular, exact state minimality assumes complete and sound presentation patterns and pairwise separation, tightness of the revision bound assumes an individually isolating kill family, and identification in the limit assumes a candidate consistent with the entire observed stream. [S1]

> With k candidate-list entries, the number of output changes is at most k, including a possible final transition to `none`. An isolating kill family attains this bound. Every infinite observation stream eventually produces a constant output. When a candidate remains consistent with the whole stream, the eventual output is consistent with every observed prefix. Predictive correctness on unobserved inputs requires additional coverage or identifiability assumptions. The generic settling time is defined by noncomputable choice; these results do not supply a uniform stopping time or an online certificate that no future revision will occur. [S2]

Repeated or observationally equivalent candidates may make the tightness/separation premises impossible. The empty store still settles at `none`. These are valid cases of the formal theorem and should remain compatible with the prose.

## 3. Exact pooled state price — replace neural-width or compute claims

> Under complete and sound presentation patterns and pairwise candidate separation, the least cardinality of a finite commutative pooled state space computing first-consistent abduction equals the reachable version-space index. The lower bound ranges over the declared `PooledCode` grammar, and `killUnionExact` constructs a machine attaining it. At each observation, the embedding receives the full tuple of all candidate predictions and the observed label. The theorem measures pooled state cardinality. It leaves the cost of evaluating the decoder on every candidate, producing that tuple, computing the embedding, and reading out the state outside this measure. [S3]

Use “exact pooled state cardinality” for this theorem. Any conversion to bits, neural feature width, parameters, FLOPs, or latency needs its own encoding and cost argument. Candidate generation, learned decoder changes, and expansion of the hypothesis family are separate operations from the fixed-store dynamics.

## 4. QLA and arithmetic — replace “all finite-precision attention obeys the bound”

> The QLA object performs a left-to-right recurrence with fixed token-write maps and a readout of its final stored state. When each coordinate’s stored addition is associative, commutative, and has a zero identity (`Arith.Lawful`), the recurrence equals a commutative pooled aggregate. With finitely many coordinates, finite coordinate carriers, a finite task meet-semilattice with top, generation of that task by the token map, and correctness on every finite history, its inference-state height obeys
>
> \[
> h(\mathrm{State}_\rho)-1\leq
> \sum_c\bigl(h(\mathrm{Idem}(A_c))-1\bigr).
> \]
>
> Here the resource is the ordered structure of idempotents in the coordinate monoids. The theorem quantifies over all histories, not a bounded benchmark. Input-independent-query softmax has a corresponding numerator/denominator write construction; applying the bound to an implementation still requires its arithmetic laws and the stated correctness hypotheses. [S4]

> The arithmetic assumptions are substantive. One-sided saturating counters satisfy them. Two-sided signed clamping can fail associativity; the source exhibits a three-write order-sensitive layer and proves that it has no commutative pooled representation of the specified kind. For generated meet-based inference tasks with correctness on every finite history, all-wraparound coordinates allow only a constant semantic readout. These statements have different arithmetic and task scopes. [S5]

Ordinary rounded floating addition must not be silently supplied as a lawful monoid. Nor does the fixed-query construction establish a reduction for arbitrary input-dependent queries that reread retained keys and values. If a token already contains contextualized information, the work and information used to prepare that token remain outside this recurrence’s accounting.

## 5. Limit-event claim — replace “tight Sigma-2 floor” or hierarchy-completeness wording

> Eventual constancy yields a representation of each limit-output event as a countable union of countable intersections of finite-prefix output events. A separate two-candidate witness shows that a limit event need not be determined by any fixed finite prefix. This is an upper representation together with a failure of uniform finite-prefix determination. It does not prove Sigma-2 completeness or a sharp Borel lower bound. [S1, S2]

In the supplied witness, selecting the first candidate in the limit is equivalent to every observed label being zero; under the usual discrete product topology that event is already closed. The along-stream statement and the across-parameter analytic-event statements also remain separate formal contexts; the source explicitly leaves their common ambient-frame theorem as future work.

## 6. Numerical paragraph — report the audited failure with its exact scope

> We evaluated reduced equations of the recovered symmetric-function lookup construction on CPU. In one independently audited float32 case, n=16,384, Hamming count k=8,192, and the source choice lambda=n+1 produce five equal maximum logits, including the correct index. Exact rational reconstruction matches all 16,385 formed logits of the specified staged arithmetic. Even exact real softmax of those rounded logits assigns the correct index less than one fifth of the mass. The symmetric label profile +1 at k and −1 elsewhere therefore yields a negative output; the executed float32 score is approximately −0.600000024. A separately implemented centered-logit reference succeeds. The two implementations are different floating-point programs. This diagnoses numerical fragility of this realization while leaving the real-arithmetic existence theorem intact. [R1]

> A separate geometric-tail argument sharpens the real construction to lambda=2 with signed margin at least (exp(2)−3)/(exp(2)+1), approximately 0.5231883. This refines the recovered source’s lambda=n+1 choice. A further downstream Lean proof constructs an actual `Model n (Fin 7) (Fin 2)` with profile `[1,1]`, realizing every symmetric Boolean function with signed margin greater than one half for nonzero attention sharpness. The residual model width is seven and each head width is two. This fixed-width realization still stores n+1 target-dependent labels in positional embeddings, and its coefficients depend on n and attention sharpness. Fixed feature width therefore does not remove the linear target-table storage, length-dependent positional values, large raw scores, or numerical error obligations. [R1, R2]

> The earlier scalar floating-point tests do not execute this new matrix realization. Equality of their real-valued score formulas does not identify their floating-point operation order. The observed scalar failure and the centered control retain their original scope; finite-precision behavior of the new matrix program requires a separate implementation and error analysis. [R1, R2]

Describe these as reduced-equation diagnostics. They contain no neural training, held-out generalization test, full canonical network execution, or certified GPU/IEEE kernel. The final measurements distinguish the exact rational effective count of the stored mean from its rounded reconstruction.

## 7. Evidence status, author questions, and novelty

**Recovered original statements:** Sections 1–5 describe declarations present in the recovered original source. The ModelStore closure compiled unchanged within the selected 222-module Lean 4.31 build. `AuditModelStore.lean` then successfully printed the signatures and axiom dependencies of twelve original declarations and the defining premises. The checked declarations use only standard foundational axioms. The final logs and `verification_summary.json` record the exact scope; this is stronger evidence than the audit driver's preparation alone.

**New review evidence:** Section 6’s selected arithmetic failure has an independent exact-rounding check. The lambda=2 tail bound, its connection to the original model, and the additional seven-coordinate matrix construction are review-time refinements with separate proof artifacts. The perturbation analysis remains separate from a complete finite-precision implementation certificate. These developments are distinct from the recovered original theorem and from historical novelty claims.

**Specific author questions still affecting the manuscript:** Which manuscript revision was proved by this source revision? Which actual neural implementation, if any, is intended to instantiate `Arith.Lawful` and the all-histories QLA correctness premise? Is evaluating the full candidate-prediction tuple intended as an oracle interface or a costed implementation? Which result is claimed as the original contribution beyond classical finite-candidate stabilization, version-space minimization, and the surrounding Myhill–Nerode/Gold framework?

**Novelty wording for the current revision:**

> Our contribution claim concerns the precise constructive results and their formal composition in the stated model. Formal verification establishes the encoded propositions under their premises; it does not establish historical priority. We leave priority claims for theorem-by-theorem comparison with prior work. [S1–S3]

## Source references

Paths below are relative to `internal-54ab74c/` in the recovered source package.

- **S1:** `transformers/TLT_Proofs/ModelStore/Machine/Characterization.lean`: `StoreCharacterization`, `modelStore_characterized`, `limit_event_not_prefixDetermined`, and the module’s scope discussion.
- **S2:** `transformers/TLT_Proofs/ModelStore/Machine/GoldSettling.lean`: `mindChanges_le_length`, `mindChanges_killEnum`, `fitSet_settles`, `abduce_settles`, `abduce_gold_identifies`; `Machine/Omega.lean`: `settlingTime`, `limitAbduce_gold`, `limitAbduce_event_eq_iUnion_iInter`.
- **S3:** `transformers/TLT_Proofs/ModelStore/Machine/WidthLaw.lean`: `PooledCode`, `pooledAggregate`; `Machine/WidthLawSatellites.lean`: `pooledIndex_isLeast`, `pooledBehavior_killUnionExact`.
- **S4:** `transformer-program/exchange-witness/ExchangeWitness/Arithmetic.lean`: `Arith.Lawful`; `LinearAttention.lean`: `QLA`, `QLA.Correct`, `QLA.state_eq_aggregate`, `QLA.exchange_height`, `QLA.softmax`.
- **S5:** `transformer-program/exchange-witness/ExchangeWitness/Clamped.lean`: `clamp_lawful_iff`, `clampWitness_not_pooled`, `saturating_lawful`; `Wraparound.lean`: `wrap_readout_const`, `wrap_computable_iff`.
- **R1:** `modelstore_integrity/numerical_review/INDEPENDENT_NUMERICAL_REVIEW.md` and `independent_gaussian_review.json`, with the checked source `transformer-program/head-depth/HeadDepth/Symmetric.lean`: `lookup_bottom_query`, `topForm`, `lookup_logit`, `lookup_score`, `realizable_symm_two`.
- **R2:** New review-owned proof `heads/ConstantWidthLookup.lean`: `HeadDepthRefinement.ConstantWidth.witness_score_eq_raw`, `witness_margin_two`, and `symmetric_model_seven`; SHA-256 `842c5e1e74a02f5f0058215f1d899b6cf9c76bb87630c6841babec24273b79e1`. It imports the separately added `HeadDepthMarginBridge` and leaves the recovered original source unchanged.
