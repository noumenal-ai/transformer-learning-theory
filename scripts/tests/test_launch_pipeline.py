#!/usr/bin/env python3
"""CPU end-to-end regression checks for local build and publication boundaries."""
import functools
import hashlib
import importlib.util
import json
import io
import tarfile
from pathlib import Path
import subprocess
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer
from unittest.mock import patch
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parents[2]


def module(name, filename):
    spec = importlib.util.spec_from_file_location(name, ROOT / 'scripts' / filename)
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


build = module('build_launch', 'build-launch.py')
preview = module('preview_launch', 'preview-launch.py')
publish = module('publish_launch', 'prepare-launch-publication.py')


class LaunchPipelineTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name) / 'repo'
        self.root.mkdir()
        self.run_git('init', '-q')
        self.run_git('config', 'user.name', 'Local regression fixture')
        self.run_git('config', 'user.email', 'fixture@example.invalid')
        self.files = {
            'index.html': '<a href="presentation-and-query/">original</a>',
            'presentation-and-query/index.html': 'original article, exact bytes\n',
            'docs/index.html': '<script src="asset.js"></script>',
            'docs/asset.js': 'const documented = true;\n',
            '.nojekyll': '',
        }
        for name, content in self.files.items():
            self.put(name, content)
        self.run_git('add', '.')
        self.run_git('commit', '-qm', 'fixture: published tree')
        self.base = self.run_git('rev-parse', 'HEAD').strip()
        self.run_git('checkout', '-qb', 'launch')
        self.put('launch/site/index.html', '<a href="demo/results.json">launch</a>')
        self.put('launch/site/style.css', 'body { color: #111; }')
        self.put('launch/demo/results.json', '{"verified": true}\n')
        self.put('launch/evidence/REPRODUCE.md', 'CPU reproduction instructions.\n')
        self.put('launch/source/presentation-and-query.pdf', 'PDF fixture')
        self.put('LICENSE', 'original license')
        self.put('CITATION.cff', 'authors: [Original author]')
        self.put('.gitignore', '.launch-release/\n')
        self.run_git('add', '.')
        self.run_git('commit', '-qm', 'feat: launch fixture')
        self.root_patch = patch.object(build, 'ROOT', self.root)
        self.base_patch = patch.object(build, 'PUBLISHED_REV', self.base)
        self.root_patch.start()
        self.base_patch.start()
        self.addCleanup(self.root_patch.stop)
        self.addCleanup(self.base_patch.stop)
        self.output = Path(self.temp.name) / 'site'

    def run_git(self, *args):
        return subprocess.check_output(['git', '-C', str(self.root), *args], text=True)

    def put(self, name, contents):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(contents)

    def test_article_and_all_api_assets_survive_rebuild(self):
        before = self.run_git('show-ref')
        manifest = build.build(self.output)
        for name, expected in self.files.items():
            if name != 'index.html':
                self.assertEqual((self.output / name).read_text(), expected)
        self.assertEqual((self.output / 'original-index.html').read_text(), self.files['index.html'])
        self.assertEqual(manifest['preserved_file_count'], len(self.files) - 1)
        self.assertEqual(before, self.run_git('show-ref'))
        self.assertEqual('', self.run_git('status', '--porcelain'))
        self.assertEqual(manifest, build.build(self.output))

    def test_overlaid_article_change_is_rejected(self):
        self.put('launch/site/presentation-and-query/index.html', 'unintended replacement')
        with self.assertRaisesRegex(RuntimeError, 'preserved public route'):
            build.build(self.output)
        self.assertFalse(self.output.exists())

    def test_arbitrary_output_directory_is_not_deleted(self):
        self.output.mkdir()
        (self.output / 'keep').write_text('user data')
        with self.assertRaisesRegex(RuntimeError, 'unowned directory'):
            build.build(self.output)
        self.assertEqual((self.output / 'keep').read_text(), 'user data')

    def test_output_symlink_is_rejected_without_touching_target(self):
        target = Path(self.temp.name) / 'owned-target'
        target.mkdir()
        (target / build.MARKER).write_text('Owned by scripts/build-launch.py\n')
        (target / 'keep').write_text('existing output')
        self.output.symlink_to(target, target_is_directory=True)
        with self.assertRaisesRegex(RuntimeError, 'symlink'):
            build.build(self.output)
        self.assertEqual((target / 'keep').read_text(), 'existing output')

    def test_symlinked_marker_does_not_grant_directory_ownership(self):
        self.output.mkdir()
        marker = Path(self.temp.name) / 'marker'
        marker.write_text('Owned by scripts/build-launch.py\n')
        (self.output / build.MARKER).symlink_to(marker)
        (self.output / 'keep').write_text('user data')
        with self.assertRaisesRegex(RuntimeError, 'unowned directory'):
            build.build(self.output)
        self.assertEqual((self.output / 'keep').read_text(), 'user data')

    def test_source_input_directory_cannot_be_build_output(self):
        self.put('launch/site/' + build.MARKER, 'Owned by scripts/build-launch.py\n')
        with self.assertRaisesRegex(RuntimeError, 'source input'):
            build.build(self.root / 'launch/site')
        self.assertEqual((self.root / 'launch/site/index.html').read_text(), '<a href="demo/results.json">launch</a>')

    def test_ignored_file_cannot_enter_release_candidate(self):
        self.put('.gitignore', '.launch-release/\nlaunch/site/ignored.tmp\n')
        self.run_git('add', '.gitignore')
        self.run_git('commit', '-qm', 'fixture: ignored input')
        self.put('launch/site/ignored.tmp', 'not in reviewed source commit')
        self.assertEqual('', self.run_git('status', '--porcelain'))
        with patch.object(publish, 'builder', build):
            with self.assertRaisesRegex(RuntimeError, 'committed source'):
                publish.prepare(self.root / '.launch-release')

    def make_archive(self, extra=None, commit=None):
        contents = {'index.html': b'review fixture'}
        contents.update(extra or {})
        manifest = {'schema_version': 1, 'source_commit': commit or self.run_git('rev-parse', 'HEAD').strip(),
                    'source_dirty': False, 'published_base': self.base,
                    'files': {name: hashlib.sha256(data).hexdigest() for name, data in contents.items()}}
        contents['release-manifest.json'] = json.dumps(manifest).encode()
        archive_path = Path(self.temp.name) / 'test-candidate.tar.gz'
        with tarfile.open(archive_path, 'w:gz') as archive:
            for name, data in contents.items():
                info = tarfile.TarInfo(name)
                info.size = len(data)
                archive.addfile(info, io.BytesIO(data))
        destination = Path(self.temp.name) / 'extracted'
        destination.mkdir()
        return archive_path, destination

    def test_archive_rejects_git_metadata(self):
        archive, destination = self.make_archive({'.git/config': b'[core]\nhooksPath=/tmp/hook'})
        with patch.object(publish, 'builder', build):
            with self.assertRaisesRegex(RuntimeError, 'Unsafe candidate entry'):
                publish.extract_verified(archive, destination)

    def test_archive_rejects_invalid_source_revision(self):
        archive, destination = self.make_archive(commit='unverified source')
        with patch.object(publish, 'builder', build):
            with self.assertRaisesRegex(RuntimeError, 'source commit'):
                publish.extract_verified(archive, destination)

    def test_formal_source_export_excludes_build_cache_and_git_metadata(self):
        self.put('launch/formal-subset/Audit.lean', 'import LaunchSupport\n')
        self.put('launch/formal-subset/SOURCE_MAP.json', '{}\n')
        self.put('launch/formal-subset/.lake/private-cache.txt', 'must not be public')
        self.put('launch/formal-subset/.git/config', 'must not be public')
        build.build(self.output)
        self.assertEqual((self.output / 'formal-subset/Audit.lean').read_text(), 'import LaunchSupport\n')
        self.assertFalse((self.output / 'formal-subset/.lake').exists())
        self.assertFalse((self.output / 'formal-subset/.git').exists())
        archive_path = self.output / 'formal-subset.tar.gz'
        with tarfile.open(archive_path, 'r:gz') as archive:
            names = archive.getnames()
            self.assertIn('formal-subset/Audit.lean', names)
            self.assertFalse(any('/.lake/' in name or '/.git/' in name for name in names))
            self.assertTrue(all(member.mtime == 0 for member in archive.getmembers()))
        first_digest = build.sha256(archive_path)
        build.build(self.output)
        self.assertEqual(first_digest, build.sha256(archive_path))

    def test_ignored_formal_source_cannot_enter_release(self):
        self.put('.gitignore', '.launch-release/\nlaunch/formal-subset/unreviewed.lean\n')
        self.run_git('add', '.gitignore')
        self.run_git('commit', '-qm', 'fixture: ignored formal source')
        self.put('launch/formal-subset/unreviewed.lean', 'axiom unreviewed : False\n')
        self.assertEqual('', self.run_git('status', '--porcelain'))
        with patch.object(publish, 'builder', build):
            with self.assertRaisesRegex(RuntimeError, 'committed source'):
                publish.prepare(self.root / '.launch-release')

    def test_http_preview_works_at_project_subpath(self):
        build.build(self.output)
        handler = functools.partial(preview.PreviewHandler, directory=str(self.output), base_path='/project/')
        server = ThreadingHTTPServer(('127.0.0.1', 0), handler)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            base = f'http://127.0.0.1:{server.server_port}/project/'
            for name in ('', 'presentation-and-query/', 'docs', 'docs/asset.js', 'demo/results.json', 'research/presentation-and-query.pdf'):
                with urlopen(base + name) as result:
                    self.assertEqual(result.status, 200)
                    self.assertTrue(result.url.startswith(base))
                    self.assertTrue(result.read())
        finally:
            server.shutdown()
            server.server_close()
            thread.join()

    def test_preparation_refuses_uncommitted_changes(self):
        self.put('launch/site/index.html', 'unreviewed edit')
        with patch.object(publish, 'builder', build):
            with self.assertRaisesRegex(RuntimeError, 'dirty checkout'):
                publish.prepare(self.root / '.launch-release')

    def test_candidate_is_self_verifying_and_does_not_mutate_refs(self):
        refs = self.run_git('show-ref')
        with patch.object(publish, 'builder', build):
            record = publish.prepare(self.root / '.launch-release')
            candidate = self.root / '.launch-release' / record['source_commit'][:12]
            extracted = Path(self.temp.name) / 'verified'
            extracted.mkdir()
            manifest = publish.extract_verified(candidate / 'site.tar.gz', extracted)
            self.assertEqual(manifest['published_base'], self.base)
            self.assertEqual(record['archive_sha256'], build.sha256(candidate / 'site.tar.gz'))
            repeat = publish.prepare(self.root / '.launch-release' / 'repeat')
            self.assertEqual(record['archive_sha256'], repeat['archive_sha256'])
        self.assertEqual(refs, self.run_git('show-ref'))
        self.assertEqual('', self.run_git('status', '--porcelain'))

    def test_publish_rejects_wrong_review_hash_before_network(self):
        candidate = Path(self.temp.name) / 'candidate'
        candidate.mkdir()
        (candidate / 'site.tar.gz').write_bytes(b'unreviewed')
        with patch.object(publish.subprocess, 'check_output', side_effect=AssertionError('Network or Git should not run')):
            with self.assertRaisesRegex(RuntimeError, 'reviewed SHA-256'):
                publish.publish(candidate, 'https://github.com/noumenal-ai/research.git', '0' * 64)

    def test_publish_rejects_unintended_organization(self):
        with self.assertRaisesRegex(RuntimeError, 'noumenal-ai'):
            publish.publish(self.output, 'https://github.com/other/research.git', '0' * 64)


if __name__ == '__main__':
    unittest.main(verbosity=2)
