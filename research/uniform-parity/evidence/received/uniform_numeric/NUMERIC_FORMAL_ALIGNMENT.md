# Numerical and formal-source alignment audit

12 December 2026. **The inspected source definitions match the executed numerical construction.** This is an independent mapping and receipt audit, not a Lean compilation result or a proof of floating-point correctness. No forward pass was rerun and no existing numerical source, result or manifest was changed.

## Exact construction mapping

| Item | Lean source | Executed Python | Finding |
| --- | --- | --- | --- |
| Residual and head spaces | `Fin 7`, `Fin 2` | Seven columns, two projected columns | Match. |
| Position indexing | `j : Fin (n+1)`; `r=j.val+1` | Array indices `j=0,…,n`; `r=1,…,n+1` | The query is index `n`; count `k` is retrieved at index `k`, hence `r=k+1`. |
| Coordinate order | `[b,q,r²,r³,parityLabel j,t,out]` | `[b,q,r²,r³,(-1)^r,t,out]` | Match: `parityLabel j` is +1 for odd `j`, −1 for even `j`, exactly `(-1)^(j+1)`. |
| Token embeddings | Input `b=bitR x,q=0`; query `b=q=1` | Same assignments in `embedded` | The query contributes one selected key and is the only nonzero bottom value. |
| Bottom head | `Q=(8r²,0)`, `K=(b,0)`, `V=(q,0)`; write coordinate 5 | Same coefficient assignments in `constant_heads` | All four bottom matrices match entry by entry. |
| Top head | `Q=(12q,−8t)`, `K=(r²,r³)`, `V=(ν,0)`; write coordinate 6 | Same assignments | All four top matrices match entry by entry. |
| Dot-product scaling | `Head.logit 1` | `beta=1` in full forward; implicit multiplication by 1 in pruned forward | No `sqrt(2)` normalization in either definition. |
| Execution order | `layers=[topLayer,bottomLayer]`; source `run` evaluates the tail first | Bottom layer, then top layer | Match; the list convention does not reverse execution accidentally. |
| Residual and readout | Add each head output to its input; `w=e₆`, `τ=0` | Residual addition and final dot product with `w[6]=1` | Positive score represents odd parity. Numerical success uses a strictly positive signed margin. |
| Masks | `Mask` requires the final query to see every position | Full mask or causal `j≤i`; final query is last | Both tested masks satisfy that condition. The formal source states a broader mask result; only these two masks were executed. |

The eight matrix literals were parsed from `UniformModel.lean` and compared directly with all eight arrays stored in the numerical receipt. They match. There are **112 dense projection slots and ten nonzero projection entries**; this count excludes token states, positional storage and the readout. Independent packing of those literal coefficients reproduces both recorded matrix-byte hashes:

- Float32: `5a9db5de4f72894da8a6e48459e4d7e7ed02fc6560e614e4a1a9fcb50efe0406`
- Float64: `a2d702a5af0e51be099606b6a1940c72a1ac19b17b262962bcd1d9c99705708e`

`constant_heads(dtype)` has no length argument. The Lean `bottomHead` and `topHead` definitions likewise have no length parameter; `witness_layers_uniform` states literal equality of the layer lists. The positional function, bit-token functions, query-token vector and readout are also defined independently of length. Restricting positions to `Fin (n+1)` changes sequence length, not the formula. This source property supports uniformity beyond the finite hash checks, but its theorem declaration is not reported as compiled by this audit.

## Scalar and boundary cases

The bottom query value in both sources is

\[
t=\frac{1}{k+1+(n-k)\exp[-8(n+1)^2]}.
\]

`uniformLogit` then gives `12r²−8tr³`, and `uniformScalarScore` is the softmax-weighted sum of the same alternating labels. The candidate's displayed Gaussian gap and margin are exact-real statements. The Python `reciprocal_reference` evaluates the same reciprocal expression in float64; it is a numerical diagnostic, not a real-arithmetic certificate.

The separate `ideal_cubic_reference` uses **ideal** `t=1/(k+1)`. Its centered polynomial `−12d²−8d³/(k+1)` matches the ideal logit difference, with `d=r−(k+1)`. It omits the small positive zero-key contamination in the actual reciprocal whenever `k<n`. Receipt errors against this ideal reference must not be relabeled as errors against the exact formal scalar score.

For **n=0**, there is one query position with `r=1`, label −1, bottom value `t=1`, top logit 4, attention weight 1 and score −1. This matches the empty input's even parity. The receipts contain all four dtype/mask versions, each with signed margin exactly 1.

## Execution scope and arithmetic boundary

The full evaluator computes Q/K/V projections for all positions, all masked attention rows, output projections and residuals in both layers. Row blocks of 128 bound memory without discarding token outputs. The pruned evaluator computes only final-query dependencies. This pruning is valid for the exact-real query function because bottom attention changes only `t`, while top keys and values ignore `t` at every position; only the query's `t` is needed. Its finite-precision reduction path is not claimed bitwise identical to every full execution.

