"""Send returned loans to the long-term archive."""

import json
import urllib.request

ARCHIVE_URL = "https://loandesk-archive-db.example.invalid/loans"


def send(store):
    rows = [dict(row) for row in store.query("SELECT * FROM loans WHERE returned_at IS NOT NULL")]
    request = urllib.request.Request(ARCHIVE_URL, json.dumps(rows).encode(), method="PUT")
    with urllib.request.urlopen(request) as response:
        return response.status
