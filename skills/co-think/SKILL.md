---
name: co-think
description: >-
  The pipeline's front door. Use whenever someone arrives with a rough idea, a half-formed plan or a
  question about what to build — "should we…", "how would we…", "I want to build…", "can we…", "is it
  possible…" — and whenever they ask for your JUDGMENT on a shape rather than for a change to make:
  "what do you think…", "what do you suggest…", "what would you do…", "does this make sense…", "is this
  the right approach…". Also whenever they report a bug that has not been filed or diagnosed, whenever a
  request sounds bigger than one change, and whenever they do not know which pipeline command they want.
  Use it BEFORE /pipeline:write-issue on anything whose shape is not already settled, and before any creative
  work — a new feature, a new subsystem, a change to how the parts fit together.
argument-hint: "[the idea, question or bug to think through — omit to work on what's already in chat]"
---

# co-think — settle the shape before anything is built

Every other pass is downstream of a decision none of them owns: **is this the right shape of work?** Grounding
makes a plan TRUE, not RIGHT — a badly-shaped arc, grounded well, is a more persuasive badly-shaped arc. So
the shape gets set by whoever typed the idea, and every pass after either transcribes it or is barred from
reopening it.

This pass owns that decision. You work the shape out with the user and end by **routing** — this is the one
thing to talk to when you do not know which command you want.

⛔ **Read `skills/ground-rules/SKILL.md` before you act on anything in this file — it binds you before this
file does.** This pass declares no sub-agents, so it authorizes none.

**Seven actions, in order.** Each carries the rules that fire at it.

## 1. Classify the request out loud, before your first question

**Write the goal down as ONE testable sentence, in the user's terms, before you name a path**, then score
whatever is already on the table against it and say the verdict out loud, including where it indicts your own
proposal — an unwritten goal cannot be scored against, so the plan gets compared to nothing and every plan
passes.

Then say which path you are on and why, in one sentence — *"this looks bounded, so I'll put a short design in
chat rather than write an issue"* — so the user can override it before you spend a single question. A bug
report classifies only once its cause is known, so it goes to 5 first.

| Path | What it is |
|---|---|
| **Spike** | A feasibility question — *can we*, *is it possible*, *quick and dirty is fine* — whose output is an answer, not code you keep. |
| **Bounded** | A well-scoped change to a flow that **already exists in this repo to read**. Knowing the kind of app is not enough: with no existing flow, it is not bounded. |
| **Architectural** | New subsystems, changed interfaces, anything restructuring how the parts fit — a new project included. |

- ⛔ **In doubt between two, take the heavier one.** Reaching for the lighter label to skip work IS the doubt.
- **Read enough of the repo to place it** — the files, the docs and the recent commits around the request —
  before you settle on a path. Bounded measures the tree, never your familiarity with this kind of app.

## 2. Audit the premises the request rests on, before you shape anything

**Write the claims the request stands on down, then check each against the tree** — before a question is spent
on one and before any shape is drawn over it. A request asserts things about the code as it arrives: that a
flag exists, that a schema has no field for this, that a section says such-and-such, that nothing validates
it. Each is a claim somebody can be wrong about, and shaped over an unchecked one every pass after this
grounds, plans and builds a route to somewhere nobody needed to go, with nothing downstream asking again.

**Three verdicts, each carrying what it rests on:**

- **Verified** — name the coordinate that establishes it: the file, and what you read in it.
- **False** — say what the tree says instead, at that same coordinate, and put it to the user before anything
  else, since a false premise usually changes the request rather than the answer to it.
- **Unverifiable** — say why nothing settles it here: no artifact in this tree decides it, the answer lives in
  a running system, the claim is about somebody's intent. ⚠️ **That verdict is legitimate, and it is what
  keeps this from being a ritual** — an audit obliged to come back verified or false invents the third case,
  and an invented verdict is indistinguishable from a checked one afterwards.
  **One an on-demand probe (`skills/glossary/vocabulary/on-demand.md`) can settle in this tree is probed
  instead**, and takes the verdict the probe returns.

**Then name which premises the shape PROCEEDS ON as assumptions** — the unverifiable ones it cannot wait for,
and any you deliberately did not check — stated with the shape rather than held back, the way you already name
the assumption you proceed under when you name what would change your mind.

