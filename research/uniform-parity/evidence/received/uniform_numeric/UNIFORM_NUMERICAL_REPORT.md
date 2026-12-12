# Fixed-weight parity candidate: matrix execution

12 December 2026. This is a numerical experiment on a **new candidate construction**, not a newly Lean-verified theorem, training result or established historical-novelty claim. The previous seven-coordinate experiment is unchanged.

## Outcome

The candidate uses the same eight attention projection matrices at every tested input length, with seven residual coordinates, two head coordinates and one head in each of two layers. Every small full-network parity case passed. A direct float32 execution fails on the all-ones input of length 4,096, while float64 passes that same full-network case.

The exact-real candidate therefore has a useful numerical implementation, but fixed weights do **not** establish fixed-precision robustness. The positional magnitudes remain unbounded, and the positional rule explicitly contains the parity pattern.

## Literal construction executed

State coordinates are `[b, q, r², r³, ν, t, out]`, with r=j+1. Input tokens have b=x and q=0; the final query token has b=q=1. Positional coordinates are r², r³ and ν=(-1)^r, so ν is −1 at count index0, +1 at index1 and alternates thereafter. This is a fixed explicit parity feature, not a task-independent positional representation or an arbitrary learned table.

First head:

- WQ reads r² with coefficient 8.
- WK reads b.
- WV reads q.
- WO writes to t.

Second head:

- WQ reads q with coefficient 12 into its first head coordinate and t with coefficient −8 into its second.
- WK reads r² and r³.
- WV reads ν.
- WO writes to out.

The final linear readout selects out at threshold zero. β=1. Both layers include residual addition, have no MLP or normalization, and use the source model's full or causal mask. Bottom is executed before top. There are **112 dense projection slots, ten nonzero entries**, and no projection coefficient depends on n.

The bottom query value should be

\[
t=\frac{1}{k+1+(n-k)e^{-8(n+1)^2}}.
\]

The final query logit at position r is `12r²−8tr³`. The experiment compares with the ideal reciprocal-cubic reference, using t=1/(k+1) only as a separate real-formula diagnostic. Actual execution obtains t through the first attention layer; it does not substitute an exact count or reciprocal.

## Execution and tests

The implementation imports only the previously used generic matrix-layer evaluator, bound to SHA-256 `7159f652b85986a543f93d7e0d1d3c341b9f783a76a945d3b6c36b8a883caf0a`. All new matrices, embeddings and experiment logic are separate in `uniform_matrix.py`.

Environment: Python 3.12.16, NumPy 2.3.5, OpenBLAS 0.3.30, one CPU BLAS thread. Positional squares/cubes are first computed exactly using int64 over the tested range, then converted once to float32 or float64. This avoids inserting an extra staged-rounding error into the polynomial positional rule. Softmax subtracts row maxima. Full all-token runs use query blocks of 128 only to bound intermediate memory.

| Test | Result |
| --- | --- |
| All parity inputs at n=0,…,10, both masks and both dtypes | **8,188 full all-token forward passes**, all correct. Minimum signed margin≈0.9993290748. |
| Matrix identity | Within each dtype, all eight matrix arrays have identical byte hashes at every tested length. |
| Larger selected sweep | 210 query-dependency-pruned conditions at n∈{32,128,512,2048,4096}; seven selected counts, three arrangements, two dtypes. |
| Float64 selected conditions | All 105 correct. |
| Float32 selected conditions | The all-ones input at n=4096 fails; it appears under all three arrangement labels, which describe the **same input**, not three independent failures. |
| Full-network confirmations | Eight all-token forward passes: n=2048,k=1024 and n=4096,k=4096, both masks and both dtypes. |
| Total experiment runtime | Approximately 2.6 seconds on this CPU. This is not a performance comparison to another architecture. |

The pruned evaluator retains Q/K/V/O projections and both attention computations for the final query, while omitting token outputs proven irrelevant by the matrix sparsity. It is explicitly distinguished from the full all-token confirmations and is not claimed bitwise equivalent under every floating-point reduction.

### Decisive full-network case

For n=4096,k=4096, the correct parity label is false, hence a negative raw score is required.

| Arithmetic | Full-mask score | Signed margin | Result |
| --- | ---: | ---: | --- |
| Float64 | −0.9999876876 | +0.9999876876 | Correct |
| Float32 | +0.9993293285 | −0.9993293285 | Incorrect |

The causal-mask results are identical. The float32 maximum moves to count index 4095 (r=4096), with target index 4096 (r=4097) receiving attention weight≈0.0003353501. Float64 keeps its maximum at the correct index, with target weight≈0.9999938438.

The recorded float32 reciprocal t implies count 4095.999999940381, so the count error is only about−5.96×10⁻⁸ in this case. The critical distortion is in the stored polynomial positional values and their large dot-product combination: the true target's float64 formed logit is 67,141,636, whereas the float32 formed logit is 67,141,616. Its left neighbor is 67,141,624 in float32 and wins. This is a numerical diagnosis from the full forward trace, not an independently certified IEEE kernel analysis.

At n=2048,k=1024, both dtypes and both masks pass; float32 signed margin is ≈0.9999753237. No global first-failure threshold or arbitrary-length float64 guarantee is inferred from the selected grid.

## Interpretation and next step

This execution supports the candidate's intended matrix mapping and fixed-weight property across the tested lengths. The exact-real all-length guarantee still belongs to the separate mathematical/formalization work; finite tests cannot prove it.

The construction uses a fixed length-independent positional **rule**, but its r² and r³ values grow with position, and its parity coordinate is target-specific. It does not learn parity from data or establish success with task-independent positional features. The number of stored token coordinates remains O(n); dense all-token attention remains O(n²) interactions per layer. Explicit final-query dependency pruning is O(n) for this particular sparse construction.

The float32 failure is specific to this implementation and resource choice. It should guide an explicit precision/error theorem or a separately justified numerical evaluation scheme. It does not disprove the exact-real candidate or rule out other finite-precision parity constructions.

## Artifacts

- `uniform_matrix.py`: candidate definition and the complete executed experiment.
- `run1/uniform_matrix_results.json`: all observations, full matrices, matrix-identity hashes and source-code hashes.
- `UNIFORM_NUMERICAL_SUMMARY.json`: compact outcome and source/result identities.
- `SHA256SUMS`: final artifact identities.

No existing source theorem, release candidate or public site was changed. No Lean build, training, GPU or paid service was used.
