# The exact capability boundary and the credited lower bound

Mapped directly to the recovered source on 12 December 2026. The original modules have now been freshly compiled, and the new scalar proof and actual matrix bridge have passed strict Lean checks with only the standard foundational axioms. This note identifies the exact statements and their elementary consequences.

## The useful conclusion

In the specified additive-embedding, exact-real softmax, residual attention-only model with a linear readout at a final query token, **a fixed finite number H of heads in one layer cannot represent parity at every length: it already fails when n > H.** The new upper bound supplies one fixed pair of single-head layers, one fixed seven-dimensional representation and one fixed length-independent positional formula that work at every length. The signed margin greater than one half is now verified for the actual matrix model through `UniformAttention.MatrixModel.witness_margin` and `witness_represents`.

The established lower bound permits arbitrary finite residual and head dimensions, arbitrary input-independent additive positional embeddings, and parameters chosen separately for each length. It therefore also excludes the more restricted fixed-matrix one-layer family. This comparison does not weaken the one-layer baseline by withholding the new positional features.

The genuinely additional quantifier in the new construction is a single choice of parameters for every n. The old per-length theorem already supplied two layers with one head each; it did not by itself supply a uniform parameter choice.

## Exact declaration map

All names below are in namespace `HeadDepth`.

| File | Declaration | Exact role |
|---|---|---|
| `Model.lean` | `ScoreRealizable` | Quantifies over arbitrary finite residual/head types and a model with the given head profile. |
| `Model.lean` | `Realizable` | Requires the Boolean function to agree with the strict positive sign of a realizable score on every Boolean input. |
| `Model.lean` | `headPerLayer` | The infimum of H for a profile `List.replicate L H`, valued in extended naturals. |
| `Model.lean` | `headPerLayer_le` | A realization with H heads in each layer gives `headPerLayer β M L f ≤ H`. |
| `ThresholdDegree.lean` | `degSign_le_headPerLayer_one` | For every real β, mask M, and Boolean f, `degSign f ≤ headPerLayer β M 1 f`. No nonzero-β hypothesis is required for this lower bound. |
| `DepthAxis.lean` | `parityProfile`, `parity` | Parity is the Boolean test that Hamming weight modulo two equals one. |
| `DepthAxis.lean` | `changes_parity` | `changes n parityProfile = n`. |
| `DepthAxis.lean` | `degSign_parity` | `degSign (parity n) = n`. |
| `Symmetric.lean` | `headPerLayer_one_symm` | At β ≠ 0, the one-layer head minimum equals threshold degree and the number of adjacent Hamming-weight-label changes. |
| `DepthAxis.lean` | `headPerLayer_parity` | At β ≠ 0: depth 1 has minimum n; depth at least 2 has minimum `min(n,1)`. Depth zero is handled separately. |
| `DepthAxis.lean` | `headPerLayer_two_lt_one_parity` | For β ≠ 0 and n ≥ 2, the two-layer per-layer head minimum is strictly smaller than the one-layer minimum. |

The exact general parity theorem is:

```lean
theorem headPerLayer_parity {β : ℝ} (hβ : β ≠ 0)
    (M : Mask n) (L : ℕ) :
    headPerLayer β M L (parity n) =
      if L = 0 then (if n = 0 then 0 else ⊤)
      else if L = 1 then (n : ℕ∞)
      else min (n : ℕ∞) 1
```

## Lower-bound consequences, with quantifiers

For any n, H, β and `M : Mask n`, the combination of `degSign_parity`, `degSign_le_headPerLayer_one`, and `headPerLayer_le` gives

\[
\mathrm{Realizable}(n,\beta,M,[H],\mathrm{parity}_n)
\;\Longrightarrow\; n\leq H.
\]

Thus a one-head, one-layer model fails on parity when n ≥ 2. More generally, for every fixed finite H and every family of permitted masks, taking n = H + 1 rules out a one-layer H-head realization. This remains true even if the one-layer model may change all its weights, width and PE as n changes. It is therefore stronger than merely saying a particular trained fixed network fails at some unseen length.

At β ≠ 0 the exact minimum is n, so the lower bound is tight in the one-layer class. The new construction uses β = 1, which gives a direct matched comparison. There is no need to invoke the exceptional β = 0 collapse in the main statement.

These are immediate mathematical consequences of named declarations, not additional newly claimed lower-bound discoveries. No extra formal module is necessary to understand the implication. The original imports and new matrix bridge have passed their separate checks; no additional combined corollary module was produced for this memo.

## How the new upper bound matches

The candidate matrix module uses `decide (Odd (weight x))`; the existing parity definition uses `decide (weight x % 2 = 1)`. They are the same Boolean function by `Nat.odd_iff`. This identification should be explicit in any combined formal corollary.

The model conditions shared by both sides are: n Boolean input tokens plus an input-independent final query token; additive token and positional embeddings; real softmax attention and residual addition; no MLP or normalization; and a linear threshold readout at the query. Every `Mask n` requires the final query to see all positions, including itself. The new matrix proof establishes that behavior at other masked positions does not affect its score.

The new upper bound fixes two layers, one head per layer, residual dimension seven and head dimension two. The positional map contains r², r³ and the alternating feature (−1)^r. It is independent of n but unbounded in magnitude. Total input storage still grows with n, and native floating-point precision is a separate implementation resource. No bounded-total-memory or constant-time result is implied.

## Attribution and significance

Credit the one-layer threshold-degree lower bound and exact parity head requirement to **Viswanathan, Dimitrov, Rocca and Sirikonda, “Formally Verified Autoresearch for Analyzing the Expressivity of Multi-Head Attention” (2026), Theorem 2, Theorem 5 and Corollary 2**, in the additive-positional-embedding model. The recovered Lean files expressly identify the one-layer development as an independent formal reconstruction of that work. Their paper also acknowledges concurrent head-complexity results and the classical threshold-degree foundation.

Primary source: https://arxiv.org/html/2610.25341v1

Together, the credited lower bound and new construction establish a precise representability boundary for this model: depth two suffices with a single length-uniform finite set of matrices where depth one with any fixed finite head budget fails. It would not establish that practical LLMs cannot reason, that parity is new to transformers, that the construction can be learned, or that an arbitrary-precision proof holds on an unbounded fixed-precision machine. Historical novelty of the exact uniform upper bound still requires comparison with the nearest constructions.
