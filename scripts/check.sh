#!/bin/sh
# The repo's gate — the check a contributor runs before pushing, and the exact
# command CI runs. There is deliberately ONE copy: two copies of a check drift,
# and the one that stops firing looks identical to the one that passed.
#
#   sh scripts/check.sh
#
# POSIX /bin/sh with no bashisms, so it holds to the standard it enforces on
# bin/. It needs nothing installed beyond shellcheck, python3, and bash — this
# repo has no package.json and no install step by design, and a gate that
# required one would be a gate nobody could run before pushing.
#
# What it enforces, and the failure each rule prevents:
#   1. bin/*.sh, scripts/*.sh and scripts/review-fixture/*.sh lint clean at their declared dialect.
#   2. both plugin manifests parse, carry their host's required fields, and
#      agree on version (Claude Code and Codex each read their own).
#   3. every skill has the frontmatter Claude Code dispatches on.
#   4. no skill prescribes `gh api -f` with an @file value (it stores the
#      literal string and exits 0 — the one failure here that looks like success).
#   5. examples/worktree.json is one the real reader can consume.
#   6. bin/*.ps1 lint, or SKIP loudly — never a silent ok.
#   7. bin/ ships each helper in both shells and the two agree on surface facts.
#   8. every cited path in a tracked doc resolves — a bare skills/ .md path
#      from the repo root, a markdown link from the CITING FILE, as read.
#   9. shipped prose carries no issue numbers.
#  10. skills/ within the per-file ceiling AND the per-sub-skill ceiling.
#  11. prose that states rules carries no war stories (a BACKSTOP: the rule
#      is a property, stated in .agents/rules/skill-prose.md — this pattern
#      does not bound it).
#  12. no skill cites another skill — three shared homes excepted, each
#      admitted on a stated property, each compared as a WHOLE SEGMENT.
#  13. no sentence has had its front removed (a partial prose deletion).
#  14. the glossary stays tied to the tree.
#  15. both bin/ ports answer the predicates they share identically.
#  16. every slice-field enumeration names every field.
#  17. the procedures home holds procedure and not stance — no entry names a
#      seat, every entry is indexed, and every entry is cited by a pass.
#  18. shipped prose names a capability, never a host's tool literal — the set
#      derived from the mappings table, so a row added there arms the check.
#  19. each seat's load — the files scripts/seat-load.txt says it has open at
#      each step and mode, counted in words the same way on every platform —
#      sums to exactly its recorded bound (a ratchet), and every file listed is
#      one that seat's own prose routes it to.
#  20. remove-worktree, in both ports, refuses before `git worktree prune` while
#      the worktree home's drive is missing — run against a real scratch repo.
#
# Checks 9, 11 and 12 exist together and guard one thing: a skill must be
# actionable without opening anything else. 10 bounds what one file and one
# sub-skill weigh, and 19 what one seat loads at each step;
# these three stop that load growing the SHAPE that got it there — narrative,
# then citations of narrative, then conventions for writing those citations.

set -u

root="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)" || exit 2
cd "$root" || exit 2

fails=0
fail() {
	fails=$((fails + 1))
	printf 'FAIL  %s\n' "$1" >&2
}
ok() {
	printf 'ok    %s\n' "$1"
}
skip() {
	printf 'SKIP  %s\n' "$1"
}

missing=''
for tool in shellcheck python3 bash; do
	command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"
done
if [ -n "$missing" ]; then
	printf 'check: required tool(s) not on PATH:%s\n' "$missing" >&2
	printf 'check: install them and re-run — a check that cannot run must not print green.\n' >&2
	exit 2
fi

# --- 1. shell scripts lint at their declared dialect -------------------------

sh_files=''
for f in bin/*.sh scripts/*.sh scripts/review-fixture/*.sh; do
	[ -f "$f" ] || continue
	sh_files="$sh_files $f"
done
if [ -z "$sh_files" ]; then
	fail "shellcheck: no scripts matched bin/*.sh, scripts/*.sh or scripts/review-fixture/*.sh — this check scanned nothing"
elif shellcheck -S warning $sh_files; then
	ok "shellcheck clean:$sh_files"
else
	fail "shellcheck: problems reported above"
fi

# --- 2. BOTH plugin manifests parse, carry what their host needs, and agree ---

# This plugin installs on two hosts, and each reads its own manifest: Claude Code
# reads .claude-plugin/plugin.json, Codex reads .codex-plugin/plugin.json. The
# skills/ tree is shared, so the manifests are the only per-host files, and the
# version is the one field both must agree on — an install is pinned to that
# string, so two manifests carrying different versions ship two different
# releases under one tag, and nothing else here would notice.
cc_manifest='.claude-plugin/plugin.json'
codex_manifest='.codex-plugin/plugin.json'
if [ ! -f "$cc_manifest" ] || [ ! -f "$codex_manifest" ]; then
	fail "manifest: $cc_manifest and $codex_manifest must BOTH be present — this check had nothing to validate"
else
	manifest_problems="$(
		python3 - "$cc_manifest" "$codex_manifest" <<'PY'
import json, pathlib, sys

def load(path):
    try:
        payload = json.loads(pathlib.Path(path).read_text())
    except ValueError as err:
        print(f"{path}: does not parse as JSON: {err}")
        return None
    if not isinstance(payload, dict):
        print(f"{path}: is not a JSON object")
        return None
    return payload

cc_path, codex_path = sys.argv[1], sys.argv[2]
cc, codex = load(cc_path), load(codex_path)

# repository is NOT here because Claude Code needs it to load the plugin — it does
# not. It is here because skills/orchestrate/SKILL.md section 7 resolves the filing
# target for a close-out finding from this field, in a rule whose whole point is
# that the target is never guessed or remembered; the same section compares the
# same field against the origin to decide whether that finding crosses a repo
# boundary. Drop the field and both resolve to nothing, silently: a manifest
# without repository is still a well-formed manifest, so every other signal stays
# green. That is exactly how it would come to be absent, which is why this sits on
# the list rather than in a commit message — the next reader tidying away a field
# the loader does not need is who it is written for.
#
# Keep quote characters BALANCED in here, this comment included. The heredoc body
# sits inside a $(...) substitution, and sh tracks quoting across the whole of it
# while looking for the closing paren — so one stray apostrophe in a comment reads
# as an unterminated string, and the gate dies with a syntax error at end of file,
# hundreds of lines below the character that caused it. CI runs this the same way,
# nested one substitution deeper.
if cc is not None:
    for field in ("name", "description", "author", "version", "license", "repository"):
        if not cc.get(field):
            print(f"{cc_path}: missing '{field}'")

# Codex rejects any top-level key outside this allowlist and refuses to ingest the
# plugin — so a field copied across from the Claude manifest out of symmetry
# (schema, displayName) is not a harmless extra, it is a failed install. The list
# mirrors the allowed_keys set in the Codex plugin validator.
CODEX_ALLOWED = {
    "id", "name", "version", "description", "skills", "apps", "mcpServers",
    "interface", "author", "homepage", "repository", "license", "keywords",
}
if codex is not None:
    for key in sorted(set(codex) - CODEX_ALLOWED):
        print(f"{codex_path}: top-level key '{key}' is not accepted by Codex")
    for field in ("name", "version", "description"):
        if not codex.get(field):
            print(f"{codex_path}: missing '{field}'")
    author = codex.get("author")
    if not isinstance(author, dict) or not author.get("name"):
        print(f"{codex_path}: missing 'author.name'")
    interface = codex.get("interface")
    if not isinstance(interface, dict):
        print(f"{codex_path}: missing 'interface' object")
    else:
        for field in ("displayName", "shortDescription", "longDescription",
                      "developerName", "category"):
            value = interface.get(field)
            if not isinstance(value, str) or not value.strip():
                print(f"{codex_path}: interface.{field} must be a non-empty string")
        caps = interface.get("capabilities")
        if not isinstance(caps, list) or not caps or not all(
            isinstance(v, str) and v.strip() for v in caps
        ):
            print(f"{codex_path}: interface.capabilities must be an array of strings")
        prompts = interface.get("defaultPrompt")
        if not isinstance(prompts, list) or not prompts or not all(
            isinstance(v, str) and v.strip() for v in prompts
        ):
            print(f"{codex_path}: interface.defaultPrompt must be an array of strings")
        else:
            if len(prompts) > 3:
                print(f"{codex_path}: interface.defaultPrompt takes at most 3 entries")
            for v in prompts:
                if len(v) > 128:
                    print(f"{codex_path}: interface.defaultPrompt entry over 128 chars")

# The agreement. Read as strings, because a version is a string everywhere it is
# consumed, and compared only once both parsed — an unparseable manifest has
# already been reported and has no version to disagree with.
if cc is not None and codex is not None:
    cc_version, codex_version = cc.get("version"), codex.get("version")
    if cc_version and codex_version and cc_version != codex_version:
        print(
            f"version mismatch: {cc_path} is {cc_version} but {codex_path} is "
            f"{codex_version} -- both hosts pin an install to this string, so they "
            "move together or one host ships the wrong release"
        )
PY
	)" || {
		fail "manifest: the reader crashed — the manifests could not be examined"
		manifest_problems=''
	}
	if [ -n "$manifest_problems" ]; then
		printf '%s\n' "$manifest_problems" | while IFS= read -r problem; do
			printf 'FAIL  manifest: %s\n' "$problem" >&2
		done
		# Counted here rather than in the loop above: a `while` fed by a pipe runs
		# in a subshell, so an increment inside it is discarded and the script
		# would exit 0 having just printed failures.
		fails=$((fails + 1))
	else
		ok "manifest: $cc_manifest and $codex_manifest each carry every required field, and agree on version"
	fi
fi

# --- 3. every skill has the frontmatter Claude Code dispatches on ------------

skills_seen=0
for dir in skills/*/; do
	[ -d "$dir" ] || continue
	skills_seen=$((skills_seen + 1))
	slug="${dir%/}"
	slug="${slug##*/}"
	file="${dir}SKILL.md"
	if [ ! -f "$file" ]; then
		fail "skills: $dir has no SKILL.md"
		continue
	fi
	# Frontmatter is the block between the first two `---` lines.
	fm="$(awk '/^---$/{n++; next} n==1' "$file")"
	for key in name description argument-hint; do
		printf '%s\n' "$fm" | grep -qE "^$key:" ||
			fail "skills: $slug: missing '$key' in frontmatter"
	done
	declared="$(printf '%s\n' "$fm" | grep -E '^name:' | head -1 | sed 's/^name:[[:space:]]*//')"
	[ "$declared" = "$slug" ] ||
		fail "skills: $slug: frontmatter name is '$declared', must match the directory"
done
if [ "$skills_seen" -eq 0 ]; then
	fail "skills: no skill directories under skills/ — this check scanned nothing"
else
	ok "skills: $skills_seen skill(s) carry loadable frontmatter with a matching name"
fi

# --- 4. no skill prescribes gh api -f with an @file value -------------------

# Every tracked .md under skills/, not just the spines: the gh api prose this
# check exists for now lives in references/ (the grounding pass's emitting.md), and a
# check scoped to SKILL.md would go green over the passage it was written for.
skill_docs="$(git ls-files 'skills/*.md' 'skills/**/*.md' 2>/dev/null | tr '\n' ' ')"
# A `gh api` invocation is ONE command however many lines it is written across,
# so the continuations are joined before the pattern is applied. Read line by
# line, a long invocation puts `gh api` on one line and the offending `-f` with
# its @file value on the next, and the pattern matches neither — the check goes
# green over exactly the form a long invocation is written in, which is the same
# silent success the flag itself produces. Each joined command is reported at the
# line it STARTS on, prefixed with its file, so the hits read as grep -n's did.
if [ -z "$skill_docs" ]; then
	fail "gh-api: no SKILL.md files to scan — this check scanned nothing"
elif ! joined_docs="$(awk '
	FNR == 1 && pending { print fname ":" start ":" buf; pending = 0 }
	{
		line = $0
		continued = (line ~ /\\[[:space:]]*$/)
		sub(/\\[[:space:]]*$/, "", line)
		if (pending) {
			buf = buf " " line
		} else {
			buf = line
			fname = FILENAME
			start = FNR
		}
		pending = continued
		if (!pending) { print fname ":" start ":" buf }
	}
	END { if (pending) print fname ":" start ":" buf }
' $skill_docs)"; then
	fail "gh-api: the joiner crashed — the skills could not be scanned"
elif at_file_hits="$(printf '%s\n' "$joined_docs" |
	grep -E 'gh api.*(-f|--raw-field) +"?[a-z_]+=@')"; then
	printf '%s\n' "$at_file_hits" | sed 's/^/      /' >&2
	fail "gh-api: a skill prescribes gh api -f with an @file value; use -F, which reads the file"
else
	ok "gh-api: no skill prescribes -f with an @file value"
fi

# --- 5. the shipped example config is one the real reader can consume -------

example='examples/worktree.json'
if [ ! -f "$example" ]; then
	fail "config-example: $example is missing — this check had nothing to validate"
else
	if python3 - "$example" <<'PY'
import json, sys

cfg = json.load(open(sys.argv[1]))
missing = [k for k in ("envFiles", "install", "gate") if k not in cfg]
# `scopedCheck` is preflight's retired name, read where preflight is absent.
if "preflight" not in cfg and "scopedCheck" not in cfg:
    missing.append("preflight")
