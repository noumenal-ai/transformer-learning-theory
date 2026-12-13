# The theorem's novelty after the closest comparisons

Assessment date: 12 December 2026 (India). This is a research assessment of the published RC4 claim, not another publication or archive audit. No public files were changed. Mathematical deductions and research recommendations below are explicitly our assessment, not claims made by the cited authors.

During this research turn a new reciprocal-count/cubic-address construction was developed for the first target below and passed fresh Lean 4.31.0 checks through its literal matrix bridge. Its distinct prior comparison is in `UNIFORM_CANDIDATE_PRIOR_COMPARISON.md`; historical novelty remains unresolved. The verdict here applies to the already published RC4 result, not to that stronger new theorem.

## Decision

**The present theorem is a useful formal, model-specific construction. The evidence does not support presenting it as a major new discovery about transformer depth, attention, or learning.** A newly located paper, submitted on 8 December 2026, is substantially closer than the comparisons previously recorded. The broad existence claim now looks like a plausible adaptation of an existing count-to-position Gaussian lookup. The exact dimensions, the precise linear-readout model, the uniform exact-real margin, and the checked bridge into the project's Lean model remain useful specific deliverables. Their mathematical priority remains unresolved.

This distinguishes three questions: whether the proof is correct; whether the theorem changes what researchers know; and whether the formal artifact makes an existing idea more trustworthy or reusable. Strong evidence on the first and third does not settle the second.

## Precisely what the present construction says

For each input length n and each Boolean profile F on Hamming weights 0 through n, the construction supplies a two-layer attention-only model, one head in each layer, seven residual coordinates and two head coordinates. It uses additive token/position embeddings, residual connections, a dedicated query token, softmax attention, a linear threshold readout, and no MLP or layer normalization. The score has the correct sign with exact-real margin greater than one half at lambda = 2, for nonzero beta.

The model is a family indexed by n and F. It stores all n+1 target signs in positional coordinates and uses length-dependent numerical magnitudes. It is not a single fixed-weight algorithm for arbitrary lengths or arbitrary targets. It supplies an existence construction, not a training or generalization theorem. These distinctions follow directly from `ConstantWidthLookup.lean`, in particular the positional label coordinate and the query coefficient proportional to n+1.

## Closest primary comparisons

