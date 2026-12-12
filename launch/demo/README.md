# Finite-round query demonstration

This is an **independent operational Python port**, not a formally verified
implementation, and **not an experiment on a transformer or an LLM**.

It reproduces the executable Lisp illustration in *Presentation and query: how a
trained model teaches itself*, December 2026: the query primitives on pages 3-4,
and the finite-round evaluator and reach table on pages 7-8. The provided PDF's
SHA-256 is
`7abf2614e3da61a95c59e5c9e29dc39ed4ee498a1e7ea1d7e76c372591b2dd98`.

## Run

Requires Python 3.10 or newer, with no external packages and no GPU.

```bash
python ancestor_query_demo.py
```

The command writes `ancestor_query_results.json` beside the script. Each run is
deterministic; two complete runs were compared and produced byte-identical JSON.
The checked results file has SHA-256
`36a11272b97e94a80f22298cc1cb4ea442615263547f953625b8b6ca6eb45ffa`.
To write somewhere else:

```bash
python ancestor_query_demo.py --output /tmp/ancestor_query_results.json
```

## Reproduced result

The world contains the **32 edges** `parent a0 a1` through `parent a31 a32`
(therefore 33 named nodes), followed by the original two rules, the optional new
rule, and the optional repeated `(blah blah)` entries. Each pass uses six rounds.
There are four passes. Each world entry provides one place for an open question.
Newly discovered answers are appended after a pass and become available in the
next pass.

| Condition | Pass 1 | Pass 2 | Pass 3 | Pass 4 | Matches PDF |
|---|---:|---:|---:|---:|---|
| Original two rules | 2 | 3 | 4 | 5 | Yes |
| Original rules + 1,000 dump entries | 2 | 3 | 4 | 5 | Yes |
| Add transitive ancestor rule | 2 | 4 | 8 | 14 | Yes |
| New rule + 100 dump entries | 2 | 4 | 8 | 16 | Yes |
| New rule + 1,000 dump entries | 2 | 4 | 8 | 16 | Yes |

Cells show the longest ancestor link returned by that pass, not accuracy or
speedup. **All five rows matched on the first run; no settings or orderings were
adjusted to obtain a match.**

Every returned ancestor pair in every pass and condition is independently checked
against breadth-first graph reachability computed from the parent facts. There
were **zero false answers** among 2,967 returned answer instances across all
passes and conditions. The JSON contains every answer in discovery order,
answer counts, the number of available places, and the generated/kept/dropped
open-question counts for every round. The original three-edge Tom/Bob/Ann/Joe
query is also reproduced and checked.

### A discrepancy with the accompanying prose

The PDF says that the homogeneous dump "changes nothing" and that no question
needs the places it adds. The reproduced **longest-link table** does stay the
same under the original rules, but the number of returned answers does not:

| Original-rule condition | Pass 1 | Pass 2 | Pass 3 | Pass 4 |
|---|---:|---:|---:|---:|
| No dump: answer count | 49 | 79 | 108 | 136 |
| 1,000 dump entries: answer count | 63 | 93 | 122 | 150 |

Therefore describe the result as **no extension of the longest chain under the
original rules**, rather than no effect on every output. The JSON records this
distinction; it is not hidden by the reproduced headline table.

## Translation choices and limits

- SBCL was unavailable in the execution environment; the original Common Lisp
  was not executed here. The Python code follows its rule order, unification,
  fresh variable names, round expansion, truncation, and answer reuse.
- Common Lisp leaves the result order of `set-difference` unspecified. This port
  fixes a stable answer-discovery order when appending new answers. That choice
  is recorded in the JSON. A different Lisp implementation's ordering may affect
  a capacity-limited search; this is not a claim of equivalence across every
  conforming implementation.
- The fresh-variable counter is reset per condition. Its names are internal;
  the parent facts and returned ancestor pairs are ground terms.
- A "dump" is a list of `(blah blah)` entries. These add question slots because
  the supplied evaluator explicitly defines the slot count as world length.
  They contain no matching ancestor/parent facts. This mechanism is a property
  of this program, not an independently established law of LLM context windows.
- Adding the transitive rule changes the allowed computation. These conditions
  do not have equal rule counts or equal operation costs. The table is not an
  equal-compute comparison.
- The verifier establishes that returned answers are true in the graph. It does
  not establish completeness of a bounded pass or prove a general theory.

## Suitable public caption

> In this small query program, extra empty entries do not extend the longest
> chain reached under the original rules. A rule that combines earlier ancestor
> answers creates additional open
> questions. Extra entries then supply space for those questions, extending the
> longest chain reached in the fourth pass from 14 to 16. The model here is an
> executable illustration; the complete trace and independent answer checks are
> included.
