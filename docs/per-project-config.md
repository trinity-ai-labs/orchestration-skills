## Per-project config

Each project declares its own specifics at **`<repo>/.agents/worktree.json`**, committed to that repo. Three
scripts read it: `setup-worktree.sh` reads `envFiles`, `env`, and `install`, `remove-worktree.sh` reads
`reclaim.drop`, and `merge-pr.sh` reads `epicMerge` and `integrationBranch`. The skills read the rest — and
`install` as well, the one key both a script and a skill read, because the epic worktree's tick re-runs it.
The scripts read the
**main checkout's working copy** of the file, never the branch they are acting on, so a change to this config
is exercised by no worktree at all until it reaches that copy — not the one that writes it, and not any cut
after it either, which on a multi-slice arc is the rest of the arc:
[`skills/procedures/worktree-helper.md`](../skills/procedures/worktree-helper.md) carries why neither pushing
the branch nor cutting a second worktree gets round it, and which merge ends the window.

**Two local files sit beside it, and neither is committed.** `<repo>/.agents/worktree.overrides.json` is
gitignored and holds this clone's own values: it overlays the committed config key by key, a key it carries
replacing the committed one whole (an `env` map is replaced, not merged) and a key it omits falling through.
Every helper and every pass reads that merged view, the overrides file from the same main-checkout copy as the
config. `~/.agents/worktree.json` holds one key for the whole machine, `worktreeHome`. The worktree home
resolves `WORKTREE_HOME` → `worktreeHome` in the overrides file → `worktreeHome` in `~/.agents/worktree.json`
→ `~/.worktrees` (`%LOCALAPPDATA%\wt` on Windows); a workspace member's trees skip the overrides layer, and
`worktreeHome` in the committed config is never read, since it would follow every clone. A tracked overrides
file draws a warning and is still read; `/pipeline:setup` gitignores it. A home on a drive that is not mounted
is a refusal — see [Troubleshooting](troubleshooting.md#a-helper-refuses-the-worktree-home-is-unreachable).

**The canonical statement of what each key means, and what its absence means, is
[`skills/procedures/config-keys.md`](../skills/procedures/config-keys.md)** — one copy that every pass cites
rather than restates, since a key's meaning is the same whichever seat is reading it. This page is the
human-facing tour of the same file: the worked example below, then what each key is for. What a given pass
*does* about a value is that pass's own rule and is written where it acts.

**Not every per-project fact is a key.** Your layering — which parts ship on their own — and your
**test-type table** — per area, the test type that brings value there, what must be right, whether you check
it by hand, what is never committed and the tool that probes it on demand — are coding conventions, so `/pipeline:setup` records them in your
agent guidance (the table in your tests chapter), and no key in this file holds either
([`skills/glossary/vocabulary/test-types.md`](../skills/glossary/vocabulary/test-types.md)).

```json
{
  "integrationBranch": "main",
  "envFiles": ["app/.env.local", "worker/.dev.vars"],
  "install": "pnpm install --frozen-lockfile",
  "bumpFiles": ["package.json", "apps/web/package.json"],
  "changelog": "CHANGELOG.md",
  "docsPaths": [{ "path": "docs/user", "when": "user-visible behaviour changes" }],
  "gate": "pnpm gate",
  "gatePreference": "local",
  "fullGate": "pnpm gate:full",
  "targetedTest": "pnpm vitest run {files}",
  "preflight": "pnpm check",
  "enqueue": "pnpm gate:enqueue",
  "drain": "pnpm gate:drain",
  "format": "pnpm format",
  "upstreamFindings": false,
  "noAttribution": false,
  "epicMerge": "merge",
  "autoMergeOntoIntegration": true,
  "autoMergeOntoEpic": true,
  "autoMergeEpicCloseOut": false,
  "sharedResources": [
    { "resource": "the Postgres database the suite migrates", "isolatedBy": "tests/bootstrap derives a database name from `git rev-parse --path-format=absolute --show-toplevel`, and marks the database with that same path" },
    { "resource": "the shared build cache", "isolatedBy": "not isolated and does not contend — it is content-addressed and every access goes through the task runner, so concurrent access is its designed mode and cannot corrupt an entry. NOT the null case" }
  ],
  "reclaim": { "report": "pnpm worktree:reclaim", "drop": "pnpm worktree:reclaim --drop" },
  "env": { "TURBO_CACHE_DIR": "${TURBO_CACHE_DIR:-$HOME/.cache/my-turbo}" },
  "frameworkSkills": [{ "skill": "solid", "when": "SolidJS UI" }],
  "briefConventions": "The gate is parallel-safe: every worktree gets its own database. Branch as feature/* for work and hotfix/* for a fix going out ahead of the release."
}
```

| Key | Read by | Meaning |
|---|---|---|
| `integrationBranch` | `merge-pr.sh` + `.ps1` + skills | The branch this project's work lands on — declared, never derived. See the `integrationBranch` note |
| `envFiles` | script | Gitignored files symlinked from the main checkout into each worktree |
| `install` | script + skills | Run inside a new worktree — worktrees never share `node_modules` — and re-run on every tick in the epic worktree, the one tree whose dependencies can go stale under it. Omit it, and `envFiles`, for a zero-dependency repo: a guessed install command fails every worktree setup |
| `env` | script | Exported before the install; most usefully a shared build-cache dir |
| `gate` | skills | The **boundary** check before merge — run only at a boundary (a wave's end on an epic branch, an epic's close-out, a single-slice PR onto the integration branch, a gate a horizon's Gate line places), never on a slice PR into an epic branch, which is held to `preflight` and its tests by name. **Where your CI runs `gate` on pull requests into the integration branch, that PR's gate is that CI by default** (`gatePreference` below) and nobody runs `gate` locally for it. Where it runs locally: with a queue (`enqueue`/`drain`), the *runner* runs it; without one, the dispatcher runs it by hand. Never an implementer. No compile or test step of it starts before every `preflight` check has passed. May equal `preflight` when the gate itself runs in seconds. **The full gate unless `fullGate` is declared**, and only then may it be partial |
| `fullGate` | skills | The project's **full** gate, declared only where `gate` is partial (runs only what a diff can affect, decided by the project's own command, never by the plugin). **Omitting it means `gate` is the full gate everywhere: today's behaviour, unchanged.** **It is cold by meaning**: write it so it reads no cache and no stored green, since no key switches a cache off. Declared, it is a **promotion PR's** gate — a PR whose base is a branch beyond the integration branch, such as `release/x` into `dev` or `dev` into `main`, run by your CI choosing by the PR's base (where the integration branch is the default branch there is no promotion PR, and a promotion PR whose CI runs only `gate` owes its `fullGate` as a PR-less run) — and it runs on a maintainer's ask and before a release or install, run as a PR-less `full`-mode ticket or by hand in the epic worktree or a throwaway tree cut from the integration tip, never the main checkout — and in place of `gate` at an epic's close-out where the epic moved the boundary (for a gate that selects from the project's structure, only its selection machinery — the gate itself, manifest discovery, the exception list and its checks, the toolchain or a lockfile — never shared code alone; for one that selects from a domain map, the map or its checks, a shared-spine file, the toolchain or a lockfile), and as the cold command of a queued project's tip audit, and nowhere else: every placed, integration and other close-out gate stays `gate`. A project with a queue gates its PR-less runs in a `full` ticket mode. A PR workflow that runs it, a sweep, or `gate` on slice PRs is off this cadence: `/pipeline:setup` offers the split by the PR's base and `/pipeline:health` names it as `Heavy suite on slice PRs`. `/pipeline:setup` asks whether `gate` is partial and never guesses |
| `gatePreference` | skills | Where a PR's gate runs: `"remote"` or `"local"`. **Absent means remote wherever a workflow in `.github/workflows/` triggered on `pull_request` to the PR's target runs that PR's gate command** — `gate`, or `fullGate` on a promotion PR, its command's text or the script it invokes in a `run:` step; the dispatcher observes that in the file, no key declares it — and then the PR's own CI checks at its head SHA are the gate, whoever's runner executes them: at least one check ran and every one that ran passed is green, any failure is red and is fixed on the branch, and only *no answer* (no check ran at the head, or none was picked up across two of the dispatcher's ten-minute ticks while no other run was in progress) falls back to the local gate. A project whose PR CI runs no `gate` — none at all, or lint or typecheck alone — gates locally with the key absent, and setup offers to have that workflow run `gate`. **`"local"` is the opt-out**, for a project whose CI runs `gate` on PRs that wants the local gate anyway; `/pipeline:setup` writes it only on your word. A gate with no PR — an epic tip's, a mid-arc integration gate, a `fullGate` run other than a promotion PR's — runs on CI only where, with the key absent, an existing trigger already runs that gate's command at the pushed commit it gates, never on a runner on your own machine ([local CI](../skills/glossary/vocabulary/local-ci.md)), and otherwise runs on this machine, one at a time. The tip audit and the `preflight` wherever it is required always run locally |
| `targetedTest` | skills | A command template running named tests or files in any language, using one of `{files}` (test paths) or `{names}` (test names), values space-separated unless the template quotes them, e.g. `vitest run {files}`. **Absent means a targeted run is single test files, each run singly, never a suite.** An implementer's one targeted run uses it. `/pipeline:setup` derives it from the runner and confirms it |
| `preflight` | skills | Every check of the gate that needs no product compile and no tests — format-check, lint, typecheck and the like, configuring and code generation allowed — which must all pass before any compile or test step of the gate starts, the gate holding no copy of it, so a no-compile failure lands in seconds. It is the cheap bar an implementer's pushed head is held green to, the one whole-project check a slice runs; **on local CI (a runner registered on your own machine) it is optional**, and where it is the same command as `gate` it is that seconds-long gate. Where required, it is held by a hook where one covers that head, the repo's pre-commit hook or the host's commit-hook or turn-end-hook row in `skills/procedures/host-tools.md`, and by the implementer before pushing where none does. Whether a hook runs it is observed, never declared. Where a gate queue scaffolds a `check` slot, the preflight runs inside it. Its retired name `scopedCheck` is still read where `preflight` is absent, and reported as retired |
| `sharedResources` | skills | What the checks touch **outside** the worktree and how each worktree gets its own — `{resource, isolatedBy}` entries, where `isolatedBy` names the isolating mechanism **or why the resource does not contend**, and `null` is for one that stays shared *and* contends. Write `[]` when there is nothing: here alone, omitting the key and declaring it empty mean opposite things. See the `sharedResources` note |
| `reclaim` | skills | `{report, drop}` — the project's own sweep for resources whose worktree is gone. `remove-worktree` runs `drop` automatically after every removal (best-effort: a failing `drop` never fails the removal); a dispatcher runs `report` at arc close-out. **Omit both** where nothing durable is created; unlike `sharedResources`, that absence is derived from the entries above rather than an unasked question. See the `sharedResources` note |
| `enqueue` / `drain` | skills | How a **gate** joins the queue — a PR's, or a dispatcher's own integration gate or `fullGate` run on a tree that has no PR — and how a dispatcher drains it. A queue also runs the **tip audit**: each time a branch's tip moves, one cold run of the whole tip that gives way to every other ticket, its cold command (`fullGate`, or `gate` with the task runner's cache switched off) written into the runner by `/pipeline:setup` rather than held by any key; a runner scaffolded before it, or with no cold command, rejects the audit, and the dispatcher skips audits for the arc — as it does once an audit is refused for having read a cache. **Where the gate runs remote, a PR's gate takes no ticket** — Actions queues those runs — so a queue there is needed only for the PR-less gates, the local fallback and the `check` slot. **Omit both** if the project has no queue — every gate is then run by hand, by the dispatcher. A project that *has* one still hand-runs the dispatcher's mid-arc integration gate where its runner predates the PR-less ticket and refuses it, and any `full`-mode gate where its runner is not verified to take that mode |
| `format` | skills | The auto-formatter in *write* mode, run right before committing. Omit it where the project has none, and briefs then carry no formatter step |
| `upstreamFindings` | skills | `true` lets an arc's close-out file a **pipeline** finding against this plugin's own **public** repository — as a new issue, or as a comment on one already describing that failure. Absent, `false`, or anything that is not exactly `true` means **no** — a decided answer, and the opposite reading of absence to `sharedResources`. Moot in the plugin's own repository, where the target and the tree are one. See [Filing findings upstream](filing-findings-upstream.md#filing-findings-upstream-off-by-default) |
| `noAttribution` | skills | `true` leaves the `Assisted-by: <agent>:<model>` trailer off the commits agents write, for a repo whose rules ban AI attribution. **Omitting it means `false`**: commits are credited. Any value other than `true` or `false` reads as `true`. Co-author lines, session links and "Generated by" lines stay banned either way |
| `frameworkSkills` | skills | `{skill, when}` pairs — the skill each area opens with |
| `briefConventions` | skills | The **pipeline-dispatch facts** baked into every dispatched implementer brief — parallel-safety for concurrent gating, how `gate` and `preflight` relate, branch naming, what a PR targets, the order a contract-crossing change lands in. **Not general coding conventions** — naming, layering, library usage, comment style stay the project's agent guidance's alone (its `AGENTS.md` routers and `.agents/rules/` chapters), and this key neither copies them nor re-teaches how to read them, since every pass reads the routers and the chapters routed to its work itself. A **workspace** may declare one too, in `.agents/workspace.json`, for the conventions that hold across the repos released together; it is **concatenated** with a member's own rather than replacing it, the workspace's text first, and where the two seem to disagree the repo's own is the one to follow |
| `bumpFiles` | skills | Every file whose version **string** moves when a change ships, as a claim of *completeness* — searching finds some, and nothing tells a searcher it found them all. It answers *which*, never *whether*: the decision to bump arrives from a person or a pass, and this only says where. **Omit** it where nothing hand-edits a version — a project deriving its version from tags or commit messages has tooling that owns it, and editing a file there fights the tool |
| `changelog` | skills | The one file a new version's section is prepended to, **or the directory a per-version file is created in** where the project keeps one changelog file per release — the release pass reads which of the two it was handed. **Not a member of `bumpFiles`** — those have a string replaced, this has a section written, and an agent handed one flat list looks for a version field to swap here and either overwrites the last release's heading or reports success having done nothing. One path, not a list |
| `docsPaths` | skills | `{path, when}` per doc tree: where documentation lives, and **what kind of change makes each stale**. It is what makes an implementer's per-doc verdict answerable rather than invented — *not affected* becomes a judgement against a stated condition rather than a sentence composed on the spot — and it is where to look in the first place, since user-facing prose carries none of the identifiers a change introduces, so grepping them comes back empty and reads as nothing to update. Declared, a dispatched brief's docs block names each path with its `when`; absent, it names `README.md`, every `AGENTS.md`, `.agents/rules/` chapter and `CLAUDE.md`, and any docs directory |
| `epicMerge` | `merge-pr.sh` + `.ps1` | `"merge"` (the default) or `"squash"` — whether an epic branch collapses to one commit when it merges back into the integration branch, that commit taking the close-out PR's title and body as its message, plus the squashed commits' `Assisted-by` trailers. Omitting it means `"merge"`; see the `epicMerge` note before setting it |
| `autoMergeOntoIntegration` | skills | Whether a slice PR **targeting the integration branch** merges as soon as the pipeline is satisfied, or is held for you to approve — a standalone single-slice arc's PR, and equally each slice of a multi-slice arc you asked to merge as it lands rather than cut an epic branch. **Omitting it means `true`** — today's behaviour. See the merge-automation note |
| `autoMergeOntoEpic` | skills | The same for a slice PR **targeting an epic branch**. **Omitting it means `true`**, since nothing user-facing ships until the epic branch itself lands. In an arc that cuts no epic branch no PR targets one, so this key governs nothing there |
| `autoMergeEpicCloseOut` | skills | The same for the **epic branch's own close-out merge into the integration branch** — the merge that actually ships the combined work. **Omitting it means `false`**: the one of the three that holds by default. Unrelated to `epicMerge`, though both name that close-out — that one picks this merge's mechanics and the helper reads it; this one picks whether the merge happens without you |