| Primary source and exact location | What is already established | Difference from RC4 and assessment |
|---|---|---|
| [Viswanathan, Dimitrov, Rocca and Sirikonda, 2610.25341v1](https://arxiv.org/html/2610.25341v1), symmetric-function theorem and released formalization | Exact one-layer head complexity equals the number C(F) of adjacent profile sign changes in its fixed-query attention-only model with additive positions. The linear-fractional characterization and formal proof are prior work. | **Already known.** RC4 correctly credits the one-layer law. Neither that law nor its formalization can be presented as the new result. |
| [Hsu and Xu, 2608.04243v1](https://arxiv.org/html/2608.04243v1), Theorem 3 | For a symmetric function of threshold degree T, H attention heads and polynomial readout degree D suffice when HD >= T; the corresponding lower bound includes parity. D=1 gives the relevant linear-readout head count, in their representation model. | **Already known related resource tradeoff.** Nonlinear readout degree is a distinct resource from adding an attention block. Their result also prevents treating every one-head symmetric-function construction as automatically new. |
| [Rajaraman, Sundaram and Tesfaye, 2609.04046v1](https://arxiv.org/html/2609.04046v1), parity hierarchy and concluding open questions | The exact n-head parity lower bound survives unrestricted embedding dimension and precision in the one-layer model. Almost all Boolean functions require exponentially many heads. An explicit family with an exponential one-layer versus shallow-depth gap is left as a question. | **Already known lower bound; unresolved stronger target.** The symmetric n-to-one per-layer reduction is not an exponential head separation, and unrestricted width cannot be ignored when comparing deeper simulations. |
| [Chiang and Cholak, ACL 2022](https://aclanthology.org/2022.acl-long.527.pdf), Proposition 1 and Appendix A | A constant-width, two-layer parity construction counts first and uses position information to obtain the parity. It uses ReLU feedforward processing and length-dependent position coordinates. | **Mechanism and qualitative depth advantage already known.** RC4 has a different attention-only, linear-readout resource statement; it does not discover that two layers can recognize parity. |
| [Kozachinskiy and Steifer, 2501.02535](https://arxiv.org/abs/2501.02535), construction in the [author PDF](https://kozmath.github.io/papers/tran_parity.pdf) | A three-layer constant-dimensional parity transformer has weights and positional encoding independent of length. Its construction retrieves a parity label at the position matching the count. ReLU processing is part of its model. | **Count-to-position lookup and complete length uniformity already known in a broader architecture.** It does not directly supply the no-MLP theorem. Its positional values can grow much faster than a polynomial. |
| [Kozachinskiy, Steifer and Walega, 2602.05896v3](https://arxiv.org/html/2602.05896v3), Theorem 3 and construction | The current version excludes parity for a one-layer fixed architecture with any constant number of heads, allowing ReLU feedforward processing. It also supplies a four-layer construction with polynomially bounded length-independent positions, softmax, no layer normalization, and causal or noncausal masking. | **Already known broader one-layer limitation.** Earlier comparisons used v1's weaker one-head result. The version history records the multihead extension in v2 and corrections in v3, dated 5 September 2026. Update the research comparison to v3. It does not determine finite-n exact head minima with growing width. |
| [Hu et al., 2504.15956v2](https://arxiv.org/html/2504.15956v2), Theorem 3.3, interpolation construction, Appendix G | Attention without FFNs already has universal approximation constructions. Its two-layer result uses sequencewise linear transformations and growing resources; the more native padded construction has three layers and growing dimensions. | **General attention-only expressivity already known; exact RC4 resource bound not directly subsumed.** On a finite Boolean domain, sufficiently accurate uniform approximation gives exact classification, so “exact versus approximate” alone is not a useful novelty argument. |
| [Hampe, Strobl, Angluin and Frank, 2503.22076v2](https://arxiv.org/html/2503.22076v2), Sections 3–5 | Dictionary lookup has concise single-head, constant-dimensional constructions with logarithmic precision for colocated key/value pairs. The exact constructive result uses average hard attention; softmax is investigated with temperature. Separating keys and values exposes a one-layer communication-size lower bound and a two-layer upper bound. | **Lookup as a mechanism is already established.** This is not the same exact-softmax theorem, but it shows why representation and total resource accounting matter more than head count alone. The current version is dated 26 October 2026. |
| [Xie et al., 2612.12433v1](https://arxiv.org/html/2612.12433v1), Theorem 3 and Appendix E.5 | **Newly located closest comparison, submitted 8 December 2026.** E.5 gives two shared single-head attention-only loops at dimension nine: average the bits, then use Gaussian position lookup for parity. It permits length-dependent positions and uses one final ReLU to repair the missing count-zero address. Theorem 3 gives two single-head loops with length-independent logarithmic-growth positions, but includes MLPs. | **Broad claim very close to known.** Adding RC4's query/address-zero slot, allowing separate layer weights, changing parity labels to the target profile, and changing value scaling appear to yield the same existence mechanism. This is an adaptation assessment, not a claim that the paper states the exact seven-coordinate, two-head-coordinate, linear-readout theorem. |

## Strict classification of the proposed contributions

| Claim or deliverable | Classification | Why |
|---|---|---|
| A single attention layer needs C(F) heads for symmetric targets | Already known | Exact prior theorem and formalization. |
| More depth can replace many parallel heads on parity | Already known qualitatively | Several earlier constructions establish the phenomenon under differing architectures. |
| Count first, then retrieve the label at the matching position | Already known mechanism | Explicit prior parity constructions and dictionary-lookup results. |
| Two one-head softmax layers realize arbitrary symmetric profiles via a target-label positional table | Likely routine adaptation, pending exact comparison | The newly found Gaussian lookup is particularly close; arbitrary signed labels preserve the dominance argument. |
| Maximum-head minimum min(C(F),1) and total-head minimum min(C(F),2), for depth at least two | Likely routine corollary once the realization is supplied | Zero-head layers act as identities; a network with only one total head reduces to one layer. The remaining lower bounds follow from the credited one-layer law. |
| Seven residual coordinates, head dimension two, linear readout, beta nonzero, exact-real margin > 1/2 | Plausible specific quantitative/formal contribution; priority unresolved | A precise useful implementation statement. Seven is sufficient, not proved minimal; beta rescaling and stronger concentration constants do not by themselves establish broad significance. |
| The literal matrix model equals the scalar lookup, with checked margin proofs | Useful Lean artifact contribution | It closes a semantic modeling gap. The existence of a checked proof does not establish a new mathematical mechanism. |
| Learning theory, trained-model superiority, length extrapolation, or realistic LLM capability limits | Unresolved and currently unsupported by this theorem | A target-dependent, length-dependent construction supplies none of these conclusions. |

### Why the all-depth formula is not a separate large discovery

This is our derivation. Suppose C(F) is already known to be the minimum number of heads in one layer. A nonconstant function cannot use zero heads. A model with a single head in total has only one nonidentity attention block, so if C(F) is greater than one it cannot suffice. The two-head construction supplies the matching upper bound. Adding identity layers supplies all larger depths. These are valuable exact statements to formalize, but their novelty and difficulty should be assigned to the construction and the model bridge, rather than multiplied by the number of equivalent formulations.

## The meaningful uniformity question

**Fixed matrices, task-independent positions, no MLP and no layer normalization could define a worthwhile unresolved boundary—but the words alone are insufficient.** None of the inspected closest primary constructions resolves the version with length-independent positions and a linear readout. Search failure is not proof that the question is open in the literature.

Two loopholes must be closed in the statement. First, merely fixing matrices while allowing positions to depend on length is cosmetic: the n+1 factor in RC4's query can be moved into a key coordinate such as (n+1)j. Second, arbitrary positional values can encode an answer table even if called a positional encoding. Specify the encoding by an explicit formula, its growth, and the cost of representing its values. Do not define “task independent” only by intention.

For a first theorem, use a single explicit language such as PARITY, a dedicated query token, fixed depth/width/head count, fixed matrices, no extra scratchpad tokens, and one preregistered positional map. A concrete initial map is p(i)=(1,i,i^2), with a separately declared periodic extension if needed. The map is independent of n and of any per-length label table. Allow polynomial growth so that the question is not immediately reduced to the familiar bounded-activation sensitivity obstruction. In the bounded-embedding fixed-depth regime, [Hahn's Lemma 5 and its correction](https://aclanthology.org/2020.tacl-1.11.pdf) already constrain single-bit influence; merely re-proving loss of a constant margin there would not be a new capability separation.

This is a **candidate research problem**, not an asserted open problem or an approved headline. Its scientific value would come from showing whether the MLP or length-specific advice is essential to a genuinely uniform attention computation, rather than improving a numerical constant.

## At most two theorem targets

### 1. Resolve a uniform attention-only capability boundary

**Priority: the direct continuation, after locking the model.** Decide whether a fixed small number of no-MLP/no-LN softmax blocks, with one fixed explicit positional map and linear readout, can recognize PARITY for every length without an n-dependent weight or label table.

Falsifiable success criteria:

- A positive result must provide one parameter set, one explicit length-independent encoding, and a proof for every n and every bitstring. Report a margin function and bit complexity; a finite test sweep cannot establish the theorem.
- A negative result must quantify over all weights in the stated architecture and apply despite the allowed positional growth. A proof restricted to the current Gaussian lookup ansatz is only an ansatz limitation, not an attention impossibility theorem.
- Start with two layers and one head per layer. If impossibility depends on exactly this resource restriction, say so. A broad no-MLP impossibility statement would require substantially more work.
- The result must survive comparison with the new December paper's MLP construction and the generic approximation literature. Removing a representational loophole is the point; moving it into an embedding formula does not qualify.

Stop rule: do not sell a fixed-n demonstration, a smaller coordinate count, or a stable floating-point implementation as solving this question. Those are support work.

### 2. An explicit nonsymmetric head-versus-depth separation with all resources visible

**Priority: higher-risk route to a clearly larger theorem.** Find an explicitly computable Boolean family F_n with a shallow attention construction of polynomial total description size, but a one-layer head lower bound larger than linear, ideally exponential. This addresses the direction isolated in the Rajaraman paper rather than repackaging the symmetric hierarchy.

Falsifiable success criteria:

- At minimum prove a superlinear head lower bound for an explicit family, together with a substantially smaller shallow upper bound in a matched model. The stronger exponential goal is a research ambition, not a promise.
- Charge embedding width, positional tables, parameter description/precision, token count and depth. A two-layer model that replaces exponentially many heads with exponentially wide states has not delivered the intended efficiency separation.
- Avoid an existence-by-counting function, a truth-table positional oracle, or a lower bound for only one failed construction. The family and its shallow algorithm must be explicit.
- A threshold-degree bound alone cannot yield a superlinear-in-n head lower bound, since Boolean threshold degree is at most n. This target needs genuinely stronger lower-bound ideas.

Stop rule: if the work only reproduces a linear communication lower bound or parity's n-head law, retain it as a comparison/control result and do not describe it as the stronger separation.

## Consequence for the research story

Retain the exact theorem as a credible artifact and a useful experimental control. Build the next major-result case around a new capability boundary or a new resource separation. Do not confuse the number of checked declarations, the deployment's completeness, or the absence of numerical failures over a finite range with evidence of historical novelty. The next best use of attention is a theorem decision and a causal experiment, not another release candidate.

## Scope and uncertainty

This bounded primary-source review compared the current versions accessible on 12 December 2026, including the newly located December paper. It is not a priority certificate, comprehensive survey, independent peer review, or fresh Lean build. The actual kernel/implementation checks are separate work. The claim that the current existence theorem is likely a routine adaptation is a mathematical assessment of the constructions, not an accusation of copying; internal discovery chronology was not adjudicated.
