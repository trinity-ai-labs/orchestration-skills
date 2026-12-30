# Reconciling — the checklist, the disposition, and where a fold goes

Reference for `skills/orchestrate/SKILL.md`. **Steps 3 and 4 of the loop are performed out of this file**: the
checklist runs against the **merged** tree, then everything it produced goes through *Fold vs. file* and
*Where folded work goes*, and *Rewriting the plan* says where the result is written.

**So a cycle whose own increment merged NOTHING — every PR it dispatched left held by a checkpoint's flag
for a human, or by a scenario that could not be tried — runs neither step, and that is this checklist's own precondition rather than a case inside
it**: the items below read the plan, the tree, the request and the seam map against what that increment
MERGED, and a merge that has not happened leaves them nothing to interrogate, so they run at the cycle that
lands those PRs, against the tree it produces. **Items 8 and 10 are the exception and are taken NOW rather
than deferred** — 10 reads hand-back records, which reach you once and are what this cycle's agents
decided while their trees were open, and 8 reads the tracker, which this cycle's dispatchers may have filed onto whether
or not anything merged. **An epic's close-out hold is not this case at all**: it fires after the cycle's
increment has merged and this checklist has already run against it.

## The reconcile checklist

**Its inputs are the ARTIFACTS — the umbrella body, the outcome records
(`skills/glossary/vocabulary/outcome-record.md`), the grounding comments, the open and merged PRs and the
merged tree — plus the hand-back records (`skills/glossary/vocabulary/hand-back-record.md`) this cycle's
agents returned, never your memory of an earlier cycle**: each item below names what it reads, and every one
of those is re-read rather than recalled.

Run all of them, every cycle, in this order. **Stated mechanically on purpose, so it is not a fresh judgement
each time**: a cycle that skips a re-derived step produces exactly the output of one that found nothing.

**1. Coordinate drift.** Every path, symbol, table, route or key named in the remaining plan: does it still
resolve against the merged tree? Check them; do not recall them. **A target that does not resolve is stale by
definition, not a maybe**, and shape depth keeps the list short but **short is not empty**.

**2. Vocabulary drift — checked per SENSE, not per string.** For each rename the increment performed, write
down the *senses* the old word carried and decide each separately: **a string match cannot tell two senses
apart**, so a find-and-replace rewrites the surviving one and the next brief renames what was already correct.

**3. Revealed forced work.** What does the merged tree now force that **no remaining item owns**? A helper
taking a type this arc deletes is forced work the compiler hands to whichever slice hits it first, and
**a merged change to `.agents/worktree.json` is the same question with the compiler taken out of it** —
provisioning forced *silently*, every gate green while worktrees are still cut from the pre-change file. That
window closes only when the change reaches the **main checkout's working tree**, which holds the integration
branch — so on an epic it is the epic → integration close-out, not the slice merge inside it, and every
worktree cut before then is hand-patched. **A red tip audit charged to a merge is revealed forced work too**
(`skills/glossary/vocabulary/tip-audit.md`) — the merged tree breaks a test no remaining item owns — so it goes
through *Fold vs. file* like any other: into the next slice touching that area, or a fix slice of its own. A
red the dispatcher found environmental is charged to no merge and is not this item.

**4. Falsified assumptions.** `/pipeline:ground` writes
`Assumes X (existing pattern in <file>); flag if wrong` into briefs; re-check every one still live against the
merged tree, since **a falsified assumption is a plan defect fixed here, not an implementer's problem**.

**5. Deferred decisions — a deferral has no owner, so it renews itself in silence.** List every question the
increment deliberately left open and re-ask each at the **new** horizon;
**a deferral is neither an assumption nor a stale coordinate, so the items above cannot catch it**. The test
is **does the merged tree still hold together with it open?** — where it does not it is forced work and gets a
slice, and where it does, record that you re-asked.

