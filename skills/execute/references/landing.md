# Gate the integrated whole — conditional on what the merge actually produced

Reference for `skills/execute/references/dispatcher.md`. **Read it after any merge onto the integration branch
that combined work from more than one slice** — each branch was gated against its own fork point, blind to the
other slices, so the branch that now carries all of them **may** be carrying a tree no gate has ever run.
**A merge into an epic branch takes no integration gate** — a slice's, or the tick's merge of the integration
branch — since the epic's own gates cover its combined diff: **each wave's end, and a slice a Gate line places, gate the
epic tip in the epic worktree** — a PR-less ticket where the project has a queue, by hand where it has none,
neither where an existing CI trigger covers that commit (below), the worktree frozen to slice merges while that ticket is outstanding — and a red is searched among the merges
since the previous gate and fixed on top; the close-out gates last (*The epic branch* → *Mechanics*).
Every merge this check reads makes a real merge commit, so every one has a second parent — with the single
exception the closing-merge paragraph below takes up, an epic → integration merge in a project that declared
`"epicMerge": "squash"`, where there is no `^2` to read and a different instrument answers instead. After each
of the rest:

```
git diff --name-only <merge-commit>^2 <merge-commit>
```

**Non-empty ⇒ the merge produced content no gate has seen**, and the merged result needs ONE `gate` run —
**enqueued** in a project whose runner takes the ticket, and run by hand where there is no queue or the runner
refuses it (*Enqueue it rather than running it*, below) — **on this machine unless an
existing CI trigger already covers that commit** (`skills/procedures/config-keys.md`, `gatePreference`), since
the merged tree has no PR for CI to attach to. Exactly two things cause it: a
**conflict resolution**, whose resolved tree is new content by definition; and a
**sibling branch that merged in between**, where this branch was cut before it and gated without it — the
parallel case the reasoning above is really about.

**Empty ⇒ the merge's tree is byte-identical to the branch tip the gate already ran on**, so re-running
executes the same tree for the same answer. A run that cuts every worktree from the current tip and merges
sequentially without conflicts comes back empty on every merge and needs no dedicated integration gate at all.

**The skip is a check rather than a rule, because it runs both ways.** An unconditional
gate re-executes a tree that was already gated — on a monorepo with a ten-minute gate that is real
cost for zero information. And "the last slice was green, so the branch is green" costs nothing and is wrong the
moment two slices ran in parallel, which is this flow's default dispatch shape.

Two things the empty answer does **not** buy you:

- **It proves the tree was *run*, not that the run was *green*.** A slice can merge on a judged red whose
  failures all predate it (*Reading a gate result*), so a tip can be byte-identical to a tree never observed
  fully green. Skipping needs both halves: the merge added nothing **and** the gate it inherits was an actual
  green.
- **It governs re-running the suite, nothing else.** It says nothing about the merged *code*: a shared hotspot
  still gets its merged region read by hand (*Merging a shared hotspot* above), because the semantic drift
  that section describes is invisible to a green gate and equally invisible to an empty diff.

**Re-derive the merged tip's derived artifacts after every merge that combined slices — into an epic branch
too, where no gate follows, and whether the `^2` diff came back empty or not.** An artifact whose correct
contents are a function of the whole tree rather than of any one branch — a ratchet ledger, a backlog a
checker regenerates, a generated type, an unimported-exports manifest — is the thing no slice's own checks
structurally could have covered: each slice was correct about its own files, and the artifact derives from
all of them. Run the project's own regenerator against the merged tip **in the tree the next paragraph names**
— cut one for this even where no gate follows — and never in the main checkout; commit what it writes where
that tree is the epic worktree, and from a throwaway gate tree send the delta back as a fix instead, since
nothing merges that branch. The breakdown names these per slice in its `Derives` field, so the list arrives
with it rather than being reconstructed here. **Then look for a migration number or a changelog line two
slices both added**, since git can merge both without a conflict.

