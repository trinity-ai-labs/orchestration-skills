---
name: setup
description: >-
  Onboard a repo onto the /pipeline:co-think → /pipeline:write-issue pipeline and the passes that run off
  it. Use when a repo has no `.agents/worktree.json`, when `setup-worktree.sh` warns "no config", when
  someone asks to SET UP or ONBOARD the pipeline (or a gate queue) for a project, when a dispatcher
  refuses to dispatch because the project is unconfigured, when a pass reports that a project's config
  declares none of a key this plugin now reads, or to RECONCILE a config or a scaffolded queue that has
  gone stale — against its repo, or against this plugin.
argument-hint: "[path to the repo to onboard — omit to onboard the current one]"
---

# setup — onboard a repo onto the pipeline

`/pipeline:execute` cuts a worktree per task and expects each project to declare how it builds, checks and
gates itself. That declaration is `<repo>/.agents/worktree.json`; this skill writes it and scaffolds a gate
queue where the project wants one. **Both artifacts live in the project**, so two queues *should* be free to
diverge.

⛔ **Read `skills/ground-rules/SKILL.md` before you act on anything in this file — it binds you before this
file does.** This pass declares no sub-agents, so it authorizes none.

## Why an unconfigured repo is worse than an obviously-broken one

`setup-worktree.sh` does not fail on a missing config — it warns on stderr and cuts a bare worktree instead
(`skills/procedures/config-keys.md`), so an implementer dispatched into a project that installs anything fails
its checks in the shape of a code bug. And with no config the gate, the conventions and the framework skills
are guesses; a guessed gate passes while testing nothing. **Treat "no config" as a hard stop, not a warning.**

---

**Six steps, in order.** Each carries the rules that fire at it; Step 3 has a reference behind it, and so
do Step 1's test types per area and, opened only on the user's yes, its CI-runner offer.

## Step 0 — Decide how much of this the repo needs

Machinery a project doesn't need is a cost. Pick the tier, and say which one and why.

| Tier | Looks like | Config |
|---|---|---|
| **No flow** | Nothing to isolate, no check to run | None. Say so and stop |
| **Worktrees + a check** | The check runs in seconds — this plugin's repo | `gate` == `preflight`, no queue, often no `install`/`envFiles` |
| **Worktrees + gate + queue** | The gate takes minutes and saturates the box — where the gate runs remote, counting only the runs that stay local (Step 3) | The full set |

- **`gate` and `preflight` being one command is a correct answer** — one authoritative check, no heavy tier;
  a fabricated heavier one tests nothing.
- **No queue is normal too**: omit `enqueue`/`drain` and, wherever the project gates locally, the dispatcher
  runs each boundary gate by hand.
- ⛔ **A key with no honest value is left out, never guessed** — `"install": "npm install"` in a markdown repo
  fails every worktree setup. **`sharedResources` is the exception: `[]` is an answer, absent is an unasked
  question**, and a dispatcher reads `[]` as licence to fan out.

### The polyrepo case

A **containing folder of sibling repos** — no `.git` at the root, several children that each have one — gets
`.agents/workspace.json` there plus a `.agents/worktree.json` per member, and every step below runs per
member. **`integrationBranch` there is DECLARED and belongs under review** — it names the branch every
member's work lands on, `merge-pr` reads it, and a value regenerated from whatever branch a machine happened
to be on gives two engineers different merges for the same repos.
**`briefConventions` there is the second declared key and belongs under review the same way** — of the same
narrow pipeline-dispatch-facts kind as a member's own (`skills/procedures/config-keys.md`), it is surfaced
here as a CANDIDATE for the maintainer to confirm and never auto-written, a regenerated value carrying
whatever one machine's docs happened to say into every member's brief. The rest of the manifest is
**derived and regenerated** per machine: `members` from the children holding a `.git`, and the remainder from
the workspace's docs — **never inferring a contract from resemblance**, which silently switches off contract
closure. Verify with `setup-workspace.sh --dry-run <branch>`: the member set, and whether naming a contract's
owner pulls its consumers in.

## Step 1 — Ground the repo

Every value must trace to a file you read.

⛔ **Never guess a command.** A missing key is honest; a wrong one passes while testing nothing.

- **Package manager** — the lockfile (`pnpm-lock.yaml`, `package-lock.json`, `yarn.lock`, `bun.lockb`), not
  what's popular.
