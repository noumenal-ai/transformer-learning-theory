#!/usr/bin/env python3
"""Derive the browser's compact replay data from the complete saved trace."""

import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
raw = (HERE / "ancestor_query_results.json").read_bytes()
data = json.loads(raw)
summary = {key: data[key] for key in (
    "provenance", "configuration", "original_small_example_descendants",
    "verification", "all_reported_tables_match", "total_false_answers",
    "total_answer_instances_checked", "qualitative_discrepancy",
)}
summary["results"] = [
    {
        **{key: value for key, value in case.items() if key != "passes"},
        "passes": [
            {key: value for key, value in record.items() if key != "answers_in_discovery_order"}
            for record in case["passes"]
        ],
    }
    for case in data["results"]
]
summary["source_results_sha256"] = hashlib.sha256(raw).hexdigest()
(HERE / "summary.json").write_text(json.dumps(summary, indent=2, sort_keys=True) + "\n")