**6. Derived state — every item above interrogates the PLAN; this one interrogates the TREE.** Every artifact
whose correct contents are a function of the whole tree rather than one slice's files — a ratchet ledger, a
regenerated backlog, a generated type, an unimported-exports manifest — gets **re-derived against the merged
tip and compared with what is committed there**, by running the project's regenerator — in a worktree cut from
that tip, never in the main checkout, which every session's close-out fast-forwards and several sessions write
to at once — rather than reading the file and reasoning about it; a slice declares one in its `Derives` field.

**7. Scope drift — the items above read the PLAN and the TREE; this one the REQUEST, written in neither.**
Compare **the arc's goal in the filer's own words**, quoted rather than recalled, against
**what the remaining plan would deliver** if every item landed as written; it fires when the second cannot be
stated as an instance of the first. **A fire in THAT direction binds the AGGREGATE, re-opens nothing, and
HALTS rather than asking** — *Fold vs. file*'s verdicts stand, so report what the plan has become against what
was asked and stop, because re-scoping is the user's. **Run the same comparison the other way as well, since a
plan stops matching a request by falling SHORT of it too**: ask whether what has landed plus what remains ADDS
UP to the goal, each item being an instance of it saying nothing about whether the sum is it.
**That direction re-opens rather than halts** — the shortfall is the loop's own filing rather than anything
the user has to re-scope, so every piece the goal is not true without goes through *Fold vs. file* as a
finding of this item — whether it was ever filed or not, since the commonest shortfall is work nobody filed
anywhere — and comes back in.

**8. Follow-ups filed out of this arc — and this one reads the TRACKER, where a finding can sit looking
handled.** Every issue filed **out of** this arc — the loop's own filings under *Fold vs. file*, and those its
dispatchers filed under the same follow-up-ownership rule, neither an implementer nor a reviewer under one
having a filing disposition of its own — goes back through *Fold vs. file* whenever its `Follows #<N>` or
`Part of #<umbrella>` names a live arc.
**Who filed it does not narrow this**, and **filing is how a finding is tracked, not how it is disposed of**:
the tree may since have answered it. **Three things go on the desk beside each item before its verdict is
re-run, since re-asking the same reader holding the same summary returns the same answer however wrong it
was.** **Re-run the recorded reason exactly as written** — a reason that no longer holds is the finding, and
one that cannot be written falsifiably at all is the finding twice over.
**A reason merely recorded before that bar is neither, so re-record it to the bar as you re-verdict it here**
— this item runs on every item filed out of a live arc every cycle, so that population drains rather than
firing one flag apiece saying only that it predates the bar, true of all of them and distinguishing none.
**An item filed before a coordinate was asked for takes the same path: add the file, symbol or route from the
tree as you re-verdict it**, since the finding one clause down is a repair you can make with the tree open and
re-fires every cycle until somebody does. **Intersect the files the issue names against the `Owns` of the
increment this cycle merged, and its symbols and routes against what those files now hold** — a hit there says
the tree has moved under the item, which is the question one clause up rather than a fresh one.
**And past the horizon compare area alone, recording a match as a re-intersection SCHEDULED against the plan
item it matched, never a verdict** — shape depth carries no owned-file list by design
(`skills/glossary/vocabulary/grounding-depth.md`), so an intersection demanded against it either finds nothing
to compare and returns an uninformative green or is satisfied by grounding the plan early, rebuilding as a
checklist step the one defect this loop exists to prevent. **The disqualifying intersection is the HORIZON's,
and step 1 is where it runs**, the one moment those `Owns` are real and the item can still fold before
anything dispatches; a match scheduled here is discharged there. **A green disqualifies nothing and confirms
nothing** — it failed to disqualify, and the recorded claim's re-run is what tests the verdict.
**And an issue naming no file, symbol or route at all is itself the finding**, its reason unfalsifiable by
construction.

**9. The seam map — this one reads the artifact the loop itself CARRIES between cycles.** Take the arc's
contract-seam map, which *Rewriting the plan* keeps in the umbrella body, and ask of every seam what the
increment did: **closed** it by landing both halves — strike it and say so, since a row that stops appearing
is unreadable afterwards; **moved one half without the other**, a live break and forced work under *Revealed
forced work*; or **opened** a new one. Then re-read the whole union with this cycle's seams added, not only
the rows this increment touched. A seam row is *producer → consumer → the shape between them → what the
consumer does with it*, and it is finished only once that last part is answered.

