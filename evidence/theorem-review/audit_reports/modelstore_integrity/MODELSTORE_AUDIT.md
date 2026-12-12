# Private source integrity and ModelStore scope audit

12 December 2026. Source-and-definition audit of the supplied theorem package, with the subsequent fresh kernel-check outcome incorporated below. The source comparisons were read-only and all original source bytes remain unchanged. No public publication occurred.

**Completed verification:** the 196-module ModelStore import closure passed within the combined 222-module selected Lean 4.31.0 build. `modelstore-check.json` and `modelstore-check.log` record a separate successful signature/axiom audit of twelve original declarations, including the exact pooled-state minimum and its achieving construction. Every audited declaration uses only `propext`, `Classical.choice`, and `Quot.sound`. The audit driver passed with warnings treated as errors. This is the selected closure and declaration scope, not a full private-monorepo or native-execution check.

## Integrity result

All delivered byte and source-record identities checked successfully:

- 1,347 files in the package; all 1,345 `MANIFEST.json` entries match byte size and SHA-256. Its deliberate exclusions are itself and `SHA256SUMS`.
- All 1,346 checksum-list entries match; only the checksum list excludes itself.
- Exactly 1,330 exported source files: 240 at the selected internal revision and 1,090 in historical TorchLean. These include 235 and 866 `.lean` files respectively; the source-file count is not a theorem or verified-proof count.
- Every exported source file matches its recorded SHA-256, byte length, repository-path mapping, and Git blob SHA-1 computed as a Git object. No source-root file lacks a source record.
- The complete historical TorchLean subtree reconstructs to Git tree `9737ea92a0e36729a9271e51856093d3fa901b55`, exactly the supplied tree identity.
- The public-base comparison has 1,088 identical shared blobs, exactly two staged additions, and fourteen omitted base files. All 61 recorded historical NN closure modules exist and match; none of the omitted files is in that closure.
- The supplied public-base recursive tree is internally consistent, including all directory-tree hashes. Its reconstructed root is `80d5d8f360414cde268582910d4d17e275d59b6d`. An independent public GitHub commit-API read confirms that public commit `60e3f151bc537cacf4b3fbe17ab03b98efcee447` points to that root. The recursive response's top `sha` is the lookup commit identifier, not this root-tree hash; this is not a mismatch in source bytes.
- All 196 selected model-store import-closure file records, six selected configuration records, and twelve selected declaration-slice hashes match the actual export.
- The earlier inventory at `220fee51...` differs from the selected source in exactly the eight transitive files identified by the recovery report. The authoritative `MODEL_STORE_54AB_INVENTORY.json` matches the supplied `54ab74c...` snapshot. Do not combine the older closure hashes with this package.

**Authentication boundary:** a Git blob or tree hash authenticates content identity relative to the supplied identity; it does not by itself prove repository ownership, commit ancestry, or authorship. The full historical tree can be reconstructed, but this audit did not independently obtain the private commit objects or authenticate the private repository. The package reports that its preparer checked private access. The partial internal export cannot reconstruct the complete monorepo tree. Exact manuscript-to-revision correspondence and the original author's old uncommitted TorchLean working tree remain unestablished, as the package already states.

Machine-readable details are in `source_integrity.json`; the reproducible read-only checker is `check_source_integrity.py`.

## What the modeled learner actually is

The object is a fixed finite ordered list `cands : List C` and fixed decoder `D : C -> X' -> Y'`. A candidate fits a finite labeled sample exactly when its decoded predictions equal every observed label. `abduce` scans the list and returns the first consistent candidate, or `none`.

Relevant definitions:

- `ModelStore/Witness/Generator.lean:642`: `fits`.
- `ModelStore/Witness/Generator.lean:651`: `abduce`.
- `ModelStore/Machine/GateGapSatellites.lean:282`: `fitSet`, a finite set of surviving candidate indices.
- `ModelStore/Machine/VersionSpace.lean:153,160`: `versionLatticeOn`, `versionIndexOn`.

The candidate family, decoder, candidate ordering, observation meaning, and first-fit selection policy remain fixed during each theorem. Theorems about these dynamics do not yet cover growth of the candidate set, changed representations, learned modifications of the decoder, or general autoregressive LLM reasoning.

