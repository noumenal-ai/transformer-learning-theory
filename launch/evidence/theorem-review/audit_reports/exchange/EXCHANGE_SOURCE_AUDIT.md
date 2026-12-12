# Recovered exchange theorem: source audit and mixed specialization

12 December 2026. Source revision: `noumenal-ai/design-lab@54ab74cfc5c3b905f36efe60740b3f5531fe7d42`.

## Assessment

The recovered source contains a coherent proof program for finite commutative pooled inference, including an exact chain-capacity theorem and an explicit abstract quantized-linear-attention recurrence. It substantially closes the earlier source-correspondence gap. I found no logical flaw in the inspected proof chain.

The manuscript's interpretation still needs two precise restrictions. First, the sharp mixed formula compares **different update algebras**. It does not follow from asking a joint question of unchanged independently pooled coordinates. Second, the attention result assumes associative and commutative stored arithmetic and exact correctness on every finite history. It is not a blanket theorem for IEEE floating-point accumulation or an arbitrary deployed transformer.

The mixed expression was not located as an original standalone declaration. `MixedExchange.lean` supplies an explicit, transparent specialization of the recovered theorems. It adds no replacement definition or assumption to the original libraries. It is a source-mapping corollary, not a new novelty claim.

## The actual inference object

In `NeuralArtifacts/Inference.lean`, observations have fixed meanings `g : P → R` in a meet-semilattice with top. `Inference.eval g s` is their finite meet, with the empty history evaluating to top. `Inference.Generated g` says every state in R is reachable by some finite history.

`Inference.Eqv rho r s` means that r and s give the same readout after **every possible further meet**. `Inference.State rho` is the resulting quotient. It can distinguish states that have the same answer now but differ under a future continuation. Conversely, it can identify different raw survivor sets if no future continuation makes their outputs differ.

The height bound applies to this observational quotient. If the readout is injective, the full underlying state survives, as handled explicitly by `QLA.exchange_height_of_injective`. When interpreting the theorem as candidate-set elimination, either retain an injective candidate-set readout or state that the changes are changes in the observable inference quotient.

The quotient is not an unproved minimality assumption. `Pooling.interpretationHom` constructs its semantics from a reaching history. `Inference.same_machine_state_eqv` proves that choosing a different history cannot change the future-observable meaning. `Pooling.interpretation_surjective` uses the generated-task premise. The implementation can therefore contain redundant history states; the proof does not assume its physical memory is already a minimal semilattice.

## Exact algebraic result

`NeuralArtifacts/FiniteMonoid.lean` supplies the main algebra:

- `exists_positive_idempotent_power`: a finite monoid element has a positive idempotent power.
- `ToMeet.map_positive_power`: a multiplication-to-meet map has the same image on all positive powers.
- `ToMeet.onIdempotents_surjective`: a surjective map to a meet-semilattice remains surjective after restricting to idempotents.
- `exposeIdempotents`: idempotents of a reachable submonoid embed into the product of coordinate idempotents.
- `exchange_height`, line 228: the target height minus one is at most the sum of coordinate idempotent heights minus one.

`Pooling.independent_height` transfers this result to a correct pooled machine. Its hypotheses are finite commutative channels, a finite generated meet task, fixed embedding/readout, and correctness for every finite history. The conclusion is a necessary capacity bound; no optimizer or training distribution occurs in the statement.

These finite-algebra ingredients are familiar mathematical structures. The historical originality of the assembled characterization and its framing still requires literature comparison; axiom auditing does not establish novelty.

## Independent and coupled interfaces

### Independent channels

`CutExchange.Feasible`, line 173, existentially chooses a finite commutative monoid for each channel, an observation embedding, and a decoder. Each channel cardinality must be within its supplied budget. The decoder must recover the `(n+1)`-state chain meet on every history.

`CutExchange.feasible_iff`, line 182, proves exactly

\[
\mathrm{Feasible}(n,\mathrm{budget})\iff n\le\sum_j(\mathrm{budget}_j-1),
\]

for positive budgets. The constructive direction allocates the n adjacent chain cuts across channel slots, stores a cut rank in each channel, and decodes the resulting injective code. The result is sharp because it includes both necessity and construction.

### Coupled coordinates

`CoupledWidth.Feasible`, line 38, existentially chooses **one arbitrary commutative monoid operation on the complete carrier** `Fin W → Fin b`. Its operation need not act coordinatewise. `CoupledWidth.feasible_iff`, line 76, proves

\[
\mathrm{Feasible}(n,b,W)\iff n+1\le b^W.
\]

The proof transports a chain's meet operation onto the entire coordinate box through an equivalence of finite carriers. Unused codes are placed below the reachable chain so that the reachable top remains the actual monoid identity. This is an algebra construction; it does not construct an attention query, constrained score function, learned projection, or efficient instruction sequence implementing that operation.

The source header explicitly says that the independent and coupled interfaces differ in their operation. The manuscript's “read together as one question” wording leaves out the mathematical change responsible for the larger bound.

### The difference is not universal across inference tasks

