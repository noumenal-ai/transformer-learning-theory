#!/usr/bin/env python3
"""Generate and verify the exact constructive depth-hierarchy source slice."""
from pathlib import Path
import argparse
import hashlib
import json
import subprocess

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'launch/formal-subset'
SOURCE_REV = 'a8f9406f50220faa43eb70f73d4c3be00c098bec'
MATHLIB_REV = '8a178386ffc0f5fef0b77738bb5449d50efeea95'
MODULES = ['MuxHierarchy', 'MuxDepthLadder', 'MuxDepthLadderGeneral', 'MuxWidth',
           'MuxDepthSeparationDim', 'QuadraticExpressivity', 'QuadraticWidth',
           'QuadraticDepth', 'QuadDepthSeparation', 'QuadDepthSeparation3', 'PolyDepthSeparation']


def source(path):
    return subprocess.check_output(['git', '-C', str(ROOT), 'show', f'{SOURCE_REV}:{path}']).decode()


def digest(content):
    return hashlib.sha256(content.encode()).hexdigest()


def generated_files():
    files = {}
    sources = {}
    for name in MODULES:
        path = f'TLT_Proofs/TemperedDesignLaw/{name}.lean'
        original = source(path)
        generated = original
        if name == 'MuxHierarchy':
            generated = generated.replace('import TLT_Proofs.Routing.MeasurableScoreRouting\n', 'import LaunchSupport\n')
            generated = generated.replace('import TLT_Proofs.TemperedDesignLaw.CertificateReal\n', '')
        if name == 'MuxDepthLadder':
            # Normalize only surplus newlines after the complete final namespace command.
            final_command = 'end TLT.TemperedDesignLaw.MuxHierarchy'
            prefix, trailing = original.rsplit(final_command, 1)
            assert trailing and set(trailing) == {'\n'}, 'Unexpected source content after final namespace'
            generated = prefix + final_command + '\n'
            assert original.startswith(generated), 'Terminal normalization changed source content'
            assert set(original[len(generated):]) <= {'\n'}, 'Only terminal newlines may be removed'
            assert generated.endswith(final_command + '\n') and not generated.endswith('\n\n')
            change = 'EOF whitespace only after final namespace; declaration/definition/proof bodies byte-identical'
        else:
            assert ''.join(line for line in original.splitlines(keepends=True) if not line.startswith('import ')) == ''.join(line for line in generated.splitlines(keepends=True) if not line.startswith('import '))
            change = 'imports only; declaration/definition/proof bodies byte-identical' if generated != original else 'whole file byte-identical'
        files[path] = generated
        sources[path] = {'original_sha256': digest(original), 'generated_sha256': digest(generated),
                         'change': change}
        if name == 'MuxDepthLadder':
            sources[path]['terminal_newline_bytes_removed'] = len(original) - len(generated)
    routing_path = 'TLT_Proofs/Routing/MeasurableScoreRouting.lean'
    routing = source(routing_path)
    argmax = routing[routing.index('/-- Predicate: `i` is the least index'):routing.index('/-! ## Item 4: route -/')]
    coord_path = 'TLT_Proofs/TemperedDesignLaw/CertificateReal.lean'
    coords = source(coord_path)
    coord = coords[coords.index('/-- The `d`-dimensional span'):coords.index('/-- **The literal attention score')]
    files['LaunchSupport.lean'] = ('/-\nCopyright (c) 2026 Dhruv Gupta. All rights reserved.\nReleased under Apache 2.0 license as described in the file LICENSE.\nAuthors: Dhruv Gupta\n-/\nimport Mathlib.Analysis.Convex.Topology\nimport Mathlib.LinearAlgebra.Dimension.Finrank\nimport Mathlib.Tactic\n\nopen Classical\nopen Set\n\n' + argmax + '\nnoncomputable section\n\nnamespace TLT.TemperedDesignLaw\n\n' + coord + '\nend TLT.TemperedDesignLaw\n')
    sources['LaunchSupport.lean'] = {'generated_sha256': digest(files['LaunchSupport.lean']), 'extracts': [
        {'source':routing_path, 'source_sha256':digest(routing), 'first_line':routing[:routing.index(argmax)].count('\n')+1, 'last_line':routing[:routing.index(argmax)+len(argmax)].count('\n'), 'extract_sha256':digest(argmax)},
        {'source':coord_path, 'source_sha256':digest(coords), 'first_line':coords[:coords.index(coord)].count('\n')+1, 'last_line':coords[:coords.index(coord)+len(coord)].count('\n'), 'extract_sha256':digest(coord)}], 'change':'exact original blocks with original namespaces; new Mathlib-only imports'}
    files['lakefile.lean'] = f'''import Lake
open Lake DSL
package launchFormalSubset where
  leanOptions := #[⟨`autoImplicit, false⟩]
  moreLeanArgs := #["-j2"]
require mathlib from git "https://github.com/leanprover-community/mathlib4" @ "{MATHLIB_REV}"
lean_lib LaunchSupport
lean_lib TLT_Proofs
lean_lib Audit
'''
    files['lean-toolchain'] = 'leanprover/lean4:v4.29.0\n'
    files['LICENSE'] = source('LICENSE')
    files['CITATION.cff'] = source('CITATION.cff')
    files['.gitignore'] = '.lake/\n'
    declarations = ['polyDepthGrade_ssubset_succ', 'polyDepthGrade_succ_subset', 'polyTentRouteFn_mem_grade', 'polyTentRouteFn_not_mem_grade', 'polyRoute_alternations_le', 'polyTentRoute_alternations_eq']
    files['Audit.lean'] = 'import TLT_Proofs.TemperedDesignLaw.PolyDepthSeparation\n\n' + '\n'.join(f'#check TLT.TemperedDesignLaw.{name}\n#print axioms TLT.TemperedDesignLaw.{name}\n' for name in declarations) + '\n#print TLT.TemperedDesignLaw.PolyMuxLayer\n#print TLT.TemperedDesignLaw.polyDepthGrade\n'
    files['SOURCE_MAP.json'] = json.dumps({'source_repository':'https://github.com/Zetetic-Dhruv/transformer-learning-theory','source_commit':SOURCE_REV,'mathlib_commit':MATHLIB_REV,'lean_toolchain':'leanprover/lean4:v4.29.0','declarations':[f'TLT.TemperedDesignLaw.{name}' for name in declarations],'files':sources,'lean_options':{'autoImplicit':False},'support_context':'Original namespaces and noncomputable section for the coordinate-span block are preserved.','scope':'Constructive routing-depth hierarchy only. Does not rebuild the original import closure or certify the TorchLean transformer implementation.'},indent=2,sort_keys=True)+'\n'
    return files


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('command', choices=['generate','verify'])
    args=parser.parse_args()
    files=generated_files()
    for path, content in files.items():
        target=OUT/path
        if args.command=='generate':
            target.parent.mkdir(parents=True,exist_ok=True)
            target.write_text(content)
        elif not target.is_file() or target.read_bytes()!=content.encode():
            raise SystemExit(f'Source slice differs from its pinned generation: {path}')
    print(json.dumps({'status':'PASS','operation':args.command,'files':len(files),'unchanged_complete_modules':9,'modules_with_imports_only_changed':1,'modules_with_terminal_whitespace_only_changed':1,'exact_support_extracts':2,'source_commit':SOURCE_REV},indent=2))


if __name__=='__main__':
    main()
