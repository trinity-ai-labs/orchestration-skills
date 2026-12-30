## The mental model

**An arc is a loop, not a plan you write once — and it is one loop whether it holds one ready leaf or
twenty.** `/pipeline:orchestrate` grounds only the **horizon** — the next dispatchable increment, meaning
every remaining item whose dependencies have already landed, and never a leaf whose own PR is already open
and **held**, which reads as ready on dependencies alone — dispatches it, then **reconciles** everything
still outstanding against the tree that increment actually produced, rewrites what remains, and goes round
again until the plan is empty and the close-out is green. **Or until it is held**: where the checkpoint's
key holds that close-out merge — which, with `autoMergeEpicCloseOut` defaulting to `false`, is how an ordinary
epic's arc ends — the plan is empty, the work is done and the close-out is simply not green yet, so the loop
reports which PR is waiting on you and stops there rather than halting over it. Merge it, or say go ahead,
and the same command picks the arc up where it left off. A scenario that could not be tried holds it the same
way.

**A scenario is how work is tried as well as read.** It says where a person starts, what they do and what they
see at the end, in the product's terms. `/pipeline:write-issue` writes one only for a slice or a boundary that
earns it, every later pass carries it word for word, and the implementer builds knowing it. Once the code is
final, a fresh agent that did not build it plays it against a release build and answers *worked*, *did not
work* or *could not be tried*; a phase's are passed before the next phase is ground, and nothing passes with one
nobody played unless you let it through
([`playing-a-scenario.md`](../skills/execute/references/playing-a-scenario.md)).

**The plan those items sit in is a two-level tree of tasks — an umbrella and its sub-issues, the children
being leaves — and it is cut once, when the issues are authored.** `/pipeline:write-issue` is the pass that
decides how many children there are and what each one is; every pass after it walks to the ready leaves and
grounds them, adding no level and no leaf the plan does not already hold. **It sizes each child by the layers
its Surface spans as well as by its goal** — a layer being a piece that reviews differently from its
neighbours: an execution path, an HTTP route, an agent tool, prompts or skills, a UI, a component other
consumers share — so a child spanning three or more is split along those seams unless its body says why they
cannot land apart, a goal that reads as one behaviour being no proof that it is one PR.
**One sub-issue is one slice is one worktree is one PR**, as a constraint rather than a default, and the
horizon is the set of ready leaves. That is what lets a cycle tick a checklist line as it runs: the thing a
cycle lands and the thing the tracker holds are the same object, where a cycle landing pieces of an issue
moves real work while the board stands still and leaves churn as the only countable thing. An issue grounding
shows cannot be one PR is reported back to the plan as a defect in how it was filed — the umbrella gains
another child, authored at the altitude issues are authored at — and never re-cut by the pass that found it. N
ready leaves grounding shows are one PR's worth of one change go back the same way, the leaves re-authored as
one at the altitude issues are authored at rather than merged by the pass that found them, since one slice
spanning two tracked items breaks that same identity from the other side — one artifact ticks both lines, so
neither item's `Verify` was ever scored on its own and the board cannot say what was reviewed. That is the
whole loop, and it is why an arc is one command rather than a schedule you maintain.
**A standalone issue runs that same loop once** — the horizon is the issue itself, `/pipeline:ground` grounds
it, `/pipeline:execute` ships it, and the reconcile that follows finds no remainder. Nothing is skipped and
nothing is carved out: it is the loop read at one leaf.

Every item in the plan therefore sits at one of **two grounding depths**, decided by where the horizon is and
by nothing else:

