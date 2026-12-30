# Scratch copy — running a commit away from its repository

Entry in `skills/procedures/SKILL.md`. A **scratch copy** is the files of ONE commit in a temporary directory
outside every repository, run with nothing of the user's in reach and deleted when you are done. It is not a
worktree: git never registers it, and no worktree helper or auto provisioner makes it.

⛔ **The stop: nothing runs — no install, no start, no seed — until you have established all four of these, and
where one cannot be established, that command does not run and you report which one and why.**

1. **The environment starts empty**, `HOME` included, so no shell variable, saved login or linked env file arrives.
2. **Every secret the command reads is a fake you invented.**
3. **Every address the command can reach is a service you started for this copy**, or a file inside it, with the
   install's public registry (*Install, start, seed*) the only exception.
4. **Nothing it reads goes round the first three**: an absolute path into the user's home, the account's home
   read from the system rather than from `HOME` (`ssh` does this), an OS keychain, a cloud metadata address,
   or a machine-wide daemon already holding data.

## Make it

Needs a POSIX shell; a host without one runs nothing. `<label>` names whose copy it is, in letters, digits and
dashes only, so a leftover can be traced. Run it as one command:

```sh
SRC=<repository path>; SHA=<full commit sha>
COPY=$(mktemp -d "${TMPDIR:-/tmp}/scratch-copy-<label>.XXXXXX") && COPY=$(cd "$COPY" && pwd -P) &&
echo "COPY: $COPY" && mkdir "$COPY/tree" "$COPY/home" "$COPY/tmp" &&
OBJECTS=$(cd "$SRC" && cd "$(git rev-parse --git-path objects)" && pwd -P) &&
git_clean() {
  env -i PATH="$PATH" HOME="$COPY/home" GIT_CONFIG_NOSYSTEM=1 GIT_OBJECT_DIRECTORY="$OBJECTS" \
    git --git-dir="$COPY/git" "$@"
} &&
git_clean init -q --bare --template= --object-format="$(git -C "$SRC" rev-parse --show-object-format)" &&
git_clean read-tree "$SHA" &&
git_clean --work-tree="$COPY/tree" checkout-index -a --prefix="$COPY/tree/" &&
rm -rf "$COPY/git" &&
find "$COPY/tree" ! -type d \( -name '.env' -o -name '.env.*' -o -name '*.env' -o -name '.envrc' \) -exec rm {} + &&
cat >"$COPY/run" <<RUN &&
#!/bin/sh
cd '$COPY/tree' && exec env -i HOME='$COPY/home' TMPDIR='$COPY/tmp' PATH='$PATH' "\$@"
RUN
chmod 700 "$COPY/run" && echo "MADE" && find "$COPY/tree" -type l -exec ls -l {} +
```

**No `MADE` line means no copy**: tear down the path it printed, and run nothing. The files are read through a git
directory of the copy's own, so none of the repository's hooks, filters or settings runs; a file kept outside git,
as LFS does, arrives as its pointer, and a partial clone missing the commit's files makes no copy.

- **Keep the printed path and write it out in every later call**, since a shell variable may not survive one.
- **Delete each symlink it lists whose target lies outside the copy's `tree`.**
- **Never bring a file in from the worktree**: the copy holds only what the commit holds, so a gitignored env
  file, a dependency directory or a local database never enters it.
- **`git -C "$COPY" rev-parse` must fail**, or the copy sits inside a repository whose files a program walking
  up its parents would read: remove it and make it under another directory.

**Every command in the copy goes through `"$COPY/run"`**, settings first:
`"$COPY/run" NAME=value … <command>`. A tool found through a version manager's shim needs its real binary's
path, the shim's own settings being in the home you emptied.

## Establish the stop, before the first run

1. **List what the command reads**: each secret and each address, from the project's settings code, its config
   files and every module the command reaches, with the variable, file or default each one comes from.
2. **Override each**: a secret with a fake such as `fake-key`, an address with your own service or a file under
   `"$COPY/tmp"`, by the variable the project reads, or by editing the config file in the copy where only a file
   sets it. **An address written into code, with no setting that replaces it, cannot be overridden, so a command
   that reaches it does not run**; other commands still may.
3. **Check item 4 of the stop by searching that same code** for what it names.
4. **Show that the override wins**: run only what resolves the settings, once you have read that it connects to
   nothing, and read the values back, or name the line that puts your value ahead of the default. An override you
   only expect to win is not established.

**A port that already answers is somebody else's service, a local development database included**, so take a free
port for each service you start and never the project's default because something is listening there.

## Install, start, seed

**Read how off the project** — its scripts, its guidance, its compose files — and report what you could not start.

- **An install may download from a public package registry with no credential, and nothing else reaches out.** One
  that needs a login does not run.
- **Start a service, use it and stop it in ONE shell call**, since a background process may not outlive the call:

  ```sh
  "$COPY/run" <settings> <start command> >"$COPY/tmp/service.log" 2>&1 &
  PID=$!; trap 'kill "$PID" 2>/dev/null' EXIT
  <poll until it answers, giving up after a fixed count>
  <what you came to try>
  ```

- **A container gets a name carrying the copy's label, no volume or network of the project's, and its own free
  port**, and is removed with its volumes in that same call.
- **Start the server itself rather than a script that starts it**, since stopping the script by its pid leaves the
  server running, and check the port no longer answers.
- **Bound every call by its timeout**, and stop by the exact pid or name you started, never by a pattern.

## Tear it down

**Always, a failed or abandoned run included**, with the literal path:

```sh
COPY=<the printed path>
case "$COPY" in */scratch-copy-*) chmod -R u+w "$COPY"; rm -rf -- "$COPY" ;; esac
[ ! -e "$COPY" ] && echo "GONE: $COPY"
```

**Then verify**: `GONE:` printed, nothing you started still running, and the repository's `git status --porcelain`
and `git worktree list` the same as before you made the copy.
