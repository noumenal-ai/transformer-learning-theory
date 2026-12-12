#!/usr/bin/env python3
"""Independent operational Python port of the PDF's finite-round Lisp example.

Standard library only. Not a transformer and not formally verified.
The Lisp SET-DIFFERENCE result order is unspecified; this port preserves the
order in which answers were discovered when adding new answers to the world.
"""

from __future__ import annotations

import argparse
import hashlib
import json
from collections import deque
from pathlib import Path

Term = str | tuple
Bindings = dict[str, Term]


def is_var(x: Term) -> bool:
    return isinstance(x, str) and x.startswith("?")


def walk(x: Term, bindings: Bindings) -> Term:
    while is_var(x) and x in bindings:
        x = bindings[x]
    return x


def unify(x: Term, y: Term, bindings: Bindings | None) -> Bindings | None:
    if bindings is None:
        return None
    x, y = walk(x, bindings), walk(y, bindings)
    if x == y:
        return bindings
    if is_var(x):
        return {**bindings, x: y}
    if is_var(y):
        return {**bindings, y: x}
    if isinstance(x, tuple) and isinstance(y, tuple) and x and y:
        return unify(x[1:], y[1:], unify(x[0], y[0], bindings))
    return None


def fill_in(x: Term, bindings: Bindings) -> Term:
    x = walk(x, bindings)
    return tuple(fill_in(v, bindings) for v in x) if isinstance(x, tuple) else x


def fresh(x: Term, n: int) -> Term:
    if is_var(x):
        return f"{x}{n}"
    if isinstance(x, tuple):
        return tuple(fresh(v, n) for v in x)
    return x


BASE_RULES = [
    ("rule", ("ancestor", "?x", "?z"), ("parent", "?x", "?z")),
    ("rule", ("ancestor", "?x", "?z"),
     ("and", ("parent", "?x", "?y"), ("ancestor", "?y", "?z"))),
]
NEW_RULE = ("rule", ("ancestor", "?x", "?z"),
            ("and", ("ancestor", "?x", "?y"), ("ancestor", "?y", "?z")))


class QueryProgram:
    def __init__(self):
        self.uses = 0

    def ask(self, q: tuple, bindings: Bindings, world: list[tuple]):
        """The unbounded query evaluator on PDF pp. 3-4."""
        if q[0] == "and":
            yield from self.ask_all(q[1:], bindings, world)
            return
        for item in world:
            if item[0] == "rule":
                n = self.uses + 1
                b2 = unify(fresh(item[1], n), q, bindings)
                if b2 is not None:
                    self.uses = n
                    yield from self.ask(fresh(item[2], n), b2, world)
            else:
                b2 = unify(item, q, bindings)
                if b2 is not None:
                    yield b2

    def ask_all(self, qs: tuple, bindings: Bindings, world: list[tuple]):
        if not qs:
            yield bindings
            return
        for b2 in self.ask(qs[0], bindings, world):
            yield from self.ask_all(qs[1:], b2, world)

    def step_once(self, goal, world: list[tuple]):
        """Direct translation of STEP-ONCE, including freshening each rule use."""
        pending, bindings = goal
        q, rest = pending[0], pending[1:]
        if q[0] == "and":
            yield (q[1:] + rest, bindings)
            return
        for item in world:
            if item[0] == "rule":
                self.uses += 1
                rule = fresh(item, self.uses)
                b2 = unify(rule[1], q, bindings)
                if b2 is not None:
                    yield ((rule[2],) + rest, b2)
            else:
                b2 = unify(item, q, bindings)
                if b2 is not None:
                    yield (rest, b2)

    def one_pass(self, q: tuple, world: list[tuple], rounds: int):
        places = len(world)
        open_goals = [((q,), {})]
        answers, seen = [], set()
        round_stats = []
        for r in range(rounds):
            next_goals = []
            for goal in open_goals:
                for pending, bindings in self.step_once(goal, world):
                    if not pending:
                        answer = fill_in(q, bindings)
                        if answer not in seen:
                            # Lisp PUSHNEW then final REVERSE gives discovery order.
                            seen.add(answer)
                            answers.append(answer)
                    else:
                        next_goals.append((pending, bindings))
            round_stats.append({
                "round": r + 1,
                "open_at_start": len(open_goals),
                "open_generated": len(next_goals),
                "open_kept": min(places, len(next_goals)),
                "open_dropped": max(0, len(next_goals) - places),
                "distinct_answers_so_far": len(answers),
            })
            open_goals = next_goals[:places]
        return answers, round_stats


def write_answers(answers: list[tuple], world: list[tuple]) -> list[tuple]:
    # Deterministic stable interpretation of SET-DIFFERENCE (order unspecified
    # in Common Lisp). Never change this order to match reported numbers.
    known = set(world)
    return world + [answer for answer in answers if answer not in known]


