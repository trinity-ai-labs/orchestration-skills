---
name: orchestrate
description: >-
  Run an arc to completion as a just-in-time loop — the ONE command you type for dispatched work of ANY
  SIZE, after /pipeline:co-think and /pipeline:write-issue. Use whenever you're asked to ORCHESTRATE or
  coordinate an arc, an epic, an umbrella or a batch of tasks, to EXECUTE, DISPATCH, RUN or SHIP work a
  plan has made ready — one increment or twenty — to WORK or COMPLETE a GitHub issue, or to take one
  through to merge. You are the single seat that grounds the HORIZON — the next dispatchable increment —
  via /pipeline:ground, then DISPATCHES it, watches it, reviews it and merges it through
  /pipeline:execute, then RECONCILES what is still outstanding against the tree that increment produced,
  rewrites what remains, and repeats until the plan is empty and the close-out is green. How much work
  the plan holds decides how many cycles run, never which command you type: a standalone issue is one
  cycle whose reconcile finds nothing. Everything past the horizon stays at SHAPE depth.
argument-hint: "[issue # or umbrella # to orchestrate — omit to run the plan already in chat]"
---

# Orchestrate — the just-in-time arc loop

**This loop is the pipeline's last leg and the one command a user types for dispatched work of any size** —
`/pipeline:co-think` → `/pipeline:write-issue` → `/pipeline:orchestrate` — running an arc to completion one
increment at a time. **What the size of the work decides is how many cycles you run, never whether the work
comes here**: twenty ready leaves across four phases is many cycles, and a standalone issue is one cycle whose
reconcile finds nothing.

```
issue / plan  ──/pipeline:orchestrate──▶  ground the horizon · dispatch · reconcile · rewrite the rest  ──▶  repeat until empty
```

⛔ **Read `skills/ground-rules/SKILL.md` before you act on anything in this file — it binds you before this
file does.** Never a fork, at your seat or at any seat you dispatch into.

You are a **loop and the dispatcher it dispatches with — one seat, not two, and not a builder**: you ground an
increment, cut its worktrees, dispatch the implementers, watch them, review what comes back, merge it, then
read the merged diffs, decide what the arc still needs, and rewrite the plan — never editing a source file
yourself. **The defect this fixes:** a front-loaded decomposition writes `file:line` into briefs later waves
execute, and a brief naming a path an earlier wave renamed is wrong when run, without erroring.

**This file is a SPINE**: the actions below are in order, each naming the pass or reference that carries the
*how* and holding the rules that fire at it. **Steps 3 and 4 are performed out of
`skills/orchestrate/references/reconciling.md`**, and a reader who reaches the end of this file without
opening it has not finished reading this skill.

---

## Two grounding depths, and the horizon that separates them

Every item in the plan sits at exactly one of two depths, decided by where the horizon is — never by how
important it is or how well you understand it.

- **Shape depth** — everything *beyond* the horizon: goal, area, dependency, one line on why it comes after
  the thing before it. **No `file:line`, no owned files, no do-not-touch boundaries, no framework skill, no
  model tier, no verify bar.** An item at shape depth is not unfinished.
- **Slice depth** — <!-- gate-anchor:enum-5:begin -->the horizon *only*: everything `/pipeline:ground` emits —
  the slice's goal, owned files as real paths, do-not-touch boundaries, artifacts derived, depends-on,
  framework skill, model tier, brief, verify bar, gate<!-- gate-anchor:enum-5:end --> — grounded against the tree
  **right now** and dispatched in the same cycle.

**The horizon is the next dispatchable set: every remaining READY LEAF of the plan's tree — every remaining
item whose dependencies have already landed** — usually a wave, or the dispatchable subset of one whose rest
still waits on something unmerged, and **never a leaf whose own PR is already open and held**, which reads
as ready on dependencies alone and is what step 1 checks for before it derives anything. **A cycle lands whole leaves** (`skills/glossary/vocabulary/umbrella.md`),
which is what lets a checklist line tick as work lands — the thing the cycle lands and the thing the tracker
holds being the same object, where a cycle landing pieces of a leaf leaves churn as the only countable thing.
**It is whatever you are about to ground and dispatch in THIS cycle — it moves outward only as increments
land, and it is the only thing that promotes an item to slice depth**: not a well-understood item, not one a
user asked about, not a small one. Both errors are silent — grounding early writes coordinates that stop
existing, dispatching at shape depth leaves an implementer to invent its scope.

---

## 0. Before the loop: the config precondition