if missing:
    print(f"missing {missing}")
    sys.exit(1)
assert isinstance(cfg["envFiles"], list), "envFiles must be a list"
assert isinstance(cfg.get("env", {}), dict), "env must be an object"
PY
	then
		ok "config-example: $example parses and carries the keys the skills read"
	else
		fail "config-example: $example does not satisfy the shape the skills read"
	fi

	# And prove the real reader agrees, not just a schema guess: run the script's
	# own emit_config and eval what it emits — the same two steps
	# setup-worktree.sh performs. emit_config emits a bash ARRAY assignment, so it
	# is exercised under bash rather than reimplemented here in sh; reimplementing
	# it would recreate the second, drifting copy this file exists to avoid.
	emit_body="$(sed -n '/^emit_config()/,/^}/p' bin/setup-worktree.sh)"
	if [ -z "$emit_body" ]; then
		fail "config-example: emit_config not found in bin/setup-worktree.sh — the reader check scanned nothing"
	else
		reader="$(mktemp)"
		{
			printf '%s\n' '#!/usr/bin/env bash'
			printf '%s\n' 'set -e'
			printf '%s\n' "$emit_body"
			printf '%s\n' 'eval "$(emit_config "$1")"'
			printf '%s\n' '[ -n "$INSTALL_CMD" ] || { echo "reader produced no install command" >&2; exit 1; }'
			printf '%s\n' '[ "${#ENV_FILES[@]}" -gt 0 ] || { echo "reader produced no env files" >&2; exit 1; }'
			printf '%s\n' 'printf "config-example: reader parsed the example: install=%s, %s env file(s)\n" "$INSTALL_CMD" "${#ENV_FILES[@]}"'
		} >"$reader"
		if reader_out="$(bash "$reader" "$example" 2>&1)"; then
			ok "$reader_out"
		else
			printf '%s\n' "$reader_out" | sed 's/^/      /' >&2
			fail "config-example: setup-worktree.sh's own reader could not consume $example"
		fi
		rm -f "$reader"
	fi
fi

# --- 6. bin/*.ps1 lint, or say plainly that they were not linted -------------

ps1_files=''
for f in bin/*.ps1; do
	[ -f "$f" ] || continue
	ps1_files="$ps1_files $f"
done

# One pwsh launch, three outcomes distinguished by exit code — 2 means the module
# is absent (a skip, not a verdict), 1 means it found something, 0 means clean.
# Probing in a separate process first would double a cold pwsh start for no gain.
# Scans the bin directory rather than an interpolated file list: the glob above
# has already asserted the set is non-empty, and bin/ holds nothing else the
# analyzer would read (it only looks at .ps1/.psm1/.psd1).
analyzer_run='if (-not (Get-Module -ListAvailable -Name PSScriptAnalyzer)) { exit 2 }; $found = @(Invoke-ScriptAnalyzer -Path ./bin -Severity Error,Warning); if ($found.Count -gt 0) { $found | Format-List | Out-String -Width 200; exit 1 }; exit 0'

if [ -z "$ps1_files" ]; then
	fail "psscriptanalyzer: no scripts matched bin/*.ps1 — this check scanned nothing"
elif ! command -v pwsh >/dev/null 2>&1; then
	skip "psscriptanalyzer: pwsh not on PATH —$ps1_files were NOT linted here; the check job on ubuntu-latest lints them (it ships pwsh and PSScriptAnalyzer preinstalled)"
else
	analyzer_out="$(pwsh -NoProfile -NonInteractive -Command "$analyzer_run" 2>&1)"
	analyzer_status=$?
	if [ "$analyzer_status" -eq 2 ]; then
		skip "psscriptanalyzer: module not installed —$ps1_files were NOT linted here; the check job on ubuntu-latest ships it preinstalled and lints them there"
	elif [ "$analyzer_status" -eq 0 ]; then
		ok "psscriptanalyzer clean:$ps1_files"
	else
		printf '%s\n' "$analyzer_out" | sed 's/^/      /' >&2
		fail "psscriptanalyzer: problems reported above"
	fi
fi

# --- 7. bin/ ships the same helper in both shells, and the two agree ---------

# Output goes through a temp file rather than a command substitution. A here-doc
# nested inside $( ) is still scanned for quotes by the shell, so a stray
# apostrophe in a Python comment would end the substitution in the wrong place and
# fail the whole script with a syntax error dozens of lines later — a trap worth
# one mktemp to avoid, and the same reason the reader check below uses one.
parity_out="$(mktemp)" || exit 2
python3 - >"$parity_out" 2>&1 <<'PY'
import pathlib
import re

BIN = pathlib.Path("bin")

# The env-var comparison is scoped to the CONTRACT surface: the variables a
# caller passes in, which .agents/rules/helpers.md freezes and which both
# implementations therefore have to agree on. It is deliberately NOT "every
# environment variable each side happens to touch", because the two shells
# legitimately need different internal plumbing: the bash helpers set MSYS
# path-translation variables for their child processes (MSYS_NO_PATHCONV and
# friends) that have no PowerShell counterpart at all, since PowerShell has no
# MSYS path form to translate. Demanding identical sets would go red on a
# correct implementation, and the only way to green it would be to invent a
# variable nobody reads - which is exactly the guardrail gaming AGENTS.md
# forbids. Widen this set only by widening the contract.
CONTRACT_ENV = {
    "WORKTREE_HOME", "REPO", "WORKSPACE", "WORKTREE_DEST", "MERGE_PR_FORCE",
}

# The marker that says a containing folder of sibling repos is a WORKSPACE, and
# therefore that its members' worktrees live at
# $WORKTREE_HOME/<workspace>/<leaf>/<repo> rather than $WORKTREE_HOME/<project>/<leaf>.
# A helper that resolves paths under the worktree home and never reads this knows
# only one of the two layouts - which is not a drift between siblings but a gap in
# both at once, the one shape the comparison below cannot see.
WORKSPACE_MARKER = ".agents/workspace.json"

# A bash script CONSUMES an environment variable by reading it with a fallback:
# ${NAME:-...} and its :=/:?/:+ siblings.
SH_CONSUMED = re.compile(r"\$\{([A-Za-z_][A-Za-z0-9_]*):[-=?+]")
# ... except when the name is only ever assigned a value it did not itself
# contribute. NAME="${NAME:-default}" is the read-with-fallback idiom and stays;
# a plain local that happens to be read with a default is not consumed, and
# neither is a NAME=value prefix that hands a value DOWN to a child process.
SH_ASSIGNED = re.compile(
    r"(?m)^\s*(?:export\s+|local\s+|readonly\s+)?([A-Za-z_][A-Za-z0-9_]*)=(.*)$"
)
# The PowerShell equivalent is any $env:NAME reference ...
PS_ENV = re.compile(r"\$env:([A-Za-z_][A-Za-z0-9_]*)")
# ... minus the ones being ASSIGNED, which the script produces for a child rather
# than consumes from its caller. Both sides are measured the same way.
PS_ASSIGNED = re.compile(r"\$env:([A-Za-z_][A-Za-z0-9_]*)\s*=[^=]")

BLOCK_COMMENT = re.compile(r"(?s)<#.*?#>")


def code_only(text):
    """Strip comments before scanning either dialect.

    Both families explain their interface in prose sitting right next to the
    syntax it describes - the setup-worktree.sh header quotes the literal string
    ${VAR:-$HOME/...} to document the config format, and every header paraphrases
    the CLI. Scanning that prose would invent a variable named VAR, and would let
    a stray "usage:" in a comment shadow the real runtime line, which is the one
    shape of drift this whole check exists to catch.
    """
    text = BLOCK_COMMENT.sub("", text)
    return "\n".join(l for l in text.splitlines() if not l.lstrip().startswith("#"))


def usage_spec(code, name, ext):
    """The argument spec from the script's own runtime `usage:` line.

    Reads CODE, not the raw file, so the header comment cannot stand in for the
    line a user actually sees when they get the invocation wrong.
    """
    needle = "usage: " + name + ext
    for line in code.splitlines():
        idx = line.find(needle)
        if idx < 0:
            continue
        rest = line[idx + len(needle):]
        # Stop at the closing quote the shell or PowerShell wrote, so the trailing
        # redirection of the bash form is not compared against the PowerShell form.
        rest = re.split(r"""["']""", rest, maxsplit=1)[0]
        return " ".join(rest.split())
    return None


def sh_consumed_env(code):
    names = {m.group(1).upper() for m in SH_CONSUMED.finditer(code)}
    self_referential = {}
    for m in SH_ASSIGNED.finditer(code):
        target, value = m.group(1), m.group(2)
        key = target.upper()
        refs_itself = ("$" + target) in value or ("${" + target) in value
        self_referential[key] = self_referential.get(key, False) or refs_itself
    names = {n for n in names if n not in self_referential or self_referential[n]}
    return names & CONTRACT_ENV


def ps_consumed_env(code):
    names = {m.group(1).upper() for m in PS_ENV.finditer(code)}
    names -= {m.group(1).upper() for m in PS_ASSIGNED.finditer(code)}
    return names & CONTRACT_ENV


problems = []

sh_files = {p.stem: p for p in sorted(BIN.glob("*.sh"))}
ps_files = {p.stem: p for p in sorted(BIN.glob("*.ps1"))}

if not sh_files:
    problems.append("no bin/*.sh matched - this check scanned nothing")
if not ps_files:
    problems.append("no bin/*.ps1 matched - this check scanned nothing")

for name in sorted(set(sh_files) - set(ps_files)):
    problems.append(
        f"bin/{name}.sh has no bin/{name}.ps1 sibling - it is missing from PATH "
        "in a PowerShell-tool session, with no error until a user runs it"
    )
for name in sorted(set(ps_files) - set(sh_files)):
    problems.append(
        f"bin/{name}.ps1 has no bin/{name}.sh sibling - it is missing from PATH "
        "in a Bash-tool session, with no error until a user runs it"
    )

for name in sorted(set(sh_files) & set(ps_files)):
    # One read per file: the byte view drives the encoding checks, and the text it
    # decodes to drives both the usage-line and the env-var extraction.
    ps_bytes = ps_files[name].read_bytes()
    ps_code = code_only(ps_bytes.decode("utf-8", errors="replace"))
    sh_code = code_only(sh_files[name].read_text(encoding="utf-8", errors="replace"))

    # Encoding, checked on the bytes rather than on anything already decoded: a
    # .ps1 that is not printable ASCII plus LF is the corruption
    # .agents/rules/helpers.md names.
    if b"\r" in ps_bytes:
        line = ps_bytes[: ps_bytes.index(b"\r")].count(b"\n") + 1
        problems.append(
            f"bin/{name}.ps1: line {line}: carriage return - .gitattributes pins "
            "*.ps1 to LF, and a CRLF checkout is how a helper dies before it runs"
        )
    # CR is excluded here because the check above already names it precisely; left
    # in, one CRLF checkout would report the same root cause twice.
    bad = [
        (i, b)
        for i, b in enumerate(ps_bytes)
        if b not in (0x0A, 0x0D) and not 0x20 <= b <= 0x7E
    ]
    if bad:
        i, b = bad[0]
        line = ps_bytes[:i].count(b"\n") + 1
        problems.append(
            f"bin/{name}.ps1: line {line}: byte 0x{b:02x} is not printable ASCII "
            f"({len(bad)} such byte(s)) - PowerShell 5.1 reads a BOM-less file as "
            "the system ANSI codepage and reports the resulting parse error "
            "nowhere near this character"
        )
    if ps_bytes and not ps_bytes.endswith(b"\n"):
        problems.append(f"bin/{name}.ps1: no trailing newline - the file is not LF-terminated")

    sh_usage = usage_spec(sh_code, name, ".sh")
    ps_usage = usage_spec(ps_code, name, ".ps1")
    if sh_usage is None:
        problems.append(f"bin/{name}.sh prints no runtime usage line naming {name}.sh - nothing to compare against")
    if ps_usage is None:
        problems.append(f"bin/{name}.ps1 prints no runtime usage line naming {name}.ps1 - nothing to compare against")
    if sh_usage is not None and ps_usage is not None and sh_usage != ps_usage:
        problems.append(
            f"bin/{name}: usage lines disagree - .sh takes [{sh_usage}], "
            f".ps1 takes [{ps_usage}]"
        )

    sh_env = sh_consumed_env(sh_code)
    ps_env = ps_consumed_env(ps_code)
    # Two empty sets compare equal, so a pattern that stopped matching would report
    # perfect agreement. Every helper here reads at least WORKTREE_HOME, so an
    # empty extraction means the scanner broke, not that the pair is clean.
    if not sh_env and not ps_env:
        problems.append(
            f"bin/{name}: neither sibling appears to consume any contract "
            "environment variable - the extraction found nothing, so this pair "
            "was not actually compared"
        )
    elif sh_env != ps_env:
        only_sh = ", ".join(sorted(sh_env - ps_env)) or "-"
        only_ps = ", ".join(sorted(ps_env - sh_env)) or "-"
        problems.append(
            f"bin/{name}: consumed contract env vars disagree - only in .sh: "
            f"{only_sh}; only in .ps1: {only_ps}"
        )

    # Per-sibling, not a comparison: the shared omission the comparison cannot see.
    for ext, env, code in ((".sh", sh_env, sh_code), (".ps1", ps_env, ps_code)):
        if "WORKTREE_HOME" in env and WORKSPACE_MARKER not in code:
            problems.append(
                f"bin/{name}{ext}: resolves paths under WORKTREE_HOME but never "
                f"reads {WORKSPACE_MARKER} - a repo inside a workspace keeps its "
                "worktrees at $WORKTREE_HOME/<workspace>/<leaf>/<repo>, so a helper "
                "that knows only the bare $WORKTREE_HOME/<project>/<leaf> resolves a "
                "path that never exists for every workspace member. Both siblings "
                "missing it agree with each other perfectly, which is why this is "
                "checked per file rather than between them."
            )

for problem in problems:
    print(problem)
PY
parity_status=$?

if [ "$parity_status" -ne 0 ]; then
	sed 's/^/      /' "$parity_out" >&2
	fail "parity: the reader crashed — bin/ could not be examined"
elif [ -s "$parity_out" ]; then
	while IFS= read -r problem; do
		printf 'FAIL  parity: %s\n' "$problem" >&2
	done <"$parity_out"
	# Counted once here rather than per line: the loop is fed by a redirect, not a
	# pipe, so an increment inside it would survive — but one FAIL per check keeps
	# the tally comparable with every other section above.
	fails=$((fails + 1))
else
	ok "parity: every bin/ helper ships as both .sh and .ps1, with matching usage and env vars"
fi
rm -f "$parity_out"

# --- 8. every cited path in a tracked doc resolves ---------------------------

# TWO CLASSES, RESOLVED TWO DIFFERENT WAYS, because two readers resolve them
# two different ways.
#
#   (a) A bare skills/… .md path written in prose.
#       .agents/rules/skill-prose.md's convention is that this is the one
#       citation form resolving in the repo the prose is READ in, so it is
#       resolved from the repository ROOT.
#   (b) A markdown LINK target — ](…). A renderer resolves it relative to the
#       DIRECTORY OF THE CITING FILE, so that is how it is resolved here.
#
# Resolving (b) from the root is the trap this half exists for, and it is
# silent in the direction that matters: a link written `skills/<x>.md` from a
# file in docs/ resolves from the root, passes an existence test, and renders
# dead, while the same link written `../skills/<x>.md` is correct for both.
# Testing existence from the root cannot tell those apart — which is how a
# `](examples/worktree.json)` moved into docs/ came to point at nothing with
# the gate green. Any cross-directory relative link that is not a skills/*.md
# path was invisible to (a) entirely.
#
# Out of scope, deliberately: an external URL (nothing here can reach it) and
# a #fragment (this resolves the PATH; an anchor is a different claim, and a
# checker for it would have to reimplement every renderer's slug rules).

# The set is what git tracks, not what the glob finds: a scratch note, a gate log
# or a stray copy sitting in a worktree is not a doc this repo ships, and a gate
# that goes red on one is a gate a contributor learns to stop trusting. On a bare
# clone git is present by construction, so this needs nothing installed.
md_files=''
for f in $(git ls-files '*.md' 2>/dev/null); do
	[ -f "$f" ] || continue
	md_files="$md_files $f"
done
if [ -z "$md_files" ]; then
	fail "citations: git listed no tracked *.md files — this check scanned nothing"
else
	# The class carries / so the path may nest — skills/<slug>/SKILL.md and
	# skills/<slug>/references/<doc>.md are one pattern, not two. It carries
	# neither < nor >, which is what keeps the placeholder form the corpus writes
	# for a deliberately dangling example out of the match; and the literal
	# skills/ prefix is what keeps a bare README.md in prose out of it.
	cite_hits="$(grep -hoE 'skills/[A-Za-z0-9_/-]+\.md' $md_files)"
	if [ -z "$cite_hits" ]; then
		fail "citations: no skills/ .md path matched in any tracked *.md — this check scanned nothing"
	else
		cite_count="$(printf '%s\n' "$cite_hits" | wc -l | tr -d ' ')"
		cited="$(printf '%s\n' "$cite_hits" | sort -u)"
		distinct=0
		dangling=''
		for path in $cited; do
			distinct=$((distinct + 1))
			[ -f "$path" ] || dangling="$dangling $path"
		done
		if [ -n "$dangling" ]; then
			# Every dangling path, and every site citing it, in one run: a rename
			# breaks citations in batches, and reporting the first would cost a gate
			# run per citation to discover the rest. Deduped because one line citing
			# two dead paths is grepped once per path and would otherwise be printed
			# twice, reading as two separate sites.
			for path in $dangling; do
				grep -nF -- "$path" $md_files
			done | sort -u | sed 's/^/      /' >&2
			fail "citations: cited in a tracked doc but absent from the tree:$dangling"
		else
			ok "citations: $cite_count skills/ .md path citation(s) across tracked docs resolve ($distinct distinct path(s))"
		fi
	fi

	# (b) markdown link targets, resolved the way a renderer resolves them.
	link_out="$(mktemp)" || exit 2
	link_err="$(mktemp)" || exit 2
	python3 - "$link_out" $md_files <<'LINKPY' 2>"$link_err"
import os
import re
import sys

# ](target) or ](target "title"), plus the angle-bracket form ](<target>).
LINK = re.compile(r"\]\(\s*(<[^>]*>|[^)\s]+)(?:\s+\"[^\"]*\")?\s*\)")
EXTERNAL = re.compile(r"\A(?:[A-Za-z][A-Za-z0-9+.-]*:|//)")

# A ](…) inside a code span or a fenced block is link SYNTAX being written
# about, not a link: no renderer resolves it, so neither does this. Half (a)
# above deliberately does the opposite, because a bare skills/… path in
# backticks IS a citation a reader follows — the two halves differ here
# because their readers do. Stripped per line so reported line numbers hold.
CODE_SPAN = re.compile(r"`[^`]*`")

out_path, *files = sys.argv[1:]
checked = 0
with open(out_path, "w") as out:
    for path in files:
        base = os.path.dirname(path)
        text = open(path, encoding="utf-8").read()
        fenced = False
        for line_no, line in enumerate(text.splitlines(), 1):
            if line.lstrip().startswith("```"):
                fenced = not fenced
                continue
            if fenced:
                continue
            line = CODE_SPAN.sub("", line)
            for m in LINK.finditer(line):
                target = m.group(1)
                if target.startswith("<") and target.endswith(">"):
                    target = target[1:-1]
                # A pure anchor addresses this same file; an external scheme
                # (or a protocol-relative //host) addresses another machine.
                if not target or target.startswith("#") or EXTERNAL.match(target):
                    continue
                target = target.split("#", 1)[0]
                if not target:
                    continue
                # The corpus writes a deliberately dangling example inside < >;
                # anything still carrying one is a placeholder, not a path.
                if "<" in target or ">" in target:
                    continue
                resolved = os.path.normpath(os.path.join(base, target))
                checked += 1
                # normpath keeps a leading ../ when a link climbs past the root,
                # which is dead for the same reason a missing file is.
                if resolved.startswith("..") or not os.path.exists(resolved):
                    out.write("%s:%d: [%s] -> %s\n" % (path, line_no, target, resolved))
    # The count rides in the hits file so an empty result can be told apart
    # from a run that resolved nothing at all — otherwise the two are one
    # empty file, and the second reads as green.
    out.write("# checked %d\n" % checked)
LINKPY
	link_status=$?
	if [ "$link_status" -ne 0 ]; then
		sed 's/^/      /' "$link_err" >&2
		fail "links: the reader crashed — link targets could not be resolved"
	else
		link_checked="$(sed -n 's/^# checked //p' "$link_out")"
		link_bad="$(grep -v '^# checked ' "$link_out" || true)"
		if [ -z "$link_checked" ] || [ "$link_checked" -eq 0 ]; then
			fail "links: no in-repo markdown link resolved in any tracked *.md — this check scanned nothing"
		elif [ -n "$link_bad" ]; then
			printf '%s\n' "$link_bad" | sed 's/^/FAIL  links: /' >&2
			fail "links: resolved from the CITING FILE, as a renderer does, and landed on nothing — a link from a subdirectory needs ../ to reach the repo root"
		else
			ok "links: $link_checked in-repo markdown link(s) resolve from their citing file"
		fi
	fi
	rm -f "$link_out" "$link_err"
fi

# --- 9. shipped prose carries no issue numbers ------------------------------

# A `#123` in a skill sends the reader to a tracker mid-task: obeyed it derails
# the run, ignored it leaves them acting on a rule they do not understand. The
# war story and its link both live in the PR that made the change.

tracker_files="$(git ls-files 'skills/*.md' 'skills/**/*.md' 2>/dev/null || true)"
if [ -z "$tracker_files" ]; then
	fail "tracker-citations: git listed no tracked *.md under skills/ — this check scanned nothing"
