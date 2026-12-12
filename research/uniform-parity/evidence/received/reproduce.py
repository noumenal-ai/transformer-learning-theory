"""Stage and check the exact selected proof project from separately supplied sources."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import tarfile
import time
import zipfile

HERE = Path(__file__).resolve().parent
SOURCE_SHA = "065717835712b38fc2d9b359386bf681509ecfb69f3f314e90e23d348664f538"
RC4_SHA = "d227d96c21326c42bcd2f4041f0e0cc683e7591d8a76d923fed2f82339881b2f"
MATHLIB = "fabf563a7c95a166b8d7b6efca11c8b4dc9d911f"
MODULES = [
    "TLT_Proofs.Bridge.Lipschitz.SoftmaxJacobian",
    "TLT_Proofs.Bridge.Lipschitz.AttentionLipschitzOnBall",
    "HeadDepth.Model", "HeadDepth.Grammar", "HeadDepth.LinearFractional",
    "HeadDepth.ThresholdDegree", "HeadDepth.Symmetric", "HeadDepth.DepthAxis",
    "GaussianMargin", "HeadDepthMarginBridge", "ConstantWidthLookup",
    "UniformScalar", "UniformModel",
]


def sha(path):
    digest = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(4 * 1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def checked_write(path, data, expected):
    actual = hashlib.sha256(data).hexdigest()
    if actual != expected:
        raise ValueError(f"Source hash mismatch for {path.name}: {actual}")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--source-zip", type=Path, required=True)
    ap.add_argument("--rc4-archive", type=Path, required=True)
    ap.add_argument("--destination", type=Path, required=True)
    ap.add_argument("--lean-bin", type=Path)
    ap.add_argument("--stage-only", action="store_true")
    args = ap.parse_args()
    if not args.stage_only and args.lean_bin is None:
        ap.error("--lean-bin is required unless --stage-only is specified")
    for path, expected in [(args.source_zip, SOURCE_SHA), (args.rc4_archive, RC4_SHA)]:
        if sha(path) != expected:
            raise ValueError(f"Archive hash mismatch: {path}")
    destination = args.destination.resolve()
    destination.mkdir(parents=True, exist_ok=False)
    mapping = json.loads((HERE / "formal_environment/source_mapping.json").read_text())
    with zipfile.ZipFile(args.source_zip) as z:
        for item in mapping:
            checked_write(destination / item["path"], z.read(item["archive_path"]), item["sha256"])
    with tarfile.open(args.rc4_archive, "r:gz") as t:
        for module in ["GaussianMargin", "HeadDepthMarginBridge", "ConstantWidthLookup"]:
            receipt = json.loads((HERE / "formal_checks" / f"{module}.latest.json").read_text())
            member = f"evidence/theorem-review/reproducible/proofs/lean431/{module}.lean"
            extracted = t.extractfile(member)
            if extracted is None:
                raise ValueError(f"Missing regular source member: {member}")
            checked_write(destination / f"{module}.lean", extracted.read(), receipt["source_sha256_after"])
    for module in ["UniformScalar", "UniformModel"]:
        receipt = json.loads((HERE / "formal_checks" / f"{module}.latest.json").read_text())
        checked_write(destination / f"{module}.lean",
                      (HERE / "uniform_formal" / f"{module}.lean").read_bytes(),
                      receipt["source_sha256_after"])
    for name in ["lakefile.lean", "lean-toolchain", "lake-manifest.json"]:
        shutil.copyfile(HERE / "formal_environment" / name, destination / name)
    source_hashes = {module: sha(destination / Path(*module.split(".")).with_suffix(".lean")) for module in MODULES}
    status = {"status": "staged; not compiled", "source_archive_sha256": SOURCE_SHA,
              "rc4_archive_sha256": RC4_SHA, "mathlib_revision": MATHLIB,
              "source_hashes": source_hashes, "checks": []}
    status_path = destination / "reproduction_status.json"
    status_path.write_text(json.dumps(status, indent=2) + "\n")
    if args.stage_only:
        print(json.dumps(status, indent=2))
        return
    binary_dir = args.lean_bin.resolve()
    env = os.environ.copy()
    env["PATH"] = str(binary_dir) + os.pathsep + env["PATH"]
    env["MATHLIB_NO_CACHE_ON_UPDATE"] = "1"
    version = subprocess.check_output([str(binary_dir / "lean"), "--version"], text=True).strip()
    if "version 4.31.0," not in version:
        raise ValueError(f"Wrong Lean version: {version}")
    status["lean_version"] = version
    logs = destination / "logs"
    logs.mkdir()

    def run(label, command):
        started = time.monotonic()
        log = logs / (label + ".log")
        with log.open("w") as output:
            result = subprocess.run(command, cwd=destination, env=env,
                                    stdout=output, stderr=subprocess.STDOUT)
        receipt = {"label": label, "command": command, "exit_code": result.returncode,
                   "log": str(log.relative_to(destination)),
                   "seconds": round(time.monotonic() - started, 3)}
        status["checks"].append(receipt)
        status_path.write_text(json.dumps(status, indent=2) + "\n")
        print(json.dumps(receipt), flush=True)
        if result.returncode:
            status["status"] = "failed: " + label
            status_path.write_text(json.dumps(status, indent=2) + "\n")
            print(log.read_text()[-12000:], flush=True)
            raise SystemExit(result.returncode)

    lake = str(binary_dir / "lake")
    run("lake-update", [lake, "update"])
    revision = subprocess.check_output(["git", "-C", str(destination / ".lake/packages/mathlib"),
                                        "rev-parse", "HEAD"], text=True).strip()
    if revision != MATHLIB:
        raise ValueError(f"Wrong Mathlib revision: {revision}")
    imports = set()
    for module in MODULES:
        source = destination / Path(*module.split(".")).with_suffix(".lean")
        imports.update(re.findall(r"^import (Mathlib\.[A-Za-z0-9_.]+)\s*$", source.read_text(), re.M))
    run("public-mathlib-cache", [lake, "exe", "cache", "get", *sorted(imports)])
    for module in MODULES:
        relative = Path(*module.split(".")).with_suffix(".lean")
        output = destination / ".lake/build/lib/lean" / relative.with_suffix(".olean")
        output.parent.mkdir(parents=True, exist_ok=True)
        command = [lake, "env", str(binary_dir / "lean"), "-j2"]
        if module in {"GaussianMargin", "HeadDepthMarginBridge", "ConstantWidthLookup", "UniformScalar", "UniformModel"}:
            command += ["-DwarningAsError=true"]
        command += ["-o", str(output), str(relative)]
        run(module, command)
        if sha(destination / relative) != source_hashes[module]:
            raise ValueError(f"Source changed during check: {module}")
    status["status"] = "all 13 selected modules passed"
    status_path.write_text(json.dumps(status, indent=2) + "\n")
    print(status["status"], flush=True)


if __name__ == "__main__":
    main()