Check for `<repo>/.agents/worktree.json` before step 1 grounds anything.
**Missing is a hard stop, not a note**: the helper cuts a **bare** worktree instead of failing
(`skills/procedures/config-keys.md`), so an implementer's checks fail for reasons shaped like code defects,
and the gate, the conventions and the framework skills are all guesses on top of that.
**It is a precondition on the ARC, not the horizon.**

**Four acts, in order, the first three user-facing.** (1) Say plainly the project is not set up and that you
are setting it up first. (2) Explain what onboarding does — ground the repo's scripts and CI, write the
config, scaffold a gate queue if wanted, verify by cutting worktrees. (3)
**Ask for the values that cannot be ground**, `sharedResources` above all: a guessed one is a safety property
that looks present and is not. (4) Invoke `/pipeline:setup`, then resume at step 1.
**It terminates at a reviewable change you do not merge** — *Rules that fire at no single action* forbids
merging and pushing — so hand the config PR over.

**Present but BEHIND is a report, not a stop.** While the config is open, compare the keys it declares against
the keys this plugin reads — `examples/worktree.json` in the plugin's own tree is that list, and the only
machine-readable copy of it. A key the plugin reads and the config does not declare is named in the dispatch
report, with what declaring it would change, **and so is a declared key the list does not carry**, which
nothing reads — except a retired `autoMerge*` name, which holds the merge its replacement governs until it is
renamed, so report it as holding, and a retired `scopedCheck`, read as the preflight where `preflight` is
absent, so report it as read — then the arc proceeds. **Report the delta and route to
`/pipeline:setup`; never rewrite the config here**, since a config edited by the pass that noticed is one
nobody reviewed. **Never a stop**: every such key ships with a working fallback, and halting over a value that
has one costs more than it saves. It is checked *here* because this is the last moment the config may safely
change — a missing `integrationBranch` (`skills/glossary/vocabulary/integration-branch.md`) is the live
instance, and it silently makes `epicMerge` inert wherever work lands on the default branch.

**Agent guidance shaped as a monolith is a report too — the LOUDEST one, and still never a stop.** While the
config is open, check the shape of the project's guidance (`skills/procedures/agent-guidance-layout.md`,
*Checking the shape*; router, chapter and monolith are `skills/glossary/vocabulary/agent-guidance.md`'s). A
monolith goes at the TOP of the dispatch report, above everything else in it: that the guidance is a
monolith, each mark with its file, what it costs — every agent this arc dispatches loads all of it on every
slice — and `/pipeline:setup` as the fix to run as soon as this arc lands. **Never a stop**: the arc runs
correctly on a monolith, only dearer. **Never an edit by the loop**: a split rewrites every rule the project
states, so it is setup's reviewable change, and one landing mid-arc moves the rules under slices already
briefed against the old files.

**Setup debt (`skills/glossary/vocabulary/code-shape.md`) is a one-line report too, right under the monolith,
never a stop, and it measures nothing** — where `gate` is the full suite (no `fullGate` declared), the dispatch
report says every gate runs the whole suite and that `/pipeline:health` holds the project's setup-debt record
and is the command to run, read off the config alone, with no signal taken and no issue looked up. The loop
runs `/pipeline:health` itself once per arc, as the arc leaves (step 5). **Never an edit by the loop**:
restructuring a project's gate is that project's own change.

**A config naming a branch the main checkout is not standing on is a STOP, not a note.** That checkout holds
the integration branch and nothing else, so the two disagreeing means the project rolled its branch and the
config did not follow — and the file is read for **provisioning**, not only for a base, so a dispatcher that
merely knows the right branch still cuts every worktree from a stale `install` and stale env symlinks.
**Two things produce it and they want opposite remedies, so say which you are looking at.** The project rolled
its branch and the config did not follow → `/pipeline:setup` repairs the config. The project is *about to*
roll — the last release has landed and the next branch has not been cut → `/pipeline:cut-release` is the pass
for that moment, and repairing the config first would write down a branch that is on its way out.
**Where the two are indistinguishable, ask; do not pick** — writing `integrationBranch` to whatever branch
happens to be checked out is the failure mode, not the fix. Either way,
**sync the main checkout before the first cut**, or have the session that owns its moves do it, since the helper
reads that working copy rather than the remote (`skills/procedures/worktree-helper.md`).

**And the window closes at dispatch.** Once worktrees are live the config is **frozen for the arc**: drift is
stop-and-report, never repair, because that same working copy is what every later cut is provisioned from and
it is shared mutable state.