else
	# Code spans and fenced blocks are stripped first: a `#1` in a command or a
	# colour literal is not a tracker coordinate.
	tracker_hits="$(
		for f in $tracker_files; do
			sed -e '/^```/,/^```/d' -e 's/`[^`]*`//g' "$f" |
				grep -nE '(^|[^A-Za-z0-9_&])#[0-9]+([^0-9]|$)' | sed "s|^|$f:|"
		done
	)"
	if [ -n "$tracker_hits" ]; then
		printf '%s\n' "$tracker_hits" | while IFS= read -r l; do printf 'FAIL  no-issue-numbers: %s\n' "$l" >&2; done
		fail "no-issue-numbers: move the reference, and the reasoning behind it, into the PR that makes the change"
	else
		ok "no-issue-numbers: $(printf '%s\n' $tracker_files | wc -l | tr -d ' ') shipped file(s) carry none"
	fi
fi

# --- 10. skills/ within the per-file AND per-sub-skill ceilings --------------

# The per-file ceiling and the instrument .agents/rules/skill-prose.md states.
# Changing either here without changing it there leaves the two halves of one
# rule disagreeing, with both of them green — see the note at 10 above for why
# the unit matters as much as the number.
budget=30000

# The per-sub-skill ceiling: the SUM of the same measurement over one
# skills/<slug>/ tree — a spine plus its own references, counted as that whole
# DIRECTORY rather than as what any one agent loads, since an agent loads the
# spine plus whichever references it is sent to — and the growth the per-file
# half misses when a sub-skill gains files rather than grows one.
# .agents/rules/skill-prose.md states this one too, with the same both-green
# disagreement available. Both are BACKSTOPS, not budgets — they catch runaway
# growth rather than ration prose. The headroom is deliberately not stated as a
# fraction here: it moves with every release that adds prose, and the green line
# below prints each sub-skill's total, so a figure in this comment would go
# stale with nothing measuring it. There is deliberately no corpus-wide ceiling:
# prose behind a pointer costs a reader nothing until it is followed, so the
# corpus total is a quantity no reader ever pays.
budget_per_skill=50000

# Tracked or untracked-and-not-ignored *.md files under skills/, for the reason
# checks 8 and 9 both give: skills/ is what ships, and a scratch note or a gate
# log left in a worktree is not prose this repo ships. `--others
# --exclude-standard` adds files not yet staged: a new skill is exactly what
# these ceilings exist to weigh, and it would otherwise be invisible until `git
# add` — a false green on the run an author actually reads.
budget_files=''
for f in $(git ls-files --cached --others --exclude-standard 'skills/*.md' 2>/dev/null | sort -u); do
	[ -f "$f" ] || continue
	budget_files="$budget_files $f"
done
if [ -z "$budget_files" ]; then
	fail "attention-budget: git listed no *.md under skills/ — this check scanned nothing"
