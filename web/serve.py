#!/usr/bin/env python3
"""Serve web/dist on loopback with no caching and browser-friendly MIME types.

Tailscale Serve puts HTTPS and tailnet-only access in front of this port.
"""
import functools
import http.server
import os

DIST = os.path.join(os.path.dirname(os.path.abspath(__file__)), "dist")
PORT = int(os.environ.get("RACER_WEB_PORT", "8095"))


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".js": "text/javascript; charset=utf-8",
        ".webmanifest": "application/manifest+json; charset=utf-8",
        ".wasm": "application/wasm",
        ".wgsl": "text/plain; charset=utf-8",
    }

    def end_headers(self):
        self.send_header("Cache-Control", "no-store, max-age=0")
        super().end_headers()

    def log_message(self, fmt, *args):
        pass


def main():
    handler = functools.partial(Handler, directory=DIST)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", PORT), handler)
    server.serve_forever()


if __name__ == "__main__":
    main()
