# Scientific direction after RC4

Decision memo, 12 December 2026. This is a research prioritization document, not a release review. The published release remains an asset; another release-readiness cycle is not the next scientific step.

## Decision

**Prioritize the newly proposed uniform attention-only parity construction.** Its algebra survives independent review, and it removes a specific limitation of RC4: the original matrices depended on the sequence length. The new candidate uses the same matrices at every length, one fixed positional formula, two layers and one head per layer. The full derivation is in `UNIFORM_PARITY_INDEPENDENT_CHECK.md`.

That candidate is a narrower and more credible next result than an unspecified claim about the limits of intelligence. It is not yet a major-result case: the closest recent constructions may make the difference a modest architectural refinement. Historical novelty, mechanistic novelty, and scientific significance are separate gates.

Keep only one secondary research option: **a genuinely costed selective-refresh question** about computation over reusable contextual state. Treat it as a bounded exploratory pilot. Generic claims that writable intermediate states outperform a frozen context already have close prior art; they are not an available headline.

If the uniform result is already covered or is only a trivial corollary, and the selective-refresh pilot cannot beat strong classical baselines after full resource accounting, position the present work as a formal-methods contribution. A formalized, auditable constructive theorem can be valuable without implying a previously unknown general limit of LLMs.

## What is already established, and what is not

The local RC4 assessment establishes a selected exact-real attention construction, a margin argument, and an explicit seven-coordinate, two-dimensional-head realization. It also explicitly supplies an n+1-entry target-label table through position embeddings and uses length-dependent magnitudes. The manuscript corrections show that mixed pooling changes the update algebra, and that ModelStore receives candidate predictions in its encoder. Those facts constrain the interpretation of the current result. [Local evidence: `ATTENTION_RESULT_ASSESSMENT.md`; `HEADS_DEPTH_AUDIT.md`; `Manuscript_Corrections_ModelStore.md`.]

Numerically executing the new matrices is essential evidence, but success is not a learning result. Repairing a float32 failure by stable evaluation, a higher dtype, or an O(log n) precision budget is normally a numerical-analysis or verification contribution. It becomes a deeper resource result only if a precise lower bound covers the allowed representations and reparameterizations, and a matching construction meets that bound.

Two experimental traps are especially important. Supplying arbitrary count labels in the PE and recovering them is lookup. Conversely, if an unseen count label is an independent random bit and is neither observed nor supplied, every learner has expected accuracy one half on it. Holding out such labels cannot establish a surprising learning failure. Holding out only input permutations while showing every count label primarily tests counting and invariance.

## Priority 1: fixed matrices across lengths, with no MLP

### Exact hypothesis and current status

The candidate solves odd-positive parity with seven residual coordinates, two heads total, no MLP or normalization, and a linear readout. Its length-independent positional map is `(r²,r³,(−1)^r)` plus zero coordinates, where r starts at one. The first head approximates the reciprocal of the positive-bit count including a sentinel. The second uses a cubic positional score whose maximum is at that count. Independent analysis gives a signed exact-real margin greater than 4/5, stronger than the required 1/2.

The scalar logit-gap, margin statements and actual matrix-to-scalar bridge have now passed Lean 4.31 with warnings treated as errors. The parity-position feature and polynomially unbounded magnitudes are explicit assumptions. Neither is an arbitrary table of input answers. Neither may be hidden in a claim of unconstrained “general reasoning.”

The construction is a promising follow-up because it replaces a real quantifier limitation: for each length, there exists a network becomes one network that works for every length. This is a precise explanation of why it could matter. The contribution would still be limited if the closest literature already yields the same statement with a short substitution.

### Closest comparison and evidence needed

