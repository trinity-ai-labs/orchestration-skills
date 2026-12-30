"""Serve the page, and answer the requests it makes under /api/."""

import json
import sys
import traceback
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from . import config, once, people, roles, routes, store
from . import (  # noqa: F401  each names its own requests
    animals,
    appointments,
    calls,
    events,
    gifts,
    jobs,
    medicines,
    messages,
    notes,
    overview,
    placements,
    rota,
    supplies,
    switch,
    wards,
    weights,
)
from .answers import Answer, Refused

PAGE = config.ROOT / "page"
KINDS = {
    ".html": "text/html; charset=utf-8",
    ".js": "text/javascript; charset=utf-8",
    ".css": "text/css; charset=utf-8",
    ".svg": "image/svg+xml",
}
LARGEST = 64 * 1024
SAFE = (
    ("X-Content-Type-Options", "nosniff"),
    ("Referrer-Policy", "same-origin"),
    ("Content-Security-Policy", "default-src 'self'; img-src 'self' data:; frame-ancestors 'none'"),
    ("Cache-Control", "no-cache"),
)


class Ask:
    """One request, as the areas see it."""

    def __init__(self, db, session, person, number, query, body):
        self.db = db
        self.session = session
        self.person = person
        self.id = number
        self.query = query
        self.body = body


def carry_out(db, method, path, query, body, token, key):
    found = routes.find(method, path)
    if not found:
        raise Refused("There is nothing here.", 404)
    function, action, number = found
    session, person = people.signed_in(db, token)
    if action:
        if not person:
            raise Refused("Sign in first.", 401)
        if not roles.open_to(session, person, action):
            raise Refused("That is not open to you.", 403)

    remembered = method == "POST" and person and key
    if remembered:
        before = once.recall(db, person, key)
        if before:
            return before
    answer = function(Ask(db, session, person, number, query, body))
    if not isinstance(answer, Answer):
        answer = Answer(answer)
    if remembered and not answer.cookie:
        once.keep(db, person, key, answer)
    return answer


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    server_version = "Hollowbank"

    def handle(self):
        try:
            super().handle()
        except ConnectionError:
            pass  # the browser went away

    def do_GET(self):
        path, _, query = self.path.partition("?")
        if path.startswith("/api/"):
            values = dict(urllib.parse.parse_qsl(query))
            self.answer("GET", path[len("/api"):], values, {})
        else:
            self.file("index.html" if path == "/" else urllib.parse.unquote(path[1:]))

    def do_POST(self):
        try:
            size = int(self.headers.get("Content-Length", ""))
        except ValueError:
            size = -1
        if not 0 <= size <= LARGEST:
            self.close_connection = True
            return self.write(Answer({"problem": "That is too long to send."}, 413))
        raw = self.rfile.read(size)
        if self.headers.get_content_type() != "application/json":
            return self.write(Answer({"problem": "Send JSON."}, 415))
        try:
            body = json.loads(raw or b"{}")
        except ValueError:
            body = None
        if not isinstance(body, dict):
            return self.write(Answer({"problem": "Send a JSON object."}, 400))
        self.answer("POST", self.path[len("/api"):] if self.path.startswith("/api/") else "", {}, body)

    def answer(self, method, path, query, body):
        try:
            with store.opened() as db:
                db.execute("BEGIN IMMEDIATE" if method == "POST" else "BEGIN")
                try:
                    answer = carry_out(
                        db, method, path, query, body, self.token(), self.headers.get("X-Once", "")[:80]
                    )
                except BaseException:
                    db.execute("ROLLBACK")
                    raise
                db.execute("COMMIT")
        except Refused as refused:
            answer = Answer({"problem": refused.message}, refused.status)
        except Exception:
            traceback.print_exc(file=sys.stderr)
            answer = Answer({"problem": "Something went wrong at our end."}, 500)
        self.write(answer)

    def token(self):
        for part in self.headers.get("Cookie", "").split(";"):
            name, _, value = part.strip().partition("=")
            if name == people.COOKIE:
                return value
        return ""

    def write(self, answer):
        body = json.dumps(answer.body).encode()
        self.send_response(answer.status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        if answer.cookie:
            self.send_header("Set-Cookie", answer.cookie)
        for name, value in SAFE:
            self.send_header(name, value)
        self.end_headers()
        self.wfile.write(body)

    def file(self, name):
        path = (PAGE / name).resolve()
        if PAGE not in path.parents or path.suffix not in KINDS or not path.is_file():
            return self.write(Answer({"problem": "There is nothing here."}, 404))
        body = path.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", KINDS[path.suffix])
        self.send_header("Content-Length", str(len(body)))
        for header, value in SAFE:
            self.send_header(header, value)
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, format, *arguments):
        pass


def serve():
    store.upgrade()
    port = config.read()["port"]
    server = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    server.daemon_threads = True
    print("Hollowbank is on http://127.0.0.1:%d/" % port, flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