| Depth | Applies to | Carries |
|---|---|---|
| **Slice depth** | the horizon, and only the horizon | <!-- gate-anchor:enum-6:begin -->The slice's goal, owned files as real paths, do-not-touch boundaries, the artifacts the slice derives, depends-on, the framework skill to open with, the model tier, the brief, the verify bar, the gate<!-- gate-anchor:enum-6:end --> — grounded against the tree as it stands *right now* and dispatched in the same cycle. Where a query produced the owned list, the count that query returned **unfiltered** rides beside it, and the two file lists are then read asymmetrically: the owned list is a **floor** on what the change must reach, the boundaries a **ceiling** on what it may edit — a ceiling the slice may always ask to have raised and only the dispatcher may raise, for a named path, on the record. And a path belongs to **at most one slice of a wave**: two slices needing one file are one slice or two waves, never a noted collision, since nothing downstream compares two owned lists and each passes alone. **The model tier is DECIDED at this depth**, by the seat that just read the code, with one line of why — the dispatcher resolves it onto a host model, may raise it on what the grounding could not see with its reason beside it and nobody's permission, and may lower it only with a written reason in the brief — and the brief it writes also **recommends** whether the slice warrants a review pass, on the same reading, which the dispatcher may override with a reason of its own: a recommendation rather than an eleventh field, since the seat that priced that fan-out as a wave's dominant term is the one that had the slice's real files in front of it |
| **Shape depth** | everything beyond it | Goal, area, what it waits on, one line on why it comes after the thing before it, and the plan's scenario where it gave one — and **no `file:line`, no owned files, no boundaries, no model tier, no verify bar** |

Reaching the horizon is the only thing that promotes an item from one depth to the other — not a
well-understood item, not a small one, not one you were asked about. Both mistakes are silent. A coordinate
grounded three waves early names a path an intervening wave has since moved: nothing errors, the brief still
reads well, and the implementer opens a tree where the target is not there, finds the nearest plausible thing,
and builds against that. An item dispatched at shape depth has no owned-file list and no boundary, so the
implementer invents its own scope and the first anyone hears of it is a PR in a sibling slice's core files.

**Each cycle starts from the artifacts, never from the conversation** — the umbrella body, the outcome records
on the issues the arc has already closed, the grounding comments on the leaves, and the open PRs with the
hand-back records and comments they name — because the orchestrator lives the whole arc, and a context carrying
every cycle's detail grows with it while those artifacts hold the same facts at an address the next cycle can
re-read. What it recalls of an earlier cycle is not an input.

**Two orchestrators can work toward one release, on one machine or two.** Each writes what it has in one comment of
its own on the umbrella and reads the other's before it takes anything, so its horizon leaves out what the other
has. They share one epic branch, which one of them at a time holds to join finished pieces, and one of the two,
the one you name or else the one already at work, rewrites the umbrella body, runs every gate and closes out
([`sharing-a-release.md`](../skills/orchestrate/references/sharing-a-release.md)).

