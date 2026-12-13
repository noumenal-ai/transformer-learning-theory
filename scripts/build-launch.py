#!/usr/bin/env python3
"""Build the launch page locally while preserving the pinned published tree."""
from __future__ import annotations
import argparse
from datetime import date
import hashlib
import gzip
from html import escape
import json
import os
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import tarfile
import tempfile
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
PUBLISHED_REV = 'c91df02f609199f8a1d32637d73771c8b63d4afa'
DEPLOYMENT_BASE = 'e8a89621f94c3e7a2566d67c0960a96603b7c7f3'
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


def production_config() -> dict[str, str]:
    config = json.loads((ROOT / 'launch/site/release-config.json').read_text())
    if not isinstance(config, dict) or set(config) != {'public_base_url', 'release_date'}:
        raise RuntimeError('Release configuration requires public_base_url and release_date')
    base = config['public_base_url']
    if not isinstance(base, str):
        raise RuntimeError('Production base must be an absolute HTTPS directory URL')
    url = urlsplit(base)
    if (url.scheme != 'https' or not url.hostname or url.username or url.password
            or url.query or url.fragment or not base.endswith('/')
            or '..' in url.path.split('/') or any(c.isspace() for c in base)):
        raise RuntimeError('Production base must be an absolute HTTPS directory URL')
    try:
        release_date = date.fromisoformat(config['release_date'])
        if release_date.isoformat() != config['release_date']:
            raise ValueError('Noncanonical date')
    except (TypeError, ValueError) as error:
        raise RuntimeError('Release date must use YYYY-MM-DD') from error
    return config


def render_production_page(page: Path, config: dict[str, str]) -> None:
    release_date = date.fromisoformat(config['release_date'])
    replacements = {
        '{{PUBLIC_BASE_URL}}': config['public_base_url'],
        '{{SOCIAL_IMAGE_URL}}': config['public_base_url'] + 'social-preview.png',
        '{{RELEASE_DATE}}': f'{release_date.day} {release_date:%B %Y}'.upper(),
    }
    html = page.read_text()
    for token, value in replacements.items():
        html = html.replace(token, escape(value, quote=True))
    if '{{' in html or '}}' in html:
        raise RuntimeError('Unresolved launch-page template value')
    page.write_text(html)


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


def public_formal_inputs() -> list[Path]:
    """Allowlist proof sources and package metadata; never export build caches or Git data."""
    base = ROOT / 'launch/formal-subset'
    if base.is_symlink():
        raise RuntimeError('Formal source directory must not be a symlink')
    if not base.exists():
        return []
    metadata = {'README.md', 'SOURCE_MAP.json', 'lean-toolchain', 'lake-manifest.json',
                'LICENSE', 'CITATION.cff', '.gitignore'}
    result = []
    for directory, directories, filenames in os.walk(base):
        directories[:] = sorted(name for name in directories if name not in {'.lake', '.git', '__pycache__'})
        for name in directories:
            if (Path(directory) / name).is_symlink():
                raise RuntimeError(f'Symlink not allowed in formal source: {name}')
        for name in sorted(filenames):
            path = Path(directory) / name
            relative = path.relative_to(base)
            if path.suffix == '.lean' or (len(relative.parts) == 1 and path.name in metadata):
                if path.is_symlink():
                    raise RuntimeError(f'Symlink not allowed in formal source: {relative}')
                if path.is_file():
                    result.append(path)
    return result


def public_supplement_inputs() -> list[Path]:
    """Export the reviewable source inventory, excluding ignored caches and local outputs."""
    prefix = 'research/uniform-parity'
    names = git('ls-files', '-z', '--cached', '--others', '--exclude-standard', '--', prefix)
    result = []
    for name in sorted(set(names.split('\0')) - {''}):
        path = ROOT / name
        relative = path.relative_to(ROOT / prefix)
        if any(part in {'.git', '.lake', '__pycache__', '.DS_Store'} for part in relative.parts):
            raise RuntimeError(f'Cache or metadata cannot be a supplement input: {relative}')
        if path.is_symlink() or any(p.is_symlink() for p in path.parents if p != ROOT and p.is_relative_to(ROOT)):
            raise RuntimeError(f'Symlink cannot be a supplement input: {relative}')
        if not path.is_file():
            raise RuntimeError(f'Missing supplement input: {relative}')
        result.append(path)
    return result