**Gate the integrated whole in a tree only you write to, and that is never the main checkout** — in either
gate mode, whether you run the gate or a runner does, since the main checkout is the one piece of shared
mutable state in the flow (`skills/procedures/worktree-helper.md`): every session's close-out fast-forwards
it, so nobody can hold it frozen for a gate, and whatever a project keys on the checkout path — a per-tree
test database, a cache, a generated artifact — is shared by every agent gating there at once, so two gates
that overlap there corrupt each other's runs in both directions with neither failure output naming the cause.
Where an epic branch holds the merges, that tree is the epic's own worktree, its close-out's gate target (*The
epic branch* → *Mechanics*) — and one you hold still yourself while its ticket is outstanding, landing no slice
close-out and no tick merge in it, since `merge-pr.sh` fast-forwards that tree too and the frozen-worktree
rule covers it like any other (*Draining the gate queue*). Where the merges landed on the integration branch
itself, cut a throwaway tree from its tip with
`setup-worktree.sh gate/integration-gate-<epoch> <integration-branch>` — the epoch from `date +%s` keeps that
leaf off every slice's directory and every other gate's, and a cut that prints `worktree already exists:`
handed you a tree it did not make, so re-cut on a fresh epoch rather than gate in one another session is
standing in — verify it like any cut (*Worktree creation*'s four invariants), and gate there, by hand or as
the ticket below.

**Install the epic worktree immediately before you gate it or enqueue its ticket — unconditionally.** Run the
project's `install` (`skills/procedures/config-keys.md`) there, since that tree outlives every merge landing
in it and `merge-pr.sh` fast-forwards it on every slice close-out without ever installing, while other
sessions land `package.json` and lockfile changes on the integration branch the tick merges into it; and run
it before the enqueue, because an install rewrites dependencies wholesale and a tree whose ticket has not
settled is frozen. It is the same command `setup-worktree.sh` runs when it cuts a tree — so a throwaway tree,
installed by its cut and written to by nobody after it, needs no second one — and a no-op in a project that
declares none, this repo included. **The conditional version is the trap:** you cannot tell from the merge's
own diff whether a dependency arrived, because that fast-forward means every range you might compare against
is unreliable in both directions. The diagnostic order is *The epic branch* → *Mechanics*' rule applied to
that tree: **on the close-out gate in the epic worktree a module-resolution failure is a stale install until
proven otherwise** — install and re-run before reading a line of the diff, where a throwaway tree's `READY:`
line has already proven its own install current and the same failure there is a defect to read.

**A throwaway gate tree carries no commit of its own, and you tear it down once you hold the verdict you will
act on** — for a ticket, only once that ticket has settled, since the tree is frozen until then (*Draining the
gate queue*); by hand, once you have the gate's exit status **and have read the log it wrote there**, which
the removal deletes with the tree. `remove-worktree.sh integration-gate-<epoch>` removes the tree and leaves
its branch, so delete the branch next, from the main checkout and with `-d`, never `-D`:
`git -C <main-checkout> branch -d gate/integration-gate-<epoch>` — the branch was never pushed and has no
upstream, so `-d` judges it against the integration branch that checkout stands on, whose local tip it was cut
from and which only moves forward, and succeeds exactly when nothing was committed on it, a refusal naming a
commit to rescue rather than a flag to force. So anything you would commit on the merged tip — a derived
artifact the regenerator above rewrote, a merge-reconcile fix (*Merging a shared hotspot*) — goes back as a
fix from a throwaway tree, never onto the gate branch, and the gate is cut again from the tip that fix lands
on: a commit there reaches no branch anyone merges, and the gate would run on a tree the integration branch
never holds.

**Enqueue it rather than running it — the tree has no PR, and the ticket shape admits that.** In a project
whose runner takes the ticket this gate goes in as a **PR-less ticket** on the tree above:
`enqueue --branch <branch> --worktree <worktree>`, naming the epic branch and the epic worktree
where one holds the merges and the gate branch and its throwaway tree otherwise — never the main checkout,
where another session's close-out moves the tree mid-gate and the frozen-worktree rule cannot be held — with no
`--pr-number` and no `--pr-url`; those two fields are optional on a ticket precisely so this gate can be
recorded like any other. A runner claims it, gates that worktree behind the project's gate slot, and settles it
into `done/` with the verdict written on the ticket; the only step it skips is the comment, because there is
no PR to put one on. So **you read the verdict off the ticket**, not off a shell's exit status, and the ledger
watch armed for the wave sees it settle by `branch` only where that branch is in the watch's set — so before
you enqueue, check that the set holds the branch this ticket carries, and where it does not, arm a replacement
with that branch added and stop the old one a poll later rather than at once, since a replacement primes what
is already in `done/` as history and a sibling settling in that window would fall between the two, where one
settling in the overlap merely prints twice (*Wait on your own tickets settling — one Monitor over the queue's
ledger*; a PR-less ticket carries no `prNumber`, so print the branch as its handle). Then fire **one** drain
and react only if the ticket is still sitting unclaimed in `queue/` a couple of polls later — do not
pre-flight whether a runner is already draining, because the two instruments for that question are the ones
this file records as unreliable (a process list cannot separate gating from blocked-on-a-slot, and `--status`
silently drains on a runner scaffolded before that flag existed), while a second drain is idempotent and safe
by construction.

**A runner scaffolded before the PR-less ticket REJECTS it with a usage error, and the hand-run gate is the
sanctioned fallback there too — not only where the project declares no queue.** `/pipeline:setup` scaffolds
the queue **into** a project and the project owns it from there, so a project scaffolded before
`prNumber`/`prUrl` became optional has a runner that still requires them, and the enqueue above exits non-zero
on a missing-required-field usage error naming both. **Every fallback clause in this file is keyed on a
condition that case does not satisfy** — the project *has* a queue, and that queue works correctly for every
ticket a PR is attached to — so a dispatcher reading them is pushed away from the hand-run gate by an
instruction that is emphatic about it (`skills/execute/references/dispatcher.md`, *The durable gate queue*: in a project whose runner will take them, no
gate is run by hand) and toward an enqueue that cannot accept the ticket. That is why the clauses now name
**two** conditions rather than one. Run the gate yourself in the tree that ticket named, capture its own exit
status (*Where you do run a gate yourself*), and say in the close-out that this verdict has no ticket behind
it. **Only the mid-arc gate is reachable this way through the PR-less shape**: the epic's close-out gate sits
behind a draft PR and therefore always has a `--pr-number` to carry, so it enqueues on any runner.
**The `full` mode is the second route, and it reaches any ticket carrying it**: a runner scaffolded before
that mode may refuse `--mode full`, or may gate it as `default` and settle a green from the partial `gate`.
So enqueue `--mode full` only on a runner `/pipeline:setup` has verified takes it — its round trip settles a
`full` ticket having run `fullGate` — and otherwise run `fullGate` by hand in the tree that ticket would have
named; never re-enqueue a refused one in the `default` mode.

*The two halves of that rollout fail in OPPOSITE directions, and the safe one is the one that strands you.*
The sibling half is a `--status` flag an older runner does not recognise, which **silently drains** —
dangerous precisely because it looks like it worked; *Draining the gate queue* carries what that costs a
dispatcher. A PR-less enqueue on an older runner does the opposite: it exits non-zero and does nothing, so no
tree is mis-gated, no gate run is spent and no verdict is invented. What it costs instead is a dispatcher
stopped mid-close-out with the sanctioned route refused and — until this paragraph — no other one the file
admitted, which is the failure this prevents. **Read a usage error naming `prNumber` and `prUrl` as the
runner's age, not as a defect in your invocation**, and do not re-type the command with invented PR fields: a
ticket pointed at a PR the tree does not have sends a real verdict to a real PR that no gate on that PR ever
produced, which is the one outcome worse than having no route at all.

**Where you do run a gate yourself, capture the gate's OWN exit status, never a pipeline's.**
`pnpm gate > gate.log 2>&1; echo "EXIT=$?"`, then read the log — not `pnpm gate | tail`, whose status is
`tail`'s, because a shell reports the exit code of a pipeline's **last** command. A gate you run yourself
posts no comment, so that status is the whole verdict, and every natural way to shorten a long gate log throws
it away while still printing the output that makes you feel you have read it. Report the `EXIT=` line itself
rather than a summary of the log: a green you cannot quote is one nobody can check.
**This is the reading for a gate nobody drained, and in a project with a queue that is now almost none of
them** — the gates this section used to have you run by hand are enqueued above, on a runner that takes their
tickets. What is left is two cases. A project that declares no `enqueue` and no `drain` at all (*Per-project
config*), where every gate is yours by hand. And, **in a project whose queue works**, the mid-arc integration gate
by itself, where the runner refuses the PR-less ticket (*A runner scaffolded before the PR-less ticket REJECTS
it*), and, where the project declares `fullGate`, any `full`-mode gate on a runner not verified to take that
mode — the one case in which this reading is needed by a dispatcher who has every reason to believe it does
not apply to them. There your own reading of that status *becomes* the comment everything downstream trusts.
**`set -o pipefail` is not the fix to reach for** — it is
shell-specific, off by default in every shell these commands are typed into, and a rule that depends on an
option being set somewhere else fails silently in exactly the case it was added for; a redirect and `$?` work
everywhere and show their own working. **And `| grep`, the one that feels like diligence rather than a
shortcut, is worse than the others: it does not discard the verdict, it INVERTS it.** `gate | grep -i failed`
exits 0 exactly when it found a failure and non-zero when the gate was clean — so the status now reports red
as green and green as red, and the reading that looks most careful is the one that is wrong in both
directions.

**On an epic branch, apply the check to the closing merge too — it is the one merge that is usually
non-empty.** A gate on the epic tip is not a gate on what lands: the integration branch moved while the epic
ran, so `epic → integration` combines two histories nothing has tested together. The fix is ordering, not
another gate — before the close-out gate, merge the
integration branch INTO the epic one last time (the same merge the tick already runs, *The cost* above; that
cadence buys this, not just bounded conflicts). Then the epic already contains everything the integration
branch has, the gate covers the exact tree the closing merge will produce, and that merge's `^2` diff comes
back empty. Skip the cadence and it won't, and the gate moves to *after* the closing merge, on the shared
branch — in a throwaway tree cut from its tip, the close-out having torn the epic worktree down — where a
cross-slice break is found only once every slice has already landed on it.

**And when that closing merge is a squash, the same reasoning has a consequence: the cadence stops being
advisory.** A squash commit has no second parent, so there is no `^2` to read at all — the tree comparison
`merge-pr` runs takes its place (*The epic branch* → *Mechanics*), and it is stronger, comparing the gated
epic tip against what landed rather than inferring coverage from parentage. What changes for you is the
*enforcement*, not the check. Those two trees are equal **only** if the final `merge origin/<integration>`
into the epic actually ran before the gate, so on the squash path a skipped cadence does not surface as a
non-empty diff you were free not to look at — it surfaces as a **failed comparison that blocks the branch
delete**, and the close-out stops there with both copies of the branch intact.

That ordering is the whole point of which branch the gate runs on. On an epic branch the failure surfaces
while the integration branch has seen none of the epic, and the fix is one more slice PR into the epic;
without one, it surfaces on the branch every other session cuts worktrees from. A failure that first appears
here is a real cross-slice interaction no slice's own checks *structurally could* catch (none of them saw the
others) — fix it forward, don't rationalize it away. Independent-green is necessary; *integrated*-green is
what actually ships. **On an epic branch a green gate is the precondition for MERGING the epic → integration
PR — not for opening it.** What finally puts the whole change set on the shared branch is the merge, and a
**draft** PR puts nothing anywhere: GitHub refuses to merge one, and this flow already spends the draft flag
as the interlock against merging an unread diff. So the PR opens first, as a draft, and the gate is enqueued
against it (*The epic branch* → *Mechanics*), or, under a remote gate, is that PR's own CI at its head, read by
*Reading a gate result* like any boundary PR's — read the other way round, as a precondition over the OPEN, it
forces the one gate whose tree no earlier gate has ever seen to run with nothing to attach a ticket to: no
log, no ledger entry, no comment, and a verdict surviving only as an exit status in one terminal, on the
least-witnessed gate in the flow.

