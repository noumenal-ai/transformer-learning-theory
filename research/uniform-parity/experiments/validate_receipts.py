#!/usr/bin/env python3
"""Check saved numerical artifacts and UI payload without rerunning attention."""
import hashlib
import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'checks/numerical'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    results = json.loads((OUT / 'results.json').read_text())
    demo = json.loads((ROOT / 'experiments/demo_trace.json').read_text())
    checks = []
    assert results['status'] == 'completed'
    assert [row['id'] for row in results['cases']] == [
        'old_rc4-float32', 'old_rc4-float64', 'uniform-float32', 'uniform-float64', 'small_fixture-float64']
    assert results['implementation_sha256'] == sha(ROOT / 'experiments/reproduce_decisive.py')
    assert demo['provenance']['results_sha256'] == sha(OUT / 'results.json')
    checks.append('Exactly four decisive forwards and one separate fixture; executed wrapper and result hashes match.')
    for row in results['cases']:
        trace = OUT / row['trace_file']['path']
        assert sha(trace) == row['trace_file']['sha256']
        with np.load(trace, allow_pickle=False) as saved:
            assert saved['input_bits'].shape == (row['n'],)
            assert int(saved['input_bits'].sum()) == row['k']
            assert set(saved['input_bits'].tolist()) <= {0, 1}
            assert hashlib.sha256(saved['input_bits'].tobytes()).hexdigest() == row['input']['sha256']
            assert saved['logits'].shape == saved['weights'].shape == (row['n'] + 1,)
            assert saved['logits'].dtype.name == saved['weights'].dtype.name == row['dtype']
            assert np.isfinite(saved['logits']).all() and np.isfinite(saved['weights']).all()
            order = np.argsort(-saved['logits'], kind='stable')[:2].tolist()
            assert order == [point['index'] for point in row['top_two_attention_addresses']]
            assert np.flatnonzero(saved['logits'] == saved['logits'].max()).tolist() == row['maximum_indices']
            for point in row['near_target'] + row['top_two_attention_addresses']:
                j = point['index']
                assert float(saved['logits'][j]) == point['logit']
                assert float(saved['weights'][j]) == point['weight']
                assert int(saved['parity_labels'][j]) == point['label']
            packed = b''.join(saved[f'{layer}_{key}'].tobytes() for layer in ('bottom', 'top')
                              for key in ('WQ', 'WK', 'WV', 'WO'))
            assert hashlib.sha256(packed).hexdigest() == row['matrix_bytes_sha256']
        checks.append(f"{row['id']}: exact inputs, trace bytes, dtype, matrix bytes and top-two/UI values verified.")
    assert demo['uniform_cases'] == [r for r in results['cases'] if r['family'] == 'uniform']
    assert demo['older_rc4_cases'] == [r for r in results['cases'] if r['family'] == 'old_rc4']
    assert demo['small_fixture'] == results['cases'][-1]
    assert demo['small_fixture']['input']['bits'] == [1, 0, 1, 1, 0, 1, 0, 0]
    matrices = demo['architecture']['matrices']
    assert sum(np.asarray(a).size for h in matrices.values() for a in h.values()) == 112
    assert sum(np.count_nonzero(a) for h in matrices.values() for a in h.values()) == 10
    for dtype, expected_hash in demo['architecture']['matrix_hashes'].items():
        packed = b''.join(np.asarray(matrices[layer][key], dtype=dtype).tobytes()
                          for layer in ('bottom', 'top') for key in ('WQ', 'WK', 'WV', 'WO'))
        assert hashlib.sha256(packed).hexdigest() == expected_hash
    checks.append('Compact demo payload matches all saved rows and 112 literal matrix slots, including ten nonzero entries.')
    for exported, expected in [('ConstantWidthLookup.lean', '842c5e1e74a02f5f0058215f1d899b6cf9c76bb87630c6841babec24273b79e1'),
                               ('HeadDepth/Model.lean', 'ddb5f1b285ae080da36d05cdedd662d70f91be9ea74d453d317230c9cd98b3f0')]:
        assert sha(ROOT / 'proof' / exported) == expected
    checks.append('Portable proof export matches the two exact source files verified before execution.')
    received = ROOT / 'evidence/received'
    script_hashes = {name: sha(received / name) for name in [
        'matrix/matrix_lookup.py', 'matrix/confirm_mechanism.py', 'uniform_numeric/uniform_matrix.py',
        'matrix/run1/mechanism_confirmation.json', 'uniform_numeric/run1/uniform_matrix_results.json']}
    for name, source_hash in script_hashes.items():
        if str(received / name) in results['source_files']:
            assert results['source_files'][str(received / name)] == source_hash
    checks.append('Received numerical source bytes remain unchanged after execution.')
    result = {'status': 'passed', 'checks': checks, 'received_sources_and_observed_references': script_hashes,
              'scope': 'Artifact consistency and exact trace/UI linkage; not an additional forward, formal proof or floating-point kernel certificate.'}
    (OUT / 'validation.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({'status': 'passed', 'checks': len(checks)}, indent=2))


if __name__ == '__main__':
    main()