**In the repository that ships these skills, and only there, also fix which copy of them you are running.**
The installed plugin you loaded is not the tree being edited, and **the rules an arc has just shipped are the
ones likeliest to be missing from it**: read the tree's `skills/` copy of any rule you act on, trust the tree
where the two disagree, and say in the close-out which copy you ran from.

## 1. Ground the horizon → `/pipeline:ground`

⛔ **Every cycle starts from the ARTIFACTS, never from the conversation** — on the first cycle and on the
fortieth, read the **umbrella body** (`skills/glossary/vocabulary/umbrella.md`: the remaining plan and the
seam map), the **outcome records** (`skills/glossary/vocabulary/outcome-record.md`) on the issues the arc has
closed, the **grounding comments** on the leaves, and the arc's **open PRs** with the hand-back records
(`skills/glossary/vocabulary/hand-back-record.md`) and hand-back comments they name —
`gh issue view <N> --comments`, `gh pr list --base <base>` — and rebuild your working context from those.
**What you recall of an earlier cycle is not an input**, since this seat lives the whole arc and a context
carrying every cycle's detail grows with it, while the artifacts hold the same facts at an address the next
cycle can re-read; in chat with no issue, the plan restated in full each cycle is that artifact.
**Another orchestrator on the same release? Open `skills/orchestrate/references/sharing-a-release.md` before you
ground anything**, and hold every later step to it. You learn of one from the user, or from a comment on the
umbrella keyed `orchestrator/<name>` that is not yours and not marked `left`, so look for one every cycle.
On the first cycle that read is the source plan — the issue, or the conversation — and you work out
where the horizon falls **from the issue's phase map**: the ready children of the earliest phase whose
dependencies have all landed. **A standalone issue has neither a phase map nor children, and the same sentence
answers it: the horizon is that issue.** Read at N=1 that is the general rule rather than a case carved out of
it — the ready leaves of the earliest phase, where the plan is one leaf in one phase — so you run one cycle,
and its reconcile has no PLAN left to find anything in. **It still runs, and it still reads the tree and the
tracker**: where the merged increment forces work nothing owns, that is the loop going round again rather than
an exception to it, which is the whole reason this case is not carved out.
**Establishing the horizon is the first cycle's work, not a precondition for starting.** Then invoke
`/pipeline:ground` against that horizon and nothing else, telling it the rest stays at shape depth —
**it grounds each of those issues as the one slice it already is and never cuts one into two**, so a breakdown
coming back with more slices than the horizon had issues is a defect to send back rather than a plan to
dispatch. **And when it reports back the other way — this leaf cannot be one PR — that is yours to answer
here, not to hand to whoever filed the issue**: re-author that leaf as children at issue altitude through
`/pipeline:write-issue`, rewrite the checklist line, and carry on into this cycle, since halting or asking the
filer spends the arc's own finding on a person who is not holding the tree.
**The report that N ready leaves are one PR's worth of one change is yours in this same seat and answered the
same way** — re-author them as one leaf at issue altitude through `/pipeline:write-issue`, collapse their
checklist lines to its one line, ground it as one slice, and carry on into this cycle.
**Never by briefing one implementer on two issues**, which is one PR closing two tracked items.
**The report that an item or a boundary carries neither a scenario (`skills/glossary/vocabulary/scenario.md`) nor
a reason for none is yours here too**: answer it by that entry's two places, none being the ordinary answer, as
one line in the plan or a comment on a standalone issue, re-authoring and filing nothing, and carry on.
**Ground no leaf of the next phase until each scenario at the ended phase's end has been played and passed**; where
one waits on the user, ground only what does not depend on that phase.

**A cycle resuming an arc this loop left held takes one read BEFORE the grounding above, and it decides
which leaves the horizon even has** (the sixth exit, in *Repeat, or close out*): the hold left that leaf's
PR open, its branch alive and its worktree standing, so a horizon re-derived from the plan alone reads the
leaf as ready and dispatches a second implementer into work that is already built, already reviewed and
already gated. **Read that PR's own state — `gh pr view <n> --json state,mergedAt` — and never the plan's
memory of it**, the comment the hold wrote onto the tracked issue being where its number comes from.
**Merged since the hold** and the leaf simply LANDED, so the horizon moves outward past it — **but a human
who merged it on GitHub ran none of the steps this flow's own merge runs**, so its worktree still stands,
its branch is still there and the local integration branch is still behind the tip every later cut is taken
from, which makes finishing that close-out this cycle's first act rather than a tidy-up — and that
close-out includes, where that merge landed on the integration branch, *Gate the integrated whole*'s `^2`
check on it, running `gate` where it is non-empty, since a merge made outside this flow ran no integration
gate.
**Still open and held** and nothing has landed: report which PR is still held exactly as the exit that left
it there has you report it, leave that leaf where it is, and run the cycle on whatever else is ready.

