# Original results versus the new mixed specialization

## Provenance boundary

The recovered theorem sources remain unchanged at `noumenal-ai/design-lab@54ab74cfc5c3b905f36efe60740b3f5531fe7d42`. `MixedExchange.lean` is a new downstream file. It imports `NeuralArtifacts.Policy`; it does not replace, copy over, weaken, or redefine any original declaration.

The new result is an explicit specialization and source-correspondence repair. No historical novelty is claimed for the specialization.

## Exact additions

| New item | Definition or derivation | Effect on assumptions |
|---|---|---|
| `Budget b W k` | Channel index `Option (Fin (W-k))`; one budget `b^k`, remaining budgets `b`. | Makes the mixed allocation explicit. A large channel may use any finite commutative operation allowed by the original interface. |
| `capacity b W k` | `(b^k-1)+(W-k)*(b-1)`. | Abbreviation only. |
| `Feasible n b W k` | `k≤W ∧ CutExchange.Feasible n (Budget b W k)`. | Adds explicit well-formed allocation `k≤W`; retains every original existential and universal quantifier. |
| `budget_positive` | Positive budgets follow from `1≤b`. | Exposes the original positive-budget hypothesis. |
| `budget_sum` | Evaluates the finite sum over the Option index. | Pure arithmetic identity; no scientific assumption. |
| `feasible_iff` | Applies `CutExchange.feasible_iff`, then rewrites `budget_sum`. | Adds no premise to the original inference contract. Quantifies `n,b,W,k`; requires `1≤b`; includes `k≤W` in the equivalence. |
| `capacity_attained` | Uses the new iff plus original `Policy.chain_descents`. | Requires `1≤b` and `k≤W`; witnesses a designed chain task, not every task or policy. |
| `observational_height_le` | Original `Pooling.independent_card_height` plus the supplied per-channel cardinality bounds. | Retains finite commutative channels, finite generated meet task, and all-history correctness. Conclusion remains the observational quotient. |
| `descents_le` | Original `Policy.changes_le_height` composed with the new height bound. | Counts strict semantic changes, not total steps. |
| `all_independent`, `all_coupled` | Substitute `k=0` and `k=W`. | Endpoint corollaries only. |
| `independent_endpoint_matches_original`, `coupled_endpoint_matches_original` | Compose the endpoint formulas with the original feasibility iff theorems. | Explicitly equates the endpoints with the original independent interface and original coupled operation on the literal coordinate box. |

## Restrictions that remain exactly in force

- Channels are finite commutative monoids, with fixed item embeddings and a fixed decoder.
- Correctness holds on every finite history, including repeated observations and arbitrarily long histories.
- The exact feasibility theorem concerns the `(n+1)`-state chain meet task.
- The arbitrary-task upper bound concerns `Inference.State rho`, which identifies states agreeing under every future meet. It concerns raw survivor sets when the readout preserves that distinction.
- Within the single larger channel, coupling is a permission to change the update operation. It is not merely a joint readout of unchanged coordinatewise arithmetic.
- The original QLA attainment result permits arbitrary feature encoders, per-coordinate products, and readout. The new specialization adds no ordinary-softmax implementation claim.

The generic budget-height lemma is mathematically valid without a separate `k≤W` premise because it is a statement about its explicit channel budget. Interpreting it as a physical allocation of k out of W coordinates uses the well-formed allocation condition already built into the main `Feasible` definition and required by the attainment theorem.

## What was not added

No attention query, trainable projection, softmax execution kernel, finite-precision error bound, training claim, runtime bound, independent evidence source, or new ordinary axiom was introduced. The new file does not certify the statement “reading k independent coordinates together produces exponential refinement.”

## Verification boundary

`MixedExchange.lean` passed a fresh Lean 4.31.0 check with warnings treated as errors against Mathlib `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`. The exact checked source SHA-256 is `3248622931e877a567d868227bbff396947aee516914b62b4f8513db9691b98e`; its bytes were identical before and after the check. The four principal declarations report only `propext`, `choice`, and `Quot.sound`. The command, elapsed time, and hashes are recorded in `mixed-check.json`, with output in `mixed-check.log`. An initial run failed solely on an unnecessary-`simpa` lint warning; that line was changed to `simp`, and the final check passed.

A separate build wrapper selects the recovered original libraries while retaining their source bytes. `AuditExchange.lean` independently passed its signature/definition/axiom check for eleven original core declarations and four arithmetic examples; all fifteen report only standard axioms. The exact checked audit source SHA-256 is `f6c1cc688def781b2d802f1c4cf6ed58e2188c989ffd30f1cc08baff739957fc`, with receipts in `exchange-check.json` and `exchange-check.log`. The new specialization and the original declarations remain separate verification entries. This comparison document describes the checked boundary; the accompanying execution receipts are the verification record.