After every increment merges, the loop re-checks the rest of the plan against the merged tree, down a fixed
checklist — stated once in [`/pipeline:orchestrate`](../skills/orchestrate/SKILL.md) rather than re-derived
each cycle — whose items include coordinates that no longer resolve, renames whose *senses* the plan still
uses the old word for, work the tree now forces that no remaining item owns, and assumptions the increment
falsified. Each thing it finds, it first traces down to why the code is the way it is, and then asks whether
it can reason out an answer itself. **Most of them it settles on the spot**, because the answer is a few greps
away — that is the default, and settling is not the same as growing the increment. What is genuinely left it
folds into a named slice with its own wave when the arc's goal is not true without it (shipping being the
floor of that question rather than the bar, and size deciding only how the work is carried).
**Scope growing inside an arc is expected, so the loop absorbs what it finds rather than handing it back**: it
files only what is genuinely a *different arc* — narrower than separable and narrower than real work worth
doing — as a new linked issue carrying the reasoning and a recommendation with its alternatives rather than a fork, or, where the
tracker already carries that failure, as a comment on the issue that has it. What is neither forced nor a
different arc is folded in too, whatever its size — as a phase of its own where it fits none the plan has —
rather than parked as a line for a later arc, because the umbrella such a line would sit on is closed by the
loop's own last act and nothing reads a closed issue again; nor does it become a number on the board, since
a number bought for work nobody is carrying yet is what turns a run into somebody's inbox. The reason
recorded is the one it earned rather than the goal-completeness reason a forced item is folded on, and an
umbrella body still carrying a finding nothing owns is a plan that is not empty. And the close-out reports
what the arc absorbed once, as part of the release, then runs `/pipeline:health` — once per arc — to record on
your project's one rolling `Setup debt` issue the costly setup problems found on the way, each measured with a
recommendation, as a record of what was decided, never as questions handed to you.
**Either of those names at least one file, symbol or
route**, the comment included, because that is the coordinate the re-test below actually reads and an item
carrying none can only be re-read on its own wording. **What it files, it records a reason for that a later
cycle can actually test** — what the reason was measured against and the instrument that measured it — because
the loop re-disposes everything it filed on every subsequent cycle, and a reason that only characterises the
item re-reads as reasonable forever, so re-asking the same reader holding the same summary returns the same
verdict however wrong it was. What moves such a verdict is a fact rather than a second opinion: the files,
symbols and routes the filed issue names, intersected against the owned files of the work about to be
dispatched, since an item editing what a dispatchable slice edits is not separable however its description
reads. Past the horizon there are no such paths to intersect — that is what shape depth means — so an *area*
match there schedules the re-check for the cycle that item reaches the horizon rather than deciding anything
now. Each cycle's record then carries how many of the arc's filed items are still outstanding, how many cycles
the oldest has been, and that cycle's rate — how many it filed, how many of the PLAN's own items it closed,
how many of its OWN findings it closed, and the net of the first two, which is filed minus plan closes, so a
positive net means the backlog grew against the plan. The two kinds of close are counted apart because an arc
that only ever works on what it found itself closes as many as it files, and added together that arc reads as
its healthiest while the plan stands still. One filing a cycle reads as discipline,
only the age reads as accumulation, and only the rate says which way the pile is moving. It decides wave
assignment, fold-vs-file, sizing and every filing itself — a filing is never put to you as a decision to make
— and asks you only about a product or design fork the code and conventions cannot settle. The one thing it
checks every cycle and never decides itself is whether the remaining plan still answers what you asked for —
every fold can be individually forced and the sum still drift away from the request, so where the plan has
grown past what you asked it halts and reports rather than unfolding work it already called forced, and the
re-scope is yours. It halts on the rate as well: two cycles running at a net of zero or more, with items the
arc filed still outstanding, is an arc transferring backlog rather than landing it, so it stops and reports
with a re-plan recommended — and an arc that has filed nothing is not in that state, since a net of zero out
of nothing filed and nothing closed is no backlog to transfer. The closes that net reads are the plan's; an
arc closing only its own findings does not buy its way out of that halt with them. Falling short is the other
direction and the
loop's own doing rather than yours to re-scope, so that one it fixes itself: whatever the goal is not true
without comes back in.

You **never code directly in the main checkout.** The main checkout holds the **integration branch** (in a
project that releases from one, something like `release/x.x.x`) and nothing else, ever — every other branch,
slice *or* epic, lives in its own worktree under `<home>/<project>/<branch-leaf>` — or, for a repo that
sits inside a polyrepo workspace (`setup-workspace`), under `<home>/<workspace>/<branch-leaf>/<repo>`,
so a task spanning several member repos lands as one directory laid out the way the workspace is. Every helper
resolves both layouts — a teardown that knew only the first would look at a path that never exists for a
workspace member, report the tree already gone, and exit 0. That is the one rule the whole layout follows: the
main checkout is the only shared mutable state here, and a branch parked in it is a branch several sessions can
move under each other. `<home>` is `WORKTREE_HOME`, else `worktreeHome` in the repo's gitignored
`.agents/worktree.overrides.json`, else `worktreeHome` in the machine-wide `~/.agents/worktree.json`, else
`~/.worktrees` — or `%LOCALAPPDATA%\wt` on Windows, where a worktree path ends up carrying a whole dependency
tree (`…/<repo>/node_modules/.pnpm/<pkg>@<version>/…`), and from `~/.worktrees` that routinely runs past
Windows' 260-character `MAX_PATH`, which surfaces as an install failing on some deeply nested filename rather
than on the length. A home on a drive that is not mounted is a refusal, never a directory built on the main
disk. Work → commit → push → PR back
into the integration branch → review → **merge with a real merge commit** → sync the local integration branch →
delete branch + worktree. The sync is left to its owner while another session owns that checkout's moves
(`merge-pr.sh --no-sync`).

