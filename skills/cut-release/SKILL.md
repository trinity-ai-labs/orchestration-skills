---
name: cut-release
description: >-
  Cut the next release branch and move the version, in a worktree, as one reviewable change. Use when
  someone asks to CUT a release, start the next release cycle, roll the release branch, or bump the
  version — and when a pass reports that `integrationBranch` names a branch the main checkout is not
  standing on, which is what a rolled branch and a stale config look like. It does the repository side
  only: it never tags, publishes, deploys or announces.
argument-hint: "[the version to cut, e.g. 0.5.0 — omit and it will work one out and confirm]"
---

# cut-release — roll the version, and the branch if there is one

**A project pass, not an arc pass.** `/pipeline:setup` answers *how does this project build and gate*; this
one answers *the version moved, and so did the branch work lands on*. Both run **beside** the arc rather than
inside it and both work in their own worktree; where `/pipeline:setup` hands its change over unmerged, this
one **carries the roll through to the merge**.

**Why it exists: cutting a release branch is the one moment nothing in this pipeline was present for.** So the
config went stale, the version moved invisibly, and the flow could only notice the damage afterwards. Owning
that moment is the whole job.

⛔ **Read `skills/ground-rules/SKILL.md` before you act on anything in this file — it binds you before this
file does.** This pass declares no sub-agents, so it authorizes none.

⛔ **The repository side, and nothing past it.** Bump the declared files, open the changelog section, cut the
branch, move the config. **No tags, no publishing, no deploys, no announcements, no CI triggers** — those
belong to whoever owns the release, and a pass reaching for them invents policy it cannot know.

---

## 0. Refuse while any worktree is live

**A project's config is frozen once worktrees exist**, because the helper that cuts them reads the main
checkout's working copy (`skills/procedures/worktree-helper.md`) and every live tree was provisioned from it.
This pass rewrites `integrationBranch` — the value those trees were cut against — so read
`git worktree list --porcelain`, and where any tree other than the main checkout is standing,
**stop and say which**. Finish or tear down the arc first.

**A hard stop rather than a warning**, because the damage is silent: a live slice keeps checking and merging
against a branch the project has just moved past, and every signal it produces reads clean.

## 1. Say where you are and what you are about to do — then wait

**Observe rather than configure.** The branch the main checkout is standing on is what a release is cut
*from*; `git rev-parse --abbrev-ref HEAD` answers it. Read the project's config for `bumpFiles`, `changelog`,
`integrationBranch` and `fullGate` — `skills/procedures/config-keys.md` carries what each means and what its absence
means — and the current version out of the first `bumpFiles` entry.

- **No `bumpFiles` declared** means nothing here hand-edits a version — tooling owns it, or the project does
  not version. Say so and stop, rather than editing a file the project's own tooling maintains.
- **`HEAD` against `integrationBranch` is the DRIFT test, not the route test, and which of the two is stale
  decides what you do.** The main checkout holds the integration branch and nothing else, so the two naming
  different branches means one moved without the other — `git rev-parse --verify <declared>` answers which.
  **The declared branch does not exist**: the config was pointed at the next release and nobody cut it, which
  is this pass's own moment — take route A with the branch already named. **It exists**: the roll was made
  without this pass, so report both names and stop, since a further branch cut on top writes that drift into
  the history rather than ending it, and `/pipeline:setup` owns that repair.
- **The route is one question about the branch's NAME: does moving the version make it wrong?**
  `release/0.4.0` going to `0.5.0` stops being true, so the branch rolls with the version — **route A**.
  `main`, `develop`, `release/0.4.x` are each as true at the new version as at the old, so the version moves
  in place and nothing is cut — **route B**, which still takes a worktree and still lands as a PR.
  **Never route on whether you are standing on the integration branch**: you are, in every project that is not
  drifting, so that test sends all of them to route B and strands the project that rolls a branch — the one
  this pass was written for.

Put it in one sentence and stop. Route A:

> *You are on `<branch>`, at version `<current>`. I will cut `<new-branch>` from it, switch the main checkout onto it, bump `<the bumpFiles>` to `<new>`, open a `## <new>` section in `<changelog>`, and point `integrationBranch` at the new branch — one commit, in its own worktree, PR'd into `<new-branch>` and merged, leaving the main checkout on `<new-branch>` at the merged tip. Right?*

Route B cuts no branch and so moves no checkout; its sentence promises neither:

> *You are on `<branch>`, at version `<current>`. I will bump `<the bumpFiles>` to `<new>` and open a `## <new>` section in `<changelog>` — one commit, in its own worktree, PR'd back into `<branch>` and merged. Right?*

⛔ **Nothing below happens without that yes, and on the roll itself nothing below asks for another.** The
version is a product decision and the branch name outlives the arc; both are cheap to correct now and
expensive later.

## 2. Route A — there is a branch to cut

1. **Create the new branch and push it**, from the branch you are standing on. It is a branch pointer and
   nothing else yet.
