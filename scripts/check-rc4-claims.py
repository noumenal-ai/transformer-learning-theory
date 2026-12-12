#!/usr/bin/env python3
"""Check RC4 sentence mapping and evidence identity without executing imported code."""
import csv
import hashlib
from html.parser import HTMLParser
import json
from pathlib import Path
import re
import zipfile

ROOT = Path(__file__).resolve().parents[1]
VOID = {'img', 'meta', 'link', 'input', 'br', 'hr', 'source', 'wbr'}


class Claims(HTMLParser):
    def __init__(self):
        super().__init__()
        self.stack = []
        self.groups = {}

    def handle_starttag(self, tag, attributes):
        claim = dict(attributes).get('data-claim')
        current = claim or (self.stack[-1][1] if self.stack else None)
        if claim:
            assert claim not in self.groups, claim
            self.groups[claim] = []
        if current:
            self.groups[current].append(' ')
        if tag not in VOID:
            self.stack.append((tag, current))

    def handle_endtag(self, tag):
        if self.stack:
            assert self.stack[-1][0] == tag, (tag, self.stack[-1])
            self.stack.pop()

    def handle_data(self, data):
        if self.stack and self.stack[-1][1]:
            self.groups[self.stack[-1][1]].append(data)


def main():
    page = Claims()
    page.feed((ROOT / 'launch/site/index.html').read_text())
    groups = {key: ' '.join(''.join(value).split()) for key, value in page.groups.items()}
    with (ROOT / 'launch/evidence/PAGE_CLAIMS.csv').open(newline='') as handle:
        rows = list(csv.DictReader(handle))
    ids = [row['page_claim_id'] for row in rows]
    assert len(ids) == len(set(ids))
    assert set(groups) <= {key.split('.')[0] for key in ids}
    new = [row for row in rows if re.match(r'R\d+\.', row['page_claim_id'])]
    assert {row['page_claim_id'].split('.')[0] for row in new} == {f'R{i:02}' for i in range(1, 20)}
    hashes = set()
    for row in new:
        group = row['page_claim_id'].split('.')[0]
        assert row['exact_sentence_or_display'] in groups[group], row['page_claim_id']
        for name in row['evidence'].split('; '):
            assert (ROOT / 'launch' / name).is_file(), name
        for name, digest in re.findall(r'([^; ]+):sha256:([a-f0-9]{64})', row['source_revision_or_sha256']):
            assert hashlib.sha256((ROOT / 'launch' / name).read_bytes()).hexdigest() == digest, name
            hashes.add((name, digest))
        assert all(row.values()), row['page_claim_id']
    for group in {row['page_claim_id'].split('.')[0] for row in new}:
        segments = [row['exact_sentence_or_display'] for row in new if row['page_claim_id'].split('.')[0] == group]
        assert ' '.join(segments) == groups[group], group
    metadata = next(row for row in rows if row['page_claim_id'] == 'M01')
    assert 'PUBLIC RELEASE' in metadata['exact_sentence_or_display']
    assert 'LOCAL RC2' not in metadata['exact_sentence_or_display']
    bundle = ROOT / 'launch/evidence/theorem-review'
    archive = bundle / 'Noumenal_Theorem_Review_Package.zip'
    assert hashlib.sha256(archive.read_bytes()).hexdigest() == '6d0ec0bed072ea8455cd4568257dfbe413db93bec83964928e96fe3f87092174'
    with zipfile.ZipFile(archive) as z:
        members = [x for x in z.infolist() if not x.is_dir()]
        assert len(members) == 313
        for item in members:
            assert (bundle / item.filename).read_bytes() == z.read(item), item.filename
    result = {
        'status': 'PASS', 'date': '2026-12-12', 'page_claim_groups': len(groups),
        'sentence_ledger_rows': len(rows), 'new_sentence_or_display_rows': len(new),
        'new_groups_with_complete_text_coverage': 19, 'unique_evidence_hashes_checked': len(hashes),
        'review_members_byte_identical': len(members),
        'scope': 'Text coverage, evidence-path/hash integrity and imported byte identity; theorem semantics separately reviewed against supplied declarations and logs.',
    }
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    main()
