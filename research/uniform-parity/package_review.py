#!/usr/bin/env python3
"""Package the committed supplement without caches or unrelated repository files."""
import argparse
import datetime
import hashlib
import json
from pathlib import Path
import subprocess
import zipfile


def git(*args):
    return subprocess.check_output(["git", *args], cwd=HERE)


HERE = Path(__file__).resolve().parent
PREFIX = "Noumenal_Uniform_Research_Supplement"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", required=True, type=Path)
    args = parser.parse_args()
    repository = Path(git("rev-parse", "--show-toplevel").decode().strip())
    relative = HERE.relative_to(repository).as_posix()
    if git("status", "--porcelain", "--untracked-files=all", "--", str(HERE)).strip():
        raise SystemExit("Commit the reviewed supplement before packaging it.")
    commit = git("rev-parse", "HEAD").decode().strip()
    branch = git("branch", "--show-current").decode().strip()
    stamp = int(git("show", "-s", "--format=%ct", "HEAD").decode())
    date = datetime.datetime.fromtimestamp(stamp, datetime.timezone.utc)
    args.output_dir.mkdir(parents=True, exist_ok=True)
    archive = args.output_dir / "Noumenal_Uniform_Research_Supplement.zip"
    receipt = args.output_dir / "SUPPLEMENT_ARCHIVE.json"
    if archive.exists() or receipt.exists():
        raise SystemExit("Refusing to replace an existing review artifact.")
    paths = git("ls-tree", "-r", "--full-tree", "--name-only", "-z", "HEAD", "--", str(HERE)).split(b"\0")
    files = {}
    for raw in paths:
        if not raw:
            continue
        path = raw.decode()
        name = path.removeprefix(relative + "/")
        if name == path or any(p in {".lake", "__pycache__"} for p in Path(name).parts):
            raise ValueError("Unexpected package path: " + path)
        files[name] = git("show", "HEAD:" + path)
    manifest = {
        "schema_version": 1,
        "kind": "Research supplement source snapshot; deployment identity is recorded separately",
        "source_commit": commit,
        "source_branch": branch,
        "published_rc4_source_commit": "3c51b56924c066da1188bb25447e2a9c73b42a62",
        "files": [{"path": name, "bytes": len(data),
                   "sha256": hashlib.sha256(data).hexdigest()}
                  for name, data in sorted(files.items())],
        "manifest_scope": "All payload files except this generated PACKAGE_INFO.json",
    }
    files["PACKAGE_INFO.json"] = (json.dumps(manifest, indent=2) + "\n").encode()
    with zipfile.ZipFile(archive, "x", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as out:
        for name, data in sorted(files.items()):
            info = zipfile.ZipInfo(PREFIX + "/" + name, date.timetuple()[:6])
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o100644 << 16
            out.writestr(info, data)
    with zipfile.ZipFile(archive) as check:
        if check.testzip() is not None:
            raise ValueError("Archive CRC check failed.")
        for name, data in files.items():
            if check.read(PREFIX + "/" + name) != data:
                raise ValueError("Archive payload differs: " + name)
    record = {
        "archive": archive.name,
        "bytes": archive.stat().st_size,
        "sha256": hashlib.sha256(archive.read_bytes()).hexdigest(),
        "source_commit": commit,
        "source_branch": branch,
        "file_count": len(files),
        "verification": "CRC and every member byte match the committed payload and generated manifest",
        "published_rc4_changed": False,
    }
    receipt.write_text(json.dumps(record, indent=2) + "\n")
    print(json.dumps(record, indent=2))


if __name__ == "__main__":
    main()
