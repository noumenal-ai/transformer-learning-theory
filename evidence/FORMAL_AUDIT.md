# Formal source audit for the first launch

Checked 12 December 2026.
The public source revision is `a8f9406f50220faa43eb70f73d4c3be00c098bec`.
The published article revision is `c91df02f609199f8a1d32637d73771c8b63d4afa`.
Both match the preparation packet.
This combines a declaration-and-definition audit with a successful recheck of the extracted routing-hierarchy dependency subset.
The full original proof library has not been rebuilt.
The launch should present the constructive routing-depth hierarchy as a first-class formal asset alongside the independently reproduced symbolic interpreter.
The two establish different scoped results; neither is a verification of the broader claims about pretrained models.
See `FORMAL_RESULT_ASSESSMENT.md` for the constructive witness, comparative selection and novelty limits.

## Exact dependency recovery

The abbreviated TorchLean base commit has now been resolved to [`60e3f151bc537cacf4b3fbe17ab03b98efcee447`](https://github.com/lean-dojo/TorchLean/commit/60e3f151bc537cacf4b3fbe17ab03b98efcee447).
Its `lean-toolchain` is `leanprover/lean4:v4.29.0`.
This resolves the base hash, but does not recover the customized dependency.
The public commit's complete Git tree lacks `NN/Spec/Layers/SoftmaxVecCoordReadStaged.lean`, which the selected literal-attention certificate imports at line 9.
A direct contents request at that commit returned HTTP 404.
The checked-in absolute dependency path on the author's Mac is absent here.

The public [`noumenal-ai/TorchLean` design-lab branch](https://github.com/noumenal-ai/TorchLean/tree/bc1c0d3096c10351ed72426734a407bae9729e9a) contains that module, but has Lean 4.31.0 at commit `bc1c0d3096c10351ed72426734a407bae9729e9a`.
It is a source-recovery lead, not an accepted replacement for the original Lean 4.29 closure.
A separate local company checkout also contains newer customized source and ModelStore modules.
That checkout has unrelated uncommitted work and was left untouched.
Its private contents were not exported into the release.

Mathlib remains pinned to `8a178386ffc0f5fef0b77738bb5449d50efeea95`.
FLT is resolved to `7511199db276505a464fb8548e9369fc6cbc2209` in the manifest, although `lakefile.lean` requests its `main` branch.
The pinned FLT Git tree was queried; no files named for the model-store, pooled-retrieval or query exchange declarations were found there.
This bounded search does not prove that equivalent results do not exist under other names.

## Build and axiom status

### Selected routing hierarchy: rechecked extracted dependency subset

The selected source declarations and their required proof dependency subset were rechecked using Lean 4.29.0 and Mathlib `8a178386ffc0f5fef0b77738bb5449d50efeea95`.
The final build passed in 15.86 seconds after dependency caching, with selected modules scheduled sequentially and the compiler explicitly capped at two threads.
The separate declaration/axiom report passed in 2.57 seconds.
All six selected declarations reported exactly `propext`, `Classical.choice` and `Quot.sound`.
There was no `sorryAx` or custom axiom in those reports.

Independent review compared the extracted source to the original Git revision, the actual printed theorem signatures to the intended claims, and the printed layer/grade definitions to the stated model.
Nine complete modules are byte-identical; one module changes only imports; one removes a surplus terminal newline after the final namespace; two support blocks retain their original text, namespaces and `noncomputable` context.
The original `autoImplicit := false` package setting is retained.
No theorem statement, definition body, proof body or ordinary premise was weakened or replaced.

The strict-inclusion declaration has `d L : Nat` and `1 ≤ d`; its definition-level restrictions remain essential to the prose.
The other checked declarations cover depth monotonicity, witness membership, witness nonmembership, the universal alternation bound and the witness's exact alternation count.
The original full import graph was not rebuilt, and the customized TorchLean dependency was neither used nor substituted.
The result certifies this extracted routing proof subset, not the executed transformer implementation or the full library.

Evidence: `formal-subset-checks/RESULT.json`, `formal-subset-checks/build.log`, `formal-subset-checks/report.log`, the extraction's `SOURCE_MAP.json`, and `formal-checks/subset-independent-review.json`.
The first subset attempt exposed missing standard ProofWidgets release assets; these were fetched.
A subsequent code-generation failure exposed omitted original `noncomputable section` context in the support wrapper; that context was restored without changing declaration bodies.
Both resolved failures remain in the check logs.
A final staged whitespace check identified a surplus terminal blank line in the generated `MuxDepthLadder` copy.
The generator removes that single newline after the final namespace, with the difference recorded in `SOURCE_MAP.json`; the original source and all mathematical content remain unchanged.
The final build, axiom report and `git diff HEAD --check` passed after this normalization.

### Original project attempt: exact execution dependency still unavailable

Initially the existing mise-managed elan installation had Lean 4.31.0, while `lean` and `lake` were not on PATH.
This command installed Lean 4.29.0 through the existing elan manager, then began cloning Mathlib:

```sh
elan run leanprover/lean4:v4.29.0 lake build TLT_Proofs.Capacity.Discretization.DyadicNumericalBase
```

That initial dependency download was deliberately stopped before compilation because the original project still references the unavailable customized TorchLean checkout.
Exit status was 143; this original-project attempt establishes no successful proof result.
No original `.lean` source, package pin or generated manifest was changed.
The incomplete ignored root `.lake` cache may be reused or removed later.
No GPU, cloud instance, model API or paid experiment was used.

`formal-checks/PrintAxioms.lean` retains the broader original-declaration review target for after that dependency is recovered.
No fresh axiom report was obtained for the blocked literal-execution certificate or the other broader targets in that file.
An axiom report alone would still leave every ordinary theorem argument, including the operating-regime assumptions below, to be checked against the public wording.

## C02 and C03: pooled refinement and the numerical example

The uploaded PDF states the mixed bound `(b^k - 1) + (W - k)(b - 1)` on page 18 and explicitly limits it to order-free material combination.
The exact declaration matching that statement was not located in the public TLT snapshot or pinned FLT tree.
The PDF itself says that other Lean results are in an internal library.
The arithmetic `8 * (4 - 1) = 24` and `4^8 - 1 = 65,535` was checked independently.
That calculation does not establish the resource model, attainability, a neural mechanism, equal compute, or an LLM accuracy advantage.
Keep the numerical visualization out of this release's central evidence.

A useful new public source lead is [`neural-artifacts-exchange-law`](https://github.com/Zetetic-Dhruv/neural-artifacts-exchange-law/tree/ba053e9629724aef4013219f862d62d25459393a), revision `ba053e9629724aef4013219f862d62d25459393a`, on Lean 4.31.0.
It is a different paper, with an explicit paper source and build recipe.
Its `CutExchange.uniform_feasible_iff` states `Feasible ... n (fun _ => b) ↔ n ≤ W * (b - 1)` under `1 ≤ b`.
Its `CoupledWidth.feasible_iff` states `Feasible n b W ↔ n + 1 ≤ b ^ W`.
Its `GeneralWidth.independent_width_general` gives cardinality and height bounds for the specified independent channels.
These are promising endpoint results, but this session did not establish the exact mixed-bound declaration, its mapping to the uploaded manuscript, or a fresh build of this separate project.
Do not silently substitute the different paper for the source of the existing article.

## C10: depth separation measures branch count in a restricted family

Source: [`PolyDepthSeparation.lean`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/TemperedDesignLaw/PolyDepthSeparation.lean#L286).
`PolyMuxLayer d D` has `d + 1` branches and a single common quadratic matrix `Mcommon`, with branch-dependent linear and constant terms.
The complete score, gate, layer, cascade and grade definitions were inspected, together with the alternation-bound and strict-separation declarations.
Pairwise score comparisons cancel the common quadratic term.
The parameter `d` therefore controls arity here, rather than the maximum degree of arbitrary polynomial scores.
The final theorem `TLT.TemperedDesignLaw.polyDepthGrade_ssubset_succ` at line 1270 states strict inclusion of the defined one-dimensional route classes at depths `L` and `L + 1`, for `1 ≤ d`.
The source constructs an iterated `(d + 1)`-ary tent witness and uses a line-alternation bound.
Permitted wording is a strict depth hierarchy for this specified common-quadratic, affine-branch routing family, rechecked in the extracted dependency subset.
A general degree-d polynomial hierarchy or a pretrained-transformer reasoning limit is not established by that signature.
Status: rechecked extracted dependency subset; selected as a primary formal asset with explicit scope; see `formal-subset-checks/RESULT.json`.
The independent review confirms original source identity, restored compilation context, matching actual theorem signatures and standard-only axiom reports.
The original full transformer execution closure remains unavailable.

## C11: literal float32 certificate is conditional, with an inhabitation concern

Source: [`AttentionLiteralExecutedBinding.lean`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/Bridge/Certificate/AttentionLiteralExecutedBinding.lean#L1046).
The complete `attnHead_literal_certified_generalization_of_bundle` declaration and its directly used `ExecAttnLitNormal`, `gridExec`, base certificate and grid-support declarations were inspected.
The bundle-based theorem concerns a single masked-free self-attention head with `Q = K = Y` and a specified value projection.
It assumes a bounded Lipschitz loss, continuous Lipschitz weight decoding, a parameter bound, an ideal-map Lipschitz bound, an injective finite input representation, integrability, error parameters and operating-regime hypotheses for every selected input.
The exponentiation error bound `hδ` remains an explicit argument of that declaration.
The conclusion is a probability bound for the `gridExec` extension.
The separate theorem `gridExec_ae_eq_kernel` at line 1110 requires probability-one support on the selected regime to identify that extension almost everywhere with the literal executed kernel.

A material unresolved premise was identified at line 670: `ExecAttnLitNormal.shiftnorm` requires every entry's real-valued score minus its row maximum to be nonzero.
For a finite nonempty row with a true attained maximum, the maximizing entry has difference zero.
The source identifies `softmaxRowMaxIE` as a max fold seeded with a row entry, and its finite-value max lemmas support this concern.
This is a source-level potential vacuity finding, not a kernel-checked contradiction in the unavailable dependency closure.
Before promoting the bundle certificate, supply a nonempty concrete operating-regime witness or resolve the zero-shift case and rerun the proof and regression checks.
An axiom-clean result would not address this ordinary hypothesis.

The complete `multiHeadAttention_forward_one` declaration was also inspected at [`MultiHeadAttentionSingleHeadReduction.lean:318`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/Bridge/Spec/MultiHeadAttentionSingleHeadReduction.lean#L318).
It instantiates one head with identity projections and reshape equalities.
It should not be merged in prose with the strongest abstract multi-head theorem into a claim about an arbitrary deployed stack.
No CUDA/PyTorch implementation, Leanstral FP8 run or 16-bit model was certified in this session.
Status: source-inspected, dependency closure unavailable, nonempty-regime check outstanding; excluded from the launch headline.

## C12: dyadic density and finite binary32 inclusion are separate statements

Source: [`DyadicNumericalBase.lean:41`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/Capacity/Discretization/DyadicNumericalBase.lean#L41).
`Dyadic` is the subring of rational numbers generated by one half, and `denseRange_dyadicToReal` at line 58 proves density of that infinite set in the reals.
The complete definition and proof were inspected.
The separate [`ieee32_toReal_mem_range_dyadicToReal`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/Capacity/Discretization/Float32IsDyadic.lean#L76) takes a finite-value hypothesis and proves inclusion of a binary32 value in the dyadics.
It does not make the finite binary32 value set dense in the reals.
Status: source-inspected; no fresh build; background distinction only.

## C13: certificate crossover is a statement about bounds

Source: [`TwoCertificateCrossover.lean:40`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/TemperedDesignLaw/TwoCertificateCrossover.lean#L40).
The entire module was inspected.
`gap_le_twoCertMin` assumes the gap lies below both supplied bounds.
`smoothBinding_downClosed` assumes one function is monotone and the other antitone.
`crossover_exists` assumes continuity on a closed interval and opposite endpoint inequalities, then concludes that the two functions agree somewhere in that interval.
It does not assert a unique crossing point; an equality interval is compatible with the signature.
`hardBound_antitone` assumes nonnegative channel factor, diameter and margin.
No empirical phase transition in intelligence follows from these signatures.
Status: source-inspected; not freshly built; excluded from the central page claim.

## C14: temperature cliff is an idealized measurability statement

Source: [`TemperatureCliff.lean:166`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/Boundary/TemperatureCliff.lean#L166).
The entire module, including its soft-weight definitions and final conjunction, was inspected.
The theorem has a nonempty Polish parameter space with the specified Borel structures, a continuous `g` with a non-Borel range, nonnegative finite temperature, arbitrary cascade depth and a finite measure.
It concludes measurability of the soft ghost-gap supremum, non-Borelness of the hard cascade bad event, null-measurability of that bad event, and a particular top-1/argmax identity.
The non-Borel-range premise is an ordinary theorem argument.
The theorem does not claim that a finite deployed MoE is unlearnable.
Its signature is a conjunction of endpoint facts, not a general convergence theorem for soft weights at ties.
For example, its `softRouteWeight` is one half when `x = g ρ`, for every finite temperature, so tie handling matters.
Status: source-inspected; not freshly built; excluded from the central page claim.

## C15: store source located separately, public mapping still incomplete

The public snapshot's `MODEL_STORE_ONEPAGER.md` names `StoreCharacterization`, `modelStore_characterized`, `fitSet_settles`, `dials_settle` and `abduce_settles`.
Those declarations are absent from the public TLT tree at the audited revision.
Matching names and definitions were located in a newer private company checkout during read-only source discovery.
Their inspected statements concern a fixed finite candidate list and an observation stream; the settling conclusion is existential in a time `N`.
This does not provide a computable universal detector for when an arbitrary LLM should stop, or a uniform finite time bound for all observation streams.
The newer private source was neither exported nor rebuilt as part of this release.
A release-grade formal claim requires an authorized public source export at an exact revision, its dependency lock and declaration map.
Status: source located outside the public audited snapshot; public reproduction pending; excluded from central evidence.

## PDF provenance

The supplied 27-page PDF has SHA-256 `7abf2614e3da61a95c59e5c9e29dc39ed4ee498a1e7ea1d7e76c372591b2dd98`.
`pdfinfo` identifies LaTeX with hyperref and LuaTeX 1.24.0 as its producer, with an embedded creation date of 8 December 2026.
No source/build recipe generating those exact PDF bytes was identified in the public main tree or fetched Git object paths.
`machine_card/THE_MACHINE.tex` produces a different machine-card document.
The recovered published HTML and this PDF therefore retain distinct identities; their shared title is not proof that they are the same version.
The different exchange-law paper's LaTeX source does not establish the uploaded PDF's provenance.

## Minimum remaining formal inputs

These inputs are required only before promoting the corresponding blocked formal claims.
The selected isolated routing hierarchy has its own reproduction path, and the symbolic illustration has no Lean dependency.

- Export the customized TorchLean checkout including changes beyond public base `60e3f151bc537cacf4b3fbe17ab03b98efcee447`, with its full revision and dependency pins.
- For C02/C03/C15, provide the exact public declaration map and authorized versioned source for the manuscript's pooled-retrieval and finite-store claims.
- For C11, establish a nonempty `ExecAttnLitNormal` regime, including the zero-at-maximum shift case, before quoting the bundle as an operational certificate.
- Provide the LaTeX/bibliography/figures/build recipe for the supplied PDF if a maintained or corrected manuscript is to be generated.

Journal submission, large-model evaluations and broad theorem-library rebuilds are not blockers for a release that states the exact scope and verification status of its selected formal result and symbolic illustration.
