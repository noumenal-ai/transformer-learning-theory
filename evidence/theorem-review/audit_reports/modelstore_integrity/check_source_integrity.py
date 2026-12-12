#!/usr/bin/env python3
"""Read-only integrity check of the privately supplied theorem source package."""
import hashlib
import json
from collections import Counter
from pathlib import Path, PurePosixPath

SOURCE = Path('/workspace/scratch/72b46a5b00a8/theorem_source_review/source/Theorem-source-package')
OUT = Path(__file__).resolve().parent


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def git_hash(kind, data):
    return hashlib.sha1(kind.encode() + b' ' + str(len(data)).encode() + b'\0' + data).hexdigest()


def check_record(path, record, blob_key='git_blob'):
    data = path.read_bytes()
    errors = []
    if 'bytes' in record and len(data) != record['bytes']:
        errors.append('bytes')
    if 'sha256' in record and sha256(data) != record['sha256']:
        errors.append('sha256')
    if blob_key in record and git_hash('blob', data) != record[blob_key]:
        errors.append('git_blob')
    return errors


def tree_hashes(records):
    root = {}
    for record in records:
        parts = PurePosixPath(record['path']).parts
        node = root
        for part in parts[:-1]:
            node = node.setdefault(part, {})
        assert parts[-1] not in node, record['path']
        node[parts[-1]] = (record['mode'], record.get('git_blob', record.get('sha')))
    hashes = {}
    def visit(node, path):
        entries = []
        for name, value in node.items():
            if isinstance(value, dict):
                oid = visit(value, (path + '/' + name).lstrip('/'))
                entries.append((name + '/', b'40000 ' + name.encode() + b'\0' + bytes.fromhex(oid)))
            else:
                mode, oid = value
                entries.append((name, mode.encode() + b' ' + name.encode() + b'\0' + bytes.fromhex(oid)))
        content = b''.join(entry for _, entry in sorted(entries, key=lambda item: item[0].encode()))
        hashes[path] = git_hash('tree', content)
        return hashes[path]
    visit(root, '')
    return hashes