- **Scripts** — `package.json`'s `scripts`, or the `Makefile`/`justfile`/`Taskfile`.
- **The real gate** — whatever CI runs before merge (`.github/workflows/*.yml`); with no CI, the broadest
  local command that builds and tests. **Where a workflow triggered on `pull_request` to the integration branch
  runs the `gate` you write — its command's text, or the script it invokes, in a `run:` step — tell the user
  the gate runs remote by default** — that PR's CI checks at its head are its verdict, wherever
  the runner lives, and no seat runs `gate` locally for a PR (`skills/procedures/config-keys.md`,
  `gatePreference`) — and write `"gatePreference": "local"` only on their word that they want the local gate
  anyway; the default is never written.
  **Where the PR CI runs something other than `gate` — lint or typecheck alone, another command — tell the
  user the project will gate locally, and offer to have its PR workflow run `gate`**: priced in runner minutes
  or money against the local gate it replaces, acted on only on a yes, the change shown before it is committed
  (`skills/ground-rules/SKILL.md`, rule 14), a no recording nothing.
  **Where a workflow runs `gate` on slice PRs into an epic branch, or the heavy suites off
  `skills/procedures/config-keys.md`'s `fullGate` cadence, tell the user every slice pays a gate this flow
  places only at boundaries, and offer the split by the PR's base that
  `skills/setup/references/ci-runner.md`'s *The gate workflow* drafts** — existing CI is never rewritten
  unasked: priced, shown and acted on only on a yes, as above.
  **Offer to stand up CI that runs the gate on a self-hosted runner on the user's machine, as the recommended
  answer** — for this repo, or across a workspace's members — **where no workflow runs the gate on PRs, or
  where one runs only on paid hosted runners** — on a public repository only with outside contributors'
  workflow runs approval-gated: on local CI (`skills/glossary/vocabulary/local-ci.md`) its
  minutes cost nothing, a slice pushes with no required local preflight, and a job that failed for infrastructure
  reasons is re-run once without asking, never after a test failure (`skills/ground-rules/SKILL.md`, rule 14). Priced in conversation and acted on
  only on a yes, a no being a complete answer that records
  nothing, the project then gating locally and the missing workflow visible in the tree. **Only a yes to this offer, or
  to the split offer above, opens `skills/setup/references/ci-runner.md`**, and even then nothing it drafts is committed and no runner is
  registered without the user's yes to that artifact. **It offers on onboarding only, never on a reconcile**
  unless the user asks, since a tree with no PR CI is the answer already given. **No config key holds that
  answer.**
- **The preflight** — every no-compile step of the gate, as `skills/procedures/config-keys.md` defines it,
  one hidden inside a build target included, composed yourself where no script already does.
- **Env files** — the gitignored files tests and builds read: `git check-ignore` over candidates, then confirm
  they exist in the main checkout. **Record paths only**, since the config is committed.
- **Conventions** — the agent guidance and `CONTRIBUTING.md`, and only what lives nowhere else; what is
  already there gets pointed at, not copied.