---

## Merge & cleanup


Reference for `skills/execute/references/dispatcher.md`. **Read it before you merge a slice PR** — the steps
have exactly one correct order, and syncing the local integration branch is the one nothing forces.

**Before a merge that changes or relies on something another arc still in flight made, read that arc's diff or
ask its owner, and say in your posted verdict which you did**, since each arc is green alone and only the pair
breaks.

**A PR whose work carries a scenario is merged, or held for a flag, only once an answer that lets it pass covers
its head** (`skills/execute/references/playing-a-scenario.md`, *Act on the answer*).

**One check stands in front of everything below, and it is a NEW step rather than a change to any of them:
whether this merge is yours to make at all.** Take the key off the branch this PR TARGETS, which is what each
key is named for (`skills/procedures/config-keys.md`): **`autoMergeOntoEpic`** where it targets an **epic
branch**, and **`autoMergeOntoIntegration`** where it targets the **integration branch** — a standalone
single-slice arc's PR, and equally a slice of a multi-slice arc whose user asked it to merge as it lands (*The
epic branch* → *Two rules reach for one*). **Absent means `true` for both**, so a project that has declared
neither reaches every step below exactly as written. (**The third key, `autoMergeEpicCloseOut`, governs the
one PR neither of those describes** — an epic branch's own close-out into the integration branch — **and its
absence means `false`**, the opposite reading; it is stated where that close-out is run, at *The epic branch*
→ *Mechanics*, and this paragraph is not it.)
**A retired name the config still declares holds this merge whatever the current key says** — `autoMergeLeaves`
for a PR targeting an epic branch, `autoMergeTrivial` for one targeting the integration branch — so take the
`false` path below until it is renamed, since its value is never honoured in the merging direction.
**Every comment and report stating this merge's posture names the key you consulted and the value it resolved
to** — *`autoMergeOntoIntegration` absent → `true` → merging*, or *`autoMergeTrivial` retired →
`autoMergeOntoIntegration` → held* — so a reading off the wrong key shows at the moment it is stated.
**`true` changes nothing at all** — carry straight on. **`false` holds the merge and only the merge**: the
review loop above ran unconditionally and its satisfied review is already posted (*The PR review loop*), the
gate's verdict is already on the PR, and what you do with all of it is post **one comment**
(`gh-post.sh comment pr <pr> --key merge-held/<pr> --body-file <file>`, which a later pass edits rather than
repeats) saying the pipeline is satisfied — build, review and gate all green — and that this checkpoint's key is
holding the merge, then stop there. **The PR stays exactly as it is, which is a DRAFT: never call `gh pr ready`
on it and never call `merge-pr.sh`** — the ready flip happens only inside the run that merges, and is put back
when that run does not merge, precisely so a PR can never sit around wearing a review it has outgrown, and
flipping it without merging is that state by hand. **None of
the POST-MERGE steps below runs either** — the worktree stays up, the branch and its PR stay, the local
integration branch is not synced, and the issues this PR settles stay open, since each of those is a step after
a merge that has not happened. ⚠️ **The two ARC-level items at the end of this file are not post-merge steps and
are owed anyway where this hold ends the arc** — the pipeline-findings question, and `reclaim`'s `report` only
once every worktree really is torn down, which a hold is precisely why it may not be.
**Say in your own report which PR you have left held and what approving it takes**, since the comment you
just posted sits on a draft PR nobody is watching and this report is the only thing that reaches the person
whose approval the merge is now waiting on.
A held PR is simply **not landed**, so whatever waits on it waits exactly as it would on any other unmerged
PR. When the approval arrives — a human merging it on GitHub, or telling this flow to go ahead, an ordinary
instruction handled like any other — `merge-pr.sh <pr-number>` runs completely unmodified, and the rest of
this file applies unchanged from there. ⚠️ **A hold is unbounded, so treat the base as having MOVED when you
come back to it**: `merge-pr.sh` checks mergeability and stops cleanly on a conflict, but a gate verdict
older than the base it is now merging into is a verdict about a tree nobody holds, so re-gate before you
merge where the integration branch has moved since that comment was last written, and where it carries a scenario
merge that base in and play it again first — into an epic branch the
close-out gate reads it instead.

