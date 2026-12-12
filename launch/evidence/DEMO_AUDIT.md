# Symbolic demonstration audit

Checked on 12 December 2026 using local CPU execution and Python 3.14.6.
No model API, GPU, paid compute, or external Python package was used.

## Public result supported by this release

In this finite-round ancestor-query program, adding an explicit answer-composition rule and 100 empty workspace entries increases fourth-pass longest reach from 5 to 16 edges.
Adding 1,000 empty entries under the original two rules leaves fourth-pass longest reach at 5, while the number of returned answers increases from 136 to 150.
These are observations of the specified symbolic interpreter and its fixed ordering, not claims about pretrained LLMs or evidence of a universal reasoning limit.

The extra rule is an explicit program change.
The empty entries provide workspace because the evaluator sets its open-question capacity to the length of its world list.
Rule counts, state slots, and operation costs differ between conditions.
Neither comparison measures equal-compute performance, accuracy gains, nor the irrelevance of semantics.

## Source and preservation

- Manuscript: supplied `source/presentation-and-query.pdf`, SHA-256 `7abf2614e3da61a95c59e5c9e29dc39ed4ee498a1e7ea1d7e76c372591b2dd98`.
- Query primitives: manuscript pages 3-4.
- Finite-round evaluator, answer reuse, and reach table: manuscript pages 7-8.
- Python port: [ancestor_query_demo.py](../demo/ancestor_query_demo.py), SHA-256 `a8aa8c6f94b429edad158f0369e23cd1496db377a051092be9277e07f91c8b8b`.
- Complete saved result: [ancestor_query_results.json](../demo/ancestor_query_results.json), SHA-256 `36a11272b97e94a80f22298cc1cb4ea442615263547f953625b8b6ca6eb45ffa`.
- Repository context: upstream main `a8f9406f50220faa43eb70f73d4c3be00c098bec`; published branch `c91df02f609199f8a1d32637d73771c8b63d4afa`.

The port, original port README, and saved results were copied byte for byte from the supplied packet.
The packet's originals and historical manuscript remain unchanged.
This audit does not infer that the supplied PDF and published HTML are the same version.
Text on manuscript pages 3, 4, 7, and 8 was inspected; pages 7 and 8 were also rendered and visually checked.

## Exact setting and observations

The world contains 32 directed parent edges, from `a0` to `a32`, so it contains 33 named nodes.
Each of four passes performs six rounds and starts with one open ancestor query.
Each world entry supplies one available slot for an open question.
The port appends newly discovered answers in stable discovery order after each pass.
This makes them available as facts, and adds slots, in the following pass.
The original two rules use a direct parent fact or a parent fact followed by an ancestor query.
The third rule combines two ancestor relations through a shared middle node.

| Condition | Rules | Initial slots | Longest reach in passes 1-4 | Returned answers in passes 1-4 |
| --- | ---: | ---: | --- | --- |
| Original rules | 2 | 34 | 2, 3, 4, 5 | 49, 79, 108, 136 |
| Original rules + 1,000 empty entries | 2 | 1,034 | 2, 3, 4, 5 | 63, 93, 122, 150 |
| Composition rule added | 3 | 35 | 2, 4, 8, 14 | 44, 85, 158, 270 |
| Composition rule + 100 empty entries | 3 | 135 | 2, 4, 8, 16 | 63, 122, 228, 392 |
| Composition rule + 1,000 empty entries | 3 | 1,035 | 2, 4, 8, 16 | 63, 122, 228, 392 |

The complete output records the actual capacity and all generated, retained, and dropped open questions in every round.
The compact [browser summary](../demo/summary.json) omits the lists of returned pairs, but retains every measured count and round record.
It is derived from the full trace with [build_summary.py](../demo/build_summary.py).

## Checks and outcomes

1. Ran the unchanged program twice with separate output destinations.
   Both runs matched all five manuscript reach rows and were byte-identical to the supplied result.
2. Re-ran the entire program twice through [verify_demo.py](../demo/verify_demo.py).
   Both outputs passed the independently implemented chain-order oracle, exact counts and reach checks, unique-answer checks, capacity accounting, and saved-output comparison.
3. Checked 2,967 returned answer instances per complete run against the independent oracle, with zero false answers.
   The port's own independent BFS verifier also reported zero false answers.
4. Reproduced the small Tom/Bob/Ann/Joe example, returning Bob, Ann, and Joe in the expected order.
5. Confirmed that Common Lisp `sbcl` is unavailable on PATH.
   The original Lisp program was inspected but was not executed in a Lisp runtime.
6. Applied four deliberately corrupted copies of the saved data to the independent verifier.
   A backward ancestor pair, an incorrect longest reach, a missing condition, and an incorrect slot count were all rejected.

Machine-readable outcomes are in [verification.json](demo-checks/verification.json), [negative-controls.json](demo-checks/negative-controls.json), and [environment.json](demo-checks/environment.json).
The answer-instance total counts repeated answers across conditions and passes.
It is not a count of independent tasks, distinct facts, model trials, or a statistical accuracy estimate.
The oracle verifies soundness of the returned pairs for this chain; it does not establish completeness of a bounded pass or prove the broader manuscript theory.

## Corrections and limits

The manuscript's statement that the empty entries change nothing is too broad for this operational port.
The longest-link table is reproduced, but answer counts increase under the original rules.
The page must display or state that distinction beside the comparison.

The listed facts describe 32 edges and 33 nodes; use those quantities instead of the manuscript's phrase "32 people."
The port fixes a stable discovery order where Common Lisp leaves `set-difference` output order unspecified.
Capacity-limited search can depend on ordering, so the reproduction is not a claim of equivalence across all Common Lisp implementations.
Fresh variable numbering, rule order, bounded rounds, truncation, and answer reuse were inspected against the displayed Lisp.
No claim of formal verification, learned rule discovery, transformer equivalence, or novel pointer-doubling theory follows from this check.

## Remaining dependency for the narrow demo claim

None beyond review of the release wording and assets.
Original Lisp runtime equivalence, a new neural study, proof-library portability, and journal review are not prerequisites for publishing this explicitly scoped executable illustration.
