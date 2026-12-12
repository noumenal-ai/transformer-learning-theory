# Contribution and demonstration draft

Prepared for review, 12 December 2026. Not published or audience-tested.

## Proposed scientific contribution paragraph

We give an explicit, length-uniform construction for parity in an attention-only transformer: the same two layers, with one head per layer, seven residual coordinates and two head coordinates, work at every input length. The construction uses fixed token embeddings, fixed matrices, a linear readout, and one fixed positional formula containing quadratic/cubic coordinates and an alternating sign. It contains no feed-forward network or layer normalization. A first attention head encodes a reciprocal count; a second uses that reciprocal directly for cubic positional addressing. We prove that the resulting exact-real signed output margin is greater than one half for every bit sequence, and connect the scalar proof to literal matrices in Lean 4.31. The positional features and their growing magnitudes are explicit resources. Numerical execution verifies exhaustive small cases and supplies a full-network float32 counterexample at length 4,096, while float64 succeeds on the tested cases. These results concern representability and the execution of constructed weights; they do not establish trainability or a finite-precision guarantee for arbitrary lengths.

## Attribution sentence to follow the paragraph

The exact one-layer head requirement is credited prior work. Our proposed contribution concerns the simultaneous fixed-parameter, fixed-positional-rule, no-MLP, linear-readout and constant-margin upper bound, together with its formal and numerical evidence. The closest-source comparison is supplied separately; no historical-priority claim is made.

## Proposed demonstration title

**A tiny attention network, an all-length proof, and a floating-point failure.**

This title describes the evidence without assigning it a historical rank. The running subtitle should name the model: “Two layers · one head each · constructed weights · stated positional features.”

## A 55–65 second first cut

| Time | Visual | Spoken explanation |
| --- | --- | --- |
| 0–8 s | A small bit sequence; number of ones shown; two attention blocks | “Can the same tiny attention network tell whether the number of ones is odd, however long the sequence gets?” |
| 8–20 s | Length changes; the same matrix values remain on screen | “For this precisely defined model, yes. We constructed two layers with one head each. The weights stay fixed. Positions include explicit polynomial and alternating features.” |
| 20–31 s | Lean result beside the signed-margin statement | “The proof covers every input length in exact arithmetic, with a margin greater than one half. The checked code includes the actual attention matrices.” |
| 31–44 s | All-ones input, n=4096; recorded float64 and float32 scores; maximum moving one address | “Now execute those matrices with ordinary floating-point arithmetic. In this measured case, 64-bit arithmetic gives the right answer. The direct 32-bit program selects the neighboring position and gets parity wrong.” |
| 44–56 s | Position magnitudes and formed logits; target highlighted | “A proof of capacity still has assumptions. Here, growing positional values consume numerical precision. We expose that cost alongside the theorem.” |
| 56–65 s | Links to theorem, code, complete input/trace and prior comparison | “You can inspect the construction, reproduce the example and check exactly what the result does—and does not—establish.” |

Use the new construction's recorded outputs: float64 approximately −0.999988, float32 approximately +0.999329 for n=k=4096. The correct label is even/false, so a negative raw score is correct. The plotted precision figure included elsewhere uses the **earlier RC4 construction at n=8192**; do not mix that figure with the new construction's n=4096 narration. A new visual for the latter must use its own saved trace.

The float32 example is a selected counterexample in the recorded NumPy/BLAS implementation, not a population accuracy estimate, first-failing-length theorem or limitation of every float32 transformer. Display the implementation and selected-case label on the numerical panel.

## First message test

Ask a small relevant audience to answer three questions after the demonstration: what was proved, what failed in the computer execution, and which assumption explains the difference? A successful first cut should make those answers clear without the viewer needing to read a paper. Record confusing phrases and what viewers choose to share. This checks communication; it does not establish scientific novelty or predict mass reach.

The contribution paragraph and demonstration are the two reviewable decisions. Neither needs another release freeze before being assessed.
