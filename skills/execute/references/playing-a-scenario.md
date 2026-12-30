# Playing a scenario

Reference for `skills/execute/references/dispatcher.md`, phase 3. **Read it when the work you are about to pass
carries a scenario** (`skills/glossary/vocabulary/scenario.md`) — in a slice's `Verify`, or beside a boundary in
the phase map. Work that carries none needs nothing here, and you never add one.

## Send a player

- **When: once the code is final** — your read done and every fix round in — **and before the gate where one
  follows**, since an answer that sends the work back would spend that gate. Never while a ticket holds the tree
  frozen.
- **What it plays: what ships.** Build it the way the project's release does, read off its agent guidance and
  scripts, in the tree that holds the work, and hand over how to start the result. Where no release build can be
  made here, the answer is *could not be tried*, never a play on a development build, a fake or a stub.
- **Who: one fresh agent, never a fork, never the builder, and never a reviewer, a fix agent or an earlier player
  of this work**, as each of those already knows what it expects to see. This pass declares it. It is of
  `skills/procedures/host-tools.md`'s dispatched reader type, its tier named at the spawn, and one player takes
  every scenario of that slice or boundary.
- **What you hand it: the scenarios word for word, how to start the product, and a scratchpad** — never the diff,
  the slice's brief, the PR or your own expectation.

**The player is held to the pipeline's rule on real keys and real databases, as any agent that runs a change
is**, so what you hand it starts against neither unless that rule lets it.

## The brief — paste it, filling the brackets

> You are trying a product as the person who uses it. First read `skills/ground-rules/SKILL.md` at `<absolute path>`. You are the last agent in this chain: dispatch nothing.
>
> **Start it:** `<the command, address or path, and the state it starts in>`
> **Try each of these, in order:** `<the scenarios, word for word>`
>
> - Do what a person would, through what the product shows them, and go by what you see. Open no source file, diff, issue or PR, and never reach past the product into its code or its stored data.
> - Edit nothing, commit nothing, post nothing and file nothing. Put screenshots and logs in `<scratchpad>`, and stop what you started, by its exact pid.
> - Give each scenario exactly one answer:
>   - **Worked** — you reached the end it describes; show the last step, as a screenshot or the output itself.
>   - **Did not work** — the product did something else; say at which step, and show what happened instead.
>   - **Could not be tried** — a tool, an access or a state you lack stopped you, or a step you could not make happen; say which, and how far you got. Never count it as worked, and never swap in an easier step.
> - Anything else that looked wrong on the way gets one line. Do not go looking for more.

## Act on the answer

**Write the answers down first**, in one comment naming the head SHA the player ran and each scenario with its
answer and what was shown: `gh-post.sh comment <pr|issue> <n> --key scenario/<leaf>/<head-sha> --body-file <file>`
(`skills/procedures/github-writes.md`), on the slice's or the close-out PR, and for the end of an earlier phase on
the umbrella, `<leaf>` being that of the branch played.

- **Worked** passes that scenario. An answer that shows no last step is not one: send a player again.
- **Did not work** sends the work back: a fix agent, by the PR review loop
  (`skills/execute/references/reviewing.md`), then that scenario again with a new player. It counts toward that
  slice's fix rounds. **Where the scenario is what was wrong, correct it where the plan holds it, with the reason
  beside it, and play it as corrected** — never drop it.
- **Could not be tried** holds the work and goes to the user, with what stopped it and
  `skills/ground-rules/SKILL.md` rule 13's recommendation and alternatives: supply what was missing, try it
  themselves, or let the work through untried. **Only the user's own word lets it through**, quoted in that
  comment, which still reads *could not be tried*. Carry on with whatever does not wait on it.

**An answer covers the head it names.** A later commit that touches only tests or docs leaves it standing; after
any other, a fix round or a base merge included, that scenario is played again.

⛔ **Nothing passes with a scenario nobody played, whatever lighter route the work takes** — no review pass, a
docs-only gate, a merge as it goes, a one-line fix. The player's report is the only thing that counts as a play:
never the builder's hand check, a green gate, or your own reading of the diff.
