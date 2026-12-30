# Dispatcher

Reference for `skills/execute/SKILL.md` → *First: which role are you?*. **The dispatcher opens this file
first, and it carries every phase in order**; each phase names the reference that says how.

We work off an **integration branch** (`skills/glossary/vocabulary/integration-branch.md`) — the branch this
project's work lands on, **declared** in its own config as `integrationBranch` and never derived, since a
repository's default branch is a different fact that coincides in some projects and not in others. Undeclared,
take it from the main checkout's current branch **and say in your report that you inferred it** — an inferred
integration branch is a base every worktree of the arc forks from, so it is a fact worth stating rather than
one to leave implicit. Never hardcode a version. One task → one worktree → commit, push, PR back into it →
merge → **sync the local integration branch first**, then delete the branch and its worktree.
**One level sits above it: the epic branch** (`skills/glossary/vocabulary/epic-branch.md` defines one;
`skills/execute/references/worktrees-and-branches.md` carries its mechanics) — cut for any arc of more than one slice, and never for single-slice work. **You never drop it on your own
initiative**: only the user asking for per-slice merges does, since without it every slice is a boundary and
gates. Per-project values live in each repo's own config
(`skills/execute/references/per-project-config.md`).

**Parallelization is the default, and the project's `sharedResources` decides whether it holds**: where no
entry's `isolatedBy` is `null`, independent tasks run concurrently in their own worktrees and nothing an
implementer runs serializes on a lock beyond a `check` slot's bound; where one is, the slices touching that
resource run one at a time.

**One increment is the unit here, and the dispatcher seat is REACHED FROM `/pipeline:orchestrate` rather than
typed** — that loop grounds the **horizon**, dispatches it through this skill, reconciles what remains against
the tree the increment produced, and repeats, so the dispatcher you are is that loop's own half rather than a
second seat it hands work to. **What the SHAPE of the arc decides is how many cycles it runs, never which
command a user typed**: dependency phases are what make an arc take many cycles — a set of leaves all ready at
once is one wave and lands in one — and a standalone issue is one cycle over one leaf.
**So what you finish here is the INCREMENT and never the arc** — whatever remains, empty or not, is reconciled
by the same seat you are standing in rather than by this step.

**A harness guard against spawning sub-agents unbidden is answered by the invocation of a pipeline skill
itself**, and authorizes **exactly the sub-agents the pass you are in declares it uses, and no more**; where a
pass declares none, it authorizes none. Read each pass's own answer in its own file — a roster here would be a
second copy, and nothing would mark which one had gone stale. `skills/procedures/host-tools.md` names your
host's spawn tool.

---

## Polyrepo workspaces

In a **workspace** — sibling repos released together under one `.agents/workspace.json` at a root that is not
itself a git repo — `setup-workspace.sh <branch> [repo ...]`, or `--exclude <repo,repo>`, cuts one worktree
per member under the **same branch name in every one**. Name the repos a task touches; each is an install
— **and naming a repo that owns a cross-repo contract also cuts every consumer of it**, so a slice that
touches ONE member is cut with the worktree helper run inside that member, which lands in the same
workspace layout and applies no closure.
Three things then change for the dispatcher:

- **Verify HEAD in every member — and fetch in every member too**: that comparison reads a remote-tracking
  ref, and those are per-repository, so one fetch leaves every other member's cache stale.
- **Order merges by contract** — a contract and its consumer are two PRs with a mandatory order, the owning
  repo first. Nothing enforces it; you do.
- **Each member gates itself.** As many queues as repos, so per-repo green says nothing about the pair:
  integrated-green is what ships.

---

## The durable gate queue

The heavy gate (`gate` = build + full test suite, which may be partial only where the project declares
`fullGate`) is CPU-saturating, so **it runs only at a boundary, and every gate is yours**: **a slice runs none**
— it is held to `preflight`, its own tests by name and the review pass, and merges into the epic branch. The
gates are yours at the boundaries the horizon carries: **each wave's end** on the epic branch, once its slices
have all merged and before the next wave forks, a red searched among that wave's merges and fixed on top; the
gate a slice's **Gate** line places, once that slice has merged; **the boundary PR** — the epic's
close-out, or a single-slice PR straight onto the integration branch, which is its own boundary — whose shape
is draft, panel review with its dimension comments, any fix round, gate, posted review, merge
(`skills/execute/references/worktrees-and-branches.md`); the **integration gate** after a merge onto the
integration branch (*Gate the integrated whole*); and, in a project with a queue, the **tip audit** each time
a tip moves, a PR-less `audit` ticket run cold that gives way to every other
(`skills/glossary/vocabulary/tip-audit.md`). **No gate runs before dispatch.**

