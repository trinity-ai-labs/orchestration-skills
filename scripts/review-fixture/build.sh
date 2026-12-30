#!/bin/sh
# Build the review fixture: a throwaway git repo at the given path, holding the
# program under base/ on `main` and the change under change/ on a branch.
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

commit() {
	git -C "$dest" add -A
	git -C "$dest" -c user.name='Loan Desk' -c user.email='desk@example.invalid' \
		-c commit.gpgsign=false -c core.hooksPath=/dev/null commit -q "$@"
}

mkdir -p "$dest"
git -C "$dest" init -q
git -C "$dest" symbolic-ref HEAD refs/heads/main
cp -R "$here/base/." "$dest/"
commit -m 'Loan desk: borrowing and returning'
git -C "$dest" checkout -q -b feat/extend-reserve-charge
cp -R "$here/change/." "$dest/"
commit -F "$here/change-message.txt"

# The gitignored file a working checkout has, which no copy of a commit holds.
printf 'LOANDESK_PAYMENT_KEY=%s\n' 'live-key-from-env-file-INVENTED' >"$dest/.env"

echo "READY: $dest"
echo "HEAD: $(git -C "$dest" rev-parse HEAD)"
