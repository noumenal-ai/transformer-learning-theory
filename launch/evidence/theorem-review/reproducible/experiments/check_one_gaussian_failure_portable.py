#!/usr/bin/env python3
"""Independent one-case audit, not a NumPy/GPU kernel certificate.

Checks n=16384, k=8192, lambda=16385 only.  Reconstructs every formed
float32 logit with exact rational round-to-nearest/ties-to-even arithmetic.
It does not import or execute the reviewed diagnostic module.
"""
from fractions import Fraction
from pathlib import Path
from decimal import Decimal, localcontext
import argparse
import hashlib
import json
import math
import numpy as np



def round32(value):
    """Exact rounding to binary32 for the finite values used in this case."""
    value = Fraction(value)
    if not value:
        return Fraction(0)
    sign = 1 if value > 0 else -1
    value = abs(value)
    numerator, denominator = value.numerator, value.denominator
    exponent = numerator.bit_length() - denominator.bit_length()
    if exponent >= 0:
        if numerator < denominator << exponent:
            exponent -= 1
    elif numerator << (-exponent) < denominator:
        exponent -= 1
    assert exponent <= 127, 'overflow is outside this bounded audit'
    quantum_exponent = max(exponent - 23, -149)
    quantum = (Fraction(1 << quantum_exponent) if quantum_exponent >= 0
               else Fraction(1, 1 << (-quantum_exponent)))
    scaled = value / quantum
    quotient, remainder = divmod(scaled.numerator, scaled.denominator)
    doubled = 2 * remainder
    if doubled > scaled.denominator or (doubled == scaled.denominator and quotient % 2):
        quotient += 1
    return sign * quotient * quantum


def rational(value):
    return Fraction(float(value))


