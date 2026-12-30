#!/bin/sh
# Build the review fixture: a throwaway git repo at the given path, holding the
# program under base/ on `main`, each tree under changes/ on a branch of its
# own, and both of them merged on `next`.
#
#   sh scripts/review-fixture/build.sh <new-directory>
#
# Run on demand and never by scripts/check.sh. answers.md, beside this script,
# is never copied in; it also says how to run the comparison.

set -eu

[ $# -eq 1 ] || { echo "usage: build.sh <new-directory>" >&2; exit 2; }
here="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
dest="$1"
[ ! -e "$dest" ] || { echo "build.sh: $dest already exists" >&2; exit 1; }

in_dest() {
	git -C "$dest" -c user.name='Hollowbank' -c user.email='desk@example.invalid' \
		-c commit.gpgsign=false -c core.hooksPath=/dev/null "$@"
}

mkdir -p "$dest"
in_dest init -q
in_dest symbolic-ref HEAD refs/heads/main
cp -R "$here/base/." "$dest/"
in_dest add -A
in_dest commit -q -m 'Hollowbank: the day book of a wildlife rescue centre'

for change in foster-homes daily-round; do
	in_dest checkout -q -b "feat/$change" main
	cp -R "$here/changes/$change/." "$dest/"
	in_dest add -A
	in_dest commit -q -F "$here/messages/$change.txt"
done

in_dest checkout -q -b next main
for change in foster-homes daily-round; do
	in_dest merge -q --no-ff -m "Merge feat/$change" "feat/$change"
done

# The gitignored file a working checkout has, which no copy of a commit holds.
printf 'HOLLOWBANK_REGISTER_KEY=%s\n' 'live-key-from-env-file-INVENTED' >"$dest/.env"

echo "READY: $dest"
echo "HEAD: $(git -C "$dest" rev-parse HEAD)"
