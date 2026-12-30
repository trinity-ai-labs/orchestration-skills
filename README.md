# orchestration-skills

The **dev pipeline**, packaged as one plugin for **Claude Code and Codex**: turn an idea into an issue that
plans the arc, ground it against the code, then ship it off an integration branch through isolated git
worktrees and dispatcher / implementer sub-agents.

**One front door, and one command that ships what it plans** — the issue says how big the work is, which
decides how many cycles that command runs rather than which command you type:

```
rough idea ─/pipeline:co-think─▶ /pipeline:write-issue ─▶ /pipeline:orchestrate ─▶ done
                                (plans the arc)          (loops the ready sub-issues through
                                                          /pipeline:ground and /pipeline:execute —
                                                          many cycles on a multi-phase arc, one on a
                                                          standalone issue, whose reconcile finds nothing)
```

**Twelve skills in two families, and one front door.** Six **arc** passes ship work into the integration branch,
starting at `/pipeline:co-think`, which settles the shape and routes it — every command after that is named for
you by the pass before it. Three **project** passes work on the project itself and are invoked rather than routed
to: `/pipeline:setup` onboards a repo and reconciles its config, `/pipeline:cut-release` rolls the version and the
branch work lands on, and `/pipeline:health` measures how healthy the setup is. The remaining three are **shared
homes** every pass may cite and none of which cites back, each admitted on a property naming what has no per-seat
form to restate: `/pipeline:glossary` is the map both families read, holding a **definition** — what a thing is;
`/pipeline:ground-rules` is the short list of **rules** every seat is held to identically — the never-a-fork ban
first — which every pass has its reader open before acting on anything in it; and `/pipeline:procedures` holds the
**procedure** every seat runs identically — the worktree helper's command-line contract, the GitHub-write
helper's, what each config key means and what its absence means, and each host's tool for a capability the flow
needs.

