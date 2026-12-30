"""python3 -m loandesk seed | serve | archive"""

import sys

from . import archive, config, seed, store, web


def main(arguments):
    if arguments not in (["seed"], ["serve"], ["archive"]):
        sys.exit(__doc__)
    settings = config.load()
    opened = store.connect(settings["database_url"])
    if arguments == ["seed"]:
        seed.fill(opened)
    elif arguments == ["serve"]:
        web.serve(opened, settings["port"])
    else:
        archive.send(opened)


main(sys.argv[1:])
