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
   neither does one that goes round the environment: a path into the user's home (step 3's toolchain directory aside), an OS keychain, a cloud metadata
   address, a machine-wide service already holding data. Other commands still may.

3. **Write every override into one file**, an invented value for each key, and for each address a file under the
   copy or a free port you will serve yourself. A toolchain that finds itself through `HOME` may be pointed at by its
   own variable, such as `RUSTUP_HOME`, naming the directory that holds only the toolchain, never one that may hold a
   login or a registry token, as `CARGO_HOME` can:

   ```sh
   cat >"<copy>/run" <<'RUN'
   #!/bin/sh
   cd '<copy>/tree' && exec env -i PATH="$PATH" HOME='<copy>/home' TMPDIR='<copy>/tmp' \
     <NAME>='<value>' <NAME>='<value>' \
     "$@"
   RUN
   ```

4. **Install what the project needs, through `sh "<copy>/run"`, with install scripts off**, so no code of the
   project's or a package's runs yet. A public package registry with no login is the one outside address allowed.

5. **Check the settings, and start nothing in this call**: `sh "<copy>/run" <command>`, where the command only
   loads the project's own settings code and prints, for each key and address in step 2, its name and whether it
   equals your value — never the value, which would be the real one exactly when the check fails.

6. **Only when you have read that every one matches**, `cp "<copy>/run" "<copy>/start"`. A setting changed later
   deletes `start` and goes back to step 5.

7. **Seed, start and use the change only through `sh "<copy>/start" <command>`**, which does not exist until step
   6; a package's install script that has to run goes through it too. Run a service as a background command and note
   its exact pid; where your host ends a background command with the call, start, use and stop it in one call.
   **Open its pages only in a browser with a fresh profile, holding no login of the user's**, and open
   none where you have no such browser or where the page's own code calls a real service at a written-in address.

8. **Stop each service by the exact pid you noted, never by a name or a pattern** (`pkill -f`, `killall`), which
   ends every other run's service too. **Then remove the copy, a failed or abandoned run included**:
   `rm -rf -- "<copy>"` with the literal path. Then check nothing you started still runs and the repository's `git status --porcelain`
   is as it was.

**Where the user authorized a real key or database**, put that one in step 3 under the name they gave, and keep
every other setting invented.
