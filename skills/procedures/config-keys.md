# The per-project config keys

Entry in `skills/procedures/SKILL.md`. **What each key in the project's config MEANS, and what its
absence means.** **The project's config is `<repo>/.agents/worktree.json` overlaid by its gitignored
`.agents/worktree.overrides.json`**, one clone's own values: a key there replaces the committed one WHOLE (an
`env` map too, never merged), an absent one falls through, and every reader means that merged view. Every
value is per-repo and underivable from the tree you stand in, so read both rather than inferring either:
`cat <repo>/.agents/worktree.json <repo>/.agents/worktree.overrides.json`. **Two keys are also
declared one level up, in a workspace's `.agents/workspace.json`** — `integrationBranch` and
`briefConventions`, each with its own entry below saying how the two layers combine; every other key is
the repo's own alone.

Each project declares its specifics in **its own repo**, so the config travels with the clone and is
reviewed alongside the change that alters it. **`setup-worktree` reads `envFiles`, `env` and `install`;
`remove-worktree` reads `reclaim.drop`; `merge-pr` reads `epicMerge` and `integrationBranch`** — the second
from `.agents/workspace.json` too, where a workspace declares one, which is the only key it looks for outside the repo's own config. Every
other key is read by a pass rather than by a helper. `skills/procedures/worktree-helper.md` carries which
copy of the two files a helper reads, and why a change to them cannot be exercised by the tree it is written in.

**What a seat DOES about a key is that seat's rule, not part of the key's meaning**, and it is written
where that reader acts.

**No config is a signal to ask, not to improvise.** The helper does not fail on a missing config: it
notes it on stderr and cuts a bare worktree — no env symlinks, no `node_modules` — so every check run in
that tree afterwards fails in the shape of a code bug, and the gate, the conventions and the framework
skills are all guesses on top of that. A repo can legitimately want none of this, which is why absence is
a question rather than a default.

## Where worktrees live

**`worktreeHome` is never read from the committed config**, whose paths follow every clone: it comes from the
overrides file, else from **`~/.agents/worktree.json`** — this machine's file for every repo, from which
nothing else is read. Absent from both, the platform default holds; `skills/procedures/worktree-helper.md`
carries the precedence and the refusals.

## The keys

- **`envFiles`** — gitignored env files to **symlink** from the main checkout into each worktree.
  ⚠️ One inode across every tree, so **nothing reachable through `envFiles` can hold a per-worktree
  value**, nor can the tracked config beside it; both fail by appearing to work.
- **`install`** — run in every new worktree, since worktrees never share `node_modules`. **Omit it, with
  `envFiles`, for a zero-dependency repo**: a guessed install command fails every setup.
- **`env`** — a map exported before the install runs, most usefully a shared build cache:
  `"env": {"TURBO_CACHE_DIR": "${TURBO_CACHE_DIR:-$HOME/.cache/<project>-turbo}"}`. Values are emitted
  unquoted, so a value may use shell expansion. ⚠️ **It covers the install step only.** A cache var the
  *gate* needs must live where **non-interactive** shells read it — a queued gate run, a `drain` and a
  dispatched agent all run in one — or it reaches your terminal and never a gated PR: `~/.zshenv`, not
  `~/.zshrc`.
  **Windows has no equivalent file**; set a real user environment variable (`setx VAR value`), `$PROFILE`
  being interactive-only and the same trap.
- **`gate`** — the boundary gate (build + test, none of it starting before the `preflight` below passes), run
  only at a boundary — a wave's end on an epic branch, an epic's close-out, a single-slice PR straight onto the
  integration branch, a gate a horizon's Gate line places, the integration gate — and never on a slice's PR into an epic
  branch. **It is the full gate wherever `fullGate` is absent**, and may be partial only
  where that key is declared.