The steps below have exactly one correct order, and syncing the local integration branch is the one with
**no forcing feedback** — every visible signal after the merge (`✓ Merged`, branch deleted, PR closed) says
"done", so it's silently skipped, and the miss only surfaces later when the *next* worktree is cut from a
stale HEAD. So **default to the helper, which does all of them but the last, atomically:
`merge-pr.sh <pr-number>`** — plus the mergeability check the list below has you run by hand before its
first step. It resolves the main checkout + the PR's base/head branches, confirms GitHub can actually merge
the PR, and that no CI check on its head is failing or pending, before anything irreversible happens, tears
down the worktree, marks the PR ready and immediately `gh pr merge --merge --delete-branch`es it — the flip
coming before the teardown, with the merge waiting on its CI, where that flip starts any — and, anchored to the main checkout regardless of your cwd —
brings that local base branch up to the merged tip. (The one PR it merges any other way is an epic →
integration close-out in a project that declared `"epicMerge": "squash"`, which it decides from that project's
config before anything irreversible happens and finishes with a tree check in place of the delete — *The epic
branch* → *Mechanics*. Every other PR, in every project, takes the sentence above unchanged.) It does that
**without ever switching the checkout**, via one of **three** sync paths picked by where the base actually is:
the main checkout is standing on it → `merge --ff-only` there; a **linked worktree** is standing on it →
`merge --ff-only` **inside that worktree**, which is the ordinary path for every slice PR of an epic now that
the epic branch lives in one; nothing is standing on it → move the **ref** (`fetch` + `branch -f`), which
needs no working tree. All three only ever move the branch forward, so none can discard a commit, and none
opens a window for another session to land in or leaves anything to switch back afterwards. It then verifies
the checkout is still on the branch, and at the commit, it was on when the run started — the alarm the
shared-main-checkout hazard above calls for. When the fast-forward inside a linked worktree cannot proceed,
the helper stops and names **which** worktree and **why** — commits the local branch carries that the remote
does not, or a working tree not clean enough to fast-forward — rather than forcing the ref or reporting a sync
that did not happen. Running it *is* the approval: the ready flip happens only inside the run that merges,
and is put back when that run does not merge, precisely so a PR can never sit around wearing a review it has
outgrown. **So the satisfied review goes onto the PR BEFORE
you invoke it** (*The PR review loop*): the helper flips and merges as one atomic step, so a review posted
after it lands on a merged PR with no draft left to review, and the reasoning has to arrive ahead of the
signature it explains. It's idempotent (a re-run finishes a half-done close-out) and it's the reason a
hand-run sync can't get dropped: don't split these steps back out by hand unless the helper can't handle a
case.