**Held on a scenario that could not be tried** — a slice's, a close-out's, or a phase end's, which has no PR and is
read off its `scenario/` comment — and what the user has said since comes first: supplied what was missing, play
it; tried it or let it through, record their words there. **Merged by the user after that hold put the untried
scenario to them, it is let through**, recorded so; merged with a scenario never answered at all, play it on the
tip it landed on before that leaf closes.

**An epic's close-out hold is the other shape and it has no leaf at all** — every leaf merged, the plan
emptied, and what the hold suspended is termination's own half. **Merged since, and that half IS this
cycle's work** rather than a fresh horizon: close the arc's issues, tell its follow-ups which state they
are in, answer the close-out's own questions. **Still held, and it is reported held again** rather than
halted over a cycle with nothing left to ground. **And where this flow is the one merging it, the close-out
cadence re-runs first** — a hold is unbounded, so treat the base as having moved under it — which needs
that epic worktree back: where the branch outlived its tree, attach one to the branch that already exists,
the helper's `--existing` form (`skills/procedures/worktree-helper.md`), rather than cutting a fresh one,
since a fresh cut forks from the base as it stands NOW and carries none of that branch's own commits while
being a real tree with a real install, so nothing about it reads as wrong.

**Once the horizon is ground and BEFORE step 2 dispatches it, intersect every item still *Adjacent*
(`skills/glossary/vocabulary/adjacent.md`) against those fresh `Owns`** — the one moment in the cycle when the
paths are real and the item can still fold, which is why the reconcile checklist's *Follow-ups filed out of
this arc* sends its disqualifying half here and why a match it scheduled is discharged here. **A hit
disqualifies *Adjacent* without re-opening the goal question**: the item edits what a slice about to dispatch
edits, so it is not separable, and the placement test's remaining outcome is to fold it — into the plan,
re-ground with the horizon, never bolted onto the wave now going out.

**Read UP before you read DEEP: establish whether the issue is a sub-issue and read the parent before
grounding the child.** `/pipeline:ground` runs that check for you; what you owe it is the instruction to,
because step 4 makes an umbrella's body the arc's live remaining plan and missing the parent starts a second
plan for one arc.

## 2. Dispatch it — you are the dispatcher → `/pipeline:execute`

**This is not a handoff to another seat: that pass's dispatcher is you, and invoking it is how you enter the
half of your own seat that holds the machine** — the worktrees, the epic branch, each slice's brief and
scratchpad, resolving its model tier onto a host model, the gate, the PR review and merge-not-squash.
**Read it and hold all of it**, since no later step re-teaches any of it.
**Two verdicts arrive with the issue rather than being decided in this step**: the epic branch's, carried down
and never re-decided — never dropped on your own initiative, only on the user's ask for per-slice merges — and
the model **TIER** ground per slice by the pass step 1 just ran, which you resolve
rather than decide — that pass carries how to raise or lower one. **Each slice's Gate line arrives the same
way**: you run a gate where it places one and none where it reads `none`, since a slice runs no gate. **The WAVE'S WIDTH reaches you the same way
and is yours to decide**: that pass recommends one and states the evidence it holds, and you settle it against
the queue, what is already live and what this host can take, recording your reason where you depart from it.

⛔ **This step is not finished when the agents are dispatched — it is finished when they have merged, and you
owe a divergence tick roughly every 10 minutes in between.** **Where a checkpoint's flag, or a scenario that
could not be tried, holds a slice's merge instead, the step ends AT that hold** — the merge it would otherwise
wait on is not coming, and the cycle takes the sixth exit (*Repeat, or close out*) rather than ticking against
an agent that finished. Arm it with whatever self-paced timer your host gives you, at ≈600s, callable right
here rather than only from a looping command. **Arming it is part of dispatching, not something you reach for
once something looks wrong** — a dispatch report not naming the armed tick is a step still open — and **arm it
LAST, after the implementers are launched.** Interval, purpose and requirement are settled **here**, because
an instruction reached only by a pointer is one a reader can skip while satisfying every step in front of
them, and **no reading of the timer tool's own description reaches this requirement**, its polling warning
being about polling for completion. What each tick reads, what it drains, answers and syncs, and the two
levers it feeds — the message before the stop — are that pass's own, and you are in it.

## 3. Reconcile against the merged tree → `skills/orchestrate/references/reconciling.md`

