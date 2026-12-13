#!/usr/bin/env python3
"""Verify included sources and freshly check the selected Lean dependency closure."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import sys
import time

HERE = Path(__file__).resolve().parent
MANIFEST = json.loads((HERE / "SOURCE_MANIFEST.json").read_text())
STRICT = {"GaussianMargin", "HeadDepthMarginBridge", "ConstantWidthLookup",
          "UniformScalar", "UniformModel", "AuditUniform", "AuditComparison"}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def module_path(module):
    return Path(*module.split(".")).with_suffix(".lean")


def verify_sources():
    checks = []
    for item in MANIFEST["files"]:
        actual = sha(HERE / item["path"])
        if actual != item["sha256"]:
            raise ValueError("Changed source: " + item["path"])
        checks.append({"path": item["path"], "sha256": actual, "matches": True})
    known = {item["path"] for item in MANIFEST["files"]}
    for key in ("minimal_uniform_modules", "comparison_modules"):
        if key not in MANIFEST:
            continue
        selected = set(MANIFEST[key])
        for name in selected:
            imports = re.findall(r"^import\s+([A-Za-z0-9_.]+)\s*$",
                                 (HERE / module_path(name)).read_text(), re.M)
            for imported in imports:
                if str(module_path(imported)) in known and imported not in selected:
                    raise ValueError("Incomplete dependency closure: " + key)
    return checks


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--comparison", action="store_true",
                        help="Also check the optional 13-module historical/RC4 comparison scope.")
    parser.add_argument("--lean-bin", type=Path, help="Directory containing Lean 4.31.0 lean and lake.")
    parser.add_argument("--cached-packages", type=Path,
                        help="Read-only existing Lake packages cache at the exact pinned revisions.")
    parser.add_argument("--checks-dir", type=Path,
                        help="New output directory for complete logs and receipts; must not exist.")
    parser.add_argument("--verify-only", action="store_true")
    args = parser.parse_args()
    if args.comparison and "comparison_modules" not in MANIFEST:
        parser.error("This standalone export contains only the minimal uniform target.")
    sources = verify_sources()
    if args.verify_only:
        print(json.dumps({"status": "PASS", "source_count": len(sources),
                          "source_manifest_sha256": sha(HERE / "SOURCE_MANIFEST.json"),
                          "minimal_uniform_modules": len(MANIFEST["minimal_uniform_modules"]),
                          "comparison_modules": len(MANIFEST.get("comparison_modules", []))}))
        return
    binary_dir = args.lean_bin
    if binary_dir is None:
        lean = shutil.which("lean")
        if lean is None and shutil.which("elan"):
            lean = subprocess.check_output(["elan", "which", "lean"], cwd=HERE, text=True).strip()
        if not lean:
            raise ValueError("Lean 4.31.0 is required; install via your toolchain manager or pass --lean-bin.")
        binary_dir = Path(lean).resolve().parent
    binary_dir = binary_dir.resolve()
    lean, lake = binary_dir / "lean", binary_dir / "lake"
    version = subprocess.check_output([str(lean), "--version"], text=True).strip()
    if "version 4.31.0," not in version:
        raise ValueError("Wrong Lean version: " + version)
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    default_checks = HERE / MANIFEST.get("checks_directory", "../checks/formal") / stamp
    checks = (args.checks_dir or default_checks).resolve()
    checks.mkdir(parents=True, exist_ok=False)
    objects = HERE / ".lake" / ("fresh-" + checks.name) / "lib/lean"
    objects.mkdir(parents=True, exist_ok=False)
    modules = MANIFEST["comparison_modules" if args.comparison else "minimal_uniform_modules"]
    status = {"schema_version": 1, "status": "running", "started_utc": stamp,
              "scope": "comparison" if args.comparison else "minimal uniform upper theorem",
              "selected_source_modules": modules, "selected_source_count": len(modules),
              "lean_version": version, "lean_binary_sha256": sha(lean),
              "platform": platform.platform(), "machine": platform.machine(),
              "mathlib_revision": MANIFEST["mathlib_revision"], "threads_per_process": 2,
              "process_scheduling": "sequential", "source_checks": sources,
              "source_manifest_sha256": sha(HERE / "SOURCE_MANIFEST.json"),
              "runner_sha256": sha(Path(__file__)), "checks": []}
    env = os.environ.copy()
    env["PATH"] = str(binary_dir) + os.pathsep + env.get("PATH", "")
    env["MATHLIB_NO_CACHE_ON_UPDATE"] = "1"
    env.pop("LEAN_PATH", None)
    env.pop("LEAN_SRC_PATH", None)

    def save():
        (checks / "RESULT.json").write_text(json.dumps(status, indent=2) + "\n")

    def run(label, command, source=None):
        log = checks / (label + ".log")
        start = time.monotonic()
        before = sha(source) if source else None
        with log.open("w") as stream:
            result = subprocess.run(command, cwd=HERE, env=env, stdout=stream, stderr=subprocess.STDOUT)
        # Commands use package-relative outputs and executable basenames in public receipts.
        public_command = [Path(command[0]).name, *command[1:]]
        receipt = {"label": label, "command": public_command, "exit_code": result.returncode,
                   "seconds": round(time.monotonic() - start, 3), "log": log.name,
                   "log_sha256": sha(log)}
        if source:
            receipt.update(source=str(source.relative_to(HERE)), source_sha256_before=before,
                           source_sha256_after=sha(source), source_unchanged=sha(source) == before,
                           strict_warnings=label in STRICT)
        status["checks"].append(receipt)
        save()
        print(json.dumps(receipt), flush=True)
        if result.returncode or (source and sha(source) != before):
            status["status"] = "FAIL: " + label
            save()
            print(log.read_text()[-12000:], flush=True)
            raise SystemExit(result.returncode or 1)
        return receipt

    if args.cached_packages:
        packages = args.cached_packages.resolve()
        status["dependency_mode"] = "existing pinned public dependency cache, read only"
    else:
        packages = HERE / ".lake/packages"
        status["dependency_mode"] = "download pinned public dependencies and Mathlib cache"
        run("lake-update", [str(lake), "update"])
        imports = sorted({name for module in modules for name in re.findall(
            r"^import\s+(Mathlib\.[A-Za-z0-9_.]+)\s*$",
            (HERE / module_path(module)).read_text(), re.M)})
        run("mathlib-cache", [str(lake), "exe", "cache", "get", *imports])
    expected = json.loads((HERE / "lake-manifest.json").read_text())["packages"]
    dependencies = []
    for item in expected:
        package = packages / item["name"]
        revision = subprocess.check_output(["git", "-C", str(package), "rev-parse", "HEAD"], text=True).strip()
        dirty = subprocess.check_output(["git", "-C", str(package), "status", "--porcelain", "--untracked-files=no"], text=True).strip()
        if revision != item["rev"] or dirty:
            raise ValueError("Dependency revision or tracked source mismatch: " + item["name"])
        dependencies.append({"package": item["name"], "revision": revision,
                             "tracked_source_clean": True})
    status["dependencies"] = dependencies
    paths = [objects] + [packages / item["name"] / ".lake/build/lib/lean" for item in expected]
    env["LEAN_PATH"] = os.pathsep.join(str(p) for p in paths)
    status["lean_path_scope"] = "fresh selected outputs, then exact pinned public dependency build roots only"
    for module in [*modules, "AuditUniform", *(["AuditComparison"] if args.comparison else [])]:
        source = HERE / module_path(module)
        output = objects / module_path(module).with_suffix(".olean")
        output.parent.mkdir(parents=True, exist_ok=True)
        command = [str(lean), "-j2"]
        if module in STRICT:
            command.append("-DwarningAsError=true")
        command += ["-o", str(output.relative_to(HERE)), str(source.relative_to(HERE))]
        receipt = run(module, command, source)
        receipt["olean_sha256"] = sha(output)
        receipt["olean_bytes"] = output.stat().st_size
        if "sorryAx" in (checks / receipt["log"]).read_text():
            raise ValueError("Unexpected sorryAx in " + module)
        save()
    status["source_checks_after"] = verify_sources()
    status["status"] = "PASS"
    status["scope_note"] = "Fresh selected theorem modules and audit reports; cached public dependencies, not a whole-library rebuild or IEEE arithmetic proof."
    save()
    print("PASS: " + str(len(modules)) + " exact source modules and audit reports", flush=True)


if __name__ == "__main__":
    main()