**Another session owning the checkout's moves is a case it handles: `merge-pr.sh --no-sync <pr-number>`** runs
every check before the merge, in the same order, and leaves the local base unmoved. **Pass it only where you can
name that owner and the checkout it holds is standing on this PR's base, or on its head**, where the flag
refuses rather than let the merge switch it. Anywhere else the ordinary sync never touches that checkout and
skipping it only leaves a stale base behind; where that run exits `1` because the owner moved the checkout
meanwhile, the PR is merged, so confirm the base is synced rather than re-running. **Your merge report names the
owner and says the local base was left behind**, and nothing is cut from that base until the owner has pulled it
(`skills/execute/references/worktrees-and-branches.md`, invariant 2).

**Of the steps below, the one the helper cannot do is closing the issues the work resolved — and it is the one
that silently goes missing.** `merge-pr.sh` knows the PR, not which issues it settled — and whether GitHub
closes them on its own turns on where that PR was based. Closing keywords in a PR description "are interpreted
only when the pull request targets the repository's **default** branch. If the pull request targets
**any other branch**, then these keywords are ignored, **no links are created**, and merging the PR has no
effect on the issues." **The predicate is the PR's base against the repo's DEFAULT branch — not "integration
or epic branch", which stands in for it only where the two are different branches.** A slice PR based on an
epic branch is genuinely inert, and so is any PR based on an integration branch that is not the default one.
But a project whose integration branch simply **is** `main` — this repo and both sibling skills repos are that
shape — has nothing between a PR and the default branch unless an epic branch is standing there, so every PR
that is not a slice of an epic bases on the default branch, and there the keyword is **live**. Where the base
is not the default branch the keyword **does not fire later either**: it belongs to a PR whose base was never
the default branch, and nothing re-evaluates it when the integration branch eventually merges. (The one that
*does* fire later is a closing keyword in a **commit message**, when that commit reaches the default branch —
a different mechanism, delayed by the whole life of the release branch, and not a plan.) So close them
yourself, in the same breath as the merge — **unchanged by any of this, because the hand-close is the one
action that is correct under both readings**: a no-op when GitHub has already closed them, and the whole
mechanism when it has not. Learning that keywords sometimes fire is not learning that this step is sometimes
skippable. **Which issues you close here, and therefore when any given issue closes, turns on a different
question from the one above: what did THIS PR settle.** The issues this PR settled close at this merge; an
issue no single increment settles — an umbrella, or an arc whose next cycle is still to run — closes when the
arc does, at the loop's own termination check, not this step.
```sh
gh-post.sh close <n> --reason completed --key outcome/<n>/<pr> --body-file <file>
```
(`skills/procedures/github-writes.md`), `<pr>` being the PR that settled it, so a later close of the same
issue adds its own record rather than overwriting this one.

