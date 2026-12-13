#!/usr/bin/env python3
"""Minimal licence check server for the free MT5 example.

Learning example only: plain-text answers, no signatures, no HTTPS, no admin page.
Keys live in keys.json next to this file (created from keys.example.json on first start).

Run:  python simple_server.py          (port 80, which MetaTrader's WebRequest needs)
      python simple_server.py 8080     (any other port, for testing with a browser or curl)
"""
import json
import shutil
import sys
from datetime import date
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

HERE = Path(__file__).resolve().parent
KEYS_FILE = HERE / "keys.json"


def load_keys() -> dict:
    if not KEYS_FILE.exists():
        shutil.copyfile(HERE / "keys.example.json", KEYS_FILE)
    return json.loads(KEYS_FILE.read_text(encoding="utf-8"))


def check(key: str, account: str) -> str:
    """Return "OK" or "INVALID:<reason>". keys.json is read on every request, so edits apply at once."""
    lic = load_keys().get(key)
    if lic is None:
        return "INVALID:unknown key"
    if not lic.get("active", True):
        return "INVALID:revoked"
    expires = lic.get("expires")
    if expires and date.fromisoformat(expires) < date.today():
        return "INVALID:expired"
    bound = str(lic.get("account") or "")
    if bound and bound != account:
        return "INVALID:wrong account"
    return "OK"


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        url = urlparse(self.path)
        if url.path != "/check":
            self.send_error(404)
            return
        query = parse_qs(url.query)
        answer = check(query.get("key", [""])[0], query.get("account", [""])[0])
        body = answer.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def main():
    if len(sys.argv) > 1 and sys.argv[1] in ("-h", "--help"):
        print(__doc__.strip())
        return
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 80
    load_keys()
    print(f"Licence example server on http://127.0.0.1:{port}/check  (keys: {KEYS_FILE})")
    ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()


if __name__ == "__main__":
    main()