else
	budget_counted=0
	budget_over=''
	budget_largest=0
	budget_largest_file=''
	budget_broke=''
	budget_slugs=''
	budget_pairs=''
	for f in $budget_files; do
		# wc's OWN exit status, captured before anything else touches the value:
		# the substitution runs wc alone, so a failure here is wc's and not some
		# later formatting step's. A file that could not be measured is a failure
		# in its own right — an unmeasured file prints the same green as a small
		# one.
		if ! budget_raw="$(wc -w <"$f")"; then
			budget_broke="$budget_broke $f"
			continue
		fi
		# wc pads its output on some platforms and not others; strip the padding
		# so `test -gt` is comparing an integer. Nothing is asserted on this
		# pipeline's status — the measurement already succeeded above.
		words="$(printf '%s' "$budget_raw" | tr -d '[:space:]')"
		# A measurement that is not a number is an unmeasured file, not a small
		# one. Without this, `test` errors on the empty string and the file is
		# reported with a blank count — a confusing red where the honest answer
		# is that this file was never actually compared against anything.
		case $words in
		'' | *[!0-9]*)
			budget_broke="$budget_broke $f"
			continue
			;;
		esac
		budget_counted=$((budget_counted + 1))
		# Group by the path's second segment: skills/<slug>/ is one sub-skill.
		# Recorded as a slug:words pair and summed after the loop, because POSIX
		# sh has no arrays to hold one running total per slug. An unmeasurable
		# file has already `continue`d, so it is missing from these pairs exactly
		# as it is from the count — and it fails the check in its own right, so a
		# short sum is never what a green rests on.
		budget_slug="${f#skills/}"
		budget_slug="${budget_slug%%/*}"
		budget_pairs="$budget_pairs $budget_slug:$words"
		case " $budget_slugs " in
		*" $budget_slug "*) ;;
		*) budget_slugs="$budget_slugs $budget_slug" ;;
		esac
		if [ "$words" -gt "$budget_largest" ]; then
			budget_largest="$words"
			budget_largest_file="$f"
		fi
		[ "$words" -le "$budget" ] || budget_over="$budget_over $f($words)"
	done
	# One total per sub-skill, from the pairs recorded above. Every measured file
	# contributed exactly one pair and every pair's slug is in this list, so the
	# grouping cannot silently drop a file, sum short, and still read as green.
	budget_skill_over=''
	budget_skill_report=''
	for budget_slug in $budget_slugs; do
		budget_skill_words=0
		for budget_pair in $budget_pairs; do
			case $budget_pair in
			"$budget_slug":*)
				budget_pair_words="${budget_pair#*:}"
				budget_skill_words=$((budget_skill_words + budget_pair_words))
				;;
			esac
		done
		budget_skill_report="$budget_skill_report $budget_slug($budget_skill_words)"
		[ "$budget_skill_words" -le "$budget_per_skill" ] ||
			budget_skill_over="$budget_skill_over $budget_slug($budget_skill_words)"
	done
	# Four independent verdicts rather than a chain, for the reason stated at the
	# top of this file: an unmeasurable file and an over-ceiling file are different
	# failures, and an `elif` would report the first and hide the second in the one
	# run where both are true.
	budget_clean=1
	if [ -n "$budget_broke" ]; then
		fail "attention-budget: could not be measured, so these files were NOT checked:$budget_broke"
		budget_clean=0
	fi
	if [ "$budget_counted" -eq 0 ]; then
		fail "attention-budget: no skills/ file was measured — this check scanned nothing"
		budget_clean=0
	fi
	if [ -n "$budget_over" ]; then
		# Named with its count, so the author can see how far over it is rather
		# than only that it is: the remedy is to extract or delete to make room,
		# and how much room is the first thing they need. It also says which
		# half extraction settles, since a reader who takes it as the whole
		# remedy relocates words the sub-skill half counts wherever they sit.
		fail "attention-budget: over the ${budget}-word PER-FILE ceiling (wc -w):$budget_over — extract a whole role or subsystem body its reader reaches on the happy path, or delete, to make room; an error-path body stays inline however cleanly it separates. .agents/rules/skill-prose.md carries both tests. Extraction settles this half only: the per-sub-skill ceiling counts the same words wherever they sit inside skills/<slug>/"
		budget_clean=0
	fi
	if [ -n "$budget_skill_over" ]; then
		fail "attention-budget: over the ${budget_per_skill}-word PER-SUB-SKILL ceiling (wc -w summed over skills/<slug>/):$budget_skill_over — a sub-skill is one spine plus its own references, so extraction inside it moves nothing: split a whole pass out of it, or delete. .agents/rules/skill-prose.md carries both ceilings"
		budget_clean=0
	fi
	if [ "$budget_clean" -eq 1 ]; then
		ok "attention-budget: $budget_counted skills/ file(s) within the ${budget}-word per-file ceiling (wc -w; largest $budget_largest_file at $budget_largest), and each sub-skill within the ${budget_per_skill}-word ceiling:$budget_skill_report"
	fi
fi

# --- 11. prose that states rules carries no war stories ----------------------

# THE RULE IS A PROPERTY, AND THIS CHECK IS A BACKSTOP THAT DOES NOT STATE IT.
# The rule (.agents/rules/skill-prose.md, *Conventions*): name the failure a
# rule prevents in a clause that shares its sentence with the action, never in a
# sentence or a paragraph of its own. The pattern below is a handful of
# phrasings that perform that promotion often enough to be worth catching
# mechanically. It is NOT the boundary: an enumerated ban is satisfied by every
# form it omits, so a green here says only that these phrasings are absent,
# never that the property holds. Adjudicate against the property; where you
# cannot tell, leave it out.
#
# ADDING PHRASINGS IS NOT HOW THIS GETS BETTER. Each one bought is one shape
# and the next war story is written in the next shape — one comma inside a
# matched phrase already puts it past this pattern, which is why the property
# above, and not this regex, is what a writer and a reviewer adjudicate on.
#
# SCOPE: every tracked *.md except CHANGELOG.md. The property is about how a
# RULE is written, so it reaches wherever this repo states or applies one —
# skills/, .agents/rules/skill-prose.md — which STATES the rule, and which a
# skills/-scoped check could not see, so the file promulgating the ban was the
# one place it did not reach — README.md, and docs/, which is where prose
# extracted out of skills/ now lands and so is the direction a war story leaves
# skills/ by.
# CHANGELOG.md is exempt, and the reason is the rule's own: the ban does not
# delete the incident, it relocates it to the change that fixed it. A release
# entry states no rule anyone acts on mid-task, is never loaded by an agent, and
# is one of the two places the ban points the incident TO. Failing it there
# would leave the incident nowhere to live.
#
# Matched per PARAGRAPH, not per line. `git grep` is line-oriented and shipped
# prose here is hard-wrapped, so a banned phrase routinely straddles the break
# an editor happened to choose — skills/review/SKILL.md once carried a live
# instance split as "The failure" / "this prevents:" across a newline, invisible
# to a single-line grep while the check reported green. Each paragraph (lines
# separated by a blank line — where hard-wrapping in this corpus actually stops)
# is folded to single-space-joined tokens before matching, so the phrase reads
# the same whether or not an editor wrapped it. The reported line is recovered
# from the matched token's own original line, never guessed: a match spanning a
# wrap is reported at the line the match STARTS on, exactly as a single-line
# match already was.

story_files="$(git ls-files '*.md' 2>/dev/null | grep -v '^CHANGELOG\.md$' || true)"
if [ -z "$story_files" ]; then
	fail "no-war-stories: git listed no tracked *.md outside CHANGELOG.md — this check scanned nothing"
else
	story_hits_out="$(mktemp)" || exit 2
	story_broken_out="$(mktemp)" || exit 2
	story_err_out="$(mktemp)" || exit 2
	python3 - "$story_hits_out" "$story_broken_out" $story_files <<'PY' 2>"$story_err_out"
import bisect
import re
import sys

PATTERN = re.compile(
    r"The failure this prevents|[Oo]bserved (on|in one|twice|three times|across|while dispatching)"
)


def paragraphs(text):
    """Runs of consecutive non-blank lines, as [(line_no, line_text), ...].

    A blank line is where hard-wrapping stops in this corpus, so it is also
    where a wrap-spanning search stops: joining across it would match words
    that were never actually adjacent on an editor's screen.
    """
    para = []
    for line_no, line in enumerate(text.splitlines(), start=1):
        if line.strip():
            para.append((line_no, line))
        elif para:
            yield para
            para = []
    if para:
        yield para


hits_path, broken_path, *files = sys.argv[1:]
with open(hits_path, "w") as hits_f, open(broken_path, "w") as broken_f:
    for path in files:
        try:
            text = open(path, encoding="utf-8").read()
        except (OSError, UnicodeDecodeError) as err:
            broken_f.write(f"{path}: could not be read: {err}\n")
            continue
        for para in paragraphs(text):
            # Whitespace-delimited tokens, each carrying the line it came from,
            # rejoined with a single space. A run of leading spaces on an
            # indented continuation line collapses the same as a bare newline
            # does — both are "the wrap", and the pattern requires exactly one
            # space between words either way.
            tokens = [(tok, ln) for ln, line in para for tok in line.split()]
            pieces, starts, pos = [], [], 0
            for tok, _ in tokens:
                starts.append(pos)
                pieces.append(tok)
                pos += len(tok) + 1
            norm = " ".join(pieces)
            for m in PATTERN.finditer(norm):
                # The token whose span covers the match's start: bisect finds
                # the last token starting at or before it.
                idx = bisect.bisect_right(starts, m.start()) - 1
                line_no = tokens[idx][1]
                hits_f.write(f"{path}:{line_no}: {m.group(0)!r}\n")
PY
	story_status=$?
	if [ "$story_status" -ne 0 ]; then
		sed 's/^/      /' "$story_err_out" >&2
		fail "no-war-stories: the reader crashed — shipped prose could not be examined"
	else
		story_clean=1
		if [ -s "$story_broken_out" ]; then
			sed 's/^/      /' "$story_broken_out" >&2
			fail "no-war-stories: could not be read, so these files were NOT checked — see above"
			story_clean=0
		fi
		# Derived rather than round-tripped through the reader: every file in
		# $story_files ends up either scanned or in story_broken_out, never both
		# and never neither, so the difference is exact.
		story_total="$(printf '%s\n' $story_files | wc -l | tr -d ' ')"
		story_broken_count="$(wc -l <"$story_broken_out" | tr -d ' ')"
		story_scanned=$((story_total - story_broken_count))
		if [ "$story_scanned" -le 0 ]; then
			fail "no-war-stories: no tracked *.md file could be read — this check scanned nothing"
			story_clean=0
		fi
		if [ -s "$story_hits_out" ]; then
			sed 's/^/FAIL  no-war-stories: /' "$story_hits_out" >&2
			fail "no-war-stories: state the rule; put the incident in the PR that makes the change"
			story_clean=0
		fi
		if [ "$story_clean" -eq 1 ]; then
			ok "no-war-stories: $story_scanned rule-stating file(s) carry none of the backstop phrasings (the property is .agents/rules/skill-prose.md's, not this pattern's)"
		fi
	fi
	rm -f "$story_hits_out" "$story_broken_out" "$story_err_out"
fi

# --- 12. no skill cites another skill, three shared homes excepted -----------

# A spine pointing at its own references is the shape working. A skill reaching
# into ANOTHER skill to explain itself is not finished: state what your reader
# needs where they act. Unbounded cross-skill citation is what grew a web of
# references, a checker for it, and a convention for writing it. No count of
# that web is stated here or in .agents/rules/skill-prose.md: the two copies had
# drifted to two different figures, neither is checkable now, and it is not a
# number a reader acts on — so the claim is dropped rather than reconciled,
# which would re-seed the drift surface inside the one rule written to prevent
# exactly that.
#
# THREE permitted targets, and each is a different edge rather than a hole in
# this one. Each is admitted on a property naming what has no per-seat form,
# which is the only thing that would keep N hand-maintained copies honest:
#
#   skills/glossary/     a DEFINITION — what a thing IS. Every pass needs it
#                        identically and none of them owns it, so the copies
#                        drift with nothing able to make them agree.
#   skills/ground-rules/ a RULE whose STATEMENT is identical at every seat.
#                        Same shape one level over: no per-seat form to restate.
#   skills/procedures/    a PROCEDURE whose STEPS are identical at every seat —
#                        the command and its flags, the order they run in, the
#                        meaning of the values it reads, the host tool that runs
#                        it, and what to verify once it has. What a seat DOES
#                        about the result is not in it.
#
# An ordinary RULE is none of the three: it is what one stance does about a
# thing, it differs per stance, and it is restated where its reader acts. A rule
# does not become citable because restating it is inconvenient — if two seats
# would do different things with it, it stays written at both. So all three are
# cited and never cite back: the ban still holds in the direction that grew the
# web, and any of them reaching into a pass fails this check exactly as any
# other citation does. That direction is what check 17 keeps honest for the
# newest of them, by failing an entry that names a seat.
#
# ⛔ EVERY COMPARISON HERE IS WHOLE-SEGMENT EQUALITY, AND THAT IS LOAD-BEARING
# RATHER THAN INCIDENTAL. The cited target is cut out as one path segment and
# compared with `=`. A prefix match, a glob or a `case` pattern would admit
# skills/ground/ — a PASS — as a citable target for free, because its directory
# name is a prefix of skills/ground-rules/, and the check would then no longer
# be able to say that a pass may not be cited. Nothing would go red; the corpus
# would simply become citable. Add a fourth target the same way or not at all.

cross_hits="$(
	for f in $(git ls-files 'skills/*.md' 'skills/**/*.md' 2>/dev/null); do
		own="$(printf '%s' "$f" | cut -d/ -f2)"
		grep -oE '`skills/[a-z-]+/[^`]*\.md`' "$f" 2>/dev/null | tr -d '`' | while IFS= read -r p; do
			tgt="$(printf '%s' "$p" | cut -d/ -f2)"
			# Own references: the shape working. The concept map, the ground
			# rules and the procedures home: the three other legal targets, and
			# only as targets — a file INSIDE any of them cites nothing beyond
			# its own home and the other two, and still fails here otherwise.
			[ "$tgt" = "$own" ] || [ "$tgt" = glossary ] || [ "$tgt" = ground-rules ] || [ "$tgt" = procedures ] || printf '%s: %s\n' "$f" "$p"
		done
	done
)"
if [ -n "$cross_hits" ]; then
	printf '%s\n' "$cross_hits" | while IFS= read -r l; do printf 'FAIL  no-cross-skill-citations: %s\n' "$l" >&2; done
	fail "no-cross-skill-citations: restate the rule where its reader acts, or drop it — only skills/glossary/ (a DEFINITION), skills/ground-rules/ (a RULE stated identically at every seat) and skills/procedures/ (a PROCEDURE whose STEPS are identical at every seat) may be cited across skills"
else
	ok "no-cross-skill-citations: every skill is readable on its own, citing only its own references, the glossary, the ground rules and the procedures"
fi