- **The shape of the agent guidance** — check it (`skills/procedures/agent-guidance-layout.md`, *Checking the
  shape*; router, chapter, pointer and monolith are `skills/glossary/vocabulary/agent-guidance.md`'s) and keep
  the verdict with every mark it names. **A monolith is the first thing you tell the user**, before any ask in
  Step 2 — see *A monolith is fixed now* below.
- **The release units, only where the repo shows more than one** — several package, app or plugin manifests,
  a version per product, several app or plugin targets, or tags per product. **Where you see one of those
  signs, ask which parts ship on their own**, putting the candidates with the sign each came from, and record
  the answer as the project's declared layering — its release units, components and core
  (`skills/glossary/vocabulary/code-shape.md`) — **in its agent guidance, placed by
  `skills/procedures/agent-guidance-layout.md`'s *Placing a line*, and never in `.agents/worktree.json`**, no
  key holding it. It lands in a reviewable PR beside the config, never in a commit straight to the
  integration branch. **A single-product repo gets no question**, and guidance already declaring the layering
  is re-grounded against the manifests rather than asked again.
- **The test types per area** — which kind of test brings value in which area and which tool probes it, drafted with the
  owner on onboarding and wherever the guidance holds no table, an area has no row or a row no `probe tool` →
  `skills/setup/references/test-types.md`.
- **The setup debt** (`skills/glossary/vocabulary/code-shape.md`) — run `/pipeline:health`, handing it the
  guidance verdict above, and keep its summary; this pass takes no code-shape signal itself (*Setup debt is
  told second — measured by `/pipeline:health`, never restructured here*).
- **Where a version lives, and where the docs are.** Grep the manifests and the changelog for the current
  version; read the docs tree's layout. **Ground candidates, then confirm the list is COMPLETE** — that is the
  half a search cannot supply, and an incomplete `bumpFiles` ships a version to one host and not another.
  **A project whose version comes from tags or commit messages declares none of it**: the tooling owns the
  version there, and a hand-edited file fights it.
- **The integration branch** (`skills/glossary/vocabulary/integration-branch.md`) — a **candidate**, confirmed
  rather than written. The branches are evidence and not proof: a long-lived `release/x.y.z` or a `develop`
  suggests one answer and the repository's default branch suggests another, and those are different facts of
  which either can be right. Put the candidate and the evidence, take the answer, and
  **write a literal name, never a pattern**. **Getting it wrong is not symmetric**: every worktree of every
  later arc forks from this branch, so a wrong one is a base nobody notices until a close-out.

In a monorepo, note which commands are **root** and which per-package: a root-only script run from a
subpackage reports "no such script", which agents misread as a missing feature.

**In this one repository, ground yourself out of the tree too**: you were loaded from the **installed**
plugin, and where the two are one document at two versions the tree wins because it ships. Read this file's
steps and `skills/setup/references/gate-queue.md` from the tree, `diff` where one looks wrong, and say which
copy you ran from.

### Already configured? Re-ground it and report the delta — never rewrite

Here the **repo** moved and the config did not: a renamed gate script, a changed package manager, a deleted
`envFiles` entry, a service the suite now touches. A stale config misleads rather than errors, reaching an
implementer as a check failing in the shape of a code defect.

**Re-ground, don't re-ask.** Run this step against the tree as it stands and compare key by key (a workspace's
`.agents/workspace.json` is regenerated, not reconciled). One verdict per key: **agrees**; **drifted**, saying
what the repo now says rather than that it differs; or **declared, unverified** for `sharedResources`,
`reclaim`, `upstreamFindings`, `noAttribution` and `epicMerge` — `upstreamFindings` most carefully, consent being attached to
whoever gave it.

**Surface a candidate; never write an entry** — put what you saw as a question carrying what
`skills/ground-rules/SKILL.md` rule 13 asks, an inferred entry looking checked when that is precisely what it
was not; a consent or a partiality question (`upstreamFindings`, `fullGate`) is put flat instead, with no
recommendation. **A `gate` that has become partial since the config was written re-opens the fourth ask**
(Step 2).

**One drift IS cheaply detectable, and in a project that rolls its branch it is the normal case.** The main
checkout holds the integration branch and nothing else, so a `HEAD` naming a different branch than
`integrationBranch` declares means the project rolled and the config did not follow — report both names.
**It happens where a roll was made without `/pipeline:cut-release`**, the pass that stands at that moment and
moves the version, the changelog and this field in one commit — so say which of the two you are looking at: a
roll already made, where this config is what is stale, or a roll not yet cut, where that pass owns the moment
and a field written now records a branch on its way out.

**Re-check the guidance's shape too, and a monolith gets the same message, said first, and the same split** —
*A monolith is fixed now* below; the guidance is not config, so the report-never-rewrite posture above does
not cover it, and the split is a PR the maintainer reads rather than an edit made here. **Run
`/pipeline:health` again too**, whose summary reports each item beside its last value.

⚠️ **Between arcs, never inside one.** Once worktrees are live the config is frozen for the arc, so drift is a
stop-and-report — the natural repair is the edit that freeze exists to forbid.
**Nothing detects this kind of staleness for you**: re-grounding every script is what it costs, so this
direction is **asked for**.

### Behind the PLUGIN? Report which keys it now reads that this config does not declare

A third arrow, and the cheap one. The two above compare a project against its own repo and a queue against the
reference; neither notices that **this plugin has started reading a key the config predates**. A project
onboarded before a key existed never learns it exists, so a key that ships optional-with-a-fallback reaches
nobody already running.

**Read the key set from `examples/worktree.json`** — the one machine-readable copy of it, and the one the gate
already parses — and report the keys it carries that the project's config does not.
**Same posture as the other two, cited rather than restated: report the delta, never rewrite, and read the
structure rather than a version stamp.**