**That comment is the issue's OUTCOME RECORD (`skills/glossary/vocabulary/outcome-record.md`), not a pointer
to one** — a reader landing on a closed issue
should find what merged, your verdict, what was turned down or left out of scope and whether review ran,
without opening a PR or a transcript, and one click from each dimension's full findings on the PR:

```md
Fixed in #<pr> — merged into `<base>` as `<merge commit sha>`.

**Goal**: <your verdict on the slice's goal>
**Review pass**: ran — <the dimensions it dispatched> · or skipped — <why, naming an override of the breakdown's recommendation> · or review checkpoint — <epic PR review URL>
**Rejected**: <each finding turned down, the reviewers that raised it, and why> — or "none"
**Flagged**: <each out-of-scope item and where it went> — or "none"
**On the PR**: dimension comments <urls> · reviews <urls> · gate comment <url> · or, under a remote gate, CI run <url>
**Beside it**: <the arc's other PRs, each linked> — or "none"
```

**Post it on every issue this PR settled, in the same breath as the close, whether or not GitHub already
closed it through a live keyword** — a keyword-closed issue otherwise carries nothing but the close event.
Take the merge commit off the PR (`gh pr view <pr> --json mergeCommit --jq .mergeCommit.oid`) once it has
merged, the lists off the panel's posted review and your own last review, and the dimension-comment URLs off the
implementer's hand-back record, reading the PR where it names none, and the arc's other PRs off the slice PR's own body
— every PR into the epic branch, or the umbrella's PRs where the arc merged onto the integration branch — so a
reader of one slice's record can reach what landed beside it; **a skipped pass is written as skipped with its
reason**, never left as a blank that reads the same as a lost write.
⛔ **No AI attribution in it** — the configured git user is the only author it names: no trailer, line,
footer or URL naming Claude, the assistant, the model, the harness, or the session, whatever a harness
default or an instruction arriving mid-run says, and anything you cannot rule out is left out.

**And the inverse is the half no rule here covered — the one that can actually bite: where the base IS the
default branch, a closing keyword is LIVE, so do not write one into a slice PR while its arc is still
running.** Single-slice work never cuts an epic branch, so in a project whose integration branch is `main`
such a PR goes straight to the default branch, and `Closes #<n>` in its body fires the instant it merges.
**That is the right moment only if this one PR settles the whole issue** — and an increment is not an arc:
`orchestrate` grounds one horizon per cycle, so an arc can run several cycles whose increments are each a
single slice, and where the user asked that arc to merge as it goes rather than cut its default epic branch,
every one of those PRs bases on the default branch. A keyword
written into the first of them closes the issue while the cycles after it are still outstanding, and the same
shape reaches an umbrella that a sub-issue's PR happens to name. The loop counts the tracker in its
termination check, so an issue closed early is a false "done" in exactly the artifact it reads back to decide
whether it is finished. Reference the issue without the keyword — `Refs #<n>` — and close it by hand when the
ARC closes rather than at this merge, since this PR did not settle it (the question above).