There are intentional numerical semantics that the real-valued Lean definitions do not certify: integer positional powers followed by one dtype conversion; maximum-subtracted softmax; NumPy/BLAS dot products and reduction order; underflow and rounding. Python also bounds `n<2²⁰` to protect its int64 positional-power implementation. That implementation bound is not a hypothesis of the mathematical family. Lean's scalar centering identity justifies softmax shifts over the reals; it does not certify the IEEE computation or repair rounded polynomial keys.

## Receipt counts and reported observations

Counts and displayed summary values were independently recalculated from `run1/uniform_matrix_results.json`, without executing the model:

| Observation | Recounted result |
| --- | --- |
| Exhaustive small inputs | 44 grouped rows; `4·Σ(n=0…10) 2ⁿ = 8,188` full all-token passes; zero failures. |
| Small minimum signed margin | `0.9993290748196725`. |
| Selected larger grid | Five lengths × seven counts × three arrangement labels × two dtypes = **210** pruned conditions. |
| Float64 selected conditions | **105**, all correct. |
| Float32 selected failures | Three labeled records, all the **same all-ones input**, `n=k=4096`; no claim of three distinct failing inputs. |
| Large full confirmations | **8**: two input cases × two masks × two dtypes. Total full all-token passes across small and confirmation stages: **8,196**. |
| Fixed matrices | Every stored row hash agrees with the corresponding dtype's independently reconstructed matrix hash. |
| Recorded runtime | `2.572` seconds; an observation from this run, not an architecture benchmark. |

For the decisive full execution, `n=k=4096`, float32 score is `+0.9993293285369873` (wrong), and float64 score is `−0.9999876876326789` (correct). Both full and causal masks record those same values. Float32 selects index 4095 instead of 4096; target weight is `0.00033535013790242374`. Its recorded reciprocal implies count `4095.999999940381`. The trace therefore supports the reported polynomial-logit numerical failure while leaving the exact-real candidate intact. This audit adds no global failure threshold, arbitrary-length float64 guarantee or independent IEEE certificate.

## Remaining gaps and appropriate claim

1. **Formal build status is separate.** The inspected files contain candidate theorem proofs, but this audit does not execute Lean, check their axioms or verify the eventual build's import resolution. The final formal receipt must identify these files and the exact `HeadDepth.Model`/`GaussianMargin` dependencies it actually compiled. Any later source change requires checking whether this mapping still applies.
2. **No verified compiler or rounding theorem connects Lean reals to NumPy.** Source agreement, recorded full execution and an observed float32 failure are the evidence supplied here.
3. **The positional rule explicitly encodes parity and has unbounded quadratic/cubic magnitudes.** Fixed matrices do not imply bounded precision, bounded positional storage, a task-independent embedding or a learned solution. The generic label-table scalar lemma does not turn this parity-only experiment into an arbitrary-target experiment.

Supported wording: **“The hash-bound implementation instantiates the same fixed two-layer matrix family described by the inspected formal sources. Exhaustive small parity tests pass; a confirmed float32 failure at length 4,096 identifies a practical precision limitation.”** Training success, learned length generalization, historical novelty and practical superiority remain unsupported by these experiments.

## Inspected source and receipt identities

Paths below are relative to `research_next/`. The model/scalar definitions were re-inspected after final proof-tactic edits, and all eight final matrix literals were checked again against the original numerical receipt. This audit is bound to the final source hashes below; separate Lean build receipts establish their formal-check status. The original numerical receipts retain the candidate wording from the time those experiments were executed.

| File | SHA-256 |
| --- | --- |
| `uniform_formal/UniformModel.lean` | `a1bb487bd7f280b53eca7c20d23da95ca38acf2636c7256397f7f471b1e8bab3` |
| `uniform_formal/UniformScalar.lean` | `a865b353bc38846fc402a556d22ed07fd635f2253a3c676c6a3f1b94f29cc02e` |
| `source_recovery/head_depth/HeadDepth/Model.lean` | `ddb5f1b285ae080da36d05cdedd662d70f91be9ea74d453d317230c9cd98b3f0` |
| `uniform_numeric/uniform_matrix.py` | `9c1f63194f82cad4db54f557cf8e2b044d4d96adf585a01f794a47011b741fff` |
| `matrix/matrix_lookup.py` | `7159f652b85986a543f93d7e0d1d3c341b9f783a76a945d3b6c36b8a883caf0a` |
| `uniform_numeric/run1/uniform_matrix_results.json` | `64c47ff93beb917aee0c1083eb46f108c5483e46584540d5d7c7ac66fb2d19f9` |

The original numerical manifest remains unchanged; this later audit is an additional artifact.
