#!/usr/bin/env python3
"""Freeze a local release candidate; publish only via the explicit publish subcommand."""
from __future__ import annotations
import argparse
from datetime import datetime
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import tarfile
import tempfile
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('launch_build', ROOT / 'scripts/build-launch.py')
builder = importlib.util.module_from_spec(spec)
spec.loader.exec_module(builder)


def validate_release_inputs(commit: str) -> None:
    """Require every copied input to match its committed Git blob, including ignored files."""
    input_paths = ('launch/site', 'launch/demo', 'launch/evidence',
                   'launch/source/presentation-and-query.pdf', 'LICENSE', 'CITATION.cff')
    entries = builder.git('ls-tree', '-r', '-z', commit, '--', *input_paths, 'launch/formal-subset', 'research/uniform-parity')
    expected = {}
    for entry in entries.split('\0'):
        if entry:
            metadata, name = entry.split('\t', 1)
            expected[name] = metadata.split()[2]
    formal_inputs = [str(path.relative_to(builder.ROOT)) for path in builder.public_formal_inputs()]
    supplement_inputs = [str(path.relative_to(builder.ROOT)) for path in builder.public_supplement_inputs()]
    for input_path in (*input_paths, *formal_inputs, *supplement_inputs):
        source = builder.ROOT / input_path
        paths = list(source.rglob('*')) if source.is_dir() else [source]
        for path in paths:
            relative = path.relative_to(builder.ROOT)
            if any(part in {'__pycache__', '.DS_Store'} for part in relative.parts):
                continue
            if path.is_symlink():
                raise RuntimeError(f'Symlink is not a release input: {relative}')
            if path.is_file():
                name = relative.as_posix()
                actual = builder.git('hash-object', str(path))
                if name not in expected or actual != expected[name]:
                    raise RuntimeError(f'Input does not match committed source: {name}')


def prepare(output: Path) -> dict:
    if builder.git('status', '--porcelain', '--untracked-files=all'):
        raise RuntimeError('Commit the reviewed source first; release preparation refuses a dirty checkout')
    commit = builder.git('rev-parse', 'HEAD')
    validate_release_inputs(commit)
    destination = output.resolve() / commit[:12]
    if destination.exists() or destination.is_symlink():
        raise RuntimeError(f'Candidate already exists; refusing to overwrite: {destination}')
    epoch = int(builder.git('show', '-s', '--format=%ct', commit))
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.candidate-', dir=destination.parent) as temp:
        stage = Path(temp)
        tree = stage / 'site'
        manifest = builder.build(tree)
        if manifest['source_dirty'] or builder.git('rev-parse', 'HEAD') != commit or builder.git('status', '--porcelain', '--untracked-files=all'):
            raise RuntimeError('Source changed while preparing the candidate')
        validate_release_inputs(commit)
        archive_path = stage / 'site.tar.gz'
        with archive_path.open('wb') as raw, gzip.GzipFile(filename='', mode='wb', fileobj=raw, mtime=0) as zipped:
            with tarfile.open(fileobj=zipped, mode='w|') as archive:
                for path in sorted(tree.rglob('*')):
                    if not path.is_file():
                        continue
                    info = archive.gettarinfo(str(path), arcname=path.relative_to(tree).as_posix())
                    info.uid = info.gid = 0
                    info.uname = info.gname = ''
                    info.mtime = epoch
                    info.mode = 0o644
                    with path.open('rb') as stream:
                        archive.addfile(info, stream)
        digest = builder.sha256(archive_path)
        record = {'source_commit': commit, 'published_base': builder.PUBLISHED_REV,
                  'deployment_base': builder.DEPLOYMENT_BASE,
                  'production': manifest['production'],
                  'archive': 'site.tar.gz', 'archive_sha256': digest,
                  'file_count': len(manifest['files']) + 1,
                  'status': 'Prepared locally; not published'}
        (stage / 'candidate.json').write_text(json.dumps(record, indent=2) + '\n')
        shutil.copyfile(tree / 'release-manifest.json', stage / 'release-manifest.json')
        (stage / 'SHA256SUMS').write_text(f'{digest}  site.tar.gz\n')
        shutil.rmtree(tree)
        stage.rename(destination)
    print(f'Candidate: {destination}')
    print(f'Review archive SHA-256: {digest}')
    print('No repository, remote branch, or hosting settings were changed.')
    return record