**This one is cheap enough to have a trigger, and that is the whole difference.** Comparing against the repo
means re-deriving every script; comparing against the plugin is a set difference over key names, so a pass
that has the config open can run it without doing a reconcile. **It reports and routes — it never stops**,
because every such key ships with a working fallback and halting an arc over a value that has one costs more
than it saves.

⚠️ **A key absent on purpose is not a delta to fix.** `upstreamFindings`, `epicMerge`, `install` and
`envFiles` are all omitted deliberately by projects that mean it, `fullGate` by every project whose `gate` is
the full suite, and `integrationBranch` is omitted honestly by a project nobody has confirmed a branch for.
**The three `autoMerge*` keys are the same case reaching every project at once**, since each ships with a
default and most projects declare none: `autoMergeOntoIntegration` and `autoMergeOntoEpic` default to `true`,
so declaring them changes nothing whatever and an undeclared pair is the answer rather than a gap, while
`autoMergeEpicCloseOut` defaults to HOLDING the epic close-out for a human — the one of the three whose
absence a project might genuinely want to overturn, and so the one worth naming out loud rather than listing.
Report what is undeclared and what declaring it would change; the decision is the project's.
**An undeclared `noAttribution` is the exception: put the fifth ask (Step 2)**, since its absence means the
project's commits are being credited and nobody was asked.

**Run the difference the other way too: a key the config declares that `examples/worktree.json` does not
carry is read by nothing**, so a value set there governs nothing while looking set. Name each one, and where
it is a key this plugin renamed, name its replacement and what the old name does until it is renamed — **a
retired merge key HOLDS the merge its replacement governs, and `scopedCheck`, the one name read rather than
held, is read as the preflight where `preflight` is absent**, since for a check running it is the safe
direction, as holding is for a merge:

| Declared as | Now read as | Until renamed |
|---|---|---|
| `autoMergeTrivial` | `autoMergeOntoIntegration` | holds that merge |
| `autoMergeLeaves` | `autoMergeOntoEpic` | holds that merge |
| `autoMergeEpic` | `autoMergeEpicCloseOut` | holds that merge |
| `scopedCheck` | `preflight` | read as the preflight where `preflight` is absent |

## Step 2 — Write `.agents/worktree.json`

**What each key MEANS, and what its absence means, is `skills/procedures/config-keys.md`** — which helper
reads which key included. Read it once; the table below is what this pass sources each value FROM, which is a
different question and this pass's own.

**Whenever this pass writes or reconciles the config, the repo's `.gitignore` carries
`.agents/worktree.overrides.json`** — add the line in the same change where it is missing. That file holds one
clone's own values and `worktreeHome` (`skills/procedures/config-keys.md`), so a tracked one follows every
clone. **Never write the overrides file, or
`~/.agents/worktree.json`, yourself**: both are the user's, and neither belongs in a reviewable change.

### First, ask for the five values no file in the repo holds

1. **What does the gate touch OUTSIDE the worktree?** No lockfile or CI file names the Postgres the suite
   migrates, the Redis the tests flush, the cache directory two runs share, or the port an e2e run binds. Then
   the follow-up that makes it testable: **does each worktree already get its own, what makes that happen — or
   does the resource simply not contend, concurrent access being its designed mode?** Both go into
   `sharedResources`, `[]` where nothing outside the tree is touched.
2. **What DROPS what that mechanism creates, once the worktree is gone?** Same breath, and only where the
   first had a mechanism: it makes one resource per worktree and removes none, and `remove-worktree` knows
   nothing the tree made on its own. An existing sweep's two commands become `reclaim`, and
   `remove-worktree` then runs its `drop` after every removal; where there is none — the common
   answer — **that is a gap you hand back, not a command you invent**.
3. **May a run that finds a defect in the *pipeline itself* file it into the pipeline's own public
   repository** — an issue, or a comment on one already describing it? That is `upstreamFindings`: consent,
   not a fact, and onboarding is the only moment the owner is reliably there. Put it about the **PROJECT**,
   read them the facts rather than recalling them — the tracker is **public**, a filed finding keeps the
   failure's shape and its counts and never a path, symbol, route, branch, client name or home directory — and
   **name the repository** from `repository` in `.claude-plugin/plugin.json`. **A yes covers both.** ⚠️
   **Do not make it easy to say yes**: put it flat, and say no is a complete answer.
   **Write `true` only on an explicit yes** — a no, a maybe, silence or nobody to ask all mean OMIT the key,
   and the `false` in `examples/worktree.json` is a key shown, not a decision made.