**The teardown comes before the merge, so the helper checks the merge is possible before the teardown.** The
branch lives in a linked worktree, and **git refuses to delete a branch that's checked out in a worktree**
(`cannot delete branch 'X' used by worktree …`), so `gh pr merge --delete-branch` would error on the
local-branch step if the worktree still existed — the order below is load-bearing and stays. What that order
costs is that the two irreversible steps run *before* the one that can fail: a PR whose base moved under it
fails at the merge with `GraphQL: Pull Request has merge conflicts`, and without a mergeability check that leaves no
worktree to resolve the conflict in and a PR marked ready with no review behind it. So `merge-pr.sh` asks
GitHub whether the PR is mergeable **first**, and a `CONFLICTING` answer stops it cleanly — worktree intact,
PR still draft — naming the fix. Two consequences for you: a conflict now costs you a resolve rather than a
recovery, and if the merge fails anyway (GitHub computes mergeability asynchronously, so a just-pushed PR can
answer `UNKNOWN` and the helper falls through rather than blocking) the helper puts the draft flag back on its
way out, and its message tells you to re-attach a tree with `setup-worktree.sh --existing <head-branch>`.
Resolve a conflict by **merging the base in, in the branch's worktree**
(`git fetch origin && git merge origin/<the PR's base>` — the branch the PR actually targets, which for an
epic's slice is the epic branch, not the integration branch) — never rebase — then push, re-gate, and re-run
`merge-pr.sh`.

**It reads the PR's CI checks at the same point, and a failing or pending one stops it the same way** — worktree
intact, PR still draft — naming each check and its run URL. Every check on the head counts, not only the
required ones, each read as `gh pr checks` reports its latest run (so a passing re-run supersedes the failure
before it), a skipped one and a PR with no checks pass, and the merge is pinned to the head whose checks were
read (`--match-head-commit`). **A pending check is not waited on**: read `gh pr checks <n>` and re-run
`merge-pr.sh` once it settles. **A green gate comment over a red CI is not a green gate** — fix the check on the
branch, push, re-gate, then re-run; a check cancelled, timed out or stale with nothing in the code to fix needs a
CI re-run, the user's call but for `skills/ground-rules/SKILL.md` rule 14's: once, on local CI, after an
infrastructure failure, never after a test failure. **The one wait is on CI the ready flip itself starts**: where the draft
SKIPPED a check whose workflow names `ready_for_review` in its PR trigger's types, the helper marks the PR ready
before the teardown, waits a bounded two minutes for each such check to re-run and then on
`gh pr checks --watch --fail-fast`, and merges only on green; a red, cancelled or still-pending check, or one that
never re-ran, puts the PR back to draft and refuses with the worktree intact. A skipped check whose workflow
names no such trigger stays a pass and nothing waits. **Under a remote gate that pass on a boundary PR with no checks
is not a verdict**: call `merge-pr.sh` only once you have seen at least one check actually run and pass at the
PR's current head SHA — or every check there is one the draft skipped in a `ready_for_review` workflow, which
that flip wait gates — and otherwise take the local fallback first (*Reading a gate result*).

If you ever run the close-out by hand (helper unavailable, or an edge it can't cover), do it in this exact
sequence, every time — and check `gh pr view <n> --json mergeable` and `gh pr checks <n>` yourself before
step 1, stopping on a failing or pending check as the helper does, since by step 2 the worktree is gone. **Where
the draft skipped a check whose workflow starts on `ready_for_review`, run step 2's flip FIRST**: `gh pr ready
<n>`, wait for that check to re-run, then `gh pr checks <n> --watch --fail-fast`, and on anything but green
`gh pr ready <n> --undo` and stop with the worktree still there; on green, step 1 and then step 2's merge:
1. **Confirm the ticket is done before you tear down.** The runner gates in the ticket's worktree, so don't
   remove a worktree whose ticket is still `queue`/`processing` — wait until its gate has resolved (its
   verdict comment is on the PR). Removal is one half of the frozen-worktree rule; **editing** it mid-gate is
   the other and is just as damaging — see *Draining the gate queue*. Then
   **remove the worktree — always via the helper:** `remove-worktree.sh <branch-leaf>` (or the absolute path).
   **Do not use `git worktree remove` directly.** Plain `git worktree remove` evicts the directory but does
   NOT signal any running processes — so a gate running in it survives as an orphan. The helper kills all
   processes rooted in the worktree first — via `lsof` + `pgrep`, escalating SIGTERM → SIGKILL — then removes
   the worktree and, once the tree has left git's registry, runs the project's declared `reclaim.drop`
   (`skills/procedures/config-keys.md`) — best-effort, in the foreground and ahead of the merge when `merge-pr`
   makes this call, so a slow sweep delays that merge without failing it. On Windows it instead scans `Win32_Process` command lines and kills the matching process
   trees with `taskkill /T /F`, since neither `lsof` nor `pgrep` exists in Git Bash and there is no SIGTERM to
   escalate from; it also prints a notice that open-handle enumeration was **skipped** (the `lsof +D` half has
   no built-in Windows equivalent), so a removal that fails on a locked file has a stated cause rather than
   looking like a mystery. Nothing is lost — it's all pushed — and this frees the branch so it can be deleted.
2. **Post the satisfied review, then mark the PR ready and merge with branch deletion:** the review goes on
   first, since it is the reasoning behind the flip and a review posted after the merge explains a decision
   already taken — then `gh pr ready <n>` immediately followed by `gh pr merge --merge --delete-branch`. The
   flip is your review approval, so it belongs against the commit you are merging this second, not earlier in
   the sequence. Real merge commit (never squash), and with the worktree gone `--delete-branch` cleanly
   removes BOTH the local and remote branch. Skipping `--delete-branch` is what let merged `origin/*` branches
   pile up indefinitely (they did: dozens accumulated). Verify it's fully merged first; STOP on git's "not yet
   merged to HEAD" warning. **If the merge call hangs or fails after you flipped it, read
   `gh pr view <n> --json state` before you touch the flag**, since the call can hang or error after GitHub has
   already merged: where it says `MERGED`, leave the flag, carry on with the sync below and delete whichever
   copy of the branch survived the call; anywhere else, **flip it back** (`gh pr ready <n> --undo`) — a
   non-draft PR that isn't being merged right now is a bug, and here it would be one wearing a review the merge
   never earned.

  **The one PR this step reads differently is an epic → integration close-out in a project that declared
  `"epicMerge": "squash"`** — the exception in full at *The epic branch* → *Mechanics*, including both
  conditions it depends on, so check them there before doing this by hand rather than deciding from the
  branch's name. **The hand-run form is
  `gh pr merge <n> --squash --subject "<the PR's title> (#<n>)" --body-file <a file holding the PR's body>`,
  and it is NOT `--squash --delete-branch`:** the message goes in explicitly because left out it is whatever
  the repository's squash setting says, whose GitHub default pastes every commit on the branch into the body,
  and the branch has to outlive the merge so what landed can be compared against what was gated. Then
  `git diff --quiet <the epic tip you captured BEFORE the merge> <the squash commit>` — capture that sha
  first, because after the squash the PR no longer points at a branch anything will hold for you — and delete
  the branch, local and remote, **only** if that comes back empty. Git's "not yet merged" warning fires here
  on every squashed close-out and is answered by that comparison rather than overridden by you; if the
  comparison does not pass, or you could not make it, stop and leave both copies of the branch alone. This is
  the whole reason to prefer `merge-pr.sh`: it captures the tip, compares, and refuses to delete on a
  mismatch, in one command with no step you can drop.
3. **Sync the local base branch — anchored to the MAIN checkout, never `&&`-chained, and without switching if
   you can avoid it.** `gh pr merge` advances the branch only on the *remote*; the local copy in the main
   checkout does NOT move, and syncing it is what keeps the next worktree from forking off a stale HEAD. When
   the base is **not** what the main checkout is standing on, move the ref and leave the checkout alone —
   `git -C <main-checkout> fetch origin` then `git -C <main-checkout> branch -f <base> origin/<base>` — for
   the reason the shared-main-checkout hazard gives: switching a checkout other sessions share is what
   corrupted a release branch. When the base **is** the checked-out branch there is nothing to switch, so:
   `git -C <main-checkout> pull --prune --ff-only` — unless a named session owns that checkout's moves, when you
   only `fetch` and report the base as left behind, as `--no-sync` does. ⚠️ Do NOT hand-run the old
   `git checkout <integration> && git pull` form: with no `-C` anchor it assumes your shell is in the main
   checkout, but the dispatcher's cwd is usually inside a worktree — there `git checkout <integration>` fails
   with `already used by worktree at …`, and the `&&` swallows the `git pull` so the sync silently never
   happens (this is exactly the "merged but never synced" bug). Anchoring every call with `-C` is what makes
   the step survive being run from anywhere, and is why the helper above can't drop it.
4. **Close the issues the work resolved, each with its outcome record** — the step named above that the
   helper cannot do, in full: GitHub will not do it for a PR based on anything but the default branch, and
   no keyword you wrote will do it later.

**Every merge above moves a tip, and in a project with a queue that is what the tip audit is for**
(`skills/glossary/vocabulary/tip-audit.md`): enqueue it on the next tick, by *Draining the gate queue*, never
in place of the integration gate this file asks for, since an audit gives way and may not finish.

**When this close-out ends the whole arc rather than one increment, one arc-level question is still owed and
it is answered in writing: did the arc surface a defect or gap in the pipeline itself?** Exactly one of four
answers, in that order of preference — **fixed**, closed in this release and naming where it landed;
**filed**, naming the issue; **none found**; or **not enabled here**, where
the project config's `upstreamFindings` is anything but exactly `true`, in which case the finding goes to
the maintainer in the run's report instead. **Fixed is the default and clears no bar**: a gap closable in the
release already being shipped is closed there and names the file and — where the project declares
`changelog` — the changelog entry it landed in, held
to the discipline filing demands of a number — and it is available only where that release IS this tree, so
an arc inside a consuming project answers it for nothing in these skills. Filing is what is left
and it takes **both** halves: the bar is an **observed failure the finding can name** — a run
that broke, a rule read and not followed, a check green over a tree it never saw — never an improvement that
would be nice — **and** the arc genuinely cannot close it, being a different arc or closing it changing what
the arc IS; a finding that clears both is **filed** as an artifact with a number, into the plugin's own
repository resolved from `repository` in `.claude-plugin/plugin.json`, genericised of every path, symbol,
branch and client name because that tracker is public, and one only written down is still no disposition
where one fixed and named has landed. It binds a dispatcher invoked directly exactly as it
binds the loop, and it is asked **per arc, never per increment** — asked five times in an evening it becomes
noise and gets tuned out, which is worse than not asking. "None found" is cheap but still written down, since
an arc that surfaced nothing and one where nobody asked look identical afterwards.

**And one arc-level action, on the same cadence and for a different reason: where the project declares
`reclaim` (`skills/procedures/config-keys.md`), run its `report` here.** Every worktree the arc cut has by now
been torn down, and each one that ran a check left behind whatever its `sharedResources` mechanism created —
named after a path that no longer exists. `remove-worktree` has already run `drop` after each removal, so
this `report` reads what those sweeps could not collect — a `drop` that failed shows as dead items still
standing. Per arc, never per increment, and the reason is not noise: an arc's waves overlap, so a mid-arc run
reports resources belonging to slices still live and invites exactly the wrong conclusion about them.
**Run `report`; never `drop` yourself.** The helper's automatic `drop` runs only after a removal, when that
tree has left the registry, so it cannot reach a worktree a queued ticket still names — and a `drop` you ran
by hand is the maintainer's call on the maintainer's box, for the same reason a merge is not yours to
approve, barred outright while any ticket is outstanding — queued as much as claimed — by the frozen-worktree
rule (*Draining the gate queue*).