`GeneralWidth.boolean_independent_exact` and `GeneralWidth.boolean_coupled_exact` prove that an arbitrary survivor set of k independently eliminated candidates needs at least k binary coordinates in **both** interfaces. The exponential width separation is exhibited by the ordered chain task. It is not a theorem that arbitrary candidate-set retrieval becomes exponentially smaller when coordinates are coupled.

Both the W-coordinate independent box and the W-coordinate coupled box have b^W raw codes. What differs is the longest inference chain supported by the allowed operation, not the raw bit count. A greater maximal number of strict refinements is not itself faster search or a larger information payload.

## The mixed formula, now made explicit

The new `Noumenal.MixedExchange.Budget` is indexed by `Option (Fin (W-k))`:

- `none`: one channel with budget b^k;
- `some j`: one of W-k channels, each with budget b.

`Feasible n b W k` additionally requires k≤W and then uses the original `CutExchange.Feasible` unchanged. The exact new statement is

\[
\mathrm{Feasible}(n,b,W,k)\iff
k\le W\ \land\ n\le (b^k-1)+(W-k)(b-1),\qquad b\ge1.
\]

The proof is the original heterogeneous-budget iff followed by evaluation of an Option-indexed sum. It therefore inherits the original universal history condition and existential finite-commutative-channel interface. The “coupled block” is a single channel that may use any permitted algebra on up to b^k codes. This file does not silently identify it with k coordinates retaining their old coordinatewise operations.

Additional declarations give attainment on the chain history, the general observational-height upper bound for these budgets, and the strict-semantic-descent bound. The all-independent and all-coupled endpoint formulas follow as k=0 and k=W.

This is an explicit specialization of existing recovered work. It should be labeled as such in the research ledger, with source credit retained. A separate literal implementation or resource bound for the within-block operation would be needed before treating it as a construction in ordinary attention.

## What QLA actually formalizes

`ExchangeWitness.Arithmetic.lean:30` defines raw stored addition and zero. `Arith.Lawful`, line 41, requires associativity, commutativity, and a zero identity. A lawful arithmetic supplies the finite coordinate monoid used by the bound.

`ExchangeWitness.LinearAttention.lean:48` defines `QLA` with:

- item-local `key : P → F → K`;
- item-local `value : P → V → U`;
- arbitrary per-coordinate `prod : K → U → A c`;
- arbitrary fixed `readout` of the whole accumulated state.

`step` adds the token's write to each coordinate; `state` is a left fold of those updates. `state_eq_aggregate`, line 123, proves that lawful arithmetic makes the recurrence equal to the coordinatewise commutative aggregate. This is a real architectural bridge for the stated recurrence, rather than merely assuming pooling at the endpoint.

`QLA.exchange_height`, line 162, then bounds the height of `Inference.State rho`. Its premises include `Arith.Lawful` for every coordinate, finite F and V, finite stored formats, finite R, generated g, and `L.Correct g rho`. `Correct`, line 146, quantifies over all finite histories.

### Exact capacity and what its construction permits

`ExchangeWitness.ChainFeasible` in `Capacity.lean`, line 44, quantifies over arbitrary feature and value index types, key/value types, and QLA instances with exactly d stored coordinates. `chainFeasible_iff`, line 207, proves

\[
\mathrm{ChainFeasible}(ar,d,n)\iff n\le d\bigl(h(E(ar))-1\bigr).
\]

The converse uses `QLA.ofWrites`, line 135: a constant Unit value, an arbitrary key-feature code carrying the desired coordinate write, and a product that simply returns that key value. The decoder is the previously constructed decoder of an injective code. This proves existence inside the abstract QLA class. It does not additionally prove realizability by conventional learned real matrices, a fixed feature map, a fixed-size MLP, or ordinary multiplication followed by a specified quantizer. Those restrictions are not fields of QLA. The theorem also places no computation-cost or learning guarantee on the fixed item encoder or decoder; it characterizes the intervening finite pooled memory interface.

`QLA.descents_le`, line 219, counts strict changes of the semantic quotient along a history. `search_depth_exact`, line 231, adds a chain history attaining the bound. It is not an upper bound on total time, all queries, or the number of redundant steps. A policy can repeat an uninformative observation indefinitely without making another strict descent.

### Softmax constructor

`QLA.softmax`, line 215 of `LinearAttention.lean`, instantiates the write shape with `exp(score p)`, value coordinates plus a constant-one normalizer coordinate, and arbitrary per-coordinate quantization. Its readout remains a supplied function. The two accompanying lemmas identify the written numerator and normalizer contributions.

This factory does not itself supply a theorem equating a deployed floating-point softmax kernel with the resulting pooled state, or an all-history correctness theorem for an arbitrary task. Real addition is associative but has an infinite carrier. IEEE addition has a finite carrier but is not generally associative. The exchange theorem needs both finiteness and the stated lawful operation; neither follows merely from the word “quantized.”

## Arithmetic examples are properly scoped in source

The recovered modules include exact distinctions that should be retained in the prose:

