# Seven-coordinate attention: actual matrix execution and numerical boundary

12 December 2026. Local CPU experiment on the recovered, Lean-checked construction. No training, Azure, paid model call, source theorem change or publication occurred.

## Finding

**The new seven-coordinate model has now been numerically executed, including every token in both attention layers.** It passes exhaustive small cases. The direct float32 program produces wrong answers on selected larger cases, including parity; float64 remains correct on the tested grid. The result closes the earlier “numerically unexecuted” evidence gap while exposing a concrete implementation obligation.

This is evidence about the stated NumPy/OpenBLAS arithmetic program. It is not a universal theorem that all float32 implementations or all models of this architecture fail at the same length. The failure does not contradict the checked exact-real theorem.

## Exact source mapping

The construction is `HeadDepthRefinement.ConstantWidth.witness` and `symmetric_model_seven` in `ConstantWidthLookup.lean`, SHA-256 `842c5e1e74a02f5f0058215f1d899b6cf9c76bb87630c6841babec24273b79e1`. The recovered original `HeadDepth/Model.lean` was also read; its SHA-256 is `ddb5f1b285ae080da36d05cdedd662d70f91be9ea74d453d317230c9cd98b3f0`.

The implementation retains the exact declared shapes and matrix entries:

- Residual coordinates: `[bit, mean, j, j², ν_j, 1, output]`.
- Separate token and position embeddings, added before the stack. The last query has bit zero.
- First head: zero Q/K; WV reads the bit; WO writes the weighted mean to the second coordinate.
- Second head: Q has coordinates `(2λ(n+1)mean/β, −λ/β)`; K reads `(j,j²)`; V reads `(ν_j,0)`; WO writes to the output coordinate.
- Residual addition after each head; final readout selects output with threshold zero.
- Source layer lists are top-first, so execution applies bottom then top.
- Full and causal masks both include the final query itself among its visible positions.

The primary experiment uses β=1 and λ=2. Additional small model checks include β=1/2 and β=−2. Matrix code uses explicit Q/K/V projections, QK products, softmax-weighted V, WO and residuals. There is no replacement of the first attention layer by an exact integer count.

## Arithmetic and execution scope

Environment: Python 3.12.16, NumPy 2.3.5, OpenBLAS 0.3.30 on x86-64, one BLAS thread. Matrices and states are float32 or float64 as declared. Softmax subtracts its row maximum before exponentiation; there is no raw exponential overflow in these runs. Stored `j²` is formed by multiplying representable j values in the requested dtype. The dominant projected coefficients are exactly representable at the tested β and λ values.

`full_model` computes every token state in both layers. Queries are processed in blocks to keep intermediate attention memory bounded, with no omitted token updates. Block size 128 is the primary setting. A focused block-size-127 check exposes reduction-order sensitivity.

The longer exploratory sweep uses a separately labelled **query-dependency-pruned matrix forward**. It still projects Q/K/V and performs attention, but omits first-layer means and final-layer outputs that cannot affect the final query. This dependency pruning is justified over reals by the model's sparse matrices; floating execution can differ because BLAS may choose another reduction order. Full all-token executions confirm the important failures. The small direct comparisons between these programs differ by at most about 1.20×10⁻⁷ in the tested float32 cases; no bitwise equivalence claim is made.

## Completed observations

| Scope | Result |
| --- | --- |
| Exhaustive n=0,…,5, all bit strings and all symmetric label profiles, both masks and both dtypes | **10,920 full all-token forward passes**, all correct; every signed margin remains above one half. Minimum ≈0.573141396. |
| Small full/pruned and nonzero-β comparison | 108 full forwards and corresponding pruned evaluations at n=8,31,128, β∈{1,1/2,−2}, both masks/dtypes and three profiles. All classify correctly. |
| Long pruned matrix sweep | 756 selected conditions across n∈{128,512,1024,2048,4096,8192,16384}; six specified counts, three bit arrangements, parity/needle/seeded profiles and two dtypes. |
| Float64 on that selected sweep | All 378 conditions correct, with signed margin above one half. This is a finite test grid, not an arbitrary-length guarantee. |
| Float32 on that selected sweep | All selected conditions through n=4096 correct; wrong-sign cases appear at the tested lengths 8192 and 16384. These selected counts are not a population accuracy estimate or a proof of the first failing length. |
| Initial full all-token confirmations | Eight runs at n=8192 and16384 with needle profiles, both masks/dtypes. Float32 fails; float64 passes. |
| Focused parity/reduction checks | Seven additional full all-token forwards, including parity with both masks/dtypes and two block-size comparisons. |
| Exact rational arithmetic check | All 8,193 top logits of the n=8192, k=4096 case reconstructed using binary32 round-to-nearest-even, conditional on the recorded first-layer mean. |