def graph_reachability(parent_facts: list[tuple]) -> set[tuple[str, str]]:
    """Independent BFS verifier; does not call the query evaluator."""
    adjacency: dict[str, list[str]] = {}
    for predicate, source, target in parent_facts:
        assert predicate == "parent"
        adjacency.setdefault(source, []).append(target)
    reachable = set()
    for source in adjacency:
        queue = deque(adjacency[source])
        seen = set()
        while queue:
            target = queue.popleft()
            if target in seen:
                continue
            seen.add(target)
            reachable.add((source, target))
            queue.extend(adjacency.get(target, []))
    return reachable


def run_case(name: str, add_rule: bool, dump_count: int) -> dict:
    facts = [("parent", f"a{i}", f"a{i + 1}") for i in range(32)]
    reachable = graph_reachability(facts)
    world = facts + BASE_RULES + ([NEW_RULE] if add_rule else [])
    world += [("blah", "blah")] * dump_count
    program = QueryProgram()
    passes = []
    all_false_answers = []
    for p in range(4):
        answers, round_stats = program.one_pass(("ancestor", "?x", "?z"), world, 6)
        false_answers = [a for a in answers if len(a) != 3 or a[0] != "ancestor"
                         or (a[1], a[2]) not in reachable]
        all_false_answers.extend(false_answers)
        if false_answers:
            raise AssertionError(f"False ancestor answers in {name}: {false_answers}")
        reach = max((int(a[2][1:]) - int(a[1][1:]) for a in answers), default=0)
        passes.append({
            "pass": p + 1,
            "places": len(world),
            "answer_count": len(answers),
            "longest_link": reach,
            "false_answer_count": len(false_answers),
            "answers_in_discovery_order": [list(a) for a in answers],
            "rounds": round_stats,
        })
        world = write_answers(answers, world)
    return {
        "name": name, "new_transitive_rule": add_rule, "dump_items": dump_count,
        "longest_links": [p["longest_link"] for p in passes],
        "false_answer_count": len(all_false_answers),
        "passes": passes,
    }


def run() -> dict:
    small_world = [("parent", "tom", "bob"), ("parent", "bob", "ann"),
                   ("parent", "ann", "joe")] + BASE_RULES
    program = QueryProgram()
    descendants = [fill_in("?who", b) for b in
                   program.ask(("ancestor", "tom", "?who"), {}, small_world)]
    assert descendants == ["bob", "ann", "joe"]
    cases = [("two_rules", False, 0), ("two_rules_1000_dump", False, 1000),
             ("new_rule", True, 0), ("new_rule_100_dump", True, 100),
             ("new_rule_1000_dump", True, 1000)]
    reported = {
        "two_rules": [2, 3, 4, 5], "two_rules_1000_dump": [2, 3, 4, 5],
        "new_rule": [2, 4, 8, 14], "new_rule_100_dump": [2, 4, 8, 16],
        "new_rule_1000_dump": [2, 4, 8, 16],
    }
    results = []
    for name, add_rule, dump_count in cases:
        result = run_case(name, add_rule, dump_count)
        result["reported_longest_links"] = reported[name]
        result["matches_reported"] = result["longest_links"] == reported[name]
        results.append(result)
        print(f"{name}: {result['longest_links']} (reported {reported[name]}; "
              f"match={result['matches_reported']}; false answers=0)", flush=True)
    return {
        "provenance": {
            "source": "presentation-and-query.pdf",
            "source_sha256": "7abf2614e3da61a95c59e5c9e29dc39ed4ee498a1e7ea1d7e76c372591b2dd98",
            "port_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
            "title": "Presentation and query: how a trained model teaches itself",
            "source_pages": [3, 4, 7, 8],
            "implementation_status": "Independent operational Python port; not formally verified",
            "not_a_transformer_experiment": True,
            "set_difference_order": "Stable answer-discovery order; Common Lisp leaves order unspecified",
            "world_order": "32 parent facts, original two rules, optional new rule, optional dump",
            "fresh_counter": "Reset for each condition; increases on each rule attempt in finite passes",
        },
        "configuration": {"edges": 32, "nodes": 33, "rounds_per_pass": 6, "passes": 4},
        "original_small_example_descendants": descendants,
        "verification": "Every returned ancestor pair checked by independent graph BFS",
        "all_reported_tables_match": all(r["matches_reported"] for r in results),
        "total_false_answers": sum(r["false_answer_count"] for r in results),
        "total_answer_instances_checked": sum(p["answer_count"] for r in results
                                              for p in r["passes"]),
        "qualitative_discrepancy": {
            "pdf_prose": "A thousand copies of (blah blah) change nothing.",
            "finding": "The longest-link table is reproduced, but answer counts increase with the dump even under the original rules.",
            "without_dump_answer_counts": [p["answer_count"] for p in results[0]["passes"]],
            "with_dump_answer_counts": [p["answer_count"] for p in results[1]["passes"]],
            "scope": "Do not interpret unchanged longest reach as no change to all outputs.",
        },
        "results": results,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path,
                        default=Path(__file__).with_name("ancestor_query_results.json"))
    args = parser.parse_args()
    result = run()
    args.output.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    print(f"Wrote {args.output}")