4. **Is the project's `gate` partial** — does it run only what a diff can affect, rather than the whole
   suite? **Only a yes declares `fullGate`**, its value the project's full-suite command **in a cold form that
   reads no cache and no stored green**, grounded like `gate` and confirmed; a no, a maybe or nobody to ask
   omits it, which keeps `gate` the full gate at every seat. Declared, it runs only where
   `skills/procedures/config-keys.md`'s `fullGate` places it, a promotion PR's CI among them.
   ⛔ **Never infer partiality** from a script's name, a flag or a CI matrix — a partial gate's green reads
   exactly like a full one's, and while a wrong yes only spends a redundant full run before a release, a wrong no lets
   a cross-domain break past it.
5. **Should the commits agents write here credit the agent?** Show them the line,
   `Assisted-by: <agent>:<model>`, and say that it is on unless they turn it off, that a pushed one cannot be
   taken back, and that no other AI credit is ever published. Read the contributing guide and agent guidance
   first: where a rule there bans AI attribution, quote it and recommend turning the line off. **Write the
   answer either way** — `"noAttribution": false` where they keep the line, `true` where they do not — so an
   absent key means nobody was asked. With nobody to ask, write `true` where such a rule exists and omit the key
   otherwise. **Ask before this pass's first commit**, which carries the line too.

### Then write the keys

| Key | Source it from |
|---|---|
| `envFiles` | Gitignored env paths present in the main checkout. **Paths only — never inline a value, never read them to "check" them** |
| `install` | The lockfile's package manager, frozen/CI form |
| `env` | Build-cache dirs; `${VAR:-default}` so an existing value wins |
| `gate` | What CI runs before merge |
| `gatePreference` | **The user's word, never a file's** — `"local"`, only where the project's CI runs `gate` on PRs and they want the local gate anyway; **omit** otherwise, absence meaning remote wherever PR CI runs `gate` |
| `preflight` | The gate's no-compile steps, as `skills/procedures/config-keys.md` defines them |
| `targetedTest` | The project's test runner, as a template using one of `{files}` (test paths) or `{names}` (test names), values space-separated unless the template quotes them (`vitest run {files}`). **Omit** where no runner takes either |
| `fullGate` | **The maintainer's answer** — the fourth ask. The full-suite command, **only** where they said `gate` is partial; **omit** otherwise |
| `sharedResources` | **The maintainer's answer, not a file's** — the first ask; `[]` when nothing |
| `reclaim` | `{report, drop}`, the project's own sweep — the second ask. **Omit** unless an entry is durable AND the commands exist |
| `enqueue` / `drain` | Step 3 — **omit both** with no queue |
| `format` | The formatter in *write* mode |
| `frameworkSkills` | `{skill, when}` per area, from the deps imported |
| `briefConventions` | Pipeline-dispatch facts only — parallel-safety for concurrent gating, how `gate` and `preflight` relate, branch naming, what a PR targets, the order a contract-crossing change lands in. Coding conventions stay the agent guidance's: point at it and state only the gotchas that would cost a run. **Never re-teach how to read the routers and chapters** — every pass reads them itself |
| `upstreamFindings` | **Consent, not a fact** — the third ask. `true` on an explicit yes, **omit** otherwise |
| `noAttribution` | **The maintainer's answer** — the fifth ask, written either way: `false` keeps the `Assisted-by` trailer on agent-written commits, `true` drops it. **Omit** only where nobody answered and no project rule bans it |
| `integrationBranch` | The branch this project's work lands on — a literal name the maintainer confirms, never a pattern and never read off the default branch. **Omit** where they will not confirm one: absence keeps the older behaviour, and a guessed branch is the value here whose error is silent and durable, since every worktree of every later arc forks from it |
| `bumpFiles` | Every file whose version string moves when a change ships — grounded from the repo, then confirmed as **complete**. **Omit** where nothing hand-edits a version: tag- or commit-derived versioning has tooling that owns it |
| `changelog` | The one file a new section is prepended to, **or the directory a per-version file is created in** where the project keeps one changelog file per release. Not a member of `bumpFiles` — a different operation |
| `docsPaths` | `{path, when}` per doc tree: where it lives, and what kind of change makes it stale |
| `epicMerge` | History policy — **omit** unless the project wants one commit per arc, whose message is then the close-out PR's title and body plus its commits' `Assisted-by` trailers. Note that without `integrationBranch` it does nothing wherever work lands on the default branch |