The original all-token/sweep program took about 30 seconds on this CPU, including its eight large all-token confirmations. This timing is a workload record, not an architecture speed comparison.

### A full-model parity failure

At n=8192, k=4096, prefix arrangement, β=1, λ=2, the even parity target is false, so a correct raw score is negative.

| Arithmetic | Full-mask raw score | Signed margin | Result |
| --- | ---: | ---: | --- |
| Float64 | −0.5741968744 | +0.5741968744 | Correct |
| Float32 | +0.0630449802 | −0.0630449802 | Incorrect |

The causal-mask outputs are the same for this case. Block size 127 also gives the wrong parity sign, with raw score approximately +0.0630449951. All token states were evaluated, so this observation is not merely a reduced scalar test.

For the needle profile—label +1 only at k and −1 at every other count—the full float32 score is approximately −0.0636731833 at n=8192,k=4096, and −0.6000000834 at n=16384,k=8192. Float64 gives about +0.5731414141 in both cases.

### Why the first parity case fails

The recorded first-layer mean is exactly 8191/16384. The actual projected query rounds to `(16384, −2)`. At position j=4097, the true square is 16,785,409, but float32 stores 16,785,408. The target j=4096 and this adjacent index then both acquire formed logit 33,554,432. Their opposite parity labels receive equal maximum attention weight, with the smaller surrounding terms making the final sign wrong.

The separate rational reconstruction reproduces all 8,193 formed top logits, including these values. It covers the parameter/position storage, query projection from the recorded mean and top dot-product arithmetic. It does **not** independently reconstruct the BLAS reduction that produced the first-layer mean or certify the complete exponential/readout kernel.

### Centering helps this case, but is not a complete repair

A separate control completes the square before forming large terms, using the matrix-computed query rather than the true count. It restores the parity sign in the case above. This changes the arithmetic program and reads the linear position coordinate instead of using the already rounded positional square; ordinary max-subtracted softmax alone cannot restore distinctions already lost in the logits.

There is a second error source. With n=8192, k=8191 and 128-query blocks, the stored mean represents an effective count about **0.4998169 too large**. The projected center rounds to8191.5, and the centered control still gives the needle profile the wrong sign. With 127-query blocks, the count error changes to about −0.0002441 and that centered control succeeds. The original uncentered matrix program still fails. Thus reduction order and first-layer accumulation must be included in an implementation error budget; fixing only the second layer is insufficient.

## What this means for the research claim

The exact-real width/margin refinement remains intact. The new experiment adds an actual execution mapping, strong finite small-case agreement, full-network long-case failures and a specific arithmetic explanation. It does not establish trained reasoning, out-of-length generalization or historical novelty.

The model stores the complete n+1-bit symmetric target profile in its positional embeddings. No experiment learns that table. The 112 dense attention projection slots (eight nonzero at λ=2), seven-dimensional token states and n+1 target labels are distinct resource measures. Materializing all token states costs O(n) storage at fixed width; dense attention still evaluates O(n²) interactions per layer. The specialized final-query dependency pruning costs O(n) for this specific construction. Neither is an equal-compute comparison to a learned transformer.

The decisive next mathematical target is an implementation theorem that bounds the complete count, position/logit and readout errors against the real margin with an explicit precision budget. The observations suggest that squared positional storage and accumulated mean error must both appear in that bound. A lower bound for this particular evaluation is not automatically a lower bound for every finite-precision attention architecture.

## Files and reproduction

- `matrix_lookup.py`: actual matrices, full all-token and explicitly pruned execution, exhaustive small suite and selected length sweep.
- `run1/matrix_results.json`: complete primary output; its implementation hash identifies the executed code.
- `confirm_mechanism.py`: focused full parity/block-order tests and exact rational top-arithmetic reconstruction.
- `run1/mechanism_confirmation.json`: complete focused output and source/implementation hashes.
- `plot_matrix_boundary.py`, `figure_data.json`, `matrix_precision_boundary.png/.svg`: plot derived only from recorded full-forward results.

The two execution scripts preserve their review-workspace source paths as provenance. The implementation's required construction-source file is the public `ConstantWidthLookup.lean` listed above; the focused script additionally hashes the recovered original Model.lean. A subsequent integration should bind those paths to the existing checkout and preserve the executed code's hash or record any path-only adaptation explicitly. No existing release file was changed.
