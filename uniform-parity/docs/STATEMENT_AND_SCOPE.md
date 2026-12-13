# Exact statement, evidence and remaining questions

## Capability statement

For every natural number `n`, including zero, and every length-`n` Boolean input, one fixed pair of attention layers computes whether the number of ones is odd.
The signed output margin is strictly greater than `1/2` in exact real arithmetic.
The same token embeddings, two layers, positional formula, linear readout and zero threshold apply to all lengths.
The layers are different from each other; this is not weight tying between layers.

| Resource or convention | Contract |
| --- | --- |
| Input | n bit tokens, then one distinguished query; N = n + 1 positions |
| Depth and heads | Two attention layers; one head each |
| Dimensions | Seven residual coordinates; two head coordinates |
| Processing | Softmax at β = 1, residual addition, no MLP or layer normalization |
| Output | Fixed linear readout; positive means odd, negative means even |
| Mask | Query sees every position including itself; full and causal both qualify |
| Uniformity | One fixed pair of layers, comprising eight projection matrices, and one positional function for all n |
| Position cost | Quadratic and cubic unbounded values, plus an alternating parity feature |
| Arithmetic | Exact real softmax; no all-length IEEE guarantee |

Seven coordinates are sufficient in this construction, not proved minimal.
The formal model lists layers top first; its execution applies the bottom layer first.
The final query visibility requirement is part of the `Mask` type.
Other attention rows may differ between admissible masks without changing the final query score.

## Mechanism and positional structure

At zero-based position `j`, put `r = j + 1`.
The coordinates are `[bit, query_marker, r², r³, positional_sign, reciprocal, output]`.
Bit tokens embed as `[bit,0,0,0,0,0,0]`, and the final query as `[1,1,0,0,0,0,0]`.
The common positional rule adds `[0,0,r²,r³,(-1)^r,0,0]`.
Its sign is positive at odd count index `j` and negative at even `j`.
This supplies parity structure at possible count addresses; it does not contain the parity of the input already computed.
It is therefore task-relevant, not task-independent.

For `k` input ones, the first head writes

```text
t = 1 / (k + 1 + (n-k) exp(-8(n+1)²)).
```

The second head forms `12r² - 8tr³` and reads the alternating labels.
The scalar proof bounds the target-relative logit gap and the full competing softmax tail uniformly in length.
The matrix bridge proves equality between that scalar score and the actual model score.
See [UniformScalar](../proof/UniformScalar.lean), [UniformModel](../proof/UniformModel.lean) and the [source conventions](../proof/README.md).

The fixed architecture has 112 dense projection slots and ten nonzero entries.
Its symbolic description is constant size, but materializing N token states uses O(N) real coordinates and full all-token attention uses O(N²) interactions per layer.
Explicit integer positions through N³ need O(log N) bits each, or O(N log N) bits in total.
This accounting does not bound the bit cost of exact softmax or intermediate real values.
Fixed weights and a constant output margin do not imply bounded activation magnitudes or numerical stability.

## Claim and evidence status

| Claim | Status and supporting evidence |
| --- | --- |
| All-length exact-real parity, fixed matrices and positions, margin > 1/2 | Fresh local six-module Lean check passed; [receipt](../checks/formal/local-minimal-final-20261213/RESULT.json), [printed definitions and axioms](../checks/formal/local-minimal-final-20261213/AuditUniform.log) |
| Literal matrices compute the analyzed scalar score | Checked `witness_score`; definitions included in the audit |
| Selected comparison with credited one-layer law and RC4 | Fresh thirteen-module check passed; [receipt](../checks/formal/local-comparison-final-20261212/RESULT.json); not a full-library build |
| Only standard axioms in advertised declarations | Seventeen declarations printed `[propext, Classical.choice, Quot.sound]`; [integrity receipt](../checks/formal/INTEGRITY_REVIEW.json) |
| New matrix execution is a real program, with a float32 counterexample | Four decisive full-network forwards plus a small fixture; [local numerical report](../checks/numerical/NUMERICAL_REPRODUCTION.md) |
| Browser implements the same fixed matrices for small inputs | Separate binary64 engine and finite cross-implementation checks; [test description](../checks/demo/README.md) |
| New simultaneous resource statement relative to inspected work | Supported construction-level comparison, with unresolved historical priority; [comparison](PRIOR_WORK_COMPARISON.md) |
| Trainability, minimal width, bounded positional state, arbitrary-length float64 correctness | Not established |

Six project files suffice for the upper theorem; seven optional files support the broader comparison.
Public Lean and Mathlib dependencies are separately pinned.
Fresh source compilation succeeded using an isolated complete public dependency cache.
Cold-network preparation stalled, so a successful clean-network setup is not claimed.
The [formal-check summary](../checks/formal/README.md) preserves failed preparation attempts separately from the successful proof checks.

The credited one-layer head law implies that every fixed finite one-layer head budget H fails on parity once n > H, even if its other dimensions and parameters may be redesigned for that length.
Together with the new two-layer witness this gives a scoped head-versus-depth consequence.
The lower bound is prior work and the combined consequence is a mathematical deduction, not a newly added Lean wrapper theorem.

## What the numerical demonstration establishes

The new full-network case uses n = k = 4096, every bit one, full attention and β = 1.
Its correct raw score is negative.
On the recorded local Apple ARM64/Accelerate run, float64 returns approximately `-0.999987688`, with maximum at count index j = 4096, address r = 4097.
Float32 returns approximately `+0.999329329`, with maximum at neighboring j = 4095, address r = 4096.
The reciprocal is already close to its reference value; rounding of the large polynomial score terms changes the selected maximum.

The distinct older RC4 case uses n = 8192, k = 4096, prefix ones, β = 1 and λ = 2.
Local float32 returns approximately `+0.333035231` with three tied maxima, whereas the supplied OpenBLAS reference returned approximately `+0.06304498` with two.
Both are wrong for this even-parity input; local float64 returns approximately `-0.574196876` correctly.
The platform difference is retained, not normalized away.
The older rational reconstruction checks formed top logits conditional on the local first-layer mean; it does not certify the whole BLAS/exp/readout kernel.

The saved large-input results, browser-live small-input computations and exact-real proof are labeled separately.
The ideal reciprocal-cubic diagnostic omits the contamination term and is finite precision, not an arbitrary-precision implementation of the formal scalar expression.
These selected cases establish neither a universal failure threshold nor that all float32 implementations fail.
They do establish that the exact-real margin alone does not certify this floating-point program.

## Actual unresolved scientific questions

1. Does an equivalent prior construction establish the whole simultaneous statement under matched conventions?
   The focused five-source comparison supports the selected contribution wording but is not a priority certificate.
2. Can comparable uniform no-MLP capability be obtained with weaker positional growth or without the supplied alternating task feature?
   Width seven is also not proved minimal, but further parity examples do not settle these questions.
3. What explicit precision/error condition guarantees the constructed computation, and can a stable implementation preserve it at growing lengths?
   Exact-real margin and a few successful float64 cases are insufficient.

The reviewed supplement is published at [Noumenal](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/).
Routine follow-up is distinct: review the launch clip before social distribution and optionally test cold-network dependency setup when the public services cooperate.
None of those is a new theorem requirement or a journal-review dependency.
The historical integration receipts remain unchanged; the publication has a separate source commit, deployment and payload manifest.
No social posting or external outreach is included in this publication.
