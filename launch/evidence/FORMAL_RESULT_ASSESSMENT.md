# Constructive formal-result assessment

Assessed 12 December 2026 against public revision `a8f9406f50220faa43eb70f73d4c3be00c098bec`.
This assessment treats Transformer Learning Theory and *Presentation and Query* as distinct, complementary research assets.
The theorem descriptions below are grounded in inspected declarations and definitions.
The selected routing hierarchy passed the extracted dependency subset check in Lean 4.29.0 with the original Mathlib pin.
Independent review confirmed exact source bodies, intended theorem signatures, layer/grade definitions and six standard-only axiom reports.
The full original transformer library and execution closure were not rebuilt.

## Recommendation

Lead the formal work with the explicit, all-depth routing hierarchy in `PolyDepthSeparation.lean`.
Its constructive side specifies how to build a deeper routing program; its separation side shows why the shallower class cannot reproduce that program's answers.
That is a more informative capability-centered opening than announcing a universal limit on present language models.
The strongest release wording is a theorem about this stated family, paired with its concrete witness and exact verification status.

This is the strongest launch candidate among the inspected formal assets, not a verified claim of historical priority.
Depth separation and repeated folding are established techniques.
The candidate contribution here is the exact formal development for the repository's specified routing family, including its definitions, deterministic tie handling, constructive carrier and every-depth strict-inclusion theorem.
Whether that mathematical statement or its formalization has an original contribution beyond existing work still requires a focused literature comparison and author review.

The symbolic ancestor-query demonstration should remain as a second, explicitly different illustration of answer reuse.
It does not validate the transformer formalization, and the routing theorem does not establish the proposed mechanism in pretrained LLMs.

## Comparison of the actual candidates

| Candidate | Positive constructive content | Important limits | Launch role |
| --- | --- | --- | --- |
| `polyDepthGrade_ssubset_succ` | For each permitted arity and every depth, constructs a tent-route witness available one layer deeper and proves it escapes the shallower class. | One-dimensional exact-real routing; fixed branch count; shared quadratic score component; affine branches and binary affine readout; no approximation, training or LLM claim. | Primary formal result; extracted dependency subset rechecked, with exact scope beside it. |
| `neuroSymbolicDesign_realizable` and `soNeuroSymbolicDesign_realizable` | Explicit nonconstant affine-threshold and quadratic-threshold routes feeding a downstream bit-dependent map; genuine nontrivial factorization. | Abstract interface inhabitants; the shown witnesses set soft and executed routes equal by definition, use an always-true checker, and fill statistical fields with `0 ≤ 1`. | Useful design/specification context, not evidence of trained neural generalization or numerical stability. |
| `litMHEncoderStack_literal_certified_generalization` | Composes attention, feed-forward, residual, normalization and error-budget ingredients into a conditional statistical certificate for a specified executed model. | Exact customized dependency unavailable; concrete literal attention carrier uses one head; extensive norm, Lipschitz, integrability and supplied block-error premises; grid extension and executed-model scope matter. | First-class technical asset and strong verification agenda; presently unsuitable as the simplest reproduced opening. |
| `temperatureCliff` | Uses one specified witness to combine a soft measurability result, a hard non-Borel bad event, null-measurability and top-1 route identification. | Assumes a continuous map with non-Borel range in an idealized parameter space; not a finite deployed-MoE unlearnability result or general soft-limit theorem at ties. | Technical theorem with explicit scope; weaker fit for a constructive public opening. |

## Selected theorem: exact statement and model