def main():
    report = {}
    manifest = json.loads((SOURCE/'MANIFEST.json').read_text())
    sources = json.loads((SOURCE/'SOURCES.json').read_text())
    actual = {p.relative_to(SOURCE).as_posix() for p in SOURCE.rglob('*') if p.is_file()}
    report['actual_files'] = len(actual)
    report['manifest_entries'] = len(manifest)
    report['manifest_mismatches'] = {name: errors for name, record in manifest.items()
        if (errors := check_record(SOURCE/name, record))}
    report['manifest_unlisted_files'] = sorted(actual - set(manifest))
    sums = {}
    for line in (SOURCE/'SHA256SUMS').read_text().splitlines():
        digest, name = line.split(None, 1)
        name = name.strip()
        assert name not in sums, name
        sums[name] = digest
    report['sha256sum_entries'] = len(sums)
    report['sha256sum_mismatches'] = [n for n, h in sums.items() if sha256((SOURCE/n).read_bytes()) != h]
    report['sha256sum_unlisted_files'] = sorted(actual-set(sums))
    records = sources['source_files']
    report['source_files'] = len(records)
    report['source_groups'] = dict(Counter(PurePosixPath(r['archive_path']).parts[0] for r in records))
    report['lean_files_by_group'] = dict(Counter(PurePosixPath(r['archive_path']).parts[0] for r in records if r['archive_path'].endswith('.lean')))
    report['source_commits'] = dict(Counter(r['source_commit'] for r in records))
    report['source_paths_unique'] = len({r['archive_path'] for r in records}) == len(records)
    report['source_record_mismatches'] = {r['archive_path']: errors for r in records
        if (errors := check_record(SOURCE/r['archive_path'], r))}
    report['source_path_mapping_mismatches'] = [r['archive_path'] for r in records if
        r['archive_path'] != ('internal-54ab74c/' + r['repository_path'] if r['source_commit'] == sources['internal']['commit']
            else 'torchlean-lean4.29-896f651/' + r['repository_path'].removeprefix('neural-networks/'))]
    src_names = {r['archive_path'] for r in records}
    report['unrecorded_files_under_source_roots'] = sorted(n for n in actual if
        n.startswith(('internal-54ab74c/', 'torchlean-lean4.29-896f651/')) and n not in src_names)
    historical = json.loads((SOURCE/'reports/torchlean-historical-file-manifest.json').read_text())
    hist = historical['files']
    report['historical_manifest_mismatches'] = {r['path']: errors for r in hist if
        (errors := check_record(SOURCE/'torchlean-lean4.29-896f651'/r['path'], r))}
    reconstructed = tree_hashes(hist)
    report['historical_tree_reconstructed'] = reconstructed['']
    report['historical_tree_matches_record'] = reconstructed[''] == historical['tree']
    public = json.loads((SOURCE/'reports/torchlean-public-base-tree.json').read_text())
    base = {r['path']:r for r in public['tree'] if r['type'] == 'blob'}
    hmap = {r['path']:r for r in hist}
    shared = sorted(set(base) & set(hmap))
    report['public_base_comparison'] = {
        'base_blob_records': len(base), 'historical_files':len(hist),
        'shared':len(shared), 'shared_blob_mismatches':[n for n in shared if base[n]['sha'] != hmap[n]['git_blob']],
        'added':sorted(set(hmap)-set(base)), 'omitted':sorted(set(base)-set(hmap)),
        'source_of_base_records':'Supplied public API response; not independently retrieved in this audit.'}
    base_trees = tree_hashes(list(base.values()))
    report['public_tree_record_internal_mismatches'] = [r['path'] for r in public['tree'] if r['type']=='tree' and base_trees.get(r['path']) != r['sha']]
    report['public_root_tree_reconstructed_from_records'] = base_trees['']
    report['public_api_sha_field'] = public['sha']
    report['public_api_sha_equals_reconstructed_tree'] = public['sha'] == base_trees['']
    public_commit = json.loads((OUT/'public_base_commit_metadata.json').read_text())
    report['independently_read_public_commit_tree_matches'] = (public_commit['commit'] == sources['historical_torchlean']['upstream_base_commit'] and public_commit['tree'] == base_trees[''])
    report['public_sha_field_explanation'] = 'The supplied API sha field is the requested public commit identifier. Its independently read commit object points to the reconstructed root tree; it is not a source mismatch.'
    comparison = json.loads((SOURCE/'reports/torchlean-tree-comparison.json').read_text())
    closure = comparison['nn_closure']
    report['historical_nn_closure_files'] = len(closure)
    report['historical_nn_closure_mismatches'] = {name:errors for name,record in closure.items() if
        (errors:=check_record(SOURCE/'torchlean-lean4.29-896f651'/record['path'], record))}
    report['omitted_public_files_in_nn_closure'] = sorted(set(report['public_base_comparison']['omitted']) & {r['path'] for r in closure.values()})
    selected = json.loads((SOURCE/'reports/MODEL_STORE_54AB_INVENTORY.json').read_text())
    report['selected_modelstore_closure_count'] = len(selected['files'])
    report['selected_modelstore_closure_mismatches'] = {r['path']:errors for r in selected['files'] if
        (errors:=check_record(SOURCE/'internal-54ab74c'/r['path'],r,'blob_sha1'))}
    report['selected_configuration_mismatches'] = {name:errors for name,r in selected['configuration_files'].items() if
        (errors:=check_record(SOURCE/'internal-54ab74c'/r['path'],r,'blob_sha1'))}
    report['selected_declaration_hash_mismatches'] = []
    for record in selected['selected_declarations']:
        lines = (SOURCE/'internal-54ab74c'/record['path']).read_bytes().splitlines(keepends=True)
        declaration = b''.join(lines[record['start_line']-1:record['end_line']])
        if sha256(declaration) != record['source_declaration_sha256']:
            report['selected_declaration_hash_mismatches'].append(record['name'])
    earlier = json.loads((SOURCE/'reports/MODEL_STORE_SOURCE_INVENTORY.json').read_text())
    report['older_inventory_revision'] = earlier['source_commit']
    report['older_inventory_differs_from_selected_source'] = [r['path'] for r in earlier['files'] if
        check_record(SOURCE/'internal-54ab74c'/r['path'],r,'blob_sha1')]
    report['verification_boundary'] = ('All byte/blob/tree checks use supplied identities. A matching Git blob identifies content, not repository ownership or commit ancestry. '
        'The full historical subtree tree is reconstructed, but no authenticated private commit object/ancestry has been independently fetched. '
        'The partial internal export cannot reconstruct its whole monorepo tree. Remote access and manuscript correspondence remain separately reported facts.')
    (OUT/'source_integrity.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))


if __name__ == '__main__':
    main()
