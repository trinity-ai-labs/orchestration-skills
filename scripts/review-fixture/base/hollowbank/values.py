"""Read the values a request carries, or refuse them in words the page can show."""

import datetime

from .answers import Refused


def text(body, name, label, longest=200, needed=True):
    value = body.get(name)
    value = value.strip() if isinstance(value, str) else ""
    if needed and not value:
        raise Refused("%s is needed." % label)
    if len(value) > longest:
        raise Refused("%s is longer than %d letters." % (label, longest))
    return value


def number(body, name, label, least=0, most=1000000):
    value = body.get(name)
    if isinstance(value, bool):
        value = None
    try:
        value = float(value)
    except (TypeError, ValueError):
        raise Refused("%s has to be a number." % label)
    if not least <= value <= most:
        raise Refused("%s has to be between %g and %g." % (label, least, most))
    return round(value, 2)


def whole(body, name, label, least=0, most=2 ** 53):
    value = number(body, name, label, least, most)
    if value != int(value):
        raise Refused("%s has to be a whole number." % label)
    return int(value)


def choice(body, name, label, choices):
    value = body.get(name)
    if value not in choices:
        raise Refused("%s has to be one of: %s." % (label, ", ".join(choices)))
    return value


def day(body, name, label, needed=True):
    value = body.get(name) or ""
    if not value and not needed:
        return None
    try:
        return datetime.datetime.strptime(value, "%Y-%m-%d").strftime("%Y-%m-%d")
    except (TypeError, ValueError):
        raise Refused("%s has to be a date." % label)


def times(body, name, label):
    """Times of day such as "08:00, 20:00", kept in order and without repeats."""
    found = set()
    for part in text(body, name, label).split(","):
        try:
            found.add(datetime.datetime.strptime(part.strip(), "%H:%M").strftime("%H:%M"))
        except ValueError:
            raise Refused("%s has to be times such as 08:00, 20:00." % label)
    return ",".join(sorted(found))


def page(query):
    """The page of a long list, from 1."""
    value = query.get("page", "1")
    return max(1, int(value)) if value.isdecimal() and len(value) < 7 else 1