**`sharedResources` is a claim Step 4 has to falsify, which is what fixes its shape.** Each entry is
`{resource, isolatedBy}`: `resource` names the thing; `isolatedBy` names the project's mechanism *and the
entry point it sits at* — one **every** invocation reaches, since a mechanism hung off `gate` misses the test
files implementers run directly — or an explicit `null`, shared and staying shared.
**A resource that does not CONTEND takes a non-null answer too**: where concurrent access is the resource's
designed mode — a content-addressed cache — write that in the field rather than `null`, which narrows every
wave in the project to protect something nothing can corrupt.

- ⛔ **You declare; you never provision** — no setup script, no lifecycle hook, nothing this plugin would call;
  a hook isolating only what the plugin invokes isolates the wrong set.
- **Where the mechanism creates something DURABLE, record how the resource is MARKED, not only named** — at
  creation (`COMMENT ON DATABASE`, a keyspace key, a file in the directory), carrying the worktree's path from
  `git rev-parse --path-format=absolute --show-toplevel`, never `$PWD`, which spells a symlinked entry
  differently and hands one worktree two databases. The mark is the only thing `reclaim` can attribute back,
  so **a mechanism that marks nothing is a bootstrap change, not a config gap**: write it down and hand it
  back.

`examples/worktree.json` is a complete file, and `skills/procedures/config-keys.md` carries what each value in
it means.

## Step 3 — Scaffold the gate queue, only where the project wants one → `skills/setup/references/gate-queue.md`