See [`examples/worktree.json`](../examples/worktree.json) for a complete file.

**`sharedResources` is a value no file in your repo can tell you, and the one key whose absence is not the
safe reading.** A worktree gets its own checkout, its own branch and its own `node_modules` — and still
reaches the same database, the same Redis, the same cache directory, the same port as every other worktree on
the machine. That key is where a project says which of those its checks touch and what gives each worktree its
own; `/pipeline:setup` **asks** for it, because it cannot be derived from a lockfile or a CI file, and then
**falsifies** the answer by cutting two worktrees and gating both at once. It is a declaration, not a
mechanism: the plugin never provisions anything and never calls a project's isolation code, because that code
has to sit at an entry point *every* invocation reaches — the test bootstrap — and a hook the plugin called
would isolate only the runs it launched, while the flow routinely has an implementer run a single test file
directly. Two consequences worth knowing before you fill it in. An entry with `"isolatedBy": null` says the
resource stays shared, which means this project's checks are **not** parallel-safe and a wave has to be
narrowed or sequenced. A non-null value covers two cases, not one: a mechanism that isolates the resource,
**and a statement of why the resource does not contend** — a content-addressed cache whose concurrent access
is its designed mode is written as that fact, since `null` is read as narrow-the-wave and would spend the
project's whole fan-out protecting something nothing can corrupt. And a mechanism that derives a per-worktree
name from the worktree's own absolute path — the only thing already unique per tree — creates resources that
**outlive the tree**: they are named after a path rather than a branch, so a dead worktree's is
indistinguishable *by name* from a live one's, and `remove-worktree` knows nothing it created, which is why `reclaim`'s `drop` runs after it. `reclaim` is
what owns that cleanup, and it puts one requirement back on the mechanism: as it creates each resource it must
**mark** it with the worktree's absolute path — a `COMMENT ON DATABASE`, a key in the keyspace, a file in the
directory — taken from `git rev-parse --path-format=absolute --show-toplevel` and never from `$PWD`, which
spells a symlinked entry differently and hands one worktree two databases. The mark is the only thing that
ever attributes a resource back to a worktree; an unmarked one is never dropped, and never found either.