Source: [`PolyDepthSeparation.lean`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/TemperedDesignLaw/PolyDepthSeparation.lean#L1270).

```lean
theorem polyDepthGrade_ssubset_succ (d L : ℕ) (hd : 1 ≤ d) :
    polyDepthGrade d L ⊂ polyDepthGrade d (L + 1)
```

The full statement has one explicit inequality premise, `1 ≤ d`, in addition to the model definitions and foundational dependencies.
Those definitions supply substantial scope:

- `PolyMuxLayer d D` has exactly `d + 1` available affine branches.
- Its gate scores share one quadratic matrix `Mcommon`; only linear and constant score terms differ between branches.
- The gate selects the least-indexed maximum, so ties have a fixed mathematical rule.
- The selected branch acts affinely on the current state.
- `polyDepthGrade d L` fixes state dimension to one and adds a binary affine least-argmax readout after `L` layers.
- The theorem compares exact function classes over real inputs, with no finite-precision or optimization interpretation built into the definition.

The shared quadratic term cancels in pairwise score comparisons.
The parameter `d` controls branch count here; the theorem should not be described as a result for arbitrary degree-d polynomial routing.
It also does not show that adding layers improves every model, every task or every training outcome.
Its conclusion is that the realizable class grows strictly: at least one new route function becomes possible.

Definitions inspected: lines 286-341 for the layer, scores, gate, cascade and grade; lines 705-717 for the tent map; lines 844-850 for the realizing layer; lines 1032-1096 for iteration and readout.
The final membership, nonmembership and strict-inclusion proofs are at lines 1233, 1241 and 1270.

## The constructive mechanism

Set the branch count to `q = d + 1`.
On the interval `[0,1]`, divide the input into `q` equal subintervals.
On subinterval `i`, the affine branch is `q s - i` for even `i`, and `i + 1 - q s` for odd `i`.
The resulting map folds each subinterval onto `[0,1]`.
The gate scores `-(q s - (i + 1/2))²` select the appropriate nearest anchor.
At an internal boundary, the two adjacent branch maps agree, so least-argmax tie selection preserves the same folded value.

The witness repeats this same layer.
Its `L`-fold carrier maps each grid point `j / q^L` to the parity `j mod 2`, as stated by `polyTentMap_iterate` at line 810.
The final binary readout returns `0` when the carrier is at least one half and `1` otherwise.
Therefore the witness's route alternates on every adjacent pair of that grid.

The separation argument has two independent parts.
The upper-bound theorem `polyRoute_alternations_le` bounds the number of route changes of every depth-`L` member along any strictly increasing finite sample by `q^(L+1) - 1`.
The explicit depth-`L+1` tent witness makes `q^(L+1)` changes on its grid.
The extra change is enough to prove that no depth-`L` member equals that witness.
An identity layer embeds the old class in the deeper one, giving strict inclusion rather than only a noncontainment example.

This establishes a positive capability and its corresponding boundary within one model.
It measures representability, not accuracy, speed, equal-compute benefit or universal reasoning power.
Although the witness repeats one fixed layer, comparing depths still changes the amount of computation.

## A concrete display instance

Use `d = 1`, so each layer has two available affine branches.
The carrier is the binary tent:

```text
T(s) = 2s       for 0 ≤ s ≤ 1/2
T(s) = 2 - 2s   for 1/2 ≤ s ≤ 1
```

Its gate scores are `-(2s - 1/2)²` and `-(2s - 3/2)²`.
After two layers, the carrier `T(T(s))` and threshold readout give:

| Input s | 0 | 1/4 | 1/2 | 3/4 | 1 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Carrier after two layers | 0 | 1 | 0 | 1 | 0 |
| Route: 0 at or above 1/2, otherwise 1 | 1 | 0 | 1 | 0 | 1 |

This is four answer changes across five ordered inputs.
Every one-layer member of this specified two-branch family has at most three changes on an ordered sample.
The two-layer witness therefore supplies an answer pattern the one-layer class cannot match exactly.
A visual can show `T`, `T ∘ T`, the threshold at one half and these five labeled inputs.
Label it an explanatory rendering of the formal witness, rather than measured transformer hidden states.

An independent local Python `fractions.Fraction` calculation checked the literal nearest-anchor gate against the piecewise fold, the grid-parity identity and the route-change counts for branch counts two and three, at depths one, two and three.
The checked change counts were respectively `2, 4, 8` and `3, 9, 27`.
All six cases and 59 grid points passed.
These finite arithmetic checks support the rendering and do not replace the all-depth Lean proof.
The reproducible checker and complete point records are `formal-checks/tent_display_check.py` and `formal-checks/tent_display_results.json`.
Run `python3 launch/evidence/formal-checks/tent_display_check.py` from the repository root.

## What the root realizability witnesses do and do not supply

Source: [`NeuroSymbolicDesign.lean:63`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/TemperedDesignLaw/NeuroSymbolicDesign.lean#L63) and [`NeuroSymbolicDesignSO.lean:66`](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/TemperedDesignLaw/NeuroSymbolicDesignSO.lean#L66).
The full certificate structures, both witnesses and their root theorems were inspected.
The witnesses genuinely realize two distinct routed symbols and use those symbols in the output.
The first route tests `0 ≤ x`; the second tests `x² ≤ 1`; the downstream flips the selected bit.
Their supplied grade has a strict inclusion at a specified rung.

However, the witness definitions explicitly assign `softTop1 := fun _ => hardSymbol`, `executedSymbol := hardSymbol` and `routeStableCheck := fun _ => true`.
Their statistical assignments are `symbolGap := 0` and `symbolBound := 1`, proved by `zero_le_one`.
The source itself calls this a placeholder statistical bound.
The abstract type does not tie those two reals to a measured or formally defined generalization gap of the displayed threshold model.
The arbitrary downstream function type is not a proof that the displayed downstream is a trained feed-forward network.
Consequently the unconditional `Nonempty` theorems should be described as inhabited design interfaces with explicit simple constructions.
Their names alone do not establish deployment guarantees or a novel learned capability.

## Literal certificate assessment

The full `LiteralStackCertConcrete.lean` module and its inferred-type capstone definition were inspected.
Its positive value is the composition of several substantive proof components toward an executed-model certificate.
It uses a depth-indexed repetition of attention and feed-forward blocks, bounded loss and parameter classes, and error envelopes.
The concrete attention block is a one-head specialization with identity query/key projections and a selected value projection.
The final definition still accepts `hrndMH` and `hrndFFN` block-error premises, alongside integrability and other regime assumptions.
The filename's “literal” label should not be expanded into a guarantee for arbitrary production GPU kernels.

The potential nonempty-regime issue in `ExecAttnLitNormal.shiftnorm` remains relevant before using the bundle-based head theorem to discharge a concrete attention error premise.
That concern is source-inspected and has not been proved as a contradiction here.
See `FORMAL_AUDIT.md` for the exact declaration and dependency gap.

## Relation to established work

Compositional folding as a source of expressive advantage is established.
Telgarsky's 2016 COLT paper proves depth-versus-size approximation separations for a broad class of semi-algebraic gates, including ReLU, maximum, indicators and piecewise polynomials.
The repository's selected theorem is narrower in computational family and concerns exact representation with fixed branch count, so it must not be described as inventing the benefits of depth. [Telgarsky, 2016](https://proceedings.mlr.press/v49/telgarsky16.html)

The precise contrast to claim is a scoped Lean development: least-argmax common-quadratic gates, affine branch carriers, all-depth exact separation, explicit grid witnesses and tracked assumptions.
A first-formalization claim or a new-general-depth-principle claim is not established by this audit.
The compiler, certificate and model-store work may contain further original contributions, but their complete source mapping and independent checks remain separate tasks.

The `machine_card/THE_ARGUMENT.md` essay describes model-store identification, anchored modifiers and causal witnesses.
Those claims are scientifically broader than the public `TransformerObjectRoot.lean` interfaces inspected here.
The card is a useful account of the intended machine, but it is not a substitute for matching each statement to a public declaration and executable witness at this release revision.
The page should preserve access to it without silently treating its full narrative as the theorem just reproduced.

## Completed bounded proof check

The selected `PolyDepthSeparation` theorem, its exact definitions and the witness membership/nonmembership theorems passed an isolated CPU check.
The package removes the unused broad imports that pulled unrelated TorchLean-dependent certificate modules through `MuxHierarchy` and `CertificateReal`.
Its source map records the original revision, byte hashes, exact support extracts and import changes.
Nine original modules are byte-identical; `MuxHierarchy` changes only imports; `MuxDepthLadder` removes one surplus terminal newline after its final namespace; the two support blocks preserve their original declarations and namespaces.
The original `noncomputable section` context and `autoImplicit := false` package option are retained.
No statement, definition, premise or proof body was replaced.

The canonical final build passed in 15.86 seconds after dependency caching, with selected modules scheduled sequentially and each compiler explicitly capped at two threads.
The separate report passed in 2.57 seconds.
All six selected declarations reported exactly `propext`, `Classical.choice` and `Quot.sound`, with no `sorryAx` or custom axioms.
Independent review checked the actual printed signatures, including the only explicit strictness premise `1 ≤ d`, and the printed `PolyMuxLayer` and `polyDepthGrade` definitions.
The required definition-level restrictions are those stated above.

The precise status is **rechecked extracted dependency subset**.
This is a successful proof check of the selected routing result and its support; it is not a full-library build or an executed-transformer certificate.
The complete logs are in `formal-subset-checks/build.log` and `formal-subset-checks/report.log`.
`formal-subset-checks/RESULT.json` records pins and timings; `formal-checks/subset-independent-review.json` records the independent review and artifact hashes.
The first missing-asset and omitted-noncomputable-context failures were resolved and their logs retained.
The final terminal-newline normalization is recorded explicitly in the source map and independently verified; the build, report and whitespace check all passed afterward.

## Recommended opening

A capability-centered opening is defensible and better matches the selected theorem.
Suggested lead: **“What can an extra layer make possible?”**
Suggested precise sentence: **“In a specified routing model, we construct an answer pattern at every depth that no shallower member of the same family can reproduce.”**
The caption should identify exact-real, one-dimensional routing with fixed branch count, and give the observed proof-check status.

Follow with the two-layer tent witness, then the formal definition and independent proof instructions.
Present *Presentation and Query* alongside it as the broader research account of how intermediate results can shape later computation, with the reproduced symbolic interpreter as its limited executable illustration.
This gives the launch a constructive scientific center while keeping broader neural interpretations visibly provisional.