The novelty review should compare exact models against Xie et al. (8 December 2026), particularly the uniform parity construction with an MLP and the nearby attention-only construction with length-dependent embeddings. Count/lookup, a few loops, and parity as an example are already present there; the potentially distinguishing claim is the simultaneous combination of fixed matrices, length-independent PE, no MLP/LN, constant width, and a linear readout. [Primary source: https://arxiv.org/html/2612.12433v1, Appendices E.4–E.5.]

Kozachinskiy, Steifer and Wałęga's *Parity, Sensitivity, and Transformers* is also a required exact comparison. Its architecture and latest version matter: no claim of an open problem should rest on an earlier one-head lower bound or on overlooking a feed-forward block. [Primary source: https://arxiv.org/abs/2602.05896.]

A failure to find an identical theorem is not proof of novelty. Record each comparison by parameters, PE dependence on n, nonlinearities, readout, masking, precision, and exact theorem conclusion. Reuse known lemmas with attribution.

### Minimal CPU protocol

First execute the fixed rational matrices literally, preserving the stated residual maps. Exhaustively enumerate input strings up to n = 12, run both causal and full final-query-compatible masks, and compare the final sign and margin with an arbitrary-precision scalar reference. At larger lengths, test every count class where affordable, using multiple token permutations to catch implementation defects. Include n = 0 and boundary counts k = 0, 1, n−1, n.

Sweep float32 and float64 over a geometric length grid, extending until failure or an explicit CPU/memory cap. Record the matrix hash, PE formula, dtype, count, formed logits, output, reference output, margin, and total operations. Computing only the necessary final-query outputs at long lengths is valid if a small exhaustive comparison establishes that this dependency slice agrees with the full matrices.

Use three distinct reference points: an exact count/parity algorithm to establish task correctness and efficiency; the original length-indexed RC4 construction to isolate the uniformity change; and the closest published uniform construction to compare architecture assumptions. Do not call any of these a fair performance competitor unless they have the same input access, resources and task.

The construction does not require learning experiments or Azure. Training the symbolic matrices from scratch can be a later optimization study, but it should not delay an exact proof or be used to manufacture significance.

### Success and kill criteria

Success requires a correct all-length proof, an exact architecture statement, executed implementation evidence, and a defensible theorem-level distinction from the closest primary work. The higher scientific-value case needs an explanation of which formerly necessary resource this eliminates and why that resource mattered.

Kill or downgrade the major-result framing if any of the following holds: the same theorem is already proved; the difference is a routine removal of a helper readout with no meaningful resource consequence; n dependence reappears in the parameters or PE; hidden advice supplies input answers; or the all-length claim survives only by weakening the declared architecture. A floating-point failure does not refute the exact-real theorem, but it does kill any corresponding native-dtype claim at that length.

Do not turn bounded-PE/constant-norm impossibility into a replacement headline. Such a result may merely reproduce familiar attention-sensitivity limitations.

## Priority 2: selective refresh under a full cost model

### Specific hypothesis worth a short pilot

Ask whether adaptively refreshing only s contextual slots per round can improve the achievable work/latency frontier over the best fixed schedule of initial full refreshes followed by frozen-context query steps. Every read, write, controller decision, and stored value must be charged. The controller cannot inspect the entire input for free or receive intermediate answers from an external oracle.

This question is deliberately narrower than “thinking creates useful representations.” Xie et al. already compare frozen KV with refreshed context and analyze hybrid schedules. Sanford, Hsu and Telgarsky already connect attention depth with parallel computation, including pointer-following constructions. Broad scratchpad expressivity is also established terrain. [Primary sources: https://arxiv.org/html/2612.12433v1; https://proceedings.mlr.press/v235/sanford24a.html; https://arxiv.org/html/2310.07923v5.]

No claim is made here that the selective-refresh question is an established open problem. Prior-art checking is the first gate. It is a riskier and longer route than the uniform parity refinement.

### Minimal protocol before any training

Implement a CPU simulator for layered pointer problems and a second, irregular compositional-DAG family. Randomize labels and input ordering. Measure cold single queries and repeated queries separately; preprocessing and reuse must not disappear through amortization without being reported.

Compare serial pointer following, full pointer doubling, every feasible fixed refresh-then-freeze schedule, and a work-efficient balanced composition algorithm. Include conventional bounded memoization for repeated-query settings. An oracle cache or oracle controller may appear only as an explicitly unattainable diagnostic bound.

The balanced baseline is critical. For a chain of layered maps, composing adjacent blocks on a binary tree can reduce the number of active maps at successive levels. A selective-refresh method may therefore rediscover an ordinary work-efficient reduction. That would explain a useful implementation improvement, but it would not substantiate a new principle of intelligence.

Record precision and stored bits, total key-query products or equivalent primitive operations, value reads/writes, controller work, critical-path rounds, and peak live state. Give each system the same input representation and composition primitive. A baseline denied the primitive supplied to the proposed system is not matched.

Only if a frontier advantage survives those controls should a small learned controller or tiny transformer experiment be attempted. Use disjoint graph seeds, held-out relabelings, larger depths and lengths, and at least three seeds. Start with CPU; a short, explicitly capped Azure run is justified only after the symbolic pilot identifies a question that training can actually answer.

### Success and kill criteria

A meaningful success would be a precise new tradeoff with a constructive upper bound, a lower bound or necessity result in the same computation model, and a measured effect consistent with those resource quantities. A neural improvement on its own is insufficient if it is explained by the classical baseline or an uncharged controller.

Stop this direction if the advantage vanishes when all work is counted; it is exactly balanced reduction or standard memoization; it depends on hidden answer access or unequal primitives; an existing theorem already covers the new axis; or no clean model admits a tractable question. Do not use a generic “finite memory cannot solve unbounded tasks” argument to rescue the project.

## How this supports the public goal

The next public scientific statement should be the strongest exact claim that survives these gates, explained with its assumptions and accompanied by an executable demonstration. The uniform construction offers a compact, checkable story if it survives novelty review. The selective-refresh pilot offers a route to practical relevance only if it survives total-cost accounting.

Neither result makes virality predictable. Audience testing and scientific evidence answer different questions. A viral framing that exceeds the proved scope would spend the trust that the formalization is meant to earn.