- **`gatePreference`** — where a PR's gate runs: `"remote"` or `"local"`. **Absent means `"remote"`**, and the
  key is written only as `"local"`. **`remote` takes effect only where the project's CI runs its `gate` on pull
  requests to the PR's target**, observed at dispatch and never declared: a workflow under `.github/workflows/`
  at that target whose `on:` names `pull_request`, whose `branches`, where it lists any, match the target, and
  **whose `run:` steps contain the text of that PR's gate command** — `gate`, or `fullGate` on a promotion PR
  (`fullGate` below) — directly, or as the script that command invokes —
  read as a string match on the file and never as a claim about what a job's output proved.
  `pull_request_target`, which runs the base's code rather than the PR's, does not count, and **PR CI running
  something else — lint or typecheck alone, a different command — gates locally**, a miss costing only a local
  gate. There the PR's own
  CI checks at its head SHA are its gate, wherever that CI executes — GitHub-hosted, a paid provider's or a
  self-hosted machine alike — and no `gate` runs locally for that PR, **the local gate being the fallback
  where CI gives no answer for the head**. **It covers every gate that has a PR** — a single-slice PR's onto the
  integration branch, an epic close-out's, a wave branch's, a promotion PR's; **a gate with no PR — an epic
  tip's, a mid-arc integration gate, a `fullGate` run other than a promotion PR's — runs on CI only where, with
  the key absent, an existing trigger already runs that gate's command at the pushed commit it gates, and never on
  local CI** (`skills/glossary/vocabulary/local-ci.md`), and that commit's check runs
  are its verdict. **Everywhere else it runs on this machine, one at a time**, since a run started by hand or a
  new trigger needs the user's word (`skills/ground-rules/SKILL.md`, rule 14); the tip audit always runs here,
  its ticket being its record. **`"local"` is the opt-out**
  for a project whose CI runs its gate on PRs but that gates locally anyway, and a project whose PR CI runs no
  `gate` gates locally with the key absent. Local means the queue where `enqueue`/`drain` are declared and a hand run where they are not; the
  `preflight` is local wherever it is required (`preflight` below).
- **`fullGate`** — the project's full gate, declared only where `gate` is partial: the project's own `gate`
  decides what a diff can affect and prints that reach, and nothing in this flow maps paths to tests.
  **It is cold by meaning — the command reads no cache and no green store**, so a project writes it that way
  and no key switches a cache off. **Absent means `gate` IS the
  full gate, everywhere it runs, and nothing reads differently** — the default, and a settled answer rather
  than a gap. **Present, it is a promotion PR's gate (`skills/glossary/vocabulary/promotion-pr.md`), run by
  the project's CI, which chooses by the
  PR's base (`github.base_ref`); and it runs on a maintainer's ask, before a release or install, in place of `gate` at an
  epic's close-out where the epic moved the boundary (`skills/glossary/vocabulary/code-shape.md`), and as the
  cold command of a queued project's tip audit, and nowhere else**: every placed, integration and other close-out
  gate stays `gate`, a diff that moves the boundary reaching the whole suite through its split gate's own
  fallback, and a queued project gates `fullGate` runs in a
  `full` ticket mode. **Where there is no promotion PR** the rest of that list is the whole cadence. **A promotion
  PR whose CI runs only `gate` owes its `fullGate` as a PR-less run the maintainer starts**, the one
  `/pipeline:cut-release`'s hand-back names as owed before the release ships. **Where `fullGate` is declared, a PR workflow running its command, or a sweep
  `skills/procedures/code-shape.md` places under it, on PRs into the integration branch or an epic branch runs
  it off this cadence** — read off its `pull_request` trigger and `run:` steps as a string match, where neither
  a `branches` filter nor a `github.base_ref` condition keeps that step to promotion PRs. **A `fullGate` run on a maintainer's ask, or before a release, is one the maintainer starts**, run as a PR-less
  `full`-mode ticket, or by hand, in the epic worktree or a throwaway tree cut from the integration tip —
  never the main checkout.
- **`targetedTest`** — optional: a template using one of `{files}` (test file paths) or `{names}` (test
  names), values space-separated unless the template quotes them, running those tests in any language — e.g.
  `vitest run {files}`, `TEST_FILTER={names} ./run_tests`. **Absent means a targeted run is single test
  files, each run singly.**