def extract_verified(archive_path: Path, destination: Path) -> dict:
    names = set()
    with tarfile.open(archive_path, 'r:gz') as archive:
        for member in archive:
            path = PurePosixPath(member.name)
            if (path.is_absolute() or '..' in path.parts or path.as_posix() != member.name
                    or any(part.lower() == '.git' for part in path.parts)
                    or not member.isfile() or member.name in names):
                raise RuntimeError(f'Unsafe candidate entry: {member.name}')
            names.add(member.name)
            target = destination.joinpath(*path.parts)
            target.parent.mkdir(parents=True, exist_ok=True)
            source = archive.extractfile(member)
            assert source is not None
            with source, target.open('wb') as stream:
                shutil.copyfileobj(source, stream)
    manifest = json.loads((destination / 'release-manifest.json').read_text())
    if type(manifest.get('schema_version')) is not int or manifest['schema_version'] != 1:
        raise RuntimeError('Unsupported candidate manifest schema')
    commit = manifest.get('source_commit')
    if not isinstance(commit, str) or not re.fullmatch(r'[a-f0-9]{40}', commit):
        raise RuntimeError('Candidate source commit must be a full Git commit ID')
    try:
        if builder.git('cat-file', '-t', commit) != 'commit':
            raise RuntimeError('Candidate source commit does not identify a commit')
    except subprocess.CalledProcessError as error:
        raise RuntimeError('Candidate source commit is not available in this repository') from error
    files = manifest.get('files')
    if not isinstance(files, dict) or any(not isinstance(value, str) or not re.fullmatch(r'[a-f0-9]{64}', value) for value in files.values()):
        raise RuntimeError('Candidate file checksums are invalid')
    if names != set(files) | {'release-manifest.json'}:
        raise RuntimeError('Candidate file inventory does not match its manifest')
    for name, digest in manifest['files'].items():
        if builder.sha256(destination / name) != digest:
            raise RuntimeError(f'Candidate checksum mismatch: {name}')
    if manifest.get('source_dirty') is not False or manifest.get('published_base') != builder.PUBLISHED_REV:
        raise RuntimeError('Candidate is not a clean release against the audited published base')
    if manifest.get('deployment_base') != builder.DEPLOYMENT_BASE:
        raise RuntimeError('Candidate does not name the audited current deployment base')
    return manifest


def validate_publication_date(manifest: dict, today: str | None = None) -> None:
    india_date = today or datetime.now(ZoneInfo('Asia/Kolkata')).date().isoformat()
    if manifest.get('production', {}).get('release_date') != india_date:
        raise RuntimeError('India publication date changed; update the source date and freeze a new candidate')


def publish(candidate: Path, remote: str, reviewed_sha256: str) -> None:
    """An explicit, separately authorized publication action. Never called by prepare."""
    if not re.fullmatch(r'https://github\.com/noumenal-ai/[A-Za-z0-9_.-]+(?:\.git)?', remote):
        raise RuntimeError('Destination must be an explicit HTTPS repository URL in noumenal-ai')
    if not re.fullmatch(r'[a-f0-9]{64}', reviewed_sha256):
        raise RuntimeError('Supply the exact reviewed archive SHA-256')
    archive_path = candidate.resolve() / 'site.tar.gz'
    with tempfile.TemporaryDirectory(prefix='noumenal-publish-') as temp:
        temp_root = Path(temp)
        frozen_archive = temp_root / 'site.tar.gz'
        shutil.copyfile(archive_path, frozen_archive)
        if builder.sha256(frozen_archive) != reviewed_sha256:
            raise RuntimeError('Archive differs from the reviewed SHA-256; publication refused')
        unpacked = temp_root / 'unpacked'
        unpacked.mkdir()
        manifest = extract_verified(frozen_archive, unpacked)
        validate_publication_date(manifest)
        # Read destination before creating the local commit. A changed branch requires a new review.
        remote_ref = subprocess.check_output(['git', 'ls-remote', remote, 'refs/heads/gh-pages'], text=True).strip()
        if not remote_ref or remote_ref.split()[0] != builder.DEPLOYMENT_BASE:
            raise RuntimeError('Destination gh-pages differs from the preserved base; rebuild and review before publication')
        checkout = temp_root / 'pages'
        subprocess.run(['git', 'clone', '--quiet', '--no-hardlinks', '--no-checkout', str(ROOT), str(checkout)], check=True)
        subprocess.run(['git', '-C', str(checkout), 'checkout', '--quiet', '--detach', builder.DEPLOYMENT_BASE], check=True)
        for child in checkout.iterdir():
            if child.name == '.git':
                continue
            shutil.rmtree(child) if child.is_dir() else child.unlink()
        shutil.copytree(unpacked, checkout, dirs_exist_ok=True)
        subprocess.run(['git', '-C', str(checkout), 'add', '-A'], check=True)
        subprocess.run(['git', '-C', str(checkout), 'commit', '-m', f"feat(launch): publish reviewed candidate {manifest['source_commit'][:12]}"], check=True)
        deployment_commit = subprocess.check_output(['git', '-C', str(checkout), 'rev-parse', 'HEAD'], text=True).strip()
        print(f'Deployment commit before push: {deployment_commit}', flush=True)
        print(f'Reviewed archive SHA-256: {reviewed_sha256}', flush=True)
        validate_publication_date(manifest)
        try:
            subprocess.run(['git', '-C', str(checkout), 'push', remote, 'HEAD:refs/heads/gh-pages'], check=True)
        except subprocess.CalledProcessError as error:
            raise RuntimeError(f'Push did not report success. Before retrying, read remote gh-pages and compare it with {deployment_commit}; no automatic rollback was attempted.') from error
    print('Reviewed candidate pushed without force. Verify GitHub Pages build and public routes separately.')


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest='command', required=True)
    local = commands.add_parser('prepare', help='Freeze committed source locally; no network or publication')
    local.add_argument('--output-dir', type=Path, default=ROOT / '.launch-release')
    public = commands.add_parser('publish', help='Explicit remote write of a previously reviewed candidate')
    public.add_argument('--candidate', type=Path, required=True)
    public.add_argument('--remote', required=True)
    public.add_argument('--reviewed-sha256', required=True)
    args = parser.parse_args()
    try:
        if args.command == 'prepare':
            prepare(args.output_dir)
        else:
            publish(args.candidate, args.remote, args.reviewed_sha256)
    except (RuntimeError, subprocess.CalledProcessError) as error:
        parser.exit(1, f'{error}\n')


if __name__ == '__main__':
    main()
