"""What a request is told when it cannot be done, and how its values are read."""


class Problem(Exception):
    status = 400


class SignedOut(Problem):
    status = 401


class Refused(Problem):
    status = 403


class Missing(Problem):
    status = 404


class Clash(Problem):
    status = 409


def text(body, name, longest, required=True):
    value = body.get(name, "")
    if not isinstance(value, str):
        raise Problem(f"{name} has to be text")
    value = value.strip()
    if required and not value:
        raise Problem(f"{name} is empty")
    if len(value) > longest:
        raise Problem(f"{name} is longer than {longest} characters")
    return value


def flag(body, name):
    value = body.get(name)
    if not isinstance(value, bool):
        raise Problem(f"{name} has to be yes or no")
    return value


def number(body, name, least, most):
    value = body.get(name)
    if type(value) is not int or not least <= value <= most:
        raise Problem(f"{name} has to be a whole number from {least} to {most}")
    return value
