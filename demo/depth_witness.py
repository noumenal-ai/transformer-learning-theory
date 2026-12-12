#!/usr/bin/env python3
"""Exact rational illustration of the repository's iterated tent-map witness.

This computes finite examples. It does not prove a universal depth separation,
rebuild Lean, model a trained transformer, or establish mathematical novelty.
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
SOURCE_REVISION = 'a8f9406f50220faa43eb70f73d4c3be00c098bec'
SOURCE_FILE = 'TLT_Proofs/TemperedDesignLaw/PolyDepthSeparation.lean'
SOURCE_URL = f'https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/{SOURCE_REVISION}/{SOURCE_FILE}'


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def tent(arity: int, value: Fraction) -> Fraction:
    """polyLap at polyLapIndex, restricted to the unit interval (source 704-716)."""
    if arity < 2 or not 0 <= value <= 1:
        raise ValueError('This illustration requires arity >= 2 and 0 <= value <= 1')
    scaled = arity * value
    lap = min(arity - 1, scaled.numerator // scaled.denominator)
    return scaled - lap if lap % 2 == 0 else lap + 1 - scaled


def iterate(arity: int, depth: int, value: Fraction) -> Fraction:
    for _ in range(depth):
        value = tent(arity, value)
    return value


def point(arity: int, depth: int, value: Fraction) -> dict:
    result = iterate(arity, depth, value)
    # The source uses least-argmax: score ties at one half select route zero.
    return {'x_num': value.numerator, 'x_den': value.denominator,
            'y_num': result.numerator, 'y_den': result.denominator,
            'route': 0 if result >= Fraction(1, 2) else 1}


def build() -> dict:
    conditions = []
    for arity in (2, 3):
        for depth in (1, 2, 3):
            intervals = arity ** depth
            points = [point(arity, depth, Fraction(j, intervals)) for j in range(intervals + 1)]
            midpoints = [point(arity, depth, Fraction(2 * j + 1, 2 * intervals)) for j in range(intervals)]
            changes = sum(a['route'] != b['route'] for a, b in zip(points, points[1:]))
            conditions.append({
                'arity': arity, 'depth': depth, 'd': arity - 1,
                'points': points, 'midpoints': midpoints, 'route_changes': changes,
                'shallower_depth': depth - 1, 'shallower_bound': intervals - 1,
                'shallower_bound_basis': 'Source theorem polyRoute_alternations_le; universal bound not verified by this Python illustration',
            })
    return {
        'schema_version': 1,
        'scope': 'Exact rational evaluation of six finite tent-map witnesses; not a universal proof or a trained-transformer experiment',
        'provenance': {
            'source_commit': SOURCE_REVISION, 'source_file': SOURCE_FILE, 'source_url': SOURCE_URL,
            'map_declarations': ['polyLap', 'polyLapIndex', 'polyTentMap'],
            'route_declarations': ['polyTentRoute_eq', 'polyTentRoute_on_grid'],
            'bound_declaration': 'polyRoute_alternations_le',
            'separation_declaration': 'polyDepthGrade_ssubset_succ',
            'implementation_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        },
        'arithmetic': 'Python fractions.Fraction; exact rationals without floating-point rounding',
        'route_convention': 'route 0 when final value >= 1/2; route 1 otherwise; ties choose 0',
        'prior_art': [
            {'title': 'Benefits of depth in neural networks', 'author': 'Matus Telgarsky', 'year': 2016,
             'url': 'https://proceedings.mlr.press/v49/telgarsky16.html'},
            {'title': 'On the Number of Linear Regions of Deep Neural Networks', 'year': 2014,
             'url': 'https://proceedings.neurips.cc/paper_files/paper/2014/file/fa6f2a469cc4d61a92d96e74617c3d2a-Paper.pdf'},
        ],
        'conditions': conditions,
        'verification': {'method': 'Independent parity oracle on grid points; midpoint value and exact interpolation checks',
                         'grid_points_checked': sum(len(c['points']) for c in conditions),
                         'midpoints_checked': sum(len(c['midpoints']) for c in conditions),
                         'universal_shallower_bound_proved_by_this_script': False},
    }


def check(data: dict) -> None:
    """Check the finite data with a parity oracle, not by reusing tent()."""
    require([(c['arity'], c['depth']) for c in data['conditions']] ==
            [(a, d) for a in (2, 3) for d in (1, 2, 3)], 'Missing or reordered condition')
    grid_count = midpoint_count = 0
    for condition in data['conditions']:
        arity, depth = condition['arity'], condition['depth']
        intervals = arity ** depth
        points, midpoints = condition['points'], condition['midpoints']
        require(len(points) == intervals + 1, 'Wrong grid size')
        require(len(midpoints) == intervals, 'Wrong midpoint size')
        for j, record in enumerate(points):
            require(Fraction(record['x_num'], record['x_den']) == Fraction(j, intervals), 'Wrong grid coordinate')
            require(Fraction(record['y_num'], record['y_den']) == j % 2, 'Grid output does not match parity oracle')
            require(record['route'] == 1 - j % 2, 'Grid route does not match parity oracle')
            grid_count += 1
        for j, record in enumerate(midpoints):
            require(Fraction(record['x_num'], record['x_den']) == Fraction(2 * j + 1, 2 * intervals), 'Wrong midpoint coordinate')
            value = Fraction(record['y_num'], record['y_den'])
            left = Fraction(points[j]['y_num'], points[j]['y_den'])
            right = Fraction(points[j + 1]['y_num'], points[j + 1]['y_den'])
            require(value == Fraction(1, 2) == (left + right) / 2, 'Midpoint disagrees with exact interpolation')
            require(record['route'] == 0, 'Midpoint tie must choose route zero')
            midpoint_count += 1
        actual_changes = sum(a['route'] != b['route'] for a, b in zip(points, points[1:]))
        require(condition['route_changes'] == actual_changes == intervals, 'Wrong observed route-change count')
        require(condition['shallower_depth'] == depth - 1, 'Wrong comparison depth')
        require(condition['shallower_bound'] == intervals - 1, 'Wrong transcription of source bound formula')
        require('not verified' in condition['shallower_bound_basis'], 'Source bound must not be represented as a Python proof')
    require(data['verification']['grid_points_checked'] == grid_count == 59, 'Wrong grid-check denominator')
    require(data['verification']['midpoints_checked'] == midpoint_count == 53, 'Wrong midpoint-check denominator')
    require(data['verification']['universal_shallower_bound_proved_by_this_script'] is False, 'Scope declaration changed')


def negative_controls(data: dict) -> dict:
    mutations = {
        'incorrect_grid_output': lambda d: d['conditions'][0]['points'][0].update(y_num=1),
        'incorrect_route_bit': lambda d: d['conditions'][0]['points'][0].update(route=0),
        'incorrect_midpoint': lambda d: d['conditions'][0]['midpoints'][0].update(y_num=0),
        'incorrect_route_change_count': lambda d: d['conditions'][0].update(route_changes=1),
    }
    outcomes = {}
    for name, mutate in mutations.items():
        corrupted = copy.deepcopy(data)
        mutate(corrupted)
        try:
            check(corrupted)
        except AssertionError:
            outcomes[name] = 'rejected as expected'
        else:
            raise AssertionError(f'Negative control was accepted: {name}')
    return outcomes


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=HERE / 'depth_witness_results.json')
    parser.add_argument('--check', action='store_true', help='Check exact reproduction against the saved output instead of writing it')
    args = parser.parse_args()
    data = build()
    check(data)
    controls = negative_controls(data)
    encoded = (json.dumps(data, indent=2, sort_keys=True) + '\n').encode()
    if args.check:
        require(args.output.read_bytes() == encoded, 'Saved witness does not match exact reproduction')
    else:
        args.output.write_bytes(encoded)
    print(json.dumps({'status': 'passed', 'conditions': 6, 'grid_points_checked': 59,
                      'midpoints_checked': 53, 'negative_controls': controls,
                      'results_sha256': hashlib.sha256(encoded).hexdigest(),
                      'reproduced_saved_output': args.check,
                      'scope': data['scope']}, indent=2))


if __name__ == '__main__':
    main()
