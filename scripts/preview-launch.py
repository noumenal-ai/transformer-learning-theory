#!/usr/bin/env python3
"""Serve an already-built launch preview on loopback, without remote actions."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit, unquote

ROOT = Path(__file__).resolve().parents[1]


class PreviewHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, base_path='/', **kwargs):
        self.base_path = base_path
        self._location_prefix = ''
        super().__init__(*args, **kwargs)

    def send_head(self):
        route = unquote(urlsplit(self.path).path)
        prefix = self.base_path.rstrip('/')
        if prefix and route == prefix:
            self.send_response(301)
            self.send_header('Location', prefix + '/')
            self.end_headers()
            return None
        if prefix and not route.startswith(prefix + '/'):
            self.send_error(404)
            return None
        original_path = self.path
        self.path = self.path[len(prefix):] if prefix else self.path
        self._location_prefix = prefix
        try:
            return super().send_head()
        finally:
            self.path = original_path
            self._location_prefix = ''

    def send_header(self, keyword, value):
        if keyword.lower() == 'location' and value.startswith('/'):
            value = self._location_prefix + value
        super().send_header(keyword, value)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--port', type=int, default=8000)
    parser.add_argument('--directory', type=Path, default=ROOT / '.launch-build')
    parser.add_argument('--base-path', default='/')
    args = parser.parse_args()
    directory = args.directory.resolve()
    if not (directory / '.noumenal-launch-build').is_file():
        parser.error('Run python3 scripts/build-launch.py first')
    if not args.base_path.startswith('/') or any(x in args.base_path for x in ('?', '#', '..')):
        parser.error('--base-path must be an absolute URL path')
    base = '/' + args.base_path.strip('/') + '/' if args.base_path.strip('/') else '/'
    handler = partial(PreviewHandler, directory=str(directory), base_path=base)
    server = ThreadingHTTPServer(('127.0.0.1', args.port), handler)
    print(f'Local preview: http://127.0.0.1:{server.server_port}{base}', flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == '__main__':
    main()
