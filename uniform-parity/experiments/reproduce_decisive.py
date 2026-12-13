#!/usr/bin/env python3
"""Run four decisive all-token cases and one small cross-implementation fixture.

The received numerical modules are imported byte-for-byte, without rewriting
their source paths or computational functions. Only this entry point is new.
"""
import os
import sys

sys.dont_write_bytecode = True
THREAD_KEYS = ('OPENBLAS_NUM_THREADS', 'OMP_NUM_THREADS', 'MKL_NUM_THREADS',
               'VECLIB_MAXIMUM_THREADS', 'NUMEXPR_NUM_THREADS')
for key in THREAD_KEYS:
    os.environ[key] = '1'

import argparse
import contextlib
from datetime import datetime, timezone
from fractions import Fraction
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import platform
import plistlib
import resource
import signal
import subprocess
import time

import numpy as np

HERE = Path(__file__).resolve().parent
SUPPLEMENT = HERE.parent
RECEIVED = SUPPLEMENT / 'evidence/received'
HASHES = {
    'matrix/matrix_lookup.py': '7159f652b85986a543f93d7e0d1d3c341b9f783a76a945d3b6c36b8a883caf0a',
    'uniform_numeric/uniform_matrix.py': '9c1f63194f82cad4db54f557cf8e2b044d4d96adf585a01f794a47011b741fff',
    'uniform_formal/UniformScalar.lean': 'a865b353bc38846fc402a556d22ed07fd635f2253a3c676c6a3f1b94f29cc02e',
    'uniform_formal/UniformModel.lean': 'a1bb487bd7f280b53eca7c20d23da95ca38acf2636c7256397f7f471b1e8bab3',
}


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def save(path, value):
    Path(path).write_text(json.dumps(value, indent=2, allow_nan=False) + '\n')


def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


def capture(fn):
    stream = io.StringIO()
    with contextlib.redirect_stdout(stream):
        fn()
    return stream.getvalue()