# --- 13. no sentence has had its front removed --------------------------------

# Check 11 bans a war story by its OPENING words, so a pass that strips the
# opening and leaves the rest passes it — and what survives is a sentence
# starting mid-clause, which reads as damage a reader routes around rather than
# as a rule. Two of them sat green in this corpus for four releases.
#
# The tell is mechanical: in markdown an emphasis run opens after whitespace, so
# `*` glued to the end of the preceding word means the text that used to sit in
# front of it is gone. Anchored on that, not on any phrase, because the phrase
# is exactly what the deletion took.

orphan_hits="$(
	git ls-files 'skills/*.md' 'skills/**/*.md' 2>/dev/null \
		| while IFS= read -r f; do
			grep -nE '[A-Za-z0-9][.,;:!?]\*[A-Za-z]' "$f" 2>/dev/null \
				| sed "s|^|$f:|"
		done
)"
if [ -n "$orphan_hits" ]; then
	printf '%s\n' "$orphan_hits" | cut -c1-160 | while IFS= read -r l; do
		printf 'FAIL  no-half-deleted-prose: %s\n' "$l" >&2
	done
	fail "no-half-deleted-prose: an emphasis run opens mid-word — finish the deletion, keeping any RULE the removed sentence carried"
else
	orphan_n="$(git ls-files 'skills/*.md' 'skills/**/*.md' 2>/dev/null | wc -l | tr -d ' ')"
	ok "no-half-deleted-prose: $orphan_n shipped file(s) carry no sentence whose front was removed"
fi

# --- 14. the glossary stays tied to the tree -------------------------------

# A map of definitions treats drift, so a map that has itself gone stale is the
# disease one level up: an entry nobody cites, or a definition nobody can find,
# reads exactly like a live one. Three properties, each mechanical.
#
#   findable  every entry has a row in the index. check 8 catches a row pointing
#             at a missing entry; the reverse is silent, so it is checked here.
#   used      every entry is cited by at least one pass. An entry nothing points
#             at is prose no reader reaches, which is what the map exists to stop.
#   a definition, not an instruction
#             an entry never ADDRESSES the reader. "you"/"your" is the mechanical
#             tell: a definition describes a thing, an instruction addresses a
#             person, and an entry that starts instructing has become a stance
#             nobody acting will read. Banning modal words instead does not work
#             -- "decided by dependency, never by understanding" is a fact, and a
#             check that reds on it would be turned off within a week.
#
# NOT checked, deliberately: whether a term is defined somewhere OUTSIDE the map.
# Every instrument tried FOR THAT PROPERTY reds on legitimate USE, because using a
# term and redefining it are the same shape at a distance and only a reader can
# separate them -- and a guard that fails correct work is one everybody learns to
# wave through. That is a claim about this property, not about instruments in
# general: the slice-fields check below reds on a genuine disagreement and not on
# use, because it compares only at declaration positions inside a named passage,
# where a bare mention cannot reach. An instrument is possible wherever the
# scope can be narrowed that far; here it cannot.

map_dir=skills/glossary
map_index="$map_dir/SKILL.md"
if [ ! -f "$map_index" ]; then
	fail "glossary: $map_index is missing — the map's index is what every pointer resolves through"
else
	map_entries="$(git ls-files "$map_dir/vocabulary/*.md" "$map_dir/mechanics/*.md" 2>/dev/null || true)"
	if [ -z "$map_entries" ]; then
		fail "glossary: no tracked entries under $map_dir/vocabulary or $map_dir/mechanics — this check scanned nothing"
	else
		map_problems=''
		map_n=0
		for e in $map_entries; do
			map_n=$((map_n + 1))
			grep -qF "$e" "$map_index" || map_problems="$map_problems
$e: no row in the index — unfindable for a reader who cannot already name it"
			# Cited by a pass: any tracked skills/ file outside the map itself.
			cited=$(git ls-files 'skills/*.md' 'skills/**/*.md' 2>/dev/null \
				| grep -v "^$map_dir/" \
				| while IFS= read -r f; do grep -qF "$e" "$f" && echo x; done | wc -l | tr -d ' ')
			[ "${cited:-0}" -gt 0 ] || map_problems="$map_problems
$e: cited by no pass — an entry nothing points at is prose no reader reaches"
			if grep -qniE '\b(you|your|yours)\b' "$e"; then
				map_problems="$map_problems
$e: addresses the reader — an entry carries a definition, and what to DO about it belongs to the stance that acts"
			fi
			# Naming another entry's term without linking to it is how a second,
			# drifting definition starts. The term set is DERIVED from the entry
			# filenames rather than listed here, so it grows with the glossary and
			# cannot go stale against it. Both spellings, since prose hyphenates.
			for other in $map_entries; do
				[ "$other" = "$e" ] && continue
				term_slug="$(basename "$other" .md)"
				term_words="$(printf '%s' "$term_slug" | tr '-' ' ')"
				if grep -qiF "$term_words" "$e" || grep -qiF "$term_slug" "$e"; then
					grep -qF "$other" "$e" || map_problems="$map_problems
$e: names '$term_words' without linking $other — an unlinked mention is where a second definition starts"
				fi
			done
		done
		if [ -n "$map_problems" ]; then
			printf '%s\n' "$map_problems" | while IFS= read -r l; do
				[ -n "$l" ] && printf 'FAIL  glossary: %s\n' "$l" >&2
			done
			fail "glossary: an entry must be indexed, cited, and free of instruction"
		else
			ok "glossary: $map_n entr(y/ies) each indexed, cited by a pass, and stating a definition rather than an instruction"
		fi
	fi
fi

# --- 15. the two ports answer the shared predicates the same way -------------

# The parity check above reads SURFACE: a sibling exists, the usage lines match,
# the contract env vars match, the .ps1 is ASCII. It makes no claim about what the
# two implementations DO, and cannot: comparing behaviour needs the behaviour run.
# So a predicate written twice can diverge and stay green on everything else, and
# the divergence surfaces as the same call behaving differently depending on which
# shell the user's platform handed them.
#
# One table per predicate, each asked of both ports. Extraction is by function
# name and a MISSING function is a failure rather than a skip: renaming one
# silently is exactly how the pair would stop being compared while this check kept
# reporting ok. For the same reason a table on disk that no row below names is a
# failure, and so is an empty registry.
#
# One row per predicate, `|`-separated:
#   table | .sh file | sh function [helpers it calls] | .ps1 file | ps1 function [helpers] | answer
# `answer` is `print` when the predicate prints its answer, or `<yes>/<no>` when
# its exit status (bash) or truthiness (PowerShell) is the answer, named by those
# two words. In a table, every column but the last is an argument, in order, and
# the last is the expected answer; `-` is an empty string, in an argument and in an
# answer alike, and `\n` a newline. A table may sit on more than one row, once per
# helper that carries its own copy of the predicate, so every copy is asked.

pc_registry='squash-boundary.tsv|merge-pr.sh|squash_boundary_ok|merge-pr.ps1|Test-SquashBoundary|squash/merge
gh-post-marker.tsv|gh-post.sh|build_marker|gh-post.ps1|Get-PipelineMarker|print
gh-post-match.tsv|gh-post.sh|marker_matches build_marker|gh-post.ps1|Test-MarkerMatch Get-PipelineMarker|yes/no
gh-post-args.tsv|gh-post.sh|arg_kind|gh-post.ps1|Get-ArgKind|print
ci-verdict.tsv|merge-pr.sh|ci_verdict|merge-pr.ps1|Get-CiVerdict|print
ready-trigger.tsv|merge-pr.sh|ready_trigger|merge-pr.ps1|Test-ReadyTrigger|yes/no
workflow-name.tsv|merge-pr.sh|workflow_name|merge-pr.ps1|Get-WorkflowName|print
flip-await.tsv|merge-pr.sh|awaits_flip|merge-pr.ps1|Test-AwaitsFlip|yes/no
worktree-home.tsv|setup-worktree.sh|resolve_worktree_home home_file_value|setup-worktree.ps1|Resolve-WorktreeHome Get-HomeFileValue|print
worktree-home.tsv|setup-workspace.sh|resolve_worktree_home home_file_value|setup-workspace.ps1|Resolve-WorktreeHome Get-HomeFileValue|print
worktree-home.tsv|merge-pr.sh|resolve_worktree_home home_file_value|merge-pr.ps1|Resolve-WorktreeHome Get-HomeFileValue|print
worktree-home.tsv|remove-worktree.sh|resolve_worktree_home home_file_value|remove-worktree.ps1|Resolve-WorktreeHome Get-HomeFileValue|print
config-overlay.tsv|merge-pr.sh|read_config_scalar|merge-pr.ps1|Get-ConfigScalar|print
config-overlay-nested.tsv|remove-worktree.sh|read_config_nested|remove-worktree.ps1|Get-ConfigNested|print'

pc_registered=''
pc_unregistered=''
pc_count=0
while IFS='|' read -r pc_table pc_sh pc_shfns pc_ps1 pc_psfns pc_answer; do
	[ -n "$pc_table" ] || continue
	pc_count=$((pc_count + 1))
	pc_registered="$pc_registered $pc_table "
	pc_cases="scripts/port-cases/$pc_table"
	pc_label="port-cases[$pc_table: ${pc_sh%.sh}]"
	pc_fn=${pc_shfns%% *}
	pc_psfn=${pc_psfns%% *}

	if [ ! -f "$pc_cases" ]; then
		fail "$pc_label: $pc_cases is missing — the shared table is what makes this a comparison"
		continue
	fi
	pc_n=$(grep -cv '^#' "$pc_cases" || true)
	if [ "$pc_n" -lt 1 ]; then
		# A table gutted to comments answers every comparison with silence, and silence
		# compares equal to silence. That is the vacuous pass this check exists to deny.
		fail "$pc_label: $pc_cases holds no cases — an empty table agrees with itself"
		continue
	fi
	pc_tmp="$(mktemp -d)" || exit 2

	python3 - "bin/$pc_sh" "$pc_shfns" "bin/$pc_ps1" "$pc_psfns" "$pc_tmp" <<'PY'
import sys
sh_path, sh_fns, ps1_path, ps_fns, out = sys.argv[1:6]

def extract(path, names, opener, dest):
    src = open(path, encoding="utf-8").read()
    parts = []
    for name in names.split():
        i = src.find(opener(name))
        j = src.find("\n}\n", i)
        if i < 0 or j < 0:
            sys.exit(name + " not found in " + path)
        parts.append(src[i:j + 3])
    open(dest, "w", encoding="utf-8").write("\n".join(parts))

extract(sh_path, sh_fns, lambda n: n + "() {", out + "/fn.sh")
extract(ps1_path, ps_fns, lambda n: "function " + n + " {", out + "/fn.ps1")
PY
	pc_extract=$?

	if [ "$pc_extract" -ne 0 ]; then
		fail "$pc_label: could not extract both predicates — a rename leaves the pair uncompared while this check still reports ok"
		rm -rf "$pc_tmp"
		continue
	fi

	# bash side. Written for bash 3.2, which is what /bin/bash is on macOS: an empty
	# array under `set -u` is expanded through ${a[@]+...} rather than bare. printf
	# rather than echo, whose XSI form under sh rewrites the backslashes in `\\n`.
	{
		printf '%s\n' "set -u"
		printf '%s\n' ". $pc_tmp/fn.sh"
		printf '%s\n' 'answer="$1"; tab="	"; nl="'
		printf '%s\n' '"'
		printf '%s\n' 'while IFS= read -r line; do'
		printf '%s\n' '  case "$line" in "#"*) continue ;; esac'
		printf '%s\n' '  IFS="$tab" read -r -a f <<<"$line"'
		printf '%s\n' '  n=${#f[@]}; exp=${f[$((n - 1))]}; args=(); k=0'
		printf '%s\n' '  while [ "$k" -lt $((n - 1)) ]; do'
		printf '%s\n' '    v=${f[$k]}; [ "$v" = - ] && v=""; v=${v//\\n/$nl}; args+=("$v"); k=$((k + 1))'
		printf '%s\n' '  done'
		printf '%s\n' '  if [ "$answer" = print ]; then'
		printf '%s\n' "    got=\$($pc_fn \${args[@]+\"\${args[@]}\"})"
		printf '%s\n' "  elif $pc_fn \${args[@]+\"\${args[@]}\"}; then got=\${answer%%/*}"
		printf '%s\n' '  else got=${answer#*/}; fi'
		printf '%s\n' '  [ -n "$got" ] || got=-'
		printf '%s\n' '  printf "%s\t%s\n" "$exp" "$got"'
		printf '%s\n' "done < $pc_cases"
	} > "$pc_tmp/run.sh"
	bash "$pc_tmp/run.sh" "$pc_answer" > "$pc_tmp/out.sh" 2>"$pc_tmp/err.sh" </dev/null || true

	pc_bad="$(awk -F'\t' '$1 != $2 { print "    row " NR ": bash said " $2 ", the table says " $1 }' "$pc_tmp/out.sh")"
	pc_rows=$(grep -c . "$pc_tmp/out.sh" || true)

	if [ "$pc_rows" != "$pc_n" ]; then
		sed 's/^/      /' "$pc_tmp/err.sh" >&2
		fail "$pc_label: bash answered $pc_rows of $pc_n case(s) — the driver did not read the whole table"
	elif [ -n "$pc_bad" ]; then
		printf '%s\n' "$pc_bad" >&2
		fail "$pc_label: bin/$pc_sh disagrees with the table"
	elif ! command -v pwsh >/dev/null 2>&1; then
		skip "$pc_label: bash agrees with all $pc_n case(s), but pwsh is not on PATH so bin/$pc_ps1 was NOT compared here; the check job on ubuntu-latest ships pwsh and does compare it"
	else
		# Quoted heredoc: the driver is PowerShell, and an unquoted one lets the
		# shell expand $line and $f before pwsh ever sees them. Paths arrive as
		# arguments for the same reason. Arguments are splatted POSITIONALLY, in
		# table order, and empty fields are dropped as bash's tab-IFS read drops
		# them, so both drivers see the same argument list.
		cat > "$pc_tmp/run.ps1" <<'PS'
