#!/usr/bin/env python3
"""Exact-rational checks for an explanatory rendering of the formal tent witness.

This finite check is not a proof of the all-depth theorem or an LLM experiment.
The formulas are read from PolyDepthSeparation.lean at the pinned revision below.
"""
import argparse
from fractions import Fraction
import json
from pathlib import Path

SOURCE_REVISION = 'a8f9406f50220faa43eb70f73d4c3be00c098bec'


def fold(d, value):
    """polyLap/polyLapIndex formula, independently from nearest-anchor scoring."""
    branch = min(d, ((d + 1) * value).numerator // ((d + 1) * value).denominator)
    return ((d + 1) * value - branch if branch % 2 == 0
            else branch + 1 - (d + 1) * value)


def gate_layer(d, value):
    """Literal scores and affine branches of polyTentLayer; least index wins ties."""
    scores = [-((d + 1) * value - (Fraction(i) + Fraction(1, 2))) ** 2
              for i in range(d + 1)]
    branch = max(range(d + 1), key=lambda i: scores[i])
    return ((d + 1) * value - branch if branch % 2 == 0
            else branch + 1 - (d + 1) * value)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path,
                        default=Path(__file__).with_name('tent_display_results.json'))
    args = parser.parse_args()
    cases = []
    checked = 0
    for d in (1, 2):
        for depth in (1, 2, 3):
            count = (d + 1) ** depth
            points = []
            for j in range(count + 1):
                value = Fraction(j, count)
                original = value
                for _ in range(depth):
                    assert fold(d, value) == gate_layer(d, value)
                    value = gate_layer(d, value)
                assert value == j % 2
                route = 0 if value >= Fraction(1, 2) else 1
                assert route == (1 if j % 2 == 0 else 0)
                points.append({'input': str(original), 'carrier': str(value), 'route': route})
                checked += 1
            changes = sum(a['route'] != b['route'] for a, b in zip(points, points[1:]))
            assert changes == count
            cases.append({'d': d, 'branch_count': d + 1, 'depth': depth,
                          'route_changes': changes, 'points': points})
    result = {'status': 'PASS', 'source_revision': SOURCE_REVISION,
              'source': 'TLT_Proofs/TemperedDesignLaw/PolyDepthSeparation.lean',
              'scope': 'Finite exact-rational display checks only; not an all-depth proof or model evaluation.',
              'arithmetic': 'Python fractions.Fraction; no floating-point approximation',
              'checked_grid_points': checked, 'cases': cases}
    args.output.write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
    print(json.dumps({'status': result['status'], 'cases': len(cases),
                      'checked_grid_points': checked, 'output': str(args.output)}))


if __name__ == '__main__':
    main()