def environment():
    acceleration = Path('/System/Library/Frameworks/Accelerate.framework/Resources/Info.plist')
    details = {}
    if acceleration.exists():
        info = plistlib.loads(acceleration.read_bytes())
        details = {key: info.get(key) for key in ('CFBundleIdentifier', 'CFBundleVersion', 'CFBundleShortVersionString')}
    return {
        'python': platform.python_version(), 'python_executable': sys.executable,
        'numpy': np.__version__, 'platform': platform.platform(), 'machine': platform.machine(),
        'kernel': {'system': platform.system(), 'release': platform.release(), 'version': platform.version()},
        'accelerate_framework': details, 'numpy_configuration': capture(np.show_config),
        'numpy_runtime': capture(np.show_runtime), 'thread_environment': {key: os.environ[key] for key in THREAD_KEYS},
        'thread_scope': 'Thread limits set to one before importing NumPy. Runtime worker count is not independently measured.',
        'array_byte_order': sys.byteorder, 'numpy_error_settings': np.geterr(),
        'reduction_settings': {
            'query_block_size': 128, 'mask': 'full', 'beta': 1,
            'softmax': 'Copy logits, subtract row maximum, dtype exp, sum(axis=1, keepdims=True, dtype=z.dtype), divide in dtype.',
            'projection_and_readout': 'Unmodified NumPy matmul from received layer_all/full_model/full_forward; BLAS chooses internal kernel and reduction order.',
            'position_storage_old': 'j is formed in state dtype; j*j is multiplied in that dtype.',
            'position_storage_uniform': 'r^2 and r^3 are formed as int64, then converted once to state dtype.',
        },
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--constant-width-source', type=Path, required=True)
    parser.add_argument('--model-source', type=Path, required=True)
    parser.add_argument('--output', type=Path, default=SUPPLEMENT / 'checks/numerical')
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    if (args.output / 'results.json').exists():
        raise SystemExit('Use a fresh output directory to preserve an existing execution receipt.')
    traces = args.output / 'traces'
    traces.mkdir(exist_ok=True)
    for relative, expected_hash in HASHES.items():
        assert sha(RECEIVED / relative) == expected_hash, relative
    assert sha(args.constant_width_source) == '842c5e1e74a02f5f0058215f1d899b6cf9c76bb87630c6841babec24273b79e1'
    assert sha(args.model_source) == 'ddb5f1b285ae080da36d05cdedd662d70f91be9ea74d453d317230c9cd98b3f0'
    m = load_module('matrix_lookup', RECEIVED / 'matrix/matrix_lookup.py')
    u = load_module('uniform_matrix_received', RECEIVED / 'uniform_numeric/uniform_matrix.py')
    confirm = load_module('mechanism_received', RECEIVED / 'matrix/confirm_mechanism.py')
    old_reference = json.loads((RECEIVED / 'matrix/run1/mechanism_confirmation.json').read_text())
    uniform_reference = json.loads((RECEIVED / 'uniform_numeric/run1/uniform_matrix_results.json').read_text())
    assert sha(RECEIVED / 'matrix/confirm_mechanism.py') == old_reference['confirmation_script_sha256']
    env = environment()
    (args.output / 'environment.txt').write_text(env['numpy_configuration'] + '\n' + env['numpy_runtime'])
    source_files = {str(path): sha(path) for path in (
        *(RECEIVED / p for p in HASHES), RECEIVED / 'matrix/confirm_mechanism.py',
        args.constant_width_source, args.model_source)}
    result = {
        'schema_version': 1, 'status': 'running', 'started_utc': datetime.now(timezone.utc).isoformat(),
        'implementation_sha256': sha(__file__), 'source_files': source_files,
        'entry_point_adaptation': 'New bounded wrapper imports original programs without source edits. Historical SOURCE/MODEL paths are unused; the two explicit source arguments are hash-verified separately.',
        'environment': env, 'execution_scope': 'All token outputs in both layers, full mask, query blocks of 128.',
        'decisive_forward_count': 4, 'additional_small_fixture_count': 1,
        'budget': {'hard_timeout_seconds': 120, 'expected_process_peak_mib_below': 250,
                   'largest_attention_block_shape': [128, 8193], 'largest_float64_block_bytes': 128 * 8193 * 8},
        'cases': [], 'references_are_observations_not_required_platform_numbers': True,
    }
    started = time.monotonic()
    signal.alarm(120)
    raw_traces = {}
    selections = [('old_rc4', 8192, 4096, np.float32), ('old_rc4', 8192, 4096, np.float64),
                  ('uniform', 4096, 4096, np.float32), ('uniform', 4096, 4096, np.float64),
                  ('small_fixture', 8, 4, np.float64)]
    for family, n, k, dtype in selections:
        name = f'{family}-{np.dtype(dtype).name}'
        x = (np.array([1, 0, 1, 1, 0, 1, 0, 0], dtype=np.int8)
             if family == 'small_fixture' else m.pattern(n, k, 'prefix'))
        nu = m.labels(n, k, 'parity')
        tick = time.monotonic()
        if family == 'old_rc4':
            score, trace = m.full_model(x, nu, dtype, mask='full', beta=1., lam=2., block_size=128)
            row = m.case_record(n, k, 'prefix', 'parity', dtype, score, trace,
                                'full all-token two-layer matrix forward', 'full')
            heads = m.matrices(n, dtype, beta=1., lam=2.)
            original = next(r for r in old_reference['full_forward_cases'] if
                            r['k'] == k and r['label_profile'] == 'parity' and r['dtype'] == np.dtype(dtype).name
                            and r['mask'] == 'full' and r['block_size'] == 128)
        else:
            score, trace = u.full_forward(x, dtype, mask='full', block_size=128)
            row = u.record(n, k, 'explicit_fixture' if family == 'small_fixture' else 'all_ones', dtype,
                           score, trace, 'full all-token two-layer matrix forward', 'full')
            heads = u.constant_heads(dtype)
            original = None if family == 'small_fixture' else next(r for r in uniform_reference['full_all_token_confirmations'] if
                r['n'] == n and r['k'] == k and r['dtype'] == np.dtype(dtype).name and r['mask'] == 'full')
        row.update(id=name, family=family, block_size=128, elapsed_seconds=round(time.monotonic()-tick, 6),
                   beta=1, target_label=int(nu[k]), expected_parity='odd' if k % 2 else 'even')
        row['input'] = {'format': 'int8 bytes, 0/1', 'length': n, 'ones': k,
                        'description': 'explicit fixture' if family == 'small_fixture' else f'{k} ones followed by {n-k} zeros',
                        'sha256': hashlib.sha256(x.tobytes()).hexdigest()}
        if family == 'small_fixture':
            row['input']['bits'] = x.tolist()
        # Stable sorting gives ascending count index when logits tie.
        order = np.argsort(-trace['logits'], kind='stable')
        def address(j):
            return {'index': int(j), 'position_r': int(j) + 1 if family != 'old_rc4' else int(j),
                    'logit': float(trace['logits'][j]), 'weight': float(trace['weights'][j]),
                    'label': int(nu[j]), 'is_target': bool(j == k)}
        row['top_two_attention_addresses'] = [address(j) for j in order[:2]]
        row['near_target'] = [address(j) for j in range(max(0, k-5), min(n+1, k+6))]
        row['target_attention_weight'] = float(trace['weights'][k])
        row['maximum_logit'] = float(np.max(trace['logits']))
        row['matrix_bytes_sha256'] = hashlib.sha256(b''.join(head[key].tobytes()
            for head in heads for key in ('WQ', 'WK', 'WV', 'WO'))).hexdigest()
        if family != 'old_rc4':
            assert row['matrix_bytes_sha256'] == uniform_reference['matrix_bytes'][np.dtype(dtype).name]
        if original:
            row['reference_comparison'] = {
                'reference_score': original['score'], 'local_score': row['score'],
                'score_difference': row['score'] - original['score'],
                'reference_maximum_indices': original['maximum_indices'],
                'local_maximum_indices': row['maximum_indices'],
                'same_classification': bool(row['correct'] == original['correct']),
                'same_maximum_indices': row['maximum_indices'] == original['maximum_indices'],
                'interpretation': 'Observed platform comparison, not an equality assertion or precision theorem.',
            }
        arrays = {'input_bits': x, 'parity_labels': nu, **trace}
        for layer, head in zip(('bottom', 'top'), heads):
            arrays.update({f'{layer}_{key}': value for key, value in head.items()})
        trace_path = traces / f'{name}.npz'
        np.savez_compressed(trace_path, **arrays)
        row['trace_file'] = {'path': str(trace_path.relative_to(args.output)), 'sha256': sha(trace_path),
                             'contents': 'Exact input, labels, eight matrices and final-query trace. Every token output was evaluated; non-query final states are not retained.'}
        raw_traces[name] = trace
        result['cases'].append(row)
        save(args.output / 'results.partial.json', result)
        print(json.dumps({key: row[key] for key in ('id', 'score', 'signed_margin', 'maximum_indices', 'elapsed_seconds')}), flush=True)

    # The supplied helper's arithmetic reconstruction is conditional on the
    # local bottom mean. Count disagreements rather than assuming a BLAS kernel.
    tr = raw_traces['old_rc4-float32']
    rnd = confirm.round_normal_binary32
    mean = Fraction(float(tr['mean']))
    q0 = rnd(4 * 8193 * mean)
    mismatches = []
    for j in range(8193):
        formed = rnd(rnd(j*q0) + rnd(rnd(j*j)*-2))
        if formed != Fraction(float(tr['logits'][j])):
            mismatches.append(j)
    result['conditional_old_top_arithmetic'] = {
        'scope': 'Uses unchanged confirm_mechanism rational helper, conditional on the locally observed bottom mean. Does not reconstruct the bottom BLAS reduction, softmax or readout.',
        'recorded_mean_exact': str(mean), 'staged_query0_exact': str(q0),
        'query_projection_matches': q0 == Fraction(float(tr['query'][0])),
        'formed_logits_total': 8193, 'formed_logits_matched': 8193-len(mismatches),
        'mismatching_indices': mismatches,
        'interpretation': 'A mismatch identifies a different effective kernel/reduction path; it is recorded rather than rewritten to the observed reference.'}
    result['status'] = 'completed'
    result['elapsed_seconds'] = round(time.monotonic()-started, 6)
    rss = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss
    result['peak_rss_bytes'] = rss if platform.system() == 'Darwin' else rss * 1024
    signal.alarm(0)
    save(args.output / 'results.json', result)
    demo = {
        'schema_version': 1, 'evidence_type': 'Saved local NumPy full all-token execution; not a browser-live run.',
        'provenance': {'started_utc': result['started_utc'], 'numpy': np.__version__, 'python': platform.python_version(),
                       'machine': platform.machine(), 'blas': env['numpy_configuration'],
                       'wrapper_sha256': sha(__file__), 'results_sha256': sha(args.output/'results.json'),
                       'uniform_source_sha256': HASHES['uniform_numeric/uniform_matrix.py'],
                       'generic_layer_sha256': HASHES['matrix/matrix_lookup.py'], 'query_block_size': 128,
                       'mask': 'full', 'thread_environment': env['thread_environment']},
        'architecture': {
            'coordinates': ['bit', 'query_marker', 'position_squared', 'position_cubed', 'parity_label', 'reciprocal', 'output'],
            'residual_dimension': 7, 'head_dimension': 2, 'layers': 2, 'heads_per_layer': 1, 'beta': 1,
            'dense_projection_slots': 112, 'nonzero_projection_entries': 10,
            'matrix_orientation': 'WQ/WK/WV are 2x7; WO is 7x2. Row states use state @ W.T.',
            'matrices': {layer: {key: value.tolist() for key, value in head.items()}
                         for layer, head in zip(('bottom', 'top'), u.constant_heads(np.float64))},
            'matrix_hashes': uniform_reference['matrix_bytes'],
            'position_rule': 'r=j+1; PE=[0,0,r^2,r^3,(-1)^r,0,0]. Int64 powers then one dtype conversion in NumPy.',
            'input_token_rule': '[bit,0,0,0,0,0,0]', 'query_token': [1,1,0,0,0,0,0],
            'readout': [0,0,0,0,0,0,1], 'threshold': 0,
            'classification': 'Positive score means odd parity; negative score means even parity.',
            'material_assumptions': ['Exact-real theorem; finite-precision execution is separately observed.',
                'Fixed positional rule includes parity and unbounded quadratic/cubic values.',
                'No MLP or normalization; full mask here, with final query seeing all positions.',
                'No training or task-independent representation claim.'],
        },
        'uniform_cases': [row for row in result['cases'] if row['family']=='uniform'],
        'older_rc4_cases': [row for row in result['cases'] if row['family']=='old_rc4'],
        'small_fixture': next(row for row in result['cases'] if row['family']=='small_fixture'),
        'reference_caveat': 'ideal_cubic_reference omits the exponentially small contamination term for k<n; it is a float64 diagnostic, not arbitrary-precision formal-score evaluation.',
    }
    save(HERE / 'demo_trace.json', demo)
    print(json.dumps({'status': result['status'], 'elapsed_seconds': result['elapsed_seconds'],
                      'peak_rss_mib': result['peak_rss_bytes']/2**20,
                      'conditional_top_logits_matched': 8193-len(mismatches)}), flush=True)


if __name__ == '__main__':
    main()
