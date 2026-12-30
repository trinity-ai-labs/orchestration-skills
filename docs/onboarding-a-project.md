## Onboarding a new project

Run **`/pipeline:setup`** in that repo. It grounds the commands in the repo's real lockfile, scripts, and CI,
writes `.agents/worktree.json`, and scaffolds a durable gate queue *into that repo* if the project wants one —
the plugin carries the knowledge, the project owns the code, so each queue can evolve independently.

**What it cannot ground, it asks you** — and everything it asks belongs to one class: the values no file in
your repo could contain, so expect to be asked and read no list of them as closed. **What your checks touch
that lives outside the worktree** — a database, a Redis instance, a cache directory, a fixed port — and what
gives each worktree its own: that becomes `sharedResources`, and "nothing" is an answer worth recording rather
than a key to leave out. **Where that answer was not "nothing", the follow-on: what drops what the isolation
creates, once the worktree is gone?** The plugin never knows what the tree made — so where you already have a
sweep, its two commands become `reclaim`, and `remove-worktree` runs its `drop` after every removal; where you
do not, setup hands the gap back rather than writing one for you. **If resources have already piled up, run
your `drop` by hand once before adopting this** — the first removal otherwise pays the whole backlog in the
foreground, during a merge. **Whether your gate is partial** — whether it runs only what a change can affect
rather than the whole suite. Only a yes declares `fullGate`, your full-suite command, written to run cold —
reading no cache and no stored green — which your CI then runs on a promotion PR, one whose base is a branch
beyond the integration branch, and the flow runs on a maintainer's ask, before a release, and in place of
the close-out gate where an epic moved the boundary: for a gate that selects from your folders and manifests,
only a change to that selection machinery — the gate itself, manifest discovery, the exception list and its
checks, the toolchain or a lockfile — and for one that selects from a domain map, the map or its checks, a
shared-spine file, the toolchain or a lockfile; `gate` stays the per-change gate. A no, or no answer, leaves
`gate` the full gate everywhere, exactly as before. Setup never guesses this from a script's name. **Where
your repo shows more than one product** — several package, app or plugin manifests, a version or tag per
product — **it asks which parts ship on their own**, naming each candidate and the sign it came from, and
records your answer as the project's layering (its release units, components and core) in your agent
guidance rather than in `.agents/worktree.json`, in the same reviewable PR; a single-product repo gets no
such question. **It drafts your test-type table with you** — one row per area, naming what must be right from
day one (by default the money layer, auth, sessions and authorization, security, redaction and secrets, data integrity and migrations, sync
and concurrency, and parsers, wherever the area has them), the test type that brings value there, whether you
check the area by hand, what is never committed there, and its probe tool — the script that probes it on demand,
never in your gate, or `none — <reason>` — after asking you flat which areas you check by
hand and what else must be right. The table lands in your tests chapter, in the same reviewable PR, and every
test the flow writes or reviews is held to its area's row
([`skills/setup/references/test-types.md`](../skills/setup/references/test-types.md)); a reconcile drafts only
the rows and probe-tool cells that are missing and leaves yours as you wrote them. **Setup also
derives your test runner's targeted form** — `targetedTest`, a template taking one of test files or names —
and confirms it with you; where no runner takes either it is left out. **And one that is not a fact about your
repo at all — consent:** may a run that finds a defect in *the pipeline itself* write it into this plugin's
own public repository — opening an issue about it, or commenting on one already describing that failure? That
is `upstreamFindings` ([Filing findings
upstream](filing-findings-upstream.md#filing-findings-upstream-off-by-default)), it is put flat with no case
made for it, and only an explicit yes writes anything.
**And whether the commits agents write should credit the agent**, with one `Assisted-by: <agent>:<model>` line. It is
on unless you turn it off, and where your contributing guide or agent guidance bans AI attribution, setup quotes that rule
and recommends off. Your answer is written either way as `noAttribution`, so a project set up before the question
existed is asked it when setup next reconciles.

**It also checks the shape of your agent guidance, and says so first when it is a mess.** The layout it looks
for: at each directory that carries guidance an `AGENTS.md` that is a *router* — what the directory is, the
rules true for every change there, its commands, and a table routing each topic to a *rule chapter* under
`.agents/rules/` — with every `CLAUDE.md` reduced to the one line `See [AGENTS.md](AGENTS.md).`, so an agent
loads the routers for where it works and only the chapter for what it is doing. Guidance is a *monolith* by
its shape, never its length: topic rules written straight into a router, a description of the code (a stack
list, a schema or route inventory, an architecture tour) in guidance at all, a `CLAUDE.md` holding content,
or one rule stated in two places. Found one, setup leads with it — every agent the pipeline dispatches loads
all of it on every slice — and splits it in its own PR beside the config, listing every line it dropped
rather than moved so you can object to each. `/pipeline:orchestrate` runs the same check before an arc and
puts a monolith at the top of its report, pointing back here; it never stops over one and never edits your
guidance itself. No config key controls any of this.

**Then it runs `/pipeline:health`, and tells you second what costs every change.** That command looks at how
your code is laid out — whether tests live in their subject's folder, whether one product imports another or
code imports up a layer, which files most changes touch — for a map from your files to the domains they belong
to where your folders cannot say, for tests tagged with what their folder cannot say, at what one preflight
run costs on a one-file edit, and at how long one full run of your suite takes, how fast that is growing and
how much of it a gate could select — each figure with its unit. Where the gate is your full suite with nothing to narrow it by, that is the first item of *setup debt*
setup reports from it, right after any monolith: measured, with a first recommendation to **prune or merge
tests**, from health's `Prune candidates` (the slowest tests, the loops with the most sweep multiplicity,
same-shaped files that merge into one table-driven test, probes committed as cases — a committed measurement
marked as one, its remedy a stored answer the gate checks for staleness instead of re-measuring — and tests
that cannot fail; health lists them and never deletes one), and **split the gate** as the alternative — starting from
structure: move each test into its subject's folder and add a manifest per release unit and component, so a
changed-files gate selects from the folders a change touches and the units built from them, then keep a
domain map only as an exception list for what the folders cannot express, add the gate that falls back to
the full suite loudly on anything neither the structure nor the map places, and declare `fullGate` — as your
own change, taken through `/pipeline:co-think` and `/pipeline:write-issue` with
setup run again afterwards to ask for `fullGate`, and the cheaper alternatives beside it, each with its cost:
the structure alone, a map alone, or a gate queue so full runs at least stop contending. Health also names a
workflow that runs the heavy suites on every slice PR, an area your test-type table has no row or no probe tool
for, and an on-demand check wired into your gate or preflight. Setup
never restructures your code or your gate itself, and never stops over this. `/pipeline:health` keeps one rolling `Setup debt`
issue in your tracker, appending what it measures, ticking off what is gone and marking settled what you chose to leave, with its reason. The issue closes once nothing is left unticked and reopens only when something new needs a decision, so run again — by setup on a
reconcile, by `/pipeline:orchestrate` once per arc as the arc leaves, or by you at any time — it reports each
item beside its last value.

It verifies by cutting a real worktree and round-tripping a ticket, then tears the worktree down. **It runs
your preflight for real and holds it to what a preflight is** — every check of your gate that needs no product
compile and no tests, every one of which passes before the gate compiles or tests anything: it times it on an
unchanged tree and after a one-file edit, lists every no-compile step of your gate, one buried inside a build
target included, and flags each the preflight leaves out with no reason stated, and flags a preflight that compiles
or runs tests, proposing one. Each flag goes to `/pipeline:health` as an item, where a preflight past 60 seconds on
a one-file edit is debt too — unless your preflight is your gate and that gate runs in seconds, which is a correct
answer. Where you named an isolation mechanism it cuts a **second** worktree and runs the real gate in both at
once, because two runs colliding is not observable in one run, and then reverses the mechanism to confirm the
collision reproduces — an entry that instead names why the resource does not contend has no mechanism to reverse,
so there the overlap alone is what it can report. Where you declared a `reclaim` it runs the report on **both**
sides of the teardown (the teardown itself runs your `drop`), since a sweep that calls everything dead and a
correct one are the same output on a box with one worktree. Where it scaffolded a queue the verification goes past
that happy path too, because a round trip comes back green whether or not the queue holds up where a dispatcher
later leans on it: it also asks the queue for its state read-only and confirms that asking moved nothing, puts two
drains in contention to confirm the blocked one says who holds the slot rather than sitting silent, runs one
more wrapped preflight than the check slot holds to confirm the extra one waits naming every holder, and enqueues a ticket
with no PR to confirm the runner either settles it with the verdict on the ticket or refuses it outright rather
than spending a full gate on a verdict it can never deliver. Both answers are correct and they are not
interchangeable downstream: a runner that refuses is one scaffolded before that ticket shape, and the
dispatcher's mid-arc integration gate is then hand-run in a project that otherwise has a working queue — which
is the one case every "where the project has no queue" fallback in the flow structurally cannot cover, so the
check reports which of the two it got rather than just that the queue held. Where you declared `fullGate`, it
also enqueues a ticket in the `full` mode, which must either run `fullGate` or be refused outright — never
quietly gated as the partial default.

**A scaffolded queue also runs a cold tip audit, with nothing for you to configure.** Each time a branch's
tip moves the dispatcher queues one cold run of the whole tip, in a throwaway tree of the runner's own, which
gives way to every real ticket and records nothing when stopped, so it never sits on anyone's critical path
— it catches what a scoped or cached gate cannot, and a red one is narrowed to the merge that caused it. Its
cold command is written into the runner at setup: your `fullGate` where you declared one; otherwise `gate`
with your task runner's cache switched off, the switch read off the runner your gate invokes, or `gate` as it
stands where it invokes no runner that keeps a cache; and where setup can name neither, it asks you for the
cold form, a runner left without one rejecting the audit. Setup's verification enqueues an audit and then a real
ticket, and confirms the audit stepped aside cleanly — no process left, its tree gone, no verdict written. A queue
scaffolded before the audit rejects it, and a reconcile reports that as a delta.

**A scaffolded queue also bounds your checks.** Its slot script holds a `gate` slot, one heavy gate at a time,
and a `check` slot your preflight script is wrapped in, two preflights at a time by default beside a gate's own — a
number in your script, yours to change, which no reconcile ever flags. Both are per project, so two projects' gates
can still run on one machine at once. A queue scaffolded before the `check` slot keeps working, its preflights
simply unbounded, and a reconcile reports it as its newest delta with the exact patch — the slot script's change
and the preflight wrapper together — for you to apply in your own PR.

**Where your CI runs your `gate` on pull requests, setup tells you the gate will run there by default** — a PR's own
checks at its head are its verdict, whether GitHub, a paid provider or your own machine runs them, and nobody
runs `gate` locally for it, the local gate stepping in only when CI gives no answer. It writes
`"gatePreference": "local"` only if you say you want the local gate anyway. Where your PR CI runs something
else — lint or typecheck alone — the project gates locally, and setup offers, priced and only on your yes, to
have that workflow run `gate`. **Where a workflow makes every slice PR pay a gate** — `gate` on PRs into an epic
branch, where a slice runs none, or your `fullGate` or a sweep off its cadence — setup tells you so and offers
the split by the PR's base: the preflight on slice PRs, `gate` on PRs into the integration branch, `fullGate`
on promotion PRs, existing CI rewritten only on your yes.

**One ask is an offer rather than a value: a self-hosted runner for the gate on your own machine, only on
onboarding, and the recommended answer** — made where no workflow runs the gate on pull requests, or where one
runs only on paid hosted runners, for this repo or across a workspace's members, priced in conversation. On
that runner the gate costs no minutes, a slice pushes without a required local preflight, and a job that failed
for infrastructure reasons is re-run once without asking, never after a test failure. *No* is a complete answer and records
nothing; the project then gates locally. On a yes setup writes a committed install script of the project's
own, `.github/scripts/install-<os>-runner.sh`, that registers the runner (a token from `gh api`, the runner's
own config and service install, a label) and then does only what this project's gate needs on the machine —
setup reads the gate, the project's CI and its guidance for that, checking it against known runner traps such
as macOS's `SessionCreate`, which matters only to a project whose jobs reach the login Keychain; it drafts a
gate workflow on that label, running the preflight as its own step first so a type or lint error fails in
seconds, then `gate` on PRs into the integration branch and `fullGate` on a promotion PR where you declare one, chosen by the PR's base; and it shows you each before anything is committed or registered. Your machine's
facts and secrets never go into the config. Where the first remote gate is red on a test, its failing tests are re-run
locally at the same SHA, so a red seen only on the runner is read as the runner's environment rather than your
code. Under a remote gate a gate queue is needed only for the runs that stay local, so setup scaffolds one
there only where those saturate the box.

To do it by hand instead: add `.agents/worktree.json` to that repo, declaring the keys in
[Per-project config](per-project-config.md#per-project-config), add `.agents/worktree.overrides.json` to its
`.gitignore`, and commit both. Setup writes that `.gitignore` line itself whenever it writes or reconciles the
config, and names the two local files beside it in its report — the overrides file for this clone's own
values and `~/.agents/worktree.json` for where this machine keeps every worktree — without writing either. Read the repo's agent guidance,
its package scripts, and its CI to fill in the commands rather than guessing.

**Onboarding is not the only job this command has — an artifact that is already there may be *behind*, and run
again it reconciles rather than onboards.** A config is ground once, on the day the repo was onboarded, and
nothing re-establishes it afterwards: CI renames the gate script, a lockfile changes package manager, an
`envFiles` entry is deleted, the suite starts touching a service nothing declares — and the file goes on
saying what was true that day. Run `/pipeline:setup` again and it re-grounds the repo as it stands now and
hands back a **per-key delta**: *agrees*; *drifted*, saying what the repo now says rather than only that it
differs; or *declared but unverified*, for the values no file can confirm — the ones you were asked for, which
stay yours. **The delta runs the other way too: a key the config declares that this plugin no longer reads is
named as such**, since a value set there governs nothing while looking set, and where the plugin renamed that
key the report names its replacement, so the rename is yours to make. Until you make it, a retired
merge-automation key holds the merge its replacement governs, and a retired `scopedCheck` is read as your
`preflight`, since running a check is the safe direction.
`/pipeline:orchestrate` names the same keys in its dispatch report before an arc, and edits nothing. A gate
queue scaffolded against an older spec gets the same treatment one level over, as a
per-invariant delta against the reference, and the agent guidance gets its shape checked again, a monolith
reported first and split in its own PR exactly as on onboarding. For the config and the queue it **reports
and never rewrites**, for one reason that covers both: a divergence can be deliberate, an overwrite cannot tell a deliberate one from a stale one, and
so it would destroy both. **Run it between arcs, never inside one** — once worktrees are live the config is
frozen for the arc, so a mid-arc delta is measured against the very file every live worktree was already
provisioned from, and acting on it writes to the one piece of shared state another session may be cutting a
worktree from at that moment. Nothing detects staleness for you and nothing tries to: establishing it *is* the
reconcile, so this is a pass you ask for — after a check fails on a command the repo no longer has, after the
helper cannot find an env file, after a red that only appears when two worktrees run at once.

A repo with no config still cuts a worktree — but a **bare** one, with no env symlinks and no install. Where
the project has an install step that worktree is unusable: it has no `node_modules`, so every check inside it
fails for reasons that read as code bugs, and the run burns before anyone reads the stderr warning. Don't
dispatch into it. For a **zero-dependency** repo a bare worktree is the only kind there is and it works fine —
this repo is one, and its own config landed through a normal PR — but you still want the config, because
without it the gate and the conventions are things a dispatcher has to guess, and a guessed gate passes while
testing nothing.