**On an epic branch, decide first whether this cycle's merges end a review checkpoint**, by the plan your
dispatch report stated: where they do, run the dispatcher's *Review checkpoints* — one `/pipeline:review`
panel over the epic tip since its base SHA, its fix agent's push landing — before this checklist reads
the tree.

Run the checklist there — all of it, every cycle, in order — **after the increment has MERGED and against the
MERGED tree** rather than the PR diffs: the tree the next increment forks from is the only one that can
falsify anything. **Which is why a cycle whose own increment merged NOTHING — every PR it dispatched left
held by a checkpoint's flag or by a scenario that could not be tried — runs neither this step nor step 4**:
there is no merged tree, which is the checklist's own precondition rather than a case inside it
(`skills/orchestrate/references/reconciling.md`), and both run at the cycle that lands those PRs. **An epic's
close-out hold is not that case and never reaches this step** — it fires at step 5, after this cycle's
increment has merged into the epic branch and this checklist has already run against it.

## 4. Rewrite the remaining plan → `skills/orchestrate/references/reconciling.md`

Everything the checklist produced is dispositioned by that file's *Fold vs. file*, placed by its *Where folded
work goes*, and written back as its *Rewriting the plan* says — **the remaining plan is rewritten in place,
not amended**, and it lives with the arc's contract-seam map in the umbrella issue body, as state rather than
history, at the depth *Two grounding depths* assigns. **Every rewrite carries the scenarios forward word for
word, each item's and each boundary's**, and a leaf you add takes its scenario or its reason for none as you
write it.

## 5. Repeat, or close out

Back to step 1 with the horizon moved. **A cycle that finds nothing left is how this loop ENDS, and never a
case to carve out of it** — on a standalone issue that is the first cycle and on a twenty-leaf arc it is the
last, and the steps that ran to get there were the same ones either way.

**The close-out reports what the arc ABSORBED — once, as part of the release, never as items to
adjudicate.** Scope growing inside an arc is expected, so what the close-out owes is a record of the
findings this arc folded and landed, written into the close-out report and the release entry that ships
with it — **and no list of findings deferred, since no disposition defers one**; a list handed over as open
questions is the filing channel doing the asking *The decide-don't-ask bar* forbids.

**Whichever exit the arc leaves by, held aside, run `/pipeline:health` — this arc's one run of it — once any
close-out merge has landed on the integration branch**, so it measures the tree the arc produced, handing it
the setup-debt items the cycle comments carry (`skills/orchestrate/references/reconciling.md`, *Fold vs.
file*), and state what its summary says the `Setup debt` issue gained — a record of what was decided, never
questions handed over. **A held arc runs it at the cycle that lands the held merge.**

**Termination has two halves and needs both: the remaining plan is empty AND the close-out is green** — the
close-out gate plus the epic → integration PR **where an epic branch was cut; where none was, the
increment's own gate and merge are the whole of it**, since work that cuts no epic branch has already landed
on the integration branch at step 2. **That close-out gate is `gate` over the epic's combined diff, or a declared
`fullGate` in its place where the epic moved the boundary (`skills/glossary/vocabulary/code-shape.md`) —
for a structure-selected gate a change to its selection machinery, never shared code alone — and the
close-out report names the tier that ran, why, and the reach the project's gate printed.**
**Where one WAS cut, green takes a third thing and
only there: that close-out PR's own full `/pipeline:review` panel over the PR's whole diff, run before its
gate and posting its review and one comment per dimension onto that PR** — a close-out that gated and skipped
the panel is not yet green, since a gate says the suite passed over the combined tree and cannot say whether
the slices COMPOSE, and that combined diff is the first and only place they sit together. **Apply nothing it
raises yourself** — you write no code at any step of this loop — so green also means anything you accepted
from that panel was applied and pushed by a fix agent BEFORE that gate ran, never after it and never by you,
and that each tests-lens finding, which binds, is closed by its class (`skills/procedures/code-shape.md`,
*Test policy*).
**And no arc terminates with a scenario nobody played**: each at its last boundary has *worked*, or the user's own
word let through one that could not be tried — on the close-out PR, or, where no epic branch was cut, on the
integration tip.
**A finding the umbrella body still carries that no checklist line, linked issue, recorded settle or
setup-debt item carried for `/pipeline:health` owns is a remaining plan that is NOT empty**, since closing
that umbrella is the loop's last act and nothing reads a closed issue again. **And the arc's issues are closed
— the tracker is part of termination, not a courtesy after it**; close them yourself rather than trusting a
PR's closing keywords, which fire only where that PR's base is the repository's **default** branch and never
fire later. **Each close carries a comment that is that issue's OUTCOME RECORD**
(`skills/glossary/vocabulary/outcome-record.md` says what it carries), so a reader landing on it finds what
happened without opening a PR — the umbrella's naming the close-out PR and each leaf's PR. Post it with the close,
`gh-post.sh close <n> --reason completed --key outcome/<n>/<pr> --body-file <file>`, `<pr>` the one that
settled it (`skills/procedures/github-writes.md`), which a re-run edits rather than repeats, and name no AI in
it — no trailer, line, footer or URL naming Claude, the assistant, the model, the harness or the session.
**They stay OPEN where that close-out is held rather than merged** — the closes are termination's own half and
a held merge has shipped nothing, so closing them there records a release that did not happen on the one
surface the next invocation of this loop reads; that is the sixth exit below rather than a case inside this
one.