param([string] $Fn, [string] $Cases, [string] $Func, [string] $Answer)
. $Fn
foreach ($line in Get-Content -Encoding utf8 $Cases) {
    if ($line.StartsWith('#')) { continue }
    $f = @($line -split "`t" | Where-Object { $_ -ne '' })
    $vals = @()
    for ($k = 0; $k -lt $f.Count - 1; $k++) {
        $v = $f[$k]
        if ($v -eq '-') { $v = '' }
        $vals += $v.Replace('\n', "`n")
    }
    if ($Answer -eq 'print') {
        $got = (& $Func @vals) -join "`n"
    } else {
        $words = $Answer -split '/'
        $got = if (& $Func @vals) { $words[0] } else { $words[1] }
    }
    if ($got -eq '') { $got = '-' }
    "$($f[$f.Count - 1])`t$got"
}
PS
		pwsh -NoProfile -NonInteractive -File "$pc_tmp/run.ps1" "$pc_tmp/fn.ps1" "$pc_cases" "$pc_psfn" "$pc_answer" > "$pc_tmp/out.ps1" 2>"$pc_tmp/err.ps1" </dev/null || true
		pc_prows=$(grep -c . "$pc_tmp/out.ps1" || true)
		if [ "$pc_prows" != "$pc_n" ]; then
			sed 's/^/      /' "$pc_tmp/err.ps1" >&2
			fail "$pc_label: pwsh answered $pc_prows of $pc_n case(s) — the driver did not read the whole table"
		else
			pc_pbad="$(awk -F'\t' '$1 != $2 { print "    row " NR ": pwsh said " $2 ", the table says " $1 }' "$pc_tmp/out.ps1")"
			pc_diff="$(paste "$pc_tmp/out.sh" "$pc_tmp/out.ps1" | awk -F'\t' '$2 != $4 { print "    row " NR ": bash said " $2 ", pwsh said " $4 }')"
			if [ -n "$pc_pbad" ]; then
				printf '%s\n' "$pc_pbad" >&2
				fail "$pc_label: bin/$pc_ps1 disagrees with the table"
			elif [ -n "$pc_diff" ]; then
				printf '%s\n' "$pc_diff" >&2
				fail "$pc_label: the two ports disagree — surface parity cannot see this"
			else
				ok "$pc_label: both ports answer all $pc_n shared case(s) identically, and as the table says"
			fi
		fi
	fi
	rm -rf "$pc_tmp"
done <<EOF
$pc_registry
EOF

for pc_file in scripts/port-cases/*.tsv; do
	[ -f "$pc_file" ] || continue
	case "$pc_registered" in
	*" ${pc_file##*/} "*) ;;
	*) pc_unregistered="$pc_unregistered ${pc_file##*/}" ;;
	esac
done
if [ "$pc_count" -lt 1 ]; then
	fail "port-cases: the registry names no predicate — this check compared nothing"
elif [ -n "$pc_unregistered" ]; then
	fail "port-cases: table(s) no registry row names:$pc_unregistered — a case there is asked of neither port"
fi

# --- 16. the slice-field enumerations agree -----------------------------------

# A field enumerated in N places has nothing keeping the N in sync, and check 12
# is what makes that drift invisible: a skill may not cite another skill, so each
# copy of an enumeration is internally consistent and structurally forbidden from
# pointing at its siblings. Two copies disagreeing is unreachable by every other
# check here, by design. This is what check 12 costs, paid back.
#
# THE FIELD SET IS DERIVED, NOT LISTED. skills/glossary/vocabulary/grounding-depth.md
# declares itself the canonical list, so a second hand-written copy here would be
# one more enumeration with nothing comparing it -- the disease one level up, in
# the checker for it. The names are read out of that entry's own bold run, which
# means a field ADDED there reds every copy that lacks it on the next run. The
# entry is the SOURCE and so is not itself compared: it would be compared against
# itself and pass whatever it said.
#
# What genuinely cannot be derived is the ALIASES table -- one seat writes
# `Derives` and another "artifacts derived", and a checker admitting one spelling
# would be a spelling rule wearing a consistency rule's clothes. Each derived
# name is its own default spelling, so a new field arrives already matchable.
#
# PASSAGES is listed, and that half is not derivable: it names one enumerating
# passage per entry as (path, start, end, mode). The scope is the PASSAGE and
# never the file, because every one of these files says "goal", "brief" and
# "verify" in ordinary prose many lines away -- a whole-file search returns green
# whatever the enumeration says. Anchors are matched against whitespace-collapsed
# text so re-wrapping a paragraph cannot truncate a scope.
#
# THE ANCHORS ARE SENTINELS AND CARRY NO VOCABULARY OF THEIR OWN -- a
# `gate-anchor:enum-N:begin`/`:end` pair written beside each passage, greppable
# with `git grep gate-anchor`. They used to be phrases lifted out of the prose
# they delimited ("## The slice fields", "#### Sub-issue B"), which coupled this
# registry to words the corpus renames: a rename then had to either reword the
# anchor in the same commit or keep the old label in shipped prose to hold the
# gate green, and a release took the second of those. A sentinel names no unit
# the corpus is organised around, so no rename of a pass, a slice or a sub-issue
# reaches it.
#
# FIVE OF THE SIX ARE SENTINELS AND THE SIXTH CANNOT BE, which is information
# rather than an oversight. That one is a skill's frontmatter `description`, and
# a YAML block scalar carries no comment: anything written inside it ships in the
# description, and a pair placed at the key boundary instead would widen the
# compared scope from the field run to the WHOLE description. That passage is
# `prose` mode, where a spelling anywhere in the scope counts, so the widening
# re-creates one level down the defect the scoping above exists to prevent --
# `model` and `verify` are bare aliases, so one more sentence in that description
# could satisfy a field its enumeration had dropped, and nothing would fire.
# Correctness of the guard beats uniformity of the mechanism, so those anchors
# stay phrase-based and a rename of the depth vocabulary adjudicates them by
# hand. The fenced template is the other awkward placement and it CAN stay tight:
# no invisible comment survives a code fence, so that pair rides on two heading
# lines, with the prose above the fence telling a reader not to copy them into
# what it emits.
#
#   prose     the enumeration is one sentence; a spelling anywhere in it counts.
#   declared  the enumeration is a bullet list or a template, where the same word
#             recurs in the surrounding prose ("Wave 2 owns those" sits inside the
#             emit template). A spelling counts only at a DECLARATION position --
#             after a list marker or a bold run, or followed by a colon.
#
# Deliberately NOT every file naming a field: a seat naming `Owns` and
# `Do NOT touch` where a fence is adjudicated is USING two fields rather than
# listing nine, and holding it to the whole set would red on correct prose.
#
# An anchor that no longer resolves is a FAILURE and never a skip, because
# rewording one is exactly how a passage would stop being compared while this
# check kept printing ok. A sentinel someone tidied away out of a passage is that
# same failure wearing a different cause, and it reds here for the same reason.

enum_out="$(mktemp)" || exit 2
python3 - >"$enum_out" 2>&1 <<'ENUMPY'
import pathlib
import re

# The canonical entry, and the bold run inside it that lists the fields.
CANON = (
    "skills/glossary/vocabulary/grounding-depth.md",
    "The full set a dispatchable slice carries",
    "**That slice-field list is the canonical one.**",
)

# Extra spellings per derived field name. The derived name is always a spelling
# in its own right, so a field absent from this table is still matched.
ALIASES = {
    "owns": ("owned file", "owned-file"),
    "do not touch": ("do-not-touch", "boundaries"),
    "derives": ("artifacts derived", "derived artifact"),
    "depends-on": ("depends on",),
    "framework skill to open with": ("framework skill", "skill to invoke"),
    "model tier": ("model", "model hint", "standard tier", "top tier"),
    "verify bar": ("verify",),
}

PASSAGES = (
    # The one passage that cannot carry a sentinel -- see the note above.
    ("skills/ground/SKILL.md",
     "horizon emits at SLICE depth", "everything past it at SHAPE depth", "prose"),
    ("skills/ground/SKILL.md",
     "gate-anchor:enum-2:begin", "gate-anchor:enum-2:end", "prose"),
    ("skills/ground/references/slicing.md",
     "gate-anchor:enum-3:begin", "gate-anchor:enum-3:end", "declared"),
    ("skills/ground/references/emitting.md",
     "gate-anchor:enum-4:begin", "gate-anchor:enum-4:end", "declared"),
    ("skills/orchestrate/SKILL.md",
     "gate-anchor:enum-5:begin", "gate-anchor:enum-5:end", "prose"),
    ("docs/mental-model.md",
     "gate-anchor:enum-6:begin", "gate-anchor:enum-6:end", "prose"),
)


def collapse(s):
    return re.sub(r"\s+", " ", s)


def read(path, cache={}):
    if path not in cache:
        cache[path] = pathlib.Path(path).read_text(encoding="utf-8", errors="replace")
    return cache[path]


def scope(path, start, end):
    """The passage between two anchors, whitespace-collapsed and lowercased."""
    text = collapse(read(path))
    i = text.find(collapse(start))
    if i < 0:
        return None, "no longer starts with %r" % start
    j = text.find(collapse(end), i + len(collapse(start)))
    if j < 0:
        return None, "no longer ends before %r" % end
    return text[i:j].lower(), None


def names_at(passage):
    """Field names from the canonical entry's own bold run."""
    run = re.search(r"\*\*(.+?)\*\*", passage)
    if not run:
        return []
    out = []
    for part in run.group(1).replace("`", "").split(","):
        part = part.strip()
        for prefix in ("and ", "the "):
            if part.startswith(prefix):
                part = part[len(prefix):]
        if part:
            out.append(part)
    return out


def names_it(passage, spelling, mode):
    if mode == "prose":
        return spelling in passage
    return (
        ("- " + spelling) in passage
        or ("**" + spelling) in passage
        or (spelling + ":") in passage
    )


problems = []
canonical, err = scope(*CANON)
fields = names_at(canonical) if canonical else []

if err:
    problems.append(
        "%s: the canonical slice-field list %s - every comparison below derives "
        "its field names from that passage, so this check compared nothing"
        % (CANON[0], err)
    )
elif not fields:
    problems.append(
        "%s: the canonical slice-field list yielded no field names - this check "
        "compared nothing" % CANON[0]
    )
if not PASSAGES:
    problems.append("the passage registry is empty - this check compared nothing")

compared = 0
if fields:
    for path, start, end, mode in PASSAGES:
        if not pathlib.Path(path).is_file():
            problems.append(
                "%s: registered as enumerating the slice fields but absent from "
                "the tree - a rename here retires the comparison instead of "
                "failing it" % path
            )
            continue
        passage, err = scope(path, start, end)
        if err:
            problems.append(
                "%s: the enumerating passage %s - re-anchor it here, or this "
                "passage stops being compared while the check keeps reporting ok"
                % (path, err)
            )
            continue
        compared += 1
        for field in fields:
            spellings = (field,) + ALIASES.get(field, ())
            if not any(names_it(passage, s, mode) for s in spellings):
                problems.append(
                    "%s: the slice-field enumeration at %r never names '%s' - a "
                    "list short by one member reads as complete, and nothing else "
                    "in this gate can see the copies disagree"
                    % (path, start, field)
                )

print("%d %d" % (compared, len(fields)))
for problem in problems:
    print(problem)
ENUMPY
enum_status=$?

if [ "$enum_status" -ne 0 ]; then
	sed 's/^/      /' "$enum_out" >&2
	fail "slice-fields: the reader crashed — the enumerations could not be compared"
else
	enum_counts="$(sed -n '1p' "$enum_out")"
	enum_passages="${enum_counts% *}"
	enum_fields="${enum_counts#* }"
	enum_bad="$(sed '1d' "$enum_out")"
	case ${enum_passages:-x}${enum_fields:-x} in
	*[!0-9]*)
		fail "slice-fields: the reader printed no counts — this check compared nothing"
		;;
	*)
		if [ "$enum_passages" -eq 0 ] || [ "$enum_fields" -eq 0 ]; then
			fail "slice-fields: $enum_passages passage(s) against $enum_fields field(s) — this check compared nothing"
		elif [ -n "$enum_bad" ]; then
			printf '%s\n' "$enum_bad" | sed 's/^/FAIL  slice-fields: /' >&2
			fail "slice-fields: name the missing field where its enumeration lives — the canonical set is derived from skills/glossary/vocabulary/grounding-depth.md, so a field added there is one every copy now owes"
		else
			ok "slice-fields: $enum_passages passage(s) against the $enum_fields field(s) derived from the canonical entry, every field named in every one"
		fi
		;;
	esac