- **`preflight`** — **every check of the gate that needs no product compile and no tests** —
  format-check + lint + typecheck, and whatever else the gate runs without building, configuring and code
  generation allowed — **no compile or test step of the gate starts before every one of these has passed, the
  gate holding no copy of it**, so a no-compile failure fails in seconds. **A slice is held to it green at the
  head it pushes, except under a remote gate on local CI (`skills/glossary/vocabulary/local-ci.md`), where it
  is optional**, that CI running it on this machine anyway. **Where it is the same command as `gate`**, the
  gate runs in seconds and the slice's preflight is that one check. It runs inside the project's `check` slot where a gate queue scaffolds one. **Equal to
  `gate` where the gate itself runs in seconds**, a correct answer rather than a missing tier. **Absent, a declared
  retired `scopedCheck` is read as the preflight** (the retired-name paragraph under the `autoMerge*` keys below).
  **A preflight stays fast by construction**: an unchanged tree skips it; an expensive step caches its verdict
  by content — the file, what it includes, the tool's version and its config — in a store every worktree
  shares, and never caches a failure; the gate's no-cache switch runs a cold preflight inside a cold gate; and
  a close-out, whose combined diff no slice's cache has seen, is its expensive case.
- **`format`** — the auto-formatter in *write* mode, run right before committing, the preflight only
  format-*checking*.
- **`enqueue` / `drain`** — how a PR is enqueued for gating, and how the queue is drained. **Both absent
  means the project has no queue**, which is a supported shape rather than a gap. **Present, they also carry
  the tip audit** as an `audit` ticket mode beside `default` and `full`, on wherever a queue exists, with no
  key of its own, its cold command as `skills/glossary/vocabulary/tip-audit.md` names it — and where no
  `fullGate` is declared, the one setup writes into the scaffolded queue script. **Under a `remote`
  `gatePreference` a PR's gate takes no ticket** — the CI on that PR queues its own runs — so a queue carries
  only what stays local there: the PR-less gates, the local fallback, and the `check` slot bounding
  concurrent preflights.
- **`frameworkSkills`** — `{skill, when}` pairs naming the framework skill each area opens with, so a
  brief can name one without anyone guessing the stack.
- **`briefConventions`** — the facts that change how THIS PIPELINE dispatches against this repo or gates
  it, baked into every dispatched brief: whether concurrent gating is parallel-safe here,
  how `gate` and `preflight` relate, how branches are named, what a PR targets, the order a change
  crossing a contract lands in. **General coding conventions are excluded BY NAME** — naming, layering,
  library usage, comment style — since a second copy of them here is what gets read instead of the
  agent guidance a diff is actually judged against (`skills/glossary/vocabulary/agent-guidance.md`), and
  the two drift with nothing comparing them. **How to read that guidance is excluded too**: every pass
  reads its routers and chapters itself (`skills/procedures/agent-guidance-layout.md`), so a key that
  re-teaches it is a second copy of that procedure. Point at the guidance, and declare only what a
  dispatch would get wrong without it.
- **`upstreamFindings`** — whether a finding may leave this project. `true` lets an arc's close-out file a
  pipeline finding against **the plugin's own repository**, resolved from `repository` in
  `.claude-plugin/plugin.json`. **Absent, `false`, or anything not exactly `true` means no** — a settled
  answer rather than an unasked question, the opposite of how `sharedResources` reads absence. **Omit
  it** unless the owner has decided to publish upstream: the plugin's tracker is public and most installs
  are not. **Where the resolved target IS the repository the arc is running in, the key does not apply
  and what the arc did not already close is filed** — it gates a crossing, and nothing crosses.
- **`noAttribution`** — `true` turns off the `Assisted-by` trailer `skills/ground-rules/SKILL.md` rule 17 puts on
  each agent-written commit, for a project whose own rules ban AI attribution. **Absent or `false` means commits
  are credited**; any other value reads as `true`, since a pushed trailer cannot be taken back. It governs that
  trailer alone: everything else rule 17 bans stays banned either way. **Turned on
  mid-epic, it does not strip the trailers already on that epic's commits**, which its squash still carries.
