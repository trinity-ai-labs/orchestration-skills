"""The table of requests, filled by each area as it is imported."""

import re

TABLE = []


def route(method, path, action=None):
    """Answer `method path` with the function below, for people who may do `action`.

    `{id}` in the path is a number. Without an action the request is open to
    somebody who has not signed in.
    """
    pattern = re.compile("^" + path.replace("{id}", r"(\d{1,12})") + "$")

    def keep(function):
        TABLE.append((method, pattern, action, function))
        return function

    return keep


def find(method, path):
    for its_method, pattern, action, function in TABLE:
        match = pattern.match(path)
        if match and its_method == method:
            return function, action, int(match.group(1)) if match.groups() else None
    return None
