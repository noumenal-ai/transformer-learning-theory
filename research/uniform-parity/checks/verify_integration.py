#!/usr/bin/env python3
"""Verify preserved inputs and final integration receipts without rerunning experiments."""
import hashlib
import json
from pathlib import Path
import re
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read(path):
    return json.loads((ROOT / path).read_text())


def main():
    checks = []
    archive = ROOT / "evidence/Noumenal_Research_Package.zip"
    assert sha(archive) == "ce943aa35ab0d2423aaf4540330b6a4753c1ac42315670b24b731029f2b8ec6e"
    with zipfile.ZipFile(archive) as original:
        assert original.testzip() is None
        members = [m for m in original.infolist() if not m.is_dir()]
        assert len(members) == 93
        for member in members:
            assert (ROOT / "evidence/received" / member.filename).read_bytes() == original.read(member)
    for item in read("evidence/received/PACKAGE_MANIFEST.json")["files"]:
        path = ROOT / "evidence/received" / item["path"]
        assert sha(path) == item["sha256"] and path.stat().st_size == item["bytes"]
    checks.append("Original ZIP and all 93 received files are byte-identical; 92 manifest entries match.")
    sources = read("proof/SOURCE_MANIFEST.json")
    assert len(sources["files"]) == 13
    for item in sources["files"]:
        assert sha(ROOT / "proof" / item["path"]) == item["sha256"]
    checks.append("All thirteen exported theorem source hashes match their provenance manifest.")
    run_records = []
    for name, count in [("local-minimal-final-20261213", 6), ("local-comparison-final-20261212", 13),
                        ("minimal-export-fresh", 6)]:
        folder = ROOT / "checks/formal" / name
        result = json.loads((folder / "RESULT.json").read_text())
        assert result["status"] == "PASS" and result["selected_source_count"] == count
        for check in result["checks"]:
            assert check["exit_code"] == 0
            assert sha(folder / check["log"]) == check["log_sha256"]
            if "source" in check:
                assert check["source_unchanged"]
                assert sha(ROOT / "proof" / check["source"]) == check["source_sha256_after"]
        run_records.append({"path": str((folder / "RESULT.json").relative_to(ROOT)),
                            "sha256": sha(folder / "RESULT.json")})
    axioms = read("checks/formal/INTEGRITY_REVIEW.json")["axioms"]
    assert len(axioms) == 17
    assert all(v == ["propext", "Classical.choice", "Quot.sound"] for v in axioms.values())
    checks.append("The two integration targets and standalone export receipts/logs match; seventeen axiom sets are standard.")
    for name in ["numerical/validation.json", "demo/engine-results.json", "demo/browser-results.json"]:
        receipt = read("checks/" + name)
        assert receipt["status"].lower() in {"pass", "passed"}, name
    for item in read("checks/demo/review-identities.json")["files"]:
        assert sha(ROOT / item["path"]) == item["sha256"], item["path"]
    checks.append("Numerical consistency, finite browser engine and final browser UI receipts report success.")
    authored = [ROOT / "README.md", ROOT / "CHECKPOINT.md", *sorted((ROOT / "docs").glob("*.md"))]
    link_count = 0
    for path in authored:
        content = path.read_text()
        assert "\u2014" not in content, path
        for link in re.findall(r"\]\(([^)]+)\)", content):
            if "://" in link or link.startswith("#"):
                continue
            assert (path.parent / link.split("#")[0]).exists(), (path, link)
            link_count += 1
    checks.append(f"All {link_count} local links in the six authored index/scope/contribution/checkpoint documents resolve.")
    output = {"schema_version": 1, "status": "PASS", "checks": checks,
              "formal_receipts": run_records,
              "scope": "Artifact preservation and consistency; no additional theorem or numerical forward run."}
    (ROOT / "checks/INTEGRATION_RESULT.json").write_text(json.dumps(output, indent=2) + "\n")
    print(json.dumps(output, indent=2))


if __name__ == "__main__":
    main()