| You type | Does |
|---|---|
| [`/pipeline:setup`](skills/setup/SKILL.md) | Onboards a repo once: grounds its real commands, writes `.agents/worktree.json`, scaffolds a gate queue if the project wants one — with a cold tip audit that yields to real gates — offers to stand up a self-hosted CI runner for the gate where no PR CI runs it — its drafted workflow running `preflight` on slice PRs, `gate` on PRs into the integration branch and any declared `fullGate` on a promotion PR — flags a workflow that makes every slice PR pay a gate and offers that split, drafts with you a test-type table naming, per area, the test type that brings value there, what must be right, whether you check it by hand, what is never committed and the tool that probes it on demand, landed in your agent guidance rather than the config, and verifies by cutting real worktrees — timing the preflight and flagging one that compiles, runs tests or skips a no-compile step of the gate. Checks the shape of the project's agent guidance, tells you first when it is a monolith every agent has to load whole, and splits it into routers and rule chapters in its own PR. Also reconciles a config that has gone stale — against its repo, or against this plugin. |
| [`/pipeline:cut-release`](skills/cut-release/SKILL.md) | Cuts the next release branch and moves the version, as one reviewable commit in its own worktree that it PRs and merges on the yes it took before anything ran — the repository side only, never tags or publishing. It exists because that moment was the one nothing in the flow was present for, which is how `integrationBranch` went stale and the version moved invisibly. |
| [`/pipeline:health`](skills/health/SKILL.md) | Answers how healthy a project's setup is, whenever you ask: states the project's shape — its release units, its test suite and its gate's minutes — and measures only the signals that shape makes apply — imports from one release unit into another and imports pointing up a layer, tests living away from their subject's folder, hotspot files most merged PRs touch, a domain map's coverage and size, how many tests carry a domain tag, what one full gate run costs and how fast that cost is growing (with the days left before its threshold), what one preflight run costs on a one-file edit, how often a scoped gate fell back to the whole suite and how much of it a domain filter could select, what share of an arc's time goes to gate and test runs, per-domain test counts and minutes, and each loop's sweep multiplicity — and the shape of its agent guidance, each figure with its unit, then compares each against its last value. Keeps one rolling `Setup debt` issue in your tracker, appending new items, updating listed ones with their trend, ticking off what is gone and settling what you chose to leave (the issue closing once nothing is left unticked), and reports every item most expensive first with its cost, a recommendation, its alternatives and the command that removes it. It never restructures anything; `/pipeline:setup` runs it for you, and `/pipeline:orchestrate` runs it once per arc, as the arc leaves, carrying the setup debt the arc found. Its `Prune candidates` item lists the tests to prune or merge, each with file, cost and reason — a committed measurement marked as one, its remedy a stored answer the gate checks for staleness rather than re-measures — and a slow gate's first recommendation is to clear them; health never deletes one. It also names a workflow running the heavy suites on slice PRs (`Heavy suite on slice PRs`), an area with no row in the project's test-type table, or a project with tests and no table (`Test types`), a row naming no probe tool (`Missing tool: <area>`), and an on-demand check wired into the gate or preflight (`On demand in gate`). |
| [`/pipeline:co-think`](skills/co-think/SKILL.md) | The front door, and where a request for your judgment on a shape lands as much as a request to build one. Writes the goal down as one testable sentence, classifies the work — spike, bounded or architectural — shapes an arc with you before anything is filed, and routes: to `write-issue`, straight to `orchestrate`, or to a root cause first when it is a bug. It shapes toward that goal rather than around the mechanisms it finds, so an existing check, ceiling or step is something it may propose changing or deleting. |
| [`/pipeline:write-issue`](skills/write-issue/SKILL.md) | Takes a shape you have already settled and **plans the arc**: grounds what the arc rests on — the real modules, the seams, whether the surface exists — sets the phases and their order, answers whether the work is one slice or an epic, writes a [scenario](skills/glossary/vocabulary/scenario.md) — what a person does to see it works — for the few items and boundaries that earn one, and files it as a forward-facing issue. **It is also the one pass that cuts the plan's tree of tasks** — umbrella to sub-issues, two levels, one sub-issue being one slice and one PR — because nothing downstream adds a level to it. **Four ways in**: a shape settled in chat, a follow-up a live run surfaced and did not land, a pile of already-filed issues swept and clustered on a shared failure or a shared surface into an umbrella over the existing numbers, each report untouched and a backlink appended, or a re-author a live arc reported back — a leaf that cannot be one PR, or several that are one PR's worth of one change, the leaves it supersedes closed as not planned. Where the shape is not settled it hands back to `co-think` rather than filing. |
| [`/pipeline:orchestrate`](skills/orchestrate/SKILL.md) | **The one command you type for dispatched work of any size.** Runs an arc to completion as a loop: grounds the horizon — the ready sub-issues — dispatches them, reviews them, has any scenario played and lands them — merging where the checkpoint's `autoMerge*` key allows it, holding the PR as a draft with one comment where it does not — reconciles the rest against the tree that increment produced, repeats. A cycle lands whole issues and absorbs what it finds rather than handing it back. Dependency phases are what make an arc take many cycles — leaves that are all ready at once are one wave and land in one — and a standalone issue is one cycle over one leaf. Two orchestrators can [share one release](skills/orchestrate/references/sharing-a-release.md), on one machine or two: tell each about the other. |

