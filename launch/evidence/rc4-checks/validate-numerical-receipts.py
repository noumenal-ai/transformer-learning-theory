#!/usr/bin/env python3
"""Validate supplied numerical receipts and one local rerun without repeating a sweep."""
import argparse
import ast
from collections import Counter
from copy import deepcopy
from fractions import Fraction
import hashlib
import json
from pathlib import Path


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read(path):
    return json.loads(path.read_text())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--bundle', type=Path, required=True)
    parser.add_argument('--source-file', type=Path, required=True)
    parser.add_argument('--rerun', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    main_script = args.bundle / 'numerical_evidence/gaussian_lookup_diagnostics.py'
    main_results = args.bundle / 'numerical_evidence/gaussian_lookup_results.json'
    original_checker = args.bundle / 'numerical_evidence/independent_review/check_one_gaussian_failure.py'
    original_review = args.bundle / 'numerical_evidence/independent_review/independent_gaussian_review.json'
    portable_checker = args.bundle / 'reproducible/experiments/check_one_gaussian_failure_portable.py'
    adaptation = read(args.bundle / 'reproducible/experiments/portable_checker_adaptation.json')
    data, reviewed, rerun = read(main_results), read(original_review), read(args.rerun)
    verification = read(args.bundle / 'verification_summary.json')
    checks = []

    assert digest(main_script) == data['implementation_sha256'] == reviewed['hashes']['reviewed_script_sha256']
    assert digest(main_results) == reviewed['hashes']['reviewed_results_sha256']
    assert digest(original_checker) == adaptation['archival_script_sha256'] == reviewed['hashes']['audit_script_sha256']
    assert digest(portable_checker) == adaptation['portable_script_sha256'] == rerun['hashes']['audit_script_sha256']
    assert digest(args.source_file) == reviewed['hashes']['source_symmetric_sha256'] == rerun['hashes']['source_symmetric_sha256']
    assert main_script.read_bytes() == (args.bundle / 'reproducible/experiments/gaussian_lookup_diagnostics.py').read_bytes()
    checks.append('source, diagnostic, result and checker hashes match their receipts')

    functions = ['round32', 'rational', 'encoded', 'digest']
    asts = []
    for file in [original_checker, portable_checker]:
        tree = ast.parse(file.read_text())
        asts.append({node.name: ast.dump(node, include_attributes=False) for node in tree.body
                     if isinstance(node, ast.FunctionDef) and node.name in functions})
    assert len(asts[0]) == 4 and asts[0] == asts[1]
    blocks = []
    for file, end in [(original_checker, '    reviewed_dir ='), (portable_checker, '    reviewed =')]:
        text = file.read_text()
        blocks.append(text[text.index('    n, k, lam ='):text.index(end)])
    assert blocks[0] == blocks[1]
    assert hashlib.sha256(blocks[0].encode()).hexdigest() == adaptation['numerical_main_block_sha256']
    checks.append('portable adaptation preserves four helper ASTs and the complete numerical block')

    expected = set()
    for n in [2, 4, 8, 16, 32, 64, 128, 512, 4096, 16384, 65536]:
        counts = list(range(n + 1)) if n <= 128 else [0, 1, n // 2, n - 1, n]
        patterns = ['prefix'] if n <= 128 else ['prefix', 'suffix', 'spread']
        for dtype in ['float32', 'float64']:
            for coefficient in [2., float(n + 1)]:
                for pattern in patterns:
                    for count in counts:
                        for arithmetic in ['source_staged', 'centered_control']:
                            expected.add((n, count, coefficient, dtype, pattern, arithmetic))
    keys = [(r['n_bits'], r['count'], r['lambda'], r['dtype'], r['pattern'], r['arithmetic']) for r in data['cases']]
    assert len(keys) == len(set(keys)) == verification['numerical_conditions'] == 2568
    assert set(keys) == expected
    for row in data['cases']:
        exact_count = Fraction(row['stored_mean']) * (row['n_bits'] + 1)
        assert Fraction(row['exact_effective_count_numerator'], row['exact_effective_count_denominator']) == exact_count
        assert row['absolute_effective_count_error'] == float(abs(exact_count - row['count']))
        assert row['positive_for_adversarial_labels'] == (row['executed_adversarial_readout'] > 0)
    checks.append('all 2568 unique recorded conditions and exact effective-count fields are consistent')

    assert len(data['summaries']) == 88
    for summary in data['summaries']:
        rows = [r for r in data['cases'] if all(r[k] == summary[k] for k in ['n_bits', 'dtype', 'lambda', 'arithmetic'])]
        assert summary['cases'] == len(rows)
        assert summary['failed_adversarial_cases'] == sum(not r['positive_for_adversarial_labels'] for r in rows)
        assert summary['minimum_returned_weight_margin'] == min(r['worst_exact_readout_margin_for_returned_weights'] for r in rows)
        assert summary['maximum_effective_count_error'] == max(r['absolute_effective_count_error'] for r in rows)
        assert summary['maximum_rounded_reconstructed_count_error'] == max(r['absolute_rounded_reconstructed_count_error'] for r in rows)
    checks.append('all 88 aggregate summaries agree with the underlying condition rows')

    small = data['exhaustive_small_profiles']
    assert [r['n_bits'] for r in small] == list(range(8))
    for row in small:
        n = row['n_bits']
        assert row['input_vectors'] == 2 ** n and row['symmetric_label_profiles'] == 2 ** (n + 1)
        assert row['input_profile_pairs'] == 2 ** (2 * n + 1)
        assert row['minimum_signed_score'] > 0.5
    assert sum(r['input_profile_pairs'] for r in small) == verification['exhaustive_small_input_profile_pairs'] == 43690
    checks.append('43690 reported exhaustive small input/profile pairs have consistent counts and margins')

    failure_counts = Counter((r['n_bits'], r['lambda'], r['dtype'], r['arithmetic'])
                             for r in data['cases'] if not r['positive_for_adversarial_labels'])
    assert failure_counts == Counter({(16384, 2., 'float32', 'source_staged'): 9,
                                      (16384, 16385., 'float32', 'source_staged'): 9,
                                      (65536, 2., 'float32', 'source_staged'): 9,
                                      (65536, 65537., 'float32', 'source_staged'): 9})
    checks.append('36 reported adversarial failures occur only in four large float32 source-staged groups')

    left, right = deepcopy(reviewed), deepcopy(rerun)
    for value in [left, right]:
        value.pop('numpy_version')
        value['hashes'].pop('audit_script_sha256')
    assert left == right
    assert rerun['formed_logits_checked'] == 16385 and rerun['all_formed_logits_matched_exact_rounding']
    checks.append('local independent one-case rerun matches every supplied numerical field; only NumPy version and path-adapted checker hash differ')

    figure = read(args.bundle / 'figures/figure_data.json')
    assert figure['source_sha256'] == digest(original_review)
    assert figure['case'] == reviewed['case']
    near = reviewed['near_target_stages']
    assert figure['offsets'] == [r['index'] - reviewed['case']['count'] for r in near]
    assert figure['ideal_logit_differences'] == [str(r['ideal_real_logit'] - int(figure['ideal_reference'])) for r in near]
    assert figure['formed_logit_differences'] == [str(r['formed_logit'] - int(figure['formed_reference'])) for r in near]
    checks.append('figure source hash and all nine plotted ideal/formed differences match the independent receipt')

    selected = [r for r in data['cases'] if r['n_bits'] == 16384 and r['count'] == 8192
                and r['pattern'] == 'prefix' and r['dtype'] == 'float32']
    report = {'status': 'PASS', 'checks': checks, 'source_revision': data['source_revision'],
              'source_symmetric_sha256': digest(args.source_file),
              'main_script_sha256': digest(main_script), 'main_results_sha256': digest(main_results),
              'imported_main_sweep': {'conditions': 2568, 'summary_groups': 88, 'small_input_profile_pairs': 43690,
                                     'exhaustive_input_lengths': list(range(8)), 'adversarial_failures': 36,
                                     'rerun_in_this_integration': False, 'numpy_version': data['environment']['numpy']},
              'local_one_case_rerun': {'formed_logits': 16385, 'numpy_version': rerun['numpy_version'],
                                      'all_numeric_fields_match_supplied_independent_receipt': True},
              'failure_groups': [dict(zip(['n_bits', 'lambda', 'dtype', 'arithmetic'], key), failures=value)
                                 for key, value in sorted(failure_counts.items())],
              'selected_imported_rows': selected,
              'scope': ['Reduced source equations, not execution of the seven-coordinate matrices.',
                        'The lambda=2 failure is from the supplied main sweep, not the independently reconstructed case.',
                        'The centered control is a different floating-point program.',
                        'No population accuracy, trained-model, GPU-kernel or general finite-precision claim.']}
    args.output.write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps({'status': 'PASS', 'checks': len(checks), 'conditions': 2568,
                      'small_pairs': 43690, 'reported_failures': 36, 'rerun_logits': 16385}, indent=2))


if __name__ == '__main__':
    main()