- **`integrationBranch`** — the branch this project's work lands on
  (`skills/glossary/vocabulary/integration-branch.md`): a **literal name, never a pattern**. `main` where
  work lands on the default branch, the live `release/x.y.z` where it lands on a release branch,
  `develop` under gitflow. **Nothing derives it** — a repository's DEFAULT branch is a different fact
  that coincides in some projects and not in others, and reading either off the other is wrong in
  whichever direction it is tried. A **workspace** declares it once in `.agents/workspace.json` for
  members that share one branch, and that answer wins over a member's own. **Absent is a settled
  answer**: `setup-worktree` checks nothing and `merge-pr` keeps its older squash test, so a project that
  never sets it behaves exactly as it did. ⚠️ **A project that MOVES this branch — cutting
  `release/0.5.0` once `0.4.0` ships — updates the key in the same PR that cuts it**, one reviewed line.
  The alternative is a pattern, and a pattern has to be resolved, which is inference again.
- **`briefConventions` in `.agents/workspace.json`** — the same narrow kind one level up, declared once
  for every member of a workspace: the conventions that hold across repos released together — branch
  naming, what a PR targets, the order a change crossing a repo boundary lands in. **Declared and
  human-reviewed exactly as `integrationBranch` is, never derived and never regenerated**, since a
  regenerated value carries whatever one machine's docs happened to say into every member's brief.
  **It is CONCATENATED with a member's own and never replaces it** — the workspace's text first, the
  repo's own second, and where the two seem to disagree the repo's own is the one to follow.
  **The two layers are independent, so each is carried wherever it exists**: this one alone reaches a
  member declaring none of its own, and absent it a member's own key is read exactly as it is in a repo
  with no workspace above it. It is read where a brief is composed, never by a helper.
- **`bumpFiles`** — every file whose version STRING moves when a change ships, as a claim of
  **completeness**: searching finds some, and nothing tells you the search found them all. ⚠️ **It answers
  WHICH, never WHETHER** — the decision to bump arrives from a person or a pass, and this only says
  where. Nothing here says a given task ships, and a project that versions at release time and one that
  versions per merge declare the same list. **Omit it where nothing hand-edits a version** — a project
  deriving its version from tags or commit messages has tooling that owns it, and editing a file there
  fights the tool.
- **`changelog`** — where a new version's changelog lands, in one of two admitted forms: **the one file a
  new section is prepended to**, or **the DIRECTORY a per-version file is created in**, for a project
  whose convention is one file per release. **Which of the two it is, is read off the value** — a file is
  prepended to, a directory gets the version's own file created in it — so a per-version convention
  declares the directory rather than the current version's file, which changes identity every release and
  drifts the moment the next one is cut, and rather than omitting the key, which leaves a step that has
  to be performed with nothing to act on. **Separate from `bumpFiles` because it is a different
  operation**: those have a string replaced, this has a section written, and one flat list of both invites
  a search for a version field to swap here, which either overwrites the last release's heading or
  reports success having done nothing. One path, not a list: a project needing several changelogs needs
  several versions, which is a different shape and is deliberately left undesigned.
- **`docsPaths`** — `{path, when}` pairs naming where documentation lives and **what kind of change makes
  each stale**, the same shape as `frameworkSkills`. It completes a rule that already ships: whoever
  changes behaviour is told to update the docs that change made stale, and told that searching for its
  own new identifiers comes back empty because user-facing prose carries none of them — and otherwise
  never told where to look instead. It also makes a per-doc verdict answerable rather than invented:
  *not affected — this slice moved a service boundary and no user-visible behaviour* is a judgement
  against a stated `when`. Two trees with different audiences are not interchangeable, and a bare list of
  paths makes every change scan both.
- **`epicMerge`** — `"merge"` (the default) or `"squash"`, read by `merge-pr` on every close-out. It
  governs exactly one merge — an epic branch collapsing back into the integration branch it was cut
  from — **and only where the head branch is not that integration branch**, which is what
  `integrationBranch` is read to establish. Absent, unreadable, unrecognised, or anything not exactly the
  lowercase `squash` means `merge`. **Omit it** unless the project wants one commit per arc. **A squash takes
  its message from the close-out PR** — the title with `(#<n>)` as the subject, the body as the body, then
  each distinct `Assisted-by` trailer the squashed commits carry — rather than from the
  repository's own squash-message setting.
  ⚠️ **Without `integrationBranch` declared this key does nothing wherever work lands on the default
  branch**: the older test asks whether the PR's base is the repository's default branch, which the
  genuine epic boundary fails in exactly those projects.
