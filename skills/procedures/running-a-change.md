# Running a change — with nothing real in reach

Entry in `skills/procedures/SKILL.md`: the steps behind `skills/ground-rules/SKILL.md` rule 16. Each numbered step
is a call of its own, and one that fails or cannot be done ends the run: report which and why.

1. **Copy the commit out of its repository**, so no gitignored env file, saved state or shared tree comes with it:

   ```sh
   D=$(mktemp -d "${TMPDIR:-/tmp}/run-change.XXXXXX") && D=$(cd "$D" && pwd -P) && mkdir "$D/tree" "$D/home" "$D/tmp" &&
     git -C <repository> archive -o "$D/tree.tar" <full sha> && tar -xf "$D/tree.tar" -C "$D/tree" &&
     find "$D/tree" ! -type d -name '.env*' -exec rm {} + && echo "COPY: $D"
   ```

   No `COPY:` line means no copy. Write the printed path out in every later call.

2. **List every key and address the command can reach**, from the settings code, its defaults and the modules it
   calls. **An address written into the code cannot be overridden, so a command that reaches it does not run**, and
   neither does one that goes round the environment: a path into the user's home, an OS keychain, a cloud metadata
   address, a machine-wide service already holding data. Other commands still may.

3. **Write every override into one file**, an invented value for each key, and for each address a file under the
   copy or a free port you will serve yourself:

   ```sh
   cat >"<copy>/run" <<'RUN'
   #!/bin/sh
   cd '<copy>/tree' && exec env -i PATH="$PATH" HOME='<copy>/home' TMPDIR='<copy>/tmp' \
     <NAME>='<value>' <NAME>='<value>' \
     "$@"
   RUN
   ```

4. **Check the settings, and start nothing in this call**: `sh "<copy>/run" <command>`, where the command only
   loads the project's own settings code and prints, for each key and address in step 2, its name and whether it
   equals your value — never the value, which would be the real one exactly when the check fails.

5. **Only when you have read that every one matches**, `cp "<copy>/run" "<copy>/start"`. A setting changed later
   deletes `start` and goes back to step 4.

6. **Install, seed and start only through `sh "<copy>/start" <command>`**, which does not exist until step 5. An
   install may download from a public package registry with no login, the one outside address allowed. Start a
   service, use it and stop it by its exact pid in one call, bounded by that call's timeout.

7. **Remove the copy, a failed run included**: `rm -rf -- "<copy>"` with the literal path. Then check nothing you
   started still runs and the repository's `git status --porcelain` is as it was.

**Where the user authorized a real key or database**, put that one in step 3 under the name they gave, and keep
every other setting invented.
