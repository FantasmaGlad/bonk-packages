#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
"""Usage: local-release.py <port> <release URL> <override directory> [missing file...]

Serves the files of the override directory, answers 404 for the missing ones and
redirects every other request to the release.
"""
import http.server
import sys
from pathlib import Path

PORT, RELEASE, OVERRIDES = int(sys.argv[1]), sys.argv[2].rstrip("/"), Path(sys.argv[3])
MISSING = set(sys.argv[4:])


class Release(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        name = self.path.rsplit("/", 1)[-1]
        path = OVERRIDES / name
        if name in MISSING:
            self.send_error(404)
        elif path.is_file():
            content = path.read_bytes()
            self.send_response(200)
            self.send_header("Content-Length", str(len(content)))
            self.end_headers()
            self.wfile.write(content)
        else:
            self.send_response(302)
            self.send_header("Location", f"{RELEASE}/{name}")
            self.end_headers()

    def log_message(self, *_):
        pass


http.server.HTTPServer(("127.0.0.1", PORT), Release).serve_forever()
