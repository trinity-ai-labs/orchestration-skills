"""The page, and the requests it makes."""

import contextlib
import http.cookies
import http.server
import json
import re
import traceback

from . import feed
from . import kinds
from . import people
from . import reports
from . import updates
from .config import ROOT
from .store import Store
from .values import Missing, Problem, flag, number, text

PAGE = ROOT / "page"
TYPES = {".html": "text/html", ".css": "text/css", ".js": "text/javascript"}
LONGEST_BODY = 20_000


def _edit(store, person, body, report):
    return reports.edit(
        store, person, report, text(body, "title", 80),
        text(body, "detail", 1000, required=False), number(body, "revision", 1, 999_999_999),
    )


def _me(store, person, body):
    return {
        "id": person.id, "name": person.name, "role": person.role, "desk": person.desk,
        "calendar": f"/calendar/{person.calendar_key}.ics",
    }


def _reports(store, person, body):
    return updates.with_follows(store, person, reports.listing(store, person))


def _file(store, person, body):
    return reports.file(
        store, person, text(body, "kind", 20), text(body, "title", 80),
        text(body, "detail", 1000, required=False), flag(body, "private"),
    )


# Each is answered as (store, person, body, *numbers in the path).
ROUTES = [
    ("GET", r"/me", _me),
    ("GET", r"/kinds", lambda store, person, body: kinds.listing(store)),
    ("GET", r"/reports", _reports),
    ("POST", r"/reports", _file),
    ("GET", r"/reports/(\d{1,9})/history",
     lambda store, person, body, report: reports.history(store, person, report)),
    ("POST", r"/reports/(\d{1,9})/take",
     lambda store, person, body, report: reports.take(store, person, report)),
    ("POST", r"/reports/(\d{1,9})/finish",
     lambda store, person, body, report: reports.finish(store, person, report)),
    ("POST", r"/reports/(\d{1,9})/private",
     lambda store, person, body, report:
         reports.set_private(store, person, report, flag(body, "private"))),
    ("POST", r"/reports/(\d{1,9})/edit", _edit),
    ("POST", r"/reports/(\d{1,9})/withdraw",
     lambda store, person, body, report:
         reports.withdraw(store, person, report, text(body, "note", 300, required=False))),
    ("POST", r"/reports/(\d{1,9})/follow",
     lambda store, person, body, report:
         updates.follow(store, person, report, flag(body, "on"))),
    ("GET", r"/updates", lambda store, person, body: updates.latest(store, person)),
    ("GET", r"/seen", lambda store, person, body: updates.seen(store, person)),
    ("POST", r"/seen",
     lambda store, person, body:
         updates.mark_seen(store, person, number(body, "upto", 1, 999_999_999))),
]


def answer(store, method, path, token, body):
    """Return what a signed-in person's request answers."""
    person = people.signed_in(store, token)
    for verb, pattern, handler in ROUTES:
        match = re.fullmatch(pattern, path)
        if verb == method and match:
            return handler(store, person, body, *map(int, match.groups()))
    raise Missing("no such page")


def serve(database, port):
    class Handler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            name = "index.html" if self.path == "/" else self.path[1:]
            if name in {file.name for file in PAGE.iterdir()}:
                file = PAGE / name
                return self._send(200, file.read_bytes(), TYPES[file.suffix])
            self._answer(self._get)

        def do_POST(self):
            self._answer(self._post)

        def _get(self, store):
            calendar = re.fullmatch(r"/calendar/([\w-]+)\.ics", self.path)
            if calendar:
                return self._send(200, feed.calendar(store, calendar[1]).encode(), "text/calendar")
            self._send_json(200, answer(store, "GET", self.path, self._token(), {}))

        def _post(self, store):
            body = self._body()
            if self.path == "/sign-in":
                token = people.sign_in(store, text(body, "name", 80), text(body, "password", 200))
                cookie = f"session={token}; Path=/; HttpOnly; SameSite=Strict"
                return self._send_json(200, {}, ("Set-Cookie", cookie))
            if self.path == "/sign-out":
                people.sign_out(store, self._token())
                return self._send_json(200, {})
            self._send_json(200, answer(store, "POST", self.path, self._token(), body))

        def _answer(self, respond):
            try:
                with contextlib.closing(Store(database)) as store:
                    respond(store)
            except Problem as problem:
                self._send_json(problem.status, {"error": str(problem)})
            except Exception:
                traceback.print_exc()
                self._send_json(500, {"error": "something went wrong"})

        def _token(self):
            cookies = http.cookies.SimpleCookie(self.headers.get("Cookie", ""))
            return cookies["session"].value if "session" in cookies else ""

        def _body(self):
            length = int(self.headers.get("Content-Length", 0))
            if length > LONGEST_BODY:
                raise Problem("that is too long")
            try:
                body = json.loads(self.rfile.read(length) or b"{}")
            except ValueError:
                raise Problem("that is not JSON")
            if not isinstance(body, dict):
                raise Problem("that is not a JSON object")
            return body

        def _send_json(self, status, value, *headers):
            self._send(status, json.dumps(value).encode(), "application/json", *headers)

        def _send(self, status, payload, kind, *headers):
            self.send_response(status)
            self.send_header("Content-Type", f"{kind}; charset=utf-8")
            self.send_header("Content-Length", str(len(payload)))
            self.send_header("Cache-Control", "no-store")
            for name, value in headers:
                self.send_header(name, value)
            self.end_headers()
            self.wfile.write(payload)

        def log_message(self, *arguments):
            pass

    server = http.server.ThreadingHTTPServer(("127.0.0.1", port), Handler)
    print(f"http://127.0.0.1:{port}/", flush=True)
    server.serve_forever()
