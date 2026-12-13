# Independent check: a uniform attention-only parity construction

Status: algebra and architecture independently checked on 12 December 2026. The scalar gap and signed margin were subsequently verified in Lean 4.31 with warnings treated as errors; see `../uniform_formal/SCALAR_VERIFICATION.md` and the retained compiler receipt. The actual matrix bridge has also now passed a separate strict Lean check. This note is not a numerical execution receipt or novelty determination. The candidate was proposed by the coordinating agent during this review.

## Verdict

I found no algebraic or architecture counterexample. The candidate uses one fixed collection of matrices for all input lengths, two layers, one head per layer, seven residual coordinates, and head dimension two. It computes odd-positive parity with a constant exact-real output margin. The positional encoding is explicit and length independent, but has unbounded polynomial magnitude and includes parity of the position. Those conditions are substantive parts of the result.

This repairs the particular length-uniformity gap in the current RC4 construction. It does not establish a new historical result until the nearby literature has been checked, and does not establish fixed-precision correctness at unbounded lengths.

## Full specification

There are n bit tokens followed by one query token, N = n + 1 tokens in total. Positions j run from 0 to n; write r = j + 1. The residual coordinates are

`[b, q, r², r³, ν, t, out]`.

The fixed positional map is

`PE(j) = [0, 0, (j+1)², (j+1)³, (−1)^(j+1), 0, 0]`.

A bit x has token embedding `[x,0,0,0,0,0,0]`. The query has token embedding `[1,1,0,0,0,0,0]`. Thus the query is a distinguished extra positive bit. The PE formula does not depend on n, the input bit string, or a supplied table of target answers.

Take softmax inverse temperature β = 1. For any other fixed nonzero β, divide each stated query map by β. All of the resulting matrices remain fixed across lengths.

Layer 1 has Q(h) = (8r²,0), K(h) = (b,0), and V(h) = (q,0). Its output map writes the first value coordinate only into t. Layer 2 has Q(h) = (12q,−8t), K(h) = (r²,r³), and V(h) = (ν,0). Its output map writes the first value coordinate only into out. Both layers have residual connections. The final linear readout is the out coordinate at the query token, thresholded at zero.

The final query must see all N positions, including itself, in both layers. Either full attention or the usual causal mask satisfies this at the final position. Behavior at other queries does not enter the proof: layer 1 changes only t, while layer 2 keys and values read only unchanged positional coordinates.

## Proof

Let k be the number of positive input bits and a = k + 1. There are a positions with b = 1, including the query. At the final query the first-layer logit is 8N² for these positions and zero for the other n − k positions. Only the query has a nonzero first-layer value. Consequently its t coordinate is exactly

\[
t=\frac{1}{a+c},\qquad c=(n-k)e^{-8N^2}.
\]

The final second-layer score at position r is

\[
s_t(r)=12r^2-8tr^3.
\]

At the ideal value t₀ = 1/a, write r = a + d. Direct expansion gives

\[
s_{t_0}(a+d)-s_{t_0}(a)
=-12d^2-\frac{8d^3}{a}.
\]

All available positions satisfy d ≥ 1 − a. Hence 12 + 8d/a ≥ 4 + 8/a > 4, so every ideal target-relative gap is at most −4d².

The first-layer error is one sided:

\[
0\leq\epsilon=t_0-t=\frac{c}{a(a+c)}
\leq \frac{n e^{-8N^2}}{a^2}.
\]

Its contribution to any target-relative score gap is 8ε(r³ − a³), which is bounded above by 8nN³e^(−8N²). A simple bound suffices uniformly over all lengths:

\[
8nN^3e^{-8N^2}\leq8N^4e^{-8N^2}<\tfrac14,
\]

because e^x > x²/2 for x = 8N². For any non-target position, |d| ≥ 1, so

\[
s_t(a+d)-s_t(a)
<-4d^2+\tfrac14\leq-\tfrac{15}{4}d^2.
\]

Let T be the total unnormalized mass relative to the target position. Extending the finite set of available offsets to every nonzero integer gives

\[
T\leq2\sum_{m=1}^{\infty}e^{-15m^2/4}
\leq\frac{2}{e^{15/4}-1}<\frac19.
\]

For the last inequality it is enough to use the cubic exponential lower bound: 1 + 15/4 + (15/4)²/2 + (15/4)³/6 > 19. The target value is ν_a = (−1)^a = (−1)^(k+1), which is +1 exactly for odd k. All other values have absolute value one. Therefore, for the final readout y,

\[
(-1)^{k+1}y\geq\frac{1-T}{1+T}>\frac45>\frac12.
\]

The empty-input case n = 0 consists only of the query. It has output −1, as required for even parity. It can also be handled separately to simplify a formal proof.

## What the theorem would and would not say

- **Uniformity is real:** the token maps, both layers, readout, and positional formula are all independent of n. Appending a query token at position n is ordinary input formation, not a length-dependent parameter choice.
- **The PE contains task structure:** `(−1)^(j+1)` is parity of a position. It is a single fixed closed-form feature, not an arbitrary n+1-bit target table and not the parity of the input. The claim should nevertheless say that the model has this feature. “No answer table” does not justify saying “no task-specific positional information.”
- **Resources are unbounded in magnitude:** the largest positional coordinate grows as N³. The first head also uses large logits. Fixed dimension and fixed matrices do not imply bounded norms or constant bit complexity.
- **Exact reals remain a premise:** the proof does not certify float32, float64, or a fixed-precision machine for all lengths. The cubic score and target-relative cancellation deserve direct implementation tests. Standard max-subtracted softmax prevents exponential overflow but cannot recover differences already lost when logits were formed.
- **No learning claim follows:** the construction supplies its matrices analytically. It says what this architecture can represent, not whether ordinary optimization discovers it.
- **No universal LLM limitation follows:** this is a theorem about a precisely specified attention-only family, not about practical language models with feed-forward blocks, normalization, tools, or repeated generation.

## Novelty and significance gate

The nearest reported comparison is Xie et al., *Expressivity Gains and Frozen-KV Bottlenecks in Looped Transformers*, arXiv:2612.12433v1 (8 December 2026), especially Appendices E.4 and E.5. The coordinating novelty review reports uniform parity with an MLP in E.4, and a length-dependent attention-only count/lookup construction with a final ReLU readout in E.5. The exact new statement must be checked against those proofs, not just their abstracts. Removing a small helper nonlinearity can be a useful refinement without constituting a major advance.

Primary URL: https://arxiv.org/html/2612.12433v1

The decisive contribution would be a clear, previously unavailable sharp resource statement under these exact conditions, with a fully explicit construction and execution evidence. Merely renaming the reciprocal-count/position-lookup technique would not establish that case.

## Minimal next checks

1. Execute the literal fixed matrix program, with both masks, on every input up to a small exhaustive length and on all count classes at longer lengths. Confirm that all tested lengths use byte-identical matrices and one PE formula.
2. Check float32 and float64 separately against an arbitrary-precision reference. Report the first failure, output margin, and the two largest formed logits. Do not change kernels silently when a dtype fails.
3. The scalar algebra, margin and separate matrix-to-scalar bridge have now been formalized and strictly checked, attaching the theorem to the actual model. No numerical test substitutes for that all-length proof.
4. Complete a theorem-to-theorem comparison with the closest parity results before adding “new,” “first,” or a broad significance claim.
