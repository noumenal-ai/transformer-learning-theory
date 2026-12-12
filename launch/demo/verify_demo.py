#!/usr/bin/env python3
"""Reproduce the saved demonstration and independently check its chain answers.

The oracle uses the closed-form reachability of the specified directed chain.
It imports none of the interpreter or its BFS verifier.
"""

from __future__ import annotations

import hashlib
import json
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
EXPECTED_REACH = {
    "two_rules": [2, 3, 4, 5],
    "two_rules_1000_dump": [2, 3, 4, 5],
    "new_rule": [2, 4, 8, 14],
    "new_rule_100_dump": [2, 4, 8, 16],
    "new_rule_1000_dump": [2, 4, 8, 16],
}


def check(data: dict) -> int:
    assert data["configuration"] == {
        "edges": 32, "nodes": 33, "rounds_per_pass": 6, "passes": 4,
    }
    assert data["original_small_example_descendants"] == ["bob", "ann", "joe"]
    assert [case["name"] for case in data["results"]] == list(EXPECTED_REACH)
    checked = 0
    for case in data["results"]:
        assert len(case["passes"]) == 4
        lengths = []
        seen_answers = set()
        for number, record in enumerate(case["passes"], start=1):
            assert record["pass"] == number
            answers = record["answers_in_discovery_order"]
            assert len(answers) == record["answer_count"]
            assert len({tuple(answer) for answer in answers}) == len(answers)
            assert record["places"] == 34 + int(case["new_transitive_rule"]) + case["dump_items"] + len(seen_answers)
            distances = []
            for answer in answers:
                assert len(answer) == 3 and answer[0] == "ancestor"
                left, right = answer[1:]
                assert left.startswith("a") and right.startswith("a")
                i, j = int(left[1:]), int(right[1:])
                assert left == f"a{i}" and right == f"a{j}"
                # In a0 -> a1 -> ... -> a32, reachability is precisely i < j.
                assert 0 <= i < j <= 32, answer
                distances.append(j - i)
                checked += 1
            assert max(distances) == record["longest_link"]
            assert record["false_answer_count"] == 0
            assert len(record["rounds"]) == 6
            for round_record in record["rounds"]:
                assert round_record["open_kept"] <= record["places"]
                assert round_record["open_generated"] == round_record["open_kept"] + round_record["open_dropped"]
            seen_answers.update(tuple(answer) for answer in answers)
            lengths.append(max(distances))
        assert lengths == EXPECTED_REACH[case["name"]]
        assert lengths == case["longest_links"] == case["reported_longest_links"]
    assert checked == data["total_answer_instances_checked"] == 2967
    assert data["total_false_answers"] == 0
    assert [p["answer_count"] for p in data["results"][0]["passes"]] == [49, 79, 108, 136]
    assert [p["answer_count"] for p in data["results"][1]["passes"]] == [63, 93, 122, 150]
    return checked


def main() -> None:
    reference = (HERE / "ancestor_query_results.json").read_bytes()
    with tempfile.TemporaryDirectory(prefix="noumenal-demo-") as temp:
        for number in (1, 2):
            output = Path(temp) / f"run-{number}.json"
            subprocess.run(
                [sys.executable, str(HERE / "ancestor_query_demo.py"), "--output", str(output)],
                check=True, capture_output=True, text=True,
            )
            actual = output.read_bytes()
            assert actual == reference, f"Run {number} differs from saved output"
            checked = check(json.loads(actual))
    print(json.dumps({
        "status": "passed",
        "complete_runs": 2,
        "byte_identical_to_saved_output": True,
        "sha256": hashlib.sha256(reference).hexdigest(),
        "answer_instances_per_run": checked,
        "oracle": "Closed-form reachability: 0 <= i < j <= 32; independent of interpreter and BFS",
        "all_five_reach_rows_match": True,
        "false_answers": 0,
        "scope": "Specified finite-round symbolic program only; no LLM or Lean theorem verification",
    }, indent=2))


if __name__ == "__main__":
    main()