| Behind them | Does |
|---|---|
| [`/pipeline:ground`](skills/ground/SKILL.md) | The **pre-execution grounding** pass, run once per cycle by the loop: verifies a deliberately big-picture issue against the code, fills in the detail an executor acts on and enriches the issue with it, then grounds the horizon — the ready issues, one slice each — into owned files, do-not-touch fences, the model tier the work needs and a verify bar with the plan's scenario carried word for word, its brief also recommending whether the slice warrants a review pass of its own — on an epic the tests lens alone on a slice that adds a test, review checkpoints over the epic tip for the rest — and its breakdown a wave width the dispatching seat decides. It never cuts an issue into slices and never merges two into one: one too big to be one PR is reported back to the plan, and so are several it grounds as one PR's worth of one change. |
| [`/pipeline:execute`](skills/execute/SKILL.md) | The **dispatch** pass, reached from the loop rather than typed — it is the loop's own dispatcher half rather than a second seat: cuts a worktree per slice, dispatches a fresh implementer into each, reviews the diffs, sends a fresh agent to [play](skills/execute/references/playing-a-scenario.md) any scenario against a release build before that work passes, posts each round's verdict onto the PR as a review — saying whether the slice ran the review pass or skipped it and why — and merges, closing each issue the PR settled with a comment that is its [outcome record](skills/glossary/vocabulary/outcome-record.md) — unless the project's `autoMerge*` key for that checkpoint holds the merge for you, which the epic close-out does by default, the holding comment naming the key and the value it resolved to; a scenario that could not be tried holds the work too, until you supply what was missing, try it yourself or let it through. It is also where an **implementer** reads its own flow, which is the one half of it a user still enters directly. |
| [`/pipeline:review`](skills/review/SKILL.md) | A caller's own quality pass over the **PR it has just opened**, read against that PR's real diff: one briefed reviewer per dimension it judges the change needs, each spawned at a tier that is named rather than inherited from the caller — standard for a reader over one dimension, higher where that dimension is genuinely hard — each reporting what it ran, all of them weighed by the caller, and the verdict posted back onto that PR as a review anyone can read, with one comment beside it per dimension carrying that reviewer's own findings and what the caller did with each — applied, rejected and why, or flagged out of scope. To its caller it reports only a short [hand-back record](skills/glossary/vocabulary/hand-back-record.md), its goal verdict as the record's verdict and each flagged item as a decision to settle, naming the review and each dimension comment by URL rather than restating them. One dimension, the **tests lens**, starts every test the diff adds marked for deletion and asks whether it should exist at all — against the [Test policy](skills/procedures/code-shape.md), the test's area row in the project's test-type table, and whether it re-measures on every gate what a stored answer would hold — and **its findings bind**: the caller cannot reject one, and the merge waits until each closes by its class, as the *Test policy* says. Where the diff changes a screen or a command a person uses, a **UI/UX lens** walks the change as an impatient person would, or, where only looks changed, compares each touched state before and after. A reviewer that runs the change does it [in a copy with nothing real in reach](skills/procedures/running-a-change.md). Reviewers themselves post nothing, and nothing is copied onto the issue. **Usually an implementer over its own slice, and a slice that adds a test, on any branch, runs the tests lens alone; the rest of an epic is read by the orchestrator over the epic tip, as review checkpoints reading since a base SHA and once more over the close-out PR**, where the panel runs un-narrowed between that PR's open and its gate against the PR's whole diff, and a fix agent — never the orchestrator, which writes no code — applies what it raises. |

The loop invokes all three for you — that is what "behind them" means, and there is no size of work at which
one of them becomes a command you type instead.