fi
rm -f "$enum_out"

# --- 17. the procedures home holds procedure, not stance ----------------------

# Check 12 admits skills/procedures/ as a citable target on ONE property: an
# entry carries a procedure whose steps are identical at every seat. This is
# that property with an instrument behind it, so opening the citation rule does
# not quietly become a licence to move any prose into a shared home. It is
# check 14's sibling — the same three questions asked of a different home —
# and the reason both exist is that a home which has itself gone stale, or which
# has started holding stance, reads exactly like a live one.
#
#   no seat named  a SEAT's name in an entry is the mechanical tell that the
#                  prose around it is what ONE stance does, which differs per
#                  stance and so belongs where that reader acts. Moving such a
#                  rule here would not remove a duplicate, it would hand a rule
#                  with one reader a second one. The guard is therefore not a
#                  fence around the extraction — it is the extraction's own
#                  admission test, and it says what may move.
#   findable       every entry has a row in the spine. Check 8 catches a row
#                  pointing at a missing entry; the reverse is silent.
#   used           every entry is cited by at least one file outside this home.
#                  An entry nothing points at is prose no reader reaches — and
#                  it is an extraction's own failure shape: prose moved here
#                  while the restatement it replaced was deleted and never
#                  re-pointed leaves no dangling path for check 8 to find.
#
# THE SEAT SET IS THE WHOLE PIPELINE'S, NOT THE TWO OBVIOUS ONES. The pattern
# covers dispatcher, implementer, reviewer and searcher — the seats
# skills/ground-rules/SKILL.md itself enumerates — plus runner, the process that
# drains a gate queue and comments a verdict. Two names caught nothing that the
# full set does not, and the two it omitted were both live in this home's first
# draft: `a runner` inside a config key's meaning, and `a searcher` inside
# another's, neither of which the narrower pattern could see. An enumerated ban
# is satisfied by every form it omits, so this list is the floor rather than the
# boundary: adjudicate a new entry against the PROPERTY, and where prose needs a
# word on this list, second person is the way out of it, never a bound bolted
# onto the test.
#
# SECOND PERSON IS DELIBERATELY NOT BANNED HERE, and this is the one place this
# home's guard differs from check 14's. The glossary bans "you"/"your" because a
# DEFINITION describes a thing and an entry that starts instructing has become a
# stance. A PROCEDURE is the opposite: it legitimately says run this, then verify
# that, so importing that ban would fail every procedure ever written. The seat
# name is the tell that works for this home; reader-address is not.
#
# The scope is every .md under skills/procedures/ that git tracks OR that is
# untracked and not ignored, the spine included — a spine that named a seat while
# indexing seat-free entries would be stating the admission property in prose
# that fails it. `--others --exclude-standard` is load-bearing rather than
# incidental, for the reason check 10 gives for the same flag: a home that is
# NEW is exactly what this check exists to weigh, and tracked-only it would be
# invisible until `git add` — a false green on the run an author actually reads,
# and on the very change that creates the home.

proc_dir=skills/procedures
proc_index="$proc_dir/SKILL.md"
if [ ! -f "$proc_index" ]; then
	fail "procedures: $proc_index is missing — the home's index is what every citation resolves through"
else
	# Read the set line-at-a-time out of a FILE rather than iterating an unquoted
	# variable. A path holding a space would otherwise word-split into two paths
	# that do not exist, both skipped, and that entry would vanish from all three
	# tests below while the check still printed ok — the silent-drop shape, not a
	# loud failure. A redirect from a file is not a pipe, so the counters and the
	# problem list mutated inside the loop survive it.
	proc_list="$(mktemp)" || exit 2
	git ls-files --cached --others --exclude-standard "$proc_dir/*.md" 2>/dev/null | sort -u >"$proc_list"
	proc_problems=''
	proc_seen=0
	proc_n=0
	while IFS= read -r e; do
		[ -n "$e" ] || continue
		[ -f "$e" ] || continue
		proc_seen=$((proc_seen + 1))
		# The spine is held to the seat-name ban with the entries; the findable
		# and used tests below are about what it INDEXES, so it skips those.
		if grep -qniE '\b(dispatchers?|implementers?|reviewers?|searchers?|runners?)\b' "$e"; then
			proc_problems="$proc_problems
$e: names a seat — that prose is what ONE stance does, so restate it where its reader acts rather than here"
		fi
		if [ "$e" != "$proc_index" ]; then
			proc_n=$((proc_n + 1))
			grep -qF "$e" "$proc_index" || proc_problems="$proc_problems
$e: no row in the spine — unfindable for a reader who cannot already name it"
			proc_cited=$(git ls-files 'skills/*.md' 'skills/**/*.md' 2>/dev/null \
				| grep -v "^$proc_dir/" \
				| while IFS= read -r f; do grep -qF "$e" "$f" && echo x; done | wc -l | tr -d ' ')
			[ "${proc_cited:-0}" -gt 0 ] || proc_problems="$proc_problems
$e: cited by no pass — an extracted procedure nothing points at is prose no reader reaches"
		fi
	done <"$proc_list"
	rm -f "$proc_list"
	# Three independent verdicts rather than a chain: scanning nothing and holding
	# a bad entry are different failures, and an elif would hide the second.
	if [ "$proc_seen" -eq 0 ]; then
		fail "procedures: no .md under $proc_dir was measured — this check scanned nothing"
	elif [ "$proc_n" -eq 0 ]; then
		fail "procedures: no entries under $proc_dir beside its spine — this check scanned nothing"
	elif [ -n "$proc_problems" ]; then
		printf '%s\n' "$proc_problems" | while IFS= read -r l; do
			[ -n "$l" ] && printf 'FAIL  procedures: %s\n' "$l" >&2
		done
		fail "procedures: an entry must be indexed, cited, and free of any seat's name"
	else
		ok "procedures: $proc_n entr(y/ies) each indexed, cited by a pass, and naming no seat (second person is deliberately permitted — these are procedures)"
	fi
fi

# --- 18. shipped prose names a capability, never a host's tool literal --------

# .agents/rules/helpers.md: shipped prose names the CAPABILITY and leaves resolution to
# skills/procedures/host-tools.md, the one file allowed to name a host's tools,
# models and paths. That rule was held by reading prose alone, so a tool literal
# written after the last reading survived until somebody read for it again, and
# fixing the instances by hand is the bill a rule with no instrument sends every
# time.
#
# THE LITERAL SET IS DERIVED, NOT LISTED. This is the second application of the
# reasoning check 16 states for the slice fields: a hand copy of the tool names
# here would be one more list with nothing comparing it -- the disease one level
# up, inside the checker for it. The names are read out of the mappings table's
# own Claude Code column, so adding a row there is what arms this check for that
# tool and there is no second place to remember. The table is the SOURCE and so
# is not scanned: it would be compared against itself and pass whatever it said.
# A source that cannot be read, or that yields no literals, is a FAILURE and
# never a skip, for the reason check 16 gives about its own canonical passage --
# a check comparing nothing goes on printing ok.
#
# A TOOL LITERAL IS A BARE CamelCase TOKEN in that column, which is what parts a
# tool from everything else sharing the column: the manifest path, two
# frontmatter keys and several parameter assignments (`run_in_background: true`,
# `model: "opus"`), none of them a thing a seat RUNS. Four passes name that
# manifest path legitimately, so a check reading every backticked literal in the
# column would red on correct prose on its first run. Codex names its tools in
# snake_case, which is the other half of why one column is read and not both.
#
# THE SUBJECT IS A CODE SPAN, NEVER THE BARE STRING, and that is the difference
# between this check and one the next author routes around. Four usages of a
# tool name are legitimate and all four are live here: the mappings table
# itself; a generic container type in a slicing example (`Monitor[]`) standing
# for any registry-like type; a section heading naming a passage; and the italic
# cross-references pointing at that heading. The heading and the
# cross-references are not code spans at all, and the container is a different
# TOKEN -- so each is admitted by a property rather than by an exemption naming
# it, and no rename can un-admit one.
#
# WHERE THE KIND CANNOT BE READ MECHANICALLY IT FAILS CLOSED. A span equal to
# the literal names the tool; a span carrying container syntax (`X[]`, `X<T>`)
# is a type; a span holding the literal as its own token in any other
# arrangement is reported unclassified and reds the gate, because a guard that
# cannot tell a tool from a type is a guard whose green means nothing.
#
# The scope is every .md under skills/ that git tracks OR that is untracked and
# not ignored -- skills/ is what ships, and the second half is there for check
# 10's reason: a new pass is exactly what this check exists to read, and
# tracked-only it stays invisible until `git add`. AGENTS.md and its
# .agents/rules/ chapters, README.md and docs/ are out of scope for check 9's
# reason -- they are only ever read as this repository's own, where naming the
# host this repo's gate and helpers run on is a fact about this repo rather than
# a host shipped into somebody else's prose.

vendor_src='skills/procedures/host-tools.md'
vendor_list="$(mktemp)" || exit 2
git ls-files --cached --others --exclude-standard 'skills/*.md' 2>/dev/null | sort -u >"$vendor_list"
vendor_out="$(mktemp)" || exit 2
python3 - "$vendor_src" "$vendor_list" >"$vendor_out" 2>&1 <<'VENDORPY'
import pathlib
import re
import sys

source, listing = sys.argv[1], sys.argv[2]

# Container syntax a host tool literal never carries, and the one arrangement
# that reads as a TYPE rather than as a tool.
CONTAINER = r"(\[\]|<[^<>]*>)"


def literals(text):
    """Bare CamelCase tokens backticked in the table's Claude Code column."""
    found = []
    for line in text.splitlines():
        if not line.startswith("|"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) != 3 or cells[1] == "Claude Code":
            continue
        if set(cells[1]) <= set("-: "):
            continue
        for span in re.findall(r"`([^`\n]+)`", cells[1]):
            if re.fullmatch(r"[A-Z][A-Za-z0-9]*", span) and span != span.upper():
                found.append(span)
    return sorted(set(found))


def stands_alone(span, literal):
    """True where the literal is its own token inside the span.

    `ListAgents` is not an occurrence of `Agent`, and `Monitors` is not one of
    `Monitor`: glued to an identifier character it is a different word, and
    reporting it would red on prose this rule has no claim on.
    """
    for m in re.finditer(re.escape(literal), span):
        before = span[m.start() - 1] if m.start() else ""
        after = span[m.end():m.end() + 1]
        if before and (before.isalnum() or before == "_"):
            continue
        if after and (after.isalnum() or after == "_"):
            continue
        return True
    return False


problems = []
lits = []
try:
    table = pathlib.Path(source).read_text(encoding="utf-8", errors="replace")
except OSError as err:
    problems.append(
        "%s: the mappings table could not be read (%s) - every literal below is "
        "derived from it, so this check scanned nothing" % (source, err)
    )
else:
    lits = literals(table)
    if not lits:
        problems.append(
            "%s: no host tool literal parsed out of the Claude Code column - "
            "this check scanned nothing" % source
        )

scanned = 0
for path in pathlib.Path(listing).read_text(encoding="utf-8").split("\n"):
    if not path or path == source or not pathlib.Path(path).is_file():
        continue
    scanned += 1
    if not lits:
        continue
    text = pathlib.Path(path).read_text(encoding="utf-8", errors="replace")
    for n, line in enumerate(text.splitlines(), 1):
        for span in re.findall(r"`([^`\n]+)`", line):
            for lit in lits:
                if not stands_alone(span, lit):
                    continue
                if span == lit:
                    problems.append(
                        "%s:%d: names the host tool `%s` in shipped prose - name "
                        "the CAPABILITY and leave resolution to %s, the one file "
                        "allowed to name a host's tools" % (path, n, lit, source)
                    )
                elif not re.fullmatch(re.escape(lit) + CONTAINER, span):
                    problems.append(
                        "%s:%d: the code span `%s` carries `%s` as its own token "
                        "and this check cannot read which it is, a tool or a "
                        "type, so it fails closed - name the capability, or "
                        "write the span so its kind is unambiguous"
                        % (path, n, span, lit)
                    )

print("%d %d" % (scanned, len(lits)))
for problem in problems:
    print(problem)
VENDORPY
vendor_status=$?
rm -f "$vendor_list"

if [ "$vendor_status" -ne 0 ]; then
	sed 's/^/      /' "$vendor_out" >&2
	fail "host-literals: the reader crashed — shipped prose was not read for host tool literals"
else
	vendor_counts="$(sed -n '1p' "$vendor_out")"
	vendor_files="${vendor_counts% *}"
	vendor_lits="${vendor_counts#* }"
	vendor_bad="$(sed '1d' "$vendor_out")"
	case ${vendor_files:-x}${vendor_lits:-x} in
	*[!0-9]*)
		fail "host-literals: the reader printed no counts — this check scanned nothing"
		;;
	*)
		if [ "$vendor_files" -eq 0 ] || [ "$vendor_lits" -eq 0 ]; then
			# The reader's own reason for the empty set, which is the whole
			# diagnostic on this branch: "scanned nothing" says the check is
			# blind and never why, and the why is what gets it re-armed.
			[ -n "$vendor_bad" ] && printf '%s\n' "$vendor_bad" | sed 's/^/FAIL  host-literals: /' >&2
			fail "host-literals: $vendor_files file(s) against $vendor_lits literal(s) — this check scanned nothing"
		elif [ -n "$vendor_bad" ]; then
			printf '%s\n' "$vendor_bad" | sed 's/^/FAIL  host-literals: /' >&2
			fail "host-literals: name the capability where its reader acts — the literal set is derived from $vendor_src, so a row added there is one every pass now owes"
		else
			ok "host-literals: $vendor_files skills/ file(s) against the $vendor_lits tool literal(s) derived from $vendor_src, none named in shipped prose"
		fi
		;;
	esac
