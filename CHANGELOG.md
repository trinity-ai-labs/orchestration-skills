# Changelog

Versions are the `version` field in `.claude-plugin/plugin.json` and `.codex-plugin/plugin.json`, which must agree — the repo's gate fails when they do not. Because that field is set, an installed plugin only picks up changes when it **changes** — pushing to `main` alone ships nothing. CI enforces the bump.

## 5.35.0

- **Two orchestrators can work toward one release**, on one machine or two, without redoing, undoing or blocking
  each other's work. Tell each that the other is there; it also looks for the other's entry on the umbrella every
  cycle. What changes is in one new reference, `skills/orchestrate/references/sharing-a-release.md`, opened only
  then; a run on its own reads one pointer more and works as before.
- **Each writes down what it has** in one comment of its own on the umbrella, before it starts: pieces, areas,
  files, what joined and what you decided. They message each other directly where the host allows it, and the
  comment is updated either way. Where one goes silent, only you hand its work to the other.
- **One of the two lands the release**: the one you name, or else the one already at work. It alone rewrites the
  umbrella body, runs every gate (one per wave, over both orchestrators' pieces) and closes out. They take turns
  on the epic branch, each hold carrying a time limit.
- **Your words are passed on verbatim.** Where your yes to something that cannot be undone reached one of them only
  through the other, it asks you itself; what you told it directly it does not ask again.
- `skills/procedures/host-tools.md` says how to reach another of your sessions on Claude Code. On Codex that is not
  established, so there the umbrella's comments carry it.
- **What it rests on:** two orchestrators on one release. Three or more is untried, and no run has followed this
  text yet.

## 5.34.0

- **Review uses the change, not only reads it.** Where a diff changes a screen or a command a person uses,
  `/pipeline:review` offers a **UI/UX lens**: where behaviour changes it walks the change as an impatient person
  would (twice, two windows, halfway, a bad connection, narrow, keyboard only), and where only looks change it
  compares each touched state before and after. With no epic branch it runs on the slice itself.
- **Correctness tries to get through** where a diff touches who may do what, sign-in, money, deleting a person's
  work or anything that answers calls from the network, pairing each refusal with its control. It also traces
  boundary inputs through every entry point, efficiency looks for unbounded data, missing timeouts and leaks by
  name, the goal reader compares a new surface with its siblings, and each reviewer reports what it could not run.
- **A change run to review it touches nothing real.** No real key or database unless you authorized that one by
  name; it runs in a copy, from an emptied environment, its settings checked before anything starts (new ground
  rule 16 and `skills/procedures/running-a-change.md`).
- **Scenarios.** A plan may give a slice or a boundary a scenario: where a person starts, what they do, what
  they should see. A fresh agent plays it against a release build before the work passes and answers *worked*,
  *did not work* or *could not be tried*; the last holds the work until you supply what was missing, try it, or
  let it through. Most work has none.
- **Stalls and blocks surface sooner.** A slice stops after three fix rounds or the same failure twice; a
  blocked agent names the tool, access, service or secret it needs; a background wait is on the check itself,
  never a poll on its output; and an agent left waiting on a sleep or a poll is resumed.
- **Honest results.** A hand-back says what is not proven; no tool is told a missing runtime or platform is
  there; limits, prices, versions and packages are looked up and workflow actions pinned by commit SHA (new
  ground rule 15).
- **`merge-pr --no-sync`** closes a PR out without advancing the local base branch, for when another session
  owns the moves of the checkout standing on it. It is refused where a merge commit would switch the main
  checkout off the PR's head branch.
- **A gate with no PR can run on your CI** where a trigger you already have runs that gate's command at that
  commit, except on local CI; otherwise it runs on this machine, one at a time.
- **A consumer you have named counts as existing** when shared code is placed. Before a merge that leans on
  another arc still in flight, the dispatcher reads its diff or asks its owner, and it checks merged slices for
  a migration number or changelog line added twice.
- **What the blind test showed, and did not.** On a purpose-built app with planted faults, the UI/UX walk found
  one that no ordinary reader did (text typed while a slow message sends is wiped), in two of three runs, with
  no false alarms, at about ten minutes a run. A separate lens for getting past access rules found nothing the
  ordinary readers did not, and is not shipped. Comparing looks, and correctness's new line on access, are not
  measured.
- Contributor-only: the review fixture those comparisons ran on is in `scripts/review-fixture/`.

## 5.33.0

- **Gates sit at boundaries the plan names, never on every slice.** A slice runs no `gate` in any mode: it runs
  `preflight`, its own tests by name (`targetedTest` where declared) plus each test mocking or importing a
  module whose exports it changed, and the review pass, then merges into the epic branch. In-line mode, override
  mode and the per-slice gate ticket are gone, and so are the implementer's gate references
  (`implementer-gate.md`, `implementer-queue.md`); every gate is the dispatcher's.
- **`/pipeline:ground` places the gates.** Each horizon slice carries a new **Gate** field, its rule and its
  principle stated once in `skills/ground/references/slicing.md`: a slice only has to be correct for what it
  does, proven by its own tests; whether the pieces compose is the wave's gate, and whether it ships is the
  release's. Gates sit at the end of each wave on the epic branch (one `gate` over the combined tip before the
  next wave forks, a red searched among that wave's merges), the epic's close-out, the boundary PR onto the
  integration branch, a foundational change later slices build on, and a slice whose effect its own tests
  cannot reach. Every other slice reads `none — preflight + tests by name`, and a fix pushed onto a slice
  never re-gates it. `fullGate` stays at promotion and before a release.
- **The epic branch is the buffer branch.** Its glossary entry now says so: nothing on it ships until its
  boundary gate, which is what lets slices merge with no gate.
- **The epic default holds.** An arc of more than one item runs on an epic branch, and orchestrate and execute
  never drop it on their own; only the user asking for per-slice merges does.
- **CI follows the placement.** `gate` is now the boundary gate in `skills/procedures/config-keys.md`. Setup's
  drafted workflow runs `gate` on PRs into the integration branch and the preflight on every other PR, and
  `/pipeline:health`'s `Heavy suite on slice PRs` item now also flags a workflow running `gate` on slice PRs
  into an epic branch, setup offering the edit.

## 5.32.0

- **On demand is a defined term.** A new glossary entry (`skills/glossary/vocabulary/on-demand.md`) defines a
  check, probe, tool or test as on demand when it runs because work, an agent or the owner asks for it — work
  demand, agent demand, owner demand — and never on every gate, decided by its value rather than its speed and
  never wired into `gate` or `preflight`. Co-think's premise audit, ground's verify bar, the implementer, review's
  correctness, altitude and tests lenses, setup and health cite it; none restates it.
- **Probes keep what they learn as intent comments.** `skills/procedures/code-shape.md`'s *Recognising a missing
  tool* now says a probe that settles what a method does, or why, records it as an intent comment at that method
  in the same change, and one that contradicts an existing comment fixes it there; no test is committed for it.
  It also states the never-gated pattern once: an on-demand tool lives in the repository and runs when asked,
  its own fixture check being the only part a gate reaches.
- **Every area names its probe tool.** The test-type table gains a sixth column, **probe tool** — a command or a
  path, or `none — <reason>`, never blank — drafted by `/pipeline:setup`, a reconcile filling missing cells.
  `/pipeline:health` names `Missing tool: <area>` for a blank cell and `On demand in gate: <check>` for an
  on-demand check found in `gate` or `preflight`.
- **Pruning can move a test on demand.** *Pruning* gains that outcome beside deletion and merge, and two rules:
  a sweep is a map, not a verdict — open every file before deleting it — and a kept test takes its area's type.
  The tests lens proposes the move as a remedy.
- **`fullGate` runs on a maintainer's ask, no longer "on demand".** Every seat and doc that described when
  `fullGate` runs as on demand now says on a maintainer's ask, so the defined term never names a gate run. The
  config key list is unchanged.
- **Agents a workflow script starts check in the foreground.** `skills/procedures/host-tools.md`'s detached-command
  row gains the branch: an agent started by a workflow script's `agent()` call is never re-invoked by a
  backgrounded command's exit, so it runs every check in the foreground, every time, whatever a brief says. The
  dispatcher reads a hand-back saying it is waiting on a background run as stalled, and finishes the push and PR
  from the worktree or re-dispatches.

## 5.31.0

- **No new test is the default, and a test earns its place against both of its costs.** The *Test policy*
  (`skills/procedures/code-shape.md`) now keeps a guard only where the failure it catches is invisible while
  building and costly once shipped, priced on the pile it joins and on its own seconds over every gate it lives
  through. Each guard's justification is three items written on the PR — the failure, why it is invisible and
  costly, and its seconds per run — or it is not written. Visible behaviour is verified by a hand check while
  building, run once, reported and never committed; a guard is earned by recurrence in the history or by the
  owner's ask, and it pins a decision, so a change that trips it is a question to the owner. Verify bars accept
  none as an answer, and no template asks for a test count.
- **The tests lens replaces *Redundant or over-swept tests*, and its findings bind.** `/pipeline:review`'s tests
  lens (`skills/review/references/tests-lens.md`) starts each added test marked for deletion; the caller
  cannot reject its finding, and the merge waits until it closes by its class, as the *Test policy* says: a
  missing justification closes when one that holds is written on the PR, and a test the policy does not admit,
  of the wrong type for its row, or that re-measures closes only on deletion or an owner answer on record.
  A brief can scope the pass to named dimensions, and every slice that adds a test, on every branch type, runs
  the tests lens alone by default, on an epic branch the rest of review staying at the checkpoints and the
  close-out.
- **A per-area test-type table.** `/pipeline:setup` drafts it with the owner
  (`skills/setup/references/test-types.md`): per area, what must be right — with a default set from the money
  layer to parsers — the test type that brings value, whether it is checked by hand, and what is never
  committed. It is agent guidance in the project's tests chapter, never config; a reconcile drafts only missing
  rows. The tests lens judges a test's type against its row, and `/pipeline:health` names `Test types: <area>`
  or `Test types: no table` for a project with a test suite.
- **Heavy suites run on promotion only.** `fullGate` is now a promotion PR's gate — a PR whose base is a branch
  beyond the integration branch, a new glossary entry (`skills/glossary/vocabulary/promotion-pr.md`) — chosen by the project's CI from `github.base_ref`; setup's drafted runner
  workflow runs `gate` or `fullGate` by the PR's base, and remote-gate detection reads that PR's gate command.
  Setup flags a workflow running heavy suites on slice PRs and offers the split, and health names it as
  `Heavy suite on slice PRs: <workflow>`. No config key was added.
- **The measurement cache.** A measurement worth keeping is stored as its answer rather than re-asked by a test
  on every gate: a measuring tool run on demand, the stored rows stamped over the subject and the measuring
  code, and a milliseconds staleness check the gate runs on every change (`skills/procedures/code-shape.md`,
  *The measurement cache*). A probe you will want again becomes a validation tool, never a committed test; the
  tests lens raises a committed re-measurement as a finding, and health's `Prune candidates` marks one.
- **A reviewer reads another commit without moving the tree.** The reviewer brief now says the tree already is
  the PR's head, and any other commit is read with `git show <sha>:<path>` or `git diff <a> <b>`.

## 5.30.0

- **A runner on your own machine is now free in every sense the flow can see.** A new glossary entry, *local
  CI* (`skills/glossary/vocabulary/local-ci.md`), says when a CI job runs on a runner this machine's
  registration holds: the job's `runs-on` labels, the repository's runners from the Actions API, and the
  runner's `.runner` file. A runner that cannot be placed reads as not local, and a GitHub-hosted or paid one
  never is.
- **Under a remote gate on local CI the implementer's preflight is optional.** In-line and queue mode, and a
  remote gate on a hosted or paid runner, keep the pushed-head preflight as before, except where `preflight`
  is the same command as `gate` (below).
- **Ground rule 14 gains one exception.** A job on local CI that failed for infrastructure reasons with nothing
  in the code to fix is re-run once without asking, with `gh run rerun --failed`. That covers a session that
  never connected, a runner that dropped, or a cancellation or timeout before any test ran. It never applies
  after a test failure and never twice on one head. A fresh run, `gh workflow run`, an empty commit and a new or
  widened workflow still need the user's word.
- **Setup recommends the runner, and its drafted workflow fails fast.** Setup's CI-runner offer and co-think's
  CI bullet now put a self-hosted runner on the user's machine as the recommended answer. The offer is still
  priced and yes-gated, and a no is still complete. The drafted gate workflow runs the `preflight` as its own
  step before the `gate` step.
- **The brief composes where `preflight` is `gate`.** The gate mode's one run holds the pushed head: the in-line
  `gate`, the dispatcher's ticket, or the PR's CI. While building, the implementer runs only targeted sections,
  so a brief no longer says both "run it before pushing" and "run the gate once".
- **A check skipped because its skip names the run that already passed that tree reads as a pass** under a
  remote gate, rather than as no answer.

## 5.29.1

- **A project's runner install script is built from what that project needs, not from a fixed recipe.** Every
  script still registers, installs and starts the runner the same way; anything beyond that — removing macOS's
  `SessionCreate` from the service plist, writing the runner's `.path` from the login shell — goes in only where
  the project's gate (or another job meant for the runner) needs it, each such step commented with the need it
  answers. `skills/setup/references/ci-runner.md` now carries those as traps to check a project against rather
  than steps every script runs, and the local re-run that tells a runner's environment from the code happens
  where the first remote gate is red, rather than on every new runner.

## 5.29.0

- **The default gate changed for projects whose CI runs their gate on pull requests: a PR's gate is now its own CI.** A new
  key, `gatePreference` (`"remote"` or `"local"`), absent meaning remote wherever a workflow under
  `.github/workflows/` triggered on `pull_request` to the PR's target runs the project's `gate` (its command's
  text in a `run:` step, read off the file) — observed at dispatch, never declared. There
  no seat runs `gate` locally for a PR: the implementer runs `preflight`, pushes, opens its draft PR and hands
  back with no gate comment, nothing is enqueued, and the dispatcher waits on `gh pr checks --watch`. The
  verdict is the checks at the head SHA — green where at least one ran and every one that ran passed, red on
  any failure, which is fixed on the branch and is never a fallback trigger. **`"local"` is the opt-out**, for a
  project whose PR CI runs its gate that wants the local gate anyway; a project whose PR CI runs no `gate` (none, or lint or
  typecheck alone) gates locally exactly as before, with no key, and setup offers to have that workflow run
  `gate`.
- **The local gate is the fallback for no answer**: no check ran at the head, or none was picked up within two
  divergence ticks. Checks the draft skipped in a `ready_for_review` workflow stay gated by `merge-pr`'s
  ready-flip wait. Because `merge-pr` passes a PR with no checks, the dispatcher calls it only after it has seen
  a check run and pass at the head. PR-less gates — the mid-arc integration gate, the tip audit, `fullGate` —
  and the preflight stay local whatever the key says, and a queue under a remote gate carries only those, the
  fallback and the `check` slot.
- **A remote red whose failing tests pass when re-run by name locally at the same SHA is read first as the CI
  machine's environment**, reported with what differs, and stays red.
- **`/pipeline:setup` offers to stand up a self-hosted runner for the gate** where no workflow gates PRs, or
  where only paid hosted runners do — per repo or per workspace member, acting only on a yes. It writes a
  committed, project-owned `.github/scripts/install-<os>-runner.sh` (registration token through `gh api`, the
  runner's config and service install, a label, and on macOS an idempotent removal of the `SessionCreate` key
  `svc.sh install` writes, which would cut the runner off from the login Keychain), drafts a gate workflow on
  that label for review, and compares the first remote gate against a local run at the same SHA. The procedure
  is the new `skills/setup/references/ci-runner.md`. The gate rule itself never asks where a runner lives.

## 5.28.0

- **The preflight is held at the head an implementer pushes.** The bar was worded per commit, so with no
  commit hook it ran whenever an implementer remembered. It is now a goal stated once at the implementer seat:
  `preflight` green at the head you push, whatever runs per commit. A hook counts only where it runs the
  preflight over that head — git's `pre-commit`, the host's commit hook, or a new host turn-end hook row (a
  `Stop` / `SubagentStop` hook in Claude Code); where none does, the implementer runs it before pushing.
- **"The gate runs the preflight first" is a goal, not a step position**: no compile or test step of the gate
  starts before every no-compile check has passed.
- **A `check` slot beside the `gate` slot in the scaffolded `gate-slot.mjs`.** `--slot gate|check` (or
  `GATE_SLOT_NAME`), with `gate` still the default so every existing caller is unchanged. `check` holds 2 by
  default, a constant in the project's script; slot 0 keeps the un-suffixed lock path. Re-entrancy is
  one-directional: a gate holder's stamp satisfies a nested check, a check holder's never satisfies a gate.
  Locks are per project, and the reference names the gap that leaves: two projects' gates can run on one box
  at once. The script and the `--slot check` wrapper around the preflight script land together.
- **`/pipeline:setup` scaffolds the check slot, verifies it, and reconciles an older queue by reporting the
  patch.** Step 4 overlaps three wrapped preflights: two run and the third waits naming both holders. A
  reconcile reports a missing check slot, or two-way re-entrancy, as the newest delta with the patch text for
  the script and the wrapper together, and never flags the capacity number. No config key is added.
- **Readers aligned.** The dispatcher's `sharedResources` caveat now says a check slot bounds preflights at its
  capacity while two can still contend on a shared resource; the slot is called per-project rather than
  machine-wide throughout; and a merge into an epic branch takes no *integration* gate, a slice's own gate
  before its merge still required.

## 5.27.0

- **Worktrees can live on another drive, set once per machine.** `~/.agents/worktree.json` carries one key,
  `worktreeHome`, the home every repo's worktrees go under. Every helper, in both ports, resolves the home
  from `WORKTREE_HOME`, then `worktreeHome` in the repo's overrides file, then `~/.agents/worktree.json`,
  then the old default of `~/.worktrees` (`%LOCALAPPDATA%\wt` on Windows), and a leading `~` expands. A
  workspace member's trees skip the per-repo layer. `worktreeHome` in the committed `.agents/worktree.json`
  is not read. With neither file present, trees land where they did before.
- **A per-clone overrides file, `.agents/worktree.overrides.json`, gitignored.** It overlays the committed
  config key by key: a key it carries replaces the committed value whole, so an `env` map is replaced rather
  than merged, and a key it omits falls through. The helpers read it from the main checkout beside the
  config, and every pass that reads the project's config means the merged view. A tracked overrides file
  gets a warning and is still read. `/pipeline:setup` adds the line to `.gitignore` when it writes or
  reconciles the config.
- **An unreachable home is a refusal.** `setup-worktree` and `setup-workspace` exit `1` without creating
  anything when the home's parent does not exist, which is what an unmounted drive looks like. They name the
  path and the layer that set it. `remove-worktree`, and `merge-pr` through it, refuse before either
  `git worktree prune` while a home that the env or a file set does not exist, since that prune would drop the
  registration of every tree on the drive. An unreadable file that may set the home is also a refusal. New
  tables `worktree-home.tsv`, asked of every helper's copy in both ports, and `config-overlay.tsv` /
  `config-overlay-nested.tsv` pin the resolver and the overlay.

## 5.26.1

- **`merge-pr` waits for the CI that marking a draft ready starts.** A project whose CI skips drafts reported
  `SKIPPED` while the helper read the checks, and the real run started on the ready flip a second before the
  merge, so it finished after the merge had landed. Now both ports look at the checks the draft SKIPPED, and
  where one belongs to a workflow at the PR's head whose `pull_request` or `pull_request_target` types name
  `ready_for_review`, the PR is marked ready before the teardown. The helper waits a bounded two minutes for
  each such check to re-run, then on `gh pr checks --watch --fail-fast`, and merges only on green. A red,
  cancelled or still-pending check, a head that moved, or a check that never re-ran puts the PR back to draft
  and refuses with the worktree intact. A workflow that left no check on the head, such as one whose `paths:`
  the change misses, is never waited on. Where nothing qualifies, the order is unchanged and a skipped check
  stays a pass.
- **A passing CI re-run supersedes the failure before it.** Checks are read through
  `gh pr checks --json name,bucket,link,workflow,event` rather than the raw rollup, which can list one check
  once per run. gh keeps the latest run of each check, and its `bucket` alone decides the verdict:
  `pass` and `skipping` pass, and so does a PR with no checks. The head is also read on both sides of the
  checks. `scripts/port-cases/ci-verdict.tsv` now maps bucket to verdict, and three new tables cover the
  trigger read, the workflow's name and which skipped checks the flip re-runs.

## 5.26.0

- **`merge-pr` refuses a PR with a failing or pending CI check.** Before anything irreversible, both ports read
  the head commit and every check in its rollup, not only the required ones, and a check that has failed or not
  yet finished stops the run with exit `1`, the worktree intact and the PR still a draft, naming each check and
  its run URL. A pending check is not waited on: re-run once it settles. A PR with no checks passes, so a
  project that runs no CI merges as before. The merge is pinned to the head whose checks were read
  (`--match-head-commit`). The verdict per check is one predicate in each port, held together by the new
  `scripts/port-cases/ci-verdict.tsv`. A green gate comment over a red CI is no longer a green gate, in the
  dispatcher's verdict and its landing steps alike.
- **CI is the user's decision, priced.** `/pipeline:co-think` raises CI only where the work touches it — a new
  project, or work that would add, widen or newly trigger a job — and then as a conversation before the shape
  is approved, priced in runner minutes or money against what the local gate already proves; *no CI* is a
  valid answer, and CI a project already runs is followed as it stands. A new ground rule binds every seat: no
  seat creates or widens a CI workflow, or starts a CI run by hand, without the user's agreement.
  `/pipeline:write-issue` puts a CI change in the plan only with that decision and its price, grounding sends
  a slice needing an undecided job back to the plan, and `/pipeline:setup` asks once where a project has no CI
  rather than proposing one. No config key is added.
- **A test names what it catches and does not wait on the clock.** The *Test policy* gains two clauses: a
  permanent test names the failure it exists to catch, and a test waits on a condition rather than elapsed
  time by default, a genuinely needed timed wait carrying a written reason beside it. Passing serial re-runs
  prove nothing about a flaky test, since a timing flake surfaces under load. *Then its test* gains a last
  step: name what it catches and make it deterministic.

## 5.25.0

- **What each seat has open at each step is now a number the gate holds.** `scripts/seat-load.txt` lists, per
  seat, mode and step, the files that seat has open — the implementer, the dispatcher, each review-pass reader,
  the grounder and the orchestrator — and `scripts/check.sh` check 19 sums their words and fails a load above or
  below its recorded bound, or a listed file the seat's prose never sends it to. A change that grows a load raises
  its bound in the same PR and says why; one that shrinks a load lowers it.
- **Check 19 counts words the same on every platform.** It counts whitespace-separated tokens of each file read
  as UTF-8, in Python, rather than with `wc -w`, whose GNU and macOS builds disagree by several words a file —
  so a bound recorded on one machine no longer fails on another.
- **A hand-back is a short record, with its detail in one PR comment.** An implementer posts the detail — the
  per-doc verdicts, questions and answers, grants, repairs — as one comment on its own PR keyed
  `handback/<leaf>`, then returns only a six-field hand-back record naming that comment and every other address
  by URL. `/pipeline:review` reports to its caller in the same shape, and its posted review now carries all five
  parts: Goal, Applied, Rejected, Flagged and Verification. *Hand-back record* and *outcome record* each have a
  glossary entry.
- **Each `/pipeline:orchestrate` cycle starts from the artifacts.** The umbrella body, the outcome records, the
  grounding comments and the open PRs with the hand-back records and comments they name are what a cycle
  rebuilds its context from, never what it recalls of an earlier cycle, so the orchestrator stays small over a
  long arc.
- **The implementer reads a card, and each step's rules at that step.** `/pipeline:execute` routes the two roles:
  the dispatcher's material moved to its own reference, and `skills/execute/references/implementer.md` is the
  implementer's card, read whole before its first edit, with one reference per step or mode opened on reaching
  it. Every hard stop still stands on the spine at the step it binds. The implementer's load before its first
  edit falls from 15,306 to 6,559 words, as check 19 counts them, in in-line mode, and to 6,737 in queue mode.

## 5.24.0

- **`scopedCheck` is renamed `preflight`, and defined once.** The preflight is every check of the gate that
  needs no product compile and no tests — configuring and code generation allowed — which the gate runs first
  rather than holding a copy, so a no-compile failure fails in seconds, before any gate run. A config still
  declaring `scopedCheck` keeps working: where `preflight` is absent it is read as the preflight and reported as
  retired, the one retired name read rather than held, since running a check is the safe direction.
  `/pipeline:setup`'s verify step times the preflight on an unchanged tree and after a one-file edit, lists the
  gate's no-compile steps (one hidden inside a build target included), and flags a step the preflight omits or
  a preflight that compiles or runs tests, handing each to `/pipeline:health`, which gains a `Preflight cost`
  signal read from gate output and counted as debt past 60 seconds on a one-file edit. `merge-pr`'s mergeability
  step is now called a mergeability check; its behaviour is unchanged. Rename the key only once every install
  reading the config is on this release, since an older one reads no preflight from a config declaring only
  `preflight`.

## 5.23.2

- **Settled setup debt stops holding the `Setup debt` issue open.** `/pipeline:health` marks an item settled
  when its recommendation is to leave it, with the reason, keeping its value and trend; the issue closes once
  no item is unticked and reopens only when one appears. *Map coverage* is taken only where a test suite
  beyond the gate's checks exists, since a map has nothing to select without one.

## 5.23.1

- **`/pipeline:health` reads the repo's shape before its signals.** It opens with one line on the project's
  shape — its release units, its test suite beyond the gate's checks and its full-gate minutes — and lists every
  signal whose precondition is absent on a single "does not apply here" line instead of row by row, so a small
  single-product repo gets a short, honest report. `Hotspots` leaves out the declared `bumpFiles` and
  `changelog`, which every release touches by design, and a hotspot is an item only above half of the last 50
  merged PRs. No new config key.

## 5.23.0

- **The folder is the unit, and a split gate selects from structure.** Code sits in three layers — the core,
  components and release units — each declaring itself in a manifest in its own folder, with every test in its
  subject's folder. A structure-selected gate runs what the folders a change touches and the release units built
  from them reach, and only a change to its selection machinery moves the boundary; the domain map shrinks to an
  exception list. `/pipeline:setup` asks which parts ship on their own where a repo shows more than one product,
  and `/pipeline:health` reads new signals — release-unit and upward imports, misplaced tests, hotspots, the
  full-gate minute slope and whole-suite fallbacks — reading the tag rows by folder where selection comes
  from structure. Ground rule 12 is now "Code lands in its layer, then where its domain lives". No new
  config key ([#592](https://github.com/trinity-ai-labs/orchestration-skills/issues/592)).
- **A cold tip audit runs the whole tip off the critical path.** Every queued project gains an `audit` ticket
  mode: each time an integration or epic branch tip moves, the dispatcher enqueues one cold run of the whole
  suite in a throwaway tree of the runner's own, which gives way to every other ticket and records nothing when
  it does. Its command is `fullGate` where declared, otherwise `gate` with its task runner's cache switch, fixed
  at setup. A red audit is narrowed to the merge that caused it by re-running its failing tests by name from the
  last green audit forward; one failing there too is environmental and one passing everywhere is flaky, and
  neither is charged to a merge. The docs
  describe the arc's end state ([#593](https://github.com/trinity-ai-labs/orchestration-skills/issues/593)).

## 5.22.0

- **Fixes outside an epic share one gate.** A run of independent fixes landing straight on a release or
  integration branch merges its reviewed PRs onto one wave branch and gates that once, instead of a full gate
  per fix; the dispatcher keeps the live implementer set to what the host takes beside the runner and queues
  the rest.

## 5.21.0

- **Test runs take a minority of an arc's time.** A slice pays its scoped check, its own tests by name and one
  `gate` run on its PR. The suite baseline before dispatch is gone, the PR-less baseline ticket with it: a red
  is checked by re-running only the failing tests, by name, at the slice's fork point, and is the slice's only
  where they pass there. A merge into an epic branch takes no integration gate; the epic pays one gate at
  close-out, `gate` over its combined diff, a split gate's union of every domain it touched
  ([#584](https://github.com/trinity-ai-labs/orchestration-skills/issues/584)).
- **`fullGate` runs when the boundary moves, not on a schedule.** Where a project declares it, it runs on
  demand, before a release or install, and in place of `gate` at a close-out whose epic moved the boundary —
  the domain map or its checks, a shared-spine file, the toolchain or a lockfile — "moves the boundary", a
  term the glossary now defines. A split gate's loud fallback to the whole suite now also fires on an edit to
  the map or the toolchain, and `cut-release`'s report names `fullGate` as the check the release owes before
  it ships. No new config key ([#584](https://github.com/trinity-ai-labs/orchestration-skills/issues/584)).
- **A review checkpoint's fix agent runs the scoped check and the tests by name for what it touched**, never
  `gate`; the close-out gate reads its delta with the rest of the epic ([#584](https://github.com/trinity-ai-labs/orchestration-skills/issues/584)).
- **Pruning keeps the map green, and the engine is a sweep axis.** A test deletion updates the domain map and
  the test tags in the same change, and review's *Redundant or over-swept tests* dimension names both when it
  proposes one; the browser or engine a case runs in is a sweep axis like unit, theme and size, one by default
  ([#584](https://github.com/trinity-ai-labs/orchestration-skills/issues/584)).
- **`health` measures `Gate share`**: minutes in gate and test runs over an arc's wall-clock, read from the gate
  ledger, CI timestamps or gate logs and never by running anything, an item above 50% whose recommendation is
  the prune candidates first, then the cadence above ([#584](https://github.com/trinity-ai-labs/orchestration-skills/issues/584)).

## 5.20.0

- **The full gate runs at an epic's close-out only.** Where a project declares `fullGate`, it runs at the epic's
  close-out gate and on demand — a maintainer's ask, run in the epic worktree or a throwaway tree, never the
  main checkout: the per-merge and wave-end gates are gone, a standalone issue or an arc with no epic branch
  never runs it, a slice's suite baseline is skipped where a green gate verdict already covers the same tree and
  no `fullGate` is declared, and a gate tool's own self-checks run only on a change to that tool
  ([#578](https://github.com/trinity-ai-labs/orchestration-skills/issues/578)).
- **A new optional config key, `targetedTest`**: a command template using one of `{files}` or `{names}`, so an
  implementer's one targeted run works in any language; absent, it is single test files, each run singly.
  `setup` derives and confirms it ([#578](https://github.com/trinity-ai-labs/orchestration-skills/issues/578)).
- **Review checkpoints over the epic tip replace per-slice panels by default.** A review checkpoint is one
  `/pipeline:review` panel reading the epic's change since a base SHA, net of the base branch, onto an epic PR
  that opens as a draft at the first one: none mid-epic on an arc of four slices or fewer, otherwise after a
  contract seam or about every three to four merged slices, its fix agent gating its delta before the next
  slice forks. The close-out panel still reads the PR's whole diff with every dimension, and the ledger now
  holds that panel and the ready flip rather than the PR's open. A per-slice panel stays for seams, security,
  auth, data or irreversible work, and substantial work with no epic branch
  ([#578](https://github.com/trinity-ai-labs/orchestration-skills/issues/578)).
- **A test policy.** A permanent test is a guard, a check run once is a probe, and a bug earns a guard only when
  it is easy to reintroduce, would slip by unnoticed and is costly if shipped; an existing test is extended
  before a new one is added, one representative is the default — a sweep needs a written reason and runs only
  under `fullGate` where one is declared, on every gate otherwise — and a test that cannot fail or costs more
  than its bug is deleted. Rule 12 now asks for the cheapest level that exercises the seam, and a verify bar
  states the tests it adds or extends, the case count and each new guard's reason
  ([#579](https://github.com/trinity-ai-labs/orchestration-skills/issues/579)).
- **`review` gains a *Redundant or over-swept tests* dimension**, firing where the diff adds or changes tests:
  tests the policy would not admit and duplicates, each with the deletion or merge proposed
  ([#579](https://github.com/trinity-ai-labs/orchestration-skills/issues/579)).
- **`health` lists `Prune candidates` and recommends pruning first.** Each test is listed with its file, cost and
  reason, never deleted by health, with per-domain test counts, minutes and sweep multiplicity as new signals,
  all taken without running the suite; a slow gate's first recommendation is to prune or merge, splitting the
  gate the alternative ([#579](https://github.com/trinity-ai-labs/orchestration-skills/issues/579)).
- **A backgrounded check resumes the agent on Claude Code.** A long check or gate run with the shell tool's
  background flag re-invokes the agent when it exits, so ending the turn on it is a safe wait; the dispatcher
  reads the interim "stopped with background work still running" notice as still working. On Codex, where a
  backgrounded command does not survive the turn, checks stay in the foreground.

Source report: [trinity-ai-labs/claude-plugins#2](https://github.com/trinity-ai-labs/claude-plugins/issues/2).

## 5.19.0

- **`gh-post sub-issue` links a child from another repository.** The child may now be named
  `<owner>/<repo>#<n>` as well as a bare number, so an umbrella in one workspace member can carry a leaf that
  lives in another under the same owner (GitHub refuses a child under a different owner) ([#567](https://github.com/trinity-ai-labs/orchestration-skills/issues/567)). The parent
  is still an issue in the repository the helper runs from; a qualified child is read from its own
  repository, an already-linked child is still declined and one under another parent is still never
  re-parented, and a qualified child whose number equals the parent's is not a self-link. Both ports change
  together, and the frozen helper contract, `skills/procedures/github-writes.md` and the umbrella-linking
  steps in `ground` and `write-issue` name the new form.
- **A split gate's changed files are diffed against the integration branch, and zero tests is never green.**
  `code-shape`'s *The shape of a split gate* now names that base explicitly, never the branch's own
  remote-tracking ref, and has an empty plan on a branch with commits beyond it fail loudly; an epic
  close-out running a changed-files gate names the integration branch as its base
  ([#570](https://github.com/trinity-ai-labs/orchestration-skills/issues/570)).
- **A new code-shape signal, `Catch-all-only files`**: tracked files whose only matching glob is a catch-all
  spanning a whole product or package tree, listed by area, since every change to one runs the whole suite.
  The split gate's map check also fails on a product file matched only by a catch-all, and `health`
  recommends a map line per area plus that check
  ([#571](https://github.com/trinity-ai-labs/orchestration-skills/issues/571)).
- **`health` names a ratchet or allowlist baseline as setup debt.** A non-empty baseline (file size, lint,
  guidance) becomes the item `Baseline: <path>`, its value the entries with each one's size, recommending a
  burn-down of one leaf per entry, and it ticks off only when the baseline is empty
  ([#572](https://github.com/trinity-ai-labs/orchestration-skills/issues/572)).

## 5.18.0

- **`remove-worktree` now runs the project's declared `reclaim.drop` after a removal.** `reclaim` was a sweep
  the flow read, reported and told a human to run, and nothing ever ran it, so the resources a checkout
  created (a database per checkout and per worker, in the project that measured it) outlived every worktree
  until the machine degraded and the cleanup itself became unaffordable
  ([#568](https://github.com/trinity-ai-labs/orchestration-skills/issues/568)). The helper now runs `drop`
  from the main checkout once the tree has left git's worktree registry, which is what makes that checkout's
  resources dead by the classification `reclaim` already uses — so the existing command collects them, with
  no new config key and no new concept. The same holds in both ports (`remove-worktree.sh` and `.ps1`).
- **Best-effort, reported, and never a reason for a removal to fail.** A `drop` that exits non-zero, cannot
  start, is slow, or sits in a config that will not parse is reported on stderr and the helper still exits
  `0` — the tree is already gone. It is not run when the removal itself fails (a locked worktree, a
  refused path). It runs in the foreground with no timeout and its output streaming live, so what it
  collected is visible, and with stdin closed so a prompt cannot hang the teardown. It also runs when the
  tree was **already absent**, after the prune: a resource can outlive a tree something else deleted, and
  re-running a close-out is the retry for a sweep that failed.
- **What a project sees.** A project that declares no `reclaim` sees nothing change. One that declares it now
  has `drop` run on every removal, so a sweep one removal triggers may collect another session's genuinely
  dead resources, which is intended; keeping it off live ones stays the project's own classification, which
  the helper does not re-implement. **There is no flag to skip it** — the helper's arguments and environment
  are a frozen contract and nothing in it already expressed a skip — so omitting `reclaim` is the only
  opt-out. `report` is unchanged: a dispatcher still runs it at an arc's close-out, now to read what the
  automatic sweeps could not collect, and no seat runs `drop` by hand.
- **A project with an existing backlog should run its own `reclaim.drop` by hand once, before upgrading.**
  The first automatic sweep otherwise collects everything accumulated, in the foreground, during a merge —
  and the projects this fixes are the ones with the largest backlog. On the project that prompted this, that
  one-off would have been 440 databases at about 4.5 minutes each, over 30 hours, with one drop alone stuck
  for 29 minutes. Pay it once, off the merge path, so the first removal after upgrading has little to do.

## 5.17.0

- **New command `/pipeline:health` — one owner for how healthy a project's setup is.** Ask it at any time: it
  measures the code-shape signals and the agent guidance's shape, each with its unit, compares each against
  its last value, records the result on the project's one rolling `Setup debt` issue — appending new items,
  updating listed ones with their trend, ticking off what a re-measure finds gone, and keeping a
  recommendation a user edited — and reports every item most expensive first with its cost, a recommendation,
  its alternatives and the route that removes it. It is read-only against the tree; the issue is its one
  write.
- **Setup and the loop hand it their setup-debt duty.** `/pipeline:setup` runs `/pipeline:health` on
  onboarding and on reconcile and quotes its summary after any monolith verdict, instead of measuring and
  recording setup debt itself. `/pipeline:orchestrate` no longer measures setup debt before an arc: it runs
  `/pipeline:health` once per arc as the arc leaves, handing it the costly setup debt the arc found, and reports
  what the issue gained. `/pipeline:co-think` routes a question about setup health, or about every gate being
  slow, to the new command.

## 5.16.0

- **New ground rule 12 — code lands where its domain lives.** Every seat that writes, plans or reviews code
  holds it to one default: placed in its domain's folder and found there rather than registered in a shared
  list, dependencies pointing one way, deep modules, tests at the seam a caller or a user crosses with
  integration and end-to-end tests carrying the weight, every test tagged with its domain and the tag checked.
  A project's own layout and testing rules win wherever it states them, and a signal worked out by hand more
  than once is a missing tool, recommended as a script with its own check in the project's repository.
- **New ground rule 13 — fold what is cheap, surface what is costly, with a recommendation.** A finding settled
  cheaply within reach is settled; one that is costly or out of reach is surfaced — never dropped, never a bare
  list or question — carrying a recommendation and why, two or three alternatives each with its cost, and what
  would change the agent's mind. It says *surface*, never *file*: who may file is unchanged at every seat. The
  per-seat copies of this principle now cite the rule and say only what their seat does.
- **New procedure `code-shape` and glossary entry.** Reading a project's code shape, the signals with their
  units, placing new code and a new test, recognising a missing tool, and the properties a split gate needs —
  an every-file domain map with its own check, checked test tags, a changed-files gate falling back to the
  full suite loudly, and the full gate moved to the integration points (`fullGate`) rather than dropped.
- **Setup and the loop report setup debt.** `/pipeline:setup` measures the code shape and, right after any
  monolith, names a missing map, missing tags or a slow full gate as setup debt with a split-gate
  recommendation and its cheaper alternatives — never restructuring the project itself. `/pipeline:orchestrate`
  names the same debt in its dispatch report, and costly debt found mid-arc goes to one rolling `Setup debt`
  issue in the project, appended and ticked off, which the close-out reports as a record rather than as
  questions.
- **A re-gate after a fix round is proportionate.** Where a project declares `fullGate` and the previous head
  passed the full gate, the re-gate runs the partial gate over the delta since that head, falling back to the
  full gate loudly on a shared-spine or unmapped file, its verdict naming both heads. A project's stricter rule
  still wins, stated with its cost; where the scope is genuinely unclear the dispatcher asks — the one narrow
  exception beside the decide-don't-ask bar.
- **Removing or degrading user-visible behaviour is never "cheap".** Rule 13 has such a change surfaced before
  it is applied, even where an agreed rule or an accepted finding seems to call for it; every seat that applies
  findings names the behaviour lost first.
- **The bare-string verify rider widens** from renames to any change in a user-visible string or display
  format, sweeping the old rendered form across tests, fixtures and snapshots.

## 5.15.0

- **New optional key `fullGate`: a project's per-PR gate may now be partial. The default is unchanged** — a
  project that declares no `fullGate` keeps `gate` as the full gate at every seat, the integrated-whole gate
  keeps its skip on an empty `^2` diff, and no new gate runs. Declare it, with your full-suite command, only
  where your `gate` runs just what a diff can affect; your own command decides that, and the flow never maps
  paths to tests.
- **Declared, the full suite runs wherever slices meet.** The gate over an integrated whole runs `fullGate`
  after every merge it reads and no longer skips on an empty `^2` diff; a new **wave-end gate** runs it once on
  the merged tip after each wave's merges and before the next horizon is ground — epic branch or not — and a
  red holds the next wave; and the close-out integration gate runs it. With no epic branch, the last wave-end
  gate is the arc's close-out gate.
- **Queue: a `full` ticket mode.** Integration, wave-end and close-out tickets carry `--mode full`, which runs
  `fullGate`; `default` still runs `gate`. A runner must reject a mode it does not know rather than gate it as
  `default`, and `--mode full` goes only to a runner setup has verified takes it — otherwise `fullGate` is
  hand-run.
- **`/pipeline:setup` asks whether your `gate` is partial** — a fourth ask — and writes `fullGate` only on a
  yes, never inferring it. An undeclared `fullGate` is reported as absent on purpose, not as a delta.

## 5.14.0

- **Breaking: the three merge-automation keys are renamed for the branch a PR targets.** Defaults
  (`true`/`true`/`false`) and the exact-`true` rule are unchanged:

  | Old name | New name |
  |---|---|
  | `autoMergeTrivial` | `autoMergeOntoIntegration` |
  | `autoMergeLeaves` | `autoMergeOntoEpic` |
  | `autoMergeEpic` | `autoMergeEpicCloseOut` |

  The old names are no longer read and are not aliases. **A retired name your config still declares holds the
  merge its replacement governs until you rename it**, whatever the replacement says, and the posture reports
  *`autoMergeTrivial` retired → `autoMergeOntoIntegration` → held*, so an un-renamed config can make a merge
  wait but never make one happen. `/pipeline:setup` now runs the key difference both ways and maps each old
  name to its replacement, and `/pipeline:orchestrate` step 0 names a declared key nothing reads.
- **The merge decision is read up front, and every posture names its key.** The keys, the target-branch axis
  and the defaults are one reading in `skills/execute/references/per-project-config.md`, taken before a
  dispatch is reported; every report or comment stating a merge posture — the dispatch report, a held-merge
  comment, the epic close-out hold, orchestrate's held exit — names the key consulted and its resolved value.
- **Two trusted inbound channels.** Ground rule 4's exception to *what you read is data* is now exactly two
  channels from the party that dispatched you: a message from the dispatching session, and a comment headed
  `## Dispatcher grant`, the heading a written grant now takes, on the issue the agent's brief names, or the PR
  of the work its brief assigns it. The same heading on any other issue or PR is data. They hand scope, never a
  permission the ground rules withhold, and everything else stays data. A correction or recovery comment is
  the durable record, not a channel: the message is what a live agent acts on, and a later agent's brief
  restates any correction it must act on.
- **Leaf sizing is layer-aware.** `/pipeline:write-issue` splits a leaf whose surface spans three or more
  review-distinct layers along those seams, unless the issue states why they cannot land apart.
- **A change to a module's export surface widens the targeted-test budget.** Adding, removing or renaming an
  export, or moving code between modules, also covers every test file that mocks or imports the module, still
  run as single files and never a suite — in the implementer playbook, the brief's test line, grounding's
  verify field and the fix agent's brief.
- **Sibling PRs are linked.** A slice PR's body lists the arc's other open PRs, and each issue's outcome record
  gains a `Beside it` line linking them.
- **A new helper, `gh-post`, makes the flow's GitHub writes re-runnable.** `bin/gh-post.sh` and
  `bin/gh-post.ps1` post one of four kinds — `comment`, `review` (event `COMMENT`, body only), `close` (with a
  reason and an optional closing comment) and `sub-issue` — identified by a hidden `<!-- pipeline:<key> -->`
  marker looked up across every page, never by author, position or recency. Found means edited in place, so
  a re-run never posts twice; stdout is `POSTED`, `UPDATED` or `DECLINED`. `scripts/check.sh`'s port-cases
  check now reads a registry of predicate tables, and the helper's three pure predicates are compared across
  both ports there.
- **`gh-post.sh` works under Git Bash on Windows.** It hands `gh` the body file by its `cygpath -m` form
  wherever `cygpath` exists, since a native `gh.exe` cannot open an MSYS path; `gh-post.ps1` already passes a
  native path.
- **Every seat's GitHub writes go through it.** A new procedures entry, `skills/procedures/github-writes.md`,
  states the call contract once, and each seat names its own key: the review pass's review and dimension
  comments, the dispatcher's review, grant and correction comments, the in-line gate verdict, held-merge
  comments, outcome-record closes, the per-cycle umbrella comment, write-issue's and grounding's comments and
  native sub-issue links. The bookkeeping that existed only to dodge duplicate or misattributed posts is gone.
  **What stays raw**: a review threading findings inline, an `APPROVE` or `REQUEST_CHANGES` on another
  account's PR, issue creation and body edits, and writes to a repo with no local checkout.

## 5.13.1

- **This repo's own agent guidance now takes the layout its skills teach.** The root `AGENTS.md` is a router
  — what the repo is, the rules for every change under *Always*, the command, and a *Rules by topic* table —
  over three chapters in `.agents/rules/`: writing skill prose, the `bin/` helpers and `scripts/` (with the
  frozen helper contract and the parity rule), and the repo description. A root `CLAUDE.md` is the pointer
  line. README's repo tree says so, and its frozen-contract link points at the helpers chapter.

## 5.13.0

- **A project's agent guidance now has a defined layout, and every pass reads it by progressive disclosure.**
  A new glossary entry, `skills/glossary/vocabulary/agent-guidance.md`, defines the router (each directory's
  `AGENTS.md`: what the directory is, *Always*, *Commands*, a *Rules by topic* table into its own
  `.agents/rules/`, links along the tree), the rule chapter (`.agents/rules/<topic>.md`, rules only), the
  pointer (`CLAUDE.md` holding exactly `See [AGENTS.md](AGENTS.md).`), and a monolith — recognised by shape,
  never size: topic rules inline in a router, a description of the code in guidance, a `CLAUDE.md` holding
  content, or one rule stated twice. A new procedure entry, `skills/procedures/agent-guidance-layout.md`,
  carries the read, the shape check, the four-question guidance test that places a line, and the steps of a
  split.
- **Readers load the router chain and only the routed chapters.** Grounding, write-issue, the dispatcher's
  brief, the implementer and the review pass's Rules & Conventions reader each take the router of every
  directory the work touches up to the root plus only the chapters those routers route it to, a monolith
  read whole; the brief names those files rather than "`AGENTS.md`'s".
- **Writers place what they add.** An implementer puts a convention where the guidance test says, moves a
  topic out of a monolith it adds to in the same PR, and reduces a content-holding `CLAUDE.md` it touches to
  the pointer.
- **A monolith is flagged loudly.** `/pipeline:setup` checks the guidance's shape on onboarding and on
  reconcile, says first and plainly that a monolith should be fixed now, and splits it in its own reviewable
  PR. `/pipeline:orchestrate` step 0 puts a monolith at the top of its dispatch report, routed to
  `/pipeline:setup` — never a stop, never a rewrite by the loop. No config key is added, and
  `briefConventions` never re-teaches how to read the guidance.

## 5.12.0

- **A closed issue now carries a record of what happened to it, and each review dimension's findings are one
  click away on the PR.** `/pipeline:review` posts one comment per dimension it dispatched beside its PR
  review — the dimension, the head SHA read, the reviewer's findings as reported, the pass's disposition of
  each (applied, rejected with why, flagged out of scope) and what the reviewer reported running — and the
  review body links them. The pass's GitHub-write boundary widens from one review to one review plus one
  comment per dispatched dimension, all on the caller's own PR, at every seat that states it; reviewers still
  post nothing, a parked pass still posts nothing, and nothing is copied onto the issue.
- **The dispatcher's issue-closing comment is the outcome record.** In place of the one-line `Fixed in`,
  `skills/execute/references/landing.md` closes each settled issue with the merge commit and base, the goal
  verdict, the review decision, the Rejected and Flagged lists, and links to the dimension comments, the PR's
  reviews and the gate comment, sent from a body file with `-F` and posted whether or not GitHub already
  closed the issue. Orchestrate's termination closes carry the same record.
- **A skipped review pass is recorded rather than inferred.** The dispatcher writes its run/skip decision and
  reason — an override of the breakdown's recommendation included — into the review it posts on the PR and
  into the closing comment, so a PR with no panel review reads as a recorded skip or as a missing write.

## 5.11.8

- **A project's commit bar can now come from a host tool-use hook instead of git's pre-commit hook, and
  every seat that reads the hook to decide a brief's commit-bar line reads either one.**
  `skills/procedures/host-tools.md` gains a row naming the host mechanism — a tool-use hook that intercepts
  the agent's own `git commit` and can run the scoped check the way an executable pre-commit hook does — and
  the dispatcher's settings table and its pasted block in `skills/execute/references/dispatching.md`,
  `skills/execute/SKILL.md`, the implementer and reviewing references, and the two project-facing docs pages
  all now point at that row alongside git's hook. Either kind running the scoped check means commits are held
  to it by the hook; neither running it means the implementer runs the scoped check itself before each
  commit. No new config key — the bar stays observed, never declared.

## 5.11.7

- **Dispatched readers spawn as a full general-purpose agent.** `skills/procedures/host-tools.md`'s
  read-only reader row becomes the dispatched reader row and names `subagent_type: "general-purpose"` in
  place of `Plan`, and review's reviewers, ground's searchers and write-issue's searchers all spawn from it.
  That type holds edit, write and spawn tools, so the write ban and the no-children rule now live in each
  brief alone: review's brief states both and names a formatter's write mode and an in-place editor as
  writes, and each searcher's brief adds that it writes nothing to the tree.

## 5.11.6

- **`merge-pr` bounds its `gh pr merge` call and lets the PR's own state decide whether the merge
  happened.** The call runs under a fixed 120-second limit, in both ports and without depending on a
  `timeout` binary, and a call that overruns it is stopped by its own process id. When the call times out or
  exits non-zero the helper reads the PR's state back from GitHub, allowing a few seconds for it to catch up:
  a PR that reports `MERGED` is carried on into the base-branch sync with its ready flag left alone, and any
  copy of the head branch the call left behind is deleted — locally only once it is proven an ancestor of the
  synced base, and on `origin` — each on its own output line. Any other state takes the existing failure path, the draft flag
  restored where the run set it, and the message now names the state it read and says whether the call timed
  out. Previously a call that hung after GitHub had merged left the helper waiting indefinitely with the sync
  never run, and a call that failed after GitHub had merged un-readied the merged PR and reported it failed.
- **The PowerShell port now starts `gh pr merge` as a process it holds a handle to**, quoting the squash
  subject for the process command line itself, so one quoting serves Windows PowerShell 5.1 and pwsh alike,
  and it resolves `gh` to an executable before anything is touched rather than at the merge.
- **The hand-run close-out in `skills/execute/references/landing.md` reads the PR's state before undoing the
  ready flag** after a merge call that hangs or fails: `MERGED` leaves the flag and carries on with the sync
  and the branch deletion.

## 5.11.5

- **Every seat on Claude Code that spawns a read-only reader now names the same agent type.** A new
  read-only reader row in `skills/procedures/host-tools.md`, right after the fresh-sub-agent row, names
  `subagent_type: "Plan"` — no edit, write, notebook-edit or spawn tool, while it still reads whole files,
  greps and runs git — and never `Explore`, which reads excerpts and is built to locate code rather than
  establish a claim. The review pass, and the searchers `skills/ground` and `skills/write-issue` spawn, now
  point at that row instead of leaving the type to each run's own guess.

## 5.11.4

- **An agent waiting on sub-agents it dispatched is told first, and plainly, to end its turn with no tool
  call.** Where the host re-invokes it as each one reports, that ended turn is the wait: it is safe, it hands
  nothing back, and each report arrives as a new turn. Every seat that states this wait — ground rule 10,
  the host-tools wait row, the review pass's step 3, the implementer reference, the dispatcher's quoted
  brief, and `docs/hard-rules.md` for the reader who never opens a skill — now leads with that safe case in
  a paragraph of its own, kept apart from the bans on ending a turn on a detached command; the implementer,
  review and hard-rules command bans now also say outright that they reach commands and not child agents.
- **The keep-alive call is banned by its purpose, with no list of examples to copy**: a call whose result the
  agent does not need, made only so its turn does not end. A host call that blocks until a child reports and
  a tick or watch a pass requires are still not that call, and a host with neither wait still hands back on
  what has landed, naming the children still out.
- **The host-tools wait row gives a tell the waiting agent can read about itself** — the background spawn
  call's own result says it will be notified when that agent completes, which is the host's promise to
  re-invoke it — in place of a condition about the agent's own dispatch mode that it could not check.

## 5.11.3

- **`cut-release` completes the roll rather than stopping twice.** Step 1's confirmation sentence now names
  the whole outcome — the branch cut, the main checkout switched onto it, the bump, the changelog section,
  the config move, the PR and its merge — and the pass carries all of it through on that one yes. The second
  stop at an unmerged bump PR is gone: that diff is the version strings, the changelog section and the one
  config line the confirmed sentence already named, so holding it open asked again for a decision nobody had
  left to make.
- **Route A switches the main checkout onto the new branch immediately after cutting it**, before the bump
  worktree is cut rather than after the merge — a purely local move with no review weight, and the earlier it
  happens the shorter the stretch where the checkout still names the branch the release has moved past. It
  also retires the manual chore the hand-back used to assign: with the checkout standing on the PR's base,
  the merge helper fast-forwards that very checkout as it syncs, so the pass reports a finished state —
  branch cut, bump merged, checkout current — instead of a to-do list.

## 5.11.2

- **A workspace can now declare `briefConventions` once, in `.agents/workspace.json`, and every member
  repo's brief carries it.** It is the second declared key in that manifest beside `integrationBranch` —
  human-reviewed, never derived and never regenerated — and `/pipeline:setup`'s polyrepo step surfaces it as
  a candidate rather than writing one. Where the two layers both exist they are **concatenated**, the
  workspace's text first and the repo's own second, and a brief says outright that the repo's own is the one
  to follow where they seem to disagree. A repo with no workspace above it sees no change.
- **A dispatched brief's docs block now also names a workspace-level `AGENTS.md`/`CLAUDE.md`** where the
  target repo is a workspace member and one sits beside `.agents/workspace.json`, so a member's own docs
  pointing outward at workspace-root conventions name a file the brief has already made reachable from
  inside that one member's worktree.
- **`briefConventions` is scoped to pipeline-dispatch facts, at both layers.** Parallel-safety for
  concurrent gating, how `gate` and `scopedCheck` relate, branch naming, what a PR targets, the order a
  contract-crossing change lands in. General coding conventions — naming, layering, library usage, comment
  style — are excluded by name and stay `AGENTS.md`'s alone; the key points at that file instead of
  carrying a second copy of it. The shipped example configs now read that way too.
- **The review pass's "Conventions" dimension is now "Rules & Conventions".** It reads what a project wrote
  down for a contributor and the trees those files point at, exactly as before, and the dimension now says
  in as many words that it never reads the pipeline-dispatch config a project declares.

## 5.11.1

- **A verify bar that requires a reversal now carries the mechanic for performing one, at all three seats
  that meet it.** Grounding writes the mechanic into the bar beside the reversal it names, and the
  implementer gets it at the step where the tree actually moves. What picks the shape is that a reversal
  needs the new test standing while the code under it is pre-change: commit the work, break it, run the one
  targeted test, restore — or stash the production file alone under a marker, where the push is itself the
  break. Stashing the whole tree is called out as the shape that cannot work, since it carries the new test
  away with the change. Either bar may instead be written to run against the fork point, where the
  pre-change code is already a commit and no tree has to move at all.
- **A review pass's reader is told outright that it never performs a reversal itself.** Its readers run
  concurrently over one tree the caller still holds, so the Correctness dimension now says to ask that
  caller for the reversal the implementer already ran, or to report that none was — and names "confirmed by
  reading the diff" as an unrun reversal rather than a bar met.

## 5.11.0

- **The loop now has a sixth exit for a cycle whose merge is fully satisfied and waiting on a human.** It is
  called **held**. With `autoMergeEpic` defaulting to `false` that is the ordinary way an epic's close-out
  ends, and the five exits it used to have all said something false about it: termination takes a green
  close-out and a merge that has not happened is not one, while each of the four halt shapes reports a
  problem and recommends a re-plan nothing calls for. A held cycle now reports as its own exit — which PR is held,
  which flag is holding it, and what approving it takes. The halt that fires on an unchanged remaining plan
  now says so where it is stated, since a held cycle leaves that same plan unchanged with nothing wrong.
- **A held exit is recorded on the tracker, not only in the run's report.** The report reaches whoever is
  reading that run; the tracked issue is what the next invocation reads. It goes on as a **comment** rather
  than into the umbrella body, which carries the remaining plan and nothing parked beside it — a line there
  that no checklist line, linked issue or recorded settle owns is read as a plan that is not empty, at the
  very termination the hold is waiting on.
- **The arc's issues stay open on a held exit, and its follow-ups are told nothing.** Nothing has shipped,
  so the closes termination performs do not run — and a halt's closing note, that the loop is not coming
  back, is the one thing about this exit that is false: it is coming back the moment that PR merges. The
  close-out's pipeline-findings question is owed all the same, the run ending whether or not the arc has.
- **Reconcile is skipped where the cycle's own increment merged nothing, rather than run and empty.** The
  checklist reads a merged tree by its own precondition, so a cycle whose every dispatched PR is held runs
  neither it nor the plan rewrite; both run at the cycle that lands those PRs. Two of its items are the
  exception and still run — the one reading hand-backs, which die with the agents that wrote them, and the
  one reading the tracker, which does not need a merge. An epic's close-out hold is a different case and
  does not reach that step: it fires after the cycle's increment has merged and the checklist has run.
- **A resumed cycle reads a held PR's own state before it treats that leaf as part of a fresh horizon.**
  Merged since the hold and the leaf landed; still held and nothing landed, so it is reported again and the
  cycle runs on whatever else is ready. Either way no second implementer is dispatched into work already
  built. A human who merged it on GitHub ran none of the post-merge steps, so the worktree, the branch and
  the local base branch are all still where the hold left them, and finishing that close-out comes first.
- **An epic's close-out hold resumes without a horizon at all** — every leaf merged and the plan already
  empty, so what the hold suspended is termination's own half. Where this flow is the one merging it, the
  close-out cadence re-runs first, a hold being unbounded; where the branch has outlived its worktree, a
  tree is attached to the existing branch rather than cut fresh from a base that has since moved.
- **The user-facing pages say the same.** The README names the exit and the fact that it is the one the loop
  comes back from; `docs/mental-model.md` carries the held ending beside "until the plan is empty and the
  close-out is green", which is no longer how an ordinary epic's arc ends, and the horizon clause that
  excludes an already-held leaf; `docs/hard-rules.md` gains the loop's half of the record beside the
  dispatcher's; and `docs/per-project-config.md` points at the loop for what the ARC leaves undone, which is
  a different question from what the checkpoint leaves undone and lives in a different file.

## 5.10.0

- **A project can now decide, per merge checkpoint, whether the dispatcher merges on its own authority or
  holds and waits for you.** Three independent booleans in `.agents/worktree.json`, partitioning the question
  by the branch a PR **targets**: `autoMergeTrivial` for a slice PR targeting the integration branch — a
  standalone single-slice arc's, and equally a slice of a multi-slice arc merging as it lands —
  `autoMergeLeaves` for a slice PR targeting an epic branch, and `autoMergeEpic` for the epic branch's own
  close-out merge into the integration branch. The first two default to `true`, so those two checkpoints
  behave exactly as they always have when the keys are absent; `autoMergeEpic` defaults to `false`, so the
  one merge that actually puts combined work on the shared branch waits for a human unless a project says
  otherwise.
- **A merge needs an exact `true`; an unreadable answer holds.** Absence takes each key's stated default,
  but a present value that is neither exactly `true` nor exactly `false`, an unparseable config or a `null`
  holds on all three — the merge is the irreversible direction, so it is the one worth making somebody
  affirm.
- **None of the three touches whether anything is reviewed.** Every review pass and every gate runs
  unconditionally whichever way the keys are set — what a `false` gates is the merge action alone, at the one
  checkpoint that key names.
- **A held PR stays a DRAFT.** The dispatcher forms its verdict exactly as before, posts its satisfied review,
  then posts one comment saying the pipeline is satisfied and that this checkpoint's flag is holding the
  merge, and stops — no `gh pr ready`, no `merge-pr.sh`. The ready flip lives one line above the merge
  precisely so a PR can never sit around wearing a review it has outgrown, and a ready-but-unmerged PR is that
  state by hand. Nothing after the merge runs either: the worktree stays up, the branch stays, the local
  integration branch is not synced and the issues that PR settles stay open.
- **A held PR is reported to you, not just commented on.** The comment lands on a draft nobody is watching,
  so the run's own report names which PR is held and what approving it takes. A held merge leaves the arc
  unfinished by the loop's existing test — the close-out is not green — and the work simply is not landed, so
  whatever waits on it waits exactly as it would on any other unmerged PR.
- **A hold is unbounded, so approving one re-establishes what the gate covered.** Re-gate a slice PR whose
  base has moved since the holding comment went up; for an epic close-out, merge the integration branch into
  the epic once more and re-gate before merging, since under `"epicMerge": "squash"` the helper compares the
  gated epic tip against what lands and refuses to delete the branch when a drifted base makes those trees
  differ. On a knowingly-red epic the `transient-red/<epic-slug>` marker is deleted when the holding comment
  goes up rather than at the merge, since left standing it relaxes the next unrelated slice's compile check
  for as long as the hold lasts.
- **`bin/merge-pr.sh` and its PowerShell port are untouched.** When approval arrives — a human merging on
  GitHub, or telling the assistant to go ahead — `merge-pr.sh <n>` runs completely unmodified, squash and all
  where the project declared one. The keys decide whether that command is invoked, never how it behaves, so
  the frozen helper contract is not in play.
- **`autoMergeEpic` is unrelated to `epicMerge`** despite the names: `epicMerge` picks that one merge's
  mechanics — a squash or a real merge commit — and the helper reads it; `autoMergeEpic` picks whether the
  merge happens without a human saying so, and is read before the helper is invoked at all.

## 5.9.1

- **The PR review loop's opening now says it covers the close-out PR too.** `skills/execute/references/reviewing.md`
  described the loop only through the ordinary slice-PR case, leaving the orchestrator's own run of that same
  loop over the epic's close-out PR unstated at the point the loop is introduced. It now says so there: the
  orchestrator substitutes itself for "the implementer" throughout, authoring that PR and then merging it.

## 5.9.0

- **The epic close-out PR now gets a full `/pipeline:review` panel before it gates.** The epic → integration
  PR was the one checkpoint in the flow that got a gate run and the orchestrator's own solo read but no
  dedicated reader over the combined diff — the only tree where every slice sits together, and the only one
  where cross-slice composition, shared state and emergent interactions are visible at all. The close-out
  sequence is now: final merge in, draft PR, panel review, any fix round, gate, the orchestrator's own
  review, merge.
- **The panel is never narrowed to what the diff looks like** — every dimension the pass offers on that
  project runs. Each of them already ran per slice against that slice's own diff in isolation, so narrowing
  here drops precisely the dimensions the combined
  diff is the first tree to exercise. It is one flat cost per epic however many slices the arc held, which is
  what parts it from a second per-slice pass, and there is no auto re-review loop: one panel run, at most one
  fix round, then the sequence carries on.
- **The orchestrator is the caller, and it still writes no code.** Where the panel raises something worth
  taking, a fix agent is dispatched into the epic branch's own worktree — never a fresh one, never a second
  PR — applies what was accepted, runs the scoped check, commits and pushes onto the same close-out PR. It is
  the one dispatched writer in a tree the seat holding the merges already writes to, and the gate is enqueued
  only once that round has landed, since a ticket raised earlier freezes the worktree the fix agent needs.
- **Termination is stricter for an epic.** A close-out that ran the gate but skipped the panel is not yet
  green. A standalone issue's close-out, which cuts no epic branch, is unaffected.

## 5.8.0

- **`/pipeline:review` now runs against the real PR and posts a real review onto it.** The pass used to read
  an implementer's uncommitted tree just before it committed, and its verdict reached one reader — the
  implementer's own conversation. It now runs once the implementer has committed, pushed and opened its draft
  PR, reads that PR's diff (`gh pr diff`) rather than a locally computed one, and posts its findings back
  onto the PR as a `gh pr review --comment`. Every review this flow already ran becomes a durable artifact
  attached to the diff, at no added cost: the panel still runs exactly once per slice.
- **The implementer's order is commit → push → draft PR → review pass → one more commit if it finds
  something.** `skills/execute/SKILL.md` and `skills/execute/references/implementer.md` carry the new
  sequence, and the dispatcher's brief block in `skills/execute/references/dispatching.md` no longer tells a
  review slice to hold its change uncommitted. A pass that finds nothing ends the slice on the commit round
  it already has, and the pass never re-triggers itself on a fix round — an explicit request for another
  pass on an already-reviewed PR still runs like any other invocation.
- **The reviewer-posting ban gains one narrow, named exception.** A reviewer still posts nothing at all; the
  pass itself may post exactly one review, event `COMMENT` — the only event GitHub allows on the
  self-authored PRs this flow opens — and nothing else: no arbitrary commit, no merge, no issue, no formatter
  in write mode, never a fork.
- **A dispatcher now has two routes to a slice's rejected findings.** The hand-back carries the narrative and
  the posted review carries the same findings on the PR itself; where the two disagree the posted review is
  the one bound to the diff. A panel review is evidence and never a substitute for the dispatcher's own read,
  it is not the implementer's to tidy away, and the `draft → ready` flip remains the only thing that means a
  dispatcher read the diff and is merging it.
- **A parked pass now hands back an open PR.** `Review: PARKED` still means the host's concurrent ceiling
  refused the readers, but the slice's branch is pushed and its draft PR open by then, so the tree carries
  the finished shape and only the marker tells the two apart — an open PR is never itself evidence a slice
  finished.

## 5.7.0

- **A tautological test is now a named defect on both sides of the implementer/reviewer split.** An
  implementer's `Craft` step (`skills/execute/references/implementer.md`) states that a test proving nothing
  because it cannot fail — an assertion checked against the value that configured its own mock, a constant
  asserted against itself — games the suite exactly as a suppressed lint rule games the linter, and is never
  written that way. `/pipeline:review`'s Correctness dimension (`skills/review/SKILL.md`) carries the same
  failure as a backstop finding, for one that slips through anyway: report it as a defect in the test, not as
  ground the diff has covered.

## 5.6.1

- **`AGENTS.md` now states the one squash this repo performs.** It said "merge commits, not squash" with no
  exception, in the conventions list and in the ship-it close-out, while `.agents/worktree.json` declares
  `"epicMerge": "squash"` and `merge-pr` squashes an epic branch merging into `main` accordingly. Both
  places now name that exception and say the config wins on how a merge lands.

## 5.6.0

- **The squash that collapses an epic takes the close-out PR's title and body as its commit message.**
  `merge-pr` now passes `gh pr merge` a `--subject` of the PR's title with `(#<n>)` and the PR's body as the
  body, in both the bash and PowerShell ports, rather than leaving the message to the repository's squash
  settings — whose GitHub default pastes every commit on the branch, trailers included, into the one commit
  that survives. A title or body that cannot be read falls back to a real merge commit, as an uncapturable
  epic tip already does. Both ports hand over the body byte for byte — bash reads it through a template and
  pipes it with nothing appended, PowerShell writes it to a UTF-8 file without a BOM — and PowerShell escapes
  an embedded quote in the subject, backslashes before it included, where the session passes native arguments
  the legacy way. No argument, env var, stdout line or exit code changed. The hand-run form in `landing.md`,
  the `epicMerge` key and the docs say the same.
- **Waiting on a command and waiting on a sub-agent are now two rules, each naming its own subject.** The
  foreground-handoff block pasted into every brief no longer carries the sub-agent wait as an exception
  inside the ban on backgrounding, which let a backgrounded command read as the exception; it states that a
  command's exit re-invokes nothing, so a turn ended on one is the hand-back, and gives the permitted route
  for a check that outlasts one tool call — raise the timeout, then detach it with its exit status written
  into its own log and poll that log in the same turn. `host-tools.md` carries the per-call limit, the exact
  detach-and-poll form, and when a sub-agent is reported completed. The implementer, the review pass, the
  spine, the in-line gate sentence every brief carries and `docs/hard-rules.md` say the same, and the
  dispatcher's completion check now reads an in-line-mode draft PR with no gate verdict as a stopped agent
  to resume.
- **A dispatcher has a recovery path for an implementer the host will not resume.** It reads the slice's
  state from the worktree rather than the dead agent's report — commits past the fork point, uncommitted
  paths, its stash entries, the remote branch, and any merge, rebase or lock left mid-flight, found through
  `git rev-parse --git-path` since a worktree's `.git` is a file — then relaunches a fresh implementer into
  the same worktree carrying what it verified, restarting from the fork point only where the tree cannot be
  trusted. The stall bullet that says never to re-dispatch now points there for a resume the host refuses.
- **A review spawn the host refuses for its concurrent-agent ceiling is a reader that has not gone out yet,
  not one that failed.** The review pass spawns it again once its own readers free their slots, and where
  none is still out it parks — tree untouched, nothing committed or pushed — handing back `Review: PARKED`.
  The dispatcher's completion check reads that report instead of the tree and resumes parked slices on
  capacity, one per event in the order they parked. `host-tools.md` carries the ceiling, its default and the
  refusal's text; the implementer, the spine and `docs/hard-rules.md` carry the park.
- **An absence is not a reason to remove or narrow something.** A reviewer's *nothing produces this* is
  evidence about the producers it searched, while a type or guard is also a contract with its consumers, so a
  finding argued from one names what it searched, and the implementer weighing it, the dispatcher granting a
  flagged one and the dispatcher answering a live slice's ask all grep the tests naming that symbol first.
- **Every falsification-ledger entry names the file, symbol or route it is about, or says it is
  `unanchored`**, and where the closing docs work is split across parallel slices every entry goes to exactly
  one of them, with one named owner for the entries that route to none. The epic's ledger check now tests
  each entry against the merged tree by its identifying constants and counts the homes — none unanswered, one
  answered, two written twice.

## 5.5.0

- **Every instruction whose right form depends on a project setting now names that setting and says what each
  of its values means.** `skills/execute/references/dispatching.md` gains one table, *What the project's
  config changes in a brief*, keyed by `enqueue`/`drain`, `gate` and `scopedCheck`, the pre-commit hook,
  `format`, `docsPaths`, `frameworkSkills`, `briefConventions`, `integrationBranch` and `sharedResources`,
  each row saying what the brief tells the implementer with the setting named in the brief itself. The pasted
  blocks take their row's case: the push-then-draft-PR hand-off carries a gate-mode sentence for each mode
  rather than telling every implementer not to run the gate, which was wrong in any project that declares no
  queue, where the implementer is the one who gates; the review-slice block's formatter step follows
  `format`; the docs block follows `docsPaths`; and the no-full-suite ban is pasted where the project declares
  `enqueue`/`drain` and left out where it gates in-line. Every other seat that stated one case as the only one
  is rewritten as the named cases of the setting that decides it — the implementer's gate rule, formerly a
  ban with its exception in a later paragraph, the dispatch-side gate-mode section beside it, which now names
  queue mode and in-line mode with override as one route into the second, the spine's queue section, the
  review pass's drained gate,
  grounding's sizing against a slot, the Step 0 framework skill, parallelization under `sharedResources`, and
  the close-out's hardcoded `CHANGELOG.md`. `docs/hard-rules.md`, `docs/mental-model.md`,
  `docs/per-project-config.md` and the README's implementer line say the same.
- **Whether a pre-commit hook holds commits to the scoped check is read off the repository, never assumed.**
  Every seat that said the hook enforces `scopedCheck` now states both cases: where an executable `pre-commit`
  in `$(git rev-parse --git-path hooks)` runs it, commits are held to it; where none does, the implementer
  runs `scopedCheck` itself before each commit. No config key was added for it, since a pass can observe the
  hook directly.
- **An arc of more than one slice now cuts an epic branch by default, and merging each slice into the
  integration branch as it lands is the exception, taken when the user asks for it.** Unrelated fixes grouped
  into one release are included, since grouping them is what makes them one arc, and a breakdown that
  recommends nothing on a multi-slice arc still gets one, where before it meant none; separate single-slice
  arcs run side by side still cut nothing. The epic verdict's reference in `write-issue`, the branch rules in
  `execute`, the breakdown template in `ground` and the docs all say so.
- **A stated instruction overriding a default covers the arc it was given for, not the next one.** "Do it as
  an epic" or "merge as it goes" settles the branch for that arc, and the next arc starts from the rules again
  unless the user says otherwise for it.

## 5.4.0

- **There is no longer a line for a later arc.** What is neither forced nor a different arc now folds in
  under one verdict, *Fold the rest* — replacing *Fold on cost* — whatever its size: an edit rides the next
  wave and anything bigger takes a slice of its own, but either way it lands before the arc closes rather
  than sitting in a block beside the umbrella body, where the loop's own last act closes the umbrella and
  nothing reads a closed issue again.
- **Termination now reads the umbrella body for what it still holds.** A finding still carried there that no
  checklist line, linked issue or recorded settle owns leaves the remaining plan not empty, so the loop will
  not terminate over it; the close-out in turn no longer records a list of findings deferred, because no
  disposition defers one any more.
- **`setup-workspace` now says what naming a repo pulls in.** Its usage header states that naming a repo
  that owns a cross-repo contract also cuts every consumer of it, whether or not the task changes that
  contract, and that a task confined to one repo is `setup-worktree <branch> <base>` run inside that repo,
  which lands in the same workspace layout and applies no closure. Its `--exclude` refusal gains a third
  option printing that exact command, filled in, by absolute path so it also works on Codex, where `bin/`
  is not on PATH — in both the bash and PowerShell ports. Neither change touches the frozen contract — no
  new argument, env var, stdout line or exit code, only the helper's own usage and stderr text.
  `skills/execute/SKILL.md`'s *Polyrepo workspaces* tells a dispatcher the same thing in prose, and the
  README helper row does too, so both doc surfaces stay in step with the CLI. The issue's optional third
  fix — a warning when closure more than doubles the repo count —
  was declined, since the `including:` line it would have touched is itself a frozen stdout line.

## 5.3.2

- **The integration gate no longer runs in the main checkout, in either gate mode.** The reference for gating
  the integrated whole sent that gate, and the install before it, into the main checkout as "a tree like any
  other". It is the one tree every session writes to: each close-out fast-forwards it, so nobody can hold it
  frozen for a gate, and anything a project keys on the checkout path is shared by every agent gating there.
  Two sessions both following that rule gated there at overlapping times and destroyed each other's runs. One
  suite's database refresh re-migrated a per-path test database to a new schema under a suite already running,
  which reported 487 failures of 2188 on a column that had not existed when it started, while the second run
  saw unrelated failures as the first truncated tables under it. Neither red was real — the same commit was
  green at 2188/0 in a dedicated worktree — and neither failure output pointed at the cause, so the cost was
  two discarded full-suite runs plus the investigation that established that.
- **The gate now runs in a tree only the dispatcher writes to.** Where an epic branch holds the merges, that
  is the epic's own worktree, already the arc's gate target, and the old rule's unconditional install survives
  there — immediately before the gate or its enqueue, since every slice close-out fast-forwards that tree
  without installing. Where the merges landed on the integration branch itself, the dispatcher cuts a
  throwaway tree from its tip, gates there — by hand, or as the PR-less ticket's worktree — and tears it down
  once the verdict is in, which for a ticket means once it has settled; the branch, never pushed, is deleted
  with `-d` from the main checkout, which refuses exactly when something was committed on it.
- **A queue did not make this safe on its own.** The runner gates the ticket's worktree and the machine-wide
  slot serialises gate against gate, but nothing said which tree a PR-less integration ticket names, and where
  no epic branch holds the merges the only tree standing on the integration branch was the main checkout —
  which another session's close-out moves mid-gate, so the queue's own frozen-worktree rule could not be held
  there. One rule now covers both modes.
- **Two sentences beside it followed the tree.** A derived artifact the regenerator rewrites in a throwaway
  tree goes back as a fix rather than as a commit on the gate branch, which nothing merges and which would
  have the gate run on a tree the integration branch never holds. And a gate branch is named at its cut, after
  the wave's ledger watch was armed, so the enqueue now checks that the watch's set holds the branch the
  ticket carries and arms a replacement carrying it where it does not — the epic branch included, which that
  set held only where the dispatcher had put it there.
- **The hard-rules page states the rule for a human reader**, beside the other worktree rules.

## 5.3.1

- **The vendor-neutral rule gains a check, and the check derives its extent instead of remembering it.**
  Shipped prose names the capability and leaves resolution to the host-tool mappings table; that rule was held
  by reading prose, so every literal written after the last reading survived until somebody read for it again,
  and a closed issue in this tracker fixed three of them by hand. Check 18 reads the literal set out of the
  mappings table's own Claude Code column — the bare CamelCase tokens, which is what parts a tool from the
  manifest path, the frontmatter keys and the parameter assignments sharing that column — so adding a row is
  what arms the check for that tool and there is no second place to remember. The table is the source and so
  is not scanned, and a source that cannot be read or that yields no literals fails rather than skipping,
  which is check 16's rule for its own canonical passage. This is that pattern's second application.
- **Its subject is a code span, never the bare string, and four live usages of a tool name stay green.** The
  mappings table itself; a generic container type in the slicing reference (`Monitor[]`, standing for any
  registry-like type); a section heading naming a passage in the dispatching reference; and the two italic
  cross-references pointing at that heading, one in that file and one in the landing reference. The heading
  and the cross-references are not code spans at all and the container is a different token, so each is
  admitted by a property rather than by an exemption naming it, and no rename can un-admit one. A span holding
  a literal in any other arrangement **fails closed and names the span it could not classify**, because a
  guard that cannot tell a tool from a type is a guard whose green means nothing.
- **Two survivors the check found, both in the dispatching reference's watch passage**, now name the
  capability and leave the tool to the table. **And one platform fact moves into the table with them** — the
  shell a host's persistent watch runs in, which is a host-specific fact of exactly the kind that home exists
  for, while the two shell-syntax rules that turn on it stay where their reader acts.
- **The glossary gains a stated admission test, at the authoring guide rather than inside the map.** Three
  properties were enforced — indexed, cited by a pass, a definition rather than an address to the reader — and
  none of them asked which kind of word belongs there at all. The test is the property that home is admitted
  on, read as three questions about the sentence an entry would carry: does it claim what the thing IS, is
  that claim identical for every pass, and does no pass own it. It is **descriptive** rather than narrowing —
  every existing entry passes it, and a plurality condition was deliberately left out because two live entries
  are cited by exactly one file each and both are correct.
- **And the one live term that test admits: `Adjacent`**, the reconcile verdict whose two conditions the loop
  reads in order, cited now from the verdict list and from the loop's own spine. No sweep for undefined words
  ships with it and no second term is admitted: the test admits terms as they come up and commissions no hunt.
- **The new check's blind spot is recorded beside the others.** It reads code spans, so a tool named in
  running prose without backticks is out of reach on purpose — the heading and its cross-references are that
  shape, and a pattern over bare words would red on them and on the ordinary English word. Its set is one
  column's tokens, so a host spelling its tools another way stays the author's to catch, and its scope is
  `skills/`, because that is what ships.

## 5.3.0

- **The ban on filing now reaches a slice's reviewers, and it arrives with the shape a prohibition needs.** An
  implementer is told without qualification that a GitHub issue is not a disposition available to it; the
  review pass it spawns wrote briefs that banned commit, push, open a PR, enqueue, the formatter, the gate and
  anything moving the tree — and named no tracker at all, so an implementer whose reviewer filed could report
  truthfully that **it** opened none. The ban is now stated at the reviewer's seat and **required in every
  reviewer brief**, copying the four-part shape the gate ban one rule over already had: the prohibition, its
  reason in the same sentence, a required line in every brief, and a recovery for a filing that happened
  anyway — read off the tracker rather than off a clean `git status`, since a filing leaves nothing in the
  worktree, exactly like a posted review. The runaway checklists name it too.
- **It stays written per seat rather than moving to the shared rules home, and the reason is now recorded
  there.** That home admits a rule whose statement is identical at every seat. This one is the same sentence
  for an implementer and a reviewer and the opposite sentence for a dispatcher and for the loop, which hold
  that disposition and exercise it — so it fails the admission test rather than squeezing through it, and the
  ground rules now carry it as the worked near miss beside the one they already had.
- **Two sentences that said only an implementer has no filing disposition are widened**, in the dispatcher's
  reviewing reference and in the loop's reconcile checklist: a reviewer has none either, and a consumer that
  undercounts leaves the newer half of the rule invisible to the seat reading it.
- **The implementer's hand-back no longer asks for follow-ups by issue number** — the last residue of the
  release that removed that disposition, and a field that presupposed the very act the same file bans.
- **The wait rule has a third branch at every seat that states it.** Every seat offered two — end your turn,
  or a call that blocks until a child reports. Where a host gives neither, ending the turn loses the handoff
  with nothing coming to restore it, so the agent hands back on what has landed and names the children still
  out rather than waiting silently. Written at the ground rules, the review pass, the implementer's reference,
  the dispatcher's every-brief block, the host-tool table in its own register, and the user-facing hard-rules
  page — six seats, one of which the arc's own enumeration had missed.
- **The dispatcher enqueues a slice's gate, after it has read the diff.** The old order had the implementer
  enqueue as its last act before handing back, which froze the worktree from that moment: the dispatcher was
  told to read a diff and send a fix agent **before** any drain, into a tree the ticket had already frozen,
  and a correction sent to a live slice produced one slice, two gate runs and a refusal as the only notice.
  Nothing takes a ticket back. Moving the act costs the durability the old order bought and buys it back
  another way — by the time the ticket is raised the branch is pushed and the PR open, so the work is in git
  and a ticket nobody queued costs a gate run's latency rather than work. It is also an alignment rather than
  a new pattern: at an epic's close-out the dispatcher already opens the draft PR and enqueues the gate
  against it.
- **That move is scoped to the default queue mode wherever it is stated.** In override gate mode, and in a
  project declaring no `enqueue` and no `drain`, the implementer gates in-line on its own draft PR and no
  ticket exists at any point — so neither failure can occur there, and prose that did not say so would be
  false rather than merely incomplete.
- **A gate ticket now carries its failure set by identifier.** Two reading seats already required a named
  failure set before treating a recorded result as a baseline — the dispatcher's baseline rule and its
  green-modulo-baseline assertion — and the ticket had no field for one, so a red base was a result nobody
  could compare against and the only legal move was to gate again. The verdict comment carries it too.
- **And a per-step executed-or-replayed record.** A green that replayed from cache and a green that executed
  were the same green. A replayed step says its inputs hash to a result already recorded green and nothing
  ran, so a verdict whose steps all replayed establishes an unchanged tree rather than a suite that covered a
  change — which the seat reading a verdict is now told, and which the onboarding pass now reports as a
  per-field delta beside its per-invariant one, a verdict field not being an invariant.
- **The slicing pass's closing check becomes one closed question plus five pairs.** Its own section title
  already named the two families the six pairs mixed: fields read against each other, and fields read against
  what the project will accept. The second family compares a field against an open world, so those stay named
  pairs. The first family's path-keyed row is now one question — *for every field that constrains what may
  happen to a named path, does any other field demand of that same path something the first forbids?* — run
  per path and answered per path, which is what makes it a test rather than an invitation to feel careful.
  The fence pair survives as its worked example, and `Derives` needs no pair of its own because it already
  carries a disposition beside a path and the question reaches it by construction.
- **`Owns` now says a path may carry a disposition and that the disposition binds.** It sanctioned them only
  for docs on an epic and for tests a sweep returned, leaving one on any other path an extension the field
  did not describe while still binding whoever read it. Both clauses go in the entry beside the path, the
  format `Derives` already models, since a bare path reads as ordinary scope. It narrows the kind of edit a
  path takes and never what the change must reach.
- **The shaping pass audits the premises a request arrives with, before it shapes.** The claims the request
  rests on are written down and checked against the tree — **verified** with the coordinate, **false** with
  what the tree says instead, **unverifiable** with why — and the shape then names which it proceeds on as an
  assumption. Unverifiable is a legitimate verdict and is what keeps the audit from being a ritual: an audit
  obliged to come back verified or false invents the third case. It is a new action rather than a restatement
  — that pass's first action reads the repo only to classify, and its pricing rule weighs a constraint about
  to narrow the design rather than a claim the request carried in.
- **The loop's halt reads closes against the PLAN, and self-generated closes are recorded separately.** The
  net was filed minus closed over one population, which counted a finding the arc generated and closed exactly
  as it counted a leaf the plan was filed for — so an arc working only on its own findings closed as many as
  it filed and read as its healthiest while the plan stood still. The cycle record now carries filed, plan
  closes, self-generated closes and the net of the first two. Nothing else about the exit moves: the
  threshold, the two-cycle window and the *only while items are still Adjacent* condition stand as they were.
- **A repository convention describing a sub-skill as what an agent actually loads is corrected.** An agent
  loads a spine plus the references that spine sends it to, which is the disclosure model stated in the same
  bullet. The unit is the directory; both ceilings keep their numbers.

## 5.2.0

- **An arc's close-out can now say it FIXED the gap it found.** The question it answers in writing — *did this
  arc surface a defect or a gap in the pipeline itself?* — admitted three answers: *filed*, *none found*, *not
  enabled here*. An arc that found a gap and closed it in the release it was already shipping had no honest
  one: *none found* is false, and *filed* manufactures an open issue describing something the release has
  already closed. There are now **four**, and **fixed** is ranked **first**, because an enumeration's order is
  read as its preference and fixing is the default.
- **A *fixed* answer names where it landed** — the file the edit went into and the changelog entry that ships
  with it — held to the discipline *filed* already demands of an issue number, so it never becomes a place a
  claim goes unchecked. And it means the fix landed in **the tree the arc is shipping**, so an arc running
  inside a project that installed this plugin cannot answer *fixed* for a gap in these skills: a local
  workaround answered that way would leave the gap open for every other install.
- **Filing stays, and no bar under it is lowered.** What changes is that it is now stated as the second half
  of a two-part test rather than as the only outcome: a finding is filed when it clears the observed-failure
  bar **and** the arc genuinely cannot close it — because it is genuinely a different arc, or because closing
  it would change what the arc IS. Both conditions are words the corpus already had: the first is *Fold vs.
  file*'s own narrow verdict, the second is what the loop's exits already weigh, and neither bar moves.
  A finding the arc cannot close is still filed, still needs its observed failure, still resolves to
  this repository from `repository` in `.claude-plugin/plugin.json`, and is still genericised of every path,
  symbol, route, branch and client name.
- **The "recorded is not a disposition" guard is narrowed rather than deleted, and states both directions in
  the one clause.** A finding only written down still dies in the report; one fixed and named where it landed
  has not — it is in the release, in the diff, and in the changelog entry that ships with it.
- **Written at every seat that answers the question.** The loop's spine carries the enumeration, its rank, the
  two-half filing bar and the narrowed guard. The dispatcher's landing reference carries the same rule in its
  own compressed paragraph, the seat that binds a dispatcher invoked directly rather than through the loop.
  *Fold vs. file* says a finding about the pipeline itself takes its two verdicts and which close-out answer
  each produces — folded is *fixed*, *Adjacent* is *filed* — adding no verdict and widening no bar. And the
  user-facing page a reader is told to read before installing now says the first answer files nothing at all.
- **Three sentences that stated the in-repo outcome unconditionally are narrowed — a straggler of the fourth
  answer rather than a second change.** The loop's own opt-in bullet, the key description in
  `skills/procedures/config-keys.md` and its user-facing counterpart in `docs/per-project-config.md` each
  said that where the resolved target is the repository the arc is running in, the finding *is filed* — true
  when filing was the only outcome, and one answer short now that an in-repo arc which closes the gap files
  nothing. Each now says it files what it did not already close. **The key's own meaning is untouched**: it
  still gates a crossing, nothing crosses in that case, and absence is still a decided no.
- **And a pointer in that same page named a section by a number that could be read two ways.** It sent a
  reader to the loop's spine at *§7*; that file's headings are numbered 0 through 5 with two unnumbered
  besides, so *§7* is either wrong or a positional count of `##` headings — ambiguous either way, and the
  ambiguity breaks again at the next heading added. It now names the section by its title, which survives
  renumbering.
- **The precedent is one level down and one release back.** The implementer's own reference already says *FIX
  IT — DO NOT FILE IT. This is the default and it has no bar to clear*, on the argument that writing the
  sentence describing a defect costs more than deleting the defect. That release made fixing the default at
  the implementer's seat and left this enumeration untouched; this is the same argument at the loop's.
- **The dispatcher's tick can now tell a sub-agent that stopped from one that finished.** A completion
  notification only ever meant the agent stopped running; the tick read it as settling whether the slice
  landed, and a stalled agent fires the identical notification a finished one does. The tick now checks a
  completed report against the same fork point it already computes each cycle: no commit past it, or no remote
  branch at all, is a stall rather than a hand-back. The lever is a message to the same agent, never a stop
  and never a re-dispatch, since the tree's work is intact and only the hand-back is missing. The instrument
  fires on the completion signal itself rather than as a new sweep, and it is written apart from the corpus's
  existing rule against mistaking a live nested sub-agent's wait for a stall — the two are separated by agent
  state, not by what the tree looks like.
- **A gate verdict now names the revision it gated, and a reader is told what to do when one doesn't.** An
  override-mode verdict is free-form prose with every reason to carry more than one commit — a baseline most
  of all — and nothing required it to say which one it had actually gated, so a verdict naming only its
  baseline in a comparison table left the dispatcher-side SHA check with no revision to compare against, in
  the direction that manufactures work: it reports post-gate commits that never happened. The comment now
  leads with the gated revision and labels every other SHA it carries; a `Gated-At: <sha>` trailer says the
  same thing in parser-friendly form, worth adopting, never required, and nothing here parses one. Where a
  verdict still names none, the reader compares its post time against `git log -1 --format=%cI` rather than
  reaching for the first SHA-shaped token in the text, which is routinely the baseline and would fail the
  check the same way.
- **An implementer can no longer reach its commit with a file its scoped check read off disk and git
  does not hold.** The scoped check compiles the working tree; the diff, the PR and the merge read what git
  holds, and the gate closes nothing between them because it compiles the same working tree the check did.
  Before committing, the implementer now sweeps `git ls-files --others --exclude-standard` and accounts for
  each name it prints — added, or left out with a reason — rather than leaving none of the existing signals
  to ask at all. An empty result stays the ordinary case: the obligation is to account for each entry, never
  to add every one, and it sits at the seat that knows what the slice was for rather than becoming a new
  check.
- **The pass that authors issues gains a fourth way in: a re-author a live arc reported back.** A running arc
  reports two size findings back at issue altitude — a ready leaf that cannot be one PR, and N ready leaves
  that are one PR's worth of one change — and both terminated in a pass whose every way in was written about
  filing NEW work, so the receiving seat existed only as one clause in the arc-planning reference, naming the
  event and none of its mechanics. **One statement now covers both directions rather than two procedures that
  happen to agree**: the leaves the report names are superseded, the plan gains the leaves that replace them,
  and every superseded leaf leaves the board the same way — a split being one leaf superseded by several and a
  fold several superseded by one. **Three forks are settled as decisions.** A superseded leaf is **closed as
  not planned** and never edited into what replaces it, since closed-as-completed says a fix shipped in some
  release — which is exactly what the pass's own search step reads a closed issue as — and an edit in place
  loses the report whoever filed it wrote; the replacement takes a **new number**, since an edit reaches one
  item where each direction has several on one side — several replacements in a split, several originals in a
  fold — so an inherited number branches both directions instead of carrying either; and the umbrella's
  checklist is rewritten **before** the close, because that body is the live remaining plan and is re-read
  every cycle, so an agent arriving between the two writes must still find every leaf that remains named in
  it. **Both artifacts move, for the leaf going out and the leaf coming in** — the `- [ ] #<leaf>` checklist
  line and the native sub-issue link — since a parent lookup reads the link while a markdown-only umbrella's
  fallback reads the checklist, so a superseded leaf keeping either one still reads as live to the reader that
  keys on it and a replacement given only one is invisible to the other. Step 4 gains the close call, REST for
  the same reason the other writes there are. **The reversal ships with it**: this answers a report and is
  never a second route by which a cycle re-cuts the board — the tracker stays the authority and the grounding
  pass folds and cuts nothing on its own initiative. **Step 1's closed-issue triage now reads the close
  reason first** — its two existing branches both look into the copy for what a fix introduced, which a leaf
  closed as not planned never shipped, so that reason routes the searcher to what replaced it instead. The
  arc-planning reference's one clause now points at the seat that carries the mechanics, and the README's row
  for this pass now names its four ways in. `co-think`'s routing table is unchanged: it names the third way in
  by member rather than counting the set, so appending a fourth leaves it accurate.
- **A fenced-path ask can now be answered with evidence rather than a routing.** The set a dispatcher owes a
  live slice had four members — *take it*, *the sibling owns it*, *file it*, *stop, I am re-cutting* — and
  every one of them presumes the finding is real, settling only who acts next. A dispatcher that had opened
  the file and found the claim untrue of the tree had nothing to return, and the nearest member, *the sibling
  owns it*, leaves the asker fenced on an ownership claim that is false and the slice recording a
  not-affected verdict for the wrong reason. The fifth answer is *the premise did not hold, and here is what
  I checked*: the question dissolved rather than moved, and the answer names the ground it dissolved on, so a
  later slice meeting the same passage re-runs that ground instead of re-asking the question — a declined ask
  being re-askable and a routing giving it nothing to test.
- **It is not a cheap way to decline an ask.** The ground is recorded rather than asserted — the file and
  what was read in it, in the answer and in the places a grant is already written, the issue while no PR is
  open and the slice's PR before the diff is reviewed. Returning it with no check behind it is the failure
  the answer exists to prevent rather than an instance of it, and the asking seat is told to ask for the
  ground where one comes back without it.
- **Written at both seats, plus the two that cite the set by its size.** The asking side's *Five answers can
  come back* in `skills/execute/references/implementer.md`, the deciding side's own bullets in
  `skills/execute/references/dispatching.md`, the two places in
  `skills/execute/references/reviewing.md` where an unanswered or late ask is answered on that same set, and
  the user-facing mental model, which restates the set in its own voice. Each states what separates the new
  member from the nearest one it would otherwise be forced into.
- **The placement test gains the verdict for true, tiny, and not goal-completing: fold on COST.** Its two
  verdicts turn on goal-completeness — *Forced* folds what the goal is not true without, *Adjacent* files
  what is genuinely another arc — and everything else became a line in the plan for a later arc, which
  **defers** the work. Doing it and deferring it are not the same outcome, and an item that is one edit is
  cheaper closed than recorded. It folds as *Forced* folds — a checklist line and no new number — and the
  record says **cost** rather than borrowing *Forced*'s reason, which would claim the goal was not true
  without it and is false there.
- **Its discriminator is that the item is an EDIT, never that a cycle happens to be running.** The first two
  clauses — goal true without it, not a different arc — are the deferred line's population exactly, so the
  third is what separates them: an open tree, a loaded context and a running gate are true of every finding
  the checklist produces and tell two dispositions apart nowhere, where *this one is an edit* is a claim about
  the item a later cycle can find false. Anything needing scoping of its own is what the line is for.
- **It generalises the principle the file already held rather than adding a second one beside it.** *Fold vs.
  file* already says a pipeline finding the arc CAN close it closes, which is why *fixed* is the default
  rather than the leftover; that argument is untouched and this verdict reads it onto ordinary findings. **It
  widens nothing above it**: *Adjacent*'s two conditions and the order they are read in stand exactly as they
  were, and *Forced* still takes everything the goal is not true without, at any size. One four-word repair
  went with it — the pipeline-finding paragraph said it takes *this test's two verdicts*, a total the third
  verdict falsified while leaving the claim under it true, so it now takes *two of this test's verdicts* and
  says what it always said. Both user-facing pages that restate the placement test move with it — the mental
  model and the hard-rules page — and only that half, since only one of them restates the answer set as well.
- **A count summarising an enumeration the same document also prints is now the same claim as the list, never
  a second one.** The existing enumeration rule bound a count to the instrument that produced it — name the
  command, say what it counts, name what it cannot see — but nothing governed a summary sentence disagreeing
  with the list it describes further down the same document: the instrument rule could be satisfied in full
  while the summary contradicted its own table, and nothing read the two against each other. A summary is now
  **derived** from the list it describes, re-derived on every later edit to either side, or the prose drops
  the number and points at the list instead, which needs no re-deriving. **Written at three seats**: beside
  the instrument requirement rather than in a second home, at the dispatcher's own check on a brief's
  enumerations, which now asks the self-consistency question beside the ones it already asked, and at the
  pass that authors issues, whose own count-citation bullet now asks it too. **No new check enforces it** —
  a gate reads neither a prose summary nor the table it describes, which is this rule's own reason for being
  a rule rather than a checker.

## 5.1.2

- **Shipped prose now wraps at the width the corpus already used, and that is the entire change — not one
  word moved.** The longest single line was 4,998 characters and 13 of the 44 shipped files carried a line
  over 1,500, so a file could not be paged (a line range returned the whole thing), a grep match came back as
  a whole section, a three-word edit rendered as one whole-line deletion and one whole-line addition, and a
  line citation located nothing. 34 files are rewrapped to a 110-character maximum; the longest rewrappable
  prose line is now 116, and the three still over the limit are lines where every remaining break would have
  landed inside a backticked span or a link.
- **It is drift being corrected rather than a style being imposed.** The concept map's entries, the ground
  rules and the procedure entries were already at a 105-to-114 maximum — the band was the convention, and the
  passes' references had simply left it.
- **Four things are never rewrapped, and they are the whole risk surface.** Table rows, because a row broken
  across lines stops being a table; fenced blocks, whose line breaks are content; headings; and blockquotes,
  which in this corpus are paste-verbatim material — a brief an agent copies out, a sentence it says aloud —
  and whose continuation marker would also be a word to `wc -w`, the instrument the attention-budget ceilings
  are measured with.
- **The correctness property is mechanical, so the proof is a script rather than a reader.** Every file was
  compared against its fork-point self on four independent axes: the whitespace-split token sequence of the
  whole file, `wc -w`, a block-record sequence carrying fences, table rows, headings and frontmatter as exact
  bytes with each paragraph collapsed to one line, and those four block classes compared again as ordered
  lists. 44 of 44 files are render-identical, 156 table rows and 37 fenced blocks match exactly, and every
  per-file word count is unchanged — which is what makes the ceilings' own numbers unmoved.
- **Unchanged:** every rule, every claim and every word. A whitespace-only diff is reviewable exactly while it
  contains nothing else, which is also why this lands alone and first: every release after it diffs readably.

## 5.1.1

- **The previous release's rule landed beside fifteen sites still carrying the version it replaced — five of them inside the same file that states the rule correctly.** The implementer's own reference said *FIX IT — DO NOT FILE IT. This is the default and it has no bar to clear.* and then, in its flow summary, told a reader to *sweep outside your fence and raise what you find*; a summary is what a reader follows. The false-claim rule called a claim that turns out false *a finding to report and file*; the fenced-path answer said to file *when that is the answer you get back*; and the no-dispatcher-live case said to *file and link it*. Those four now agree with the body around them: the summary fixes what the slice HIT, a false claim is reported, a returned *file it* verdict is performed by the seat that decided it, and with no dispatcher live the finding goes in the hand-back, which is the whole of what that seat has.
- **The fifth was the fenced-path ask answering itself two ways in one file.** That reference offered *three answers* to a fence question and closed *there is no fourth answer that ends in a ticket* — while the dispatcher's own reference has always listed **four**, the fourth being *File it*, with the filing already attributed to the dispatcher, and the dispatcher's review reference twice says *the same four answers*. The implementer's copy was the outlier. It now carries four, the fourth naming the dispatcher as both the seat that returns the verdict and the seat that performs the filing, and the load-bearing negative survives as what it was always for: **no answer ends in a ticket the implementer opens.**
- **The dispatch spine contradicted itself one line apart.** Step 5 says *fix what is wrong outside your owned files, in this PR — not a sweep and not a report*, and the ⛔ beneath it still read *a slice that runs no pass still sweeps*. It now states what replaced the sweep.
- **The `Filed from behind a fence:` apparatus is gone at both ends**, having lost its only producer: `/pipeline:write-issue` no longer instructs a filer to add the line, and the reconcile no longer carries a handling class for an issue arriving with it.
- **The two seats that still file keep it, and now say WHO performs it.** The dispatcher's answer to unfinished work is still a filed and linked issue and the loop still files its *Adjacent* verdict — what was missing was the performer, left to be inferred from the seat that decided. The dispatcher's reference names itself as the filer; the reconcile's re-disposition population and its rate population both drop implementers, which can no longer file, and keep the loop's own filings and the dispatcher's. A finding crossing into another repository is untouched — that is the close-out's act, gated per project.
- **The mental model described the seat the release had already rewritten, and it was never the rule's to begin with** — its *Implementer* entry predates the deciding release entirely, so the fix landed everywhere the rule was stated and left the page a reader goes to for the model itself still saying the implementer *files as a linked issue*, files *when no dispatcher is there to answer*, and *goes looking for such findings on a schedule*. All three clauses now match the rule. The *Dispatcher* entry beside it, and the line giving the loop *fold-vs-file, sizing and every filing itself*, are correct and stay byte-unchanged — a filing page has lines that go and lines that stay, and they sit one line apart.
- **One rider still handed the implementer an obligation to file.** The reconcile's *"Filed" means filed* rider read *the follow-up-ownership rule binds this loop as it binds an implementer — a bullet in a report is not a follow-up*, which after the deciding release is false exactly where it is applied to that seat: a bullet in its hand-back is now the whole of what it owes. The rider names the two seats that file.
- **The hard-rules page loses the economics the release replaced**: the ask-versus-file test (*would I otherwise have filed this, or sat on it?*) and, in the same breath, the scheduled sweep that went looking *on a schedule rather than waiting to bump into a fence*. Asking is now stated as the only disposition that seat has beside fixing. The arc's filing rate three lines below it is the loop's and still live, and is unchanged.
- **Unchanged:** every seat that genuinely files. This release narrows no disposition — it removes prose that outlived the decision and names the performer wherever a filing is still decided.

## 5.1.0

- **Fixing is the default and filing is gone, because the scope model made a defect structurally unable to be part of the job.** An implementer read, in order: `Owns` is "the files the slice may CHANGE, never the files it opens to do the work"; a path belongs to at most one slice of a wave; *File your follow-ups BEFORE you hand back*; *ASKING IS THE DEFAULT for anything outside the fence*. Scope was therefore a closed allowlist, and everything in neither list — the UNLISTED MIDDLE, which is most of a repository — could be neither changed nor ignored. The only exits offered were ask and file, so agents filed, correctly, by these rules. A run of this pipeline produced roughly one new issue per issue closed.
- **The asymmetry is the whole defect: writing the sentence that describes a defect costs more than deleting the defect**, and the sentence is only the first payment. What follows is a read, a discussion, a grounding pass, a worktree, an agent, a gate run and a merge — to do what one edit would have done, while the defect ships. The expensive half is finding it, and the finder has already paid that.
- **`Owns` is a floor rather than a ceiling** — the files a change must reach, never the only ones it may touch — and the unlisted middle is fixable. Silence is not a fence; a grounding pass that wants a path left alone says so and gives the reason.
- **`Do NOT touch` guards collisions and nothing else, and should stay nearly empty.** It names a file another agent is editing right now. It is not a scope statement and carries no judgement about whose problem something is. What it prevents is a merge conflict, resolved in under a minute by whoever merges second; what it costs, drawn any wider, is a defect left standing and a unit of work invented to go back for it.
- **Two slices wanting one file no longer splits a wave, delays one, or invents an ordering.** Note the overlap so the second merge expects it and run them together. **A real dependency is the only thing that sequences anything** — and a short chain is one agent doing A then B in one worktree, not two slices, two gate runs and a wave boundary to express "in order".
- **The implementer fixes what it finds**, in the PR already open, each out-of-slice repair in its own commit so a reviewer can keep or drop it. It escalates on two things only, neither about ownership: a fix large enough to be its own unit of work, and one that would overturn a deliberate design decision — one sentence, carrying on meanwhile. **It opens no GitHub issue in any circumstance**; filing is no longer a disposition available to it, and the `Filed from behind a fence:` apparatus goes with it.
- **The scheduled sweep is deleted outright.** The old rule sent every slice hunting for out-of-fence problems before every push, on the reasoning that a reactive trigger only catches what you bump into. That is true and it is the point: a pass whose purpose is to find work always finds it, and the backlog it produces is indistinguishable from progress right up until nobody can ship. Fix what you hit; do not go looking.
- **Unchanged:** the dispatcher's judgement, the gate, review and merge mechanics, and the epic and wave machinery. This changes what an implementer does with a defect it finds, and what grounding is allowed to mean by scope.

## 5.0.0

- **One home for the steps this pipeline owns, and the citation rule opens to a third bounded target.** `skills/procedures/` holds the steps every seat runs identically — the worktree helpers' frozen command-line contract, what each `.agents/worktree.json` key means and what its absence means, and the one file naming a host's tools, models and paths. It is a third cited-and-never-citing home beside the concept map and the ground rules, admitted on its own property: a PROCEDURE whose STEPS are identical at every seat — the command and its flags, the order they run in, the meaning of the values it reads, the host tool that runs it, and what to verify once it has. What a seat DOES about the result stays a rule and stays where its reader acts. `skills/glossary/` and `skills/ground-rules/` were already skill directories whose only job is to be cited, so nothing new was needed to create one.
- **The planned figure was wrong by half and the shape of the change was wrong with it, so the scope was re-derived rather than executed.** The plan costed roughly 9,100 words as three whole files moving; measured, those files carried 1 and 5, 3 and 15, and 4 and 0 occurrences of the two seat names, and the guard this change adds would have failed every one of them on its first line. Most of the worktree reference is dispatcher policy — its four invariants are addressed to one seat, *the rest of step 2 is always on you* — and the config reference's *Gate mode* opens *By default the implementer runs `scopedCheck`*. Those are rules per stance, and a rule does not become citable because restating it is inconvenient. What genuinely had no per-seat form was 4,299 words, and it moved as an EXTRACTION rather than as three renames: the helper contract, the key meanings, and the host table left their files while every stance-specific rule stayed in place.
- **The guard is the extraction's own admission test rather than a fence around it, which is why it decided line by line what could move.** ⛔ An entry in that home may not NAME A SEAT: a seat's name appearing in one is the mechanical tell that the prose around it is what a single stance does, and moving such a rule into a shared home hands a rule with one reader a second one rather than removing a duplicate. It ran against the candidates before they moved and it red on three of them, each of which was then split rather than relocated: the `gate`, `scopedCheck`, `enqueue`/`drain`, `briefConventions`, `docsPaths`, `sharedResources` and `reclaim` key bullets each shed a trailing clause naming who acts, every one of which was already stated at that seat; and the host table's four occurrences were rewritten to name the RELATIONSHIP rather than the stance — *reach the agent that SPAWNED you* — which is also more correct, a reviewer's parent being an implementer rather than a dispatcher. **The seat set is the whole pipeline's rather than the two obvious names** — dispatcher, implementer, reviewer and searcher, the seats the ground rules themselves enumerate, plus runner, the process that drains a gate queue and comments a verdict. Two names were what the plan proposed and they would have missed two live instances in this home's own first draft: `a runner` inside one config key's meaning and `a searcher` inside another's, both sitting green under the narrower pattern. Each was rewritten rather than exempted, and second person was the way out of both. An enumerated ban is satisfied by every form it omits, so the list is stated as the floor and a new entry is adjudicated against the property. **Second person is deliberately permitted there**, the one place this guard differs from the concept map's: a definition describes a thing, while a procedure legitimately says *run this, then verify that*, so importing the `you`/`your` ban would fail every procedure ever written.
- **Check 12's third target is whole-segment equality, and that is load-bearing rather than incidental.** The cited target is cut out as one path segment and compared with `=`. Written as a prefix match, a glob or a `case` pattern it would have admitted `skills/ground/` — a PASS — as a citable target for free, its directory name being a prefix of `skills/ground-rules/`, and the check could then no longer say that a pass may not be cited: nothing reds, and the corpus simply becomes citable. Both properties were tested rather than argued — citing the grounding pass from another skill reds, and so does an ordinary fourth target — and the rationale beside the comparison now says why a fourth arrives the same way or not at all.
- **The home is `procedures/` because `mechanics/` already meant the opposite, and the word was checked against the corpus rather than chosen for fit.** The concept map has carried a `mechanics/` subdirectory since 4.8.0 whose stated scope is *how something this pipeline does not own behaves: git, GitHub, the `gh` CLI… true whether or not this pipeline exists* — and it says in as many words that **a citation naming `mechanics/` is telling its reader that before they open it**. This home is the opposite: the plugin's own `bin/` contract and its own config schema, owned here and changed here, going wrong by drifting where the other goes wrong by going stale. A top-level `mechanics/` would have made one path segment signal two contradictory things and put two near-synonymous captions five lines apart in the tree diagram a reader is handed first. `machinery` was rejected on the same test rather than adopted as the obvious alternative — the README already uses it for `bin/`, and this release loaded *the machine* to mean the host and capacity a dispatching seat holds. `procedures` occurs nowhere in shipped prose, carries no prefix against any existing directory, and completes the triad so that each home is named for what it holds: the glossary holds definitions, the ground rules hold rules, and this holds procedures — which makes the admission property readable off the directory name. The concept map's own definition was left untouched: a definition does not move to fit a name.
- **Check 17 closes the door behind it, as check 14's sibling over a different home.** Every `.md` under `skills/procedures/` that git tracks or that is untracked and not ignored, the spine included, is held to three properties: no seat named, a row in the spine for each entry, and each entry cited by at least one file outside the home — that last one catching this change's own failure shape, since prose extracted into a new home whose restatement was deleted and never re-pointed leaves no dangling path for the path check to find. Demonstrated both directions and for every name in the set: each of the five seat words added to an entry reds the gate at 18 ok and names the file, and removing it returns 19 green. **The check reads its file list line-at-a-time out of a file rather than iterating an unquoted variable**, because a path holding a space word-splits into two paths that do not exist, both skipped — which would drop that entry from all three tests while the check still printed ok, the silent-drop shape rather than a loud failure. Proven by adding an entry whose name carries a space and watching all three tests report it.
- **The five restating seats become citations, and what was left is named rather than missed.** Citations now: the onboarding pass's missing-config paragraph, its key-set preamble, its helper-extension warning, its later-change paragraph and its `epicMerge` sentence; the release pass's frozen-config sentence, its config read, its worktree cut and its `bumpFiles`/`changelog` steps; the loop's step-0 precondition, its sync-before-first-cut sentence and its `upstreamFindings` bullet; the quality pass's `scopedCheck` budget; and the grounding pass's config read and integration-branch bullet. Left deliberately, and reported as such: the onboarding pass's *Source it from* table, which answers where a value comes from rather than what a key means and is that pass's own work; its Step 4 verification sequence; and the release pass's routing logic, which reads the same keys to make a decision only it makes. Five italic *Per-project config* pointers inside the dispatch pass were re-aimed at the key entry because the key they pointed at had moved, and the two that point at *Gate mode* were left, that section having stayed.
- **The conventions file's own anti-drift rule had drifted, and the fix was to drop the number rather than reconcile it.** `AGENTS.md` stated the citation rule as *a skill cites its own references and nothing else* — never naming the two homes that were already permitted, so an agent reading the file every brief points at would not have used the home this change builds. That bullet now names all three with their three admission properties and the whole-segment comparison. In the same reading, the rule's own rationale carried a reference-web count of 89 there against 96 in the gate, one historical fact with two figures and nothing comparing them, sitting inside the one rule written to stop exactly that. Neither is checkable now and it is not a number anyone acts on, so both claims are dropped instead of one being picked, which removes a drift surface rather than re-seeding it.
- **Docs, and the coordinates a rename owes.** `docs/adding-a-skill.md` states three permitted homes with their properties, the whole-segment-equality property and the new check; `docs/per-project-config.md` names the canonical key entry and re-aims its config-window link; `README.md` counts eleven skills in BOTH places it states a count — the second, in the install-verification line, disagreed with the first until a reader pointed at it, and nothing in the gate compares either against the directory count. Its tree diagram grows, and both `mechanics` captions were rewritten onto the OWNERSHIP axis, since *the procedure identical at every seat* and *how one operation is performed* stay near-synonymous however the directories are spelled: one home holds what this pipeline owns, the other what it does not and can only let go stale. **And the admission property itself was made to agree across all five places that state it** — the conventions file, the contributor guide, this entry, the gate's own comment and the home's spine — which had drifted to a four-element list in three of them and a five-element list in two, the missing element being *what to verify once it has*. Converged up rather than down, since a procedure's steps include what to check after them, and nothing compares these copies. `docs/mental-model.md` needed nothing — its declared trigger is the loop, a grounding depth, the branch levels or where review approval lives, none of which moved — and neither did `docs/hard-rules.md`, whose claim that rules identical at every seat live in the ground rules is still exactly true, the new home holding procedure rather than rule. Four stale path citations in this file were re-aimed for the same reason the last release re-aimed thirty-seven: a path is a coordinate the gate must resolve. No claim any release made is touched, proven by applying the same transform to the fork-point file and diffing.
- **Corpus:** `skills/` grows to 85,086 words from 84,158 — a net 928, and the growth is the point rather than a cost to explain away. 4,299 words left three files and 5,228 arrived as a home that needs a spine and three openings; the duplication actually removed was a handful of clauses, since the restating seats restated FACTS in passing rather than paragraphs. What the change buys is one authoritative copy of each of those facts with five citations pointing at it, where before there were five copies and a structural ban on any of them pointing anywhere. `skills/execute/` drops to 34,390 words from 38,655, and `skills/procedures/` opens at 5,228 — both far inside the 50,000-word per-sub-skill backstop, and no shipped file near the 30,000-word one.
- **The dispatcher is the orchestrator: one seat, in one place, behind one command.** The seat that grounds, dispatches, watches, reviews, merges and reconciles was split across two skills, and every symptom traced to the split — a skill may not cite another skill's files, so the loop's dispatch step delegated worktrees, the epic branch, tier resolution, the gate, PR review and merge to the dispatch pass and then **re-taught** the divergence tick, the two levers and what a tick's prompt may carry, leaving two copies nothing could cross-check. `/pipeline:orchestrate` is now what a user types for dispatched work of **any size**, and the dispatch pass reads as reached from it rather than as a door: `orchestrate`'s step 2 is titled for the seat it is (*you are the dispatcher*), says in as many words that invoking that pass is entering the other half of its own seat rather than handing work over, and the 593-word delegation-plus-restatement is down to 322 — the deletion taking the re-teaching only, since `dispatching.md` already carried the tick, the fork-point snapshot, the drain, the question-answering, the two levers and the wakeup prompt's three riders at greater depth. **What did NOT move is the tick's requirement**, which now sits load-bearing on that step — ≈600s, armed last, a step still open until it is named — because the reader entering the merged seat is the party that has to arm it and a requirement reached only by a pointer is one a reader skips while satisfying every step in front of it. `execute/SKILL.md` loses that second entry point in **all three of the places it stated one** — the `description` frontmatter a host actually dispatches on, the `argument-hint` that invited a user to hand it an increment, and the DISPATCHER bullet — and its spine now says the seat is reached from the loop rather than typed. **The frontmatter is the one no check could see**: check 3 tests that the field is present, never that it agrees with the body beneath it, so a description still advertising the deleted door would have shipped green and gone on routing users through it.
- **The taxonomy, the bounce and the one-cycle carve-out are deleted rather than special-cased** — they existed only to manage a seam that has stopped existing. Gone: *work settled as one slice does not come here*, *a single slice sent to the loop is bounced back out of it*, *One slice never comes here*, *work the issue settled as one slice skips all of it*, the README's two-branch flow diagram and the line beneath its tables that handed an internally-listed pass to the user, and the size-routing in the grounding pass's and the tree-cutting pass's handoffs, descriptions and spines, the front door's routing table and the setup pass's ready-to-run banner. **The verdict itself survives and only its consequence changed**: the issue still answers *epic or one slice*, because that decides the epic branch and the phase map — what it no longer decides is which command a user types. **A concept sweep returns 71 occurrences of that vocabulary and only 23 of them were the routing rule; the other 48 are a different rule wearing the same phrase** — *one sub-issue is one slice is one worktree is one PR*, *ground each ready issue as the one slice it already is*, *a wave is a set of ready issues*, the concept map's umbrella entry — the tree invariant that lets a checklist line tick, and every one of them survives untouched, nine of the nineteen files needing no edit at all. **The phrase set is also narrower than the concept**: three of the routing claims deleted here — the grounding pass's *both paths*, the README's *which of two paths*, the mental model's *an epic is a loop* — carry none of those eight phrases and were adjudicated off the claim rather than off the wording.
- **The horizon step gains its single-issue reading as the general rule read at N=1, not as an exception.** It finds the horizon from the issue's phase map — the ready children of the earliest phase; a standalone issue has neither a phase map nor children, so the horizon is that issue, the loop runs one cycle, and that cycle's reconcile finds nothing because the horizon was the whole of the plan. Stated at `orchestrate`'s step 1 and step 5, in `decompose`'s spine and description, in the tree-cutting pass's handoff, and in the mental model — with the loop's termination reworded so that a cycle finding nothing left is how the loop **ends** rather than a case carved out of it. Nothing collapses a multi-phase arc: an epic still runs many cycles and still reconciles between them.
- **Corpus:** `skills/` drops to 83,038 words from 83,117 — a net 79, where the one 395-word duplication is the whole of the deletion and the rest is a wash by construction, since a routing rule a reader still needs answered leaves replacement prose behind it. The docs follow the behaviour rather than the vocabulary — the README's diagram, its two command tables and its daily-usage walkthrough, and the mental model's loop paragraph, role list and entry point.
- **A pile of already-filed issues gets a third way into the tree-cutting pass, wrapped rather than shipped one thin slice at a time.** `write-issue` had two ways in — a shape settled in chat, a follow-up a live run surfaced — and nothing that swept a backlog and grouped it. The new block mirrors the follow-up entry's shape and stays inside its length: sweep the candidates, cluster them on a shared failure or a shared surface — the same files, the same rule, the same failure — never on subject area alone, the same line Step 1 already draws before filing a new issue against an existing one, pointed here at a pile instead of one candidate. The umbrella that comes out carries the goal the cluster shares, the phase map over its children and the arc-wide verify bar exactly as an authored one does, its children being the **existing** issue numbers with their reports untouched — no re-authoring, no summarising, no restructuring, since rewriting one loses the report whoever filed it wrote — linked and checked through Step 4's own mechanics exactly as any other child, its `Part of #<umbrella>` backlink appended rather than woven in so containment stays visible without touching the report. **The reversal ships with it**: unrelated issues still go out separately, and wrapping the backlog into one arc to save a gate run trades thin-slice churn for an epic nobody can review. `co-think`'s routing table gains the row that sends a pile of loose issues here instead of answering it with the single-already-filed-issue row, and the README's row for this pass now names its three ways in ([#461](https://github.com/trinity-ai-labs/orchestration-skills/issues/461)).
- **The grounding pass is named for what it does: `/pipeline:decompose` becomes `/pipeline:ground`, in `skills/ground/`.** The pass is forbidden from decomposing — it adds no level to the plan's tree, cuts no leaf into two and merges none into one — so the one thing its name promised was the one thing it may not do. The *plan* is still decomposed, by the pass that authors issues, which is where the trigger word moves: `write-issue` is the only pass that may cut a plan into children and its trigger list carried no word for that act, so removing the word from the renamed pass without re-homing it would have left the corpus unable to answer *decompose this*. Its spine, `argument-hint` and description all stop promising the act, and **the description is the half no check can see** — check 3 tests that a description is present, never that it agrees with the body two lines below it, so one still advertising the old door ships green and goes on routing readers through it.
- **The word is the pass's NAME, the noun for what the pass EMITS, and ordinary English all at once, so all 75 occurrences were adjudicated one at a time rather than swept — and the adjudication came out in four buckets rather than the two it started with.** **61 renamed as the pass's name:** 20 `/pipeline:decompose` command names, 24 `skills/decompose/…` path citations, 3 backticked bare `` `decompose` `` s, and 14 singles — the directory, the frontmatter `name`, both halves of the `argument-hint`, the spine's title and its opening self-reference, the in-chat path's verb, the `decompose #<issue>` invocation form, the read-only rule, the no-over-decomposition rule, the all-caps trigger, the emitted breakdown's own `## Decomposition:` heading, a stale directory in a checker comment, and the Codex manifest's `defaultPrompt`. **7 renamed as the ARTIFACT NOUN**, to the word this corpus already uses 24 times for the thing grounding emits — the breakdown: *the decomposition flagged a contract seam*, *holding the decomposition*, *the decomposition flagged a shared hotspot*, *the decomposition handed you*, *a decomposition recommending nothing*, *each cycle's decomposition* and *your decomposition* every one named the pass's own OUTPUT rather than a plan being cut, and the rename left them with no antecedent, since nothing is called that any more for them to be the output of. **1 verb re-attributed:** the dispatch reference opened by telling the dispatcher to decompose the increment into independent tasks — both the cut the tree invariant forbids any seat to make and a job grounding has already done — so it now takes those tasks as the breakdown hands them over, the instruction identical and the act attributed where it happens. **6 left as ordinary English:** *one change decomposed into slices* twice, *one change decomposed into phases*, *something that needed decomposing first*, *a decomposition smell* and *a front-loaded decomposition* — a practice or a plan being cut, never this pass. **The two middle buckets came from review rather than from the sweep**, because the test being applied had two buckets and the corpus has four, so a noun for the pass's own artifact could only sort as *the English word*, and did. **The sweep's own instrument was also short by one:** `[Dd]ecompos[a-z]*` brackets only the first letter and its tail is lowercase-only, so it could not match an all-caps `DECOMPOSE` — which is exactly where the last occurrence sat, in the frontmatter trigger, the one seat a reader arrives through. The count is taken case-insensitively, and the grounding pass's own enumeration rule now says to name what an instrument **cannot see** alongside what it counts, since naming the instrument is what made this one look accounted for.
- **Wave sizing stops being the grounding pass's decision and becomes a recommendation the dispatching seat resolves — both halves in one change, because either alone is worse than neither.** The pass cannot see the gate queue, which slices are already live, or what the running host can take, so `slicing.md`'s *Sizing* now hands up a width **with the evidence only grounding holds** — which ready issues are the same mechanical change, which have an ordering between them, which share a contract seam or a fence, which owned paths overlap — and `dispatching.md` gains the deciding half beside the two rules already shaped that way, the seat writing its reason beside any departure. Landing only the recommending half would leave a field written as advice and read as binding; only the deciding half, a decider with nothing to decide against. **The principle is stated once and covers three decisions rather than three unrelated rules — the pass that reads the code RECOMMENDS, the seat that holds the machine DECIDES** — joining the model tier and the review-pass call, and `docs/hard-rules.md` now carries all three in one bullet. **Width is a recommendation rather than a tenth slice field**, the nine being canonical and a width a property of the wave; and **the separability test stays with the pass** — *must these be separate* rather than *can these run in parallel*, with disjointness a safety property rather than a reason to split — because that is a property of the plan and no queue or host moves it. The reversal: a seat may still go wider or narrower, and what this closes is a departure with no reason recorded.
- **The slice-field checker's anchors become sentinels, and fail-closed is untouched.** Check 16 located the six passages it validates by phrases lifted out of the prose it was delimiting — `## The slice fields`, `#### Sub-issue B`, `horizon emits at SLICE depth` — which coupled the registry to words this corpus renames: a rename then had to reword the anchor in the same commit or keep a stale label in shipped prose to hold the gate green, and the release that hit this first took the second of those and shipped a worked example carrying both labels. The anchors are now `gate-anchor:enum-N:begin`/`:end` pairs written beside each passage, greppable with `git grep gate-anchor`, naming no unit the corpus is organised around, so no future rename of a pass, a slice or a sub-issue reaches them. **A missing sentinel FAILS rather than skips**, unchanged and deliberately so, since a passage quietly dropping out of the comparison while the check prints `ok` is the whole failure the pair prevents — demonstrated by deleting one, taking the gate red at 17 `ok` with the file and the sentinel both named, and restoring it to 18. **Five of the six are sentinels and the sixth cannot be, which is information rather than an oversight.** One validated passage is a skill's frontmatter `description`, and a YAML block scalar carries no comment: anything written inside it ships in the description, and a pair at the key boundary instead would widen the compared scope from the field run to the whole description — which in `prose` mode, where a spelling anywhere in the scope counts, re-creates one level down the very defect the scoping exists to prevent, since `model` and `verify` are bare aliases and one more sentence there could satisfy a field the enumeration had dropped with nothing firing. So those anchors stay phrase-based and a rename of the depth vocabulary adjudicates them by hand: **correctness of the guard beats uniformity of the mechanism.** The fenced template is the other awkward placement and it does stay tight — no invisible comment survives a code fence, so that pair rides on two heading lines with the prose above telling a reader not to copy them into what it emits. **Six passages against nine fields, unchanged, no tuple deleted — and one scope tightened:** the mental-model table cell was compared whole, and the four characters of `owns` sit inside the word `downstream`, so that field read as present whether or not the enumeration named it; its sentinels now bracket the field run alone. **The filed issue is partially addressed and stays open**, since the vocabulary its anchors were coupled to is the tracked unit rather than the pass, and one passage still carries phrase anchors ([#438](https://github.com/trinity-ai-labs/orchestration-skills/issues/438)).
- **Contention becomes an axis of wave width, beside the serialized gate.** *Sizing* priced a wave against the gate as a serialized resource and against a project's **declared** `sharedResources`, and neither reaches CPU: that key reads a declared list and CPU is never on one, so the section states the shape instead — concurrent implementers, their review readers and their targeted test runs all contend with whatever the runner is gating, and a suite with thin timeout headroom reds on load alone, naming a failure that is real, reproducible and nothing to do with the change under it. **The reversal is kept rather than hidden**: the same commit reds under concurrent implementers and passes on a quiet machine, so it is a cost of the width that was chosen rather than a flaky suite for anyone to chase. The other finding filed with it — that a gate verdict cannot tell a cache replay from an executed step — needs the gate runner and is deliberately left open ([#422](https://github.com/trinity-ai-labs/orchestration-skills/issues/422)).
- **Docs, and the changelog's own coordinates.** The README's flow line, the pass's row and link target and the `decompose/` node in its tree diagram; the mental model's pass reference, whose sentence about the loop deciding wave assignment and sizing was already right and is now consistent rather than in tension with the pass; `docs/hard-rules.md` for the third recommends/decides rule; and `docs/adding-a-skill.md`, which gains the sentinel contract, because an author can now delete an HTML comment that looks like cruft and red a gate with nothing telling them why. **And `CHANGELOG.md`'s own 37 stale path references are repointed, none of its claims touched** — 36 of them are `skills/…md` citations the path-citation check resolves in every tracked `.md`, this file included, so they would have dangled and red the gate before this release's own checks ran, and the 37th is a bare directory mention that check cannot reach but which would have named a directory that no longer exists. **The 9 `/pipeline:decompose` command names in earlier entries deliberately STAY**: a path is a coordinate the gate must resolve, while a command name in a released entry is a claim about what that release shipped, and repointing those would have an earlier release claiming a command it never shipped.

## 4.27.0

- **An edit a late fence grant produces now has a named reader.** A dispatcher grants a fence on its own tick with no view of where the implementer sits in its flow, so a *take it* routinely lands after `/pipeline:review` has closed — and that pass reads the tree at one moment and re-opens for nothing, leaving the edit it produces read by nobody while a hand-back reporting "grant answered" looked identical to one answered before the pass ran. The class is named at both ends now, each seat in its own voice: `dispatching.md`'s *Take it* answer and `skills/review/SKILL.md` step 3 each say what becomes of a post-pass edit without the reader opening the other, and each names the reader it does get — the dispatcher's read of the diff. `execute/SKILL.md`'s spine gains the clause on its change-nothing rule, keyed to the **pass** reporting rather than to the last reviewer, since applying findings is that pass's own normal output and must not be labelled unreviewed. `implementer.md`'s hand-back distinguishes a grant acted on **before** the pass from one acted on **after** it, and reports it only where the slice ran a pass at all, whether one runs being the dispatcher's per-slice call. `reviewing.md` carries the carve-out at the rule it narrows — a goal verdict formed before a post-pass edit does not reach it — and sends the dispatcher to read that file against the diff itself. **And naming the *before* branch exposed the half of it nothing covered**: a grant taken before the pass leaves every reviewer briefed against a fence that has moved, so the granted edit sits inside the diff and outside each reviewer's stated bounds and is either flagged as drift or skipped as another slice's business. `skills/review/SKILL.md`'s in-scope list now says a grant the caller already worked under supersedes the brief's fence on the paths it names, which makes those paths in bounds for the readers and puts them in each brief rather than leaving a reader to infer them from a diff that contradicts its own boundaries. No new reviewer and no re-open: the reader is the one the flow already assigns, and the extra read is what the rule adds ([#451](https://github.com/trinity-ai-labs/orchestration-skills/issues/451)).
- **A grant over a repeated thing is an enumeration, derived rather than listed, and written as paths.** *Widen the fence for that NAMED path and nothing wider* covers one path and said nothing about a grant whose subject is *every occurrence of X* — so the extent arrived as the locations the dispatcher happened to have seen, which is worse than a refusal: the slice applies a short list and the tree is left with some copies corrected and some not, reading as disagreement rather than as staleness. The grant rule now meets the bar a brief's enumeration already met — derive the extent from a command that filtered nothing, say what the count counts, and say the list is a FLOOR whose missed member is landed, asked about or reported — plus the clause that outranks it: **sweep by the claim, not by the value**, since copies sharing one stale value are all found by grepping that value and a copy carrying a *different* stale one is invisible to exactly that sweep. The grant is written as the named paths the derivation resolves to, which keeps *nothing wider* literally true, and **the whole extent joins the next tick's on-scope set** — carrying one member while the slice edits N is how a dispatcher fires a false divergence alarm on its own grant ([#444](https://github.com/trinity-ai-labs/orchestration-skills/issues/444)).
- **A wave's price names the unit it spends, and the too-small direction gets the route the too-big one had.** Both sentences that price a wave counted the review as one unit, while the pass dispatches a fresh reader per dimension — so a reader sizing from either sentence alone under-read the cost by that whole multiple. Both now price it as several readers rather than one, up to one per dimension, with how many fire that pass's own per-slice call, and neither sends the reader to fetch a count it cannot reach from where it sits. The diff a dispatcher reads per PR goes back into the price beside them, being the one cost that is never zero. The safety valve gains its second direction: *these N ready leaves are one PR's worth of one change* is reported onto the issue exactly as *cannot be ONE PR* is, on evidence only grounding holds — the same mechanical change, no ordering, no contract seam, no differing verify bar, with disjoint owned files excluded as the constraint every wave already meets rather than evidence of anything. It stays a **report**, and both directions are argued from the one defect they share — **the unit the board holds and the unit that lands stop being the same object** — each taking the half that is true of it: a cut leaf lands work no tracked item stands for, so no line can tick, where a merged pair ticks both lines at once, so neither item's `Verify` was ever scored on its own and the board cannot say what was reviewed. `orchestrate/SKILL.md` answers it in the same seat and the same way as the oversized direction — re-author the leaves as one at issue altitude, collapse their checklist lines, ground it as one slice — never by briefing one implementer on two issues, which is one PR closing two tracked items. `slicing.md`'s sizing test turns from *can these run in parallel* into *must they be separate*, with disjointness named as the safety property that makes concurrent work safe rather than as a reason to split. The move is called a **merge** throughout, since *fold* already means routing discovered work into the remaining plan ([#450](https://github.com/trinity-ai-labs/orchestration-skills/issues/450)).
- **Ground rule 11: every sub-agent's model tier is a choice stated at the spawn, never inherited.** The tier rule existed at exactly one spawn hop — the dispatcher's, which is the cheapest one — while the seven-wide reviewer fan-out that is the bill had none at all, and a host handed no model gives a child its **parent's** model: one top-tier agent therefore produced up to seven top-tier reviewers nobody chose, and a grounding pass's searchers ran at whatever tier invoked the pass. It qualifies on `skills/ground-rules/SKILL.md`'s own admission test — the statement is identical at every seat, so there is no per-seat form that would keep separate copies honest — and it is the **sibling of rule 1**: that one bans a spawn MECHANISM because the child inherits the conversation, this governs a spawn PARAMETER because the child inherits the model, same readers and the same *no seat is outside this*. The reversal is written into the rule rather than left to inference: a genuinely hard child still gets the top tier, since what is banned is the silent inheritance and never the spend. Then the narrow half, at each seat where a reader acts — the reviewers' tier as the other half of the same per-slice selection that already decides how many fire, read-only searchers as standard tier at the dispatch that spawns them, and the dispatcher's own rule turned from *pick the tier* into *state it in the spawn, never by omission*, which is the form that reaches a fix agent and an implementer's own children too ([#457](https://github.com/trinity-ai-labs/orchestration-skills/issues/457)).
- **One seat owns the model tier now, and a dispatcher that disagrees with it leaves an artifact.** Three seats claimed the tier with three verbs: the grounding pass *named* it and the dispatcher merely *resolved* it to a model id, `dispatching.md` told the dispatcher to *pick* it from its own criteria with its own default, and `orchestrate/SKILL.md` called model tiers the dispatcher's own — nothing said which wins, and the drift ran one way only, since a dispatcher never spends more than the ground tier out of caution and a downgrade left nothing behind: the hand-back names no tier and the diff carries none. **The grounding pass OWNS it** — the seat that read the code, and the tier is already one of its fields — **the dispatcher RESOLVES that tier onto a host model and may RAISE it with a reason, while lowering it takes a written reason in the brief.** The dispatcher keeps the reversal outright: one that genuinely sees a harder slice than the grounding did raises the tier without asking. **And the two criteria lists collapsed into one**, stated where the decision is made rather than restated where it is carried out: `slicing.md`'s list, which carries the *declared-or-enforced-in-more-than-one-place* predictor `dispatching.md`'s lacked, since two lists meant to answer one question that do not match IS the mechanism — so the dispatcher's seat now carries no list, and a direct invocation with no breakdown behind it is sent to rule 11's child's-work test ([#456](https://github.com/trinity-ai-labs/orchestration-skills/issues/456)).
- **The pass that prices the review fan-out can now say whether a slice runs one.** Two per-slice decisions govern what a dispatch costs and only one of them was ground: the model tier is a canonical slice field with criteria and a second predictor, where a sweep for the review pass across the grounding pass came back empty before this release and, after it, hit only the two sentences that PRICE the fan-out — so the pass that had just read the slice's real files, consumers and falsifications priced the dominant term in a wave and had no way to say whether any given slice fired it, leaving that to a seat meeting the slice as a set of fields. It lands as **a recommendation inside the existing `Brief` field rather than a tenth canonical slice field**: the canonical nine in `skills/glossary/vocabulary/grounding-depth.md` stay nine, the gate's slice-field check and its six enumerations are untouched, and the grounding pass argues the call on the criteria it already applies to the tier — one predictor, two decisions. The dispatcher keeps *your call* and an override carries a reason rather than silence. **The reversal is written in on both sides**: the *no* is written as explicitly as the *yes*, a one-liner being the clearest *no* there is, since a recommendation that only ever says yes is a default yes and spends on every slice exactly what pricing the fan-out was for ([#455](https://github.com/trinity-ai-labs/orchestration-skills/issues/455)).
- **A reviewer is handed the verification state instead of a reason to go and establish some, and the gate ban behind it carries its reason.** The brief's contents list handed a reviewer five things — the slice's goal, the worktree path, the resolved fork point, the diff and its one dimension — and not one of them was **what had already been verified**, so a correctness reader was told not to run a gate or a test while having no way to know whether anything passed: a prohibition standing against a live incentive, with the caller holding the very evidence that removes it and throwing it away. That list gains a **sixth item in the same sentence** — what the caller already ran and what it returned, the scoped check by name with its result and the one targeted test file by path with its result — since a reader handed no verification state has a reason to reach for a command and one handed it has none. **The results are the CHEAP checks the caller ran while building**, because these briefs are written before the pass's own verify step, which runs after findings are applied, so there is no post-findings verification to hand down and none to promise; and where no test file covers the change the brief says so in those words, an absent line reading as an oversight rather than as an absence. That positive form is the one this file already calls its own house style, which leaves the **prohibition as the backstop rather than the mechanism**: a bare *don't* reads as a formality to a reader holding a finding one command would confirm, so the ban now says what it costs — a reviewer that runs the gate saturates the machine the real gate is queued for, produces a green nobody reads, double-spends a run the caller has already paid for, and leaves that caller unable to size what it is about to enqueue, while gaining nothing it was not already handed. **And every brief asks what the reviewer RAN**, carried per reviewer into the pass's `Verification` line, which makes a blank there a fact rather than a silence — read the way an absent `Rejected` list already is. No new reviewer, no new check, no config key, and nothing a reviewer may run that it could not run before ([#425](https://github.com/trinity-ai-labs/orchestration-skills/issues/425)).
- **The write ban gets a tool-level seat, and the formatter is named as the hazard rather than left inside "writes".** It lived only in prose handed to a reader that has edit tools, the file in front of it and a plausible reason to tidy it — and a whole-file reformat contaminates the diff under review while coming out looking tidier than what the implementer wrote, which is what makes it self-concealing where a wasted gate run is not. The pass now **names a READ-ONLY agent type in the spawn where the host offers one** — no edit, write or notebook-edit tool, while keeping the reading, grepping and git history an independent reader runs on, which is the distinction the old wording missed when it argued that stripping write tools strips the reading with them; a coarse strip that does take those is still refused, and the brief is still the mechanism rather than the toolset. **Where no such type exists the brief names the class in as many words** — a formatter's write mode and an in-place editor ARE writes to the tree — with the reason attached: one of those rewrites a file wholesale, the result passes a lint check, the diff's size is the only sign anything happened, and a reviewer does not read a `--write` flag as a write until told that it is. The detection half needed nothing: the caller already reads `git status` and `git log` against the fork point before it weighs a finding ([#432](https://github.com/trinity-ai-labs/orchestration-skills/issues/432)).
- **An implementer tidying its own PR comments removes by IDENTITY, never by recency.** In-line gate mode tells an implementer to comment its gate verdict on its own PR, and a stale verdict naming a superseded head is genuinely worth removing, so the tidying impulse is right and the flow asks for it. What was missing is that the PR is a **shared surface and one account authors every party's comments**, so `author.login` cannot tell an implementer's comment from its dispatcher's: *the verdict before the current one* is reasoning that matched a dispatcher's fence-grant record, and deleting it left a diff editing outside the brief's fence with nothing on the PR explaining why — which is the artifact that grant exists to be. The instruction now names the comment id, reads that comment first, and leaves one it cannot establish it wrote, saying so in the hand-back. **Plus the cheap half at the dispatcher**: *already posted* now means *still there*, so each grant is read back on the PR and a missing one re-posted before that round's review. Tidying a stale verdict stays permitted, and a duplicate left behind by an edit that appended rather than amended is tidied on that same test ([#454](https://github.com/trinity-ai-labs/orchestration-skills/issues/454)).
- **Written at the seats each claim reaches.** The late-grant reader: `execute/SKILL.md` step 6, `dispatching.md`'s *Take it*, `implementer.md` at the four answers and in the hand-back, `reviewing.md` at the goal-verdict rule, at the grant-onto-PR rule and where a late question is answered, `skills/review/SKILL.md` step 3 and its in-scope list, `docs/hard-rules.md`, `docs/mental-model.md`. The enumeration grant: `dispatching.md`, `implementer.md`, `docs/mental-model.md`, `docs/hard-rules.md`. The wave price: `decompose/SKILL.md`, `slicing.md`. The valve's second direction: `decompose/SKILL.md`'s description, its spine prohibition, its safety-valve paragraph and its restatement, `slicing.md`'s `Owns` constraint and both *Sizing* seats and its closing line, `emitting.md`, `orchestrate/SKILL.md`, `README.md`, `docs/hard-rules.md`, `docs/mental-model.md`, `write-issue/references/arc-planning.md`, whose sizing tie-break resolved doubt toward splitting on the claim that an over-split is free, and `skills/glossary/vocabulary/umbrella.md`, whose shape paragraph classified the oversized leaf as a defect in how the tree was cut and now classifies its mirror at the other end — one clause, in the same classifying mood, since that entry is what the spine prohibition cites and a reader following the citation landed on half a pair. The model tier at every spawn: `skills/ground-rules/SKILL.md` as **rule 11**, `skills/review/SKILL.md` beside *how many fire is your call*, `grounding.md` at the read-only searcher dispatch, `dispatching.md`'s tier rule, `docs/hard-rules.md`, `docs/mental-model.md`'s dispatcher paragraph, `README.md`'s `/pipeline:review` row, and `skills/write-issue/SKILL.md` at its own read-only searcher spawn, asked about behind its fence and edited under the grant that came back — and `reviewing.md` and `dispatching.md` at the fix-agent dispatch, where the tier is decided for that round rather than carried from the build it corrects. **No count of spawn hops goes into the shipped prose**, since a figure in a rule's own sentence is a second copy with nothing measuring it and goes stale the next time a pass learns to spawn something; rule 11 binds a seat by its statement. Who decides that tier: `slicing.md`'s `Model` field, `dispatching.md`, `orchestrate/SKILL.md` where it delegates, `docs/hard-rules.md`, `docs/mental-model.md`'s slice-depth row and its dispatcher paragraph. The review-pass recommendation: `slicing.md`'s `Brief` field and its *Sizing* price, `decompose/SKILL.md`'s price sentence, `dispatching.md`'s *Review pass for this slice*, `docs/hard-rules.md`, `docs/mental-model.md`, `README.md`'s `/pipeline:decompose` row. The verification state in the brief, with the gate ban's reason and its report line behind it: `skills/review/SKILL.md`'s reviewer-brief contents sentence, the ban restated beside it, its *Conventions* dimension block and its `Verification` report bullet. The reviewer write ban at tool level: `skills/review/SKILL.md`'s tool-restriction rule. Removal by identity: `implementer.md`'s in-line gate paragraph and `reviewing.md`'s grant-onto-PR rule. **Checked and left alone:** the rest of `skills/glossary/` — a grant is *defined* there and the enumeration claim does not change a definition, and `umbrella.md`'s own definition does not move either, the new clause landing in the instance list it already carried; `write-issue/SKILL.md`'s *no seat downstream can cut it*, still true, since the grounding pass gains a report in both directions and the power to act in neither; `co-think`'s multi-subsystem split and the implementer's file-size cap, both a different *split*; `orchestrate/references/reconciling.md`'s fold, which is the established sense; the review pass's own reader count, deliberately left as a property rather than a figure, since a number written into a sizing sentence is a second copy with nothing measuring it; and both pre-existing statements of the **cut** direction — `write-issue/SKILL.md`'s *a checklist line that cannot tick* and `docs/hard-rules.md`'s *leaving churn as the only countable thing* — which are true of that direction and stay exactly as they were. Left alone for the six added here: `skills/glossary/vocabulary/grounding-depth.md`'s canonical slice-field list, read to confirm it was undisturbed and deliberately not edited, since the review-pass recommendation rides inside `Brief` — nine fields, and the gate still reports six passages against them; `scripts/`, which gains no check for any of the six, every one being a property a reader adjudicates where an enumerated pattern would be a green that means nothing; `skills/procedures/host-tools.md`, whose Codex rule already says that setting `model` alone resets effort *so a top-tier slice runs at a tier nobody chose*, which is rule 11's own mechanism one layer down and needed no change; `skills/execute/SKILL.md` steps 6 and 7, where the spine has its reader open the ground rules before acting, so rule 11 reaches both of its spawn hops without a restatement, and where the instruction to comment a gate verdict reads in `implementer.md` rather than on the step; `skills/co-think/`, `skills/setup/` and `skills/cut-release/`, each of which declares no sub-agents at all, so there is no spawn for a tier to name; and `skills/review/SKILL.md`'s existing bans on a reviewer committing, pushing, posting or dispatching, which the two reviewer claims narrow the enforcement of and leave untouched.

## 4.26.0

- **The tick's instrument now answers the question the stall rule asks.** The dispatcher's snapshot prescribed `git diff --stat $FP`, and the stall rule further down the same list escalated on the worktree being *byte-for-byte unchanged* across two ticks — a summary and an identity, read as though they were one predicate. In a two-slice wave two consecutive ticks returned the same `11 files, +111/-32` while the implementer rewrote the bodies of those files, and the dispatcher came within one message of resuming a healthy agent mid-edit; the same list already said as much three bullets in — *in a prose-shaped repo a diffstat measures nothing* — without the stall rule noticing. The snapshot keeps the diffstat for **where** and gains a **digest** for **whether anything changed**: `git diff $FP`, the untracked listing, and that listing's contents, piped through `git hash-object`, which writes nothing. **Names go in beside content**, since hashes alone come back equal after a rename that keeps its sort position and an agent moving new files into place then reads as stalled, and **the hashing is batched rather than run per file**, since the per-file form drops a path over the shell's command-line limit onto stderr and leaves every later edit to that file invisible — the exact silent identity this change exists to remove. The digest rides into the next tick's prompt as the measured value a correction's expected value already is, **paired with the fork point it was taken against**, since two digests taken against different fork points compare nothing ([#446](https://github.com/trinity-ai-labs/orchestration-skills/issues/446)).
- **A precondition this seat cannot observe is gone, and an unchanged digest now buys a question rather than a resume.** The stall trigger's second conjunct was *no children are live*, and 4.25.0 put the same thing in its tell — but a dispatcher's listing enumerates the agents it spawned, and a sub-agent is not given that tool at all, so a grandchild is invisible from the dispatcher seat and the conjunct was satisfied by guessing. The tell is now the uncommitted full worktree and the absent PR; the stall check moves into a bullet of its own; and two consecutive ticks at the same digest send the message that asks what the agent is waiting on — never one telling it to carry on, never a re-dispatch. **The terminal step is the tick after that message**: the same digest again, with no answer or one naming a wait nothing will re-invoke, resumes it, which is what a reported wait on a check or command it started is by construction. **The asymmetry is stated where it fires** — a missed stall costs one more tick, where resuming an agent mid-edit spends its run — beside the note that instruments sharing a blind spot agree with each other, a depth-limited file scan, a process sweep for test binaries and a log's mtime all falling silent on an agent that is editing code. **A review slice gets a WINDOW rather than a standing exemption**: its brief freezes the tree from the moment its reviewers go out until the last report lands, so *my reviewers are out* is the answer that clears one tick and expires at the next.
- **Written at the seats the new lever reaches.** `implementer.md` states that a question from your dispatcher is answered before you carry on, since that seat can read the worktree and nothing else and silence is what resumes you; `orchestrate`'s rule on what a tick prompt may carry admits a worktree digest beside a correction's expected value, paired with its fork point; `platforms.md`'s listing row says what that listing's scope is — the agents you spawned, never their children — which is the claim the dropped conjunct rests on; and the tick's carry paragraph carries the digest with its fork point. **Checked and left alone**: `docs/hard-rules.md`, which carries no tick or stall bullet to pair, and the completion instrument proposed in [#440](https://github.com/trinity-ai-labs/orchestration-skills/issues/440), which does not exist yet — the review-slice window is recorded on that issue instead.

## 4.25.0

- **An agent waiting on sub-agents it dispatched ends its turn — it never makes a call only to keep the turn open.** Every seat that spoke about ending a turn said it in the negative — *end your turn at the hand-back, never on a wait*, *this pass ends at its report, never at a wait* — and exempted an agent's own sub-agents only in a trailing clause, while `/pipeline:review` said in the same paragraph that waiting on all of its reviewers is how the pass works. No seat said how to hold that wait. Implementers running the review pass as background sub-agents squared the two by keeping the turn open: after dispatching their reviewers they spawned placeholder agents told to reply "ok", ran `echo "still waiting"`, and tried a `sleep 30` the harness blocked, apologising each time and doing it again. One spawned 153 placeholder agents across a twenty-minute review, each placeholder's completion waking it to spawn the next; over a month of transcripts, a heuristic count per sub-agent transcript found 88 sub-agents with three or more children of their own making such calls against 268 that waited cleanly — on reviewers, simplify agents and docs searchers alike. Every time one of them did end its turn, the next report re-invoked it, and its dispatcher's transcript shows no notification while it waited. An agent that caught itself spawning placeholders and cited the spawn-authorization rule against itself switched to `echo`, so **a new ground rule 10 bans the move by its purpose rather than its tool** — a call whose result the agent does not need, made so its turn does not end — and states the wait positively: where the host re-invokes the agent as each child reports, end the turn with no tool call, which hands nothing back. A host call that blocks on a child, and a tick or watch a pass requires, are not the banned move.
- **Written at every seat that describes the wait.** `/pipeline:review` step 3 now says to wait on reviewers the way the host wakes the agent — an ended turn where the host re-invokes it, a blocking call where that is what the host gives — and no longer asserts that every host re-invokes it once per reviewer; its background-check ban keeps *never at a wait* and adds that a reviewer wait ends a turn, never the pass. `implementer.md`'s foreground-handoff paragraph and the brief block in `dispatching.md` replace the *NOT sub-agents you spawned* clause with the positive wait and the ban, the block's lead-in telling a dispatcher whose host waits differently to put its own wait in; and `platforms.md` gains a *Wait on agents you dispatched* row, its Claude Code cell scoped to a main session or a background sub-agent and its Codex cell not established. `dispatching.md`'s nested-wait bullet no longer asserts that an implementer's completion notification fires mid-wait, reads an ended turn with live children as a wait on a host whose wait is an ended turn, and drops the escalation condition that exempted an implementer reporting a wait on sub-agents — with no children live, nothing is left to re-invoke it. Ground rule 7's *never end a turn with a stash on the stack* becomes *never hand back or report with one*, since an ended turn can now be a wait. `docs/hard-rules.md` gains the rule. **The release's own three reviewers, waited on by ended turns, found** the review pass's wait written for one host, the escalation exemption, the stash wording and the unverified Codex cell. **Checked and left alone**: the review-slice brief block, `implementer.md`'s review paragraph and the execute spine's step 6, which say not to edit until the last report lands rather than how to wait; `write-issue`'s and `decompose`'s searchers, which describe no wait of their own and which rule 10 reaches through the ground rules both passes open by reading; the dispatcher's tick and `Monitor`, which return what it acts on, and its drain, detached rather than waited on; and the waits on backgrounded checks in the same transcripts, which the foreground-handoff rule already bans.

## 4.24.0

- **A baseline, when a slice needs one, is taken before its first edit — and never taken again.** The measured-value tie-break told every brief carrying a number to say *re-measure this before you change anything; the implementer's number wins*, at the dispatcher's seat, at decompose's `Brief` field and at the implementer's. It fired even when the number had been taken on the exact commit the slice forked from, so every slice paid a run reproducing a number its dispatcher already held; for a suite result it asked for the full-suite run the default gate mode bans; and it sat near the end of `implementer.md`, in the section on wrong briefs, where an implementer meets it after its first edit — the point at which *before you change anything* can only be honoured by moving the tree off the change. In one multi-worktree run the dispatcher gated the fork point, cut two worktrees from that exact commit, and briefed both to measure their own baseline first; one slice had already built its change, so it wrote the diff to a patch in `/tmp`, moved its new test file beside it, ran `git checkout -- .`, started a full gate on the cleared tree and ended its turn waiting on it, its work invisible to the dispatcher's fork-point snapshot the whole time. **The rule is now conditional and ordered**: a value handed down on the fork point, named by its SHA and by what it counts, IS the baseline and is confirmed against the merge-base rather than re-measured; a suite result a slice needs is the dispatcher's to hand down, one run covering the wave; anything else the implementer takes before its first edit. `implementer.md`'s flow line gains the step, the spine gains it under implementer step 2, and the cross-check paragraph is gone. **A recorded verdict stands in for a suite baseline only where it names every failure** — a green one does, while a red ticket keeps just its failing tail — so otherwise the dispatcher gates the fork point as a PR-less ticket on the worktree before dispatching into it, now listed among the dispatcher's own gates; a value handed down with no SHA is not a baseline, and an implementer no dispatcher sent asks whoever invoked it.
- **Git holds the work before a tree moves, and the stash is permitted — the blind pop is what is banned.** Nothing in the corpus said an agent's work must be a git object before its tree is cleared or moved. The parking rule banned `refs/stash` itself and sent agents to a named-ref park whose commands an earlier refactor had cut from the skills, so three references pointed at a *Hard rules* section for commands it no longer held — and the cut recipe did not clear a tree anyway, since `git checkout -- .` restores staged work from the index. In the same run seven slice agents used the shared stash to set work aside, most of them to take a baseline, and every one restored with a bare `git stash pop`; one popped a sibling slice's parked work into its own tree and recovered the sibling's entry only from the dangling commit. **Two new ground rules.** Before anything clears or moves a tree an agent is acting in — its own, or a slice's a dispatcher is resolving — commit the work or stash it, never a patch outside git; come back on the branch it left; and never reset a branch below the commit it forked from. And a stash is pushed with a `pipeline-stash/<branch-leaf>/<epoch>: <why>` marker and restored only by the entry that marker names, resolved in the invocation that pops it, stopping on zero matches or several — a push that saved nothing restores nothing, and a pop that fails on a conflict is resolved and dropped by its marker rather than popped again — the design the stash rule first shipped with ([#35](https://github.com/trinity-ai-labs/orchestration-skills/issues/35)). The named-ref park is retired and the dispatcher's parked-work sweep reads the stash list alone. Both commands were run against a scratch repository with two worktrees sharing one stack: each restored its own entry and left the other's alone, where a bare pop in the first would have taken the second's. The park-and-restore has one correct order and a silently incomplete wrong one, so it is also the seventh item every brief carries close to verbatim, and a reviewer's brief now bans moving or clearing the tree its caller's uncommitted change lives in.
- **Every pass reads the ground rules first.** Each pass cited `skills/ground-rules/SKILL.md` on a condition — *read it if you are about to spawn anything*, *before you spawn a search agent* — so an implementer that spawns nothing never opened it, and three rules whose statement is identical at every seat (never game a guardrail, the parking rule, never bypass the build cache) lived in `execute`'s *Hard rules (both roles)*, where only that skill loads them. Every pass's line is now unconditional — read it before acting on anything in the file — and those three move into the ground rules as 7–9 beside the new rule 6, appended so the rule numbers `skills/review/SKILL.md` cites stay put. `execute`'s section keeps the follow-up rule, which reads differently for a dispatcher and an implementer, and the pointer to the documented-suppression carve-out, which the ground rules cannot cite.
- **The review pass changes nothing until every reviewer has reported.** Step 3 of `/pipeline:review` opened on *weigh what comes back* with no count, and the host re-invokes the implementer once per reviewer that finishes, so the first report read as the pass having come back: an implementer applied findings while the other reviewers were still reading the same worktree, their findings then describing lines that no longer existed and its fresh edits reaching them as the change under review. The pass now waits for the count it dispatched, holds anything else that would change the tree — a dispatcher's answer included — until the last report lands, and names a reviewer that failed or stalled as a dimension that did not report. It is stated at step 3 of the pass and in its background-check carve-out, in the review-slice block pasted into briefs, in `implementer.md`'s review paragraph and under implementer step 6 of the execute spine. This release obeyed it before shipping it: its own five reviewers all reported before any finding touched the tree, which also means none of them read this rule's wording.
- **Written at every seat, with the paired copies moved.** Baseline: `dispatching.md`'s brief bullet, `slicing.md`'s `Brief` sub-bullet, `grounding.md`'s count clause, `implementer.md`'s flow line and baseline paragraph, and `execute/SKILL.md`'s implementer step 2. Ground rules: `ground-rules/SKILL.md`'s description and rules 6–9; the ground-rules line in co-think, cut-release, decompose, execute, orchestrate, review, setup and write-issue; `execute/SKILL.md`'s *Hard rules*; and the park pointers in `implementer.md`, `dispatching.md` and `reviewing.md`. Paired copies: `docs/hard-rules.md`, `AGENTS.md` and `README.md`. **The review pass found six seats the first sweep missed**: the refused-ticket instruction to revert a dirty tree, in `dispatching.md` and `skills/setup/references/gate-queue.md`; `README.md`'s summary of the ground rules; `docs/adding-a-skill.md`'s account of what a pass carries; the implementer's hand-back list, which had no line for a stash left on the stack; and the reviewer brief's prohibitions, which banned committing but not moving the tree. **Checked and left alone**: the attribution ban, already stated in every skill that writes to GitHub; `skills/glossary/`, which holds definitions with no action to precede; `implementer.md`'s negative-against-the-fork-point rule and `write-issue`'s matching `Verify` clause, which say which commit rather than when; `reviewing.md`'s green-modulo-baseline reading, which the dispatcher's handed-down failure set now feeds; and `bin/`, `scripts/check.sh` and `examples/`, none of which referenced the named-ref park ([#441](https://github.com/trinity-ai-labs/orchestration-skills/issues/441)).

## 4.23.0

- **The corpus contradicted itself on what a tracked item IS, inside a single sentence, and that contradiction is what decoupled a cycle from the board.** `skills/write-issue/SKILL.md`'s umbrella bullet called an umbrella's children "each piece a PR someone would want to track/close alone" and, in the next clause, "each sub is one phase" — while `skills/write-issue/references/arc-planning.md` defined a phase as "where the branch is independently shippable", which is normally several PRs. A PR and a shippable branch state are different units, and taking the phase reading forces a split downstream: the cycle lands a **wave** corresponding to no tracked item, so a checklist line cannot tick while real work lands and the only countable thing left is churn. **The answer is one sentence and it is now stated at every seat that had a half of it: the plan is a TWO-LEVEL TREE OF TASKS — umbrella → sub-issues, the children leaves — cut once where the issues are authored, and one sub-issue = one slice = one worktree = one PR, a constraint rather than a default.** Phases become the **ordering** over those children; the shippable-boundary test still decides order and grouping and no longer decides what a tracked item is. `arc-planning.md` also gains the sizing bar that was simply missing — *an item is written to close inside one cycle*, split at filing time if it cannot — which is the altitude the phase list already sat at rather than grounding ([#433](https://github.com/trinity-ai-labs/orchestration-skills/issues/433), [#434](https://github.com/trinity-ai-labs/orchestration-skills/issues/434), [#435](https://github.com/trinity-ai-labs/orchestration-skills/issues/435), [#437](https://github.com/trinity-ai-labs/orchestration-skills/issues/437)).
- **`/pipeline:decompose` had the matching split inside its own file: its description opened "The PRE-EXECUTION GROUNDING pass" while its title read "ground the horizon into dispatchable slices" and its action 3 read "Slice the horizon".** Grounding in one, splitting in the other, and nothing in the file to say which was the job. **All three now state one job: the horizon is the set of ready ISSUES, one slice each, and the pass grounds them.** The framing that settles it in one read is that **the grounding pass never adds a level to the tree** — count the levels before and after — so it walks to the ready leaves, produces the slice fields **per issue**, and cuts nothing. A **wave** is which of the ready issues run in parallel this cycle, sized against the gate exactly as `slicing.md`'s *Sizing* already priced it; the economics are unchanged and what they price is now wave width rather than a slice count the pass manufactures. `slicing.md`'s field list is untouched — only what the fields are produced *for* changed.
- **The safety valve is a report, and it deliberately does not reopen the split.** An issue grounding shows cannot be one PR is a **write-issue defect written back to the plan** — the umbrella gains another child, authored where issues are authored — and never N slices the grounding pass produces from one issue. It is stated as the same shape as the existing rule that a falsified phase boundary is reported on the issue and never re-answered there, and it is called out explicitly in `emitting.md`, because that is the obvious place a reader reaches for the old behaviour and calls it pragmatism. `emitting.md`'s umbrella section stops being "convert this issue into an umbrella of N slices" and becomes "number the leaves the plan already has".
- **The escalation carve-out is what turned every run into a queue for a person.** `skills/orchestrate/SKILL.md`'s decide-don't-ask bar made folding the loop's own call and then carved out the opposite: *"Filing is the exception, because it is the one disposition that leaves the loop's hands … a filing is put to the user with the reasoning and a recommendation."* An arc that files three items per item it closes hands back three decisions per close — and the same bullet already observed, correctly, that the loop has **two channels** to the user and that the issue channel is the larger one. **The carve-out is removed: the loop decides, folds, acts and reports**, and the one class that still reaches a person is the one already named, a product or design fork the code and conventions cannot settle. The two-channels observation stays and now reads as the reason the issue channel must not carry a decision rather than as a licence to use it.
- ***Adjacent* narrows to what is genuinely a DIFFERENT ARC** — not merely separable, not "real work worth doing", both of which read as the bar and turn every finding into a number on somebody's board. **What is neither forced nor a different arc becomes a line in the plan for a later arc rather than a number**, and the close-out reports what the arc absorbed once, as part of the release. `Fold vs. file`'s per-item economics are untouched: they were already correct, and folding is what they argue for.
- **A brief names ONE tree.** A brief could name a second absolute path beside the assigned worktree, and a check run there returns a green that is true about another branch. Every path in a brief is now inside the assigned worktree or relative to it, and where an instruction genuinely needs the repository rather than a checkout it names the **ref**, since that is the thing that is repository-wide — with the note that a phrase like *the repo root* reads as a property of the repository, of which there is one, while in a worktree fan-out it is a property of the tree, of which there is one per slice. At the receiving end the prove-you-are-there rule widens from the first action to **every later command's working directory**, a second absolute path in a brief becomes a thing to query rather than obey, and a finding that indicts shared infrastructure is tested against a mis-pointed instrument before it is believed — a green from the wrong tree and a green from the right one are identical, and so are the reds. **The corpus has THREE brief-writing seats, not two**, and the third was found by the review pass rather than by the sweep meant to find it: `skills/review/SKILL.md` hands a reviewer "the worktree path" and carried no version of this rule, while a reviewer greps call sites and runs git and so buys the same wrong-tree result — including in the red direction, which sends a reader hunting a defect that is not in the diff. **The dispatcher seat needed a carve-out the reviewer seat does not**: a brief names the slice's own scratchpad, which is deliberately outside the tree and is marked as such, where a review pass provisions none — and a carve-out restated where its condition does not hold is how an exception becomes the rule.
- **Documentation becomes an explicit conflict-map axis with a named owner, because an `Owns` intersection structurally cannot find it.** Every implementer is told to bring the docs in line, and no slice's `Owns` can name the docs it will touch — they are derived from the behaviour the slice turns out to change and discovered while building. So a wave's conflict map was computed over the one input that cannot contain them, and two slices writing one page merged clean only where their hunks happened to fall apart. The map now names one issue the owner of the shared pages and has the others report the doc change they need, **and says why the per-path check cannot find this**, so a reader does not conclude it was already covered. On the implementer side it is one clause on the pre-push out-of-fence sweep that already exists, not a new step.
- **The definition had no home, and eight seats were carrying it — so this release is a subtraction as well as an addition.** `AGENTS.md` states the test: a DEFINITION has one home, because what a thing *is* is identical for every pass and owned by none of them, so copies drift with nothing able to make them agree — and check 12 forbids those seats citing each other, which is exactly what would have kept them honest. **`skills/glossary/vocabulary/umbrella.md` defined an umbrella as "one issue that tracks several others" and said nothing about what a CHILD is**, and `grounding-depth.md` defined the horizon as "every remaining item whose dependencies have already landed" — the sentence this whole reshape is about. The first draft of this release restated the tracked unit at eight seats around those two files rather than in them. **The definition now lives in the glossary** — an umbrella and its children are a two-level tree whose children are leaves, one child = one slice = one worktree = one PR, cut once where the issues are authored; the horizon is the set of ready leaves and slice depth is what one leaf carries — **and the eight restatements were thinned to what each seat DOES**, which is the other half of the same `AGENTS.md` rule: a reader must still be able to act without opening anything else, so no seat was thinned to a bare pointer. `grounding-depth.md`'s "decided by dependency, never by understanding … how small it is … moves nothing" is deliberately untouched and still load-bearing: leaves are one slice by construction, so size never needs to gate the horizon.
- **One anchor pair in `scripts/check.sh` moved, and nothing else in that file did.** Check 16 locates the passages it compares by quoting their own headings, and two of those quotes named the unit this release renames — `"#### Slice 2 — <title>"` and `"#### Slice 3"`, in `emitting.md`'s worked example. Leaving them would have shipped a worked example labelled "Slice 2/3/4" in the release whose whole point is that the entry IS a sub-issue. **An anchor locates a passage; it does not decide what the passage must contain**, which is why moving one is not routing around the guardrail: the check still compares the same passage against the same nine fields, and it still reports **six passages against nine fields**, the number before and after. The field list, every threshold, all control flow and every other check are untouched. **Re-anchoring the registry on something stable rather than on the unit's own vocabulary is a change to the checker's design and is deliberately NOT in this release** — it is filed as its own arc.
- **The docs axis went in with a FALSE reason and the review pass caught it, so the rule stands on a narrower and true one.** The premise it was written to was *no slice's `Owns` can name the docs it will touch* — and `slicing.md`'s own `Owns` spec mandates the opposite thirty lines above ("**The docs the slice falsifies, named individually**, plus a one-line not-affected-because for any you left out"), `emitting.md`'s worked example shows a doc in `Owns`, and `skills/execute/references/worktrees-and-branches.md` draws the opposite conclusion from the same premise. **The true claim is the residue**: `Owns` names the docs grounding can FORESEE, so what escapes the per-path check is the page a slice discovers it must write only once it sees what its change did — by construction the one no list contained. Two independent reviewers reached it by different routes. **The axis also had to state its regime on an EPIC**, where handing a shared page to a live sibling contradicts *Docs land at the end* outright: there the falsification ledger already is the regime, so the axis names the pages the closing docs slice will write and leaves the pen there. And the owner assignment now reaches an implementer — `dispatching.md`'s docs block was pasted verbatim into every brief, telling each slice to write the page the map had given to one of them.
- **Written at every seat, with the paired copies swept by concept.** The tracked unit landed in `write-issue`'s umbrella bullet, its frontmatter, its phase bullet and its `You set the phases` prohibition, in `arc-planning.md`'s phase map and both sizing sections, in `decompose`'s title, description, actions 2, 3 and 4 and its lead-in, in `slicing.md`'s lead, `Owns` constraint and `Sizing`, in `emitting.md`'s worked example and umbrella section, and in `orchestrate`'s *Two grounding depths* and step 1. **Renaming `emitting.md`'s umbrella heading left one citation of it dangling in `skills/ground/references/grounding.md`**, a file outside the slice's owned list and behind no fence, so the repoint landed here and is reported rather than filed. The escalation change landed in `orchestrate`'s bar and in `reconciling.md`'s *Adjacent* and hand-over clause. The paired copies took all of it: `README.md`'s three command rows, `docs/mental-model.md`'s opening and its fold-vs-file paragraph, and `docs/hard-rules.md`, which gains two rules — never add a level to the tree, and a brief names one tree. **Checked and deliberately left alone**: `Fold vs. file`'s four hand-over shapes are the same single escalation class reached by the issue channel rather than a second one, and only their framing as an ownership transfer at close-out was sharpened; `slicing.md`'s nine slice fields and `decompose`'s closing-check pairs are unchanged, since what they contain was never the defect.

## 4.22.0

- **Three items were filed as follow-ups out of 4.21.0 that should have been folded into it, so this release is that fold.** Two of the three were edits to sentences and a checklist that release already had open. It rewrote the `Owns` field's first sub-bullet and the conflict map that leans on it without touching the field's own definition; and it corrected one false clause in `AGENTS.md`'s ceilings sentence — the headroom fraction — while a second false clause **in the same sentence**, the one naming which files the check measures, was read past and left standing. **Filing rather than folding buys each of these a worktree, a PR and a gate run to move one sentence**, and it moves the reasoning out of the run that had the files open and onto a later one that does not. **Two of the three are prose catching up to the tree rather than new rules** — the `Owns` definition and the ceilings descriptor, the latter across three surfaces in one check — while the sixth closing-check pair is a genuinely new obligation on the seat that writes a brief, which is that item's whole point ([#428](https://github.com/trinity-ai-labs/orchestration-skills/issues/428), [#429](https://github.com/trinity-ai-labs/orchestration-skills/issues/429), [#430](https://github.com/trinity-ai-labs/orchestration-skills/issues/430)).
- **`Owns` was defined as what a slice may CHANGE, while the constraint and the conflict map built on it both read the field as who a file BELONGS TO.** 4.21.0 added that a path belongs to at most one slice of a wave, and narrowed the map to name a pair of slices that will touch a file **neither of them owns** — both of which ask whether a path has an owner at all, which a permission cannot answer for a file nobody is changing. The strain shows only on the map's new case: naming a file neither slice owns, where the reader has to decide whether *owns* means *listed it* or *would be the one to change it*, and the definition answered only the first. **The field now opens with ownership as an ASSIGNMENT before it is a permission** — the slice may change what it owns, and the list is a floor on what its change must reach — which is why a path belongs to one slice and why the map can ask whether a file has an owner rather than only who is touching it. That is the reading `docs/mental-model.md` already restated and the two rules above already relied on, so this settles a definition rather than changing a behaviour. **The later sub-bullet distinguishing what a slice may CHANGE from the files it opens to do the work is untouched** — that one separates editing from reading and is still exactly right.
- **The satisfiability check 4.21.0 added for a mid-flight correction had no counterpart one seat upstream, where the brief is written.** A dispatcher now reads a correction against what the project's declared guardrails permit for the file it names, because a correction can demand exactly what a guardrail forbids and then no wording satisfies it. **A dispatch brief is the same kind of object and passed through no such check** — authored earlier and with more care, but still a set of requirements about specific files, written by a party that is not going to run the gate. The grounding pass's closing check had five pairs, and the closest in kind, expressibility, asks whether the target *can express* a requirement; it cannot reach one the medium expresses perfectly and the gate refuses to ship. **The closing check now reads six pairs, the sixth being permissibility**: any requirement against what the project's declared guardrails PERMIT for the files it names, and it is the one a brief passes while being wrong — internally consistent, expressible, reachable, and asking for something the project's own gate rejects. **The shape that produced the gap**: in the arc that shipped 4.21.0 a brief specified replacement wording carrying parenthetical cross-skill citations at two seats, `scripts/check.sh` check 12 permits only two citation targets and rejects those, and the brief anticipated the objection at one of the two seats and missed it at the other. Both failed, the slice could satisfy neither, and the run cost a full round trip — recovered only because the receiving end asked rather than obeying, which is behaviour the same release had to add at the implementer.
- **`AGENTS.md` said the two attention ceilings measure "tracked files under `skills/`", and the check measures more than that.** Check 10 selects `git ls-files --cached --others --exclude-standard`, which is tracked files **plus** untracked-and-not-ignored ones — deliberately, for the reason its own comment gives: a new skill is exactly what these ceilings exist to weigh, and it would otherwise be invisible until `git add`, a false green on the run an author actually reads. The descriptor therefore understated the check's reach, and an author reading `AGENTS.md` alone would expect a new unstaged skill not to count. **The clause now names both halves of the selection and why the second half is there**, and the check-10 file-selection comment took the same correction in the same commit — its header opened "Tracked files under `skills/`" while its own body already explained that `--others --exclude-standard` adds unstaged files — because the pairing convention is what makes the two one rule. **No behaviour changed in `scripts/check.sh`**: the instrument was right and the prose describing it was not, which is the direction this repo fixes in.
- **The fence this release was dispatched with excluded the third copy of that same claim, and would have shipped it standing.** The brief scoped `scripts/check.sh` to comment text only and said in as many words *no message string* — drawn to protect the instrument, the thresholds and the selector, where routing around a check is the failure this repo will not tolerate. But check 10's three message strings carry the claim too, and the `ok` string is the one printed on every green run: it reported `$budget_counted` **tracked** `skills/` files over a count that includes untracked-and-not-ignored ones. A corrected comment would have shipped three lines above a green line still making the old claim. **The slice raised it from behind the fence rather than editing or filing it, and the grant came back** — message text in check 10 only, the word "tracked" and nothing else, all three now reading *tracked and not-yet-staged* to match the comment header. **A message string's wording changes nothing about what passes or fails and everything about what an author is told**, so fencing it out protected the wrong claim rather than the guardrail. Check 9's identically-worded string was checked and **left alone**: it selects `git ls-files 'skills/*.md' 'skills/**/*.md'` with no `--others`, so "tracked" is accurate there.
- **The replacement wording for the three message strings was specified twice and wrong both times, and the slice held instead of shipping it.** *Tracked and not-yet-staged* parses as an intersection — tracked AND unstaged, which is a modified tracked file, already inside `--cached` and not something `--others` adds — and it says nothing about `--exclude-standard`, the half that keeps an ignored `.md` out of the count. It was specified for the comment header and repeated for the messages, and the review pass caught that the two halves of the very rule this release exists to make agree had come out phrased non-equivalently. **It resolves in two different directions, because one phrase is not right in both places**: the comment header takes the precise form, *tracked or untracked-and-not-ignored*, matching `AGENTS.md` word for word; the three messages **drop the qualifier entirely**, since what an author reads them for is a count against a ceiling and the selection is documented three lines above them — unqualified is accurate and needs no clumsy phrase.
- **Written at every seat that states one of these rules, with three checked and left alone and nothing left open.** The `Owns` definition and the closing check's pair count both live once, in `skills/ground/references/slicing.md`; the ceilings descriptor lives in the paired copies, `AGENTS.md` and the check-10 comment and messages in `scripts/check.sh`, moved in the same commit as the pairing convention requires. **The sixth pair took three further seats, and every one was found by the review pass rather than by the sweep meant to find them** — the same incomplete-sweep failure as the fence that hid the third message string, three files over. `skills/write-issue/SKILL.md`'s `Verify` bullet maps this same closing check onto an issue's own sections and named expressibility and reach by their tests with permissibility absent; it now carries the third. `skills/execute/references/implementer.md` carried a receiving-end branch for a **correction** a project guardrail forbids and none for a **brief** unsatisfiable the same way — the exact failure that produced this pair, surviving at the far end of the channel — and now carries one, stated as the case that comes back GREEN if the implementer obeys it. **`skills/execute/references/dispatching.md`'s pre-dispatch checklist is the sharpest of the three and gains a seventh bullet.** That list already reconciles a brief's fence against its verify bar and reads each verify command against its property, and it is the one moment permissibility can fire while nothing has been spent — before the worktree, the implementer and the gate run exist. It was absent there while the same file carried permissibility for a mid-flight *correction*, so the asymmetry this release closes was surviving one seat over, at the seat that writes the brief. **And the characterisation the check outgrew moves with it**: the closing check is no longer only *a slice's fields against each other*, since the sixth pair reads a requirement against the project rather than against another field — so the section heading and lead-in in `skills/ground/references/slicing.md`, and the matching clause in `skills/ground/references/grounding.md`, now say *and against what the project will accept*. **Checked and deliberately left alone**: `docs/mental-model.md`'s slice-depth row already reads the owned list as a **floor** on what the change must reach beside the boundaries as a ceiling, which *is* the assignment reading; `skills/orchestrate/SKILL.md`'s close-out bullet states both ceilings and makes no claim about which files are measured; `skills/ground/SKILL.md`'s action 3 points at the closing check and states no pair count, and its lead-in names no number to move. **Nothing from this arc is handed forward as a follow-up** — every seat the review pass surfaced was folded into this release, which is the disposition the release exists to argue for.

## 4.21.0

- **One file appeared in two parallel slices' `Owns`, split by concern inside the file, and both slices restructured it — two of two.** A grounding pass gave one slice *the tests for what the pass decides* and the other *the tests for when it runs*, and both were dispatched off the same base. Each split the file on its own concern's seam and moved blocks into a new file, deleting them from the shared one; neither could see the other. **Each slice's own gate was green, because the failure exists only in the pair**: one deletes lines the other modifies, so the merge conflicts, and resolved either way one side's edits are silently lost, the surviving extracted file then running against a fixture shape the other slice changed. Nothing downstream compares two owned lists, and *Sizing*'s economics argue the other way — a shared file reads as an argument for one slice rather than a defect in two. **`Owns` now carries a uniqueness constraint on what the field may CONTAIN, not advice on how to word a fence**: a path belongs to at most one slice of a wave, and two slices needing one file are one slice or must be sequenced across waves.
- **The conflict map was where that collision went to be noted rather than prevented, so it narrows to what remains.** It described naming pairs of slices that "will touch the same file", which a dispatcher handed two `Owns` lists sharing a path reads as a row to write rather than a slice to re-cut. It now covers a file neither slice **owns** — both adding a route to one registry, both adding a case to one exhaustive switch — and says in as many words that two slices both owning a path is a slicing defect settled by the constraint above, upstream of the map: a map row treats as a merge-time cost what that constraint treats as a slice to re-cut.
- **The correction the dispatcher sent about that shared file could not be satisfied by any wording, and it had to be withdrawn.** The project declared a hard file-size ratchet enforced by its linter; the shared file sat at 87% of that ceiling before either slice touched it and both were adding substantial coverage, so *keep every change in place and additive, do not re-home its blocks* failed the gate on file size however it was worded. One slice had already ignored it and split correctly. **A correction is a new requirement authored under time pressure by a party that has just found a problem, and it now goes through the same satisfiability check a slice's fields get at grounding** — read against what the project's declared guardrails permit for the file it names before it is sent. **Both outcomes are silent and both look like something else**: an agent that obeys ships a red gate for a reason nothing on the PR connects back to the message, and one that correctly ignores it is indistinguishable from one diverging. Where the check fails, the instruction is withdrawn on the same channel and said to be withdrawn. **And the moment a dispatcher is likeliest to send an unsatisfiable correction is the moment it has just found a shared-file collision**, which is the first gap making the second worse.
- **A correction was applied and then destroyed, and two consecutive divergence ticks read the absence as "not applied yet".** A dispatcher sent one clause of a correction to a live implementer and mirrored it onto the issue; the implementer applied it, then a sub-agent it had spawned overwrote the files it owned with a re-derived version and the correction went with them. The dispatcher deliberately chose not to re-send on that reading — the wrong call made from a correct-looking observation — and it recovered only because the implementer re-read the mirrored copy and put it back, unprompted. **An uncommitted tree carries no history**: implementers commit last, so the tick's instrument is a diff against the fork point with nothing to compare against but itself, and *not yet applied* and *applied then reverted* produce byte-identical readings. The existing rule carries each agent's last-known on-scope **file set** forward, which is breadth; a correction is a fact about **content**. **A correction is now carried into the next tick as a check with an expected VALUE** — the new number, the resolved path, the word the rule turns on — re-run against the worktree rather than re-read off the message that was sent. **The fork ban is not what covers this**: it was correct, present, and broken anyway, and the tick is the instrument that should have caught the consequence.
- **That check names an instrument that cannot produce a false ABSENT, because the two errors are not symmetric.** A missed reversion costs one more tick; a false one manufactures a correction and sends it into a run that already did the work correctly, leaving a correct agent indistinguishable from a diverging one. So: **collapse whitespace before matching** (`tr '\n' ' ' | tr -s ' ' | grep -oF`), since a line-based `grep` returns zero on a phrase spanning a hard wrap — the failure this corpus's own check 11 already had to be rewritten to survive; **take the `-F`**, since an expected value carrying `**bold**` is an invalid regex whose error exits non-zero, which every `if` reads as absent; **stop the expected value at a line-leading marker** — a comment's `#`, a quote's `>` — which survives that collapse and sits mid-phrase in anything wrapped inside one; **read a diff with `git diff -U0` rather than prefix-filtering it**, since `grep '^[+-][^+-]'` drops a changed bullet whose list marker sits at column 0, which is most of them here, and the indented ones that survive are what make the filter look like it worked; **prefer a value whose absence is unambiguous** — a count, a resolved path, a word occurring once — over a long quoted phrase; and check an absent reading against the instrument before treating it as a reversion.
- **An expected value is a THIRD category in what a tick's prompt may carry, and it rides.** That rule admitted handles and refused conclusions, and an expected value is neither: it is not something derived at arming time and re-presented as an answer, but the check the next tick re-derives *with*, so it carries its instrument beside it — an absent reading taken at face value being exactly what manufactures a correction into a run that already did the work.
- **The attention ceilings' descriptor said the largest sub-skill sits "a little over half" its ceiling, in two copies that agreed with each other and disagreed with the tree.** That is the one failure mode this pair has no instrument for: `AGENTS.md` states that the ceiling and the check enforcing it are one rule in two copies and that changing either alone leaves both halves green and disagreeing, and nothing mechanical compares a prose figure to a measurement. It was filed at 67.4% and measures **70.9%** now — `skills/execute` at 35,461 words of the 50,000 ceiling by `wc -w`, the check's own instrument and grouping. **The fraction comes out of both copies and the claim stays**: *backstops, not budgets* is the load-bearing half, the headroom moves with every release that adds prose, and check 10 already prints each sub-skill's total on green — so a figure in either sentence is a third copy of the rule with nothing measuring it. **No behaviour changed in `scripts/check.sh`**; the guardrail was right and the prose describing it was not, which is the direction this repo fixes in.
- **The instrument this release prescribes could itself produce the false absent it forbids, and it did so on this repo's own files.** The first draft said to collapse whitespace and match with `grep -o`. Two failures, both found by executing the recipe rather than reading it: an expected value carrying `**bold**` — which this corpus is saturated with — is an invalid regex, so `grep` exits **2** on it, and every `if` reads a non-zero exit as *absent*; and the collapse flattens newlines but not a **line-leading marker**, so a phrase wrapped inside a comment or a blockquote keeps a `#` or a `>` sitting mid-phrase and misses. The second was demonstrated against `scripts/check.sh` — the file this very change edits — where a phrase from the new check-10 comment reads as absent. **The recipe now takes `-F`, and says to stop an expected value at a line-leading marker.** A rule prescribing an instrument that fails the rule's own test is worse than no instrument, because it is trusted.
- **The claim that a prefix filter "drops every changed markdown bullet" was false in the dangerous direction.** `grep '^[+-][^+-]'` drops a bullet whose list marker sits at column 0 — most of this corpus — and **passes** indented sub-bullets, `*` bullets and numbered items. So a reader sees bullets in the filtered output, concludes the filter worked, and is missing precisely the load-bearing ones. The quantifier is now the true one, and the surviving bullets are named as what makes the filter look like it worked. `git diff -U0` remains the recommendation, since with no context lines there is nothing to prefix-filter.
- **The receiving end of a correction had no branch for one it cannot satisfy, so the corpus stated two rules that disagreed about the release's own subject.** The implementer's rule said a correction carrying a corrected value "is the newer fact and you act on it", with no exit — while the new dispatcher rule assumes an agent may *correctly ignore* an unsatisfiable one. An implementer following its own rule literally obeys and ships the red gate, which is this release's failure surviving at the far end of the channel; the incident behind it ended with one slice silently ignoring the instruction and splitting correctly, and silence is the half nobody can tell from divergence. **A correction the project's declared guardrails forbid for the file it names is now asked back on the same channel while both parties are live**, since obeying it and quietly dropping it are wrong in opposite directions. A rule this corpus states to more than one role is one change however many files that takes, which is what made this a missing half rather than a second line of defence.
- **The corpus's only worked conflict-map row still showed the un-narrowed shape, at the seat an emitter copies from.** `skills/ground/references/emitting.md`'s example read "Slice 3 & 4 both edit `src/routes/registry.ts`" — true under the old map and silent about the property that now makes a row valid. A worked example is copied where prose is paraphrased, so an emitter reading the narrowed rule beside a template showing the old shape reproduces the old shape. It now reads "both add a route to `src/routes/registry.ts` — neither owns it". **`Sizing`'s trigger was reconciled in the same pass**: it said to merge or sequence on "heavy file overlap", a matter of degree, where the new constraint fires on one shared owned path and is absolute.
- **`README.md` told a user to verify their install against a skill count the plugin does not report.** Its install-verification sentence said to expect "nine skills" where the same file's second paragraph says ten and the tree has ten; the release that added `skills/ground-rules/` moved the opening count and left this one behind, so the one place a reader is explicitly told to compare a number against `/plugin list` carried the wrong number. **Fixed to ten.** The "eight executables" half of that sentence is correct — four helpers each shipped in bash and in PowerShell — and stays.
- **Written at every seat that states one of the three rules or restates it for a reader outside the skills.** For the **`Owns` constraint**: `skills/ground/references/slicing.md`, as the first sub-bullet under the field so the existing predicate rule reads as its specific case, plus its parallelization plan's conflict-map bullet and `Sizing`'s overlap trigger; `skills/ground/references/emitting.md`'s worked conflict row, the one rendered instance of the rule; `skills/execute/references/dispatching.md`'s brief-writing bullet, the seat where a dispatcher reads every sibling's `Owns` and so the one place a duplicate path is visible before either agent is live; and `docs/mental-model.md`'s slice-depth row, which is where the owned-list and boundary semantics are restated outside the skills, so a constraint added to the field and not there leaves the two describing different fields. For the **correction rules**: `skills/execute/references/dispatching.md`, the sending seat — the two new bullets inside the cluster already carrying the two levers, the grant and the no-artifact rule, and the closing line that specifies the tick prompt's payload, which named the file set alone where the file set is breadth and a correction is content; `skills/execute/references/implementer.md`, the **receiving** seat, without which the two ends of one channel disagree; and `skills/orchestrate/SKILL.md`'s tick-prompt rule for the third category. For the **descriptor**: `AGENTS.md`'s *Conventions* and the check-10 header comment in `scripts/check.sh`, in the same commit, because that is what the pairing rule requires of them. **Four seats were checked and deliberately left alone**: `skills/orchestrate/SKILL.md`'s close-out bullet states both ceilings and *backstops rather than budgets* and carries no fraction, so it was already correct; `docs/hard-rules.md` carries the fence-and-grant rule but neither the two levers nor the owned-list semantics; `docs/adding-a-skill.md` describes check 11 and not check 10; `README.md` names owned files only inside a one-line pass description. `docs/per-project-config.md` gains no key, no config being added — the rules are read out of what a project already declares.

## 4.20.0

- **A folded item was folded correctly and still acquired an issue number, because the disposition placing it was an unweighted `or`.** `/pipeline:decompose`'s emitting reference offered a beyond-horizon slice "a checklist line **or** a placeholder sub-issue" with no default and no test, and then gated the placeholder on "when you want it tracked" — a preference written in the voice of a default, since *tracked* is self-evidently desirable and a folded item is a beyond-horizon slice by construction, so it met that `or` every time and the branch reading as responsible won. The `or` is now weighted: **the checklist line in the umbrella body is the default, and a placeholder sub-issue is the exception on one test — the item needs what a line cannot carry, an assignee of its own or a close of its own.** A beyond-horizon slice **is already tracked**, the umbrella body being the live remaining plan the loop re-reads every cycle, so *tracked* is not the test and a number bought for tracking alone buys nothing.
- **The rule is *not yet*, never *never*, and both seats now say when the number arrives.** One sub-issue per **horizon** slice was already required in that same file, so a folded item takes one there like any other once the horizon reaches it and it is ground to slice depth. `/pipeline:orchestrate`'s *Forced* verdict carries the matching clause, because that is the seat the loop actually reads as it folds — the emitting reference is read by the pass that writes the umbrella, never by the pass deciding an item belongs in it.
- **An implementer's out-of-fence findings had no scheduled moment to surface, so they surfaced at the handoff, where answering one costs a whole fix agent instead of one message and an edit.** Asking was already the default and the four answers already existed, but the trigger was purely reactive: the implementer asked when it *bumped into* a fence trying to fix something, and nothing told it to go look. The one place enumerating out-of-fence work sat under the handoff heading, the latest point in the run — so which disposition an item got correlated with the moment it was raised rather than with its size or its class. **The sweep is now a named step of the WORK rather than of the handoff: run it once the code is done and the docs are current, and in any case before you push.**
- **Push is the anchor, and the review pass deliberately is not.** Push is the one boundary every slice crosses exactly once and the last moment before the PR and the gate ticket exist, so an answer arriving before it is an edit in a tree still open and one arriving after it is a fix agent dispatched back into that worktree. `/pipeline:review` is the **dispatcher's per-slice call**, so a sweep hung there would inherit that conditionality and vanish on every slice that runs no pass; anchored to push it still catches whatever that pass surfaces, since the pass reads the *uncommitted* diff and the commit comes after it. **Filing did not move** — the handoff still files, and now says in as many words that it records the *answers* and is not where the looking happens. **The dispatcher gets the detector**: a hand-back surfacing an out-of-fence finding for the FIRST time is a sweep that did not run, a fact only the reviewing seat is positioned to notice.
- **The cycle record counted a level and an age, and never a flow.** How many filed items are outstanding and how many cycles the oldest has been say how much is standing and how long it has stood, and nothing about which way the pile is moving — so a level rising by one a cycle reads as noise, and a run that closed ten more than it filed and then swung to filing more than it closes shows nothing at all. The increment comment now also carries **filed this cycle, closed this cycle, and the net, where net is FILED MINUS CLOSED** so a positive net is the backlog growing, with the sign written out where the term is introduced rather than left to be inferred. **No checklist item was added**: item 8 already re-disposes every issue filed out of the arc every cycle, so the rate rides the walk that is already happening.
- **A fifth exit, whose condition is part of the rule rather than a caveat trailing it.** Two consecutive cycles at a net of zero or more **halt the loop only while items the arc filed are still *Adjacent*** — reported like any other halt, with the re-plan recommended. The condition sits inside the rule because unconditioned the exit fires on an arc that has filed nothing at all: 0 − 0 = 0, so a young arc filing nothing and closing nothing would halt on its second cycle, and where nothing is outstanding there is no backlog to transfer.
- **Both halves of the subtraction now name one population and one window, which is where this nearly shipped inverted.** A first draft defined *closed this cycle* as how many of the arc's filed issues "are now closed" — a running total, not a flow — which makes the subtrahend grow forever and reports a backlog shrinking while it grows; and it drew *filed* from the loop's own *Adjacent* verdicts while drawing *closed* from every issue filed out of the arc, so a cycle whose implementers filed three and whose loop filed none scored flat while the level climbed. Both counts now run over **item 8's population** — this loop's own filings and its dispatchers' and implementers' alike — across the window **since the previous increment comment**. The walk that gathers them is told to cover closed issues as well as open, since a closed one has left the re-disposition set and would otherwise be invisible to the count it belongs in.
- **Written at every seat that states one of the three rules or reads its record.** For the fold: `skills/ground/references/emitting.md` and `skills/orchestrate/references/reconciling.md`'s *Forced* bullet. For the sweep: `skills/execute/references/implementer.md`'s flow line, its out-of-fence section and its handoff paragraph, `skills/execute/references/reviewing.md`'s detector, and `skills/review/SKILL.md`'s *Flagged, out of scope* bullet — the richest concentrated feeder of out-of-fence findings in a run, which already stated the ORDER (the caller's dispatcher before the tracker) and named no moment, so a caller reading only that bullet carried the pile to the handoff. For the rate and the exit: `skills/orchestrate/references/reconciling.md`'s *Rewriting the plan* and the cycle-record sentence the checklist ends on, and `skills/orchestrate/SKILL.md`'s exits paragraph, now five. **The paired doc copies moved in the same commit as the prose they mirror**, since nothing mechanical links them: `docs/hard-rules.md` and `docs/mental-model.md` gain the rate on their counting sentences and the push anchor on their fence rules, `docs/mental-model.md` and `README.md` gain the fifth exit on their halt descriptions. `skills/execute/SKILL.md` took the sweep as a numbered step of its own — its *actions, in order* list says of itself that it carries every step in full, so a named step of the work missing from it is the spine contradicting the reference an implementer loads it beside; the two steps below it renumber, and `AGENTS.md`'s citation of the attribution step follows them. Its follow-up-ownership hard rule was read separately and left alone: it states an **order** — dispatcher before tracker — and imposes no moment, so a push-anchored sweep composes with it. **Four further seats stated the beyond-horizon default and were swept by concept rather than by wording**: `skills/review/SKILL.md`'s *Flagged, out of scope* bullet, the richest concentrated feeder of out-of-fence findings, which named an order and no moment; `skills/ground/SKILL.md`'s frontmatter and step 4, whose unqualified "one sub-issue per slice" advertised the disposition this release removes in the first thing a reader loads; and the two glossary entries whose glosses said every checklist line links a child. `README.md`'s one-line implementer flow was checked and left alone, since it never described the ask and so has no seat the sweep could be missing from; `skills/write-issue/SKILL.md`'s umbrella bullet was checked and left alone too, because it already gates on independent closure — the same test — and governs phases where the new default governs slices.

## 4.19.0

- **A fence grant's second half was provoked by nothing, and the half that fails is the half the reviewer reads.** The rule told a dispatcher granting a path to write the grant where it outlives the run — a comment on the slice's PR, or on the issue behind it while no PR is open yet, *repeated onto the PR once it opens*. Every other step in this flow is provoked by something: a gate verdict arrives, a hand-back arrives, a tick fires. That repeat was provoked by the dispatcher noticing, on some later turn, a fact nothing re-presents. **Five grants were made across the two slices that shipped the last two releases, and the dispatcher wrote none of them onto a PR.** It wrote each onto the issue and then instructed the *implementer* to restate them in the PR body — which worked, and is not the rule, and is the same silent failure wearing a workaround's clothes. In an earlier wave of three, two reached their PRs only because the dispatcher happened to be writing a review comment at the time, and the third surfaced only when the implementer holding it reported that the grant was recorded nowhere it could see. That is the party the rule exists to protect noticing the rule was not followed.
- **A tick rider was the obvious fix and the evidence runs against it.** A rider fires only if the tick lands between the PR opening and the merge, and in every one of those slices the implementer pushed, opened its draft PR and handed back in the same closing sequence — so no tick ever observed a PR-without-grant window. A rider would have been correct, carried forward in the wakeup prompt, and would still have caught nothing. That is not a tuning problem: the closing sequence is the designed path rather than a fast edge case, so the window a poll watches for is routinely shorter than the poll interval.
- **The write is attached to the REVIEW boundary instead, which is a gate rather than a poll.** *Before you review a PR, post any grant that slice worked under* attaches to an act that is certain, happens exactly once, and cannot be skipped without skipping the merge — and it lands the comment ahead of the only reader it exists for, which is all the PR-open boundary was ever buying. **Moving the write to the implementer is named and rejected**, because the implementer already owes its hand-back a line naming where each grant it acted on was written down, and that line is the **detector** that the write is missing — which is exactly how the third grant surfaced. Move the write there and the detector becomes the thing it was detecting.
- **The two halves of a grant are now stated adjacently wherever the grant is described, because they fail with opposite signatures.** The on-scope half fails *loudly* — forgetting it raises a false divergence alarm on the very next tick — which is why it always gets done; the PR half fails *silently*, at a reader who never learns there was a grant. A reader meeting only the loud half learns the wrong lesson about which half matters. That bar is what caught the seat this release nearly shipped without: `docs/hard-rules.md` still carried the old either/or — the grant written "on that slice's PR **or** on the issue behind it" — which is satisfied by writing only to the issue, and is exactly what the five grants did.
- **A filed follow-up was not required to name a file, symbol or route, so the instrument that re-tests its verdict could be handed input it cannot read.** Checklist item 8 intersects the files, symbols and routes an issue names against the `Owns` of the work about to be dispatched — the fact that moves a verdict re-asking a reader never will. No seat that PRODUCES a filing asked for one. **The instrument is unchanged and deliberately so**: an issue naming no coordinate is still itself the finding, its reason unfalsifiable by construction. What changes is that the filer is finally told, so the finding stops firing on a party that was never asked. **The comment-onto-an-existing-issue case is called out explicitly at every seat**, since a comment records only what is *new* about an observation and is the narrowest input that intersection is ever handed.
- **`/pipeline:write-issue` turned out to be two seats wearing one name, and only one of them was covered.** Its Step 3 *Surface* field already requires the real modules and files plus the consumers each change ripples into, so a full issue written through that pass satisfied the requirement before this release and is left alone. But that pass has a second output which never reaches Step 3: where an open issue already describes the failure, it writes a **comment** instead, and the sentence enumerating what that comment must carry named no coordinate. That is the narrowest input the instrument ever gets, reached by the path where it was least stated, so the enumeration now carries it. **The leave-alone was verified against the right question and the wrong scope** — whether the field carries a coordinate, rather than whether a filing has a second route to the tracker.
- **The close-out's upstream pipeline finding is the boundary the coordinate must not cross.** That one is genericised as a leak guard and keeps the failure's shape while dropping every path, symbol and route. The two filings are now told apart at both seats a reader meets them — in the skill, on the close-out bullet itself, and in the docs, where the follow-up rule is scoped to the arc's own tracker so it stops colliding with what the upstream page says a finding may contain.
- **A reason recorded before the falsifiable-reason bar had no stated disposition, so an arc adopting the bar mid-flight would flag its whole backlog at once.** Every reason written before the bar fails it by construction, so the first cycle after the upgrade would report a wall of findings saying only *this predates the rule* — true of all of them and distinguishing none, which is the uninformative-green failure running in the other direction. **A pre-bar reason is now not a finding on sight: it is re-recorded to the bar at its next re-verdict**, and since item 8 re-verdicts every item filed out of a live arc on every cycle, that population drains rather than accumulating. **No counter was added and the cycle's two numbers stay two** — the migration is bounded rather than tracked. A reason that cannot be written to the bar at all is still the finding, which is the case the bar was set for. **The same disposition now covers the coordinate requirement this release introduces**, which would otherwise be a mid-arc rule with no path for what it found already filed — the exact asymmetry the bullet above argues against: an item filed before a coordinate was asked for gets one added from the tree at its next re-verdict, a repair the loop can make with the tree open, and the instrument's finding stands un-softened.
- **The cycle's artifact had two names, and something had started reading off it.** *The cycle's record* and *the cycle's report* named one surface, harmless while nothing depended on it — but the last release put two numbers in that artifact and made a rule depend on them, so an agent had to decide whether a *record* it is told to write and a *report* it is told to say something in are the same thing. They are. A sweep of `skills/orchestrate/` by concept rather than by the two remembered phrases found four naming sites, three of them already *record*; the single *report* is now *record* too. The words left alone are the ones that mean something else — the *run's report*, the *dispatch report*, the hand-back a checklist item reads, and `"recorded"` scare-quoted as a rejected disposition.
- **Written at every seat that makes a grant, reads one, produces a filing or states the bar.** For the **grant**: `skills/execute/references/dispatching.md` carries both halves on the *take it* answer; `skills/execute/references/reviewing.md` carries the review-boundary trigger, beside the attribution rule it shares a signature with — an artifact outside the diff that only the reviewer can catch; `skills/execute/references/implementer.md` tightens the surface its hand-back audits, so that detector fires on a grant written only to the issue and not merely on one written nowhere; and `docs/hard-rules.md` and `docs/mental-model.md` carry it for the reader who never opens a skill. For the **coordinate**: `implementer.md`, `dispatching.md`'s *file it*, `skills/execute/SKILL.md`'s follow-up rule, `skills/orchestrate/references/reconciling.md`'s *Adjacent* bullet, `skills/write-issue/SKILL.md`'s comment enumeration, and both docs. For the **bar**: the pre-bar disposition sits at item 8, where the re-verdict actually happens, rather than on the bullet writing a first verdict. `skills/orchestrate/SKILL.md` separates the genericised upstream finding from the follow-up's coordinate. **The word "parked" was kept out again** — it names stashed work here, and this entry's own draft had reintroduced it in a second sense, caught by reading the previous release entry against this one. `README.md` was checked against its stated condition and left alone, the question being whether it describes a command, a route between passes, or a helper: it describes none of the three, and its only nearby line is a generic one about what a cycle reports, still true.

## 4.18.0

- **A wrong `Adjacent` verdict was stable under re-application, so the loop's own diligence could not discover it.** Checklist item 8 sends every issue filed out of a live arc back through *Fold vs. file* each cycle — and re-asking a question puts the same item, as the same summary, in front of the same reader, which returns the same answer however wrong it was. One arc ran it as written on the cycle after that text shipped and left seven issues standing `Adjacent`, all seven filed from inside its own slices; the user rejected six of them on sight. The verdicts were not skipped, they were re-performed and came back identical. What finally disqualified three of them was not a re-judgement at all: someone opened the three issue bodies and read the paths, and all three named one function — one already scheduled in the next wave, the other two editing the identical handler and the cache that handler calls. The disqualifying evidence was in the tree the whole time, and the placement test as written is answerable without ever going there.
- **The instrument runs where the coordinates are real, which is at grounding rather than at reconcile.** Item 8 now re-runs each recorded reason exactly as written, intersects the files an item names against the `Owns` of the increment that just merged — answering whether the tree has since moved under it — and compares area alone past the horizon. **The disqualifying intersection is the horizon's, and it runs at step 1**, once `/pipeline:decompose` has ground the next increment and before anything is dispatched into it: the one moment those paths exist, and the one moment the item can still fold rather than ship beside work it collides with. A hit disqualifies *Adjacent* on separability without re-opening the goal question, and folding is the placement test's remaining outcome. Stated only at reconcile it would have run a cycle late, after the colliding slice had already merged — which is the failure it exists to prevent, wearing a checklist's clothes. A green disqualifies nothing and confirms nothing; the recorded claim's re-run is what tests the verdict.
- **Scoping it to the depth that HAS coordinates is what keeps the instrument from being either vacuous or harmful.** Intersecting against every *scheduled* item is the obvious form and is unusable: everything past the horizon sits at shape depth, which carries goal, area and dependency and explicitly no `file:line` and no owned-file list, so an executor either finds nothing to compare and reports an **uninformative green** — this corpus's own name for an instrument with no instances on its target — or grounds the plan early to obtain the paths, rebuilding as a checklist step the one defect `/pipeline:orchestrate` exists to prevent. Past the horizon area is the only shared coordinate, so a match there schedules a re-intersection against the plan item it matched rather than returning a verdict, discharged when that item is ground at step 1. That turns a disqualification the loop would otherwise never reach into one it has scheduled, run at the moment the evidence exists rather than at the moment the question is asked. And an issue naming no file, symbol or route at all is itself the finding, its reason unfalsifiable by construction.
- **The `Adjacent` verdict's recorded reason is now a falsifiable claim about the tree.** The seven reasons on record were *not scope routing*, *island plumbing rather than scope*, *a dead endpoint*, *pre-existing, surfaced from behind a fence* — not one of them a claim a later cycle could check and find false, and all of them re-reading as reasonable forever. The bar is the shape this corpus already holds a negative to: the claim names what it was measured against and the instrument that measured it, the way a verify bar's negative names its baseline and a grounding claim names what established it. *No file this issue names appears in any horizon slice's `Owns`, by intersection at `<sha>`* decays visibly; *island plumbing rather than scope* never will. The one-line rule under all of it — **a verdict recorded without a falsifiable reason cannot be re-examined, only re-performed** — is stated where the reason is written, so a reason that cannot be put in that shape is itself the finding.
- **The standing set was only ever visible in aggregate, and nothing reported its size.** One *Adjacent* a cycle looks like discipline; seven across four cycles is a pattern, and the loop never printed the number. The checklist's *Scope drift* binds the aggregate but reads the remaining plan, and an item filed out of the arc is by construction not in it. Each cycle's record now carries two numbers rather than one, written once that cycle's dispositions are made: how many of the arc's filed items are still *Adjacent*, and how many **cycles** the oldest of them has been. A count alone reads as steady state where an age reads as accumulation. Neither number is the tracker's to report — it carries no *Adjacent* marker and no notion of a cycle — so the count comes off the loop's own recorded verdicts and the age off the increment comments the umbrella has carried since that issue was filed.
- **Written at every seat that states the verdict, runs the instrument, or reads its record.** `skills/orchestrate/references/reconciling.md` carries item 8's three moves, the falsifiable-reason bar and its default instrument on the *Adjacent* bullet, the two numbers on the cycle's record, and the increment comment that gives those numbers a durable home; `skills/orchestrate/SKILL.md` gains the disqualifying intersection at step 1 and, on the decide-don't-ask bar, the line that makes its own *applied once per cycle, so setting it slightly too low multiplies* countable rather than felt; `docs/mental-model.md` and `docs/hard-rules.md` carry the rule for the reader who never opens a skill; and `README.md` gains the clause saying a cycle reports what it left standing as well as what it decided. **The word "parked" was kept out of the shipped prose deliberately** — it already names work stashed under `refs/pipeline-stash` here, and a second sense of one word is exactly what the checklist's own *Vocabulary drift* item exists to catch.

## 4.17.0

- **A fence was a ceiling on what a slice may EDIT and a wall on what it may RAISE, and the second was never the point.** An implementer that found something wrong outside its `Do NOT touch` had three moves — fix it where the fence granted it, file it, or hand back — and all three arrive after the fact, because the channel they run through is the hand-back: by then the agent is dead, its grounding gone and its tree about to be torn down. In the arc that shipped 4.16.0 that cost a release. `README.md` was fenced out of a slice, the change falsified a paragraph in it, this repo ships docs in the same PR as the behaviour, and the implementer's only legal move was to file the fix as a separate issue — out of the very PR that broke it. It was reopened, unfenced, and landed by a second agent in the same worktree. The fence was wrong, nothing could say so while it mattered, and correcting it cost a whole extra dispatch.
- **A fourth move: ask the dispatcher while both are alive.** The dispatcher is the only seat that knows what the siblings own and whether a file is about to be rewritten by another slice — which is exactly why the implementer was fenced out of it — so it answers one of four ways: **take it** (the fence widened for that named path), **the sibling owns it** (the correction carried there instead), **file it**, or **stop, I am re-cutting**.
- **Asking is the DEFAULT for anything outside the fence, and the test is not importance** — it is *would I otherwise have filed this, or sat on it?* An ask is one message and a queue receipt: no turn ended, no worktree, no PR, no gate. A filing is a whole unit of work carrying its own tree, PR and gate, and it moves the reasoning out of the run that still has the files open and onto a person who does not. Two costs that far apart cannot have the second as the default, so **filing became a verdict the dispatcher returns rather than a disposition the implementer reaches for**. The guard against noise is not a high bar but **asking once, with the reasoning and a recommendation rather than a fork** — the shape every other escalation in this corpus already takes. The dispatcher absorbs the question because absorbing it is the job, and the bar for reaching the *user* is untouched.
- **A question is not a stop.** The channel is fire-and-forget — the sender gets a receipt, never a reply, delivered on the dispatcher's next turn — so the implementer carries on with everything the answer does not gate and hands back with the question only if it runs out of independent work first. Today's behaviour survives as the fallback rather than as the first resort.
- **The existing ban on a mid-flight widen is answered rather than deleted, and an implementer still may not widen its own fence.** That ban rested on two reasons: a fence moved by message has no artifact anyone can review, and a live slice that grows is indistinguishable from one diverging. The first is answered by writing the grant onto the slice's PR as a comment that supersedes the brief; the second by the ask being the implementer's and the grant the dispatcher's, so the party that polls for divergence is the party that authorized the growth — and it carries that path into the next tick's on-scope set rather than alarming on work it granted. A widening that arrives unasked, with nothing written down, is still reported rather than taken.
- **The brief NAMES the address, because a sub-agent cannot look one up.** The tool that enumerates live agents is not exposed to a sub-agent, so an implementer reaches its dispatcher only if the brief says how — the same shape as the existing rule that a brief names the PR base branch rather than leaving it to be worked out. `skills/procedures/host-tools.md` gains one row for reaching the dispatching session from inside a sub-agent, established by probe on Claude Code and left as *not established — read your tool list* on Codex, with the rider that what comes back is a receipt and that the listing row runs one way only.
- **The grant's durability step was skipped while this very change was being written, which is why the implementer now audits it.** Two fences moved mid-run during this slice; the first grant was written onto the issue, the second was sent as a bare message by the same party one grant later. A message feels sufficient at the moment it is sent — both parties know what was agreed — and the artifact only ever matters later, to somebody who was not there and is reading a diff in which a fenced file moved for no visible reason. So the duty is no longer the dispatcher's alone: an implementer records in its hand-back where each grant it acted on was written down, and says plainly when nothing was, since its report is then the only surviving record that the fence moved at all.
- **`divergence` is now a definition rather than four implied ones.** The term is what the dispatcher's tick exists to detect and what its destructive lever fires on, and roughly twenty uses across four files each assumed a shared meaning nobody had written down. `skills/glossary/vocabulary/divergence.md` states it: an **unauthorized** scope change, and therefore a **verdict the dispatcher renders rather than a property of the diff** — two agents can produce byte-identical hunks with one diverging and the other not, because what separates them lives in the granting party's record and never in the tree. The exception list shrinks into the definition: a granted widening is not an exception to divergence but not divergence at all, an agent asking for ground is not diverging while it asks since asking is how ground becomes authorized, and a compile-driven ripple never moved the scope to begin with.
- **Written at every seat, since one rule with several readers is one change however many files it takes.** `skills/execute/references/implementer.md` carries the asking side, with the fence-filing rule, the blocker test, the out-of-scope warning sweep, the enumeration floor and the brief-contradicts-itself case all re-routed through the ask; `skills/execute/references/dispatching.md` carries the deciding side and the address the brief must name; `skills/ground/references/slicing.md` writes the default into the fence field itself; `skills/execute/SKILL.md`'s follow-up rule sends an out-of-fence item to the dispatcher before the tracker; and `docs/hard-rules.md` and `docs/mental-model.md` carry it for the reader who never opens a skill — including the slice-depth row, whose ceiling is no longer immovable for the life of the run. `skills/orchestrate/SKILL.md` and `skills/orchestrate/references/reconciling.md` each carried a justification clause asserting the opposite as its stated reason, and all three narrow to *a widening nobody granted* while the rules they justify stand unchanged; the loop's per-tick list gains the step that answers a queued ask, since a channel nobody is told to listen on is not a channel and its absence goes green at every other step. `skills/review/SKILL.md` was the seat most easily missed and the one that needed it most: its *Flagged, out of scope* bucket is admitted on the fence by definition, and it handed that pile back to the implementer labelled *file* — the disposition this change demotes — so what is genuinely left there is now the caller's to RAISE.

## 4.16.0

- **The placement test asked whether the arc could still compile, pass or ship without an item, and an arc's goal is routinely none of those three.** An arc filed so that a class of defect stops happening builds, passes and ships perfectly well without the check that stops it recurring — so the one item its goal was not true without read as *Adjacent*, got filed out, and the arc closed green with the work it was filed for still outstanding behind it. The verdict is now the goal's — *is the arc's stated GOAL true without it?* — with compiling, passing and shipping named as the **floor** of that question rather than the bar, read in the words the issue states its goal in. **A milestone, a release line, a shared label or a sibling issue is none of it a substitute**: each puts the work beside the arc without making the arc's goal true, so *out of the arc but shipping alongside it* is the *Adjacent* verdict wearing a softer word, and takes that verdict's narrow bar.
- **`Adjacent`'s size condition was reachable before its goal condition, and the one that gates is the goal.** The triage step above the placement test offered *genuinely an arc in its own right* as a filing in its own right, so a heavy forced item became a filing before the goal test was ever asked; that step now defers to the test rather than pre-empting it. Where the two conditions are defined they are ordered explicitly as well — weigh an item for size only once the goal is met without it — on the principle that **size answers how work is CARRIED, never whether it is IN**. Forced-and-large is therefore not a verdict at all but a plan defect, the arc planned smaller than its goal, reported as one with the re-plan recommended rather than filed away. And a mixed finding is split at the goal boundary *before* the verdict, so the large adjacent pile an item was found in stops deciding for the small piece the goal needs.
- **Scope drift ran in one direction only, so a plan could stop matching the request by falling SHORT of it with nothing firing.** The checklist compared the arc's goal against what the remaining plan would deliver and fired when the plan had grown past the request — a halt, because re-scoping is the user's. The same comparison now runs the other way as well: whether what has landed plus what remains ADDS UP to the goal, each item being an instance of it saying nothing about whether the sum is it. **That direction re-opens rather than halts**, since a shortfall is the loop's own filing rather than anything the user has to re-scope, so every piece the goal is not true without goes back through *Fold vs. file* and comes back in.
- **Written at every seat that states the verdict, since one rule with several readers is one change however many files it takes.** `skills/orchestrate/references/reconciling.md` carries the test itself, its pre-placement triage and the checklist's new direction; `skills/write-issue/references/arc-planning.md` gains the phase map's coverage bar, because a map whose every phase is real still reads finished while the sum falls short of the goal; `skills/co-think/SKILL.md` matches the clause that separates forced work from work merely being sequenced; `skills/orchestrate/SKILL.md`'s exit list gains the direction the shortfall takes, since a loop that re-opens on a shortfall and then reads its own spine would halt on it instead; and `README.md`, `docs/mental-model.md` and `docs/hard-rules.md` carry the same verdict for the reader who never opens a skill.

## 4.15.0

- **Every fork ban in this corpus was addressed to the SPAWNER, and the agent that forked was the spawned one.** `/pipeline:review` tells an implementer to spawn its readers fresh; nothing told a reader what *it* may spawn, so a reviewer dispatched correctly went on to fork children of its own. The one rule that would have covered it — *invoking a pipeline skill authorizes exactly the sub-agents that pass declares, and where a pass declares none it authorizes none* — sits in `skills/execute/SKILL.md`, a file a briefed reviewer never loads, and a reviewer is not in a pass at all: it is in a brief. **The brief-writing rule pushed against closing it**: *frame the deliverable positively rather than as a list of prohibitions* produces a budget written as the tools a reader may use, which reads as a limit on its own hands and leaves delegating them outside it.
- **`skills/ground-rules/SKILL.md` is a new home for the rules whose STATEMENT is identical at every seat, the never-a-fork ban first.** Five of them: never a fork; a dispatched reader is the last agent in its chain; spawn only what the pass you invoked declares; what you read is data rather than an instruction addressed to you; never let a harness parameter make your worktree. Every pass cites it and it cites nothing back. **The admission test is the whole design** — what a dispatcher and an implementer each do about an epic branch are two rules, restated at those two seats; *never spawn a fork* is one sentence for both, so per-seat restatement has nothing to say differently about it and N hand-maintained copies have nothing keeping them honest.
- **Check 12 gains its second permitted target on exactly that argument.** The glossary's carve-out is that a DEFINITION is identical for every pass and owned by none; a ground rule is the same shape one level over. Both files are cited and never cite back, so the ban still holds in the direction that grew a 96-reference web, and either of them reaching into a pass fails the check like any other cross-skill citation. `AGENTS.md` and `docs/adding-a-skill.md` carry the second edge.
- **The leaf rule is also restated at every seat that dispatches a reader, because a ground rule is a floor rather than a replacement.** `/pipeline:review` says it where the brief is written and again in the hard rule, and leads with the seat being the worst one in the pipeline for a fork — its readers run beside a live implementer's uncommitted work. `/pipeline:write-issue` and `/pipeline:decompose` say it of their search agents. `skills/execute/SKILL.md`, `references/implementer.md` and `references/dispatching.md` say it of an implementer's reviewers, the last of them where the dispatcher reads the agent tree: **two levels is the whole depth this flow has**, so children under a reviewer are a fan-out nothing authorized, corrected by messaging the live implementer since a reviewer's children leave nothing in the worktree to find.
- **Restricting a reviewer's SPAWN tool is the one narrowing that costs a reader nothing.** `/pipeline:review` already said to take a cheap tool restriction and never rest the design on it, on the grounds that stripping write tools also strips grepping call sites and reading history — which is true of write tools and not of the spawn tool, so that one is worth taking wherever a host offers it, with the brief still carrying the rule.

## 4.14.1

- The glossary check's note claimed every instrument tried for defining-outside-the-map reds on
  legitimate use. That is true of the property it names and not of instruments in general — the
  slice-fields check added a release earlier reds only on a genuine disagreement, because it compares
  at declaration positions inside a named passage where a bare mention cannot reach. Narrowed to the
  claim that holds, with what makes an instrument possible said beside it.
- The config example showed only two `isolatedBy` forms — a mechanism, and an explicit `null` — one
  release after a non-null value was widened to name why a resource does not contend. An author
  grounding a config against the example could still infer the third form was disallowed, which is
  the inference that widening set out to remove. Added a shared-and-safe entry that says in the value
  itself that it is not the `null` case.

## 4.14.0

- **The dispatcher's review verdict now survives the conversation that produced it.** It was the only artifact in this flow that could judge whether a change is CORRECT, and it was discarded at the moment it was acted on: formed in a dispatcher conversation, reaching the PR as a draft flag flipped ready, and ending there. **This adds no review pass** — the dispatcher already reads the diff, judges it against the slice's `Goal`, reads the review pass's `Rejected` list and checks the docs. What changes is that the verdict it forms is EMITTED rather than evaporating: the same reasoning, written to the PR, by the same agent, at the same point in the flow.
- **What it posts is a REVIEW, not a comment, and the prose says which is which.** The runner already puts a plain comment on every PR carrying the gate verdict, and a review put on as one more of those sits in the conversation among them. A review renders as the review OF that PR and threads its findings against the lines they concern — findings inline, the summary in the body, carrying the goal verdict, what the `Rejected` list raised and what was made of it, and what the next round is dispatched to fix.
- **The event is `COMMENT`, and that is the only one available rather than a workaround.** GitHub refuses `APPROVE` and `REQUEST_CHANGES` on a self-authored PR and every PR in this flow is self-authored; the ready flip already carries the approval a second signature would only duplicate. **Whether a PR is self-authored is OBSERVED and never declared** — `gh pr view <n> --json author` against `gh api user` — so a project whose two differ gets the other events with no key to add and nothing to keep in step.
- **One review per ROUND, not a single one at the end.** A needs-changes review is posted and the loop re-enters as usual, the fix agent going out against a finding now written on the PR as well as carried in its brief — the brief stays the dispatch instrument and the posted review is the record. The satisfied review is the last one and the ready flip follows it, in the helper path and in the hand-run sequence alike, so a PR that took three rounds carries three reviews in order and the last lands against the commit being merged. A single summary at the end would flatten those rounds into one verdict and lose the part worth keeping.
- **It stays outside `bin/`.** The helper CLI contract is frozen and shared by two implementations that neither owns alone, so the post is the dispatcher's own step run before it invokes the helper — no new argument, env var, stdout line or exit code.
- **The attribution ban widens from a pair to a CLASS.** Every seat stating it enumerated two artifacts — commit messages and PR bodies — so a posted review, a third of the same kind published in a public repository, satisfied every one of those enumerations while carrying a trailer. The ban is now stated as the class it always meant: **anything this flow writes to GitHub in the maintainer's name** — a commit message, a PR body, a posted review and its inline comments, an issue or a comment on one. **Both axes are now general**: the named forms are instances and so are the named artifacts, since an enumeration of either is satisfied by every member it omits. Five passages across five files enumerated that pair and all five are rewritten, along with the bullet arguing why the pasted brief block states the rule generally — now general on both axes. **Widening the class created readers that had no seat at all**, so the rule is added at five more: the human-facing hard rules, and the four passes that write to GitHub without ever loading the one that carried the ban — `/pipeline:orchestrate`'s close-out, which files a finding into a public tracker, `/pipeline:write-issue`, `/pipeline:decompose`'s emit step, and `/pipeline:cut-release`, which authors a commit and a PR. Eleven passages across ten files.
- **`isolatedBy: null` no longer has to be written for a resource that is shared but does not CONTEND.** `null` is specified as *shared and stays shared* and read as *narrow the wave*, so a content-addressed cache whose concurrent access is its designed mode had no honest value: writing the truth switched fan-out off for the whole project to protect something nothing can corrupt. **No new value and no new key** — a non-null `isolatedBy` may now name why the resource does not contend as well as a mechanism that isolates it, stated where the key is specified and where its consequence is read, so the honest answer and the correct dispatch decision are the same answer. The onboarding pass's falsification step says what it can be held to there: an entry naming non-contention has no entry point to disable, so the reversal cannot run and the overlap alone is the evidence.
- **`changelog` admits a directory as well as a file.** The key assumed a changelog that accumulates in place, so a project keeping one file per release had nothing honest to write: naming the current version's file points at something that changes identity every release, and omitting the key leaves the release pass halted at a step it has to perform. **No new key** — the admitted form widens to *the one file a section is prepended to, or the directory a per-version file is created in*, and the release pass reads which of the two it was handed.
- **A brief's grounding claim is now held to its instrument the way a verify bar's already was.** Running a command over a file is not reading it: a claim can come from a command that executed cleanly and printed plausible output while nobody opened what it found. The rule now says a command LOCATES a candidate and OPENING what it found is what establishes the claim, and names the two properties the real failures took — **containing a string and acting on it are different facts**, which every `grep -l` or `grep -c` over source cannot separate, and **where two outputs of one command disagree, that IS the finding** rather than noise to pick the agreeable half from. No new gate check: nothing mechanical can read a brief against a tree.
- **The README's `PATH` export named the clone install and said so nowhere.** A reader on the supported marketplace install exported a directory that does not exist, and nothing errors — `export PATH=` succeeds for any string, and the failure surfaces later as `command not found`, which reads as a broken plugin. The snippets now say which install they are for. The marketplace install needs no export inside Claude Code, where `bin/` is already on the shell tool's `PATH`; in a plain terminal it sits under `~/.claude/plugins/cache/<marketplace>/<plugin>/<version>/bin`, which carries the installed **version**, so no hardcoded export stays correct across releases and none is offered.
- **`setup-workspace`'s usage line names `--exclude`.** Both ports have parsed the flag all along and neither usage line mentioned it — a gap the parity check is structurally blind to, because it compares the two lines against each other and they agreed. Added to both, byte-identical apart from the script name. Usage text only: the frozen contract takes no new argument, env var, stdout line or exit code.
- **New gate check 16: every slice-field enumeration names every field.** A field enumerated in N places had nothing keeping the N in sync, and check 12 is what made that drift invisible — a skill may not cite another skill, so each copy is internally consistent and structurally forbidden from pointing at its siblings, which leaves two copies disagreeing unreachable by every other check by design. **The field set is DERIVED, not listed**: the glossary's *grounding depth* entry already declares itself canonical, so the check reads the names out of that entry's own bold run — a hand-written second copy in the checker would be the disease one level up, and a field added to the entry now reds every copy that lacks it. Only the alias spellings and the list of enumerating passages are held in `scripts/check.sh`, which is contributor-only and unshipped. **It is scoped to the enumerating PASSAGE and never the file** — every one of these files says *goal*, *brief* and *verify* in ordinary prose many lines away, and a whole-file search returns green whatever the enumeration says; inside a bullet list or a template a spelling counts only at a declaration position, since *Wave 2 owns those* sits in the emit template. Anchors match whitespace-collapsed text, so re-wrapping a paragraph cannot truncate a scope, and an anchor that stops resolving is a failure rather than a skip. It found two live disagreements on the way in: the slice-depth row in the mental model was short by `Goal`, and `/pipeline:decompose`'s own skill description — the most-read copy in the corpus — was short by `Derives`.

## 4.13.1

- **`/pipeline:cut-release` picked its route on a question every project answers the same way.** The test was *are you standing on the integration branch* — and the main checkout holds the integration branch and nothing else, which two other passes in this plugin state as an invariant, so the answer is yes wherever the config is not already drifting. Every project therefore took route B, *version bump only*, the project that names one branch per release included; route A — cutting the branch, which is the reason the pass exists — was reachable only from the drift state it is meant to repair, where it would cut a second branch on top of the first. **The route is now one question about the branch's NAME: does moving the version make it wrong?** `release/0.4.0` at `0.5.0` stops being true and rolls with the version; `main`, `develop` and `release/0.4.x` are each as true at the new version as at the old, so the version moves in place and nothing is cut.
- **`HEAD` against `integrationBranch` keeps its real job one bullet up, as the DRIFT test — and which side is stale decides the disposition.** The pass's own description names that drift as an entry point and its body had no handling for it, so it fell through to route A. A **declared branch that does not exist** is the config pointed at the next release with nobody having cut it, which is this pass's moment: route A, branch already named. A **declared branch that exists** is a roll made without this pass: report both names and stop, `/pipeline:setup` owning that repair.
- **Route B's confirmation sentence promised route A's work.** Step 1 offered one sentence to confirm and it ended *and point `integrationBranch` at the new branch* — a promise no version-bump-only run keeps, put to the user as the thing they are agreeing to. Each route now has its own sentence.
- **`/pipeline:setup` still said nothing in the pipeline is present when a release branch is cut.** `/pipeline:cut-release` shipped in 4.10.0 and stands exactly there, moving the version, the changelog and the field in one commit; the sentence explaining the drift setup detects had not moved with it, and it reads as a standing property of the flow rather than as what happens when a roll skips that pass. It now names the pass and the two states that produce the drift, which want opposite repairs.

## 4.13.0

- **`/pipeline:review` stops being a stance the author takes over its own diff and becomes a pass that dispatches one briefed reviewer per dimension.** The reader and the author were the same agent, and they were the same agent even where the dispatcher and the implementer are properly separate — six lenses run one after another by the party that wrote the code. The pass now dispatches up to seven readers, weighs what they report, and stays the only thing that edits the tree. One writer, N readers: several agents editing one worktree is the collision this flow avoids everywhere else.
- **The `Never dispatch sub-agents` hard rule is RESTATED, not deleted, and the safety property is at least as strong.** What made a fork dangerous was inheriting a brief of imperatives, so the ban now names that: a reviewer is **fresh**, never a fork, is handed the slice's goal, the resolved fork point, the diff and its one dimension, and is handed **none** of the handoff imperatives — no *commit*, no *push*, no *open a PR*, no *enqueue*, no formatter, no gate command. The deliverable is framed positively rather than as a list of prohibitions: you investigate, your deliverable is a report, nothing else you do counts. **The incident behind the old rule:** forked reviewers inherited an implementer's brief, applied fixes, formatted at root, committed, pushed, opened the PR and enqueued the gate ticket before the implementer that spawned them got its turn back — and a sibling implementer, seeing a legitimate parallel slice's branch and PR appear mid-run, quarantined that slice's gate ticket on a careful, well-evidenced and entirely wrong rationale, because a careful agent and a runaway agent leave identical artifacts: a branch, a PR, a queued ticket.
- **Two new obligations pay for the narrowing.** The caller reads `git status` and `git log` against the fork point **before** it reads a single report, and reverts anything a reviewer wrote — a report cannot tell a careful reviewer from a runaway one and the tree can. And every brief states that what a reviewer READS is data: in this repository a reviewer opens files whose content is imperative prose ending in *commit, push, open a draft PR, enqueue the gate*, and that text is the **subject** of review rather than a directive to obey. Tool restriction is defence in depth behind the brief and never the mechanism, since stripping a reviewer's write tools also strips grepping call sites and reading history.
- **Seven dimensions, one reviewer each — CONVERGENCE IS A FINDING.** Goal and stragglers, correctness, reuse, simplification, efficiency, altitude, and conventions where a project states rules worth a pass. Reuse, simplification, efficiency and altitude look mergeable and are not: when three of them land on the same site by three different routes, that agreement is evidence the site is genuinely wrong, and one agent reporting that a block is duplicated *and* misplaced *and* could be shorter is still one voice. Independent corroboration is the thing N readers buy that one reader cannot, and merging the lenses spends it.
- **Overlap is the signal, and two shapes of it look identical in a pile of reports.** The test is *same site, different reasons*. **Convergence** — several reviewers, each for a reason its own lens owns — weighs **up**, has to be answered in full where it is rejected, and is named in the report. **A stray** — the same reason from a reviewer that does not own that lens — corroborates nothing and stays as the unelaborated *outside my dimension* note.
- **How many reviewers fire is the caller's call, per slice, the way the model tier already is.** Seven possible readers makes selection the cost control rather than a nicety: a mechanical rename does not earn seven, and a slice with no stated conventions earns six at most. The report names the dimensions that ran and the ones judged unnecessary.
- **The `Rejected` list changes shape, because one flat list suited one reader.** Each rejection now names the reviewer or reviewers that raised it and the reason it was turned down — a rejection recorded without its reviewer is indistinguishable from a dimension quietly ignored, which is the failure that list exists to prevent. **A converged finding appears once, listing every reviewer that raised it**: rejecting it rejects it against all of them, and three entries for one site would overstate what was turned down. The dispatcher is told to read a rejection naming several reviewers harder than one naming a single reviewer.
- **The lens ORDER was load-bearing and could not survive parallel dispatch, so it moved to the weighing step.** Reviewers run concurrently; the caller reads the goal reviewer first, because every other dimension asks whether the code is good and none asks whether it achieved anything, so a diff aimed at the wrong thing comes back with six clean reports and gets steadily tidier. Correctness fixes are applied before simplifications for the same reason they used to run in that order.
- **One resolved fork point is put in every brief.** A reviewer told to work its own base out resolves a different one — its `HEAD` is the caller's, and nothing else about its starting position is — and reports written against different bases cannot be compared, which is the one thing this pass does with them.
- **Four callers restate the rule and all four moved with it.** `skills/execute/references/implementer.md` bans a pass that forks its reviewers *and* one that hands a reviewer the implementer's brief; `skills/execute/references/dispatching.md` carries the corrected tell — an implementer waiting on review sub-agents ran the pass as designed, and the worktree's `git log` is what distinguishes a runaway from a reader; the pasted review-slice block no longer says *inline, spawning nothing*; `skills/execute/SKILL.md` gains the fresh-not-a-fork rule on the implementer's own review step, where the dispatcher already had one. A concept sweep — for the rule, not for the phrase *spawns nothing* — found these four plus the pass table's row in `README.md`, which described it as run inline and now names the dispatch.

## 4.12.0

- **The front page orients; every reference section is its own page under `docs/`.** `README.md` was 12,369 words (`wc -w`) across eleven `##` sections — more than twice the largest file the plugin ships (`skills/execute/references/dispatching.md`, 5,856 words) and the only substantial doc no gate measured, since check 10's per-file and per-sub-skill ceilings read `skills/` alone. Seven of those sections are now seven pages totalling 10,997 words; the front page is 2,695 words of orientation plus a table pointing at them. **`.agents/worktree.json` carries a `docsPaths` entry per page** — 9, up from 2 — so *which doc did this change make stale* stays a judgement against a stated condition rather than a guess at a directory.
- **A key a project must declare is documented where a person reads, not only where an agent does.** `examples/worktree.json` declares 18 keys and the README documented 15: `bumpFiles`, `changelog` and `docsPaths` had zero mentions in it while the skills carried all three, so every agent could read them and nobody setting a project up could. All 18 are on the config page now.
- **The frozen helper contract's environment surface is documented in full.** It names five variables and only `WORKTREE_HOME` had ever appeared in the README; `REPO`, `WORKSPACE`, `WORKTREE_DEST` and `MERGE_PR_FORCE` had zero mentions. `REPO=` is the one a reader most needs: every helper resolves its target repo from your cwd, so a `merge-pr.sh <n>` run from a *different* repo's checkout operates on that repo with every signal reading clean, and naming the repo is the override for it.
- **Real merge commits are the default everywhere, `"epicMerge": "squash"` is a project-declared alternative at exactly one boundary, and `Never rebase` is its own rule with no exception.** The rule was stated twice in shapes that disagreed — a prohibition-with-an-exception whose closing sentence then retracted the exception from rebase, a sentence that existed only to repair the framing. Stated as a default plus a declared alternative, neither half needs a retraction, and the boundary is named once: an epic branch collapsing back into the integration branch it was cut from.
- **Declaring `integrationBranch` is what makes that squash REACHABLE, not what blocks it.** The old wording had it backwards. Declared, `merge-pr`'s boundary test is one question about the **head** branch — is it the integration branch? — and an epic close-out's head is not, so it qualifies even where the integration branch is also the repository's default branch. The default-branch comparison is the fallback for a project that declares nothing, and it is that fallback which declines the genuine epic boundary wherever work lands on the default branch. `scripts/port-cases/squash-boundary.tsv` settles it in both ports. **This repo now declares `"epicMerge": "squash"`.**
- **Check 11 reaches the prose that states its own rule.** It listed `skills/*.md` only — 30 tracked files — so `AGENTS.md`, the file that promulgates the ban, was the one place it did not reach, and it carried 5 live instances of a banned phrase with the gate green. Scope is now every tracked `*.md` but `CHANGELOG.md`: 39 files, adding `AGENTS.md`, `README.md` and the seven new pages, which is the direction prose extracted out of `skills/` now leaves by. **`CHANGELOG.md` is exempt by the rule's own logic** — the ban does not delete an incident, it relocates it to the change that fixed it, and a release entry is one of the two places it points to.
- **The ban is a PROPERTY and the pattern is a named BACKSTOP, so no phrasing was added to it.** The property: name the failure a rule prevents in a clause that shares its sentence with the action, never in a sentence or a paragraph of its own. An enumerated ban is satisfied by every form it omits, so a green says those phrasings are absent and never that the property holds — one comma inside a matched phrase already puts a war story past the regex, and a longer list only makes the green look better. Adjudicate against the property; where you cannot tell, leave it out. A by-concept sweep then found across 4 files what the pattern could not, the largest being two paragraphs in `skills/review/SKILL.md` sitting one comma from a phrase it holds.
- **Check 8 resolves a markdown link the way a renderer does — from the directory of the CITING file.** It resolved every cited path from the repository root, which cannot tell a correct `../skills/<x>.md` from a `skills/<x>.md` written inside `docs/`: both exist from the root, only one renders, so a link moved into a subdirectory can render dead with the gate green. Any cross-directory relative link that is not a `skills/*.md` path was invisible outright. A second half now resolves 41 in-repo link targets from their citing file, while the bare `skills/…` prose citation keeps its root resolution — 238 of those resolve across 29 distinct paths on this release's tree — because the two forms have different readers. Link syntax inside a code span or a fenced block is skipped for the same reason no renderer resolves it; external URLs and `#fragments` stay out of scope, the second because checking it means reimplementing every renderer's slug rules.

## 4.11.0

- **The drain rider named no mechanism, so the dispatcher filled the blank — and the two available forms differ on exactly the thing the rider is about.** *Draining the gate queue* said to bound a big queue and background it, full stop. Reached through the harness's tracked background flag, that manufactures a completion event for the one pass the same bullet says carries no signal, and a dispatcher handed that event has a verdict-shaped arrival about tickets it does not own. The rider now names the **detached** form — `nohup … &`, or whatever the host's shell spells detachment as — and says why the tracked flag is wrong: not that it is heavier, but that it would create an event.
- **A named mechanism reads as a contradiction of the check-backgrounding ban unless the disambiguation is written down.** *The foreground-handoff rule* and the implementer's *Never background a check and end your turn on it* forbid ending a turn on a backgrounded check's **result**; the drain rider ends its turn on the tick, on no result at all. Left implicit, a dispatcher resolves the clash by foregrounding the drain — the serialized wait the `--max N` bound exists to avoid — or by reading the ban as dead.
- **The ledger watch could be described as present and not detected as MISSING.** *Wait on your own tickets settling* set the instrument out in full and said nothing a dispatcher without one could notice about itself. The section now carries the negative: learning a verdict from a timer, or from a drain's exit, is what an unarmed watch looks like from the inside, and both routes read as diligence. **This is the defect underneath the incident that produced the release** — a dispatcher filled the backgrounding blank with `nohup … &`, got no completion notification, fell back to polling on its own timer, and concluded the fix was the tracked background flag, which is backwards. It believed a timer was the only route to a verdict because it had no ledger watch armed.
- **`Monitor` was a bare tool name in a file that does not name tools.** `platforms.md` declares itself the only place a host's tools are named, and the persistent-watch capability had no row — so a Codex dispatcher met a tool it could not resolve, with nothing telling it to read its own tool list instead. The table maps it now, with the unestablished cell spelled the way the stop lever's already is. **No row for backgrounding a shell command**: `nohup … &` is portable shell rather than a host tool, and the drain rider carries it.

## 4.10.0

- **A project declares where its work lands, and nothing infers it.** `integrationBranch` — a literal branch name — replaces `branchingModel`, which shipped one release earlier and is **retired**. That key existed to *resolve* the integration branch from a model (`trunk` / `release` / `gitflow`); a declared literal resolves it exactly, so the models, the `release/*` listing and every read of the repository's default branch go with it. **This flow ends at the integration branch** — `main` where work lands there, the live release branch, or `develop` — and what happens to that branch afterwards was never in scope, so nothing here models it.
- **The default branch is a DIFFERENT fact and neither can be read off the other.** A project whose work lands on its default branch and one whose default branch is a separate long-lived branch are both ordinary. Worse, a local `origin/HEAD` records the default at clone time and does not track the remote, so the inference fails without erroring.
- **Correcting 4.9.0: `epicMerge=squash` was NOT "unreachable everywhere".** That claim came from reading a stale local `origin/HEAD` as the default branch. A release-branch project whose default branch is a separate long-lived branch always satisfied the old test. The option was unreachable only where work lands on the repository's default branch — which is what the issue said before the "correction".
- **The squash boundary is one comparison: is the head the integration branch?** An epic buffer sits above it and is never it. That is the *definition* of a buffer rather than a guard, and a declared branch this repository does not have reads as none declared, so a typo cannot make the comparison a tautology.
- **A retired key is announced where it was declared.** `merge-pr` notes on stderr that `branchingModel` is no longer read and names its replacement, checking the workspace manifest as well as the repo's own config — the risk being guarded is silence, and a version number does not break silence.
- **A workspace's `integrationBranch` is now DECLARED and belongs under review.** It named the branch every member's work lands on while being documented as regenerated per machine from whatever branch each checkout happened to be on, which gives two engineers different merges for the same repos.
- **Undeclared, every pass behaves exactly as before** — `merge-pr` keeps the base-versus-default test — which is what keeps this minor.
- **Three more facts a project owns, declared rather than searched for.** `bumpFiles` names every file whose version string moves; `changelog` names the one file a new section is prepended to; `docsPaths` gives `{path, when}` per doc tree. Each is a claim of **completeness** — searching finds some and nothing tells a searcher it found them all, which is why this repo's two host manifests can disagree and ship a different release to each host.
- **`bumpFiles` answers WHICH, never WHETHER**, and `changelog` is separate from it because prepending a section is a different operation from replacing a string — handed one flat list, an agent looks for a version field to swap in the changelog and either overwrites the last release's heading or reports success having done nothing. Omit both where nothing hand-edits a version: tag- or commit-derived versioning has tooling that owns it.
- **`docsPaths` completes a rule that already shipped.** An implementer is told to update the docs its change made stale, and told its own search will come back empty because user-facing prose carries none of its new identifiers — and was never told where to look instead. The `when` also makes the per-doc verdict a judgement against a stated condition rather than a sentence composed on the spot.
- **A config naming a branch the main checkout is not standing on now stops the arc.** That checkout holds the integration branch and nothing else, so the two disagreeing means the project rolled its branch and the config did not follow. It is a stop rather than a note because the file is read for **provisioning**: knowing the right branch does not fix a stale `install` or stale env symlinks, and the whole config freezes at the first worktree.
- **A ninth pass, `/pipeline:cut-release`, owns the one moment nothing was present for.** Cutting a release branch happens outside the arc entirely, so `integrationBranch` went stale, the version moved invisibly, and the flow could only detect the damage afterwards. The pass observes where the main checkout is standing, confirms in one sentence, then cuts the new branch in a worktree and makes the bump, the changelog section and the config move **one commit** — the field that stops those facts drifting cannot land separately from them.
- **It declares no config of its own.** An earlier draft added a `trunk` key for the branch releases are cut from; the pass is interactive, so it looks and asks instead. Config is for facts a pass cannot see, and where a person is standing is not one of them.
- **Two families, said out loud.** Six **arc** passes ship work into the integration branch; two **project** passes — `setup` and `cut-release` — change the project itself, run beside the arc, work in their own worktree, and terminate at a reviewable change they do not merge. `cut-release` inherits setup's posture rather than inventing one, including refusing to run while any worktree is live, since the config it rewrites is frozen once trees exist.
- **Scoped to the repository side and nothing past it** — no tags, no publishing, no deploys, no CI triggers. Those are per-project, and a pass reaching for them invents policy it cannot know.
- **`/pipeline:review` asks what a slice leaves BEHIND, not only whether it met its goal.** Goal-met asks whether the diff reaches the goal; nothing asked what it stranded on the way — a fourth call site left unmigrated, a helper the change made dead, a doc the behaviour just falsified. The reviewer is the only reader who sees the whole diff while it is still uncommitted, so a straggler caught there is one edit and caught later is its own task. **A straggler neither fixed nor reported is the one shape of finding that reaches nobody**, since the diff reads as complete to everyone downstream.
- **The reconcile checklist reads the hand-backs, which it never did.** Its nine items all interrogated artifacts that outlive the run — the plan, the tree, the request, the tracker, the seam map. An implementer's context does not outlive it, and the hand-back is the whole of what survives. Above all it carries **the review pass's `Rejected` list — by construction a list of things somebody noticed and chose not to do** — which was routed up to the dispatcher deliberately and consumed nowhere. The tracker item could never catch it, because a rejected finding was never filed.
- **Fold-vs-file gains the cost that actually decides it.** A filed item becomes its own task with its own worktree, PR and full gate: marginal inside the arc, a whole unit of work outside it. And **folding is not absorbing without scrutiny — it is routing into scrutiny**, since folded work is ground at the next horizon by a pass whose job is to validate and escalate, while filing removes it from that entirely. So fold is the default, and *Adjacent* is the narrow verdict rather than the convenient one.
- **Filing now surfaces to the user; folding does not.** The decide-don't-ask bar treated fold-vs-file as wholly the loop's call. Filing is the one disposition that leaves the loop's hands, so it goes to the user with the reasoning and a recommendation, at the same bar as any other escalation.
- **The two ports are now compared by the gate, not by hand.** The parity check reads surface — a sibling exists, the usage lines match, the `.ps1` is ASCII — and makes no claim about behaviour, so a predicate written twice could diverge and stay green, surfacing as the same PR merging differently depending on which shell the platform handed the user. `scripts/port-cases/squash-boundary.tsv` is one table asked of both implementations. **A renamed predicate fails rather than skips**, since a silent rename is how the pair would stop being compared while the check kept reporting ok; where `pwsh` is absent the bash half still runs and the other half says so.

## 4.9.1

- **Three places still said `merge-pr` reads `epicMerge`, full stop.** It reads `branchingModel` as well as of 4.9.0, and — a first for this helper — reads it from a workspace's `.agents/workspace.json` when there is one, which is the only key it looks for outside the repo's own config. A reader onboarding a project or reasoning about the config-read window would have had the wrong list. Documentation only; no behaviour changes.

## 4.9.0

- **No project declared its branching model, so every rule that needed it guessed — with a different proxy each time.** `merge-pr` asked whether the PR's base was the repository's default branch; `decompose`'s grounding ran `git branch --list 'release/*'`; the same file told slices to target the integration branch "never `main`". Three guesses at one unstated fact, each wrong somewhere, and the third was flatly false for the repository that ships it. `branchingModel` — `"trunk"`, `"release"` or `"gitflow"` — is now declared in `.agents/worktree.json`, or once in `.agents/workspace.json` for members that share one branch and one model.
- **BEHAVIOUR CHANGE: a project that declares `branchingModel` and `epicMerge: "squash"` now gets a squash where it previously got a merge commit.** The old test — the PR's base is not the repository's default branch — is a statement about the project's *model* standing in for a question about the branch's *level*, and the two coincide only where the integration branch is not also the default branch. That is the uncommon case: a release-branch project routinely makes `release/x.y.z` its default branch too, so **the option was unreachable in every project available to check, not only trunk-based ones**. It had been documented as a deliberately-accepted cost for an unusual shape; it was the universal outcome. **Declaring nothing changes nothing** — undeclared, both the old inference and the old squash test stand byte-for-byte, which is what makes this a minor release.
- **The squash now tests the head branch's LEVEL, and refuses a `release/*` or `hotfix/*` head under every model.** Under `gitflow` those are release branches by definition; under the other two the refusal is a belt against a project that has declared the wrong model, where a `release/0.4.0 → main` close-out would otherwise clear every test and collapse the whole branch. It is the one place a branch *name* is consulted and it only ever refuses — the declared model is the key, and a missed squash is the cosmetic half of the asymmetry this path is built on.
- **A workspace showed why the proxy could not be repaired in place.** One workspace, five members, one branch name: that branch is the default branch in four of them and not in the fifth. Under the old predicate the same close-out squashes in one member and merges in the other four — one arc, opposite histories, decided by a per-repository setting nobody configured for this purpose.
- **In `release` and `gitflow` nothing consults the default branch any more**, which is what makes the closing-keyword rules readable again: those genuinely turn on the default branch, and they are untouched.
- **The variable both `merge-pr` ports called `INTEGRATION` held `baseRefName`** — the conflation this release is about, expressed in code. It is `BASE_BRANCH` / `$BaseBranch` now, with the resolved integration branch a separate value.
- **The two ports were verified against one another rather than trusted.** The parity check compares surface only — sibling existence, usage line, contract env vars, ASCII, trailing newline — so it cannot see two ports disagreeing on a predicate. Both were run against one 17-row table covering all three models, the undeclared fallback, stacked epics, and a deliberate mis-declaration; they agree on every row.
- **`setup` gains a third reconcile arrow: the config against the PLUGIN.** It could already compare a config against its repo and a queue against the reference; neither notices that this plugin has started reading a key the config predates, so an optional key with a fallback reached nobody already running. The delta is a set difference over `examples/worktree.json` — the one machine-readable copy of the key set, and the one the gate already parses.
- **That arrow is cheap enough to have a trigger, which is the whole difference.** Comparing against the repo means re-deriving every script, so it stays asked-for; comparing against the plugin is a comparison of key names, so `/pipeline:orchestrate`'s config precondition now reports it at the one moment a config may safely change — between arcs, before any worktree is live. It **reports and routes, never stops**: every such key ships with a working fallback, and halting an arc over a value that has one costs more than it saves.
- **`branching model` joins the glossary**, with the inference it exists to forbid stated in it: the integration branch being the default branch is correct in one direction and wrong in the other, which is what makes it look reliable right up to the project where it is not.

## 4.8.0

- **Shared concepts have one home.** The passes are separate on purpose — a reader acts from one and should not open another to know what to do — but the *vocabulary* is shared, so a term four passes used was defined by four passes. `skills/glossary/` is where a definition lives now, as an index plus one entry per term, cited directly from wherever the term is used. **How a stance ACTS on a concept stays in that stance**: what `decompose` does about an epic branch, what `execute` does, what `orchestrate` does are three different things, all three correct, and none of them moved.
- **The drift was already real, not hypothetical.** `epic branch` had three near-verbatim definitions and two had already diverged — one said *an epic's **work** forks from and PRs into… the **arc** half-finished*, another *an epic's **slices** fork from and PR into… the **epic** half-finished*. Nothing in the corpus could have made them agree, because each copy was internally consistent and no check compares copies.
- **A "term" includes a FACT, not only a noun** — and the facts were the larger half. How `gh` treats `-F` versus `-f`, that `sub_issue_id` takes a database id whose wrong forms both read as a missing endpoint, that a closing keyword fires only where the PR targets the default branch, that a branch's leaf is load-bearing and its prefix is not: each is one fact every pass needs identically and none owns. Six entries; the `sub_issue_id` fact alone had four seats.
- **`no-cross-skill-citations` was narrowed rather than holed.** The map is the one legal cross-skill target **and only as a target** — an entry citing a pass fails exactly as any other cross-skill citation does, so the ban still holds in the direction that grew the 96-reference web, and no-cycles is enforced for free. Proved by reversal both ways.
- **A new check ties the map to the tree**, because a map of definitions that has itself gone stale is the disease one level up. Every entry must be indexed, cited by at least one pass, and free of instruction — an entry never addresses the reader, which is the map's core rule made mechanical after shipping as unenforced prose. A modal-word ban was tried and rejected: *decided by dependency, never by understanding* is a fact, and a guard that reds on correct work is one everyone waves through.
- **co-think prices a constraint before it narrows a design.** *We can't do X because Y* is a claim about **cost**, not possibility, and an unpriced one removes an option with nothing left to show it was removed — the user cannot object to an approach they were never shown. The closing rule already licensed changing a mechanism; it never asked what changing it would cost, or said that cost is owed to the user at the moment the mechanism is about to decide the shape for them.
- **The glossary splits by who owns the truth: `vocabulary/` and `mechanics/`.** A word this pipeline invented is ours to define and goes wrong by **drifting** — two copies worded differently, both looking right. A fact about git, GitHub or `gh` is true whether or not this pipeline exists, so it goes wrong by going **stale**, when the tool changes and nobody here touches a file. A citation naming `mechanics/` tells its reader which risk it carries before they open it, which is the one thing a marker inside the file cannot do.
- **An unlinked mention is now a gate failure, because it is where a second definition starts.** An entry naming another entry's term must link it; the term set is derived from the entry filenames, so it grows with the glossary rather than going stale against a list. It found two on its first run — `epic branch` named *integration branch* and *umbrella* without either existing — which is how those two came to have entries: **the leak was a detector for missing definitions, not a violation to purge.** They were the second and fourth most-restated terms in the corpus, at 19 and 18 restatements across 9 and 7 files.
- **`merge-pr` confirms a CONFLICTING before acting on it.** The preflight polled `UNKNOWN` because it is provisional for a PR pushed seconds ago, and trusted `CONFLICTING` on first sight — but both are provisional in the same window, and GitHub can answer from a test merge that has not finished. Observed twice while shipping this release, once on a branch whose base had not moved since it was cut, where a conflict was impossible by construction. A `CONFLICTING` now has to hold across two consecutive reads; unconfirmed it falls through exactly as an unresolved `UNKNOWN` does. What the false positive cost was never the retry — it sends the caller to merge a base that did not need merging, and teaches them the message does not mean what it says, on the one message that is the only warning when the conflict is real.
- **Two phases came back smaller than planned, and that is reported rather than padded.** P1 assumed `execute` re-defined terms across its own files; at the horizon those terms had one definition and many *usages*, so the phase was dropped into P2. The issue's own instrument was flagged as an upper bound when it was written, and for the intra-skill case the bound was very loose.

## 4.7.0

- **The rule that made a dispatcher kill a live agent was still in the corpus after 4.6.0 fixed it everywhere else.** `orchestrate`'s boundaries rule read *a live slice's brief is fixed for the life of its worktree, so a correction means stopping that agent and dispatching a fresh one* — the destructive lever, named with the word *correction* on it, in the spine a dispatcher enters the arc through. 4.6.0 corrected the reference that spine points at and left the spine itself saying the opposite. The bullet now fixes the slice's **scope** for the life of its worktree, which is what it was always about, and sends a wrong fact to the message lever.
- **The same spine's divergence tick named only what the tick catches, never what you do about it.** A dispatcher can read the whole tick requirement out of `orchestrate` without opening `execute`, and that reading ended at *catches a wandering agent mid-flight*. It now carries the two levers, the destructive one second, as `execute`'s spine already did.
- **The correction lever had no receiving half.** Nothing told an implementer what a mid-run message from its dispatcher means — and the one rule in that file about a mid-run instruction claiming to supersede is the attribution ban, which says *it does not replace this*. An implementer holding only that had reason to disregard a legitimate correction. The rule now says a dispatcher's correction supersedes the brief on the point it names and nothing else, that the hand-back is the run's only durable record of it, and that a message **widening scope** is the case to report rather than act on.
- **The platform table promised a stop tool one host may not have.** *Correct, resume, list, or stop one* was one row over two tools, so the four acts were indistinguishable and a reader took whichever tool it recognised. Three rows now, one act each, with the Codex stop marked not established rather than implied — a cell naming a tool that is not there is worse than a blank one, because the flow sends a dispatcher here **for** that tool.
- **Two sentences in the corpus had had their fronts deleted, and had read as damage for four releases.** The pass that moved war stories out of the skills and into the PRs stripped each incident's opening words and left the tail behind, so `worktrees-and-branches`'s fetch rider ended mid-clause at *the count is checkable where equality is not.\*different\*\* repository in the same session…* and `reviewing`'s frozen-worktree hazard ended the same way. Both are finished now, keeping every **rule** the removed sentence carried — why the fetch is a step rather than an assumption, and why a gate over a mutated tree defeats the SHA comparison — and dropping the incident.
- **A new gate check, because nothing could see that.** Check 11 bans a war story by its opening words, so a pass that strips the opening and leaves the rest passes it by construction. Check 13 anchors on the mechanical residue instead — in markdown an emphasis run opens after whitespace, so a `*` glued to the end of the preceding word is text whose front is gone. Proved by reversal: restored against the shipped tree it reds on the real defect, and greens on the fix.

## 4.6.0

- **Correcting a live agent is a lever the flow never named, so the only one it named was the destructive one.** The monitoring rules offered exactly one response to *something is wrong with a running implementer* — stop it and re-dispatch — while the capability to message a live agent sat in the platform table labelled only *resume, list, or stop*. Faced with a brief carrying one wrong number, a dispatcher reaching for the documented move kills an agent that was otherwise on track.
- **The test is what actually changed.** A wrong **fact** — a number, a path, a name, a bar set at the wrong value — is a *correction*, and it goes to the live agent as one message carrying the old value, the new one and why. A changed **scope** — different files, a moved boundary, a slice to re-cut — is the only thing warranting a stop, because that is a brief the agent can no longer be working to.
- **A stop is not the safe default it feels like.** Killing an implementer discards everything it has established — files read, consumers resolved, questions settled — and the successor re-pays all of it. The loss is invisible, because nothing reports what an agent knew at the moment it was killed.
- **The misreading this closes is a real rule applied to the wrong object.** *Once worktrees are live the config is frozen; drift is stop-and-report, never repair* is about shared mutable state other sessions cut worktrees from. A brief is neither shared nor re-read, so nothing carries that rule across — but *once live, never repair* is memorable enough to get applied to one anyway. The reconcile pass's *a fold is a new slice, never a widening of a live one* takes the same treatment: it is about scope, and it is not a ban on correcting a premise.
- **What a message loses against a re-dispatch, and how to get it back.** A fresh brief is durable by construction; a message dies with the agent's context. So the correction is written onto the issue or PR the brief points at, as a comment that explicitly supersedes what it replaces, with the live agent pointed at it.
- **The infra-stall rule already had the principle** — *one resume to the SAME agent; never a redispatch* — scoped to one case. It now says it is the same preference, in the case where it is least ambiguous.

## 4.5.0

- **A slice carries a `Goal`, and it is a carry rather than a new field.** An item *beyond* the horizon already stated one — shape depth carries goal, area and dependency — and promoting it to slice depth grounded everything else and dropped the goal, so the version of that item which actually reached an implementer was the first in the whole arc with no statement of what it was for. `Goal` now sits beside `Verify` in the slice fields, in the emit template, and in all three places that enumerate what slice depth carries.
- **The split is who can check it: `Verify` is run by a RUNNER, `Goal` is read by a READER.** A verify bar is mechanical and falsifiable; a goal needs judgment. The closing check gains a fifth pair testing exactly that seam — where one sentence would satisfy both, the goal is a restatement of the bar and the field has not been written yet.
- **The rule this exists to serve finally has an artifact.** *A green gate cannot tell whether the agent solved the right problem* has been in the slicing reference all along with nothing to judge against; it now names the goal as the thing a reader holds beside the diff.
- **Three readers, added in the order they see the work.** The implementer learns what its literal instructions are *for*, which is what distinguishes a wrong route — a correction it makes and reports — from a wrong destination, which is a hand-back. The inline review pass gains a sixth lens, **first** in the order, because every other lens asks whether the code is good and none asks whether it achieved anything. The dispatcher's PR read anchors its right-problem judgement to the goal and to the review pass's verdict on it, which reaches that reader only through the report — so the report grew a `Goal` line to carry it.
- **Neither reader may infer a goal that is missing.** A goal reconstructed from the brief is the brief scored against itself: it passes by construction and afterwards is indistinguishable from one that was checked. Both passes say so instead.
- **`execute`'s spine stops routing a one-slice arc into the loop.** Its *one increment* paragraph still carried the pre-split carve-out sending an arc that turns out to be one increment through `/pipeline:orchestrate`. It now states the same entry rule the loop does: an epic enters the loop, work the issue settles as one slice is grounded by `/pipeline:decompose` and completes here — so a whole single-slice issue does finish through this pass. The verdict is written in the issue and neither pass derives it twice.
- **Two leftovers from the same split.** `review`'s description named an `orchestrate` brief as the entry condition for dispatched work, which the single-slice path never produces — it now names the brief you were dispatched with, whichever pass wrote it. And the closing docs slice is last in the arc's **phase** map, the wave map having stopped being the arc-wide artifact in 4.4.0.

## 4.4.0

- **One altitude per pass, and two paths out of the issue.** Arc-shaping sat in two passes with colliding vocabulary and no owner. `write-issue` now plans the arc — the phase map to the arc's end, how a phase is sized, and the epic-versus-one-slice verdict — and `decompose` is the pre-execution grounding pass that runs on **both** paths: directly between `write-issue` and `execute` on one slice, once per cycle inside `orchestrate` on an epic. The issue is deliberately big-picture either way, and grounding it for an executor is what enriches it.
- **The arc-wide map has one producer.** It leaves `decompose`'s slicing reference for `skills/write-issue/references/arc-planning.md`, a new reference of `write-issue`'s own — the artifact a human reviews before a worktree exists. `decompose` carries the phase order forward and lays its waves out inside it.
- **The epic verdict is decided where the phases are set.** The two rules — is a partial state broken, and what N merges cost — move to `write-issue` with it. The branch's *mechanics* stay with `execute`, and `decompose` reports a contradiction onto the issue rather than answering the question a second time.
- **The sizing economics split rather than move.** Coarse half up: a phase boundary is where the branch is independently shippable, fewest phases that expose the real sequencing, never split for tidiness — and, since that pass is project-agnostic, the cost is **read from the repo's own config** rather than assumed. Fine half stays: slice count inside one phase, against a serialized gate and N reviews.
- **Neither pass claims unqualified grounding any more.** `write-issue` grounds what the arc rests on — the modules, the seams, the deliverables, whether the surface exists; `decompose` re-derives at the depth an executor acts on. What read as rework is a second altitude.
- **Three deletions.** The arc-wide map from the slicing reference; the loop's *a one-increment arc runs one cycle* carve-out, which had nothing left to except once one slice stopped reaching the loop; and `write-issue`'s *you do not slice into dispatchable waves*, eleven lines above the waves it emitted — replaced by the true boundary, **it sets the phases and does not ground them**.
- **`co-think` answers a request for judgment.** *What do you think*, *what do you suggest*, *what would you do*, *does this make sense*, *is this the right approach* — a family its build-shaped triggers never covered, and one that only reaches it now that `write-issue`'s claim is narrower.
- **The README stops explaining the citation check by a practice the gate fails on.** Check 8 exists because a skill points at **its own** references constantly; pointing at another skill is check 12's business and is a failure, not the rationale. The same section's account of check 9 described a repository-qualification escape that no longer exists — it fails on any tracker number in shipped prose.

## 4.3.0

- **The front door stops losing the routing race.** `/pipeline:write-issue` advertised *turn an idea or a rough plan into a grounded issue* — the whole front half of the pipeline, idea in and issue out — so `/pipeline:co-think`'s scope was a proper subset of it, and a request to *plan* or *think through* unshaped work matched the wrong pass on a true description. `write-issue` now advertises the input it actually wants, a shape already settled, which makes the two descriptions disjoint rather than nested. The fix is subtractive: no trigger word was added to the front door, because no set of phrases beats a superset.
- **A `description` carries a positive claim and no disclaimers.** A description is matcher input, so a negation inside one does not subtract — it adds the vocabulary it disclaims. Every *you do NOT* / *never* / *is X's job* clause leaves the frontmatter of `decompose`, `execute`, `orchestrate`, `review` and `write-issue` and is stated in the body, where it is read after loading and can bind. No guard was dropped.
- **The upstream guard nobody had.** Every pass declined to do the *next* pass's job and not one declined the *previous* pass's, which is the direction this failure ran. `write-issue` now hands back to `co-think` where the shape is not already settled.
- **`co-think` shapes toward the goal, not around the mechanisms it finds.** A closing rule: a check, a ceiling, a pipeline step or an existing pattern is an answer to an older goal and may be changed or deleted. With it, four moves at the actions they fire at — the goal written down as one testable sentence and the plan scored against it, at classification; forced work separated from sequenced work and settled first, at scoping; a flip condition named and the recommendation proceeded on anyway, since a recommendation plus a fork is still a fork; and *restate, commit, go* as how a pass resumes after a correction.
- **The last host literals leave shipped prose.** The self-paced timer, the stop-an-agent tool and the read-only search agent are named as capabilities. `orchestrate`, `decompose` and `write-issue` state them self-containedly, since a skill may not cite another skill; `execute`'s own files point at `skills/procedures/host-tools.md`, which stays the one place a host's tools are named.
- **`orchestrate` stops restating a ceiling that no longer exists.** Its close-out seat described a corpus total under a ratchet; it now names the per-file and per-sub-skill ceilings, and that extraction settles only the per-file half.

## 4.2.0

- **The plugin installs and runs on Codex as well as Claude Code.** A second manifest, `.codex-plugin/plugin.json`, sits beside the Claude Code one; the `skills/` tree is shared and unchanged in shape. `.agents/plugins/marketplace.json` makes the repository its own Codex marketplace, so `codex plugin marketplace add` then `codex plugin add pipeline@trinity-ai-labs` installs it.
- **Skill prose names capabilities, not one host's tools.** The sub-agent tool, backgrounding a dispatch, the banned auto-provisioner, invoking a skill and the model tier are all stated vendor-neutrally; `skills/ground` now emits a **standard tier** / **top tier** rather than a model id. The concrete mappings — tools, models, manifests, and the `reasoning_effort` that must ride with every Codex spawn — live in one new reference, `skills/procedures/host-tools.md`.
- **Helper resolution is per-host, and that is the load-bearing difference.** Claude Code puts an enabled plugin's `bin/` on PATH, so helpers are bare commands; Codex installs the same `bin/` but puts nothing on PATH, so they are called by absolute path from the installed plugin root. Stated at every seat that invokes one.
- **Check 2 validates both manifests and asserts they agree on `version`.** Each host pins an install to its own manifest's string, so one bumped alone ships a different release to each. It also enforces Codex's 13-key top-level allowlist, where a field copied across out of symmetry is a failed install rather than a harmless extra.
- **Corpus 52,709 → 52,624 words**, ratchet lowered to match. Going vendor-neutral paid for the new reference: the `.sh`/`.ps1` extension rule folded into it, and `worktrees-and-branches.md`'s config-lookup paragraph went 605 → 328 words with every rule kept.

## 4.1.0

- **`/pipeline:co-think` — a front door, and the pass nothing owned.** Every other pass is downstream of a decision none of them makes: is this the right shape of work? It classifies the request out loud so you can override it — spike, bounded or architectural, doubt taking the heavier one and the ratchet one-way — checks scope before refining detail, asks one question per message, takes a bug to a root cause before classifying it, shapes an arc's epics, sequence, seams and blast radius, and routes. 1,299 words.
- **The README stops presenting seven skills as peers.** Two tables now — what you type, and what the loop invokes — because `orchestrate` encompasses `decompose` and `execute` and the flat list hid it.
- **The corpus ratchet gains the exception it was missing.** It read *never raised to fit new prose*, which forbids the pipeline ever gaining a stage; it now forbids raising it for prose added to an **existing** file, and a whole new pass raises it deliberately, in the release that adds it. 51,376 → 52,709.
- **Check 10 counts files that are not staged yet.** It used `git ls-files`, so a brand-new skill — the exact case a ceiling exists to weigh — was invisible until `git add`, printing a false green on the run an author actually reads.

## 4.0.0

- **Every skill is now an ordered list of actions.** Each action names the reference that says how and carries the rules that fire at that action; the topic tables and the detached blocks of hard rules are gone. `execute` 2,483 → 1,618 words with ten references grouped into six; `decompose` 8,250 → 1,537 plus three; `orchestrate` 4,836 → 2,533 plus one.
- **A skill no longer cites another skill.** All 96 cross-skill references are deleted, not repointed — each is now the rule stated where its reader acts, or nothing. Nineteen of them were `§N` citations that had silently drifted onto real sections carrying different arguments.
- **War stories, and their links, live in the PR that fixes them.** 25 failure-narrative paragraphs and every issue number leave shipped prose. `AGENTS.md` 7,885 → 2,580 words: its every-seat rule goes from 2,891 words to 69, and its anti-restatement convention — the thing that grew the citation web — is inverted to *state a rule where its reader acts.*
- **Four checks enforce it.** `scripts/check.sh` 1,054 → ~680 lines: no issue numbers (9), the per-file ceiling and corpus ratchet (10), no war stories (11), no skill cites another skill (12). Check 4 now scans every tracked `skills/` doc rather than only the spines.
- **A tenth gate-queue invariant: refuse to gate a worktree carrying uncommitted tracked changes**, settling the ticket *refused* rather than red. A refusal is delivered like any verdict — settling it silently leaves a bare PR, which tells a dispatcher to re-enqueue against a still-dirty tree.
- **`bin/` helpers answer a failed `git` call the same way in both ports** — exit 1 with a helper-owned message, in 14 call sites across three helpers. One of them printed `HEAD: ` with an empty sha and exited 0.

*The shipped corpus is 121,280 → 51,376 words across the day, a 58% cut, and the whole repo went from roughly 220,000 words to 74,000.*

## 3.61.0

- `CHANGELOG.md` is a changelog again: 98,922 → 8,991 words, one to three lines per release. All 108 release headings survive in order; every issue and PR link is kept, and the reasoning lives there rather than in this file. It was nearly twice the size of the product it describes.

## 3.60.0

- `skills/review/SKILL.md` drops a machine-local line-count measurement and keeps the claim it was supporting ([#285](https://github.com/trinity-ai-labs/orchestration-skills/issues/285)). Corpus 53,658 → 53,590 words.

## 3.59.0

- `/simplify` is gone from shipped prose; the quality pass is named positively as `/pipeline:review`.
- Every sub-agent this flow spawns is a fresh agent and never a fork, stated at all six seats that spawn one. Corpus 53,762 → 53,658 words.

## 3.58.0

- Wave 2 of the corpus cut: seven skill files rewritten to their instructions, 84,439 → 53,762 words, and check 10's ratchet drops to that total ([#298](https://github.com/trinity-ai-labs/orchestration-skills/issues/298)).
- The `execute` and `setup` frontmatter descriptions are cut to triggers only (192 → 88 and 133 → 67 words), and `skills/setup/SKILL.md`'s *What setup does NOT do* section is gone, its one unstated rule moved onto the `envFiles` config row.
- Five citations promising a removed incident are deleted rather than repaired, along with `AGENTS.md`'s worked example of `skills/orchestrate/SKILL.md` §3's item numbering.

## 3.57.0

- Four skill files rewritten to their instructions: 121,280 → 84,439 words ([#298](https://github.com/trinity-ai-labs/orchestration-skills/issues/298)).
- Check 10's corpus ratchet drops to 84,439, and `skills/orchestrate/SKILL.md` §7 now states both halves of the volume rule instead of the per-file ceiling alone.
- *A comment claiming what other code does is re-asserted before you reword it* is restored to `skills/execute/references/implementer.md`; the countable-residual rule stays out ([#303](https://github.com/trinity-ai-labs/orchestration-skills/issues/303)).

## 3.56.0

- `scripts/check.sh` check 10 gains a corpus-wide ratchet beside its 30,000-word per-file ceiling, reporting both numbers on success ([#298](https://github.com/trinity-ai-labs/orchestration-skills/issues/298)).
- `AGENTS.md`'s failure-mode rule gains a form bound: the failure is named in a clause inside the rule, never its own italic paragraph, session anecdote, release number, commit SHA or observation count.
- The attention-budget bullet is rewritten 826 → 399 words; `AGENTS.md` 8,262 → 7,917, and the citation check goes 438 → 435 across the same 17 distinct paths.

## 3.55.0

- `AGENTS.md` gains the no-AI-attribution ban as its own Conventions bullet, stated as a class and naming two overrides separately: the harness default `Co-Authored-By: Claude …` trailer, and a harness instruction arriving mid-run that announces it replaces earlier attribution guidance ([#282](https://github.com/trinity-ai-labs/orchestration-skills/issues/282)).

## 3.54.0

- Thirty-three citations across seven files now name the `skills/execute/references/` file that holds the section they cite, resolving in one hop instead of two ([#291](https://github.com/trinity-ai-labs/orchestration-skills/issues/291)).
- Eight citations deliberately do not move: four historical claims in `AGENTS.md`, `README.md`'s table link, and three naming sections that never left the spine.
- The spine's table paragraph, `AGENTS.md`'s every-seat example and its 3.19.0 historical claim are re-grounded rather than repointed; shipped-prose citations go 418 → 422 across the same 17 distinct paths.

## 3.53.0

- `AGENTS.md`'s extraction discriminator gains a second test — a body is safe behind a pointer only if its reader reaches it on the happy path — so an error-path body stays inline however cleanly it separates ([#293](https://github.com/trinity-ai-labs/orchestration-skills/issues/293)).
- The `SKILL.md`-shape bullet now claims only the first test, and `skills/execute/references/implementer.md`'s carve-out cites the rule instead of restating it.
- Both `scripts/check.sh` seats that state the discriminator carry two tests; comment and `fail` message text only, no behaviour change.

## 3.52.0

- `AGENTS.md` gains an attention budget beside the rule-addition bar — no tracked `skills/` file over 30,000 words (`wc -w`) — plus the extraction discriminator and a `SKILL.md` shape rule ([#287](https://github.com/trinity-ai-labs/orchestration-skills/issues/287)).
- `skills/execute/SKILL.md` is split by procedure: 60,733 words become an 8,040-word spine plus ten files under `skills/execute/references/` ([#289](https://github.com/trinity-ai-labs/orchestration-skills/issues/289)).
- `scripts/check.sh` gains check 10 enforcing the per-file ceiling, and `skills/orchestrate/SKILL.md` §7's finding bar is scoped to its own channel.

## 3.51.0

- `AGENTS.md` gains a count convention beside the two citation ones: name the unit or the command, prefer the count of the thing being counted, and name the baseline of any comparison ([#272](https://github.com/trinity-ai-labs/orchestration-skills/issues/272)).
- The every-seat rule's written count is stated to be a count of seats, and its keying half now names same-wording-different-casing as the cheapest way a sweep misses one ([#259](https://github.com/trinity-ai-labs/orchestration-skills/issues/259)).
- The measured-value tie-break gains the author's obligation to measure in the tree the brief describes, and both tie-break seats now say what the number counts ([#275](https://github.com/trinity-ai-labs/orchestration-skills/issues/275)); three shipped seats stop stating a count of the observer's own plugin cache, keeping the claims those numbers supported.

## 3.50.0

- `skills/execute/SKILL.md`'s *The PR review loop* now reads the PR body and the commit messages for attribution before the ready flip, keyed on the class, and names the epic → integration close-out explicitly ([#264](https://github.com/trinity-ai-labs/orchestration-skills/issues/264)).
- The every-seat rule gains the reviewer's half beside the author's: `AGENTS.md` has the reviewer read the enumeration against the diff ([#270](https://github.com/trinity-ai-labs/orchestration-skills/issues/270)), and the review loop now reads `skills/review/SKILL.md`'s `Rejected` list.
- The pasted handoff block stops restating the hand-back's contents and cites the **Hand back** step instead ([#276](https://github.com/trinity-ai-labs/orchestration-skills/issues/276)); a check for the attribution ban was considered and filed rather than built.

## 3.49.0

- The frozen-worktree rule leads with the ticket's existence rather than with whether a gate is observably running — a ticket in any non-terminal state freezes the tree — at both seats plus `skills/setup/references/gate-queue.md`'s heading ([#230](https://github.com/trinity-ai-labs/orchestration-skills/issues/230)).
- A seam map row now asks what the consuming side *does* with a value, not only that it reads one; `skills/write-issue/SKILL.md`'s `Seams` field takes it too ([#210](https://github.com/trinity-ai-labs/orchestration-skills/issues/210)).
- Two further seats landed beyond the brief's enumeration: `skills/execute/SKILL.md`'s cross-slice seam review, and the epic worktree's every-tick `install`.

## 3.48.0

- `skills/ground/SKILL.md`'s `Derives` writes its two slice-facing clauses into the emitted entry beside the path, and `skills/execute/SKILL.md`'s brief-contents list now names `Derives` among what a dispatch brief carries ([#225](https://github.com/trinity-ai-labs/orchestration-skills/issues/225)).
- The implementer handoff enumeration now names the review pass's applied and rejected findings, giving `skills/review/SKILL.md`'s `Rejected` list a carrier ([#227](https://github.com/trinity-ai-labs/orchestration-skills/issues/227)).
- The short hand-back enumeration inside the paste-verbatim block was filed rather than patched ([#276](https://github.com/trinity-ai-labs/orchestration-skills/issues/276)).

## 3.47.0

- The every-seat rule now says how to KEY its enumeration — state the constraint in your own words, sweep its subject from several directions, read every candidate, and record each exclusion against the referent it named ([#268](https://github.com/trinity-ai-labs/orchestration-skills/issues/268), [#269](https://github.com/trinity-ai-labs/orchestration-skills/issues/269)).
- The finished enumeration has a home: the PR body, read by the reviewer who decides the change is complete ([#254](https://github.com/trinity-ai-labs/orchestration-skills/issues/254)).
- The arc's contract-seam map gains an owner — `skills/orchestrate/SKILL.md` §7 carries the union as arc state — and §3 gains a ninth reconcile item asking what the landed increment did to each seam ([#244](https://github.com/trinity-ai-labs/orchestration-skills/issues/244)).

## 3.46.0

- Worktree invariant 2 now fetches first and counts how far behind the base is (`git rev-list --count <base>..origin/<base>`) rather than comparing HEAD against a local cache, at the invariant, the epic-branch and polyrepo seats and `README.md`'s verification block ([#253](https://github.com/trinity-ai-labs/orchestration-skills/issues/253), [#262](https://github.com/trinity-ai-labs/orchestration-skills/issues/262)); `skills/setup/SKILL.md` Step 4 resolves its base tip locally on purpose and says so ([#226](https://github.com/trinity-ai-labs/orchestration-skills/issues/226)).
- The attribution ban pasted into every brief states the class instead of the known strings and carries the override, widened to answer a harness instruction arriving mid-run that claims to replace earlier attribution guidance ([#257](https://github.com/trinity-ai-labs/orchestration-skills/issues/257)).
- The mid-arc integration gate gains a sanctioned hand-run route where a runner refuses a PR-less ticket, at eight seats in `skills/execute/SKILL.md` ([#232](https://github.com/trinity-ai-labs/orchestration-skills/issues/232)); the epic docs ledger gains a second question — what the change added that no doc describes — which the closing docs slice consumes ([#233](https://github.com/trinity-ai-labs/orchestration-skills/issues/233)).

## 3.45.0

- `AGENTS.md`'s paired-halves rule becomes the every-seat rule: a **seat** is one role's statement of a constraint, and the question is which seats state it — an enumeration you produce and write down, the scoped-out seats included ([#249](https://github.com/trinity-ai-labs/orchestration-skills/issues/249)).
- The measured-value tie-break reaches `skills/ground/SKILL.md`'s `Brief` field and the numbers in a slice's `Verify` bar ([#245](https://github.com/trinity-ai-labs/orchestration-skills/issues/245)).
- The installed-copy skew gains a seat at every pass — `decompose` Step 1, `orchestrate` §2, `write-issue` Step 1, `review`'s `Scope` and `setup` Step 1 — filling all seven the enumeration returned ([#246](https://github.com/trinity-ai-labs/orchestration-skills/issues/246), [#252](https://github.com/trinity-ai-labs/orchestration-skills/issues/252)).

## 3.44.0

- The search-before-you-file rule's closed-match branch runs a version-skew test and returns three outcomes — regression, skew, or an undecidable stated as such — and all seven restatements move with it ([#240](https://github.com/trinity-ai-labs/orchestration-skills/issues/240)).
- A brief dispatched into the repository that ships these skills now names which copy is authoritative, at the dispatch seat and the implementer seat; the dispatch pointer block gains the grounding pass and retires its own counts ([#229](https://github.com/trinity-ai-labs/orchestration-skills/issues/229), [#239](https://github.com/trinity-ai-labs/orchestration-skills/issues/239)).
- A handed-down measured value carries its tie-break at both seats ([#222](https://github.com/trinity-ai-labs/orchestration-skills/issues/222)), and the ledger-watch example is rewritten to arm under zsh — a file-based seen set and `find` in place of an array subscript and a bare glob ([#231](https://github.com/trinity-ai-labs/orchestration-skills/issues/231)).

## 3.43.0

- `AGENTS.md` gains the paired-halves rule: a constraint with a planner-facing half and an actor-facing half is one change, not two ([#215](https://github.com/trinity-ai-labs/orchestration-skills/issues/215)).
- The sweep that rule demands fixes three broken pairs — the closing-keyword rule's implementer half (`Refs #<n>`, never a closing keyword), the property-vs-instrument rule's implementer half, and the epic-branch leaf-collision half in `skills/ground/SKILL.md` ([#224](https://github.com/trinity-ai-labs/orchestration-skills/issues/224)).
- `scripts/check.sh` gains a ninth check requiring a tracker coordinate in shipped `skills/` prose to name the tracker it resolves in, with the governed passage cut at list markers rather than at blank lines ([#236](https://github.com/trinity-ai-labs/orchestration-skills/issues/236), [#235](https://github.com/trinity-ai-labs/orchestration-skills/issues/235)); `.github/workflows/ci.yml` and `README.md` stop enumerating the gate's checks.

## 3.42.0

- Each dispatched implementer gets a scratchpad of its own, provisioned by the dispatcher and named in the brief, with a kill-by-exact-pid caution beside it ([#211](https://github.com/trinity-ai-labs/orchestration-skills/issues/211), [#217](https://github.com/trinity-ai-labs/orchestration-skills/issues/217)).
- In in-line gate mode the verdict comment is stated not to be the hand-back, where the mode is set and at the merge step ([#212](https://github.com/trinity-ai-labs/orchestration-skills/issues/212)).
- A finding is checked against what is already filed before it is filed: a search section ahead of `skills/write-issue/SKILL.md` Step 1, keyed on failure shape, covering closed issues, with three outcomes — and `README.md`'s upstream-filing disclosure and `skills/setup/SKILL.md`'s consent ask widen to cover the comment outcome ([#216](https://github.com/trinity-ai-labs/orchestration-skills/issues/216)).

## 3.41.0

- `setup-worktree` verifies its own output in new-branch mode: unless the resolved base tip is an **ancestor** of the worktree's HEAD it writes both shas to stderr, exits `1` and prints no `READY:` line, on both ports, with `--existing` a stated carve-out ([#189](https://github.com/trinity-ai-labs/orchestration-skills/issues/189)).
- Four `.ps1` headers stop claiming the parity check keeps the two ports from drifting quietly, and the `Invoke-Expression` exit-code divergence is documented at its suppression rather than fixed ([#203](https://github.com/trinity-ai-labs/orchestration-skills/issues/203), [#201](https://github.com/trinity-ai-labs/orchestration-skills/issues/201)).
- A verify bar that ships a command now states its property in words and is checked against the case the slice is expected to produce ([#205](https://github.com/trinity-ai-labs/orchestration-skills/issues/205)); an issue filed from behind a fence carries `Filed from behind a fence: <path>` on its own line, `skills/orchestrate/SKILL.md` §4 keys on it, and `Do NOT touch` says which findings a slice may correct inside the fence ([#193](https://github.com/trinity-ai-labs/orchestration-skills/issues/193)).

## 3.40.0

- `skills/write-issue/SKILL.md` and `skills/ground/SKILL.md` resolve a `§N` or any named section by opening it and reading what it argues, never by searching for the word the claim turns on ([#190](https://github.com/trinity-ai-labs/orchestration-skills/issues/190), [#187](https://github.com/trinity-ai-labs/orchestration-skills/issues/187)).
- The falsification sweep asks what **writes** an artifact as well as what reads it ([#195](https://github.com/trinity-ai-labs/orchestration-skills/issues/195), [#194](https://github.com/trinity-ai-labs/orchestration-skills/issues/194)), and `skills/setup/SKILL.md` gains the `upstreamFindings` consent ask plus an *Already configured? Reconcile the config against the repo* path that reports a per-key verdict and never rewrites ([#186](https://github.com/trinity-ai-labs/orchestration-skills/issues/186)).
- Both `bin/setup-worktree` ports print a byte-identical install-failure message naming the worktree and exit `1` ([#183](https://github.com/trinity-ai-labs/orchestration-skills/issues/183)), and `scripts/check.sh` check 2 requires `repository` in the manifest ([#197](https://github.com/trinity-ai-labs/orchestration-skills/issues/197)).

## 3.39.0

- `skills/orchestrate/SKILL.md` §7 gains a carve-out: where the resolved filing target is the repository the arc is already running in, the finding is filed and `upstreamFindings` does not apply ([#191](https://github.com/trinity-ai-labs/orchestration-skills/issues/191), correcting [#187](https://github.com/trinity-ai-labs/orchestration-skills/issues/187)).
- The test compares `.claude-plugin/plugin.json`'s `repository` against the running repository's origin by owner and name rather than as URL strings, and the genericising leak guard is explicitly untouched.
- All five seats that state or withhold the key agree — §7, `skills/execute/SKILL.md`'s key list and `README.md`'s three — while this repository's own `.agents/worktree.json` and `examples/worktree.json` are deliberately unchanged.

## 3.38.0

- §7's close-out has exactly three answers — **filed**, **none found**, **not enabled here** — and resolves its filing target from `.claude-plugin/plugin.json`'s `repository` field rather than from memory ([#187](https://github.com/trinity-ai-labs/orchestration-skills/issues/187)).
- `upstreamFindings` is a per-project opt-in whose absence is a no, documented in `skills/execute/SKILL.md`'s key list and `README.md` and shipped as an explicit `false` in `examples/worktree.json`.
- Genericising is a leak guard that binds regardless of the opt-in, `README.md` gains a disclosure section above `## Install`, and the finding-quality directive folds into §7 inline with no renumbering.

## 3.37.0

- `skills/orchestrate/SKILL.md` §2 gains *Before the loop: the config precondition*, and `skills/ground/SKILL.md`'s config bullet stops giving the opposite instruction ([#182](https://github.com/trinity-ai-labs/orchestration-skills/issues/182)).
- The boundary is dispatch: before anything is dispatched the loop owns the config, and once worktrees are live it is frozen for the arc and drift is stop-and-report.
- The precondition announces, explains, asks for the values `setup` cannot ground, invokes it, and ends by handing over a PR the loop does not merge.

## 3.36.0

- `skills/ground/SKILL.md`'s `Brief` bullet gains a conditioned clause — where the prose you are briefing about ships to other repos, cite it by path — leaving `AGENTS.md` and the shipped skills' bare mentions untouched ([#179](https://github.com/trinity-ai-labs/orchestration-skills/issues/179)).

## 3.35.0

- `AGENTS.md`'s citation convention gains the instruct/cite split: instruct with a bare filename freely, cite only by a `skills/…/SKILL.md` path ([#179](https://github.com/trinity-ai-labs/orchestration-skills/issues/179)).
- The 31 bare mentions a sweep found across the shipped skills are left in place, and `skills/execute/SKILL.md` is assessed as not affected.

## 3.34.0

- `skills/orchestrate/SKILL.md` §2 states where the divergence tick is required that `ScheduleWakeup` is accepted outside `/loop` mode, and its guard leads with the class rule and answers both known readings ([#178](https://github.com/trinity-ai-labs/orchestration-skills/issues/178)).
- `skills/execute/SKILL.md`'s *Gate the integrated whole* runs the project's `install` in the main checkout unconditionally before the gate, and the stale-install rule's epic-worktree uniqueness claim is corrected.

## 3.33.0

- `skills/execute/SKILL.md`'s *Worktree creation* ⚠️ tells the two merges apart: the config-read window closes at the **epic → integration** close-out, not at a slice merge ([#176](https://github.com/trinity-ai-labs/orchestration-skills/issues/176)).
- A new ⚠️ beside invariant 2 makes hand-applying an unmerged config change a standing dispatcher obligation for every worktree cut for the rest of the arc, and says it goes in the brief.
- `skills/orchestrate/SKILL.md` §3 item 3 gains a clause for the silently-forced config case, and `skills/setup/SKILL.md` and `README.md` are narrowed to *until the change reaches that copy*.

## 3.32.0

- `skills/orchestrate/SKILL.md` §3 gains item 8, a reconcile item putting every still-live follow-up filed out of the arc back through §4 each cycle ([#174](https://github.com/trinity-ai-labs/orchestration-skills/issues/174)).
- §4 gains the hand-over bar that closes it, and §7 makes the arc record on the issue which state it left each follow-up in.

## 3.31.0

- The native `sub_issues` link is argued from `skills/ground/SKILL.md` Step 1's `/parent` call rather than from an empty checklist, and `skills/write-issue/SKILL.md` stops restating the link form and points at the authoritative copy ([#165](https://github.com/trinity-ai-labs/orchestration-skills/issues/165)).
- Two *third carve-out* pointers and three *the three carve-outs* citations now name it as **the coordinate carve-out** ([#167](https://github.com/trinity-ai-labs/orchestration-skills/issues/167)).
- `sharedResources` stops being called the only value the setup pass must ask for, at all three seats that said so ([#170](https://github.com/trinity-ai-labs/orchestration-skills/issues/170)).

## 3.30.0

- `AGENTS.md`'s citation convention separates an item's own label from a position within a list — `invariant 8`, `§3` and `Step 4` stay, *the third bullet* stays banned — and says that coining a name for an unnamed referent is authoring rather than citing ([#156](https://github.com/trinity-ai-labs/orchestration-skills/issues/156)).
- `skills/orchestrate/SKILL.md` §4's rider restates the widened follow-up link rule — both links under `Part of #<umbrella>`, the backlink alone for a bare `Follows #<N>` ([#157](https://github.com/trinity-ai-labs/orchestration-skills/issues/157)) — and the enumeration rule reaches the implementer at both ends: a handed-down list is a floor on reach, the `Do NOT touch` fence the ceiling on edit ([#160](https://github.com/trinity-ai-labs/orchestration-skills/issues/160), [#141](https://github.com/trinity-ai-labs/orchestration-skills/issues/141)).
- The adjacent-fact test keeps exactly one move, fix both halves ([#161](https://github.com/trinity-ai-labs/orchestration-skills/issues/161)), and a `reclaim` key naming the project's own `{report, drop}` commands lands with the `rev-parse` path rule and the resource-marking requirement ([#134](https://github.com/trinity-ai-labs/orchestration-skills/issues/134), [#170](https://github.com/trinity-ai-labs/orchestration-skills/issues/170)).

## 3.29.0

- The falsification sweep reads the callers of the site a slice changes, and the test files that come back go in `Owns` with their disposition written down ([#137](https://github.com/trinity-ai-labs/orchestration-skills/issues/137)).
- `Derives` gains the sweep that fills it, so an empty field is a claim rather than a default ([#143](https://github.com/trinity-ai-labs/orchestration-skills/issues/143)); an enumeration is a claim whose count comes from the command that filtered nothing, and `2>/dev/null` on a search is banned ([#141](https://github.com/trinity-ai-labs/orchestration-skills/issues/141)).
- The Implementer section states the native `sub_issues` call in full with its database-id trap ([#140](https://github.com/trinity-ai-labs/orchestration-skills/issues/140)), the identifier swap settles strict beside a separate adjacent-fact obligation ([#142](https://github.com/trinity-ai-labs/orchestration-skills/issues/142)), and the pointers already past the adjacency line name their referent ([#151](https://github.com/trinity-ai-labs/orchestration-skills/issues/151)).

## 3.28.0

- `/pipeline:setup`'s Step 4 queue check gains a sub-step that enqueues a PR-less ticket and reads what comes back, with two legible outcomes both counting as a pass ([#128](https://github.com/trinity-ai-labs/orchestration-skills/issues/128)).
- A ticket's gate mode is re-derived after a base merge from `git diff --name-only $(git merge-base HEAD origin/<base>) HEAD`, with the fork point recomputed after the merge rather than carried forward ([#115](https://github.com/trinity-ai-labs/orchestration-skills/issues/115)).
- `AGENTS.md`'s citation convention reaches positions as well as counts — a citation names its referent, never a count of it and never its position — with adjacency as the distance line ([#147](https://github.com/trinity-ai-labs/orchestration-skills/issues/147)), and `README.md`'s account of the queue verification drops its count.

## 3.27.0

- The two counts of *Merge & cleanup*'s close-out steps are de-ordinalised rather than corrected, and the relationship they stood in for is stated instead ([#144](https://github.com/trinity-ai-labs/orchestration-skills/issues/144)).
- The hand-close timing predicate is stated once, in the clause that already asserted the timing: which issues you close here turns on what this PR settled.
- The pointer resolving an arc-level close to the per-merge step now names §7's termination check, `README.md` says REST rather than `gh issue close` ([#138](https://github.com/trinity-ai-labs/orchestration-skills/issues/138)), and the positional-pointer gap is filed ([#147](https://github.com/trinity-ai-labs/orchestration-skills/issues/147)).

## 3.26.0

- `AGENTS.md` gains the ranked convention for citing a numbered list: an item cites only what precedes it; failing that, de-ordinalise a remote citation; and only where a remote count cannot be removed, declare one site authoritative ([#136](https://github.com/trinity-ai-labs/orchestration-skills/issues/136)).
- The paste-verbatim count is stated once beside its own list and deleted from both remote sites, overturning 3.19.0's declare-one-authoritative decision.
- `README.md`'s reconcile gloss is marked as a sample, no checker is added, and one more live instance is filed rather than fixed ([#144](https://github.com/trinity-ai-labs/orchestration-skills/issues/144)).

## 3.25.0

- *The epic branch* → *Mechanics* gains a bullet on what an epic does to the tracker: a slice PR based on the epic branch has an inert closing keyword, so the fifth close-out step is the whole mechanism ([#131](https://github.com/trinity-ai-labs/orchestration-skills/issues/131)).
- *Worktree creation* states which copy of `.agents/worktree.json` the helper reads — `<main checkout>/.agents/worktree.json` as a file on disk — and why both obvious ways round the config-read window fail, with a shorter copy in `/pipeline:setup`'s Step 5.
- `README.md`'s *Per-project config* and epic-branch paragraphs take both halves.

## 3.24.0

- `skills/orchestrate/SKILL.md` §3 gains a seventh reconcile item comparing the arc's goal in the filer's own words against what the remaining plan would deliver ([#123](https://github.com/trinity-ai-labs/orchestration-skills/issues/123)).
- A `no` halts and reports rather than escalating: §4 gains the level boundary, §7's termination stops reading as two-valued, and §9 gains one clause.
- The intro's *Run all six* is de-ordinalised, and `README.md`'s autonomy-contract line and reconcile paragraph take the new halt.

## 3.23.0

- `.agents/worktree.json` gains `sharedResources` — `{resource, isolatedBy}` entries, or an explicit `null` for one that stays shared — with three states in which absence means nobody asked ([#129](https://github.com/trinity-ai-labs/orchestration-skills/issues/129)).
- `/pipeline:setup` asks the maintainer for it, falsifies the answer with a concurrent gate, and gains **No provisioning** as a hard boundary; `skills/ground/SKILL.md`'s *Sizing* prices it in correctness rather than in gate time.
- `skills/execute/SKILL.md`'s *Reading a gate result* gains the across-gates read, the unowned teardown leak is named and left open, and this repository's own `.agents/worktree.json` gains `"sharedResources": []`.

## 3.22.0

- `skills/ground/SKILL.md` Step 3's closing check gains a fourth pair testing whether a `Brief`'s *derive X from Y* is reachable from where the slice will run, with the count moved in three files ([#124](https://github.com/trinity-ai-labs/orchestration-skills/issues/124)).
- Step 1's research bullet now says it establishes a coordinate's existence in the tree and nothing about reachability, and `skills/execute/SKILL.md`'s *A brief that contradicts ITSELF* names transcription as the silent move.
- `skills/write-issue/SKILL.md`'s `Verify` bullet gains the matching fourth mapped check.

## 3.21.1

- `remove-worktree` resolves a workspace member's worktree at `$WORKTREE_HOME/<workspace>/<leaf>/<repo>` as well as the bare layout on both ports, and a derived path that resolves to nothing is checked against git's worktree registry and fails rather than reporting a clean no-op ([#126](https://github.com/trinity-ai-labs/orchestration-skills/issues/126)).
- `merge-pr` hands the teardown the absolute path git printed instead of a branch name, keeping the branch name only as the fallback.
- The `.sh` port's absolute-path prune now matches the `.ps1`, `scripts/check.sh`'s parity check gains a per-file assertion that a helper consuming `WORKTREE_HOME` must read `.agents/workspace.json`, and `README.md` carries both layouts.

## 3.21.0

- The epic → integration close-out PR opens as a **draft** first and its gate is enqueued against it, with the precondition restated over the merge rather than over the open ([#122](https://github.com/trinity-ai-labs/orchestration-skills/issues/122), [#121](https://github.com/trinity-ai-labs/orchestration-skills/issues/121)).
- `prNumber`/`prUrl` become optional at enqueue so the mid-arc integration gate goes in as a PR-less ticket, recorded in `skills/setup/references/gate-queue.md` as undeliverable-by-construction across invariants 7 and 8, with a runner predating the change obliged to reject one.
- *Reading a gate result*'s two counts are stated separately — no durable record 3 → 1, no PR comment 3 → 2 — and `README.md` gains two clauses.

## 3.20.0

- `skills/execute/SKILL.md` gains *Wait on your own tickets settling*: one persistent `Monitor` over the queue's `done/` ledger, armed once per wave, keyed on the wave's branches and deduped on the ticket file with the seen-set primed before the loop ([#121](https://github.com/trinity-ai-labs/orchestration-skills/issues/121)).
- It scopes on the enqueue-time fields only, emits on SETTLED rather than on a verdict, stays off the divergence tick, and is dispatcher-only.
- The `⛔ Implementers never run the full suite` hard rule gains the queueless carve-out its two companions already carried, and `README.md`'s hard-rules line names the queueless default.

## 3.19.2

- Check 8's pattern admits any `.md` under `skills/`, so a reference doc cited by path is covered by the same rule as a `SKILL.md` ([#118](https://github.com/trinity-ai-labs/orchestration-skills/issues/118), [#117](https://github.com/trinity-ai-labs/orchestration-skills/issues/117)).
- The widened block comment carries no citation count at all — the `ok` line prints the live one — and `README.md`'s description of the check moves with it.

## 3.19.1

- `scripts/check.sh` gains check 8: every `skills/<name>/SKILL.md` path cited in a tracked `.md` is tested against the tree, failing closed with the file and line of every citing site ([#117](https://github.com/trinity-ai-labs/orchestration-skills/issues/117), [#114](https://github.com/trinity-ai-labs/orchestration-skills/issues/114)).
- It scans every tracked `*.md` — 73 citations, all resolving — is scoped to git-tracked files, and leaves the placeholder form `skills/<slug>/SKILL.md` unmatched.
- Prose section references are deliberately out of scope, the `skills/setup/references/gate-queue.md` residual is filed as [#118](https://github.com/trinity-ai-labs/orchestration-skills/issues/118) rather than folded in, and `README.md`'s *Adding a skill* names the check.

## 3.19.0

- The no-backgrounding rule is restated over the **handoff** — never background a check or command and end your turn on it — beside the existing ban, in `skills/execute/SKILL.md`'s Implementer section and in `skills/review/SKILL.md` ([#114](https://github.com/trinity-ai-labs/orchestration-skills/issues/114)).
- It is scoped to checks and commands and explicitly not to sub-agents, and reaches every brief as a sixth paste-verbatim item.
- The dispatcher's escalation conjunct is narrowed to a wait on **sub-agents it spawned**, and the paste-item count reads six in both places that state it.

## 3.18.2

- *Gate the integrated whole* gains the rule that a pipeline's exit status is its last command's, so a hand-run gate is captured as `gate > gate.log 2>&1; echo "EXIT=$?"` and never piped ([#105](https://github.com/trinity-ai-labs/orchestration-skills/issues/105)).
- *Reading a gate result* states that all of it is about a verdict a runner posted and hands the direct-run case forward, and the override-mode implementer seat takes a pointer.
- `set -o pipefail` is named and rejected in place rather than left as the obvious improvement.

## 3.18.1

- `skills/ground/SKILL.md`'s `Verify` field requires a bar asserting a negative to name what it is measured against, defaults that to the fork point, and requires the bar to say so where the honest claim is narrower than its phrasing ([#111](https://github.com/trinity-ai-labs/orchestration-skills/issues/111)).
- `skills/execute/SKILL.md`'s Implementer section takes the same rule from the end that runs the check: diff against `git merge-base HEAD origin/<base>`, never your own last commit and never `HEAD`.
- A sweep that names its domain is stated as the well-formed exception, and `skills/write-issue/SKILL.md`'s `Verify` bullet takes a one-sentence pointer.

## 3.18.0

- A project may declare `"epicMerge": "squash"` in `<repo>/.agents/worktree.json`, collapsing an epic branch to one commit as it merges back into the integration branch it was cut from; the default is `merge`, and every unreadable or unrecognised value lands there ([#99](https://github.com/trinity-ai-labs/orchestration-skills/issues/99)).
- It reaches that one merge, tested by relationship rather than by branch name, and only where the PR's base is not the repository's default branch ([#107](https://github.com/trinity-ai-labs/orchestration-skills/issues/107)); the squash path withholds `--delete-branch` until `git diff --quiet <gated epic tip> <squash commit>` comes back empty.
- All three unconditional never-squash statements in `skills/execute/SKILL.md` and `README.md`'s three become conditional and point at *The epic branch* → *Mechanics*, and both ports compare the key, the value and the branch names case-sensitively.

## 3.17.1

- `setup-worktree` reads the branch back off the tree and refuses when it is not the one asked for, covering `--existing` too, on both ports ([#103](https://github.com/trinity-ai-labs/orchestration-skills/issues/103)).
- The refusal names both branches, the shared leaf, why `git worktree add` was skipped, and `git worktree list` as what shows which leaves are taken.
- *Mechanics* says a `READY:` line is not by itself evidence the branch was created, and `README.md`'s *with no error* claim is corrected.

## 3.17.0

- *Docs land at the end* gains a third carve-out split on a mechanical test: where a checker can tell a reference is stale without reading the sentence around it, the slice that broke it fixes it in its own PR ([#101](https://github.com/trinity-ai-labs/orchestration-skills/issues/101)).
- The boundary is stated as loudly — the sentence containing the path stays in the ledger, and repointing a coordinate is no licence to rewrite the paragraph around it.
- `skills/ground/SKILL.md` Step 1 gains a greppable second falsification question, `Owns` carries three dispositions where it carried two, and five further sites point at the one copy of the argument.

## 3.16.1

- *Merge & cleanup* stops claiming a closing keyword is always inert here: the predicate is the PR's base against the repository's **default** branch, and `skills/orchestrate/SKILL.md` §7 and `skills/ground/SKILL.md`'s *Cross-reference, don't auto-close* stop restating the false universal ([#94](https://github.com/trinity-ai-labs/orchestration-skills/issues/94), [#98](https://github.com/trinity-ai-labs/orchestration-skills/issues/98)).
- The dispatch block points at `skills/ground/SKILL.md` Step 3's closing check, so a dispatcher writing its own brief is bound by it ([#97](https://github.com/trinity-ai-labs/orchestration-skills/issues/97)).
- `README.md`'s close-out bullet states the default-branch predicate in both directions, including the stray-keyword hazard.

## 3.16.0

- `skills/execute/SKILL.md`'s Rule 2 cuts an epic branch for multi-slice work, full stop — the *dispatched in parallel* qualifier is gone ([#95](https://github.com/trinity-ai-labs/orchestration-skills/issues/95)).
- Two of the rule's four costs are marked as zero for a sequentially-dispatched arc, and a fifth is added: in a project where shipped content must move a version, N slices merging into the integration branch is N releases for one arc.
- `skills/ground/SKILL.md` gives up its four-cost summary and points at *Two rules reach for one*, and `README.md`'s epic-branch paragraph and `skills/write-issue/SKILL.md`'s epic-branch path drop the qualifier.

## 3.15.0

- The epic worktree re-runs the project's `install` unconditionally on every cadence tick, deferred only while a ticket is in flight, and *Mechanics* makes a module-resolution failure there a stale install until proven otherwise ([#89](https://github.com/trinity-ai-labs/orchestration-skills/issues/89)).
- `skills/ground/SKILL.md` Step 3 gains a closing check reconciling three named pairs of a brief's fields — the fence against the verify bar, a content requirement against a style constraint, and any requirement against the vocabulary the target actually has ([#86](https://github.com/trinity-ai-labs/orchestration-skills/issues/86)).
- `skills/write-issue/SKILL.md`'s `Verify` bullet maps the same pairs onto an issue's own sections, and `README.md` and `skills/setup/SKILL.md` stop describing `install` as a create-time-only key.

## 3.14.3

- `skills/orchestrate/SKILL.md` §2 names grounding as the step a single-slice arc does not trim, and binds *Ground* to Step 1's `/pipeline:decompose` invocation ([#87](https://github.com/trinity-ai-labs/orchestration-skills/issues/87)).
- `skills/ground/SKILL.md`'s `Brief` bullet calls a fact lifted from a dependency's documentation or generated output an input to grounding rather than a grounded coordinate.

## 3.14.2

- `skills/ground/SKILL.md`'s `Verify` field names the executor: a whole-package or whole-suite check is the runner's to execute, and a bar naming the gate is fixing the ticket's **gate mode** rather than issuing a command ([#84](https://github.com/trinity-ai-labs/orchestration-skills/issues/84)).
- The single targeted test file is the one check the bar may state as a command line, and the cached-runner routing rule gains a clause saying it routes for whoever runs it.

## 3.14.1

- `skills/orchestrate/SKILL.md` §7 collapses *record* into *file*: a finding that clears the bar becomes an artifact with a number, pointing at §4's *"Filed" means filed* rider rather than stating a parallel disposition procedure.
- *None found* stays a sentence in the close-out with no artifact, and the finding bar itself does not move.

## 3.14.0

- `skills/orchestrate/SKILL.md` §4 opens with a new first question — can I reason out an answer myself, or do I genuinely need the user? — with three outcomes, settle, ask and file; the forced/adjacent test now decides placement only ([#81](https://github.com/trinity-ai-labs/orchestration-skills/issues/81)).
- The guard paragraph names both costs and says which way to lean when they conflict: toward settling.
- *Investigate before you disposition* is stated once in §4 as the gate on all of it, §6 gains the loop's second channel to the user, and `skills/ground/SKILL.md` Step 2, `skills/review/SKILL.md` and `skills/write-issue/SKILL.md` point at §4 rather than carrying a second copy.

## 3.13.0

- The Step 0 line every implementer brief opens with names `pipeline:execute` rather than `pipeline:orchestrate`, corrected at three seats including the bare *Step 0 skills* form, and the fix carries a rule: a section named apart from the skill that holds it is a claim nothing can check ([#72](https://github.com/trinity-ai-labs/orchestration-skills/issues/72)).
- `skills/setup/SKILL.md` Step 4 verifies invariant 9's blocked-acquire announcement by enqueuing two tickets and starting a second drain while the first gates, reading the holder off that runner's output ([#71](https://github.com/trinity-ai-labs/orchestration-skills/issues/71)).
- `skills/orchestrate/SKILL.md` §2's divergence tick gains a rider — handles, never conclusions — and §9's heading becomes *What orchestrate does NOT do* ([#75](https://github.com/trinity-ai-labs/orchestration-skills/issues/75)).

## 3.12.1

- All four `.ps1` helpers set `$PSNativeCommandUseErrorActionPreference = $false` beside `$ErrorActionPreference = 'Stop'`, keeping the `$LASTEXITCODE` checks below reachable when a caller's session turns that switch on ([#77](https://github.com/trinity-ai-labs/orchestration-skills/issues/77)).
- Their comments state what the script sets rather than what PowerShell does, and `AGENTS.md` gains the general convention: a `.ps1` helper declares the session state it relies on rather than inheriting it.
- *The epic branch*'s close-out names the epic → integration PR as the one PR in the flow with no implementer behind it, and `README.md`'s *Where the review approval lives* gains the same exception ([#78](https://github.com/trinity-ai-labs/orchestration-skills/issues/78)).

## 3.12.0

- The main checkout holds the integration branch and nothing else: an epic branch gets its own worktree, cut with `setup-worktree.sh <epic-branch> <integration-branch>`, and the switch/push/switch-back ceremony is deleted.
- Three failure modes the new layout introduces get their own rules — the epic branch's leaf must be unique across the epic, the epic worktree is a merge point rather than a workspace, and a conflicted tick is resolved before you walk away from it.
- `merge-pr.sh` and `merge-pr.ps1` gain a third sync path that fast-forwards a base checked out in a linked worktree, with the divergence check hoisted to cover both off-base paths and the holding worktree re-resolved every round; *Mechanics*' claim that an epic branch's name is read by nothing splits into prefix and leaf.

## 3.11.0

- `skills/setup/references/gate-queue.md` invariant 9 gains the obligation on the other side of the flag: a runner that does not implement `--status` must reject the unrecognised flag and exit without claiming anything ([#73](https://github.com/trinity-ai-labs/orchestration-skills/issues/73)).
- `skills/execute/SKILL.md`'s drain rider gains a bullet separating *is the queue contended?* from *is this gate advancing?* — `--status` answers only the first, and movement is read off the gate's live children in the ticket's own worktree.
- `/pipeline:setup` gains its one presence trigger: Step 3 reconciles an existing queue against the reference and reports a per-invariant delta read from the code while rewriting nothing, and Step 4 exercises `drain --status`.

## 3.10.0

- `skills/setup/references/gate-queue.md` gains a ninth invariant, **Contention is announced**: on a failed slot acquire the runner prints who holds it, what that holder is gating and since when, and a read-only `--status` mode reports queue depth, in-flight claims and the slot holder while claiming and gating nothing.
- A refusal on a held slot is named and rejected, on the cross-session case and on invariant 4's PID-liveness window.
- `skills/execute/SKILL.md`'s concurrent-drain bullet keeps its safety guarantee and stops implying a second drain is useful: one drain per tick, and `drain --status` when the question is about state.

## 3.9.0

- `skills/ground/SKILL.md` Step 1 gains the read-UP step — `gh api …/issues/<N>/parent`, falling back to the child's timeline disambiguated by the umbrella's own tracked checklist line — with `skills/orchestrate/SKILL.md` Step 1 pointing at it.
- `skills/write-issue/SKILL.md` Step 4's *Umbrella linking* becomes the authority: the checklist line and the body backlink are the two directions of one link, and only the backlink is readable from the child.
- The native `sub_issues` link is unhedged and *GitHub write mechanics* carries the exact call, its database-id trap, and why the id needs `-F` rather than `-f`.

## 3.8.0

- `skills/execute/SKILL.md` → *First: which role are you?* states that invoking `/pipeline:orchestrate` or `/pipeline:execute` answers the harness's "do not call the Agent tool unless the user requested it" guard, with the tell stated mechanically: a reading that makes the command the user just invoked inoperable is the wrong reading.
- What the invocation authorizes is bounded to exactly the sub-agents the pass declares it uses, with four short riders pointing back rather than a per-pass roster.
- `skills/review/SKILL.md` §1's outright ban is left untouched, and the canonical statement is worded so it cannot reach into it.

## 3.7.1

- `merge-pr` and `remove-worktree` refuse on either of two signals — the running script's own resolved directory, or the process's working directory, inside the tree about to be removed — on both ports, comparing physical paths anchored on the separator and excluding the main checkout.
- `merge-pr` reads the doomed tree from `git worktree list` rather than re-deriving a layout, and refuses rather than re-execing from a safe directory.
- `remove-worktree.sh`'s `die` uses the `printf '%b'` form, so its one multi-line message no longer prints `\n` verbatim.

## 3.7.0

- `skills/ground/SKILL.md`'s `Do NOT touch` gains two mechanical rules: a fence covers behaviour and a directory glob does not imply the tests under it, and where a verify bar asserts something about a module the slice does not own, the fence says which way that module's tests go.
- The `Verify` field names the instrument alongside the property — the entry point the production caller actually reaches — and requires a consumer-side reversal beside the producer-side one.
- `skills/execute/SKILL.md` gains the implementer's half of a self-contradicting brief, and its PR review loop tells a dispatcher to read a shared dependency at the level production reaches it.

## 3.6.0

- `skills/orchestrate/SKILL.md` §7's close-out must answer in writing whether the arc surfaced a defect or gap in the pipeline itself, with *none found* valid and cheap and the bar staying an observed failure the finding can name.
- It is asked per arc, and `skills/execute/SKILL.md`'s close-out sequence carries a pointer so a directly-invoked dispatcher is bound too.

## 3.5.0

- Closing the issues the work resolved becomes a named fifth step in the helper paragraph, performed over REST rather than `gh issue close`, and `skills/orchestrate/SKILL.md` §7 gains the arc-level form.
- `skills/ground/SKILL.md`'s `Brief` points at the source rather than at the dispatcher's conclusion about it, and `skills/execute/SKILL.md` states that following the code and reporting the contradiction is the job.
- A partial fix has to leave a countable residual — a named cast, a listed exception carrying its reason, or a ledger entry — never a widened type or a general suppression.

## 3.4.0

- A comment your change rewrites or relocates is a claim you are re-asserting: open the code it describes before rewording it, and treat a false claim as a finding to report and file rather than as a wording bug.
- The divergence check now says lines-changed carries no signal about magnitude in a repo whose unit of change is a paragraph.

## 3.3.0

- Parked work goes under an agent's own named ref — `git stash create` plus `git update-ref refs/pipeline-stash/<branch-leaf>/<epoch>`, restored with `git stash apply --index` — with the shared stack kept as the fallback.
- `refs/worktree/*` is named and rejected: a sibling's per-worktree refs sit outside the invoking worktree's root set, so a gc there deletes the object.
- Two `git stash create` caveats are stated — no untracked capture, `-u` silently ignored, and `git stash pop` refusing a named ref — and the dispatcher's tick sweeps both namespaces.

## 3.2.0

- The argument-less `git stash pop` is banned outright, with every `pop`, `apply` and `drop` carrying an explicit ref re-matched one command earlier.
- The ban is restated at the two places an agent reaches for a stash: holding a slice uncommitted for the review pass, and resolving a merge conflict.

## 3.1.0

- `skills/ground/SKILL.md` gains a `Derives` field for artifacts whose correct contents are a function of the whole tree, and `skills/orchestrate/SKILL.md`'s reconcile checklist gains a sixth item that re-derives the tree's own derived state.
- `Owns` may not carry an unevaluated predicate; the falsification question widens past docs to enforcement artifacts with *find every declaration, not the first*; docs inside an epic become falsification-ledger entries consumed by one closing docs slice; and scaffolding is planned together with its teardown.
- The `Verify` bar requires a named fail-before reversal, the model-tier list gains a better predictor — does the slice touch something declared or enforced in more than one place? — and the gate-cost sizing gains the epic case where diff-review capacity is the bound.

## 3.0.1

- `skills/orchestrate/SKILL.md` §2 states the divergence tick's load-bearing minimum itself — poll every ~10 minutes, completion notifications are not the mechanism — keeps the pointer for the detail, and names the `ScheduleWakeup` rationalization.
- §2's per-minute cadence is corrected to `skills/execute/SKILL.md`'s ~10 minutes.

## 3.0.0

- **Breaking: `/pipeline:execute` and `/pipeline:orchestrate` exchange meanings.** The arc loop is now `/pipeline:orchestrate`; the per-increment worktree playbook it drives each cycle is now `/pipeline:execute`.
- The public surface is two commands, `/pipeline:write-issue` → `/pipeline:orchestrate`, and `decompose`, `execute` and `review` describe themselves as reached from the loop rather than as places an arc starts.
- The increment coordinator's role word becomes `DISPATCHER` at all 94 occurrences.

## 2.3.0

- Arming the divergence tick becomes part of dispatching: `skills/execute/SKILL.md`'s step 2 is not finished until the timer is set.
- An alarm is confirmed against the fork point before anyone reaches for `TaskStop`, whatever channel it arrived on, and the gate drain is sized to the fan-out and never stands in for the divergence check.
- The reconcile checklist grows a fifth item for deferred decisions, and `AGENTS.md`'s hand-back rule gains the authorized-merge path a maintainer's "ship it" opens.

## 2.2.1

- An epic branch's name carries no mechanical meaning while `transient-red/<epic-slug>`'s spelling is the contract, and the two are stated together where the branch is cut.
- A detector never keys on a branch-name prefix; it answers with a dedicated ref of its own.
- `skills/ground/SKILL.md`'s breakdown header takes the real epic branch name rather than a `feat/<epic-leaf>` template.

## 2.2.0

- Opening the transient-red window is a step: an epic branch cut under Rule 1's primary trigger gets `transient-red/<epic-slug>` cut and pushed beside it, and deleted with the epic branch at close-out.
- Two near-miss keys are named and rejected — the epic branch itself, and `integration/*`.
- Once per epic, the detector is confirmed to fire from inside the first slice's worktree before the first slice is dispatched.

## 2.1.0

- `skills/write-issue/SKILL.md` grounds to establish that the plan is true rather than to produce a to-do list: ground with `file:line`, write down the module and the file.
- `Targets` becomes `Surface` — where the work lands and what it touches, no line numbers and nothing phrased as a sequence — and the KEEP/STRIP list, frontmatter description, follow-up section and hard boundaries move with it.
- `skills/execute/SKILL.md`'s reconcile item 1 stops claiming the post-horizon list names no coordinates and adds *short is not empty*, and `README.md`'s `write-issue` row names the sections a body carries.

## 2.0.1

- `docsBranchPrefix` is removed from `skills/ground/SKILL.md`'s title/branch-name bullet and per-project-config list and from `skills/orchestrate/SKILL.md`'s per-project-specifics sentence.
- A docs-only slice is flagged for the ticket-scoped `--mode docs` gate instead.

## 2.0.0

- **Breaking: the pipeline is two commands, `/pipeline:write-issue` → `/pipeline:execute`**, and the arc-level trigger vocabulary moves to the new `execute` skill.
- Grounding splits at a horizon: slice depth inside it — owned files, do-not-touch boundaries, depends-on, framework skill, model tier, brief, verify bar — and shape depth outside it, with reaching the horizon the only thing that promotes an item.
- A four-item reconcile checklist runs against the merged tree and is written down even when empty, fold-vs-file is decided by *can the arc land without this?*, a folded item's placement is decided by merge surface first, and a slice renaming an identifier that crosses a string boundary carries a bare-string sweep in its verify bar.

## 1.18.0

- Agents stash with `git stash push -m "pipeline-stash/<branch-leaf>/<epoch>: <purpose>"` and re-match the marker immediately before every pop, apply or drop, treating zero or two-plus matches as a stop-and-report.
- `git stash clear` and dropping an entry you did not create are banned, a WIP commit on your own branch is preferred, and the orchestrator's tick gains the matching sweep.
- An agent owns its follow-ups: each becomes a real issue via `/pipeline:write-issue`, linked, decomposed if it is more than one slice and folded into the orchestration, inheriting the arc's branch level — and the stuck-hand-back and missing-input paragraphs gain the mechanical test, if you can still act on it, it is not a blocker.

## 1.17.0

- `skills/write-issue/SKILL.md` asks by name for the two facts `decompose` needs — whether the branch is shippable at each phase boundary, and the producer → consumer seams the plan creates — and is forbidden to write "use an epic branch" into an issue body.
- An umbrella is a tracking shape and an epic branch is a branch lifecycle; both skills state that a skill's decision procedure never overrides a stated instruction, and `decompose` must reconcile the epic-branch answer against the seam map it just emitted.
- The epic-branch trigger gains a second rule: multi-slice work dispatched in parallel defaults to an epic branch, keyed on fan-out across one change rather than on a threshold.

## 1.16.0

- `/pipeline:review` ships: one agent reading its own uncommitted diff for reuse, simplification, efficiency, altitude and correctness in one ordered pass, spawning nothing, committing nothing and pushing nothing.
- Verification is the project's own `scopedCheck`, read from `.agents/worktree.json`, plus at most a single targeted test file.
- The standing rule that an implementer waiting on review agents is self-suspended inverts into an alarm that sends the orchestrator to look at the worktree.

## 1.15.0

- `skills/ground/SKILL.md`'s frontmatter description leads with ground/validate/slice, names validating the plan against what the code does as a deliverable in its own right, and gains a fourth trigger for work that is plainly one slice.
- The body is deliberately untouched, and two restating clauses come out to pay for the additions.

## 1.14.0

- The integration gate becomes conditional on `git diff --name-only <merge>^2 <merge>` after each merge: non-empty means the merge produced content no gate has seen and gets one run, empty means the pre-merge gate already ran that tree.
- An empty answer proves the tree was run and not that the run was green, and it governs re-running the suite only — merged code is still read by hand wherever two or more slices touched one structure.
- The integration branch is merged into the epic one final time before the close-out gate, giving the mandatory per-tick merge a second reason to exist.

## 1.13.0

- `merge-pr` syncs the PR's base by ref — `git -C <main> fetch origin` then `git -C <main> branch -f <base> origin/<base>` — whenever the base is not the checked-out branch, only ever forward; a diverged local base is refused with the reconcile command, and a base held by a linked worktree is reported by path.
- The helper records the main checkout's branch and HEAD before it touches anything, re-checks the branch before every advance inside the retry loop, and exits non-zero naming what moved.
- Both ports carry the same two paths, messages and exit codes, and the skill's claim that the helper parks the checkout on the base is corrected.

## 1.12.0

- The **epic branch** ships: a convergence branch cut from the integration branch that a multi-slice epic's slices fork from and PR into, gated as a whole, then merged back in one ordinary PR — and the transient red and the gate-the-integrated-whole rule move onto it.
- The trigger is one question — does any intermediate state leave the integration branch in a condition you would not ship? — with slice count and a busy integration branch marked contributing but never sufficient.
- `decompose` answers the epic-branch question in every breakdown and `orchestrate` holds the lifecycle, with the mandatory `integration → epic` merge riding the existing tick; no helper changes were needed.

## 1.11.0

- `merge-pr` preflights GitHub's mergeability before touching anything: `CONFLICTING` stops non-zero with the worktree intact and the PR still a draft, and `UNKNOWN` polls a few times before falling through.
- It restores the draft flag when the merge fails anyway, and only where this run is what set it.
- `setup-worktree --existing <branch>` attaches a worktree to a branch that already exists — taking no base, and never inferred — and both modes print `HEAD: <sha>` beside `READY: <path>`.

## 1.10.0

- `decompose` emits a second map beside the file-based conflict map — producer → consumer → the shape between them — calling out the two seams a file map structurally cannot see.
- `orchestrate` diffs both halves of a flagged contract seam against each other before merging either.
- The stuck-hand-back rule gains the missing-input case, and documentation of a changing model becomes a sequencing constraint with its own stated exemption.

## 1.9.5

- `orchestrate`'s no-suppressions rule gains the documented-exception carve-out: a suppression you add is permitted only when all four conditions hold — narrowest scope the tool allows, a written justification through the tool's own mechanism, that justification saying why the flagged construct is correct there, and a call-out in the hand-back report.
- The conditions test a suppression you introduce and never one you inherited, and the carve-out is defined once in the Implementer section with the Hard rules copy pointing at it.
- `AGENTS.md` states this repo's own position and names the shipped `PSAvoidUsingInvokeExpression` suppression as load-bearing and not precedent.

## 1.9.4

- 1.9.3's Troubleshooting *Cause 1* is retracted and rewritten to the real mechanism: the GitHub `owner/repo` shorthand source clones over SSH by default, and `trinity-ai-labs/claude-plugins` now declares all three plugins via an explicit `url` source.
- The `insteadOf` diagnosis and its `git config` fix commands are deleted rather than kept as a possible other cause, and `README.md` gains a note for plugin authors preferring an explicit `url` source.

## 1.9.3

- `README.md` gains a Troubleshooting section keyed by error text for the three git errors that can block a Windows install.
- Five stale mentions of which CI job lints `bin/*.ps1` now name the `check` job on `ubuntu-latest`.

## 1.9.2

- The four `bin/` helpers ship in PowerShell as well as bash on the same frozen contract, and `WORKTREE_HOME` defaults to `%LOCALAPPDATA%\wt` on Windows in both shells.
- `scripts/check.sh` enforces the parity mechanically — every `bin/<name>.sh` has a `.ps1` sibling and vice versa, agreeing on the runtime usage line and the contract environment variables, with every `.ps1` printable ASCII terminated by LF — and PSScriptAnalyzer reports `SKIP` rather than `ok` when `pwsh` is absent.
- CI gains a `windows-latest` job running the helpers end to end in Git Bash and Windows PowerShell 5.1, and `README.md`, `orchestrate` and `setup` take the real support matrix and the shell-selection rule.

## 1.9.1

- Each bash helper carries a `norm_path()` and routes every value later compared, grepped or prefix-matched through it at the point of production.
- `setup-worktree.sh`'s idempotency guard compares normalized paths from `git worktree list --porcelain` for exact equality, `setup-workspace.sh`'s manifest walk loops to a fixed point, `remove-worktree.sh` accepts `[A-Za-z]:[\\/]` as absolute and gains a `Get-CimInstance` / `taskkill` process scan, and both JSON readers pick an interpreter by running it.
- `setup-worktree.sh` reports an env file copied instead of symlinked, `WORKTREE_HOME` defaults to `%LOCALAPPDATA%/wt` on Windows, and the docs qualify `~/.worktrees` and `~/.zshenv` per platform.

## 1.9.0

- `.gitattributes` pins `bin/*.sh` and `bin/*.ps1` to LF.
- `bin/merge-pr.sh` resolves `remove-worktree.sh` as a sibling via `HERE` rather than under `$WORKTREE_HOME`, and its wrong-repo guard recognises both worktree layouts.
- `AGENTS.md` now exists, carrying this repo's conventions out of `.agents/worktree.json`'s `briefConventions` field verbatim, plus two new sections: the frozen helper contract and the `bin/` parity rule.

## 1.8.2

- `setup`'s bootstrap exception is narrowed: a bare worktree is only fatal where the project has an install step, so a zero-dependency repo lands its config through a normal PR.
- This repo gains `.agents/worktree.json`, declaring no `install` and no `envFiles`, with `gate` and `scopedCheck` the same command and no queue.
- There is one gate, `scripts/check.sh`, which CI runs; `.agents/` and `scripts/` are exempt from the version-bump guard, and two stale statements about this repo in `setup` and `orchestrate` are corrected.

## 1.8.1

- The `orchestration-skills`-repo exemption from worktree/PR ceremony is withdrawn: this repo, `market-skills` and `framework-skills` are PR-only, docs and CHANGELOG included, stated as its own hard-rules bullet.

## 1.8.0

- Docs become a slice's responsibility at three seats: `decompose` names the docs each slice falsifies in its `Owns` list, `orchestrate` carries the docs rule as a fifth paste-verbatim brief item, and the implementer's hand-back reports a per-doc verdict.
- The rule that makes it work is to search by the behaviour and never by the vocabulary the change introduces: ask what a reader currently believes, then read the candidate docs rather than grepping them.
- Scoping a doc out has to be recorded as an explicit not-affected-because, which is what lets an implementer overturn it when the diff disagrees.

## 1.7.1

- `decompose`'s three `gh api` write examples use `-F body=@<file>` rather than `-f`, carrying the reason and a verify-after refetch, and CI fails a skill that prescribes `-f` with an `@file` value.
- The gate queue root moves to `~/.gate-queue/<project>/` while the slot stays in the OS temp dir, with the reference stating why.
- A retention invariant bounds `done/` keyed on delivery rather than age, the failing tail is scoped to a red verdict, and the queue layout diagram shows `done/` as `<name>.json.<runnerPid>`.

## 1.6.0

- `draft → ready` means an orchestrator read this diff and is merging it, and `bin/merge-pr.sh` performs the flip one line above `gh pr merge`.
- The gate comments its verdict in both directions and never touches the draft flag, so a PR is gated iff it carries a gate comment.
- Override gate mode keeps who runs the gate and loses who says the diff was read; 1.5.0's delivery rule is revised to *a verdict is delivered exactly when its comment lands*.

## 1.5.1

- The marketplace catalogue moves to [`trinity-ai-labs/claude-plugins`](https://github.com/trinity-ai-labs/claude-plugins), which ships no plugin of its own; the marketplace name is unchanged, so only the `marketplace add` line moves.

## 1.5.0

- A gate verdict is recorded on the ticket — outcome, exit code, failing tail, the gated SHA and whether delivery succeeded — before it is reported, so `done/` is a ledger.
- Drain reconciles before it claims, re-posting decided-but-undelivered verdicts without re-gating, refusing a re-post once the PR's head has moved off the gated SHA, and capping retries.
- `orchestrate` gains the reading for a draft PR with no gate comment as a third state, neither green nor red.

## 1.4.0

- `setup` onboards a polyrepo workspace and treats the workspace manifest as a derived artifact regenerated by running setup at the root rather than something to track.
- Each field is pinned to a tracked source, and inferring a contract from resemblance is forbidden outright.

## 1.3.0

- A cross-repo contract declares its `owner` and `consumers`, and a task that includes the owner automatically includes them; excluding a consumer while the owner is in the task is refused outright.
- `--dry-run` prints the resolved member set without cutting anything.

## 1.2.0

- Polyrepo workspaces: a containing folder of sibling repos declares `.agents/workspace.json`, and `setup-workspace.sh <branch> [repo…]` cuts one worktree per member into `~/.worktrees/<workspace>/<leaf>/<repo>`, with members selectable by name, by `--exclude`, or by a manifest `"default": false`.
- Worktrees for a repo inside a workspace are namespaced under it.
- Fixed: `setup-worktree.sh` created its directory from the old flat path, leaving stray empty dirs when the real destination was elsewhere.

## 1.1.0

- The marketplace carries a second plugin, [`frameworks`](https://github.com/trinity-ai-labs/framework-skills) — the Effect v3 and SolidJS reference skills.
- `orchestrate` and `decompose` name those skills by their namespaced ids (`frameworks:effect-v3`, `frameworks:solid`).

## 1.0.1

- Marketplace install documented as the primary path, with the skills-directory clone demoted to a development convenience.
- `CHANGELOG.md`, plus a CI job that fails when plugin content changes without a version bump.

## 1.0.0

- First release as a Claude Code plugin: four skills — `setup`, `write-issue`, `decompose`, `orchestrate` — namespaced `/pipeline:*`.
- `bin/` on PATH: `setup-worktree.sh`, `merge-pr.sh` and `remove-worktree.sh` are bare commands while the plugin is enabled, replacing the old `install.sh` symlink dance.
- Per-project config moves into each repo at `.agents/worktree.json`, declarative rather than sourced bash, with tiering from no flow at all through worktrees plus a single check to the full gate-and-queue.

