#!/usr/bin/env python3
"""Serve TryNix and the generated workshop from one loopback origin."""

import sys
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


class WorkshopHandler(SimpleHTTPRequestHandler):
    def translate_path(self, path: str) -> str:
        translated = Path(super().translate_path(path))
        route, _, query = path.partition("?")
        # The bare root launches the workshop; TryNix owns the query URL and its assets.
        if (route == "/" and not query) or route.startswith("/cache/"):
            return str(Path("_build/workshop") / translated.relative_to(self.directory))
        return str(translated)

    def end_headers(self) -> None:
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        super().end_headers()


def main() -> None:
    handler = partial(WorkshopHandler, directory=sys.argv[2])
    with ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), handler) as server:
        print(f"Open http://127.0.0.1:{server.server_port}/ in Chrome or Edge", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