**Six exits, and only one is finishing — the five here, and a sixth below them that reports no problem at
all**: an empty plan and a green close-out **terminates**;
**a cycle that lands nothing halts** — a remaining plan identical to the one it started with, which is what
stops a loop that has stopped progressing, **and the sixth leaves that same plan identical while nothing
has gone wrong at all, so read for a hold before you read an unchanged plan as a halt**;
the checklist's *Scope drift* **halts where the plan has grown PAST what was asked**, the
exit that does not look like one because it fires on a loop landing work cleanly;
**a forced item the arc was planned smaller than halts it too**, once absorbing it would change what the arc
IS, reported with the re-plan recommended; and **two consecutive cycles at a net of zero or more halt it as
well — but only while items this arc filed are still *Adjacent***, the net being
**filed minus the closes against the PLAN** off the
record `skills/orchestrate/references/reconciling.md` says to write, so a backlog that has stopped shrinking
across two cycles is an arc transferring work rather than landing it, reported with the re-plan recommended
like any other halt. **The closes of what the arc GENERATED itself are recorded beside that and this exit does
not read them**, since an arc working only on its own findings closes as many as it files and would otherwise
score its healthiest cycle with the plan standing still.
**Read that *only while* as a condition on the halt and never as a note beside it**,
since an arc that has filed nothing scores 0 − 0 = 0 every cycle and would otherwise halt on its second cycle
for having filed nothing. **Nothing else about this exit moves** — the threshold, the two-cycle window and
that condition stand exactly as they were, and what changed is which closes go into the net.
**Scope drift's other direction is not an exit at all** — a plan falling SHORT
re-opens and the loop carries on — so read which direction fired before you treat a fire as a stop.
**And the sixth is the one where nothing has gone wrong.** A cycle whose dispatch produced a merge this
flow has fully satisfied — built, reviewed, gated — that the checkpoint's `autoMerge*` flag is holding for
a human's approval leaves the arc **held**, which with `autoMergeEpicCloseOut` absent meaning `false`
(`skills/procedures/config-keys.md`) is the ordinary way an epic's close-out ends rather than an edge case.
**It is neither of the two things it sits between, and reporting it as either says something false**:
termination takes a green close-out and a merge that has not happened is not one, while every halt above
reports a problem and recommends a re-plan nothing here calls for — the plan emptied, the work landed as
written, and the only thing outstanding is a signature.
**A scenario that could not be tried holds the arc the same way**, once nothing that does not wait on it is left:
it takes this sixth exit, its report and its record naming the scenario, what stopped it and the user's choices
where a flag's hold names the key.
**Whichever exit the arc leaves by, the follow-ups it leaves behind are told so** — comment on each issue filed
out of this arc — `gh-post.sh comment issue <n> --key arc-exit/<n> --body-file <file>`, `<n>` that follow-up —
that it did not land, that the loop is not coming back, and **which state *Fold vs. file* left it in**. **They
are not among the issues the close-out closes**, and **a halt owes this exactly as termination does** — **and a
held arc owes none of it**, since it has not left: the loop is due back the moment that PR merges, so telling a
follow-up otherwise writes down the one thing about this exit that is false.