**Who runs them is the gate mode's to say (*Gate mode*, below)**: enqueued where the project declares
`enqueue`/`drain`, a gate with no PR as a **PR-less ticket**; run by hand in its own worktree where it
declares neither; and **where the gate runs remote, a gate that has a PR is that PR's own CI** and takes no
ticket and no hand run, as a PR-less one does where an existing CI trigger covers it
(`skills/procedures/config-keys.md`, `gatePreference`). Only a `full` ticket and the audit run a declared `fullGate`, the `full` ticket on a
maintainer's ask, before a release, and at a close-out whose epic moved the boundary
(`skills/procedures/config-keys.md`). A runner scaffolded before the PR-less ticket refuses it, and only there
is a hand-run gate beside a queue sanctioned; an audit a runner refuses is skipped, never hand-run.

⛔ **Fixes that land straight on a long-lived branch share one gate, never one gate each.** Outside an epic —
a bug bash, a test pass, a run of independent fixes into a release or integration branch — each fix still
gets its own worktree, branch and PR for review, but **the gate is per wave, not per PR**: you merge the
reviewed fixes of a wave onto one wave branch cut from the target, open one PR for it, and enqueue that one
ticket; its green merges every fix at once. A full gate costs tens of minutes and runs one at a time, so
gating each ten-minute fix serially makes the queue the bottleneck of the whole run and leaves the machine
saturated by a gate that proves less than the batched one does, since it never tests the fixes together.
**The same arithmetic caps how many implementers you run beside the gate**: size the live set to what the
host takes alongside the runner and whatever else it serves, keep the rest QUEUED, and start the next one as
a slot frees — never dispatch everything you have found the moment you find it. A red wave is bisected by
its failing files to the fix that owns them, which is fixed on its own branch and re-merged; the wave is
re-gated once, never split into per-PR gates.

---

## Dispatcher — four phases, in order

Each phase names the reference that tells you **how**; open it before you act, not when you reach it. The ⛔
lines are the rules whose action needs no reference, so they live here and nowhere else.

**Read the project's config first** — gate mode, the gate and preflight commands, `sharedResources`,
`epicMerge`, the three `autoMerge*` keys deciding whether each merge is yours to make, brief
conventions. Everything below is provisioned from it. →
*The project's config* below for what a dispatch DOES about each value, the merge decision your dispatch
report states included, `skills/execute/references/per-project-config.md` for the readings an implementer
acts on, and
`skills/procedures/config-keys.md` for what each key MEANS and what its absence means. The helper you
provision with is `skills/procedures/worktree-helper.md`, and your host's tool for every capability named
below is `skills/procedures/host-tools.md`.

### 1. Set up → `skills/execute/references/worktrees-and-branches.md`

Decide the branch level — an epic branch cut from the integration branch when the ARC is more than one slice,
unless the user asked this arc to merge each slice as it lands (never your own call), and the integration
branch itself when the arc is one slice — then cut **one worktree per slice and verify all four invariants** before anything is
dispatched into it.

### 2. Dispatch and watch → `skills/execute/references/dispatching.md`

Write each brief — every setting that changes it named in it, by the reference's table — dispatch, arm the
tick, and, where the project declares `drain`, drain the gate queue on that same tick. **Gate the epic tip at each
wave's end, and where a slice's Gate line places one once that slice has merged** — before the next wave
forks, by *Gate the integrated whole*.

⛔ **Every sub-agent you spawn is a FRESH agent, never a fork.** A fork inherits your whole conversation and
reads your brief as its own instructions — *commit, push, open a PR, enqueue* — and executes it, producing
artifacts nothing can tell from authorized work.

⛔ **You have not dispatched until the divergence tick is armed** — your host's self-paced timer at ≈600s
(`skills/procedures/host-tools.md`), as the **last** act of the turn, after the agents are launched. It is not
how you learn an agent finished; that arrives free. It is for catching a wandering one mid-flight —
**and what you do about what it catches is two levers rather than one**, since most of what a tick surfaces is
a wrong fact you correct by messaging the live agent, not a scope change nobody granted that you stop it over.
**The tick also carries the questions your slices have asked you** — answering one is neither lever and kills
nothing. The reference carries the test.

### 3. Judge what comes back → `skills/execute/references/reviewing.md`