def verify_deployment_preservation(stage: Path) -> int:
    """Keep every existing deployment blob except the explicit current-page metadata edits."""
    replacements = {'index.html', 'release-config.json', 'release-manifest.json'}
    count = 0
    for entry in git('ls-tree', '-r', '-z', DEPLOYMENT_BASE).split('\0'):
        if not entry:
            continue
        metadata, name = entry.split('\t', 1)
        mode, kind, blob = metadata.split()
        if kind != 'blob' or mode not in {'100644', '100755'}:
            raise RuntimeError(f'Unexpected deployment entry: {name}')
        if name in replacements:
            continue
        path = stage / name
        data = path.read_bytes() if path.is_file() else None
        actual = hashlib.sha1(f'blob {len(data)}\0'.encode() + data).hexdigest() if data is not None else None
        if actual != blob:
            raise RuntimeError(f'Build altered an existing deployment route: {name}')
        count += 1
    return count


def build(output: Path) -> dict:
    if output.is_symlink():
        raise RuntimeError('Build output must not be a symlink')
    output = output.resolve()
    root = ROOT.resolve()
    if output == root or root.is_relative_to(output):
        raise RuntimeError('Output must not replace the repository or an ancestor')
    if any(output.is_relative_to(root / name) for name in ('launch', 'scripts', 'research', '.git')):
        raise RuntimeError('Build output must not replace source input or Git metadata')
    if output.exists():
        marker = output / MARKER
        if (not marker.is_file() or marker.is_symlink()
                or marker.stat().st_size != len(MARKER_TEXT)
                or marker.read_text() != MARKER_TEXT):
            raise RuntimeError(f'Refusing to replace an unowned directory: {output}')
    if not (ROOT / 'launch/site/index.html').is_file():
        raise RuntimeError('Missing launch/site/index.html')
    config = production_config()
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.launch-stage-', dir=output.parent) as temp:
        stage = Path(temp)
        preserved = export_published(stage)
        shutil.copyfile(stage / 'index.html', stage / 'original-index.html')
        copy_input(ROOT / 'launch/site', stage)
        render_production_page(stage / 'index.html', config)
        copy_input(ROOT / 'launch/demo', stage / 'demo')
        copy_input(ROOT / 'launch/evidence', stage / 'evidence')
        for source in public_supplement_inputs():
            copy_input(source, stage / 'uniform-parity' / source.relative_to(ROOT / 'research/uniform-parity'))
        formal_sources = public_formal_inputs()
        for formal_source in formal_sources:
            copy_input(formal_source, stage / 'formal-subset' / formal_source.relative_to(ROOT / 'launch/formal-subset'))
        if formal_sources:
            with (stage / 'formal-subset.tar.gz').open('wb') as raw:
                with gzip.GzipFile(filename='', mode='wb', fileobj=raw, mtime=0) as zipped:
                    with tarfile.open(fileobj=zipped, mode='w|') as archive:
                        for source in formal_sources:
                            relative = source.relative_to(ROOT / 'launch/formal-subset')
                            exported = stage / 'formal-subset' / relative
                            info = archive.gettarinfo(str(exported), arcname='formal-subset/' + relative.as_posix())
                            info.uid = info.gid = 0
                            info.uname = info.gname = ''
                            info.mtime = 0
                            info.mode = 0o644
                            with exported.open('rb') as stream:
                                archive.addfile(info, stream)
        copy_input(ROOT / 'launch/source/presentation-and-query.pdf', stage / 'research/presentation-and-query.pdf')
        for name in ('LICENSE', 'CITATION.cff'):
            copy_input(ROOT / name, stage / name)
        for name, digest in preserved.items():
            if name != 'index.html' and (not (stage / name).is_file() or sha256(stage / name) != digest):
                raise RuntimeError(f'Launch input altered a preserved public route: {name}')
        if sha256(stage / 'original-index.html') != preserved['index.html']:
            raise RuntimeError('Original landing-page snapshot changed')
        (stage / MARKER).write_text(MARKER_TEXT)
        deployment_preserved_count = verify_deployment_preservation(stage)
        manifest = {
            'schema_version': 1,
            'source_commit': git('rev-parse', 'HEAD'),
            'source_dirty': bool(git('status', '--porcelain', '--untracked-files=all')),
            'production': config,
            'published_base': PUBLISHED_REV,
            'deployment_base': DEPLOYMENT_BASE,
            'deployment_preserved_file_count': deployment_preserved_count,
            'deployment_replaced_routes': ['index.html', 'release-config.json', 'release-manifest.json'],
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