**`upstreamFindings` is the key that lets a finding leave your repository, which is why it has a page of its
own rather than only a row here.**
[Filing findings upstream](filing-findings-upstream.md#filing-findings-upstream-off-by-default) is the full
statement — what a finding may and may not contain, why enabling it is consent to file and never consent to
disclose, and why the close-out says out loud when it has filed. **And *leave* is the operative word**, which
is why the key has nothing to decide in the plugin's own repository: there the resolved target and the tree
are the same repository, so an arc files what it did not already close, without it — a case that can only ever
arise here, and never in a project that installed the plugin. Two things belong beside the key itself. It is
read only by the skills, never by a helper, so nothing in `bin/` behaves differently either way. And its
**absence** is a deliberate reading rather than a shrug, the opposite one to `sharedResources`: there the
unsafe direction is assuming a hazard away, so a missing key means the question was never put; here the unsafe
direction is acting, so a missing key is a no. [`skills/orchestrate/SKILL.md`](../skills/orchestrate/SKILL.md)
→ *Repeat, or close out* is where the close-out rule itself lives.

**`integrationBranch` is the one fact no repository states about itself.** It names the branch this project's
work lands on — `main` where that is also the default branch, the live `release/x.y.z` where work lands on a
release branch, `develop` under gitflow. **Nothing derives it**: a repository's DEFAULT branch is a different
fact that coincides in some projects and not in others, and reading either off the other is wrong in whichever
direction it is tried — a local ref recording the default can also be stale, so the inference fails without
erroring. A project that moves this branch restates it in the same change that cuts the new one, which is one
reviewed line and the reason it is a literal name rather than a pattern: a pattern has to be resolved, and
resolving is guessing again. **Absence is answered, not ignored**: `merge-pr` keeps its older squash test
exactly. The skills' fallback did change — they now take the branch the main checkout is standing on
**and say that they inferred it**, where 4.9.x looked for a `release/*` branch first — so a project that
declares nothing and parks its main checkout away from where work lands resolves a different branch than it
did. Reported rather than silent, which is the argument for declaring.

**`epicMerge` reaches exactly one merge, and without `integrationBranch` declared it does not reach it
wherever work lands on the default branch.** It governs one boundary and one only — an epic branch's own
collapse back into the integration branch, which
[The hard rules](hard-rules.md#the-hard-rules-the-agent-follows-these-good-to-know) states as a rule and this
note only mechanises. Even under `"squash"` two conditions must both hold, and one is the reason to read that
rule before setting the key: **the head branch must not be the integration branch**, which is what the
declaration establishes. Undeclared, the helper falls back to asking whether the PR's *base* is the
repository's default branch — a proxy that holds only where the two branches differ — so an undeclared project
whose work lands on its default branch gets no squash at the genuine epic boundary, and the behaviour is
otherwise indistinguishable from the option being broken. Both ports compare the key, the value and the branch
names case-sensitively, so `"Squash"` and `"EpicMerge"` mean `merge` in bash and PowerShell alike. The other
condition, why every unanswerable question falls back to `merge`, and the trade the option makes are all in
[`skills/execute/references/worktrees-and-branches.md`](../skills/execute/references/worktrees-and-branches.md)
→ *Mechanics*.

**The three `autoMerge*` keys decide whether a merge happens without you — never whether anything gets
reviewed.** Every review pass and every gate runs identically whichever way you set them; what a `false`
gates is the merge action alone, at the one checkpoint that key names, and which key answers for a given PR
is decided by the branch that PR targets. **The defaults are not uniform, and that is the thing to know
before you leave all three unset**: the two slice-level keys default to `true`, so those checkpoints behave
exactly as they always have, while `autoMergeEpicCloseOut` defaults to `false`, so an epic's close-out into
the integration branch waits for you unless you say otherwise. **Every report or comment stating a merge's
posture names the key it read and the value that key resolved to** — *`autoMergeEpicCloseOut` absent →
`false` → held* — so a decision read off the wrong key shows the moment it is stated. **The keys' old names —
`autoMergeTrivial`, `autoMergeLeaves`, `autoMergeEpic` — are no longer read, and one your config still
declares holds the merge its replacement governs until you rename it**, whatever the replacement says, so a
config written before the rename can make a merge wait for you but never make one happen. A held PR stays a
**draft** and carries one comment saying so in those terms; you approve it by merging it on GitHub yourself
or by telling the assistant to go ahead. What the
flow does at each of the two checkpoints, and what it leaves undone while a merge is held, is in
[`skills/execute/references/landing.md`](../skills/execute/references/landing.md) → *Merge & cleanup* and
[`skills/execute/references/worktrees-and-branches.md`](../skills/execute/references/worktrees-and-branches.md)
→ *Mechanics*. What the **arc** leaves undone is a third thing and lives with the loop rather than either of
those — the reconcile it skips, the issues it leaves open, and how a later run picks the arc back up —
in [`skills/orchestrate/SKILL.md`](../skills/orchestrate/SKILL.md) → *Repeat, or close out*.

**Why it lives in the repo.** It travels with the clone, works under any checkout directory name, and is
reviewed in the same PR as the change that alters it. Keying it to a directory name instead — the old design —
meant a repo cloned to a different folder silently got no config, and the helper would cut a bare worktree
with no env and no `node_modules` while only warning on stderr.

⚠️ **A shared cache var has to be set somewhere non-interactive shells read.** The config's `env` covers the
install step, but the gate runner, the drain, and dispatched agents run in **non-interactive** shells — so a
var set only where an interactive shell reads it reaches your terminal and nothing else, and the cache
silently never applies to a gated PR.

| Shell | Set it in | NOT in |
|---|---|---|
| zsh (macOS default) | `~/.zshenv` | `~/.zshrc` — interactive only |
| bash | `~/.bashrc` **and** point `BASH_ENV` at it, since that is the only file a non-interactive bash reads | `~/.bash_profile` — login shells only |
| PowerShell / Windows | a **persisted user environment variable**: `setx VAR value` once, or System Properties → Environment Variables | `$PROFILE` — interactive only, so it is the exact same trap as `~/.zshrc`, and there is no Windows file that behaves like `~/.zshenv` |

A persisted Windows environment variable is inherited by every process started afterwards regardless of shell,
so it also covers Git Bash — which is why it, and not a dotfile, is the Windows answer.