**10. What the increment's own agents said — read through each hand-back record and the addresses it
names.** Every item above interrogates the plan, the tree, the request, the tracker or the seam map. **An
implementer's context dies with the implementer, and what survives it is the hand-back record plus the
artifacts that record names** — its decisions needed, and under *Carried elsewhere* the hand-back comment
(keyed `handback/<leaf>` on the slice's PR, the detail behind the record) and the review pass's review and dimension comments. Read the record's
decisions needed, then open each address it names — and above all **the review pass's `Rejected` list, which
is by construction a list of things somebody noticed and chose not to do.** That list is routed up to the
dispatcher deliberately and is consumed nowhere; item 8 cannot catch it, because a rejected finding was never
filed. **It lives on the slice's own PR**: the review the pass posted carries it as an artifact attached to
the diff, and the dimension comments beside it carry each reviewer's own report with the pass's disposition of
every finding in it — readable by anyone who opens that PR once every agent is gone. **A record naming no
review on a slice told to run the pass is a missing write, not a clean pass**; where anything the hand-back
says disagrees with the PR, take the PR, and where the review's summary disagrees with a dimension comment,
the comment is the reviewer's report and the summary is the implementer's gloss on it.
**Read the merged diffs beside it**: a straggler that looked proportionate inside one slice is often only
visible once the slices are stacked, which is this seat's advantage and no implementer's.

**Write the outcome down even when it is empty** — a cycle that found nothing and a cycle where nobody ran the
checklist produce identical plans. **Write two *Adjacent* numbers into that same record every cycle, once this
cycle's dispositions are made: how many items are still *Adjacent*, and how many CYCLES the oldest of them has
been** — one filing a cycle reads as discipline, and a count alone reads as steady state where the age reads
as accumulation. **Both are the loop's own to count rather than the tracker's to report**, since the tracker
carries no *Adjacent* marker and no notion of a cycle: take the count from the verdicts this loop has
recorded, and the age from the increment comments the umbrella has carried since that issue was filed.
**Two of the cycle's RATE numbers come off this same walk and add no step to it** — item 8 is already reading
every issue filed out of this arc, so gather what it filed and what of that has closed as you go, and let that
read cover CLOSED issues as well as open
(`--state all`), since a closed one has left the re-disposition set and would otherwise be invisible to the
very count it belongs in. **The third does NOT come off this walk**: closes against the PLAN are the leaves
the plan was filed for, which this walk never touches, so take that count off the plan as you rewrite it.
**Gathered here, defined there**: *Rewriting the plan* fixes the two populations, the
window and the net's sign, and restating them here is how the two seats drift into counting different things.
Each item then goes through *Fold vs. file*, which opens by establishing *why the thing is the way it is*:
everything above produces findings, none of it explanations.

## Fold vs. file

**Establish why a thing is the way it is before you disposition it — this gates everything below.** Trace what
looks wrong to what made it that way: the constraint it satisfies, the consumer it exists for, the commit that
put it there. **If it has a valid reason and is idiomatic for its context, leave it and record that you
checked**; only then disposition it by the forms below, which are `skills/ground-rules/SKILL.md` rule 13 at
this seat — **the loop's reach is the whole arc**, so its fold takes work of any size that a narrower seat
would surface as costly.

**Then the first question is not where the item goes — it is whether it is yours to settle at all.**

- **I can reason out an answer myself → settle it.** **This is the default, and most findings land here** — an
  existing pattern, a convention the project's agent guidance states, a plainly obvious default. Write the
  answer and what it rests on into the cycle's record. **Settling means answering the question, not writing the code**; where it
  implies work, the placement test places that.
- **It genuinely needs the user → ask, with the reasoning already done** — a product or design decision the
  code and conventions cannot settle, the only class that reaches the user as a question, at the bar
  `skills/orchestrate/SKILL.md`'s *The decide-don't-ask bar* sets.
- **The scope is genuinely an arc in its own right → file it, saying ON THE ISSUE that it wants a co-think
  before it is executed — but only where the placement test below has already cleared it.** That note rides
  with the work rather than coming back as a question, since the bar above leaves no route for a filing to
  reach the user as one. **Size answers how work is CARRIED, never whether it is IN**, so an item this arc's
  goal is not true without stays in however large it is: filing neither makes the arc shippable nor makes its
  goal true, and a forced item too big for the plan it was written into is reported as the plan defect it is —
  the arc planned smaller than its goal — with the re-plan recommended.

**Only what survives reaches the placement test, where the original question decides: is the arc's stated GOAL
true without it?**

- **Forced** — the goal the arc was filed for is not achieved without it. **Fold it in** as a *named slice
  with its own wave*, sized and placed like any other. **A fold takes a checklist line in the umbrella body
  and no NEW number** — the body is the live remaining plan and this loop re-reads it every cycle, so the item
  is already tracked and a number bought for tracking alone buys nothing.
  **A placeholder sub-issue is the exception, on one test: the item needs what a line cannot carry, an
  assignee of its own or a close of its own.** **The rule is *not yet*, never *never*** — a folded item takes
  its sub-issue when the horizon reaches it and it is ground to slice depth, like every other slice there.
  **An item folded out of *Adjacent* already HAS a number: it keeps it**, its checklist line links that issue
  like any other child, and the issue becomes the slice's own when the horizon reaches it rather than a second
  one being cut beside it.
- **Adjacent** (`skills/glossary/vocabulary/adjacent.md`) — the goal is fully met without it **and it is
  genuinely a DIFFERENT ARC**.
  **File it and link it**, per `/pipeline:write-issue`, and track it as its own arc; never fold it. ⚠️
  **This is the narrow verdict, not the convenient one, and *different arc* is narrower than both *separable*
  and *real work worth doing*** — either of those read as the bar turns every finding into a number on
  somebody's board. *Adjacent* costs a whole unit of work — a worktree, a PR, a gate — where folding costs an
  edit, so the bar is that the item is genuinely another arc, not merely separable.
  **What is neither forced nor a different arc is FOLDED by the verdict below, never parked as a line for a
  later arc** — the umbrella holding such a line is closed by this loop's own last act and nothing reads a
  closed issue again, so the line deletes the work on a delay while the arc reports green — **and never a
  number on the board either**, since a number bought for work nobody is carrying yet is the filing that
  turns a run into somebody's inbox. **Say what you filed and why in the cycle's record**, since filing is
  the one disposition that leaves the loop's hands. **Record that why as a falsifiable claim about the TREE —
  what it was measured against, and the instrument that measured it — since a verdict recorded without one
  cannot be re-examined, only re-performed. Write it onto the ISSUE as well, which is the surface the next
  cycle actually reads.**
  That is the shape this corpus already holds a negative to, a verify bar's *negative* naming the baseline it
  was measured against and a grounding claim naming what established it: *no file this issue names appears in
  any horizon slice's `Owns`, by intersection at `<sha>`* is a claim a later cycle can run and find false,
  where *island plumbing rather than scope* characterises the item rather than the tree and re-reads as
  reasonable forever. **The default instrument is the intersection the checklist already runs** — the files,
  symbols and routes the item names, against the horizon's `Owns` — so a first verdict is measured the way
  every later one re-tests it. **Which means the issue you file names at least one of those three, and so does
  a comment onto an issue already carrying the failure** — the narrowest thing that intersection is ever
  handed, since a comment records only what is new about the observation.
  **A reason that cannot be written that way is itself the finding.**
- **Fold the rest** — the goal is true without it and it is not a different arc. **Fold it as *Forced*
  folds** — a checklist line and no new number, placed by *Where folded work goes* — **in a phase of its
  own where it fits no phase the plan already has, and whatever its size**: one edit rides the next wave,
  work somebody has to carry takes a slice of its own, and either lands before the arc terminates.
  **Record as the reason the verdict it actually earned** — that the goal is true without it, and what
  makes it this arc's rather than another's, in terms a later cycle can check — since borrowing *Forced*'s
  reason puts a false claim under a right verdict and leaves the next cycle re-running something that was
  never the reason. **Where absorbing it would change what the arc IS, it was a different arc all along**
  and takes *Adjacent* at that verdict's narrow bar; nothing between the two is deferred. **This widens
  neither verdict above it**: *Adjacent*'s two conditions and the order they are read in stand exactly as
  they are, and *Forced* still takes everything the goal is not true without, at any size.

Run it in the arc's direction — "is the goal true without this?" — never the item's:
**filing something actually forced ships an arc that does not build, or closes one that never did what it was
filed for.**

**Compiling, passing and shipping are the FLOOR of that question rather than the bar.** An arc whose goal is
*this class of defect stops happening* builds, passes and ships perfectly well without the check that stops it
recurring, so read the goal in the words the issue states it in and fold whatever it is not true without, red
branch or green. **A milestone, a release line, a shared label or a sibling issue is none of it a substitute**
— each puts the work beside the arc without making the arc's goal true, so *out of the arc but shipping
alongside it* is the *Adjacent* verdict wearing a softer word, and takes that verdict's narrow bar.

**Read *Adjacent*'s two conditions in order, because the first one gates**: weigh an item for size only once
the goal is met without it, since *genuinely an arc in its own right* read first turns every heavy forced item
into a filing and leaves the arc closing green with the work its goal needed outstanding behind it.
**Forced AND genuinely an arc in its own right at once is a plan defect rather than a verdict** — the arc was
planned smaller than its goal — so the work comes in as phases of this arc, and where that changes what the
arc IS the loop halts and reports with the re-plan recommended.

**A finding about THE PIPELINE ITSELF is dispositioned here too, and it takes two of this test's verdicts** —
**folded in**, which for a pipeline finding is the arc closing it inside the release it is already shipping,
or ***Adjacent***, which is filing it — **and each produces the close-out's answer to the arc-level question
it owes** (`skills/orchestrate/SKILL.md`): **folded → *fixed*, naming where it landed**; ***Adjacent* →
*filed*, naming the issue**. **The residue runs the same way here as for ordinary work**: what is neither
forced nor a different arc is folded, so a pipeline finding the arc CAN close it closes — which is why
*fixed* is the default rather than the leftover. **This adds no verdict and widens nothing** —
*Adjacent*'s bar stays the narrow one above, and a finding the arc cannot close is filed on the
observed-failure bar exactly as it always was.

**Judge the piece the goal needs, not the pile it was found in — split a mixed item at the goal boundary
BEFORE the verdict.** Findings arrive mixed: the one thing that completes the goal — the check, the guard, the
last consumer migrated — sitting beside a large adjacent body it touches, the pre-existing instances or the
callers nobody has moved. Weighed whole, the pile decides for the piece and the half the arc cannot close
without leaves with it; split, each half gets the verdict it earns.

**An *Adjacent* verdict says the item gets filed; it does not say it needs a NEW number.** Before the create
call, search what is already filed — keyed on the failure **shape** rather than the item's words, and over
closed issues as well as open (`--state all`). An open issue already carrying the failure takes the
observation as a comment; a closed one makes the item a **regression** only where the fix that closed it is
present in the copy the failure was observed in — absent, it is version skew and nothing is filed, and where
neither is established the item says so rather than picking.

**A verdict is final for the item; the sum is what gets re-examined** — the checklist's *Scope drift* binds
the **aggregate** only, and its *Follow-ups filed out of this arc* re-tests the per-item verdict against a
moved tree and the evidence that moved it, so *Adjacent* is this cycle's disposition rather than a discharge.

**Three costs sit under this. The third is the one that decides most items and it runs the other way**: a
filed item becomes **its own task, with its own worktree, its own PR and its own gate**. Inside the arc
that work is marginal — the tree is open, the context is loaded, the gate is running anyway. Outside it, it is
a whole unit of work, and the gate is a real serialized cost this loop already sizes waves against. The other
two are that an arc absorbing everything never terminates, and that **filing moves the reasoning from the run
with the tree open to a human without it**, a channel the close-out's pipeline-finding question also feeds.

**And folding is not absorbing without scrutiny — it is routing INTO scrutiny.** A folded item becomes an item
in the remaining plan, so the next cycle grounds it through `/pipeline:ground`, whose own job is to validate
the plan, fill what it can and escalate what it cannot. Filing removes it from that entirely: the conversation
that would have happened at the next grounding never happens, and the item resurfaces later against a cold
tree. So **fold is the default**, and the non-termination worry is answered by the fact that absorbed work
still has to survive grounding, which can hand it back out.

**When they conflict, lean toward settling**, since non-termination is visible from inside the loop and
backlog transfer is not; **settling is not absorbing**, producing a *decision* where folding produces a
*slice*. **Whatever you file or ask carries what rule 13 asks of anything surfaced.**

**Setup debt (`skills/glossary/vocabulary/code-shape.md`) is the one *Adjacent* item with a fixed target.**
Cheap debt touching what a slice already touches folds into the arc; a restructure of the project's setup is
a different arc by definition, so it is *Adjacent* — and **its record is `/pipeline:health`'s, never a filing
by this loop**: write each such item, named by the signal, tool or path it concerns, into that cycle's comment
(*Rewriting the plan*), where it waits for the arc's one run of that command, which records it.
**It is a record of what the loop decided, never a question**, and it sits outside item 8's population, the
rate and the arc-exit comments, since no arc owns it.

**A filed item leaves the loop's hands only by being handed to a person — an ownership transfer the close-out
records, never a decision put to the user mid-run, which the decide-don't-ask bar leaves no route for.** It is
the same class that bar already names, reached through the issue channel rather than the chat one, and never a
second class beside it. That class has four shapes: a design decision the arc never discussed; a
frozen-contract change, or anything else needing re-agreement first; an irreversible or destructive change;
and work whose scope is the user's to size. **Everything outside them the loop carries, for as long as it
runs**, and an item still *Adjacent* when the plan empties simply leaves as its own tracked arc — so the
close-out says which of the two states, **handed over** or **left as its own arc**, a surviving follow-up is
in.

Two riders:

- **"Filed" means filed — and *linked* is one act or two.** **The relation decides which:
  `Part of #<umbrella>` is containment and takes the body backlink AND the native `sub_issues` POST, while a
  bare `Follows #<N>` on a plain issue is provenance and takes the backlink alone.** The follow-up-ownership
  rule binds this loop as it binds a dispatcher, the two seats that file —
  **a bullet in a report is not a follow-up** — and **the two-link case is this loop's default**. The native
  link is `gh-post.sh sub-issue <umbrella> <N|owner/repo#n>` (`skills/procedures/github-writes.md`; what it is,
  `skills/glossary/mechanics/sub-issue-link.md`).
- **A fold is a new slice, never a widening of a live one**, since a fold is bulk new work rather than one
  named path, and growing a dispatched slice's scope by a widening nobody AUTHORIZED simply is the divergence
  the dispatcher polls for (`skills/glossary/vocabulary/divergence.md`).
- **That rule is about SCOPE, and reading it as *a live brief cannot be touched* is how a one-line correction
  turns into a killed agent.** A live slice whose brief states a wrong **fact** — a number, a path, a name —
  has not grown and is not diverging; it is working correctly to a premise that is wrong, and the answer is a
  message to the agent carrying the corrected value. Reserve the stop for the case this rule actually
  describes, where the scope itself has moved.

## Where folded work goes — merge surface outranks slice cohesion

One ordered criterion, ordered rather than balanced: **merge surface first, slice cohesion only as a
tiebreaker between placements with the same merge surface.** Cohesion putting an item with the live slice that
owns its module loses to a merge surface forty files wide.

**Churn discovered mid-arc goes in a serial wave — one slice, nothing else in flight.** Parallel slices fork
from different bases, so a large-footprint change beside them merges textually clean and semantically wrong;
and where the shared shape is a **runtime string** — a query key, a table name, a route, a config key — it
does not fail to compile at all, splitting one cache entry into two while every gate stays green.

**Nothing folded ever joins a wave already dispatched, whatever its size** — a fold is bulk new work rather
than the one named path a dispatcher can grant onto a live fence. A small fold is fine in the *next* wave,
never the live one.

## Rewriting the plan

**The umbrella (`skills/glossary/vocabulary/umbrella.md`) issue body carries the live remaining plan,
rewritten every cycle** — state, not history, at the depth `skills/orchestrate/SKILL.md`'s *Two grounding
depths* assigns, and `/pipeline:write-issue`'s forward-facing rule applies to every rewrite.
**The body holds that plan and nothing parked beside it: every finding leaves a cycle as a checklist line, a
linked *Adjacent* issue, a settle recorded with what it rests on, or a setup-debt item carried in that
cycle's comment for `/pipeline:health`**, since the loop's own last act closes
this issue and nothing reads a closed issue again — **so a finding the body carries that none of the four
owns makes the remaining plan NOT empty**, and the termination test reads it that way.
**One comment per completed increment records what landed, what it invalidated, that cycle's two *Adjacent*
numbers, its setup-debt items carried for `/pipeline:health`, and that cycle's RATE**: comments the history,
the body the state — and the numbers belong there because the age of the oldest is counted in those comments.

**The rate is four more numbers — filed this cycle, PLAN closes this cycle, SELF-GENERATED closes this cycle,
and the NET, which is FILED MINUS PLAN CLOSES, so a positive net is the backlog GROWING against the plan and a
negative one is it shrinking.** Write the sign out that way in the comment rather than leaving the subtraction
to be inferred.

**The two close counts are different POPULATIONS, and keeping them apart is the whole of why there are two.**
**PLAN closes** are the leaves the plan was filed for — the checklist lines and sub-issues this cycle landed,
which the rewritten body above already holds, so take that count from there. **SELF-GENERATED closes** are
items this arc itself filed and has since closed, out of the population item 8 walks. Added together, an arc
that only ever works on its own findings closes as many as it files and scores its healthiest cycle while the
plan has not moved; kept apart, that arc nets its filed count every cycle it files, where the single
subtraction scored it negative and `skills/orchestrate/SKILL.md`'s fifth exit never fired. **That exit's
*only while items are still Adjacent* condition is untouched and still gates it**, so an arc whose own filings
have all closed is exempt exactly as it was — the condition rations the exit, and this split only decides what
the net counts. **Record the self-generated count all the same** — an arc closing what it found is doing real
work, and leaving the number out would say it did none.

**Filed runs over the population item 8 walks** — every issue filed out of this arc, this loop's own
*Adjacent* filings and its dispatchers' alike — since a *filed* count drawn narrower than the count subtracted
from it scores a cycle flat while the level it is meant to explain climbs. **The window is the same for all
three: since the previous increment comment**, so each is what happened since then and never how many stand
closed in total, a running total being a subtrahend that grows forever and
reports a backlog shrinking while it grows. **Write all four every cycle even where the arc filed nothing and
closed nothing**, since a level and an age say how much is standing and how long it has stood but never which
way it is moving, and that exit reads the rate rather than the level.

**The body carries one more piece of arc state, and the loop is the only pass positioned to hold it: the arc's
contract-seam map, a running union rather than a per-cycle re-derivation.** Seed it from the issue body's
`Seams` field, grow it with each cycle's breakdown, keep it in the **body** beside the plan, never assembled
from the comment thread; a closed seam leaves it and *The seam map* records why.

Read the issue with `gh issue view <N> --comments`. Post each increment comment with
`gh-post.sh comment issue <N> --key cycle/<N>/<landed-pr> --body-file <file>`
(`skills/procedures/github-writes.md`), the landed PR keeping each cycle's comment its own, since the counts
above read across them; **a cycle that landed several PRs takes the lowest-numbered**, so a re-run derives
the same key. Write the rewritten body through the `gh api` REST endpoint with a body read from a
file by `-F`, never `-f` (`skills/glossary/mechanics/gh-api-file-body.md`).

**In-chat, with no issue,** the plan and the seam map are **restated in full each cycle** rather than referred
back to; past roughly two increments, file an umbrella.
