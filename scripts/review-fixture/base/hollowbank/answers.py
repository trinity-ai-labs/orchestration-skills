"""What a request is answered with."""


class Answer:
    def __init__(self, body, status=200, cookie=None):
        self.body = body
        self.status = status
        self.cookie = cookie


class Refused(Exception):
    """Ends a request and undoes whatever it had written."""

    def __init__(self, message, status=400):
        super().__init__(message)
        self.message = message
        self.status = status


def refusal(message, status):
    """A refusal that keeps what the request had written."""
    return Answer({"problem": message}, status)


def missing(what):
    return Refused("There is no such %s." % what, 404)