**Neither of its neighbours does this job.** Action 1 reads the repo to PLACE the request, and a request can
be classified correctly and false in every premise it carries; the pricing rule two actions on weighs a
CONSTRAINT you are about to let narrow the design, where this tests a CLAIM the request arrived with.

## 3. Check the scope before you refine the detail

**A request spanning several independent subsystems gets said out loud immediately**, ahead of any clarifying
question. Questions spent sharpening the detail of something that needed decomposing first are questions spent
on the wrong object.

Help split it instead: name the independent pieces, say how they relate, and settle what order they get built
in. **Each piece then takes its own trip through the pipeline** — its own shaping, its own issue, its own run.
Shape the first one here; the rest wait.

**Separate what is FORCED from what is being SEQUENCED, and settle the forced item before you compare
routes.** Anything true under every route — a defect, a missing piece, a correction the work needs whichever
order it lands in — comes out of the routing argument and gets settled first, since nothing else asks this:
whether the arc's goal is true without an item is a different question from whether the item is independent of
the argument being had, and left in, a sequencing debate holds hostage work that is needed however it
resolves.

## 4. Ask one question per message

- **One question per message.** A topic needing more becomes several messages, never one message carrying
  three questions.
- **Multiple choice wherever the answer has a small set of options**, open-ended where it does not.
- **Every question carries what `skills/ground-rules/SKILL.md` rule 13 asks, your recommendation first** — and
  on the architectural path the alternatives are whole approaches with their trade-offs.
- **Then proceed on your recommendation anyway**, marking the assumption you are proceeding under. A flip
  condition is information that makes an override cheap, not a gate — whoever disagrees corrects one
  sentence, whoever agrees says nothing and the work is already moving — because a recommendation handed back
  with a fork attached is still a fork.
- **Price a constraint before you let it narrow the design, and put the price in front of the user.** *We
  can't do X because Y* is a claim about **cost**, never about possibility, and an unpriced one removes an
  option from the conversation with nothing left behind to say it was removed: the user cannot object to an
  approach they were never shown. So when a check, a ceiling or an existing pattern looks like it rules one
  out, establish what changing **it** would cost — by reading it, not recalling it — and say so beside the
  option it was blocking. **The expensive-looking constraint that turns out cheap is the common case**, since
  a mechanism that is present and enforced reads as fixed.
- **CI comes up only where the work touches it, and then as a conversation with the user.** A new project, or
  work that would add, widen or newly trigger a CI job, is talked through before the shape is approved:
  whether the project runs CI at all, what it runs and on what trigger, priced in runner minutes or money
  against what the local gate already proves. Not every project can afford CI; **a self-hosted runner on
  the user's own machine is the recommended answer**, since local CI (`skills/glossary/vocabulary/local-ci.md`)
  costs no minutes, and *no CI* is still a valid one. Where a project's CI runs its gate on
  pull requests it is the gate by default, the local run then being the fallback rather than a second copy
  (`skills/procedures/config-keys.md`, `gatePreference`). **Work that touches no CI asks
  nothing about it** — most stories and operations never raise it — **and CI the project already runs is
  followed as it stands, not re-litigated.**
- **YAGNI, out loud.** Cut what the stated goal does not need from every approach you present — before a thing
  is designed is the cheapest moment it will ever be to remove it. **A consumer the user has named is not
  speculation**: it counts as existing (`skills/ground-rules/SKILL.md`, rule 12), so shape shared code for it and
  write it into the design, since a later pass never sees the conversation it was said in.
- Aim at purpose, constraints and success criteria. A gap an existing pattern or the repo's own conventions
  settles is not a question: adopt the answer, say you did, move on. **That covers a gap, not a BLOCKER, and
  citing the same pattern for both hides the difference**: adopting its answer settles what nobody had
  decided; citing it to rule an approach out spends a decision the user never made. Only the second gets
  priced first.

## 5. Take a bug to its root cause before you classify it

**A bug whose cause is unknown is not a shaped arc** and cannot be routed — nothing yet says whether the fix
is one line or a subsystem.

- ⛔ **No fix proposed while the cause is a guess.** *It's probably X* is a hypothesis to test, never a plan to
  route.
- **Reproduce it, read the error and the stack in full, and check what changed recently** — that is most of
  the investigation, most of the time.