- `maxPool_chainFeasible_iff`: all format values are idempotent, giving d(card A−1) chain capacity.
- `saturating_chainFeasible_iff_of_pos`: a one-sided nonnegative saturating coordinate contributes one chain boundary, independently of its positive ceiling.
- `wrap_computable_iff`: under all-history correctness, a generated meet task computed by finite wraparound accumulation has constant readout.
- `clamp_lawful_iff`: a signed clamp is lawful exactly for a one-sided window.
- `clampWitness_not_pooled`: the two-sided clamp has an actual three-token order-sensitive counterexample.
- `saturating_volume_exact`: at most 2^d **observable inference states** under the retrieval contract, not at most 2^d physically stored counter values.

The earlier bounded-history counterexample remains consistent with these theorems: its decoder fails after the permitted length-two horizon, so it does not satisfy `Correct`.

## Audited entry points and completed checks

`AuditExchange.lean` passed with Lean 4.31.0 and warnings treated as errors. It prints complete signatures and transitive axiom dependencies for these eleven original core declarations:

1. `NeuralArtifacts.FiniteMonoid.exchange_height`
2. `NeuralArtifacts.Pooling.independent_height`
3. `NeuralArtifacts.CutExchange.feasible_iff`
4. `NeuralArtifacts.CoupledWidth.feasible_iff`
5. `ExchangeWitness.QLA.state_eq_aggregate`
6. `ExchangeWitness.QLA.exchange_height`
7. `ExchangeWitness.chainFeasible_iff`
8. `ExchangeWitness.QLA.descents_le`
9. `ExchangeWitness.search_depth_exact`
10. `NeuralArtifacts.GeneralWidth.boolean_independent_exact`
11. `NeuralArtifacts.GeneralWidth.boolean_coupled_exact`

The same check covers the original arithmetic examples `saturating_volume_exact`, `clamp_lawful_iff`, `maxPool_capacity_optimal`, and `wrap_computable_iff`. All fifteen reports contain only standard foundational axioms. `QLA.state_eq_aggregate` reports only `Quot.sound`; the remaining fourteen report `propext`, `Classical.choice`, and `Quot.sound`. With universe printing enabled, the log spells the latter two with `.{u}` annotations; the receipt retains those raw names and also records their normalized names.

The audit also prints `QLA`, `Arith`, `Arith.Lawful`, `QLA.Correct`, `ChainFeasible`, `QLA.ofWrites`, `QLA.softmax`, `CutExchange.Feasible`, `CoupledWidth.Feasible`, `Inference.Generated`, `Inference.Eqv`, `Inference.State`, `Policy.descents`, and `FiniteOrder.height`. These definitions expose the substantive premises that axiom counts alone cannot establish.

The new downstream `MixedExchange.lean` also passed with warnings treated as errors, including its endpoint equivalences to both original interfaces. The four principal declarations—`feasible_iff`, `capacity_attained`, `observational_height_le`, and `descents_le`—report only `propext`, `choice`, and `Quot.sound` in that file's abbreviated printing context. No `sorry` or new axiom is used.

| Check | Exit | Seconds | Exact checked source SHA-256 | Receipt |
|---|---:|---:|---|---|
| Original signatures, definitions, and fifteen axiom dependencies | 0 | 132.53 | `f6c1cc688def781b2d802f1c4cf6ed58e2188c989ffd30f1cc08baff739957fc` | `exchange-check.json` / `exchange-check.log` |
| New mixed-budget specialization | 0 | 212.05 | `3248622931e877a567d868227bbff396947aee516914b62b4f8513db9691b98e` | `mixed-check.json` / `mixed-check.log` |

Each receipt records matching before/after hashes; neither checked file changed during its Lean run. The mixed file's initial run failed solely on an unnecessary-`simpa` warning under warnings-as-errors, then passed after changing that one line to `simp`. The original audit passed Lean on its first run; its receipt classifier was adjusted to recognize printed universe annotations without changing or rerunning the Lean source. Original source bodies were not modified by this downstream audit.

## Build dependencies

Use Lean 4.31.0 and Mathlib `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`. No TorchLean dependency is needed for this proof family.

- `CutExchange` closure: 6 local modules—Prelude, Inference, FiniteOrder, FiniteMonoid, Pooling, CutExchange—plus Mathlib.
- `CoupledWidth`: the same closure plus CoupledWidth, 7 local modules.
- `ExchangeWitness.Capacity`: 14 local modules—those above plus MindChange, Policy, GeneralWidth, Arithmetic, LinearAttention, Chains, Capacity.
- `MixedExchange.lean` imports Policy and therefore its existing closure; it introduces no new package dependency.

The root package's unrelated monorepo libraries are not needed for this scoped build. Original source bytes and pins should stay unchanged; a separate build wrapper may select these libraries.

## Contribution wording supported by these definitions

“We characterize exact monotone-evidence retrieval by finite pooled memory. For associative, commutative coordinate arithmetic, the maximum chain of observable refinements is determined by the height of its idempotents, and explicit constructions attain the bound. A mixed design with one b^k-state pooled block and W−k independent b-state channels has sharp chain capacity (b^k−1)+(W−k)(b−1).”

Follow with the practical scope: this concerns a specified update algebra and correctness on all histories; it does not show that jointly reading a fixed state produces an exponential gain, or that ordinary floating-point attention inherits the bound.