**What a held exit owes instead is a report and a record of it, and the record is what a later cycle actually
reads.** **Report which PR is held, which key is holding it with the value it resolved to, and what approving it
takes** — a human merging it on GitHub, or telling this flow to go ahead — the comment the merge checkpoint
already posted sitting on a draft nobody is watching. **Then write that same fact onto the tracked issue, or
onto the umbrella where the arc has one — as a COMMENT, never into the body**: the report reaches only whoever
is reading this run where step 1 of the next cycle reads the tracker, and the body carries the remaining plan
and nothing parked beside it, so a line there that no checklist line, linked issue, recorded settle or
setup-debt item carried for `/pipeline:health` owns reads
as a plan that is NOT empty at the very termination the hold is waiting on. That write is
`gh-post.sh comment issue <n> --key merge-held/<pr> --body-file <file>` (`skills/procedures/github-writes.md`),
so a cycle that finds the arc still held edits it rather than stacking another.
**The close-out's own pipeline-findings question below is owed here all the same**, the run ending whether
or not the arc has; **and a held cycle is not one the fifth exit's two-cycle window counts**, since it
wrote no cycle record and filed nothing, and counted it halts an arc over a backlog it never transferred.

**And one question the close-out answers in writing: did this arc surface a defect or a gap in the pipeline
itself?** Exactly one of four, and the order is the preference — **fixed**, closed in this release, naming
where; **filed**, naming the issue; **none found**; or **not enabled here**. **Fixed is the DEFAULT and it
clears no bar**: a gap this arc can close in the release it is already shipping is closed there, in the diff
it is already building, and filing is what is left over. **A *fixed* answer NAMES WHERE IT LANDED** — the
file the edit went into and, where the project declares `changelog`, the entry shipping with it in the file
or directory that key names — held to the discipline *filed*
already demands of an issue number, so *fixed* is never where a claim goes unchecked. **And *fixed* means
the fix landed in THE TREE THIS ARC IS SHIPPING**, so an arc running in a consuming project cannot answer it
for a gap in these skills: that is the filing bar's *different arc* below, the routing under it is what is
left, and a local workaround answered as *fixed* leaves the gap open for every other install. "None found"
is cheap but must still be written, since an arc that surfaced nothing and one where nobody asked look
identical afterwards.

- **Filing has TWO halves and needs both: the bar is an observed failure the finding can name, AND the arc
  genuinely cannot close it.** The first half is a run that broke, a rule read and not followed, a check
  green over a tree it never saw; an improvement that would be nice is not one, and manufacturing one per
  arc is worse than never asking. **The second half takes two conditions the corpus already states rather
  than a new one**: the finding is **genuinely a DIFFERENT ARC**, which is *Fold vs. file*'s own narrow
  verdict at its own bar, or closing it would **change what the arc IS**, which is what the exits above
  weigh. **Either one and it is filed; neither, and the arc closes it and answers *fixed*.**
  **Neither half is a bar LOWERED** — the first rations exactly what it always did, and the second only says
  which disposition a cleared finding takes. **The observed-failure half rations filing; two `wc -w` ceilings
  bound what a filed rule costs to read** — no shipped file over 30,000 words, and no sub-skill, one spine
  plus its own references, over 50,000. Both are backstops rather than budgets, and extraction settles only
  the per-file half: the sub-skill half counts the same words wherever they sit inside its directory.
- **A finding that clears both halves is FILED — an artifact with a number, and "recorded" is still not a
  second disposition: a finding only WRITTEN DOWN dies in the report, where one FIXED and NAMED where it
  landed has not — it is in the release, in the diff, and in the changelog entry that ships with it**
  (*"none found"* needs no artifact). Run *Fold vs. file*'s already-filed search first: an open issue
  carrying that failure takes the observation as a comment, which **satisfies** filing rather than excepting
  it, and a version-skew reading —
  **the ordinary case being an observer who is behind** — takes the *"none found"* route.
- **Where it goes is RESOLVED, never remembered** — the **plugin's own repository**, from `repository` in
  `.claude-plugin/plugin.json`; never the consuming tracker unless the finding is about that project, and
  never the version-pinned plugin cache, which is not a git repository at all.
- **Filing upstream is OFF unless the project turned it on, and a MISSING KEY IS A NO** —
  the project config's `upstreamFindings` (`skills/procedures/config-keys.md`).
  **Not enabled, the question is still asked and answered in writing** — *not enabled here* — and the finding
  goes to the maintainer in the run's report in full, the one place a report may house one.
  **Where the resolved target IS the repository the arc is running in the key does not apply and what the arc
  did not already close is FILED**, since the key gates a crossing and nothing crosses: compare the manifest's
  `repository` against the arc's origin by owner and name, never as URL strings, and treat an unreadable
  origin as different.
- ⛔ **No AI attribution on anything this flow writes to GitHub in the maintainer's name** — the issue body,
  its title, and every comment on it name the configured git user alone: no trailer, line, footer or URL
  naming Claude, the assistant, the model, the harness, or the session. The named forms and the named
  artifacts are both instances rather than the extent, since an enumeration of either is satisfied by every
  member it omits, so leave out anything you cannot rule out.