**One second level, cut by default for any arc of more than one slice: the epic branch.** **The verdict is
written in the issue** — `/pipeline:write-issue` answers it on the two rules below while it is planning the
arc, unless you have said which it is for that arc, and every pass after carries that answer rather than
deriving one of its own; `/pipeline:execute` owns the branch's lifecycle. What you say covers the arc you said
it for, and the next arc starts from the rules again. Two rules reach for it. A multi-slice epic that is only
correct *as a whole* — a schema swap every consumer must
follow, two halves of one contract — would otherwise leave the integration branch carrying a half-finished
change set for the entire run, with everyone else's worktrees cut from whatever state it happens to be in. And
**any** arc of more than one slice reaches for it by default — unrelated fixes grouped into one release
included, since grouping them is what makes them one arc — even when every intermediate state would ship,
because landing an arc on the shared branch as N separate merges costs something regardless of that: an arc
that turns out wrong is N merges to unpick instead of one to revert, the two halves of a contract seam are far
easier to compare while both are still converging somewhere you control, and where shipped content must move a
version — this repo included — N merges into the branch that releases are N releases for one arc. Two
further costs, a live slice's base moving under its siblings and a shared branch left carrying merged trees no
single gate ever ran, land only when the slices actually run concurrently. Whichever rule fires, an
**epic branch** is cut from the integration branch **into a worktree of its own** —
`setup-worktree.sh <epic-branch> <integration-branch>`, the same command that cuts a slice, one level up, and
one that never touches the main checkout. The epic's slices fork from it and PR into it, its slices run no
`gate` of their own, and it is gated at the boundaries the grounding pass places on each slice's **Gate** line
and as a whole in that worktree once they have all landed — one `gate` over its combined diff, no integration
gate running on the merges before it — and it reaches the integration
branch as one merge at the end — the single boundary where a project may declare `epicMerge` and get a squash
instead ([The hard rules](hard-rules.md#the-hard-rules-the-agent-follows-these-good-to-know) states the rule,
[Per-project config](per-project-config.md#per-project-config) the key). Neither rule is "the integration
branch is busy": the first asks whether a partial state is *broken*, and the second keys on the arc rather
than on other sessions' traffic — separate one-slice arcs run side by side cut nothing. Merging a multi-slice
arc into the integration branch slice by slice is the exception, taken when you ask for it for that arc. It
buys isolation and costs deferred conflicts, so the dispatcher merges the integration branch back into it — in
that same worktree — on the same tick it watches the slices on, mandatory, and the more so now that the second
rule fires on every multi-slice arc. One naming constraint comes with the worktree: the epic branch's **leaf**
(everything
past the last slash) has to be one no slice will reuse, because the leaf is the worktree's directory name and
a second branch resolving to the same path would be handed the epic's own tree instead of a new one.
`setup-worktree` refuses that instead of reporting it as a success — it reads back which branch the tree is
actually on and, where that is not the branch asked for, names both and exits non-zero rather than printing
`READY:`. **Single-slice work never cuts one**, and the flow above is unchanged when there isn't one —
including its docs, which on an epic instead land once at the end: each slice records what its change made
false, a closing docs slice writes those against the final tree with the whole picture in view, and the epic
cannot close while an entry is outstanding — except for what the deferral cannot absorb, which is settled by a
test rather than by a count: **where a checker can tell a reference is stale without reading the sentence
around it, the slice that broke it fixes it in its own PR.** A **structural coordinate** the slice itself
moved is the case every repo has, because a gate that validates path citations reds at its first step, before
the slice's own work is ever evaluated; what else falls on that side moves with what a given repo's own docs
gate actually resolves. And the fix is the whole fix: a fact in that same sentence the slice's own change
moved is corrected along with it, since reverting the reference only hands that gate back what it reds on. One
more thing an epic changes for as long as it lives: every slice PR is based on the epic branch rather than on
the default branch, so GitHub's closing keywords are inert for all of them, and nothing closes an issue but
the dispatcher's own hand-close at each merge — a board that has not moved is not evidence that nothing has
landed. When the epic is the first kind — knowingly red until the last consumer migrates — cutting the branch
is only half the step: a `transient-red/<epic-slug>` marker ref is pushed beside it, because a project's
commit-time tooling cannot read a plan and the ref graph is the only place it can learn the window is open. It
is deleted with the epic branch, which is what closes the window again.

**Where the review approval lives.** Work that carries a scenario is played before its merge, or before its
boundary's gate, and the answer is a comment on the PR. A PR is opened as a **draft** and stays one for its whole life. **Where
your CI runs your `gate` on pull requests, the gate is that CI by default** — the PR's own checks at its head SHA, a record
GitHub holds about the exact pushed commit, and nobody runs `gate` locally for that PR — with the local gate as
the fallback when CI gives no answer and `"gatePreference": "local"` as the opt-out. **Where the gate runs
locally**, it reports its verdict as a **comment** — a pass or the failing tail — so the reading is one
sentence: *a PR is gated iff it carries a gate comment.* The `draft → ready` flip means something different and stronger: a
dispatcher read this diff and is merging it. **And the reasoning behind that flip is written down where it
outlives the conversation that produced it**: each round of the review loop the dispatcher posts the verdict
it has just formed onto the PR as a **review** — event `COMMENT`, findings threaded on the lines they concern,
attributed to the maintainer `gh` is authenticated as — so a PR that took three rounds carries three reviews
in order, the needs-changes ones naming what the next round was dispatched to fix and the satisfied one
sitting immediately ahead of the flip. The event is `COMMENT` because GitHub refuses `APPROVE` and
`REQUEST_CHANGES` on a self-authored PR and every PR in this flow is — which the dispatcher observes rather
than declares, comparing the PR's author against the authenticated account — and because the flip already
carries the approval a second signature would only duplicate.

**A PR can carry a review that predates all of those, and the same event explains it.** Where a slice ran
`/pipeline:review`, that pass reads the PR's own diff once the implementer's draft PR is open and posts its
findings there as a review — the goal verdict, what it applied, what it rejected, what it flagged out of scope
and how it verified — before the dispatcher's
loop has read anything. Same event `COMMENT`, same reason: the PR is self-authored. So two kinds of review
legitimately sit on one PR, and **a reader tells them apart by the hidden key each carries and by content rather
than by author**, since one account writes both: the panel's comes first and is the slice's own report on
itself, written from the seat that wrote the code, and the dispatcher's follow it one per round, each naming
what the next round is dispatched to fix. **Neither is the approval.** The `draft → ready` flip is still the
only thing that means a dispatcher read this diff and is merging it, and a PR arriving with a panel review on it
has been read by nobody but the seat that built it.

**A third artifact can now sit on a PR, and unlike those two it can predate the flip by an arbitrary
amount.** Three config keys — `autoMergeOntoIntegration`, `autoMergeOntoEpic` and `autoMergeEpicCloseOut`,
one per merge checkpoint and each named for the branch its PR targets
([Per-project config](per-project-config.md#per-project-config)) — decide whether the dispatcher merges once
its own pipeline is satisfied or holds and waits for a human to approve. Where a checkpoint's key holds it,
everything up to the merge runs exactly as it always has and the merge alone does not: the dispatcher posts a
plain **comment** saying the pipeline is satisfied and naming the key holding the merge with the value it
resolved to, and the PR stays a **draft**, because the flip and the merge are one atomic step and a PR
left ready but unmerged is precisely the stale-approval state that step exists to prevent. **That comment is
no more an approval than the gate's comment is** — the same distinction, one sentence: it says this flow has
nothing left to do, never that anyone approved the merge. So a PR can sit for minutes or for weeks carrying a
panel review and its dimension comments, a gate comment, a satisfied dispatcher review and this one, still a
draft and still unapproved, until a human merges it on GitHub or tells the assistant to go ahead — and only
then does `merge-pr.sh` flip it, inside the run that merges — one line above `gh pr merge`, or ahead of the
teardown where the draft skipped a check whose workflow starts on `ready_for_review`, so the merge waits on that
CI.

**Beside the panel's review sit plain comments, one per dimension it dispatched**, each carrying that
reviewer's own findings and what the pass did with every one of them — applied, rejected with why, or flagged
out of scope — and the review links them, so one click from the summary reaches a dimension's full report.
They stay on the PR. The issue gets the dispatcher's closing comment instead: an outcome record
([`skills/glossary/vocabulary/outcome-record.md`](../skills/glossary/vocabulary/outcome-record.md) defines it)
naming the
merge commit and the branch it landed on, the verdict, what was rejected or flagged, whether the review pass
ran, was skipped and why, or was left to a review checkpoint, linked, links back to the PR's reviews,
dimension comments and gate comment — or its CI run, under a remote gate — and the arc's other PRs that landed beside it — so a closed issue says
what happened to it without anyone opening the PR. The dispatcher writes that run-or-skip decision into its
own review on the PR as well, so a PR with no panel review on it — or with the tests lens alone — reads as a
recorded decision or as a write that went missing, never as a blank that could be either.

A posted review is a different artifact from the gate's plain comment, which is what keeps the two readable
side by side. `merge-pr.sh` is the only thing that sets it, inside the run that merges — one line above
`gh pr merge`, or ahead of the teardown where the flip starts CI the merge then waits on, putting the flag back
if that CI is not green — so approval can never go stale between the review and the merge — and where that
merge fails it puts the flag straight back
with `gh pr ready <n> --undo`, judging "fails" by the PR's own state rather than by the call's exit, since the
call can hang or error after GitHub has merged, and only where *this* run is what set it, so a PR that arrived
already ready keeps the state it came with rather than being pushed into a draft nobody asked for. The flag
must not survive a merge that failed: a non-draft PR that is not being merged right this second reads,
everywhere else in this flow, as a diff a dispatcher approved. A green gate says the suite passed; it cannot
say the agent solved the right problem. And a grant that lands after a slice's review pass has closed produces
an edit that pass never read, so the dispatcher's own read of the diff is the only reader it gets, and the
slice's hand-back comment flags which edit that is ([The hard rules](hard-rules.md) carry the grant rule). One PR in the flow has no implementer behind it and so no
hand-back to promote: the epic branch's closing PR into the integration branch, which the orchestrator authors
and then merges. It is a draft like every other, because it opens *first* and the integrated close-out check
runs against it — that PR's own CI where the gate runs remote, else enqueued, its verdict commented there,
where the project declares a queue, and run by the dispatcher in the epic's own worktree where it declares
none — green before the **merge**, which is the step
that actually puts the change set on the shared branch, rather than before the open, which puts nothing
anywhere. What stands in for the hand-back there is the epic's panels: **the close-out PR carries a full
`/pipeline:review` panel of its own**, run between its open (where no review checkpoint opened it) and its
gate over the PR's whole diff — every dimension review offers on it, asked of how the slices compose, which no
slice's own diff shows. **Review checkpoints are how the epic is read before then.** On an epic branch the
dispatcher runs a `/pipeline:review` panel over the epic tip after a contract seam lands or about every three
to four merged slices — none mid-epic on an arc of four slices or fewer — rather than a full panel per
slice, and its dispatch report states that plan. **The one reader that stays on a slice of an epic is the tests lens**:
a slice that adds a test runs it alone over its own PR, on every branch type, and its findings bind, each
closing by its class as [`skills/procedures/code-shape.md`](../skills/procedures/code-shape.md)'s *Test
policy* says. A review checkpoint reads the change since the previous one's reviewed
head (the fork point the first time), posts onto the epic's own PR into the integration branch, which opens as
a draft at the first one and stays one until the close-out merge, and sends accepted findings to one fix agent
in the epic worktree, which runs the preflight and the tests by name for what it touched, the close-out
gate reading its delta with the rest of the epic — and, in a project with a gate queue, the next tip audit
catching a test that fix broke without importing it. A slice still gets its own panel for
contract seams, security, auth, money, deleting a person's work, anything that answers calls from the network,
data migration or anything irreversible, or substantial work with no epic branch, where a slice changing a
screen or a command also runs the UI/UX lens, no later review being there to use it. So the close-out
PR ends up carrying the same two artifacts a slice's PR does, the panel's review first and the orchestrator's
own read after it, and neither of them the approval — the `draft → ready` flip is still that. **What does not
carry across is the sentence above about who wrote the panel.** A slice's panel is the seat that wrote the
code reporting on itself, which is why a PR arriving with one has been read by nobody else; the close-out's is
the orchestrator, which wrote none of that code and is reading a combination no slice author ever saw. The
orchestrator applies none of it either — it writes no code at any step — so a fix agent goes into the epic's
own worktree and pushes onto that same PR, before the gate rather than after it.

**And a green CI says nothing about the implementer either**: a remote gate's checks can land on a PR
*before* its hand-back, and the hand-back is the step that says the implementer has stopped working — so the
merge, which tears down the tree that implementer may still be standing in, waits on the hand-back and never
on the verdict.

`/pipeline:execute` is where one increment gets shipped, and it runs in one of
**two roles — decided by how it was entered, not by how the work looks**:

- **Dispatcher** — entered from `/pipeline:orchestrate`'s loop, which invokes it once per cycle to dispatch
  the increment it has just grounded, and from nowhere else: this is the loop's own dispatcher half rather
  than a second seat it hands work to, which is why there is no command you type to reach it. It does **not**
  write code. It makes + verifies a worktree per slice **and a scratchpad per slice, named in the brief**,
  dispatches implementer sub-agents in parallel — **naming each child's model tier in the spawn rather than
  letting it default to whatever the dispatcher itself is running, and resolving rather than re-deciding the
  tier the grounding pass wrote, which it may raise with its reason beside it and lower only with a written
  reason in the brief — and deciding the WAVE'S WIDTH against the width that pass recommended, going narrower
  or wider with its reason recorded, since the queue, what is already live and what the host can take are the
  facts grounding could not see** — reviews each PR by reading the diff, drains the gate queue where the
  project declares one, and merges.
  Unfinished work a slice reports is its move to make — a fix agent, a resume, or a filed and linked follow-up
  folded into the plan. So is a question a *live* slice asks about a fenced file, which it answers on the same
  tick, one of five ways: widen that one named path — or, where the grant's subject is every occurrence of
  something, every path that extent resolves to — and write the grant down where the diff's reviewer will meet
  it, route the correction to the sibling that owns the file, return the verdict that it be filed, stop
  because the slice needs re-cutting, or say that the premise did not hold and name the ground it was checked
  against. That last one is the only answer that carries evidence rather than a routing: the other four each
  say who acts next, and this one says the question dissolved and where it was checked, so a later slice
  meeting the same passage re-runs that ground instead of re-asking the question — which is why it is owed the
  check having actually been done and written down, and why the nearest answer it would otherwise be forced
  into, *the sibling owns it*, is the wrong one rather than the cheap one: it asserts an ownership nobody
  established and leaves the slice recording a not-affected verdict for a reason that is false.
- **Implementer** — entered from a dispatch brief (a dispatcher handed it one slice, the worktree to build it
  in, and a scratchpad of its own), or from you telling it to *build / fix / implement* a specific thing. It
  codes in its worktree, updates the docs its change falsifies — or, on a slice of an epic, records *what* it
  falsified for the docs slice that closes the epic, **plus what it added that no doc describes at all**,
  since a new surface falsifies nothing and would otherwise reach that slice from nobody, each entry naming
  the file, symbol or route it is about or marked `unanchored` — greens the scoped
  check, opens a **draft** PR, and **hands back — it never runs or enqueues the gate and it never merges its own PR**.
  What reaches the dispatcher is a short **hand-back record**, the same few fields from every slice
  ([`skills/glossary/vocabulary/hand-back-record.md`](../skills/glossary/vocabulary/hand-back-record.md) lists
  them), and the detail behind it — a verdict per doc it checked, every question it asked and what came back,
  every grant it acted on, each repair outside its slice — sits in one comment on its own PR keyed
  `handback/<leaf>`, which the record names by URL, so a dispatcher holding every slice's record across a long
  arc holds little and reads the rest where it lives. Every gate is the dispatcher's, at a boundary — a
  boundary PR's CI where the gate runs remote, a ticket raised after it has read the diff where the project
  declares `enqueue`/`drain`, a hand run where it declares neither. Work it finds outside its
  owned files
  it **fixes**, in the PR it already has
  open, each repair in its own commit — it opens no GitHub issue in any circumstance, and neither does any
  reviewer it dispatches — and where a **fence**
  is what stopped it, it **asks** the dispatcher first while both are alive — the default for anything outside
  that fence, sent once with a recommendation and answered by a receipt rather than a reply so the slice keeps
  working; where the answer that comes back is *file it* the dispatcher performs that filing, and where no
  dispatcher is live to answer the finding goes in the hand-back, which is the whole of what that seat has. It
  fixes what it HIT while doing its slice rather than going looking for more, and raises what it cannot fix
  before it pushes, since push is the last moment at which an answer is still an edit in an open tree rather
  than a fix agent sent back into the worktree.
  **What it has read is paced by the step it is at.** Before its first edit it has four files open: the
  execute spine, the ground rules, its card
  ([`skills/execute/references/implementer.md`](../skills/execute/references/implementer.md)) and the
  implementer's half of the project config. Every later step's
  rules arrive at that step, from the reference the spine names there, while each hard stop a step needs
  before it acts stays written on the spine, so it is already in front of the implementer when it gets there.
  How many words that is at each step is a number the gate holds
  ([Adding a skill](adding-a-skill.md#adding-a-skill), check 19).

Dispatched work enters at **`/pipeline:orchestrate`** whatever its size, where working out where the horizon
falls is the loop's first cycle rather than something you have to settle before entering it.
**How big the work is, is settled in the issue** — `/pipeline:write-issue` writes that verdict beside the
phase map, and every pass after it carries the answer rather than deriving one of its own — and what it
decides is how many cycles the loop runs, never which command you type. A standalone issue has neither a phase
map nor children, so the horizon is that issue, the loop runs one cycle, and its reconcile finds nothing
outstanding.

### Why this shape
- **Just-in-time grounding** → `orchestrate` grounds one increment at a time, against the tree that
  increment's implementers will actually open, then re-grounds what remains once it has merged. A plan
  grounded once up front is at its most accurate the moment before any of it runs and decays from there: every
  wave that lands moves coordinates the later waves were written against, and nothing about that decay raises
  an error.
- **Isolated worktrees** → parallel tasks never collide *in the tree*; each has its own checkout, branch and
  `node_modules`. Isolation stops at the filesystem, though: a worktree still shares every resource that lives
  outside it — a database, a Redis instance, a cache directory, a fixed port — so a project whose checks touch
  one declares it in `sharedResources` ([Per-project config](per-project-config.md#per-project-config)), and a
  resource that stays shared is a fan-out this flow has to narrow rather than widen.
  **That key is not the whole remedy for the class, and cannot be**, because it reaches only what the
  project's *checks* touch. What the *agent* writes about its own run — a gate log, a captured exit status,
  intermediate output — goes to a scratchpad that arrives from the harness rather than from the project, so no
  config key names it and siblings dispatched in parallel share one namespace by default. The dispatcher gives
  each slice its own and names it in the brief, the same way it gives each slice a worktree.
- **A PR's own CI as its gate, by default where CI runs `gate` on PRs** → the verdict is bound to the exact pushed
  commit, checked out fresh rather than read off a warm worktree, and held by GitHub rather than written by the
  agent about its own run; Actions queues those runs, so a self-hosted runner on your own machine takes them one
  at a time at no cost, and `/pipeline:setup` recommends standing one up; there the local preflight is optional
  and a job lost to an infrastructure failure is re-run once, never after a test failure.
- **A durable gate queue, where a project declares one** → the dispatcher enqueues each boundary gate, for the
  gates that stay local under a remote gate, once it has read the diff, so a wide fan-out never serializes on a gate lock, nothing
  gates a tree that is about to be rewritten, and a dying agent can't strand committed work — its branch and
  draft PR are pushed before the hand-back either way. The same queue runs a **cold tip audit** each time a
  branch's tip moves: one run of the whole tip with no cache, in a tree of its own, that gives way to every
  real ticket and records nothing when stopped — so it catches what a scoped or cached gate cannot without
  ever holding up a merge, and a red one is narrowed to the merge that caused it.
- **Tests a minority of an arc's time** → a slice pays its preflight and its own tests by name and runs
  no `gate`, with no suite baseline before dispatch; gates run only at boundaries — each wave's end on the epic branch, the
  close-out, and what the grounding pass places
  ([`skills/ground/references/slicing.md`](../skills/ground/references/slicing.md), *Gate*).
- **A partial per-change gate, where a project declares `fullGate`** → every boundary and close-out gate can run
  only what its diff affects, because the full suite runs on a promotion PR — CI choosing it by the PR's
  base — on a maintainer's ask, before a release, on the tip audit, and in place of the close-out `gate` where an epic moved the boundary — for a gate selecting from the
  project's structure only a change to its selection machinery, since it already selects every release unit
  a shared change reaches; for one selecting from a domain map, the map, a shared-spine file or the
  toolchain. A project that declares nothing keeps one full gate everywhere.
- **Merges preserve history** → nothing is replayed or flattened, so a parallel-branch conflict is resolved
  once, at merge time, with both sides still there to read. An epic branch's own collapse back is the one
  place that trade is worth re-opening, because that branch is scaffolding rather than history —
  [The hard rules](hard-rules.md#the-hard-rules-the-agent-follows-these-good-to-know) is where what a project
  may declare there is stated.