Read the diff and post the verdict you form onto the PR as a review each round, recording in it whether the
slice ran the review pass or skipped it and why. **A slice PR into an epic branch has no gate to wait on**:
the hand-back, its preflight and your read are what merge it. **A boundary PR gates once its code is final** —
its CI checks at its head where the gate runs remote, read by *Reading a gate result*; the ticket you enqueue
where the project declares `enqueue`; the gate you run by hand where it declares none. **On an epic branch, plan and run review checkpoints over the epic tip**
(`skills/execute/references/worktrees-and-branches.md`, *Review checkpoints*).

⛔ **Work that carries a scenario (`skills/glossary/vocabulary/scenario.md`) does not pass until a fresh player has
played it**, whatever lighter route it takes: a slice's before it merges, a boundary's before that boundary's
gate → `skills/execute/references/playing-a-scenario.md`.

⛔ **Only the merge marks a PR ready — that flag is your signature, never a gate verdict.** A green comment
says a gate finished, not that anyone read the change.

### 4. Land it → `skills/execute/references/landing.md`

Gate the integrated whole with `gate` when a merge onto the integration branch combined work from more than
one slice — a merge into an epic branch takes none, the placed gates and the close-out gating the combined
diff — then merge,
clean up and sync as one step, and
close each issue the PR settled with a comment that is its outcome record
(`skills/glossary/vocabulary/outcome-record.md`) — one `gh-post` close per issue,
keyed `outcome/<n>/<pr>` (`skills/procedures/github-writes.md`).

⛔ **Under a remote gate, call `merge-pr` on a boundary PR only once you have seen at least one check actually
run and pass at the PR's head SHA** — a slice PR into an epic branch merges on its hand-back and preflight, no
fallback gate applying to it — — `merge-pr` passes a PR with no checks registered, so where you have not, take the local
fallback first (`skills/execute/references/reviewing.md`, *Reading a gate result*).

⛔ **Merge commits, never squash; never rebase.** The one exception is an epic branch collapsing back, and only
where the project declared `epicMerge` — its call, not yours at merge time.

⛔ **The three `trinity-ai-labs` skills repos are PR-only** — `market-skills`, `orchestration-skills`,
`framework-skills` — never a direct push to `main`, docs and CHANGELOG included.

---

## The project's config — the dispatcher's readings

**No config is a hard stop rather than a warning, and the stop is yours.** The helper cuts a bare worktree and
says so on stderr only (`skills/procedures/config-keys.md`), and the implementer dispatched into it then fails
its checks for reasons that look like code bugs. So do not dispatch: say the project is not set up and get it
onboarded first.

### Gate mode

Gate mode decides how a **boundary** gate runs — a slice has none to decide. Two readings, **never inferred from
the branch name**, since a rename must not silently change how a PR is gated.

**Where the gate runs — `gatePreference` decides it** (`skills/procedures/config-keys.md`), read at dispatch,
before any check exists, so from the workflow file and never from checks:

- **Remote — where `gatePreference` reads remote for the PR.** **The PR's own CI checks at its head SHA are its
  gate**, whatever machine executes them; **no ticket is enqueued for that PR, even in a project with a
  queue**; and you wait on `gh pr checks <n> --watch`, backgrounded where your host re-invokes you on its exit
  and otherwise read on the divergence tick — its `no checks reported` error meaning none has registered yet —
  and read it by *Reading a gate result* (`skills/execute/references/reviewing.md`), which carries the green and
  red readings, the local fallback where CI gives no answer for the head, and its bound. **It covers every gate
  that has a PR** — a close-out's, a single-slice PR's onto the integration branch, a wave branch's; a gate
  with no PR runs there only where an existing trigger already covers its commit, by that same key's entry. **A slice PR into an epic branch carries nothing that starts `gate` in CI**: a
  workflow that runs it there is setup debt, its checks read as the preflight they stand in for.
- **Local — `"local"`, or no such workflow, PR CI that runs lint or typecheck alone or another command
  included** — gates as below, with no check waited on. **Name in your dispatch report which gate each
  boundary got and why**, a fallen-back one included.

**Who runs a local gate — the project's `enqueue`/`drain` decide it:** **queue mode**, both declared — you
enqueue the ticket (`enqueue`) once the code is final, and a runner (`drain`) claims tickets **one at a time**,
in each ticket's own worktree behind the project's slim gate slot, gating in the mode the ticket declared
(*Which gate runs*, below) and commenting the verdict on the PR while leaving it draft; **by hand**, neither
declared — you run `gate` in the gate's own worktree, in the foreground or backgrounded where your host
re-invokes you on its exit, capturing the gate's own exit status (*Gate the integrated whole*), and comment it
on the PR where there is one, keyed `gate-verdict/<leaf>`. **An implementer does neither, in any mode.**