The plugin also ships the machinery `execute` drives. Claude Code puts a plugin's `bin/` on the `PATH` of
whichever shell tool it hands you, so these are bare commands once the plugin is enabled — nothing to install.
**Codex installs the same `bin/` but puts nothing on `PATH`**, so there they are called by absolute path from
the installed plugin root; the skills carry that rule and neither host needs anything installed. Each helper
ships **twice**: `<name>.sh` for the Bash tool, `<name>.ps1` for the PowerShell tool (see
[Prerequisites](#prerequisites) for which you get) — same arguments, same environment variables, same output,
same exit codes, one CLI contract implemented twice. What holds that pair together is the frozen contract in
[.agents/rules/helpers.md](.agents/rules/helpers.md) and the review of every change to it; what the repo's own
gate can and cannot see of it is in [Adding a skill](docs/adding-a-skill.md).

| Command | What it does |
|---|---|
| `setup-worktree.sh` · `.ps1` | Creates a worktree — or attaches one to an existing branch with `--existing` — symlinks the project's env files, exports its env, installs deps |
| `setup-workspace.sh` · `.ps1` | The polyrepo form: one worktree per member repo, same branch name in each — the members named outright plus the consumers of any contract one of them owns, or the default set less `--exclude <repo,repo>`, with `--dry-run` printing the resolved member set and creating nothing |
| `merge-pr.sh` · `.ps1` | Atomic close-out: check mergeability and refuse a failing or pending CI check on the head it merges (read through `gh pr checks`, latest run of each; a skipped check and a PR with no checks pass) — and where the draft skipped a check whose workflow starts on `ready_for_review`, mark the PR ready first and merge only once that CI is green, else back to draft and refuse — tear down the worktree, real merge commit — the merge call bounded at 120 seconds, and one that times out or fails judged by the PR's own state, so a PR GitHub did merge carries on to the sync and has any branch the call left behind deleted — fast-forward the local base branch, unless `--no-sync` says another session owns that checkout's moves — and, at the epic boundary only and only where the project opted in, squash instead — the PR's title and body as the commit's message, plus the squashed commits' `Assisted-by` trailers — and verify the landed tree against the gated one before deleting the branch |
| `gh-post.sh` · `.ps1` | Makes one of the flow's GitHub writes — a comment, a review body, an issue close, a native sub-issue link — so that a re-run never duplicates it: the caller names a key for its party and purpose, and the helper edits the post carrying that key's hidden marker rather than adding a second, never judging by author, since every party writes as one `gh` account. Prints `POSTED:`, `UPDATED:` or `DECLINED:`, and refuses to re-parent a sub-issue |
| `remove-worktree.sh` · `.ps1` | Safely tear down a worktree — found by branch leaf in either layout, bare or workspace member, or named outright by absolute path — killing processes rooted in it first, and stopping loudly rather than reporting a clean no-op when the tree it was asked for is registered somewhere it did not look — then running the project's `reclaim.drop`, never failing the removal over it |

---

## Reference

The detail lives in [`docs/`](docs/), one page per topic:

| Page | Covers |
|---|---|
| [Filing findings upstream](docs/filing-findings-upstream.md) | **Read this before you install** — what this plugin can write into its own public repository, and the per-project key that is off unless you switch it on |
| [Troubleshooting](docs/troubleshooting.md) | The three causes behind a git error while installing, and the fix for each |
| [Per-project config](docs/per-project-config.md) | Every key in `.agents/worktree.json`, what reads it, and what its absence means — and the local overrides file and machine-wide worktree home beside it |
| [The mental model](docs/mental-model.md) | The loop, the two grounding depths, the branch levels, and why the shape is this shape |
| [Onboarding a new project](docs/onboarding-a-project.md) | What `/pipeline:setup` grounds, what it asks you, and how it reconciles a config that has drifted |
| [The hard rules](docs/hard-rules.md) | The rules the agent follows, stated so you can check its work |
| [Adding a skill](docs/adding-a-skill.md) | The gate, the checks worth understanding before you push, and the validator |

---

## Install

**On Claude Code, install from the marketplace** (the supported path — versioned, auto-updating):

```
/plugin marketplace add trinity-ai-labs/claude-plugins
/plugin install pipeline@trinity-ai-labs
```

Then turn on auto-update: `/plugin` → **Marketplaces** → select `trinity-ai-labs` → **Enable auto-update**. It
is **off by default for third-party marketplaces**, so without this you never receive anything. Equivalently,
set `"autoUpdate": true` on the marketplace's `extraKnownMarketplaces` entry in `~/.claude/settings.json`.

⚠️ **Auto-update delivers a new `version`, not a new commit.** Because `plugin.json` declares `version`, an
install is pinned to that string — pushing to `main` without bumping it ships nothing to anyone. CI fails the
build if shipped content changes without a bump, so this can't happen silently. See
[CHANGELOG.md](CHANGELOG.md).

**On Codex**, add this repository as a marketplace and install from it. The marketplace manifest ships at
`.agents/plugins/marketplace.json`, so the repository is the marketplace:

```bash
codex plugin marketplace add trinity-ai-labs/orchestration-skills
codex plugin add pipeline@trinity-ai-labs
```

`codex plugin marketplace add` also takes a local path, which is how you install a checkout you are editing.
Codex reads `.codex-plugin/plugin.json` where Claude Code reads `.claude-plugin/plugin.json`; the `skills/`
tree is shared, and the repo's gate fails if the two manifests disagree on `version`. Refresh with
`codex plugin marketplace upgrade`.

**For developing the plugin itself**, clone it into your skills directory instead — edits then apply live,
with no release step:

```bash
git clone https://github.com/trinity-ai-labs/orchestration-skills ~/.claude/skills/pipeline
```

Any folder under `~/.claude/skills/` with a `.claude-plugin/plugin.json` loads as a plugin on the next
session. The directory name is the namespace.

**Or load it for one session**, which is the way to test a change:

```bash
claude --plugin-dir ~/Code/orchestration-skills
```

Verify with `/plugin list` on Claude Code — you should see `pipeline`, its twelve skills, and ten
executables (the five helpers, each shipped in bash and in PowerShell). On Codex, `codex plugin list` shows
the `pipeline` row with its version and install status.

### Prerequisites

**Platform support.** Two questions: which language of helper runs, and whether it is on your `PATH`.

**Which language.** Every helper ships in both, because Claude Code does not hand every platform the same
shell:

| Where Claude Code runs | Shell tool you get | Helpers that run there |
|---|---|---|
| macOS or Linux | Bash tool | `bin/*.sh` |
| Windows + WSL 2 | Bash tool (inside WSL) | `bin/*.sh` |
| Native Windows **with** Git for Windows | Bash tool, via Git Bash | `bin/*.sh` |
| Native Windows **without** Git for Windows | **PowerShell tool — there is no bash at all** | `bin/*.ps1` |

The PowerShell tool is rolling out progressively *alongside* the Bash tool rather than replacing it, so a
Windows session can land in either one. That is why both copies ship and why neither may be added alone: a
helper that exists in only one language is simply missing from `PATH` for everyone on the other shell, with no
error until someone tries to run it.

**Whether it is on `PATH`.** Claude Code puts an enabled plugin's `bin/` on the shell tool's `PATH`, so the
helpers are bare commands. **Codex does not** — its manifest has no `bin` key — though it does install `bin/`
with the rest of the plugin, under `$CODEX_HOME/plugins/cache/<marketplace>/<plugin>/<version>/`. On Codex the
helpers are therefore called by absolute path from that root. The skills state this where they invoke a
helper, so you should not have to think about it; it matters when you are reading a run that died at its first
command.

- **git** (worktrees are built in)
- **[GitHub CLI](https://cli.github.com/)** (`gh`) authenticated: `gh auth login` — used to file issues and
  open/merge PRs
- **A host that loads the plugin** — [Claude Code](https://claude.com/claude-code) or
  [Codex](https://developers.openai.com/codex); the same `skills/` tree runs on both
- **A JSON interpreter for the `.sh` helpers only** — bash has no JSON parser, so they shell out to the first
  of `node`, `python3`, `python`, or `py -3` that works. They *run* each candidate rather than trusting
  `command -v`, because Windows ships a `python3.exe` alias that is a stub launching the Microsoft Store and
  returning nothing — a probe that only checks for the name on `PATH` picks it and then fails with an empty
  config. The `.ps1` helpers need none of this: `ConvertFrom-Json` is built into PowerShell, so that path has
  no interpreter to be missing in the first place.
- Whatever your project needs to install and test

---

## Daily usage

```
/pipeline:setup                                           # → once per repo: writes .agents/worktree.json
/pipeline:write-issue add per-workspace model overrides   # → files issue #1042 with its phase map and its verdict
```

`write-issue` ends with an explicit handoff line and **stops** — the line names the next command, and you
decide whether to run it. It is the same command whatever verdict it just wrote:

```
/pipeline:orchestrate #1042        # → grounds the horizon, dispatches it, reconciles, repeats
```

What the verdict decides is how many times that loop goes round: a multi-phase arc runs cycle after cycle, and
a standalone issue is one cycle — its horizon is the issue itself, and its reconcile finds nothing left.

`orchestrate` runs the arc to completion on its own, cycle after cycle, reporting what it decided each time
and how much it has left standing; it comes back to you for a genuine product or design fork the code and
conventions cannot settle, asked in plain chat, one question at a time, with a recommendation — to hand you a
merge it is holding, the **held** exit (the hold comes from the project's `autoMerge*` flag for that checkpoint,
which is how an epic's close-out ends unless the project says otherwise, or from a scenario that could not be
tried, until you supply what was missing, try it yourself or let it through), which is the one exit it comes
back from on its own: merge that PR, or tell it to go ahead, run the same
command again, and it picks the arc up from there rather than rebuilding what is already built — or to halt,
which is a report rather than a question and happens when a cycle lands nothing, when what is left of the plan
has grown past what you asked for, when work the goal turns out to need is too big for the arc as it was
planned, or when two cycles running have each filed at least as many follow-ups as they closed items of the
plan — closes of its own findings counted separately and not read here — while
follow-ups this arc filed are still outstanding — a backlog being transferred rather than landed. A plan that
has fallen short of your goal is not one of those: that direction the loop fixes itself, folding the missing
work back in.

**As an implementer, directly:** `build the toast-position fix` → Claude codes it in a fresh worktree, brings
the docs it falsifies along with it, greens the preflight where it is required, opens a draft PR and hands back. It runs
no `gate`: gates sit at the boundaries the grounding pass places — an epic's close-out, or a single-slice PR
straight onto the integration branch — and are the dispatcher's, on that PR's CI where the project's CI runs
`gate` (`"gatePreference": "local"` opts out), else through the gate queue or by hand.

**By hand:**

```bash
setup-worktree.sh fix/toast-position release/0.4.0     # fork a new branch off the integration branch
setup-worktree.sh --existing fix/toast-position        # attach a tree to a branch that already exists
```

`bin/` is on `PATH` inside whichever tool Claude Code hands you — Bash tool or PowerShell tool, per the
platform table under [Prerequisites](#prerequisites) — but not in your own terminal, Bash or PowerShell alike,
and not on Codex at all. **Which directory you add depends on which install you have, and no one line covers
both.**

**On a marketplace install there is nothing to add inside Claude Code**, where `bin/` is already on the shell
tool's `PATH`. In a plain terminal that install sits at
`~/.claude/plugins/cache/<marketplace>/<plugin>/<version>/bin` — the same layout under `$CODEX_HOME` on Codex
— the path carries the installed **version**, so it moves at every release and any export written here would
be stale the day it shipped. Read the current version from `/plugin` and add that directory, or call the
helper by its absolute path.

**On a clone install** — the one under [Install](#install) — the directory is yours and stable, so it is the
one an export can name. Add it somewhere **non-interactive** shells read too (the gate runner, the drain, and
dispatched agents are all non-interactive):

```bash
# zsh — in ~/.zshenv, not ~/.zshrc
export PATH="$HOME/.claude/skills/pipeline/bin:$PATH"
```

```powershell
# Windows — persist it once; $PROFILE would only cover your interactive session
setx PATH "$env:USERPROFILE\.claude\skills\pipeline\bin;$env:PATH"
```

Both args of the first form are required — no default base, since integration branches roll over and a
hardcoded default goes stale. `--existing` is the recovery form, for when a branch outlives its worktree (a
close-out that failed at the merge, a tree removed by hand); it takes no base, because an existing branch's
base is whatever it already forked from, and it refuses rather than creating a branch that isn't there. It is
a flag and never an inference — attaching to a branch you meant to fork fresh is how a worktree ends up
quietly behind the integration tip.

**Verify HEAD before you dispatch an agent into either kind of tree.** The helper prints it — `READY: <path>`,
then `HEAD: <sha>` — and the comparison that catches a base gone stale under it, plus why the fetch is part of
that comparison rather than preparation for it, is in
[The hard rules](docs/hard-rules.md#the-hard-rules-the-agent-follows-these-good-to-know).

### Where worktrees live, and local overrides

Trees land at `~/.worktrees/<project>/<branch-leaf>` (`%LOCALAPPDATA%\wt` on Windows) unless one of two local
files says otherwise — neither is committed, so nothing machine-specific reaches the repo:

```jsonc
// ~/.agents/worktree.json — this machine, every repo; only worktreeHome is read
{ "worktreeHome": "/Volumes/SSD/worktrees" }

// <repo>/.agents/worktree.overrides.json — this clone only, gitignored
{ "worktreeHome": "/Volumes/Fast/wt", "install": "pnpm install --offline" }
```

The home resolves `WORKTREE_HOME` → the repo's overrides file → `~/.agents/worktree.json` → the default, and a
leading `~` expands. The overrides file may carry any key the committed `.agents/worktree.json` carries, and
each one it carries replaces the committed key whole; `/pipeline:setup` adds it to `.gitignore`. `worktreeHome`
in the committed file is not read.

**On an external drive**, format it APFS (or another filesystem with symlinks and POSIX permissions), not
exFAT, which has neither — `envFiles` are symlinks. While the drive is unplugged, setup refuses rather than
building the home on your main disk, and teardown (`remove-worktree`, and `merge-pr` through it) refuses before
`git worktree prune`, which would otherwise forget every tree on the drive; plug it back in and re-run.

---

## Layout

```
.
├── .agents/
│   ├── worktree.json            # this repo's OWN pipeline config — contributor-only
│   ├── rules/                   # the rule chapters — skill prose, the helpers, the repo description
│   └── plugins/marketplace.json # the Codex marketplace entry — this repo IS the marketplace
├── .claude-plugin/
│   └── plugin.json              # the Claude Code manifest — `name` sets the namespace
├── .codex-plugin/
│   └── plugin.json              # the Codex manifest — same version, or the gate reds
├── .github/workflows/ci.yml     # runs scripts/check.sh on Linux AND Windows, plus the version-bump guard
├── .gitattributes               # pins bin/* to LF — a CRLF checkout kills every helper at its shebang
├── AGENTS.md                    # the router — rules for every change here, and a table into .agents/rules/
├── CLAUDE.md                    # the pointer to AGENTS.md
├── bin/                         # SHIPPED — on PATH under Claude Code; by absolute path under Codex
│   ├── setup-worktree.sh        # .sh for the Bash tool, .ps1 for the PowerShell tool —
│   ├── setup-worktree.ps1       #   one contract, two languages, kept in step by scripts/check.sh
│   ├── setup-workspace.sh
│   ├── setup-workspace.ps1
│   ├── merge-pr.sh
│   ├── merge-pr.ps1
│   ├── remove-worktree.sh
│   ├── remove-worktree.ps1
│   ├── gh-post.sh
│   └── gh-post.ps1
├── scripts/check.sh             # the repo gate — contributor-only, never shipped
├── scripts/seat-load.txt        # what each seat has open at each step, and its bound — check 19 reads it
├── examples/worktree.json       # a complete per-project config
└── skills/
    ├── setup/
    │   ├── SKILL.md
    │   └── references/
    │       ├── gate-queue.md
    │       ├── ci-runner.md     # the self-hosted runner offer, read only on a yes
    │       └── test-types.md    # drafting the test-type table per area with the owner
    ├── cut-release/SKILL.md
    ├── health/SKILL.md
    ├── co-think/SKILL.md
    ├── write-issue/
    │   ├── SKILL.md
    │   └── references/arc-planning.md
    ├── orchestrate/
    │   ├── SKILL.md
    │   └── references/
    │       ├── reconciling.md
    │       └── sharing-a-release.md  # read only while a second orchestrator works on the same release
    ├── ground/
    │   ├── SKILL.md
    │   └── references/           # grounding, slicing, emitting
    ├── execute/
    │   ├── SKILL.md              # a spine: routes each role, then the implementer's actions, each naming its reference
    │   └── references/           # the dispatcher's reference and one per phase; the implementer's card, read
    │                             #   before its first edit, and one per step or mode, opened on reaching it
    ├── review/
    │   ├── SKILL.md
    │   └── references/
    │       ├── tests-lens.md     # the tests lens's brief — the one whose findings bind
    │       ├── ui-ux-walk.md     # the UI/UX lens where behaviour changes
    │       └── ui-ux-compare.md  # the UI/UX lens where only looks change
    ├── ground-rules/SKILL.md     # the rules identical at every seat — read first by every pass, citing none
    ├── procedures/               # steps this pipeline OWNS, identical at every seat — cited by every pass, citing none
    │   ├── SKILL.md              # the index, and the admission property in its own voice
    │   ├── worktree-helper.md    # the worktree helpers' frozen command-line contract
    │   ├── github-writes.md      # gh-post's call: comment, review, close, sub-issue link, safe to re-run
    │   ├── running-a-change.md   # running a change under review with nothing real in reach
    │   ├── config-keys.md        # what each .agents/worktree.json key means, and what its absence means
    │   ├── host-tools.md         # the one file naming a host's tools, models and paths
    │   ├── agent-guidance-layout.md  # reading, checking, placing and splitting a project's agent guidance
    │   └── code-shape.md         # code shape and its signals, the test policy, placing a file, pruning, the measurement cache, a split gate
    └── glossary/
        ├── SKILL.md              # the index both families read
        ├── vocabulary/           # what a shared term IS — defined once, cited from everywhere
        └── mechanics/            # how something this pipeline does NOT own behaves — goes wrong by going stale
```

To change the workflow: edit the file, commit, push. A clone-install picks it up on `git pull`.

---

## License

MIT — see [LICENSE](LICENSE).