Only where Step 0 picked the queue tier. **Where the gate runs remote, the queue carries only the local runs** —
the PR-less gates, the local fallback and the `check` slot — so scaffold one only where those saturate the box,
say so, and keep a queue the project already has. The queue serializes the dispatcher's boundary and PR-less gates — a ticket
dropped once it has read the diff, drained one gate at a time — so those never saturate the box. Scaffold the three scripts with their `package.json` entries — the runner
learning the `full` mode only where the project declares `fullGate`, and the `audit` mode always — and **read
the reference first**: the whole rests on a few invariants (atomic-rename claims, PID liveness, re-entrant
slot) whose failure mode is a green gate against code no gate ever saw. **Scaffold the slot script with both
its slots, and wrap the project's preflight script in `--slot check` in that same change** — never the wrapper
alone, which an older script runs as a command (the reference's *The slots*).

**Write the audit's cold command into the runner as you scaffold it**: `fullGate` where declared; otherwise
`gate` with the cache switch of the task runner you find `gate` invoking, or `gate` itself where it invokes
no cache-keeping runner; and where you can name neither, ask the maintainer for the cold form of their full
suite rather than guessing one — a guessed switch gets every audit refused. With no answer, scaffold the
runner to reject `audit` at enqueue naming "no cold command".

### Already has a queue? Reconcile it — report the delta, never rewrite

The arrow is reversed from Step 1's: the project is not onboarding but possibly *behind a reference that
moved*. Read the scripts against the invariants in `skills/setup/references/gate-queue.md` — **and against
that file's *Reporting* field list, since a verdict field is not an invariant and a per-invariant delta alone
would report a runner complete while it writes a verdict its readers cannot use** — and hand back a
**per-invariant delta plus a per-field one** — implemented, absent, or not determinable by reading, that third
with the command that would settle it. **Report, never rewrite**, an overwrite being unable to tell a
deliberate divergence
from a stale one; and **read the code, never a version stamp**, which says "current" on partial adoption.

**Expect the newest invariant absent from every queue predating it — that is the delta working, not drift.**
The `check` slot is currently that one — a slot script with none, or with two-way re-entrancy
(invariant 5) — **reported with its patch text: the script's change and
the `--slot check` wrapper around the preflight script, as one patch** for the maintainer to apply in their own
PR. **Never report the `check` capacity as a delta**: a deliberate 1 or 3 is the project's call. The `audit`
mode (invariant 11), with its cold command, is the one before; the refusal to gate a
worktree carrying uncommitted tracked changes (invariant 10) is the one before that. A runner without the `audit`
mode rejects the dispatcher's
audit enqueue, so its project gets no cold run between close-outs until it adopts one — report what the
runner would have to add, and the cold command you would write into it. **The two newest verdict FIELDS — the
failure set by identifier and the per-step executed-or-replayed record — are absent the same way and reported
the same way**,
and an absent failure set leaves a red ticket naming no tests to re-run by name at a slice's fork point.
Report each like any other, with what the runner would have to add, and leave the adopting to the project.
**Where the project declares `fullGate`, a runner without the `full` mode — or one that gates an unknown mode
as `default` — is a delta of the same kind**, and the one whose absence passes a partial gate off as the full
one.

## Step 4 — Verify it, don't assert it

A config that parses is not a config that works. Prove each layer. ⚠️ Which extension to call, and whether a
bare command resolves at all, is per-host — `skills/procedures/host-tools.md` settles both before you run the
first one.

1. **The reader agrees.** Run `setup-worktree <branch> <base>`, then confirm each declared env file is
   **present** in the worktree and deps are installed — not merely that it exited 0. Present rather than
   symlinked is fine; on Windows the helper copies.
2. **HEAD is right.** `git -C <wt> rev-parse HEAD` equals the base tip resolved **locally**
   (`git -C <repo> rev-parse <base>`) — no fetch, no freshness count: the config's reader is what is under
   test. The full fetch-and-compare belongs at **dispatch**.
3. **The gate command exists.** Run the preflight for real, and `targetedTest` where declared over one
   existing test; for the heavy ones — `gate`, and `fullGate`
   where declared — `<pm> run <script> --help` is enough. **Then hold the preflight to its definition**
   (`skills/procedures/config-keys.md`), a `preflight` equal to a seconds-long `gate` being the sanctioned
   answer and none of these a flag:
   - **Time it twice** — on the unchanged tree, then after a one-file edit you restore — in seconds each.
   - **List every no-compile step of the gate**, reading its script and every build target it calls for one
     hidden inside, and **flag each the preflight omits** unless the config or the guidance states why.
   - **Flag a preflight that compiles the product or runs tests**, proposing one built from the gate's
     no-compile steps.
   - **Hand each flag to `/pipeline:health` as an item, and the one-file-edit time as its `Preflight cost`
     value** (`skills/procedures/code-shape.md` names the threshold), re-running it with them where its Step 1
     run came first.
4. **The queue round-trips**, if you scaffolded one. Enqueue, drain, confirm the ticket reached `done/` and
   the PR carries the verdict comment. Then four more, each invisible to the one before it:
   **`drain --status` reports and claims nothing** — an unrecognised flag falling through to a full drain
   looks identical until you read the output shape; **a blocked acquire names the holder**, what they are
   gating and since when, before it waits; and **a PR-less enqueue** (no `--pr-number`/`--pr-url`)
   **passes either way**, settling into `done/` with the verdict on the ticket or refused non-zero naming the
   missing fields — report a refusal as a delta, the dispatcher's mid-arc integration gate then getting
   hand-run. **Overlap one more run under `--slot check` than the script's capacity, each held long enough to
   overlap** (a sleep, since an unchanged tree's preflight skips): as many as the capacity run at once, and the
   extra one blocks naming every holder — a slot script with no `check` slot being the delta above. **Where
   `fullGate` is declared, one more: a PR-less `--mode full` enqueue** settles having run `fullGate`, or is refused
   non-zero naming the mode — a delta the same way, never a ticket gated in `default`. **And an `--mode audit`
   enqueue at the base tip** is either refused naming the mode — a delta — or claimed; once it runs, enqueue an
   ordinary ticket and confirm the audit yields: back in `queue/`, no
   process of its group left, its tree gone, no verdict written — then delete that requeued ticket while the
   ordinary one gates. A complete audit is a full cold run this step does not spend, so say its completion
   was not produced here.
   Report any check you could not produce as not produced.
5. **Two worktrees, gated at once** — the only place the FULL gate earns a run here, and only where
   `sharedResources` declares an `isolatedBy`: collision is unobservable in one run. Cut a second off the same
   base and overlap the real `gate` in both — green in both is the answer, a red reads as infrastructure
   rather than code, both trees holding the same untouched base. Then prove it was not luck by
   **reversing it**: disable the mechanism at the entry point the config names, re-run the overlap, confirm
   the collision reproduces. Runs too fast to overlap are contention you could not produce, never a pass.
   **An entry naming why the resource does not contend has no mechanism and no entry point to disable, so the
   reversal cannot run there and the overlap alone is what it is held to** — say that, rather than reporting a
   reversal you never performed. With **no** `isolatedBy`, record the project as not parallel-safe —
   `/pipeline:execute` reads that before sizing a wave.
6. **Tear down** with `remove-worktree`, both trees, running a declared `reclaim`'s `report` on **both
   sides** of it: a broken sweep and a correct one look identical afterwards, where standing the resources
   come back **live** and removed the same ones and only those **dead**. `remove-worktree` itself runs
   `drop` after each removal, so the report after the first teardown should already show that tree's
   resources collected — read the counts (considered, in scope, live, dead) and say so if it does not.
   You run `report` only; the `drop` that ran is the helper's, on a project that declared it.
   **Say what this does not establish**: the cross-clone case cannot be produced here, and with **no**
   `reclaim` nothing sweeps what was created.

## Step 5 — Land it as a reviewable PR

Commit the config (and the queue scripts) and open a PR the way that repo normally does; in a workspace, one
per member, the manifest itself having no repo to land in. One exception, stated in the message:
**the project has an install step**, so a bare worktree has no `node_modules` and every check in it fails in
the shape of a code bug — commit that first config straight to the integration branch. A **zero-dependency**
project is not covered. **Each commit here ends with one `Assisted-by: <agent>:<model>` trailer, or none where
`noAttribution` is `true`, and the PR credits no AI** (`skills/ground-rules/SKILL.md`, rule 17).

**A later CHANGE to a config is a different case, not a second exception.** The helper reads the
**main checkout's working copy**, so such a slice cannot exercise its own change until it lands there, and
neither route round that works (`skills/procedures/worktree-helper.md`). Apply the effect by hand,
**say in the hand-back that the config path itself was never exercised**, and never reach into the main
checkout to make the helper see it early. It is the same read that lets Step 4 prove a new config before
anything is committed.

### A monolith is fixed now — said first, split in its own reviewable change

**Where Step 1 found the guidance a monolith, say so plainly and FIRST** — ahead of every other thing you
tell the user, on onboarding and on reconcile alike: *this project's agent guidance is a monolith* — the
marks, each with its file — *and every dispatched agent loads all of it on every slice, so it should be fixed
now.*
Never a footnote under the config and never "worth considering later".

**Then do the split, in its own reviewable change beside the config** — a PR of its own, by
`skills/procedures/agent-guidance-layout.md`'s *Splitting a monolith* steps, listing every line it removed
rather than moved so the maintainer can object to each. **Never inside the config's commit straight to the
integration branch** that the install-step exception above allows: a split rewrites every rule the project
states, which is exactly what a maintainer must read before it lands. In a workspace, split per member; the
workspace-level `AGENTS.md` has no repository to land in, so hand its split back as a proposal.

### Setup debt is told second — measured by `/pipeline:health`, never restructured here

**Right after the monolith verdict — or first, where there is none — quote the summary `/pipeline:health`
returned in Step 1**: its items, most expensive first, each with its value, trend, recommendation and route.
**For a slow gate its first route is the `Prune candidates` item, a split gate the alternative — selected from
structure first, by colocating each test with its subject and adding a manifest per release unit and
component, before any domain map is scaffolded.** **A split gate it recommends is the project's own change**, and once its partial gate has landed this pass
runs again so the fourth ask declares `fullGate`. **Never a restructure made by this pass**, and never a stop.

**Handoff:** lead with the monolith verdict where there is one, and the split PR beside it, then
`/pipeline:health`'s summary. Then report the config, what each value was derived from, the test-type table
drafted with its `unasked` cells, whether you scaffolded a queue, and the verification results. Say where the gate runs, remote on the PR's CI or local,
and why, with any runner stood up and how its first remote gate read. Then name the two local files beside it: the gitignored
`.agents/worktree.overrides.json` for this clone's own values, and `~/.agents/worktree.json` for where this
machine keeps every worktree. Then:

> **Ready to run the pipeline.** `<repo>` is configured — hand an idea to `/pipeline:co-think`, or a shape you have already settled to `/pipeline:write-issue`, which files it and hands off to `/pipeline:orchestrate`, the one command that ships dispatched work of any size.