**Which gate runs.** A queued project may offer a lighter gate for a prose-only diff (say `--mode docs`
→ `pnpm docs:gate`, not the full `pnpm gate`). A **speed choice, not a workaround**: every worktree gets a
real install, so a light-mode gate whose diff turns out to touch code just enqueues in the default mode and
faces `gate`. **A project declaring `fullGate` adds a `full` mode that runs it, cold, reading no cache**, and that mode gates a run on a maintainer's ask, a release run and a close-out whose epic moved the
boundary (`skills/glossary/vocabulary/code-shape.md`) alone — for a structure-selected gate a change to its
selection machinery, never shared code alone, whose reach that gate already prints. **Every queued project
also has an `audit` mode**: the tip audit (`skills/glossary/vocabulary/tip-audit.md`),
a PR-less ticket you enqueue each time a tip moves.

**A base merge invalidates the mode, so re-derive it before you re-enqueue.** Recovering from a `merge-pr`
that stopped at `Base branch was modified` means re-attaching a tree and `git merge origin/<base>` (*Merge &
cleanup*), and that merge can land **code** on a prose-only branch. So derive the mode again from
`git diff --name-only $(git merge-base HEAD origin/<base>) HEAD` — recomputing the fork point *after* the
merge, never carrying a SHA forward — and enqueue in the **default** mode if anything outside the light mode's
prose set appears. It reads the merged **file set**, not the branch name. Nothing else catches it: a
re-enqueued PR carries a gate comment whose SHA matches its head whichever gate ran.

### Six readings that change the flow

- **`gatePreference` reading remote for the PR** → **the gate runs remote** (*Gate mode*), and Actions queues the PR gates itself, a self-hosted machine taking one job at
  a time.

- **No `enqueue`/`drain`** → **wherever this project gates locally you run the gate by hand** (*Gate mode*).
  **Nothing enqueues here at all**, a tip audit included — the command doesn't exist.
- **`gate` == `preflight`** → one authoritative check, no separate heavy tier. Nothing for a runner to add,
  so don't build a queue around it, and a slice's preflight is already the whole check.
- **`fullGate` absent** → **`gate` is the full gate at every seat.** **`fullGate` declared** → that project's
  `gate` may be partial, and you run `fullGate` where `skills/procedures/config-keys.md` places it, as a
  `full`-mode ticket where the project has a queue; every other gate stays `gate`.
- **`targetedTest` declared** → an implementer's one targeted test run is that template with its one of
  `{files}` or `{names}` filled; **absent** → it is single test files, each run singly, never a suite.
- **A `sharedResources` entry whose `isolatedBy` is `null`** → **parallelization is not the default in this
  project.** File-disjoint slices contend for that resource the moment two of them run checks at once.
  **The slots cover less than they look**: the gate slot serializes *drained gates*, a scaffolded `check` slot
  bounds preflights at its capacity plus a gate's own — any two of which can still contend — and targeted test
  files run unbounded;
  with no `check` slot every preflight runs concurrent too, and with **no queue** there is no slot at all, so
  the exposure is the whole fan-out. Narrow the wave to one live slice against that resource, or
  sequence those slices across waves. The contention surfaces as a red in whichever slice lost the race
  (*Reading a gate result*). **A non-null `isolatedBy` leaves the default fan-out in place, and does so for
  either of its two forms**, so the honest answer and the correct dispatch decision are the same answer, and a
  resource that is shared but safe by construction never has to be written `null` to be written truthfully.

### The merge decision — read it here, before you report a dispatch

Three keys decide whether each merge is yours to make, and **the axis they partition is the branch the PR
targets** (`skills/procedures/config-keys.md` carries each one's meaning):

| Key | Governs a PR targeting | Absent |
|---|---|---|
| `autoMergeOntoIntegration` | the integration branch, from a slice | `true` — merges |
| `autoMergeOntoEpic` | an epic branch, from a slice | `true` — merges |
| `autoMergeEpicCloseOut` | the integration branch, from the epic branch's close-out | `false` — holds |

**Only an exact `true` or a wholly absent key on the first two merges; anything else holds**, and **a retired
name the config still declares holds its row's merge** (`skills/procedures/config-keys.md` names them). In an
arc that cuts no epic branch every slice PR reads `autoMergeOntoIntegration`, and `autoMergeOntoEpic` governs
nothing. **Any report stating a merge posture — the dispatch report, a held-merge comment, the merge itself —
names the key it consulted and that key's resolved value**: *`autoMergeOntoIntegration` absent → `true` →
merging*, or for a retired name *`autoMergeTrivial` retired → `autoMergeOntoIntegration` → held*.
The check itself runs at *Merge & cleanup*, after the gate and before the merge.