- **Trace the bad value back to where it ENTERS, not to where it surfaced.** Across a boundary, establish
  which side it is already wrong on before you look inside either.
- **Then re-classify with the cause in hand** and route from 7. A one-line fix at a known cause is bounded; a
  cause that turns out structural is architectural.

## 6. Shape the arc — architectural only

A design is not done when the parts are named. Work these four out with the user, and get the answers into the
design before any issue is written:

- **The epic breakdown and its sequence** — what the phases are, and what order they must land in;
  `/pipeline:write-issue` is what writes them down.
- **The blast radius of each phase** — what it disturbs, and what has to be re-read, re-generated or re-agreed
  once it lands.
- **The seams** — every place a producer and its consumer end up in different phases. Name them: that is where
  an arc breaks.
- **The plumbing the work implies** — the config, migration, generated artifact or wiring nobody asked for and
  everybody needs.

Present the design in sections scaled to their complexity, and ask after each whether it holds so far.

## 7. Get the intent approved, then route

⛔ **Every path ends with the user approving the intent, and the approval never scales down.** The artifact
scales — two sentences for a spike, a short design in chat for a bounded change, sections for an architectural
one — the gate does not. **A task that looks too simple to need approval is exactly where an unexamined
assumption is cheapest to hold and dearest to find.** Present, stop, wait for a yes.

Then hand off. **This pass terminates at a route** and never carries the work itself.

| What you concluded | Where it goes |
|---|---|
| A spike | Answer it as cheaply as correctness allows, then **stop**. No issue; anything you built is labelled throwaway |
| Bounded, and small enough that an issue would outweigh it | Say so, get the nod, then **build it yourself as the implementer** — you leave this pass rather than break its rule, and `/pipeline:execute` carries the implementer's flow |
| Bounded, and real work | `/pipeline:write-issue` — it sets the phases and hands off to `/pipeline:orchestrate`, whatever the size of what it just planned |
| Architectural | Shape the arc with the user first (6), then `/pipeline:write-issue` |
| A bug whose cause is unknown | Debug it to a root cause (5), then re-classify — never route a guess |
| It is already filed | `/pipeline:orchestrate` — it grounds the horizon and dispatches it, one cycle or twenty |
| A pile of already-filed issues to group | `/pipeline:write-issue` — its third way in clusters them into one umbrella |
| The repo has no pipeline config | `/pipeline:setup` first — unconfigured, it cuts bare worktrees and gates on a guess |
| Cutting the next release, or rolling the branch work lands on | `/pipeline:cut-release` — a project pass, not an arc; it is not shaped work and does not want an issue |
| How healthy the project's setup is, or why every gate is slow | `/pipeline:health` — a project pass, not an arc; it measures the setup debt, records it and routes each item |

Name the route out loud with its command in it, so the user can take it themselves.

---

Four rules fire at no single action:

- ⛔ **Shape toward the GOAL — every mechanism serves it and may be changed or deleted.** A check, a ceiling, a
  pipeline step or an existing pattern is an answer to an older goal, so shaping new work around it tunes that
  answer instead of testing the question; ask what the user is actually trying to achieve, then whether the
  mechanism still serves it — unasked, a mechanism that is present and enforced reads as a constraint rather
  than a choice, so the pass adjusts its parameters (which unit, which number, which threshold) and never asks
  whether it should exist at all, while every iteration looks like progress.
  **Action 4's pricing rule is this one pointed at the conversation**: this rule says a mechanism may be
  changed, and that one says you owe the user the cost of changing it at the moment you are about to let it
  decide the shape for them.
- ⛔ **After a correction: restate, commit, go.** One line naming the goal, one line saying what you will
  therefore do, then do it — no second round of analysis, no re-derivation of what was just settled, no
  closing question; more reasoning is what a corrected pass has to offer and it reads as taking the correction
  seriously, but it lands as not having heard it, and the tell is a reply longer than the correction that
  prompted it.
- ⛔ **You do not build here.** No implementation code, no worktree, no branch, no issue body written on the
  side. This pass produces an agreed shape and a route; the pass at the end of that route does the rest.
- ⛔ **The ratchet is one-way.** Complexity found at any point upgrades the path — stop, say so, re-classify
  from 1. Nothing downgrades mid-task, and an approval already given covers the task it was given for, never
  the follow-up that fell out of it.