## The nine-field theorem is honest, but its conditional fields must remain conditional

`TLT.TemperedDesignLaw.StoreCharacterization` is defined at `Machine/Characterization.lean:96`; `modelStore_characterized` constructs it at line 148. It is a conjunction of nine analyses of this defined object, not an iff axiomatization classifying all possible learners.

| Field | What is established | Material scope |
| --- | --- | --- |
| `compiled` | A sequential kill-union machine agrees with first-fit abduction on every finite sample. | The compiler operates on the candidate-evaluation interface. |
| `pooled` | A commutative pooled kill-union machine agrees with it. | The target is order-invariant consistency, not arbitrary sequence behavior. |
| `selection` | The output is the least surviving candidate index. | Requires a nonempty survivor set. |
| `price` | Least finite pooled carrier cardinality equals the reachable version-space index. | Requires complete and sound pattern articulation plus ordered-pair candidate separation. |
| `revisions` | At most k output changes for k candidate-list entries. | Includes a possible terminal change to `none`. |
| `revisions_tight` | A particular kill enumeration achieves k changes. | Requires one observation per candidate that kills exactly that indexed candidate and retains every other one. |
| `settles` | Every infinite observation stream eventually has constant abduced output. | Existential stream-dependent time; the result can be `none`. |
| `gold` | A globally consistent candidate ensures a limit choice consistent with every observed prefix. | Does not assert correct predictions on unobserved inputs without a coverage/identifiability premise. |
| `floor` | Each limit-output event is a countable union of countable intersections of finite-prefix events. | Set-theoretic eventual-constancy identity; no topological or effective hierarchy apparatus is instantiated. |

The theorem has no substantive ordinary hypotheses outside its parameters and typeclasses because the conditional premises are inside the relevant fields. They have not disappeared. The source explicitly acknowledges this, so it is not a detected proof defect.

For example, repeated or observationally identical candidate codes can make the separation and kill-family premises impossible. The corresponding fields are then vacuously true implications. The unconditional upper bound and settling remain valid. For an empty candidate list, settling at `none` is also valid while the realizable Gold field has no possible witness. These edge cases are appropriate for the formal statement but exclude unconditional marketing claims about exact k revisions or truth identification for every store.

## The strongest concrete mathematical asset here

The clearest contribution candidate in this cluster is the constructive exact state-price result:

`TLT.TemperedDesignLaw.ReflectiveTower.pooledIndex_isLeast`

at `Machine/WidthLawSatellites.lean:354`.

Under the declared assumptions, it proves a matching lower bound and constructs an achieving finite commutative-monoid machine. Its carrier consists of complements of reachable survivor sets (`SubAgg`), with union as multiplication. `killUnionExact` constructs the machine and `pooledBehavior_killUnionExact` proves correctness on the allowed presentation. Completeness supports correctness, soundness exact cardinality, and separation minimality.

This is more than a witness that one chosen model fails. It quantifies over all machines in its specified pooled grammar and supplies an attaining construction. Nevertheless, the source itself identifies the underlying version-space index with a Myhill-Nerode index. Historical novelty requires comparison with existing minimal-automaton and finite version-space constructions. The source alone does not establish a new general principle that finite consistent learning stabilizes.

### Hidden computational cost that must be explicit in any attention connection

`PooledCode` at `Machine/WidthLaw.lean:92` has an embedding

`emb : (Fin k -> Y') -> Y' -> M`

and a head `M -> Option C`. At each observation, `pooledAggregate` supplies the **entire tuple of all k candidate predictions** `D (cands.get i) x` to the embedding. Thus the state-cardinality theorem does not charge the computation of all those predictions, the complexity of D, the embedding, or the readout. It is not a FLOP, latency, parameter-count, or ordinary neural-width theorem.

The generic D is an arbitrary total function. Concrete instances can be executable, but the generic theorem does not make every possible D or equality instance efficiently executable. A connection to finite-precision attention needs an explicit realization/encoding theorem, arithmetic contract, and resource ledger.

## Settling, truth, and stopping

`GoldSettling.lean:119` proves the useful invariant

