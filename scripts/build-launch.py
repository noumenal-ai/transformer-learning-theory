#!/usr/bin/env python3
"""Build the launch page locally while preserving the pinned published tree."""
from __future__ import annotations
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import tarfile
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PUBLISHED_REV = 'c91df02f609199f8a1d32637d73771c8b63d4afa'
MARKER = '.noumenal-launch-build'
MARKER_TEXT = 'Owned by scripts/build-launch.py\n'


def git(*args: str) -> str:
    return subprocess.check_output(['git', '-C', str(ROOT), *args], text=True).strip()


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(chunk)
    return digest.hexdigest()


def export_published(destination: Path) -> dict[str, str]:
    """Extract only regular files/directories; never invoke deployment tooling."""
    process = subprocess.Popen(['git', '-C', str(ROOT), 'archive', PUBLISHED_REV], stdout=subprocess.PIPE)
    assert process.stdout is not None
    try:
        with tarfile.open(fileobj=process.stdout, mode='r|') as archive:
            for member in archive:
                path = PurePosixPath(member.name)
                if path.is_absolute() or '..' in path.parts or not (member.isfile() or member.isdir()):
                    raise RuntimeError(f'Unsafe published entry: {member.name}')
                target = destination.joinpath(*path.parts)
                if member.isdir():
                    target.mkdir(parents=True, exist_ok=True)
                else:
                    target.parent.mkdir(parents=True, exist_ok=True)
                    source = archive.extractfile(member)
                    assert source is not None
                    with source, target.open('wb') as output:
                        shutil.copyfileobj(source, output)
    finally:
        process.stdout.close()
    if process.wait() != 0:
        raise RuntimeError('Unable to export the pinned published revision')
    return {p.relative_to(destination).as_posix(): sha256(p)
            for p in sorted(destination.rglob('*')) if p.is_file()}


def copy_input(source: Path, destination: Path) -> None:
    if source.is_symlink():
        raise RuntimeError(f'Symlink not allowed in launch input: {source}')
    if source.is_file():
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, destination)
    elif source.is_dir():
        for child in sorted(source.iterdir()):
            if child.name not in {'__pycache__', '.DS_Store'}:
                copy_input(child, destination / child.name)
    else:
        raise RuntimeError(f'Missing launch input: {source}')


def build(output: Path) -> dict:
    if output.is_symlink():
        raise RuntimeError('Build output must not be a symlink')
    output = output.resolve()
    root = ROOT.resolve()
    if output == root or root.is_relative_to(output):
        raise RuntimeError('Output must not replace the repository or an ancestor')
    if any(output.is_relative_to(root / name) for name in ('launch', 'scripts', '.git')):
        raise RuntimeError('Build output must not replace source input or Git metadata')
    if output.exists():
        marker = output / MARKER
        if (not marker.is_file() or marker.is_symlink()
                or marker.stat().st_size != len(MARKER_TEXT)
                or marker.read_text() != MARKER_TEXT):
            raise RuntimeError(f'Refusing to replace an unowned directory: {output}')
    if not (ROOT / 'launch/site/index.html').is_file():
        raise RuntimeError('Missing launch/site/index.html')
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.launch-stage-', dir=output.parent) as temp:
        stage = Path(temp)
        preserved = export_published(stage)
        shutil.copyfile(stage / 'index.html', stage / 'original-index.html')
        copy_input(ROOT / 'launch/site', stage)
        copy_input(ROOT / 'launch/demo', stage / 'demo')
        copy_input(ROOT / 'launch/evidence', stage / 'evidence')
        copy_input(ROOT / 'launch/source/presentation-and-query.pdf', stage / 'research/presentation-and-query.pdf')
        for name in ('LICENSE', 'CITATION.cff'):
            copy_input(ROOT / name, stage / name)
        for name, digest in preserved.items():
            if name != 'index.html' and (not (stage / name).is_file() or sha256(stage / name) != digest):
                raise RuntimeError(f'Launch input altered a preserved public route: {name}')
        if sha256(stage / 'original-index.html') != preserved['index.html']:
            raise RuntimeError('Original landing-page snapshot changed')
        (stage / MARKER).write_text(MARKER_TEXT)
        manifest = {
            'schema_version': 1,
            'source_commit': git('rev-parse', 'HEAD'),
            'source_dirty': bool(git('status', '--porcelain', '--untracked-files=all')),
            'published_base': PUBLISHED_REV,
            'preserved_file_count': len(preserved) - 1,
            'replaced_routes': ['index.html'],
            'original_landing_route': 'original-index.html',
            'files': {p.relative_to(stage).as_posix(): sha256(p)
                      for p in sorted(stage.rglob('*')) if p.is_file()},
        }
        (stage / 'release-manifest.json').write_text(json.dumps(manifest, indent=2, sort_keys=True) + '\n')
        if output.exists():
            shutil.rmtree(output)
        os.replace(stage, output)
    return manifest


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT / '.launch-build')
    args = parser.parse_args()
    manifest = build(args.output)
    print(json.dumps({'output': str(args.output.resolve()), 'files': len(manifest['files']),
                      'preserved_files': manifest['preserved_file_count'],
                      'published_base': manifest['published_base'],
                      'source_dirty': manifest['source_dirty']}, indent=2))


if __name__ == '__main__':
    main()