fi
rm -f "$vendor_out"

# --- 19. each seat's load stays within the bound recorded for it --------------

# Check 10 bounds what a FILE weighs and what a sub-skill's directory weighs;
# neither is what an agent pays, which is the files its seat has open at the step
# it has reached. scripts/seat-load.txt declares that, per seat, mode and step,
# and this check sums a word count over it, so a change that grows a seat's load
# fails before it ships rather than being noticed in a slow run.
#
# THE COUNT IS PYTHON'S, NOT wc's. A word is a run of non-whitespace in the file
# read as UTF-8 (`len(text.split())`). `wc -w` is not one instrument: GNU wc in
# a UTF-8 locale and macOS wc disagree by several words a file on this prose, and
# an exact bound recorded on one fails on the other. Check 10 keeps `wc -w`,
# since a ceiling tolerates that drift and an exact bound does not.
#
# THE BOUND IS A RATCHET, AND IT RATCHETS BOTH WAYS. A load above its bound
# fails; so does one below it, because slack left in a bound is room the next
# change grows into unseen. A change that shrinks a load lowers the bound in the
# same PR, and the failure names the value to write.
#
# THE MANIFEST CANNOT INVENT A ROUTE. Every file it lists for a seat must be
# named, by its repo path verbatim, by the seat's root or by a file the seat
# opened earlier in the same mode; a file nothing names is an orphan and fails,
# as does a file that does not exist. So deleting a spine's pointer to a
# reference reds here until the manifest stops loading it, and the manifest and
# the prose cannot drift apart while both stay green. A seat, mode or step with
# no bound, a bound for one that is not declared, and a manifest that declares
# nothing are failures too, never skips: a check comparing nothing goes on
# printing ok.

load_manifest='scripts/seat-load.txt'
load_out="$(mktemp)" || exit 2
python3 - "$load_manifest" >"$load_out" 2>&1 <<'LOADPY'
import pathlib
import sys

manifest = sys.argv[1]
problems = []
roots, modes, opens, bounds = {}, {}, {}, {}
seat_order = []


def problem(text):
    problems.append(text)


def words(path, cache={}):
    """Whitespace-separated tokens of the file read as UTF-8, on every platform."""
    if path not in cache:
        try:
            cache[path] = len(pathlib.Path(path).read_text(encoding="utf-8").split())
        except (OSError, UnicodeDecodeError):
            cache[path] = None
    return cache[path]


try:
    lines = pathlib.Path(manifest).read_text(encoding="utf-8").splitlines()
except OSError as err:
    print("PROBLEM %s: could not be read (%s) - no seat was measured" % (manifest, err))
    sys.exit(0)

for n, line in enumerate(lines, 1):
    fields = line.split("#", 1)[0].split()
    if not fields:
        continue
    kind, rest = fields[0], fields[1:]
    where = "%s:%d" % (manifest, n)
    if kind == "root" and len(rest) == 2:
        if rest[0] in roots:
            problem("%s: a second root for %s" % (where, rest[0]))
            continue
        seat_order.append(rest[0])
        roots[rest[0]] = rest[1]
    elif kind in ("modes", "open", "bound") and rest and rest[0] not in roots:
        problem("%s: %s names the seat %s before its root line" % (where, kind, rest[0]))
    elif kind == "modes" and len(rest) >= 2:
        if rest[0] in modes:
            problem("%s: a second modes line for %s" % (where, rest[0]))
            continue
        modes[rest[0]] = rest[1:]
    elif kind == "open" and len(rest) >= 4:
        seat, which, step, paths = rest[0], rest[1], rest[2], rest[3:]
        declared = modes.get(seat)
        if declared is None:
            problem("%s: open names %s before its modes line" % (where, seat))
            continue
        chosen = declared if which == "*" else which.split(",")
        unknown = [m for m in chosen if m not in declared]
        if unknown:
            problem("%s: mode(s) %s are not declared for %s" % (where, " ".join(unknown), seat))
            continue
        opens.setdefault(seat, []).append((step, set(chosen), paths))
    elif kind == "bound" and len(rest) == 4:
        seat, mode, step, value = rest
        if not value.isdigit():
            problem("%s: the bound %s is not a whole number of words" % (where, value))
            continue
        key = (seat, mode, step)
        if key in bounds:
            problem("%s: a second bound for %s/%s at %s" % (where, seat, mode, step))
            continue
        bounds[key] = int(value)
    else:
        problem("%s: not a root, modes, open or bound line of the right length" % where)

used = set()
for seat in seat_order:
    root = roots[seat]
    if not pathlib.Path(root).is_file():
        problem("%s: the root %s does not exist" % (seat, root))
        continue
    if seat not in modes:
        problem("%s: no modes line, so no mode of it was measured" % seat)
        continue
    if not opens.get(seat):
        problem("%s: no open line, so the seat loads nothing this check can see" % seat)
        continue
    for mode in modes[seat]:
        steps, seen, namers, total = [], [], [root], 0
        broke = False
        for step, chosen, paths in opens[seat]:
            if mode not in chosen:
                continue
            added = []
            for path in paths:
                if path in seen:
                    problem("%s/%s: %s is opened twice, so it would be counted twice" % (seat, mode, path))
                    broke = True
                    continue
                if not pathlib.Path(path).is_file():
                    problem("%s/%s: %s at %s does not exist" % (seat, mode, path, step))
                    broke = True
                    continue
                if path != root and not any(
                    path in pathlib.Path(namer).read_text(encoding="utf-8", errors="replace")
                    for namer in namers
                ):
                    problem(
                        "%s/%s: %s at %s is an orphan - neither the root %s nor any file "
                        "the seat opened before it names it" % (seat, mode, path, step, root)
                    )
                    broke = True
                count = words(path)
                if count is None:
                    problem("%s/%s: %s could not be read as UTF-8 to count its words" % (seat, mode, path))
                    broke = True
                    continue
                seen.append(path)
                namers.append(path)
                added.append(path)
                total += count
            if steps and steps[-1][0] == step:
                steps[-1] = (step, total, steps[-1][2] + added, len(seen))
            else:
                steps.append((step, total, added, len(seen)))
        if not steps:
            problem("%s/%s: no open line covers this mode, so it was not measured" % (seat, mode))
            continue
        for step, total, _, _ in steps:
            key = (seat, mode, step)
            used.add(key)
            bound = bounds.get(key)
            if bound is None:
                problem(
                    "%s/%s: %s loads %d words and has no bound - record "
                    "'bound %s %s %s %d' in %s" % (seat, mode, step, total, seat, mode, step, total, manifest)
                )
            elif total > bound:
                problem(
                    "%s/%s: %s loads %d words, over its bound of %d by %d - "
                    "shrink what this seat opens at this step, or move it to the step "
                    "that uses it" % (seat, mode, step, total, bound, total - bound)
                )
            elif total < bound:
                problem(
                    "%s/%s: %s loads %d words, under its bound of %d - lower "
                    "the bound to %d in %s in this PR, so the room is not grown back "
                    "into" % (seat, mode, step, total, bound, total, manifest)
                )
        peak_step, peak, _, peak_files = max(steps, key=lambda s: s[1])
        print(
            "REPORT %s/%s: peak %d words at %s, over %d file(s)%s"
            % (seat, mode, peak, peak_step, peak_files, " - route broken, see below" if broke else "")
        )
        for step, total, added, _ in steps:
            print("DETAIL %s = %d words, opening: %s" % (step, total, " ".join(added) or "-"))

for key in sorted(set(bounds) - used):
    problem("%s: a bound for %s/%s at %s, which no open line declares" % (manifest, key[0], key[1], key[2]))
if not seat_order:
    problem("%s: declares no seat - this check scanned nothing" % manifest)

for text in problems:
    print("PROBLEM " + text)
LOADPY
load_status=$?

if [ "$load_status" -ne 0 ]; then
	sed 's/^/      /' "$load_out" >&2
	fail "seat-load: the reader crashed — no seat's load was measured"
else
	load_bad="$(sed -n 's/^PROBLEM //p' "$load_out")"
	if [ -n "$load_bad" ]; then
		sed -n 's/^REPORT /      /p; s/^DETAIL /        /p' "$load_out" >&2
		printf '%s\n' "$load_bad" | sed 's/^/FAIL  seat-load: /' >&2
		fail "seat-load: $load_manifest and the prose it routes disagree, or a load moved off its bound — fix the route or the load, and move a bound only to the value measured above"
	else
		sed -n 's/^REPORT /ok    seat-load: /p; s/^DETAIL /        /p' "$load_out"
	fi
fi
rm -f "$load_out"

# --- 20. teardown refuses before prune while the worktree home is unreachable -

# The one helper behaviour run end to end here rather than as a predicate,
# because what it guards is an ORDER: remove-worktree must refuse BEFORE
# `git worktree prune`, which drops the registration of every tree whose
# directory is missing — every tree on an unplugged drive at once, silently, with
# nothing left in `git worktree list` to say they were ever there. A table of
# inputs cannot see a call moved below the prune; a real repo can.
#
# A scratch repo registers one tree under a home its overrides file names, the
# home's drive is then moved away (its parent goes missing), and each port is
# asked to remove that tree: exit 1, and the porcelain listing byte-identical
# before and after. HOME points into the scratch directory and WORKTREE_HOME is
# unset, so neither the contributor's real ~/.agents/worktree.json nor their
# shell can pick the home.

tr_tmp="$(mktemp -d)" || exit 2
tr_home="$tr_tmp/drive/wt"
tr_repo="$tr_tmp/repo"
tr_ok=1
if ! {
	mkdir -p "$tr_tmp/home" "$tr_repo/.agents" "$tr_home/repo" &&
		git init -q -b main "$tr_repo" &&
		git -C "$tr_repo" -c user.email=check@example.com -c user.name=check commit -q --allow-empty -m seed &&
		printf '{ "worktreeHome": "%s" }\n' "$tr_home" >"$tr_repo/.agents/worktree.overrides.json" &&
		git -C "$tr_repo" worktree add -q -b unplugged "$tr_home/repo/unplugged" &&
		mv "$tr_tmp/drive" "$tr_tmp/drive-unplugged" &&
		git -C "$tr_repo" worktree list --porcelain >"$tr_tmp/before"
}; then
	fail "teardown-refusal: could not build the scratch repo in $tr_tmp — this check compared nothing"
	tr_ok=0
fi

tr_run() { # tr_run <label> <command...> — one port, asked to tear down the unplugged tree
	tr_label="$1"
	shift
	tr_status=0
	(cd "$tr_repo" && env -u WORKTREE_HOME HOME="$tr_tmp/home" REPO="$tr_repo" "$@" unplugged) \
		>"$tr_tmp/out" 2>&1 || tr_status=$?
	git -C "$tr_repo" worktree list --porcelain >"$tr_tmp/after"
	if [ "$tr_status" -ne 1 ]; then
		sed 's/^/      /' "$tr_tmp/out" >&2
		fail "teardown-refusal: $tr_label exited $tr_status, not 1, with the worktree home's drive missing"
	elif ! cmp -s "$tr_tmp/before" "$tr_tmp/after"; then
		sed 's/^/      /' "$tr_tmp/out" >&2
		fail "teardown-refusal: $tr_label changed git's worktree registry with the home's drive missing — a prune ran before the refusal"
	else
		ok "teardown-refusal: $tr_label refuses with the home's drive missing and leaves git's worktree registry byte-identical"
	fi
}

if [ "$tr_ok" -eq 1 ]; then
	tr_run "bin/remove-worktree.sh" bash "$root/bin/remove-worktree.sh"
	if command -v pwsh >/dev/null 2>&1; then
		tr_run "bin/remove-worktree.ps1" pwsh -NoProfile -NonInteractive -File "$root/bin/remove-worktree.ps1"
	else
		skip "teardown-refusal: pwsh is not on PATH so bin/remove-worktree.ps1 was NOT asked here; the check job on ubuntu-latest ships pwsh and does ask it"
	fi
fi
rm -rf "$tr_tmp"

# --- report ------------------------------------------------------------------

if [ "$fails" -eq 0 ]; then
	printf '\ncheck: ok — scripts lint clean, manifest and skills well-formed, example config reads, bin/ helpers at parity, skills/ paths resolve, and shipped prose is within budget and free of issue numbers, war stories, cross-skill citations and half-deleted sentences, the glossary is tied to the tree, the procedures home holds procedure rather than stance, the two bin/ ports answer their shared predicates identically, every slice-field enumeration names every field, and shipped prose names a capability rather than a host tool literal, the load each seat opens sits at its recorded bound, and teardown refuses before a prune while the worktree home is unreachable\n'
	exit 0
fi
printf '\ncheck: %s failure(s)\n' "$fails" >&2
exit 1