- **`autoMergeOntoIntegration`, `autoMergeOntoEpic`, `autoMergeEpicCloseOut`** — three booleans partitioning
  ONE question by the branch a PR **targets**: whether that merge happens as soon as this flow's own pipeline
  is satisfied, or is held until a human approves it explicitly. **All three gate the MERGE and nothing
  upstream of it** — a `false` leaves every review and every gate running exactly as they would have. Which
  key answers for which PR:
  - **`autoMergeOntoIntegration`** — a slice PR targeting the **integration branch**: a standalone
    single-slice arc's, and equally a slice of a multi-slice arc whose user asked it to merge as it lands
    rather than cut an epic branch. **Absent means `true`**, which is how this flow has always behaved.
  - **`autoMergeOntoEpic`** — a slice PR targeting an **epic branch**, so one of several children of that epic
    (`skills/glossary/vocabulary/epic-branch.md`). **Absent means `true`**, since nothing user-facing ships
    until the epic branch itself lands. ⚠️ **In an arc that cuts no epic branch no PR targets one, so this key
    governs nothing there** — holding slice merges onto the shared branch is `autoMergeOntoIntegration`'s.
  - **`autoMergeEpicCloseOut`** — an **epic branch's own close-out merge into the integration branch**.
    **Absent means `false`** — the one of the three whose absence HOLDS rather than merges, since this is the
    merge that actually puts the combined work on the shared branch.

  **A merge needs an exact `true`, and the one other thing that merges is a wholly ABSENT key on the two
  whose default is `true`** — so a present value that is neither exactly `true` nor exactly `false`, an
  unparseable config, or a `null` **holds**, on all three. Absence says nobody was asked and takes the key's
  stated default; an unreadable answer says somebody wrote something nothing can read, which is a different
  fact and resolves the other way, the merge being the irreversible direction and so the one worth making
  somebody affirm.

  **A retired name HOLDS until it is renamed**: where the config declares `autoMergeTrivial`, `autoMergeLeaves`
  or `autoMergeEpic`, the merge its replacement governs — `autoMergeOntoIntegration`'s, `autoMergeOntoEpic`'s
  and `autoMergeEpicCloseOut`'s respectively — is held whatever either key says, and the posture names the
  retired key, its replacement and *held*: *`autoMergeTrivial` retired → `autoMergeOntoIntegration` → held*.
  This is no alias, since that value is never honoured in the merging direction, and it holds for the
  unreadable answer's reason, since a project that set the old name to hold would otherwise merge on its
  replacement's absent default.
  **`scopedCheck` is the one retired name READ rather than held**: where `preflight` is absent, its value is
  read as the preflight, and the posture names it *`scopedCheck` retired → `preflight` → read*, since for a
  check running it is the safe direction, as holding is for a merge.

  ⚠️ **`autoMergeEpicCloseOut` is unrelated to `epicMerge` above, though both name the epic close-out**:
  `epicMerge` picks that one merge's MECHANICS — a squash or a real merge commit — and `merge-pr` reads it
  while performing the merge; `autoMergeEpicCloseOut` picks whether that merge happens without a human saying
  so, and is read **before** `merge-pr` is invoked at all, by a pass rather than by the helper. Either is set
  without the other, and setting one says nothing about the other.