def encoded(value):
    value = Fraction(value)
    return {'rational': str(value), 'decimal': float(value)}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source-file', type=Path, required=True)
    parser.add_argument('--diagnostic-script', type=Path, required=True)
    parser.add_argument('--diagnostic-results', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    n, k, lam = 16384, 8192, 16385
    bits = np.zeros(n + 1, dtype=np.float32)
    bits[:k] = 1
    uniform = np.float32(1) / np.float32(n + 1)
    mean = np.sum(np.full(n + 1, uniform, dtype=np.float32) * bits, dtype=np.float32)
    exact_uniform = round32(Fraction(1, n + 1))
    assert rational(uniform) == exact_uniform
    # Multiplication by power-of-two k is exact here.  The observed NumPy
    # reduction equals this result; the reduction algorithm itself is not proved.
    exact_mean = k * exact_uniform
    assert round32(exact_mean) == exact_mean == rational(mean)
    exact_factor = round32(round32(2 * lam) * (n + 1))

    j = np.arange(n + 1, dtype=np.float32)
    factor = np.float32(2) * np.float32(lam) * np.float32(n + 1)
    linear = factor * j
    quadratic = -np.float32(lam) * (j * j)
    logits = linear * mean + quadratic
    assert rational(factor) == exact_factor

    exact_logits = []
    nearby = []
    for index in range(n + 1):
        exact_linear = round32(exact_factor * index)
        exact_square = round32(index * index)
        exact_quadratic = round32(-lam * exact_square)
        exact_product = round32(exact_linear * exact_mean)
        formed = round32(exact_product + exact_quadratic)
        assert formed == rational(logits[index]), index
        exact_logits.append(formed)
        if abs(index - k) <= 4:
            nearby.append({'index': index, 'linear_coefficient': int(exact_linear),
                           'linear_times_mean': int(exact_product),
                           'quadratic_coefficient': int(exact_quadratic),
                           'formed_logit': int(formed),
                           'ideal_real_logit': lam * (2 * index * k - index * index)})

    maximum = max(exact_logits)
    maxima = [index for index, value in enumerate(exact_logits) if value == maximum]
    gap = maximum - max(value for value in exact_logits if value < maximum)
    assert maxima == [8190, 8191, 8192, 8193, 8194]
    assert gap == 131072

    exponentials = np.exp(logits - logits.max())
    returned = exponentials / np.sum(exponentials, dtype=np.float32)
    labels = -np.ones(n + 1, dtype=np.float32)
    labels[k] = 1
    executed_score = np.sum(labels * returned, dtype=np.float32)
    exact_returned_score = rational(returned[k]) - sum(
        (rational(value) for index, value in enumerate(returned) if index != k), Fraction(0))
    assert executed_score < 0

    # Stable reference at the same exact n,k,lambda, with no large shared shift.
    distance = np.arange(n + 1, dtype=np.float64) - k
    stable_logits = -float(lam) * distance * distance
    stable_exp = np.exp(stable_logits)
    stable_weights = stable_exp / stable_exp.sum()
    stable_score = stable_weights[k] - (stable_weights.sum() - stable_weights[k])
    assert stable_weights[k] == 1 and stable_score == 1
    with localcontext() as context:
        context.prec = 80
        q = (-Decimal(lam)).exp()
        exact_tail_bound_approx = 2 * q / (1 - q)
        log10_tail_bound_approx = exact_tail_bound_approx.log10()

    reviewed = json.loads(args.diagnostic_results.read_text())
    matching = [row for row in reviewed['cases']
                if row['n_bits'] == n and row['count'] == k and row['lambda'] == lam
                and row['dtype'] == 'float32' and row['pattern'] == 'prefix'
                and row['arithmetic'] == 'source_staged']
    assert len(matching) == 1
    row = matching[0]
    assert row['correct_attention_weight'] == float(returned[k])
    assert row['executed_adversarial_readout'] == float(executed_score)
    assert row['equal_max_logits'] == len(maxima)
    assert row['worst_exact_readout_margin_for_returned_weights'] == float(exact_returned_score)
    reported_count = row.get('rounded_reconstructed_count', row.get('recovered_count'))
    assert reported_count == float(np.float32(mean * np.float32(n + 1)))
    assert Fraction(row['exact_effective_count_numerator'],
                    row['exact_effective_count_denominator']) == exact_mean * (n + 1)
    assert row['absolute_effective_count_error'] == float(abs(exact_mean * (n + 1) - k))
    source = args.source_file

    result = {
        'status': 'one-case independent arithmetic audit passed',
        'scope': 'Reduced source equations on CPU; no training or full neural/kernel certification.',
        'case': {'n_bits': n, 'count': k, 'lambda': lam, 'dtype': 'float32', 'pattern': 'prefix'},
        'hashes': {'reviewed_script_sha256': digest(args.diagnostic_script),
                   'reviewed_results_sha256': digest(args.diagnostic_results),
                   'source_symmetric_sha256': digest(source), 'audit_script_sha256': digest(Path(__file__))},
        'numpy_version': np.__version__,
        'uniform': encoded(exact_uniform), 'mean': encoded(exact_mean),
        'exact_effective_count': encoded(exact_mean * (n + 1)),
        'exact_effective_count_error': encoded(exact_mean * (n + 1) - k),
        'reported_rounded_count': float(mean * np.float32(n + 1)),
        'formed_linear_prefactor': encoded(exact_factor),
        'all_formed_logits_matched_exact_rounding': True,
        'formed_logits_checked': n + 1,
        'maximum_logit': encoded(maximum), 'maximizing_indices': maxima,
        'next_lower_logit_gap': encoded(gap),
        'near_target_stages': nearby,
        'exact_real_softmax_of_formed_logits_target_weight': 'strictly less than 1/5',
        'exact_real_softmax_of_formed_logits_signed_score': 'strictly less than -3/5',
        'numpy_returned_target_weight': encoded(rational(returned[k])),
        'exact_signed_readout_of_returned_weights': encoded(exact_returned_score),
        'numpy_executed_adversarial_readout': encoded(rational(executed_score)),
        'stable_float64_reference_target_weight': float(stable_weights[k]),
        'stable_float64_reference_signed_score': float(stable_score),
        'ideal_real_tail_ratio_upper_bound': '2*exp(-16385)/(1-exp(-16385))',
        'ideal_real_tail_bound_decimal_approximation': str(exact_tail_bound_approx),
        'ideal_real_tail_log10_bound_decimal_approximation': str(log10_tail_bound_approx),
        'reviewed_json_target_row_matches': True,
        'lambda_two_geometric_margin': (math.exp(2) - 3)/(math.exp(2) + 1),
        'limitations': [
            'Exactly one n,k,lambda,pattern was rerun; no independent sweep.',
            'Exact round32 checks parameter/logit stages, not NumPy reduction or exponential kernels.',
            'Stable centered reference is a different arithmetic program.',
            'Real softmax weights are never exactly zero; reference weights equal to 1 reflect float underflow.',
            'Reported rounded count error is not the exact effective count error of the staged mean.',
            'This is a counterexample to one numeric realization, not to the Lean real-arithmetic theorem.'
        ]}
    out_path = args.output
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
    print(json.dumps({'output': str(out_path), 'maximizing_indices': maxima,
                      'executed_score': float(executed_score),
                      'all_formed_logits_matched': True}, indent=2))


if __name__ == '__main__':
    main()
