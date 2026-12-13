#!/usr/bin/env python3
"""Build a self-contained six-module source export outside the repository."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")


README = """# Uniform parity: minimal reproducible proof

This standalone package contains the six exact project modules needed for the uniform parity upper theorem, plus an audit module, pinned public dependency configuration and successful local check logs.
It requires no private repository or source archive.
The optional seven-module historical and RC4 comparison extension is not included.

## Reproduce

With Python 3, Git and Lean 4.31.0 installed, run from this directory:

```sh
python3 reproduce.py
```

The command obtains pinned public dependencies and the relevant Mathlib cache, then freshly checks all six modules and `AuditUniform.lean` sequentially with two compiler threads.
New/refinement sources and the audit use warnings as errors.
For an existing complete public dependency cache, use `python3 reproduce.py --cached-packages /path/to/.lake/packages`.
The cache is checked for exact Git revisions and clean tracked source status and is used read-only.
Use `--lean-bin /path/to/lean-4.31.0/bin` if needed.
`python3 reproduce.py --verify-only` checks the included source identities and declared project closure without compiling.
New complete logs and receipts go under `checks/<timestamp>/`; compiled objects stay under ignored `.lake/`.
The optional `--comparison` mode is deliberately unavailable in this minimal export.
Network access and several gigabytes of disk are needed when public dependencies are not cached.

## Exact scope

The six modules are `TLT_Proofs.Bridge.Lipschitz.SoftmaxJacobian`, `TLT_Proofs.Bridge.Lipschitz.AttentionLipschitzOnBall`, `HeadDepth.Model`, `GaussianMargin`, `UniformScalar` and `UniformModel`.
They use Lean 4.31.0 and Mathlib `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`, with all public dependency pins in `lake-manifest.json`.
All six theorem source files preserve their exact supplied bytes.
[SOURCE_MANIFEST.json](SOURCE_MANIFEST.json) records their source revisions, provenance and SHA-256 identities.

`UniformAttention.MatrixModel.witness_represents` proves parity for every length, including zero, and every Boolean input in the exported `HeadDepth.Model`.
`witness_margin` gives exact-real signed score greater than `1/2` at sharpness `β = 1`.
`witness_score` connects the literal matrix execution to the proved scalar formula.
`witness_layers_uniform` gives the same pair of layers at all lengths; the two layers are distinct from each other.
There is one head per layer, seven residual coordinates, two head coordinates, residual addition, a fixed linear readout, and no MLP or layer normalization.

The input is `n` bit tokens followed by a distinguished query token.
The bit embedding is `[bit,0,0,0,0,0,0]` and the query embedding is `[1,1,0,0,0,0,0]`.
At zero-based position `j`, the same positional rule gives `[0,0,(j+1)^2,(j+1)^3,sign(j),0,0]`, with positive sign for odd `j` and negative sign otherwise.
The alternating feature is task-relevant and the polynomial coordinates are unbounded.
Every allowed mask lets the final query attend to all positions, including itself; full and causal masks satisfy this condition.
The layer list is stored top first and executes the bottom layer first.
The theorem is about exact real arithmetic, not floating-point correctness, training, minimal width, historical priority or arbitrary pretrained language models.
The generic scalar table theorem assumes supplied labels are all `+1` or `-1`.

## Successful checks and export identity

[checks/prior-run/RESULT.json](checks/prior-run/RESULT.json) and its complete logs are copied byte-for-byte from the successful local six-module check, with CHECK_SECONDS seconds of compiler time.
[The audit log](checks/prior-run/AuditUniform.log) prints ten uniformity, profile, scalar, matrix, margin, representability and mask-independence declarations plus model definitions.
All ten printed axiom sets are exactly `[propext, Classical.choice, Quot.sound]`.
The receipt preserves the exact executed source inventory, manifest identity and runner hash rather than rewriting them for a later packaging step.
[EXPORT_RECEIPT.json](EXPORT_RECEIPT.json) binds the exact compiled theorem and audit bytes to this export, records the narrower manifest and runner hashes, and verifies every copied successful log.
The export helper validates packaging and source identity without claiming a new Lean compilation.