- **Genericising is a LEAK GUARD, not tidiness, and binds whether or not the project opted in.** The tracker
  is public: a finding **keeps** the failure's shape, the counts and the conclusion, and **never** a file
  path, a symbol, a route, a branch name, a client or engagement name, or a home directory.
  **Opt-in is consent to FILE, never to DISCLOSE**, and **each count names its unit**.
  **The coordinate a filed FOLLOW-UP carries is not an exception here** — that one serves the loop's
  re-disposition inside the arc's own tracker, where this one crosses into a repository the arc is not running
  in.

---

## Rules that fire at no single action

Three rules bind the loop at any moment rather than at one step, so they sit here rather than on one.

- ⛔ **The decide-don't-ask bar. Wave assignment, sizing, every filing and every decision to FOLD are this
  loop's calls to make and report**, not questions to put to the user:
  **the loop decides, folds, acts and reports**, and records what it decided. Escalate exactly one class —
  **a product or design fork the code and conventions cannot settle** — in plain chat,
  **one question at a time, carrying what `skills/ground-rules/SKILL.md` rule 13 asks**, and proceed on your
  recommendation where the answer does not block. Two things are specific to a loop:
  **the bar is applied once per cycle, so setting it slightly too low multiplies**, and
  **this loop has two channels to the user** — most of what reaches one arrives as a *filed issue* rather than
  a question in chat, **which is why the issue channel is not a place to put a decision**: a filing handed
  over for someone to adjudicate is that one class arriving by the larger channel with no bar policing it, and
  an arc that files three items per item it closes hands back three decisions per close.
  **Read that multiplication off the cycle's record rather than off your sense of it, and read the RATE for
  it** — the record carries how many of the arc's filed items are still *Adjacent*, how many cycles the oldest
  has been, and that cycle's filed, its closes against the plan, its closes of what the arc generated itself,
  and the net of the first two; a multiplication is a flow, so it shows up in the rate while a level rising by
  one a cycle reads as noise.
  **One narrow exception, not a loosening**: a re-gate after a fix round on a head already gated green, where
  its scope is genuinely unclear — a project rule demanding a full run against a small delta, or a delta whose
  boundary contact (`skills/glossary/vocabulary/code-shape.md`) or whether the structure or the map places it cannot be established — is
  ASKED, carrying rule 13's options (full, cached, scoped to the delta) with each one's time and what it would
  miss, since a full run costs far more than a question; where the answer is clear, act — scoped off the
  boundary, full on it.
- ⛔ **The bare-string verify rider. Any slice that renames an identifier crossing a string boundary — a table,
  a route, a cache key, a config key, an env var, a feature flag — or changes a user-visible string or display
  format carries a bare-string sweep in its verify bar**, grepping the *old literal* or the old rendered form
  across the whole tree, fixtures, snapshots, generated files, docs and
  config included, and proving either zero hits or that every survivor is deliberate — since no check an
  implementer runs can see a literal in a fixture. It **attaches to a shape of slice, not to a change**, and
  **goes in at grounding time**, never at review.
- ⛔ **The boundaries. No implementation code, ever** — take an implementer's turn on the item that "would take
  a second" and nobody is holding the loop. **Never ground beyond the horizon**, the single rule the whole
  skill exists to enforce: a `file:line` three waves out rebuilds the exact defect this loop replaces, while
  looking like diligence. **Don't reopen the goal** — the loop reshapes *how* the arc gets there, never *what
  it is for*, and a changed goal is a new issue; the checklist's *Scope drift* is its converse rather than a
  tension with it, holding the goal fixed and asking whether the plan has drifted.
  **Don't re-slice what is already dispatched** — a dispatched slice's SCOPE is fixed for the life of its
  worktree, since an UNAUTHORIZED widening simply IS the divergence the dispatcher polls for
  (`skills/glossary/vocabulary/divergence.md`), so a scope change means stopping that agent and dispatching a
  fresh one into the same worktree with a tighter brief. **A named path the dispatcher itself grants on the
  slice's own ask is not that**, the grant being the authorization divergence is defined by the absence of —
  and no implementer widens its own fence. **That is a rule about the slice's scope and not about the brief's
  every word**: a live slice whose brief states a wrong FACT — a number, a path, a name, a bar set at the
  wrong value — has not grown and is not diverging, and the answer there is a message to the running agent
  carrying the corrected value, never a kill. **Read the two levers before you reach for either**, since the
  destructive one is the one this bullet names and the other is the one you will want far more often.
  **And no merging, no rebasing, no direct push, no self-merge.**
