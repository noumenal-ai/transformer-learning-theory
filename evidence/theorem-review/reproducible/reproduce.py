#!/usr/bin/env python3
"""Bounded reproduction of selected recovered sources and separate review artifacts.

No toolchain installation, paid service, full-repository build, or publication.
The prepare stage uses only the standard library and makes no network requests.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import time
import zipfile

HERE = Path(__file__).resolve().parent
ARCHIVE_SHA256 = '065717835712b38fc2d9b359386bf681509ecfb69f3f314e90e23d348664f538'
VERSIONS = {'lean431': '4.31.0', 'lean429': '4.29.0'}
PROOFS431 = ['GaussianMargin', 'HeadDepthMarginBridge', 'ConstantWidthLookup', 'MixedExchange']
AUDITS431 = ['AuditHeadDepth', 'AuditExchange', 'AuditModelStore']
PAYLOADS = ([f'proofs/lean431/{name}.lean' for name in PROOFS431]
            + [f'audits/lean431/{name}.lean' for name in AUDITS431]
            + ['audits/lean429/HistoricalAudit.lean',
               'experiments/gaussian_lookup_diagnostics.py',
               'experiments/check_one_gaussian_failure_portable.py'])


def fail(message):
    raise RuntimeError(message)


def sha256(path):
    digest = hashlib.sha256()
    with Path(path).open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(block)
    return digest.hexdigest()


def load_json(path):
    return json.loads(Path(path).read_text())


def save_json(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, indent=2, sort_keys=True) + '\n')


def relative_path(text):
    path = PurePosixPath(text)
    if not text or '\\' in text or path.is_absolute() or '..' in path.parts:
        fail(f'Unsafe relative path: {text!r}')
    if str(path) != text or '.' in path.parts:
        fail(f'Noncanonical relative path: {text!r}')
    return Path(*path.parts)


def checked_file(path, expected):
    path = Path(path)
    if path.is_symlink() or not path.is_file() or sha256(path) != expected:
        fail(f'Missing, linked, or changed file: {path}')


def inputs():
    plan = load_json(HERE / 'metadata/reproduction_plan.json')
    if plan['archive_sha256'] != ARCHIVE_SHA256:
        fail('Reproduction plan has an unexpected archive identity.')
    maps = {}
    for name, count in [('lean431', 233), ('lean429', 12)]:
        mapping_path = HERE / 'metadata' / plan[name]['mapping_file']
        checked_file(mapping_path, plan[name]['mapping_sha256'])
        mapping = load_json(mapping_path)
        rows = mapping if isinstance(mapping, list) else mapping['files']
        if len(rows) != count:
            fail(f'Unexpected source count for {name}.')
        modules = {row['module']: row for row in rows}
        if len(modules) != count or len({row['path'] for row in rows}) != count:
            fail(f'Duplicate source identity in {name}.')
        for row in rows:
            relative_path(row['path'])
            if not re.fullmatch(r'[A-Za-z_][A-Za-z_0-9]*(\.[A-Za-z_][A-Za-z_0-9]*)*', row['module']):
                fail(f'Invalid module name: {row["module"]}')
            if not re.fullmatch('[0-9a-f]{64}', row['sha256']):
                fail('Invalid source hash.')
        order = plan[name]['topological_order']
        if len(order) != len(set(order)) or not set(order) <= modules.keys():
            fail(f'Invalid module order for {name}.')
        if set(plan[name]['dependencies']) != set(order):
            fail(f'Invalid dependency graph for {name}.')
        for module in plan[name]['external_imports']:
            if not re.fullmatch(r'[A-Za-z_][A-Za-z_0-9]*(\.[A-Za-z_][A-Za-z_0-9]*)*', module):
                fail(f'Invalid external import: {module}')
        visited = set()
        for module in order:
            if not set(plan[name]['dependencies'][module]) <= visited:
                fail(f'Non-topological module order at {module}.')
            visited.add(module)
        for filename, expected in plan[name]['config_sha256'].items():
            checked_file(HERE / 'config' / name / relative_path(filename), expected)
        maps[name] = rows
    return plan, maps


def prepare(args, plan, maps):
    if args.sources is None:
        fail('prepare requires --sources /path/Next_Theorem_Sources.zip')
    if args.work.exists():
        fail(f'Refusing to overwrite existing work directory: {args.work}')
    if sha256(args.sources) != ARCHIVE_SHA256:
        fail('Source ZIP SHA-256 mismatch; nothing was extracted.')
    args.work.parent.mkdir(parents=True, exist_ok=True)
    staging = Path(tempfile.mkdtemp(prefix=args.work.name + '.prepare-', dir=args.work.parent))
    try:
        with zipfile.ZipFile(args.sources) as archive:
            members = archive.infolist()
            names = [member.filename for member in members]
            if len(names) != len(set(names)):
                fail('Duplicate archive members are not accepted.')
            for name, rows in maps.items():
                project = staging / name
                project.mkdir()
                for row in rows:
                    member_name = plan[name]['archive_prefix'] + row['path']
                    info = archive.getinfo(member_name)
                    mode = (info.external_attr >> 16) & 0xFFFF
                    if info.is_dir() or stat.S_ISLNK(mode):
                        fail(f'Expected regular source member: {member_name}')
                    data = archive.read(info)
                    if hashlib.sha256(data).hexdigest() != row['sha256']:
                        fail(f'Original source hash mismatch: {member_name}')
                    target = project / relative_path(row['path'])
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(data)
                for filename in plan[name]['config_sha256']:
                    shutil.copyfile(HERE / 'config' / name / filename, project / filename)
        save_json(staging / 'preparation.json', {
            'status': 'PASS', 'archive_sha256': ARCHIVE_SHA256,
            'plan_sha256': sha256(HERE / 'metadata/reproduction_plan.json'),
            'source_counts': {name: len(rows) for name, rows in maps.items()},
            'scope': 'Selected unchanged original sources only; no proof execution.'})
        staging.rename(args.work)
    except BaseException:
        shutil.rmtree(staging)
        raise
    print(f'Prepared 233 Lean 4.31 and 12 Lean 4.29 original files in {args.work}')


def verify_prepared(work, plan, maps, name):
    record = load_json(work / 'preparation.json')
    if (record.get('status') != 'PASS' or record.get('archive_sha256') != ARCHIVE_SHA256
            or record.get('plan_sha256') != sha256(HERE / 'metadata/reproduction_plan.json')):
        fail('Work directory does not match this preparation plan.')
    project = work / name
    for row in maps[name]:
        checked_file(project / row['path'], row['sha256'])
    # Lake may rewrite JSON formatting; semantic dependency pins are checked below.
    for filename in ['lakefile.lean', 'lean-toolchain']:
        checked_file(project / filename, plan[name]['config_sha256'][filename])
    return project


def verify_payload(paths):
    manifest = load_json(HERE / 'payload_manifest.json')
    if set(manifest) != set(PAYLOADS):
        fail(f'payload_manifest.json must enumerate the exact {len(PAYLOADS)} required payload files.')
    for name in paths:
        expected = manifest[name]
        if not isinstance(expected, str) or not re.fullmatch('[0-9a-f]{64}', expected):
            fail(f'Invalid payload digest: {name}')
        checked_file(HERE / relative_path(name), expected)
    return manifest


def command_output(command, cwd, env):
    result = subprocess.run(command, cwd=cwd, env=env, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=60)
    if result.returncode:
        fail(f'Command failed: {command!r}\n{result.stderr[-2000:]}')
    return result.stdout.strip()


def run_logged(command, cwd, env, log, timeout):
    log = Path(log)
    log.parent.mkdir(parents=True, exist_ok=True)
    print(f'Running {log.stem}; log: {log}', flush=True)
    start = time.monotonic()
    with log.open('w') as stream:
        process = subprocess.Popen(command, cwd=cwd, env=env, text=True,
                                   stdout=stream, stderr=subprocess.STDOUT,
                                   start_new_session=(os.name == 'posix'))
        try:
            code = process.wait(timeout=timeout)
        except (subprocess.TimeoutExpired, KeyboardInterrupt):
            if os.name == 'posix':
                os.killpg(process.pid, signal.SIGTERM)
            else:
                process.terminate()
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                if os.name == 'posix':
                    os.killpg(process.pid, signal.SIGKILL)
                else:
                    process.kill()
                process.wait()
            save_json(log.with_suffix('.json'), {'status': 'INTERRUPTED', 'command': command})
            raise
    record = {'command': command, 'exit_code': code,
              'elapsed_seconds': round(time.monotonic() - start, 3)}
    save_json(log.with_suffix('.json'), record)
    if code:
        fail(f'Command failed with exit code {code}; see {log}')
    if 'sorryAx' in log.read_text(errors='replace'):
        fail(f'An axiom report contains sorryAx; see {log}')
    return record


def toolchain(args, name, project):
    version = VERSIONS[name]
    supplied = args.bin431 if name == 'lean431' else args.bin429
    if supplied is None:
        elan_root = Path(os.environ.get('ELAN_HOME', str(Path.home() / '.elan')))
        supplied = elan_root / 'toolchains' / f'leanprover--lean4---v{version}' / 'bin'
    directory = supplied.expanduser().resolve()
    suffix = '.exe' if os.name == 'nt' else ''
    lean, lake = directory / ('lean' + suffix), directory / ('lake' + suffix)
    for executable in [lean, lake]:
        if not executable.is_file() or executable.resolve().stem == 'elan':
            fail(f'Provide an already installed real toolchain with --bin{name[-3:]}: {directory}')
    if not (lean.resolve().parent.parent / 'lib/lean/Init.olean').is_file():
        fail('The supplied bin directory is not a complete installed Lean distribution; '
             'elan shim directories are not accepted.')
    # Never invoke an elan dispatcher or installer. Existing installed binaries only.
    env = os.environ.copy()
    env.pop('LEAN_PATH', None)
    env.pop('LEAN_SRC_PATH', None)
    env['PATH'] = str(directory) + os.pathsep + env.get('PATH', '')
    env['MATHLIB_NO_CACHE_ON_UPDATE'] = '1'
    env['LEAN_NUM_THREADS'] = '2'
    lean_version = command_output([str(lean), '--version'], project, env)
    lake_version = command_output([str(lake), '--version'], project, env)
    if not re.search(r'\bversion ' + re.escape(version) + r'[,)]', lean_version):
        fail(f'Wrong Lean version: {lean_version}')
    if f'Lean version {version})' not in lake_version:
        fail(f'Wrong Lake/Lean pairing: {lake_version}')
    return lean, lake, env, {'lean': lean_version, 'lake': lake_version}


def dependency_identity(project, name, env):
    expected = load_json(HERE / 'config' / name / 'lake-manifest.json')
    actual = load_json(project / 'lake-manifest.json')
    keys = ['name', 'type', 'url', 'rev', 'subDir']
    def pins(manifest):
        return {entry['name']: {key: entry.get(key) for key in keys}
                for entry in manifest['packages']}
    if len(actual['packages']) != len(pins(actual)) or pins(actual) != pins(expected):
        fail('Resolved public dependency identities differ from the pinned manifest.')
    packages_dir = project / relative_path(actual['packagesDir'])
    records = []
    for package in actual['packages']:
        if package['type'] != 'git' or not package['url'].startswith('https://github.com/'):
            fail('Only the recorded public GitHub dependencies are accepted.')
        package_dir = packages_dir / relative_path(package['name'])
        head = command_output(['git', 'rev-parse', 'HEAD'], package_dir, env)
        dirty = command_output(['git', 'status', '--porcelain', '--untracked-files=no'], package_dir, env)
        remote = command_output(['git', 'remote', 'get-url', 'origin'], package_dir, env)
        if head != package['rev'] or dirty or remote.rstrip('/') != package['url'].rstrip('/'):
            fail(f'Dependency checkout identity/cleanliness mismatch: {package["name"]}')
        records.append({'name': package['name'], 'rev': head, 'url': remote,
                        'tracked_worktree_clean': True})
    return records


def lake_paths(lake, project, env):
    code = 'import os,json;print(json.dumps({k:os.environ.get(k,"") for k in ("LEAN_PATH","LEAN_SRC_PATH")}))'
    values = json.loads(command_output([str(lake), 'env', sys.executable, '-c', code], project, env))
    return values


def verify_external_cache(plan, name, project, lean, paths, env):
    prefix = Path(command_output([str(lean), '--print-prefix'], project, env))
    search = [Path(p) if Path(p).is_absolute() else project / p
              for p in paths['LEAN_PATH'].split(os.pathsep) if p]
    search.append(prefix / 'lib/lean')
    missing = []
    for module in plan[name]['external_imports']:
        relative = Path(*module.split('.')).with_suffix('.olean')
        if not any((directory / relative).is_file() for directory in search):
            missing.append(module)
    if missing:
        fail('Missing compiled external imports; refusing a broad dependency source build: '
             + ', '.join(missing[:12]) + '. Use --fetch-dependencies or repair the pinned cache.')


def lean_stage(args, plan, maps, name):
    needed = ([f'proofs/lean431/{x}.lean' for x in PROOFS431]
              + [f'audits/lean431/{x}.lean' for x in AUDITS431]
              if name == 'lean431' else ['audits/lean429/HistoricalAudit.lean'])
    payload = verify_payload(needed)
    project = verify_prepared(args.work, plan, maps, name)
    lean, lake, env, version = toolchain(args, name, project)
    logs = args.work / 'logs' / name
    if args.fetch_dependencies:
        run_logged([str(lake), '--keep-toolchain', 'update'], project, env,
                   logs / 'dependency_update.log', args.timeout)
    identity = dependency_identity(project, name, env)
    save_json(logs / 'dependency_identity.json', identity)
    if args.fetch_dependencies:
        run_logged([str(lake), 'exe', 'cache', 'get'], project, env,
                   logs / 'public_cache_get.log', args.timeout)
        dependency_identity(project, name, env)
    paths = lake_paths(lake, project, env)
    verify_external_cache(plan, name, project, lean, paths, env)
    external_targets = [module for module in plan[name]['external_imports']
                        if module.split('.')[0] not in {'Init', 'Lean', 'Std', 'Lake'}]
    if external_targets:
        # Read-only up-to-date check: never silently rebuild a missing Mathlib closure.
        run_logged([str(lake), '--no-build', 'build'] + ['+' + m + ':olean' for m in external_targets], project, env,
                   logs / 'external_cache_preflight.log', args.timeout)
    verify_prepared(args.work, plan, maps, name)
    records = []
    order = plan[name]['topological_order']
    for index, module in enumerate(order, 1):
        print(f'Original module {index}/{len(order)}: {module}', flush=True)
        records.append(run_logged([str(lake), 'build', '+' + module], project, env,
                                  logs / 'originals' / (module + '.log'), args.timeout))
    verify_prepared(args.work, plan, maps, name)

    # New proofs and audit drivers are copied unchanged into separate work roots.
    proof_root = args.work / 'proofs' / name
    audit_root = args.work / 'audits' / name
    for directory in [proof_root, audit_root]:
        directory.mkdir(parents=True, exist_ok=True)
    extra_env = env.copy()
    extra_env.update(paths)
    extra_env['LEAN_PATH'] = os.pathsep.join([str(proof_root), str(audit_root), paths['LEAN_PATH']])
    extra_records = []
    for relative in needed:
        root = proof_root if relative.startswith('proofs/') else audit_root
        source = root / Path(relative).name
        if source.exists():
            checked_file(source, payload[relative])
        else:
            shutil.copyfile(HERE / relative, source)
        command = [str(lean), '-j2']
        if name == 'lean431':
            command.append('-DwarningAsError=true')
        command += ['--root=' + str(root), '-o', str(source.with_suffix('.olean')), str(source)]
        record = run_logged(command, project, extra_env,
                            logs / 'review_artifacts' / (source.stem + '.log'), args.timeout)
        record['source_sha256'] = sha256(source)
        extra_records.append(record)
    verify_prepared(args.work, plan, maps, name)
    dependency_identity(project, name, env)
    save_json(logs / 'result.json', {
        'status': 'PASS', 'versions': version, 'workers': 1,
        'original_targets': plan[name]['targets'], 'original_modules': order,
        'records': records, 'review_artifacts': extra_records,
        'source_files_unchanged': True,
        'scope': 'Selected original closures; separate new proofs/audits; pinned public dependency cache. '
                 'No full monorepo, native backend, GPU, or trained-network execution.'})
    print(f'{name}: PASS; results in {logs}')


def experiments(args, plan, maps):
    needed = ['experiments/gaussian_lookup_diagnostics.py',
              'experiments/check_one_gaussian_failure_portable.py']
    verify_payload(needed)
    project = verify_prepared(args.work, plan, maps, 'lean431')
    try:
        import numpy
    except ImportError:
        fail('NumPy must already be available in this Python environment; no packages are installed.')
    output = args.work / 'experiment_results'
    output.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env.update({'OPENBLAS_NUM_THREADS': '1', 'OMP_NUM_THREADS': '1', 'MKL_NUM_THREADS': '1'})
    diagnostic = HERE / needed[0]
    results = output / 'gaussian_lookup_results.json'
    run_logged([sys.executable, str(diagnostic), '--output', str(results)], args.work, env,
               output / 'gaussian_lookup.log', args.timeout)
    audit = output / 'independent_gaussian_review.json'
    run_logged([sys.executable, str(HERE / needed[1]),
                '--source-file', str(project / 'transformer-program/head-depth/HeadDepth/Symmetric.lean'),
                '--diagnostic-script', str(diagnostic), '--diagnostic-results', str(results),
                '--output', str(audit)], args.work, env, output / 'independent_review.log', args.timeout)
    save_json(output / 'result.json', {'status': 'PASS', 'numpy_version': numpy.__version__,
        'python_version': sys.version, 'training': False, 'device': 'CPU',
        'paid_services': False, 'scope': 'Reduced-equation numerical diagnostics only.',
        'result_sha256': sha256(results), 'independent_review_sha256': sha256(audit)})
    print(f'CPU diagnostics: PASS; results in {output}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('stage', choices=['prepare', 'lean431', 'lean429', 'experiments'])
    parser.add_argument('--sources', type=Path, help='Original Next_Theorem_Sources.zip (prepare only).')
    parser.add_argument('--work', type=Path, default=Path('work'), help='Fresh work root; default ./work.')
    parser.add_argument('--bin431', type=Path, help='Installed Lean 4.31.0 bin directory; no installer is run.')
    parser.add_argument('--bin429', type=Path, help='Installed Lean 4.29.0 bin directory; no installer is run.')
    parser.add_argument('--fetch-dependencies', action='store_true',
                        help='Explicitly fetch pinned public Git dependencies and Mathlib caches.')
    parser.add_argument('--timeout', type=int, default=1800, help='Seconds per subprocess; default 1800.')
    args = parser.parse_args()
    args.work = args.work.expanduser().resolve()
    if args.timeout <= 0:
        parser.error('--timeout must be positive')
    result_path = None
    if args.stage != 'prepare' and args.work.exists():
        result_path = (args.work / 'experiment_results/result.json' if args.stage == 'experiments'
                       else args.work / 'logs' / args.stage / 'result.json')
        save_json(result_path, {'status': 'RUNNING', 'stage': args.stage})
    try:
        plan, maps = inputs()
        if args.stage == 'prepare':
            prepare(args, plan, maps)
        elif args.stage == 'experiments':
            experiments(args, plan, maps)
        else:
            lean_stage(args, plan, maps, args.stage)
    except BaseException as error:
        if result_path is not None:
            save_json(result_path, {'status': 'FAIL', 'stage': args.stage, 'error': str(error)})
        raise


if __name__ == '__main__':
    try:
        main()
    except (RuntimeError, OSError, ValueError, KeyError, subprocess.TimeoutExpired) as error:
        print(f'ERROR: {error}', file=sys.stderr)
        raise SystemExit(2)