The successful check used a complete, exact-pinned public dependency cache.
Public-network preparation and refresh previously stalled in the integration environment, so a successful cold-network setup is not claimed.
This does not change the successful fresh compilation of the six included theorem modules.
The compiler and cached public dependencies are part of the checking environment; no rebuild of Lean, Mathlib or the whole historical library is claimed.

[LICENSE](LICENSE) and [CREDITS.md](CREDITS.md) preserve the source license and credit.
"""

CREDITS = """# Source credits and license

The three original modules retain their complete notices: copyright 2026 Dhruv Gupta, Apache 2.0, author Dhruv Gupta.
They are `HeadDepth.Model` and the two imported `TLT_Proofs` modules from revision `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`.
The repository's Apache 2.0 license is reproduced verbatim as `LICENSE`.
`GaussianMargin.lean` is the unchanged RC4 refinement, and the two uniform construction files preserve the received research sources without adding or changing author bylines.
The audit and reproduction helper are integration support, not substitute mathematical results.

`HeadDepth.Model` explicitly credits the one-layer model of Viswanathan, Dimitrov, Rocca and Sirikonda, “Formally Verified Autoresearch for Analyzing the Expressivity of Multi-Head Attention,” arXiv:2610.25341.
The new uniform sources provide the specific fixed-weight witness and its exact-real margin proof.
This attribution does not assert priority for that construction.
The broader supplement discusses the credited one-layer obstruction and closest prior constructions separately.

