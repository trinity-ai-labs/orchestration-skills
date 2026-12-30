"""python3 -m stairwell seed | serve | remind"""

import contextlib
import sys

from . import config, kinds, seed, store, texts, web


def main(arguments):
    if arguments not in (["seed"], ["serve"], ["remind"]):
        sys.exit(__doc__)
    settings = config.load()
    path = store.locate(settings["database_url"])
    with contextlib.closing(store.Store(path)) as opened:
        opened.upgrade()
        kinds.refresh(opened)
        if arguments == ["seed"]:
            seed.fill(opened)
        elif arguments == ["remind"]:
            texts.remind(opened, settings["text_key"])
    if arguments == ["serve"]:
        web.serve(path, settings["port"])


main(sys.argv[1:])
