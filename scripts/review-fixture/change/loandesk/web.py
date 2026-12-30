"""The HTTP face."""

import http.server
import json
import re
import traceback
import urllib.parse

from . import charges, loans, reservations, usage
from .members import Missing, Refused, signed_in

ROUTES = [
    ("GET", r"/tools", lambda store, member, query: loans.tools(store)),
    ("GET", r"/loans", lambda store, member, query: loans.loans(store, member)),
    ("POST", r"/tools/(\d+)/borrow",
     lambda store, member, query, tool_id: loans.borrow(store, member, int(tool_id))),
    ("POST", r"/loans/(\d+)/return",
     lambda store, member, query, loan_id: loans.give_back(store, member, int(loan_id))),
    ("POST", r"/loans/(\d+)/extend",
     lambda store, member, query, loan_id: loans.extend(store, member, int(loan_id))),
    ("POST", r"/tools/(\d+)/reserve",
     lambda store, member, query, tool_id: reservations.reserve(store, member, int(tool_id))),
    ("POST", r"/charges", lambda store, member, query: charges.charge_late(store, member)),
    ("GET", r"/usage",
     lambda store, member, query: usage.report(store, member, query.get("month"))),
]


def answer(store, method, target, token):
    """Return the status and the body for one request."""
    url = urllib.parse.urlsplit(target)
    query = dict(urllib.parse.parse_qsl(url.query))
    try:
        member = signed_in(store, token)
        for verb, pattern, handler in ROUTES:
            match = re.fullmatch(pattern, url.path)
            if verb == method and match:
                return 200, handler(store, member, query, *match.groups())
        raise Missing("no such page")
    except Refused as error:
        return 403, {"error": str(error)}
    except Missing as error:
        return 404, {"error": str(error)}
    except Exception:
        traceback.print_exc()
        return 500, {"error": "something went wrong"}


def serve(store, port):
    class Handler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            token = self.headers.get("X-Member-Token", "")
            status, body = answer(store, self.command, self.path, token)
            payload = json.dumps(body).encode()
            self.send_response(status)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(payload)))
            self.end_headers()
            self.wfile.write(payload)

        do_POST = do_GET

    http.server.HTTPServer(("127.0.0.1", port), Handler).serve_forever()
