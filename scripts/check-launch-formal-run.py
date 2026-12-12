#!/usr/bin/env python3
"""Run one bounded CPU-only formal check stage and retain its exact output."""
from pathlib import Path
import argparse
import json
import os
import signal
import subprocess
import time

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = ROOT / 'launch/formal-subset'
LOGS = ROOT / 'launch/evidence/formal-subset-checks'
STAGES = {
    'update': ['update'],
    'cache': ['exe', 'cache', 'get', 'Mathlib.Tactic',
              'Mathlib.Analysis.Convex.Topology', 'Mathlib.LinearAlgebra.Dimension.Finrank',
              'Mathlib.Data.List.Destutter', 'Mathlib.Data.List.NodupEquivFin'],
    'build': ['build', 'Audit'],
    'report': ['env', 'lean', '-j2', 'Audit.lean'],
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('stage', choices=STAGES)
    parser.add_argument('--timeout', type=int, default=600)
    args = parser.parse_args()
    if not 1 <= args.timeout <= 600:
        parser.error('Stage timeout must be 1..600 seconds')
    prefix = ['mise', 'exec', 'ubi:leanprover/elan', '--', 'elan', 'run',
              'leanprover/lean4:v4.29.0', 'lake']
    commands = [prefix + STAGES[args.stage]]
    if args.stage == 'build':
        modules = ['LaunchSupport'] + [f'TLT_Proofs.TemperedDesignLaw.{name}' for name in
            ['MuxHierarchy', 'MuxDepthLadder', 'MuxDepthLadderGeneral', 'MuxWidth',
             'MuxDepthSeparationDim', 'QuadraticExpressivity', 'QuadraticWidth',
             'QuadraticDepth', 'QuadDepthSeparation', 'QuadDepthSeparation3', 'PolyDepthSeparation']] + ['Audit']
        commands = [prefix + ['build', '+' + module] for module in modules]
    env = os.environ.copy()
    env.update({'LEAN_NUM_THREADS':'2', 'MATHLIB_NO_CACHE_ON_UPDATE':'1'})
    LOGS.mkdir(parents=True, exist_ok=True)
    start = time.monotonic()
    timed_out = False
    code = 0
    with (LOGS / f'{args.stage}.log').open('w') as log:
        for command in commands:
            log.write('$ ' + ' '.join(command) + '\n')
            log.flush()
            remaining = args.timeout - (time.monotonic() - start)
            if remaining <= 0:
                timed_out = True
                code = 124
                break
            process = subprocess.Popen(command, cwd=PACKAGE, env=env, stdout=log,
                                       stderr=subprocess.STDOUT, start_new_session=True)
            try:
                code = process.wait(timeout=remaining)
            except subprocess.TimeoutExpired:
                timed_out = True
                os.killpg(process.pid, signal.SIGTERM)
                try:
                    code = process.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    os.killpg(process.pid, signal.SIGKILL)
                    code = process.wait()
            if code != 0 or timed_out:
                break
    result = {'stage':args.stage, 'commands':commands, 'directory':'launch/formal-subset',
              'exit_code':code, 'timed_out':timed_out, 'wall_limit_seconds':args.timeout,
              'elapsed_seconds':round(time.monotonic()-start,2), 'requested_lean_num_threads_env':2,
              'explicit_compiler_thread_flag':'-j2' if args.stage in {'build','report'} else None,
              'selected_module_scheduling':'sequential' if args.stage == 'build' else None,
              'paid_compute_used':False, 'status':'PASS' if code == 0 and not timed_out else 'FAILED'}
    (LOGS / f'{args.stage}.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))
    raise SystemExit(0 if result['status']=='PASS' else 1)


if __name__ == '__main__':
    main()