`mindChanges(s) + card(fitSet(s)) <= cands.length`.

The inequality at line 149 and the decreasing-finite-set settling result at line 319 are standard finite conservative-learning facts; the source explicitly calls the mind-change upper bound folklore. Its exact convention counts the final drop to `none`, and the kill-family theorem at line 199 proves attainability under its strong premise.

`Omega.lean:92` defines `settlingTime` with noncomputable `Exists.choose`. `limitMask` and `limitAbduce` inherit that noncomputable choice. The finite-prefix executable examples do not compute the settling time on arbitrary streams. The witness in `Characterization.lean` can postpone a relevant elimination until any chosen n, demonstrating why a revision-count bound gives no uniform bound on the time of the last revision.

The Gold conclusion at `GoldSettling.lean:358` and `Omega.lean:157` is **consistency with the whole observed stream**. If a stream forever repeats one input, distinct candidates agreeing there can disagree elsewhere; the first survivor need not be the intended ground-truth function elsewhere. Public wording should say what the conclusion actually guarantees.

## The floor/hardness pair is not a tight Borel-complexity classification

`limitAbduce_event_eq_iUnion_iInter` at `Omega.lean:184` follows from eventual constancy. `limit_event_not_prefixDetermined` at `Characterization.lean:252` proves that a particular limit event is not decided by any single fixed finite prefix. The source responsibly calls the Sigma-2 interpretation a schema-level gloss and says the along/across correspondence is not a single-frame theorem.

A stronger interpretation would be incorrect: for the witness candidate 4, the event is simply **every observed label is zero**. Candidate 4 is the first candidate and predicts zero everywhere; it remains selected iff it is never falsified. In the usual product topology on the discrete witness observation space, this is already a closed event. It is not evidence of Sigma-2 completeness or necessity of a countable union of closed sets. No-fixed-prefix decidability is much weaker than a sharp second-level Borel lower bound.

Likewise, the across-parameter analytic-event results and the along-stream settling results presently live in separate formal contexts. The source labels their unification as a future obligation. They cannot yet be presented as one proved hierarchy theorem for a common neural execution model.

## Source targets and completed kernel audit

The following source targets guided the semantic review. The precise twelve declarations whose signatures and axioms were subsequently printed are recorded in `AuditModelStore.lean` and `modelstore-check.log`; the selected closure compilation covers the containing modules.

- `TLT.TemperedDesignLaw.modelStore_characterized`
- `TLT.TemperedDesignLaw.mindChanges_add_card_le`
- `TLT.TemperedDesignLaw.mindChanges_le_length`
- `TLT.TemperedDesignLaw.mindChanges_killEnum`
- `TLT.TemperedDesignLaw.fitSet_settles`
- `TLT.TemperedDesignLaw.dials_settle`
- `TLT.TemperedDesignLaw.abduce_gold_identifies`
- `TLT.TemperedDesignLaw.limitAbduce_gold`
- `TLT.TemperedDesignLaw.limitAbduce_event_eq_iUnion_iInter`
- `TLT.TemperedDesignLaw.limit_event_not_prefixDetermined`
- `TLT.TemperedDesignLaw.ReflectiveTower.pooledIndex_isLeast`
- `TLT.TemperedDesignLaw.ReflectiveTower.pooledBehavior_killUnionExact`
- `TLT.TemperedDesignLaw.ReflectiveTower.no_pooledReadout_mindChanges`
- `TLT.TemperedDesignLaw.ReflectiveTower.mindChangeFold_eq`

## Assessment

The recovered package is internally consistent and substantially improves source inspectability. The model-store code supports a rigorous, scoped finite-candidate theory with an explicit exact pooled achiever and clear operational invariants. I found no contradiction or concealed weakening in the four reviewed modules. The subsequent fresh compilation and twelve-declaration axiom audit passed; their logs now accompany this semantic assessment.

For research positioning, prioritize the exact compiler/state-price theorem and its possible connection to a stated neural architecture. Treat the nine-field packaging as a coherent formal framework, preserve its conditional premises, and distinguish it from a complete theory of transformer learning or constructive mathematical discovery. Settling, universal observables, and the displayed floor identity by themselves are not a credible claim of a new general law of intelligence.
