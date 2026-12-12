#!/usr/bin/env python3
"""Diagnostics for the recovered HeadDepth symmetric-function lookup witness.

This is a NumPy implementation of the source's reduced query equations, not a
trained network or a verification of a particular GPU/IEEE execution kernel.
The centered-logit control is a different floating-point arithmetic program.
"""
from pathlib import Path
import argparse
import hashlib
import itertools
import json
import math
from fractions import Fraction
import numpy as np


def weights(z, dtype):
    z = np.asarray(z, dtype=dtype)
    e = np.exp(z - np.max(z))
    return e / np.sum(e, dtype=dtype)


def bits_with_count(n, k, pattern):
    bits = np.zeros(n + 1)
    if k:
        if pattern == 'prefix': bits[:k] = 1
        elif pattern == 'suffix': bits[n-k:n] = 1
        elif pattern == 'spread': bits[(np.arange(k) * n) // k] = 1
        else: raise ValueError(pattern)
    assert bits[-1] == 0 and int(bits.sum()) == k
    return bits


def source_logits(bits, lam, dtype):
    n = len(bits) - 1
    j = np.arange(n + 1, dtype=dtype)
    # Bottom uniform attention at the query position, with one zero query token.
    uniform = np.ones(n + 1, dtype=dtype) / dtype(n + 1)
    mean = np.sum(uniform * bits.astype(dtype), dtype=dtype)
    # Parameter construction and evaluation are explicit NumPy operations.
    lam = dtype(lam)
    linear = dtype(2) * lam * dtype(n + 1) * j
    quadratic = -lam * (j * j)
    logits = linear * mean + quadratic
    return logits, float(mean), float(mean * dtype(n + 1))


def one_case(n, k, lam, dtype, pattern, mode):
    bits = bits_with_count(n, k, pattern)
    raw, stored_mean, recovered_count = source_logits(bits, lam, dtype)
    effective_count_exact = Fraction.from_float(stored_mean) * (n + 1)
    if mode == 'source_staged': z = raw
    elif mode == 'centered_control':
        # Mathematically equal up to a shared shift only in exact arithmetic.
        j = np.arange(n + 1, dtype=dtype)
        z = -dtype(lam) * ((j - dtype(recovered_count)) ** 2)
    else: raise ValueError(mode)
    w = weights(z, dtype)
    real_returned = w.astype(np.float64)
    other_mass = float(real_returned.sum() - real_returned[k])
    worst_returned_margin = float(real_returned[k] - other_mass)
    # One explicit adversarial label profile: +1 at the correct count, -1 elsewhere.
    labels = -np.ones(n + 1, dtype=dtype); labels[k] = 1
    score = float(np.sum(labels * w, dtype=dtype))
    return {'n_bits': n, 'count': k, 'lambda': float(lam), 'dtype': np.dtype(dtype).name,
            'pattern': pattern, 'arithmetic': mode, 'stored_mean': stored_mean,
            'rounded_reconstructed_count': recovered_count,
            'absolute_rounded_reconstructed_count_error': abs(recovered_count-k),
            'effective_count_as_float64': float(effective_count_exact),
            'exact_effective_count_numerator': effective_count_exact.numerator,
            'exact_effective_count_denominator': effective_count_exact.denominator,
            'absolute_effective_count_error': float(abs(effective_count_exact-k)),
            'correct_attention_weight': float(w[k]),
            'worst_exact_readout_margin_for_returned_weights': worst_returned_margin,
            'executed_adversarial_readout': score,
            'positive_for_adversarial_labels': score > 0,
            'logit_argmax': int(np.argmax(z)),
            'equal_max_logits': int(np.sum(z == z.max())),
            'max_abs_formed_logit': float(np.max(np.abs(z)))}


def exhaustive_small_profiles():
    results = []
    for n in range(0, 8):
        profiles = np.array(list(itertools.product((-1., 1.), repeat=n+1)))
        minimum = math.inf
        identities = 0
        for values in itertools.product((0., 1.), repeat=n):
            bits = np.array(values + (0.,)); k = int(bits.sum())
            z, _, _ = source_logits(bits, 2., np.float64)
            w = weights(z, np.float64)
            signed = profiles[:, k] * (profiles @ w)
            computed = float(signed.min())
            expected = float(w[k] - (w.sum() - w[k]))
            assert abs(computed - expected) < 2e-14
            assert computed > .5
            minimum = min(minimum, computed)
            identities += len(profiles)
        results.append({'n_bits': n, 'input_vectors': 2**n,
                        'symmetric_label_profiles': 2**(n+1),
                        'input_profile_pairs': identities,
                        'minimum_signed_score': minimum})
    return results


def controlled_perturbations():
    rows = []
    n, k, lam = 128, 64, 2.
    j = np.arange(n+1, dtype=np.float64)
    for epsilon, eta in [(0., 0.), (.05, .01), (.1, .02), (.2, .05), (.25, 0.), (.49, 0.), (.5, 0.)]:
        # Adversarial score perturbation raises every competitor and lowers the target.
        error = np.full(n+1, eta); error[k] = -eta
        z = -lam * (j - (k+epsilon))**2 + error
        w = weights(z, np.float64)
        tail_ratio = float((w.sum()-w[k])/w[k])
        if epsilon < .5:
            bound = 2*math.exp(2*eta)/math.expm1(lam*(1-2*epsilon))
            assert tail_ratio <= bound + 2e-13
            certified = bound < 1
            lower_margin = (1-bound)/(1+bound)
        else: bound=None; certified=False; lower_margin=None
        rows.append({'n_bits':n,'count':k,'lambda':lam,'count_error':epsilon,
                     'per_logit_error_bound':eta,'tail_ratio':tail_ratio,
                     'proposed_geometric_upper_bound':bound,
                     'bound_certifies_positive_margin':certified,
                     'bound_signed_margin':lower_margin,'actual_signed_margin':float(2*w[k]-1)})
    return rows


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,default=Path(__file__).with_name('gaussian_lookup_results.json'))
    args=parser.parse_args()
    rows=[]
    for n in [2,4,8,16,32,64,128,512,4096,16384,65536]:
        counts=list(range(n+1)) if n<=128 else sorted({0,1,n//2,n-1,n})
        patterns=['prefix'] if n<=128 else ['prefix','suffix','spread']
        for dtype in [np.float32,np.float64]:
            for lam in [2.,float(n+1)]:
                for pattern in patterns:
                    for k in counts:
                        for mode in ['source_staged','centered_control']:
                            rows.append(one_case(n,k,lam,dtype,pattern,mode))
    summary=[]
    for n in sorted({r['n_bits'] for r in rows}):
        for dtype in ['float32','float64']:
            for lam in [2.,float(n+1)]:
                for mode in ['source_staged','centered_control']:
                    cases=[r for r in rows if r['n_bits']==n and r['dtype']==dtype and r['lambda']==lam and r['arithmetic']==mode]
                    summary.append({'n_bits':n,'dtype':dtype,'lambda':lam,'arithmetic':mode,
                        'count_coverage':'all counts; prefix pattern' if n<=128 else 'five declared counts; three patterns',
                        'cases':len(cases),'failed_adversarial_cases':sum(not r['positive_for_adversarial_labels'] for r in cases),
                        'minimum_returned_weight_margin':min(r['worst_exact_readout_margin_for_returned_weights'] for r in cases),
                        'maximum_rounded_reconstructed_count_error':max(r['absolute_rounded_reconstructed_count_error'] for r in cases),
                        'maximum_effective_count_error':max(r['absolute_effective_count_error'] for r in cases)})
    result={'status':'source-supported exploratory numerical diagnostics; no training or novelty claim',
        'source_revision':'54ab74cfc5c3b905f36efe60740b3f5531fe7d42',
        'source_file':'transformer-program/head-depth/HeadDepth/Symmetric.lean',
        'source_helpers':['lookup_bottom_query','topForm','lookup_logit','lookup_score','realizable_symm_two'],
        'source_parameter':'lambda=n+1', 'tested_refinement':'lambda=2',
        'precision_scope':'NumPy execution of reduced source equations; no GPU/IEEE kernel certificate.',
        'centered_control_scope':'Different floating-point program; includes an extra rounded reconstruction of the count, then centers before squaring. Mathematically shift-equivalent in exact real arithmetic only.',
        'resource_scope':'The canonical realization has O(n) feature width and stores the n+1 labels in its readout; parameters are size-dependent and logits can be O(lambda*n^2). Constant lambda does not bound score magnitudes.',
        'environment':{'numpy':np.__version__,'device':'CPU','training':False,'paid_services':False},
        'implementation_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        'lambda_two_geometric_margin':(math.exp(2)-3)/(math.exp(2)+1),
        'exhaustive_small_profiles':exhaustive_small_profiles(),
        'controlled_perturbations':controlled_perturbations(),'summaries':summary,'cases':rows}
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
    print(json.dumps({'output':str(args.output),'cases':len(rows),'exhaustive_profile_pairs':sum(x['input_profile_pairs'] for x in result['exhaustive_small_profiles']),
        'lambda_two_geometric_margin':result['lambda_two_geometric_margin'],
        'large_float32_source_failures':[s for s in summary if s['dtype']=='float32' and s['arithmetic']=='source_staged' and s['failed_adversarial_cases']]},indent=2))

if __name__=='__main__':main()