Every exported theorem file is bound to its unchanged bytes and acquisition record in `SOURCE_MANIFEST.json`.
The original private archive is identified by hash for provenance but is not included or required for reproduction.
This export contains only the three authorized original modules needed for the uniform upper theorem, one prior refinement and two new modules.
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--destination", type=Path, required=True,
                        help="New directory outside the repository; archive it separately if desired.")
    parser.add_argument("--check-run", type=Path,
                        default=HERE.parent / "checks/formal/minimal-export-fresh")
    args = parser.parse_args()
    destination = args.destination.resolve()
    repo = next((p for p in [HERE, *HERE.parents] if (p / ".git").exists()), None)
    if repo and (destination == repo or repo in destination.parents):
        parser.error("The export destination must be outside the repository.")
    if destination.exists():
        parser.error("The export destination already exists.")
    subprocess.run([sys.executable, str(HERE / "reproduce.py"), "--verify-only"], check=True)
    source_manifest = json.loads((HERE / "SOURCE_MANIFEST.json").read_text())
    modules = source_manifest["minimal_uniform_modules"]
    wanted = {str(Path(*m.split(".")).with_suffix(".lean")) for m in modules}
    selected = [e for e in source_manifest["files"] if e["path"] in wanted]
    if len(modules) != 6 or len(selected) != 6:
        raise ValueError("The declared minimal uniform closure must contain exactly six source modules.")
    check_run = args.check_run.resolve()
    checked = json.loads((check_run / "RESULT.json").read_text())
    if checked["status"] != "PASS" or checked["selected_source_modules"] != modules:
        raise ValueError("A successful check of exactly the six selected modules is required.")
    if {e["source"] for e in checked["checks"]} != wanted | {"AuditUniform.lean"}:
        raise ValueError("Unexpected successful-check source inventory.")
    for entry in checked["checks"]:
        if (entry["exit_code"] != 0 or not entry["source_unchanged"] or
                sha(HERE / entry["source"]) != entry["source_sha256_after"] or
                sha(check_run / entry["log"]) != entry["log_sha256"]):
            raise ValueError("Successful check identity mismatch: " + entry["label"])
    destination.mkdir(parents=True)
    for relative in sorted(wanted | {"AuditUniform.lean", "LICENSE", "lean-toolchain",
                                    "lake-manifest.json", "reproduce.py", ".gitignore"}):
        target = destination / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(HERE / relative, target)
    (destination / "lakefile.lean").write_text(
        'import Lake\nopen Lake DSL\npackage noumenalUniform\n'
        'require mathlib from git "https://github.com/leanprover-community/mathlib4.git" @ '
        '"fabf563a7c95a166b8d7b6efca11c8b4dc9d911f"\n'
        'lean_lib TLT_Proofs\nlean_lib HeadDepth\nlean_lib UniformResearch where\n'
        '  roots := #[`GaussianMargin, `UniformScalar, `UniformModel, `AuditUniform]\n')
    manifest = {"schema_version": 1, "lean_toolchain": source_manifest["lean_toolchain"],
                "mathlib_revision": source_manifest["mathlib_revision"], "source_count": 6,
                "minimal_uniform_modules": modules, "checks_directory": "checks",
                "parent_source_manifest_sha256": sha(HERE / "SOURCE_MANIFEST.json"),
                "files": selected}
    write_json(destination / "SOURCE_MANIFEST.json", manifest)
    seconds = f'{sum(e["seconds"] for e in checked["checks"]):.3f}'
    (destination / "README.md").write_text(README.replace("CHECK_SECONDS", seconds))
    (destination / "CREDITS.md").write_text(CREDITS)
    prior = destination / "checks/prior-run"
    prior.mkdir(parents=True)
    for name in ["RESULT.json", *(e["log"] for e in checked["checks"])]:
        shutil.copyfile(check_run / name, prior / name)
    executed_runner = HERE / "reproduce.py"
    if sha(executed_runner) != checked["runner_sha256"]:
        executed_runner = HERE.parent / "checks/formal/executed-reproduce.py"
    if sha(executed_runner) != checked["runner_sha256"]:
        raise ValueError("The exact previously executed reproduction helper is unavailable.")
    shutil.copyfile(executed_runner, prior / "executed-reproduce.py")
    verification = subprocess.run([sys.executable, "reproduce.py", "--verify-only"],
                                  cwd=destination, capture_output=True, text=True, check=True)
    rejection = subprocess.run([sys.executable, "reproduce.py", "--comparison", "--verify-only"],
                               cwd=destination, capture_output=True, text=True)
    if rejection.returncode != 2 or "only the minimal uniform target" not in rejection.stderr:
        raise ValueError("Minimal export did not reject the absent comparison target.")
    for path in [destination / "README.md", destination / "CREDITS.md"]:
        for target in re.findall(r"\]\(([^)]+)\)", path.read_text()):
            if target == "EXPORT_RECEIPT.json":
                continue  # The receipt is written after the completed file inventory.
            if "://" not in target and not (path.parent / target.split("#")[0]).is_file():
                raise ValueError("Broken standalone documentation link: " + target)
    inventory = [{"path": str(p.relative_to(destination)), "bytes": p.stat().st_size,
                  "sha256": sha(p)} for p in sorted(destination.rglob("*")) if p.is_file()]
    receipt = {"schema_version": 1, "status": "PASS", "operation": "source export and packaging validation, no new theorem compilation",
               "project_source_modules": 6, "reporting_modules": 1,
               "parent_manifest_sha256": sha(HERE / "SOURCE_MANIFEST.json"),
               "export_manifest_sha256": sha(destination / "SOURCE_MANIFEST.json"),
               "successful_run_receipt_sha256": sha(prior / "RESULT.json"),
               "historical_check_runner_sha256": checked["runner_sha256"],
               "executed_runner_archived_at": "checks/prior-run/executed-reproduce.py",
               "exported_runner_sha256": sha(destination / "reproduce.py"),
               "builder_sha256": sha(Path(__file__)), "theorem_and_audit_bytes_match_successful_check": True,
               "complete_successful_logs_copied_byte_for_byte": True,
               "manifest_verification": json.loads(verification.stdout),
               "absent_comparison_rejected": True, "standalone_documentation_links_resolve": True,
               "private_archive_runtime_dependency": False, "files_excluding_this_receipt": inventory}
    write_json(destination / "EXPORT_RECEIPT.json", receipt)
    print(json.dumps({"status": "PASS", "destination": str(destination), "files": len(inventory) + 1,
                      "export_receipt_sha256": sha(destination / "EXPORT_RECEIPT.json")}, indent=2))


if __name__ == "__main__":
    main()
