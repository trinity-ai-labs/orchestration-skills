# Playing a scenario

Reference for `skills/execute/references/dispatcher.md`, phase 3. **Read it when the work you are about to pass
carries a scenario** (`skills/glossary/vocabulary/scenario.md`) — in a slice's `Verify`, or beside a boundary in
the phase map. Work that carries none needs nothing here, and you never add one.

## Send a player

- **When: once the code is final** — your read done and every fix round in — **and before you raise the gate where
  one follows**, since an answer that sends the work back would spend that gate; under a remote gate, whose CI the
  push already started, at the head you will merge. Never while a ticket holds the tree frozen.
- **What it plays: what ships.** Build it the way the project's release does, read off its agent guidance and
  scripts, and make and start that build by `skills/procedures/running-a-change.md`, in its copy of the head and
  never in the tree that holds the work, whose env files the build would pick up. A port those steps have you serve runs the real software, such as a database
  or a queue, never a stand-in, and a step only a stand-in could answer is *could not be tried*. Hand over how to start the
  result, and remove the copy once the player has reported. Where those steps let no release build run, the answer is *could not be tried*, never a play on anything else.
- **Who: one fresh agent, never the builder, a reviewer, a fix agent or an earlier player of this work**, as each of
  those already knows what it expects to see. This pass declares it. It is of
  `skills/procedures/host-tools.md`'s dispatched reader type, its tier named at the spawn, and one player takes
  every scenario of that slice or boundary.
- **What you hand it: the scenarios word for word, how to start the product, a scratchpad, and the
  user's authorization of a real key or database quoted word for word, or the line *no real key or database is authorized*** — never the diff,
  the slice's brief, the PR or your own expectation.

## The brief — paste it, filling the brackets

> You are trying a product as the person who uses it. First read `skills/ground-rules/SKILL.md` at `<absolute path>`. You are the last agent in this chain: dispatch nothing.
>
> **Start it:** `<the command, address or path, and the state it starts in>`
> **Try each of these, in order:** `<the scenarios, word for word>`
> **Real keys and databases:** `<the user's words authorizing one, quoted, or: no real key or database is authorized>`
>
> - Do what a person would, through what the product shows them, and go by what you see. Open no source file, diff, issue or PR, and never reach past the product into its code or its stored data.
> - Open pages only in a browser with a fresh profile, holding no login of the user's. With none to be had, a scenario that needs a page could not be tried.
> - Edit nothing, commit nothing, post nothing and file nothing. Put screenshots and logs in `<scratchpad>`, and stop what you started, by its exact pid.
> - Give each scenario exactly one answer:
>   - **Worked** — you reached the end it describes; show the last step, as a screenshot or the output itself.
>   - **Did not work** — the product did something else; say at which step, and show what happened instead.
>   - **Could not be tried** — a tool, an access or a state you lack stopped you, or a step you could not make happen; say which, and how far you got. Never count it as worked, and never swap in an easier step.
> - Anything else that looked wrong on the way gets one line. Do not go looking for more.

## Act on the answer

**Write the answers down first**, in one comment naming the head SHA the player ran and each scenario with its
answer and what was shown: `gh-post.sh comment <pr|issue> <n> --key scenario/<leaf>/<head-sha> --body-file <file>`
(`skills/procedures/github-writes.md`), `<leaf>` being that of the branch played — on the slice's or the close-out
PR, and for a boundary with no PR of its own on the umbrella, or in the restated plan where there is no issue.

- **Worked** passes that scenario. An answer that shows no last step is not one: send a player again.
- **Did not work** sends the work back: a fix agent, by the PR review loop
  (`skills/execute/references/reviewing.md`), then every scenario there again with one new player, since the fix
  moved the code under them all. It counts toward that work's fix rounds. **Where the scenario is what was
  wrong, correct it where the plan holds it, with the reason beside it, and play it as corrected** — never
  drop it.
- **Could not be tried** holds the work and goes to the user, with what stopped it and
  `skills/ground-rules/SKILL.md` rule 13's recommendation and alternatives: supply what was missing, try it
  themselves, or let the work through untried. **Only the user's own word lets it through**, quoted in that
  comment, which still reads *could not be tried*. Carry on with whatever does not wait on it.

**A slice's or a close-out's answer covers the head it names, and any later commit there but one touching only
tests or docs ends it**, so the scenarios are played again; hold the tick's base merge out of a close-out's tree
from the play until the merge, or each tick costs another play. **A phase end's is owed once**: a fix to that
phase before the next one starts reopens it, a later phase's commits and a base merge never do.
**Every answer covers the scenario's words as they were played too**: one written, reworded or named to be played
again since is owed a play, whether or not a commit followed.

**The user's word letting a scenario through untried outlasts those commits**: quote it again beside each new head
and neither play that scenario nor ask again, until what stopped it is gone or a rewording changes what it asks.

⛔ **Nothing passes with a scenario nobody played and the user has not let through, whatever lighter route the work takes** — no review pass, a
docs-only gate, a merge as it goes, a one-line fix.