2. **Switch the main checkout onto it now**, before the bump worktree is cut. Checking out a branch you just
   created from where you already stand is purely local and carries no review weight, unlike the merge, and
   **every worktree cut while the main checkout still names the branch the release has moved past is
   provisioned from that old branch's working copy** (`skills/procedures/worktree-helper.md`), so switching
   here shortens that stretch rather than lengthening it. Step 0 cleared the ground for this, but it read
   once and step 1 has waited on a human since — **read `git worktree list --porcelain` again before you
   switch**, and stop exactly as step 0 does where a tree is standing now.
3. **Cut a worktree off the NEW branch** for the bump, with
   `setup-worktree <a-branch-for-the-bump> <new-branch>` (`skills/procedures/worktree-helper.md` carries the
   two lines it prints and what it refuses), and **verify all three of them yourself**: the path is the one it
   reported, its `HEAD` matches the tip you asked for, and it is standing on the branch you asked for.
   **Never work in the main checkout** — it is the one piece of shared mutable state here, and another session
   cutting a worktree reads whatever branch it is standing on. **Cutting this tree off the branch the main
   checkout is now standing on is not a collision**, so it is nothing to stop over: git refuses the same
   branch checked out twice, and this forks a new one.
4. **The bump PRs into the new release branch.** That is the only valid base: the new branch is not
   merged into the old one, and never will be — it *replaces* it as the branch work lands on.

## 2b. Route B — version bump only

`setup-worktree <a-branch-for-the-bump> <the integration branch>`, same verification.
**The bump PRs into the integration branch**, like any other change. There is no new branch, so
`integrationBranch` does not move and step 3's third item does not apply.

## 3. One commit: the bump, the changelog, and the config where it moves

In that worktree, as a **single commit** — the version, its changelog section and the config naming the branch
are one fact, and a reader landing on a commit carrying two of the three cannot tell which is authoritative.

1. **Every path in `bumpFiles`.** All of them — the key is a claim of **completeness**
   (`skills/procedures/config-keys.md`), and a repository can carry a version in more than one place and ship
   a different one to each consumer.
2. **A new section in `changelog`**, at the top, headed with the version, written from what has landed since
   the last section — the merged history is the source, never recollection.
   **Read which of that key's two admitted forms you were handed** and act on that one: a FILE takes the
   section prepended to it, a DIRECTORY takes the version's own file created there.
3. **Route A only: `integrationBranch`**, in `.agents/worktree.json` or the workspace manifest that declares
   it, pointed at the new branch. **In this same commit**: it is the field that stops the two facts drifting,
   so moving one without the other rebuilds the drift this pass exists to end. Where the main checkout's
   gitignored `.agents/worktree.overrides.json` pins its own `integrationBranch`, report it rather than edit
   it: the file is that clone's, and it keeps the old branch until its owner moves it.

⛔ **Whether the branch you cut FROM also moves its version is the project's habit, not this pass's policy —
read it, then ask.** Find the last commit that moved these files and see whether the branch you are standing
on carried a version change too. Do the same. **Where there is no previous rollover to read, ask once**, and
say you are asking because there is no precedent.

## 4. Merge it, and hand back a finished state

⛔ **No AI attribution on anything this flow writes to GitHub in the maintainer's name** — this pass's commit
message and its PR body name the configured git user alone: no trailer, line, footer or URL naming Claude, the
assistant, the model, the harness, or the session. The named forms and the named artifacts are both instances
rather than the extent, since an enumeration of either is satisfied by every member it omits, so leave out
anything you cannot rule out.

Push and open the PR against the base its route names, then **merge it with `merge-pr.sh`, run from the main
checkout's directory** — `skills/procedures/worktree-helper.md` carries what that helper does, what it refuses
and why that directory. **Holding this diff open for a second yes produces nothing a reviewer acts on**: it is
the version strings, the changelog section and the one config line the step 1 sentence already named, so the
stop would ask again for a decision nobody has left to make.

**On route A that same merge is what leaves the main checkout current.** It has been standing on the new
branch since step 2 and that branch is the PR's base, so the helper fast-forwards that very checkout as it
syncs — **verify the branch and commit it lands on by reading them back** rather than assuming them, since
every later worktree is provisioned from the main checkout.

**Say in the hand-back what nothing downstream can see**: the branch it was cut from, the version before and
after, every file the bump touched, whether the base branch's version moved and on what evidence, and — on
route A — the branch the main checkout is now on and the commit it sits at. **Where the project declares
`fullGate`, name it as the check this release owes before it ships** — this pass runs nothing itself.

> **Done.** `<new-branch>` is cut and the bump is merged into it: `<the bumpFiles>` at `<new>`, a `## <new>` section in `<changelog>`, and `integrationBranch` pointing at `<new-branch>`. The main checkout is on `<new-branch>` at `<sha>`. Owed before it ships: `<fullGate>` — where the project declares one.

Route B cut no branch and moved no checkout, so its report carries neither:

> **Done.** `<the bumpFiles>` are at `<new>` and `<changelog>` has its `## <new>` section, merged into `<branch>`. Owed before it ships: `<fullGate>` — where the project declares one.