- **`sharedResources`** — what the checks touch **outside** the worktree, and how each worktree gets its
  own: `{resource, isolatedBy}` entries. `resource` names the thing — a database, a Redis instance, a
  cache directory, a fixed port; `isolatedBy` names the project's mechanism *and the entry point it sits
  at*, **or why the resource does not CONTEND at all** — a content-addressed cache whose concurrent
  access is its designed mode is written as that fact — or an explicit `null` for one that is shared and
  stays shared, a real answer and the one saying this project's checks are not parallel-safe. **Both
  non-null forms read the same and `null` is the only value that narrows a wave**, so a resource nothing
  can corrupt is never written `null`, which would switch fan-out off for the whole project to protect
  it. **Three states, and the absent one is not the safe one:** **missing** means nobody has asked;
  **`[]`** means the checks touch nothing outside their own tree; **entries** answer it per resource.
  Never read absence as "nothing shared".

  **The key DECLARES; nothing here PROVISIONS**, and this plugin never calls a project's mechanism.
  Placement is the project's, at the entry point *every* invocation reaches — the test bootstrap, not the
  `gate` or `fullGate` command — since a verify bar routinely has one targeted test run (the project's
  `targetedTest` where declared, else single test files, each run singly). Two rules
  bind it:

  - **Take the worktree path from `git rev-parse --path-format=absolute --show-toplevel`, never `$PWD`.**
    A worktree entered through a symlink gives `$PWD` the link's spelling and `rev-parse` the real one:
    one directory, two strings, two databases, visible only to string comparison.
  - **Where the resource is DURABLE, mark it with that path as you create it, and re-assert the mark on
    every run.** Postgres has `COMMENT ON DATABASE`, Redis a key in its keyspace, a cache directory a
    file inside it; a fixed port needs none. A dead worktree's resource is indistinguishable by name from
    a live one's; the mark is the only thing that attributes it, and re-assertion covers a crash between
    create and mark. An unmarked resource is out of scope for `reclaim` forever.

- **`reclaim`** — the project's own sweep for resources whose worktree is gone: `{report, drop}`, both
  naming commands **in that project**. `report` lists and deletes nothing; `drop` deletes. One object, so a
  config cannot ship a `drop` with no `report`. **Omit both where nothing durable is created** — a
  `sharedResources` of `[]`, or only non-durable entries; that absence is derived from a key already in
  the file, so this key has none of `sharedResources`' three-state reading.

  **`drop` runs automatically on every worktree removal.** `remove-worktree` runs it, from the main
  checkout, after the tree has left git's registry — which is what makes that checkout's resources dead by
  the classification below, so no second key is needed. It is best-effort: a `drop` that fails, is missing
  or is slow is reported and never fails the removal, and it also runs when the tree was already absent.
  `report` is still run at an arc's close-out, to read what the automatic sweeps left. A
  project that omits `reclaim` is unaffected, and **omitting it is the only way to opt out** — the helper
  takes no flag for it. A sweep one removal triggers may collect another session's genuinely dead
  resources, which is correct; keeping it off live ones is the rule below, and the helper does not
  re-implement it. The `drop` line is interpreted by the host's shell — bash where the helper is the
  `.sh` port, PowerShell where it is the `.ps1` — so write it as a single plain command invocation that
  is valid in both.

  **Adopting this on a project with a backlog: run `drop` by hand once first.** The first removal after
  the helper starts running it otherwise collects everything already accumulated, in the foreground, and
  where the helper is reached through a merge's close-out that is a merge held for the whole sweep. A drop
  that forces a checkpoint per resource (a database, say) can cost minutes each, so a backlog of hundreds
  is hours. Pay it once, off the merge path, and the automatic sweeps then have one tree's worth to do.

  **The plugin gives the RULE, never the data** — never hand a project's command a live worktree set,
  since an empty one read as "nothing is alive" licenses dropping every database on the box. It must
  satisfy:

  - **Liveness is git's registry minus `prunable`** — `git worktree list --porcelain`, never `test -d` (a
    `locked` worktree whose directory is gone is still live) and never a scan of the worktree home
    (`<home>/<project>/<leaf>`, `<home>/<workspace>/<leaf>/<repo>` and `WORKTREE_DEST` are all live
    layouts).
  - **Only resources whose mark names a worktree of THIS clone** — anything else is out of scope, not
    orphaned: another machine sharing the host is invisible to this registry.
  - **Enumerate the resources first, then the live set** — the other order makes a worktree created
    between the two reads a false positive.
  - **No authority means refuse** — outside a repo `git worktree list` fails, and an unobtainable or
    empty live set is a refusal, never an empty set.
  - **`report` prints counts — considered, in scope, live, dead** — a sweep that scanned nothing
    otherwise reads as a clean bill of health.

## Never give a worktree a shared `node_modules`

⚠️ A symlink to the main checkout's makes a by-hand install resolve through it and rebuild *that* tree
underneath every other live worktree. **A worktree is only isolated if its dependencies are. Pay the
install.** And only on the **filesystem** — `sharedResources` above is the rest of it.
