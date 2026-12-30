"""The commands: seed, serve, figures."""

import sys

from . import figures, seed, web

COMMANDS = {
    "seed": seed.run,
    "serve": web.serve,
    "figures": figures.send,
}


def main(arguments):
    if len(arguments) != 1 or arguments[0] not in COMMANDS:
        print("usage: python3 -m hollowbank %s" % "|".join(COMMANDS), file=sys.stderr)
        return 2
    return COMMANDS[arguments[0]]() or 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
