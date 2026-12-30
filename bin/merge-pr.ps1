#!/usr/bin/env pwsh
# Merge a reviewed PR and clean up - the atomic close-out of the worktree flow.
#
#   merge-pr.ps1 [--no-sync] <pr-number>
#
# The PowerShell sibling of merge-pr.sh, for a native Windows session with no bash
# at all: no WSL and no Git for Windows, where Claude Code hands the agent the
# PowerShell tool and the .sh helper is not runnable. Same argument, the same
# WORKTREE_HOME / REPO / MERGE_PR_FORCE environment variables, and the same exit
# codes, because the pair is ONE CLI contract implemented twice; scripts/check.sh
# compares the usage lines and the consumed env-var sets on every run. Everything
# it compares is SURFACE SHAPE, and semantics are out of its reach: both ports can
# pass every check it makes and still behave differently on the same input. What
# holds the pair together is the frozen contract in AGENTS.md and the review of
# every change to it; the check catches the drift that shows on the surface.
#
# ASCII only, no exceptions - see the note in setup-worktree.ps1 for why.
#
# Run it from ANYWHERE inside the target repo (or set REPO=). It performs the whole
# "Merge & cleanup" sequence as ONE command, in the one correct order, so no
# load-bearing step can be dropped:
#
#   1. Resolve the MAIN checkout + the PR's base (integration) and head branch,
#      and decide which merge MODE this one boundary gets (see below).
#   2. Check the PR's mergeability and its CI checks, BEFORE anything irreversible
#      happens - the two steps that follow cannot be undone by a later failure, and
#      the step that actually fails is the last one. A conflicting PR, or one with
#      a failing or pending check, stops here with the worktree intact and the PR
#      still a draft. Where marking this draft ready starts CI - a workflow at its
#      head names `ready_for_review` - it is marked ready HERE instead, and the
#      merge waits on the checks that flip starts; a red one puts the draft flag
#      back and stops, the worktree still intact.
#   3. Remove the head branch's worktree - git refuses to delete a branch that's
#      still checked out in a worktree, so `gh pr merge --delete-branch` would
#      error on the local-branch step if the worktree still existed. Done via
#      remove-worktree.ps1, which kills processes rooted in the tree first.
#   4. Mark the PR ready - the dispatcher's review approval, unless step 2 already
#      did - and immediately `gh pr merge` it, deleting both the local and remote branch. The call is
#      bounded at 120 seconds, and when it times out or fails the PR's own state
#      decides: MERGED carries on (deleting any branch the call left behind), and
#      anything else puts the draft flag back before it exits.
#   5. Sync the local copy of the PR's base branch to the just-merged tip - in the
#      main checkout, in whatever linked worktree is standing on it, or by ref.
#   6. On the squash path ONLY: verify the merged tree against the epic tip that
#      was gated, and delete the branch once it matches.
#   7. Verify the main checkout is still standing where it was when the run began.
#
# The merge mode. Every merge here is a real merge commit, with exactly ONE
# exception a project may opt into: the epic buffer branch collapsing back into
# the integration branch it was cut from. That branch is scaffolding - it exists
# for one arc and is deleted at its end - so on a long-lived release branch a
# project may prefer one commit per arc to N slice merges plus a merge commit.
# It is declared up front in <repo>/.agents/worktree.json (or overridden in this
# clone's gitignored .agents/worktree.overrides.json), never decided here:
#
#   { "epicMerge": "merge" }   // "merge" (the default) | "squash"
#
# Absent, unreadable, or anything but the exact string "squash" means "merge", so
# a typo cannot silently squash and no existing project changes behaviour. There
# is deliberately no argument, no environment variable and no flag for this: the
# helper CLI contract is frozen (AGENTS.md), and a per-merge switch is exactly the
# close-out-time history decision the config exists to prevent.
#
# Even under "squash" the boundary is one merge and one only, and TWO conditions
# have to hold for it. A slice -> epic merge stays a real merge commit with no
# opt-out (those merge commits are the epic's review record, and the integration
# gate's `^2` check reads their second parent), and single-slice work cuts no epic
# branch, so it has no buffer to collapse. What separates them is a RELATIONSHIP,
# never a branch name - no prefix is ever the key for anything in this flow - and
# the relationship IS the definition of an epic branch: it is the branch an epic's
# slices PR'd into. `gh pr list --base <head> --state merged` answers exactly that,
# and a slice branch and a single-slice branch both answer zero.
#
# That question alone would reach one merge it must never reach, because the branch
# work LANDS ON answers it too - every slice of every arc PR'd into it, so a
# long-lived `release/x.y.z` counts in the dozens. Under "squash" a
# `release/0.4.0 -> dev` close-out would therefore collapse the entire release
# branch, irreversibly, with the tree comparison passing and every signal reading
# clean. So the squash additionally requires that this head is NOT the branch work
# lands on, which is a question about the branch's LEVEL - and answering it needs
# one fact no repository carries: which branch that is.
#
#   { "integrationBranch": "main" }
#
# Declared, it settles directly: an epic branch sits ABOVE the integration branch, so
# a head that IS the integration branch is never a buffer to collapse. Nothing here
# is inferred from the repository's DEFAULT branch, which is a DIFFERENT fact - the
# two coincide in some projects and not in others, and reading either off the other
# is wrong in whichever direction it is tried.
#
# UNDECLARED, this helper falls back to what it did before: the PR's base is not the
# repository's default branch. That test stands in for the real question and holds
# only where the integration branch is not also the default branch, so undeclared it
# declines the genuine epic boundary in a project whose work lands on its default
# branch. Declaring the branch is what makes the option reachable there; the fallback
# exists so that upgrading changes no behaviour until a project does.
#
# Every way either question can fail to produce a usable answer - a network error,
# an empty response, a gh failure, a count of zero, a default branch that could not
# be determined, a declared model naming a branch this repo does not have, more than
# one live release branch - falls back to a real merge commit. A missed squash is
# cosmetic; a wrong squash is unrecoverable history.
#
# Before any of that it REFUSES to run when the copy being executed, or the directory
# it is being run from, sits inside the worktree step 3 tears down: that teardown
# kills every process rooted in the tree, and this process would be one of them. The
# guard below says why it refuses rather than re-execing from somewhere safe.
#
# Step 5 is the whole reason this helper exists. `gh pr merge` advances the branch
# on the REMOTE; the local base branch in the main checkout does NOT move. Syncing
# it is a manual step with NO forcing feedback - every visible signal (Merged,
# branch deleted, PR closed) says "done", so it is the step that gets silently
# skipped, and the miss only surfaces later when the NEXT worktree is cut from a
# stale HEAD. This helper anchors every git call to the MAIN checkout with
# `git -C $Main`, independent of cwd, and only ever moves the branch FORWARD (the
# main checkout never carries direct commits, so a non-ff means something is wrong
# and should surface loudly, not merge-commit past).
#
# The main checkout is the one piece of global mutable state in a flow that is
# otherwise isolated per worktree, and several sessions share it - so step 5 never
# switches it. A base branch that is not the checked-out one is advanced where it
# already lives: inside the linked worktree standing on it, or as a bare REF
# (`fetch` + `branch -f`) when none is. Step 7 then confirms nothing else moved the
# checkout meanwhile.
#
# Idempotent: if the PR is already merged, it skips the merge and still runs the
# worktree teardown + local sync, so a re-run finishes a half-done close-out.
#
# --no-sync runs every check and every step above except step 5's move: `origin` is
# still fetched and still has to carry the merge commit, but no local copy of the
# base branch is advanced, wherever it is checked out. It is for the one state the
# default cannot serve - another session owns the moves of the checkout standing on
# the base, and a fast-forward there would change files under it. So step 7 reports a
# checkout that moved instead of failing on it, and the done line says how far behind
# the base was left, since nothing else will.

# The analogue of `set -e`, and it covers CMDLET failures only. Whether a native
# command's non-zero exit ALSO raises a terminating error is a separate switch, so
# this script sets both rather than inheriting either. Windows PowerShell 5.1 has
# no such switch; 7.4 added one, off by default today, and a caller's session or
# profile can turn it on - a preference variable is inherited by every script the
# session runs. These helpers spend non-zero exits as questions rather than as
# failures, so with it on a probing git / gh call throws before the $LASTEXITCODE
# check below ever reads it. Pinning it off is also what keeps this comment true:
# one that asserts today's default as a guarantee goes stale silently when the
# default moves, with nothing at the code it describes to show that it has.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

$Here = $PSScriptRoot
$ConfigRel = '.agents/worktree.json'
$OverridesRel = '.agents/worktree.overrides.json'

function Write-Stderr {
    param([Parameter(Mandatory = $true)] [string] $Message)
    [Console]::Error.WriteLine($Message)
}

function Exit-WithError {
    param(
        [Parameter(Mandatory = $true)] [string] $Message,
        [int] $Code = 1
    )
    Write-Stderr "merge-pr: error: $Message"
    exit $Code
}

function Get-NormalPath {
    # Git prints Windows paths with forward slashes while Join-Path produces
    # backslashes; the two never compare equal as strings, and the wrong-repo guard
    # below is decided by exactly such a comparison.
    param([string] $Path)
    if (-not $Path) { return '' }
    $p = $Path -replace '\\', '/'
    while ($p.Length -gt 1 -and $p.EndsWith('/') -and -not $p.EndsWith(':/')) {
        $p = $p.Substring(0, $p.Length - 1)
    }
    return $p
}

function Get-RealPath {
    # A directory as the filesystem itself spells it, normalised to forward slashes
    # with no trailing separator. The guard below decides whether two paths are the
    # same tree by comparing them as strings, and one directory has more than one
    # spelling - a link, a relative form, a different case. Two spellings of one
    # directory compare unequal, which makes a guard that silently never fires. A
    # path that does not exist has nothing to resolve and comes back as it went in.
    param([string] $Path)
    if (-not $Path) { return '' }
    $resolved = Resolve-Path -LiteralPath $Path -ErrorAction SilentlyContinue
    if ($resolved) { return (Get-NormalPath $resolved.ProviderPath) }
    return (Get-NormalPath $Path)
}

function Test-PathInside {
    # Is $Candidate the directory $Tree, or inside it? Anchored on the separator,
    # exactly as remove-worktree.ps1 anchors its kill scan, so ".../1322-foo" cannot
    # match ".../1322-foo-retry" - this decides a REFUSAL, and an over-eager match
    # here would block a legitimate close-out rather than merely fail to prevent a
    # bad one. Case-insensitive, because Windows paths are.
    param(
        [Parameter(Mandatory = $true)] [string] $Candidate,
        [Parameter(Mandatory = $true)] [string] $Tree
    )
    if (-not $Candidate -or -not $Tree) { return $false }
    if ($Candidate.Equals($Tree, [StringComparison]::OrdinalIgnoreCase)) { return $true }
    return $Candidate.StartsWith("$Tree/", [StringComparison]::OrdinalIgnoreCase)
}

function Test-OnWindows {
    # $IsWindows only exists from PowerShell 6 on. Windows PowerShell 5.1 is
    # Windows-only by construction, so its absence IS the answer - reading the
    # variable directly under 5.1 would just yield $null and mis-report the host.
    if (Test-Path -LiteralPath 'Variable:IsWindows') { return [bool] (Get-Variable -Name 'IsWindows' -ValueOnly) }
    return $true
}

function Get-WorktreeHomeDefault {
    # The platform default, the last layer Resolve-WorktreeHome falls to. It MUST
    # match the bash sibling byte for byte: on Windows that is %LOCALAPPDATA%\wt
    # rather than ~/.worktrees, because
    # ~/.worktrees/<workspace>/<leaf>/<repo>/node_modules/.pnpm/... routinely runs
    # past MAX_PATH's 260 characters. Disagreeing here is not cosmetic - merge-pr
    # reads this location to decide whether a merged PR still has anything to close
    # out, so a worktree cut in one shell would be invisible to the other and the
    # close-out would refuse with a "wrong repo" error against a perfectly good tree.
    if ((Test-OnWindows) -and $env:LOCALAPPDATA) { return (Join-Path $env:LOCALAPPDATA 'wt') }
    return (Join-Path $HOME '.worktrees')
}

function Get-HomeFileValue {
    # The string `worktreeHome` from one JSON file: '' when the file or the key is
    # absent, $null when the file is there but cannot be read - a home is never
    # guessed past a file that may have set it. The key is matched
    # CASE-SENSITIVELY, as the bash sibling's node / python parse reads it.
    param([Parameter(Mandatory = $true)] [string] $Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return '' }
    try {
        $raw = Get-Content -LiteralPath $Path -Raw
        if (-not $raw -or -not $raw.Trim()) { return $null }
        # A top-level array declares no key, and ConvertFrom-Json would unroll a
        # one-element one into the object inside it.
        if ($raw.TrimStart().StartsWith('[')) { return '' }
        $cfg = $raw | ConvertFrom-Json
    } catch {
        return $null
    }
    if ($null -eq $cfg -or $cfg -is [array]) { return '' }
    foreach ($prop in $cfg.PSObject.Properties) {
        if ($prop.Name -ceq 'worktreeHome') {
            if ($prop.Value -is [string]) { return $prop.Value }
            return ''
        }
    }
    return ''
}

function Resolve-WorktreeHome {
    # The home resolves through layers, identical in every helper and both ports:
    # WORKTREE_HOME -> `worktreeHome` in <main>/.agents/worktree.overrides.json
    # (the gitignored per-clone file) -> `worktreeHome` in ~/.agents/worktree.json
    # (this machine, every repo) -> Get-WorktreeHomeDefault. The committed
    # .agents/worktree.json is never read for it, since a path committed there
    # would follow every clone onto machines that have no such drive. The
    # workspace layout skips the per-repo layer: setup-workspace runs from a root
    # that is no single repo, so the two could never agree on a path if one of
    # them read it. scripts/check.sh asks every copy, and the bash sibling, the
    # same table.
    #
    # Returns "<layer> <home>": the layer that set the home, one space, then the
    # home with a leading ~ expanded against UserHome. The layer is WORKTREE_HOME,
    # .agents/worktree.overrides.json, ~/.agents/worktree.json or default - or
    # "unreadable", followed by the file that could not be read.
    param(
        [string] $EnvValue,
        [string] $Main,
        [string] $Layout,
        [string] $UserHome,
        [string] $Default
    )
    $value = ''
    $layer = ''
    if ($EnvValue) {
        $value = $EnvValue
        $layer = 'WORKTREE_HOME'
    }
    if (-not $layer -and $Layout -ceq 'bare' -and $Main) {
        $file = "$Main/.agents/worktree.overrides.json"
        $value = Get-HomeFileValue -Path $file
        if ($null -eq $value) { return "unreadable $file" }
        if ($value) { $layer = '.agents/worktree.overrides.json' }
    }
    if (-not $layer) {
        $file = "$UserHome/.agents/worktree.json"
        $value = Get-HomeFileValue -Path $file
        if ($null -eq $value) { return "unreadable $file" }
        if ($value) { $layer = '~/.agents/worktree.json' }
    }
    if (-not $layer) { return "default $Default" }
    if ($value -ceq '~') {
        $value = $UserHome
    } elseif ($value.StartsWith('~/')) {
        $value = "$UserHome/" + $value.Substring(2)
    }
    return "$layer $value"
}

function Test-GitSuccess {
    param([Parameter(Mandatory = $true)] [string[]] $GitArgs)
    & git @GitArgs *> $null
    return ($LASTEXITCODE -eq 0)
}

function Get-GitOutput {
    param([Parameter(Mandatory = $true)] [string[]] $GitArgs)
    $out = & git @GitArgs
    if ($LASTEXITCODE -ne 0) {
        Exit-WithError ("git " + ($GitArgs -join ' ') + " failed (exit $LASTEXITCODE)")
    }
    return (($out | Out-String).Trim())
}

function Get-ConfigScalar {
    # One scalar out of the project's own config, or an empty string. An overrides
    # file that exists overlays the config KEY BY KEY - a key it carries replaces the
    # committed value whole, a key it omits falls through - and either file being
    # unreadable makes the whole read "not declared", as below.
    #
    # Deliberately smaller than setup-worktree.ps1's config block: that one reads an
    # array and an env map and has to expand shell syntax in the values, while this
    # needs a single string compared against a literal. ConvertFrom-Json is built in,
    # so unlike the bash sibling there is no interpreter to probe for and no machine
    # on which this reader is simply unavailable.
    #
    # Where setup-worktree.ps1 EXITS on a config it cannot parse, this returns empty
    # and the caller falls back to a real merge commit. That asymmetry is the point
    # rather than leniency, and it comes from what the unreadable config costs each
    # side. There, it yields a worktree with no env symlinks and no install - a
    # broken tree wearing every appearance of a good one - so stopping is the only
    # honest answer. Here it yields precisely today's behaviour, which is what every
    # project that has never heard of this key already gets: the fallback IS the safe
    # state, so an unreadable config costs a cosmetic miss where refusing would break
    # the close-out of every PR over a key most projects never set.
    param(
        [Parameter(Mandatory = $true)] [string] $Path,
        [Parameter(Mandatory = $true)] [string] $Name,
        [string] $Overrides = ''
    )
    try {
        $over = $null
        $base = $null
        # An EMPTY file is unreadable, as JSON.parse and json.load find it on the bash
        # side; ConvertFrom-Json alone would read it as absent.
        foreach ($file in @($Overrides, $Path)) {
            if (-not $file -or -not (Test-Path -LiteralPath $file)) { continue }
            $raw = Get-Content -LiteralPath $file -Raw
            if (-not $raw -or -not $raw.Trim()) { throw "empty: $file" }
            # A top-level array declares no key, and ConvertFrom-Json would unroll a
            # one-element one into the object inside it.
            if ($raw.TrimStart().StartsWith('[')) { continue }
            if ($file -ceq $Overrides) { $over = $raw | ConvertFrom-Json } else { $base = $raw | ConvertFrom-Json }
        }
    } catch {
        return ''
    }
    # The key is matched CASE-SENSITIVELY, which PowerShell does not do on its own:
    # a PSObject property lookup ignores case, so `"EpicMerge"` would be found here
    # and NOT by the bash sibling, whose node / python parse reads the exact key.
    # A pair that disagrees about the same config file is the drift the parity rule
    # exists to prevent, and this one fails in the destructive direction - the whole
    # promise of the key is that a misspelling cannot silently squash. Iterating the
    # properties is also what keeps this safe under Set-StrictMode 2.0, which turns
    # a plain read of an absent property into a throw.
    foreach ($cfg in @($over, $base)) {
        if ($null -eq $cfg) { continue }
        foreach ($prop in $cfg.PSObject.Properties) {
            if ($prop.Name -ceq $Name) {
                if ($prop.Value -is [string]) { return $prop.Value }
                return ''
            }
        }
    }
    return ''
}

function Get-RepoRoot {
    # Resolve the MAIN working tree. The common gitdir's parent is the repo root,
    # whether cwd is the root, a subdir, a monorepo package, or a linked worktree.
    # Returns an empty string when the path is not inside a git repo at all, so the
    # caller prints its own message with the REPO hint rather than leaking git's.
    param([Parameter(Mandatory = $true)] [string] $Path)
    $out = & git -C $Path rev-parse --path-format=absolute --git-common-dir 2>$null
    if ($LASTEXITCODE -ne 0) { return '' }
    $common = Get-NormalPath (($out | Out-String).Trim())
    return (Get-NormalPath (Split-Path -Path $common -Parent))
}

# --no-sync is read wherever it stands, because an argument this helper ignored would
# move the very checkout the caller asked it to leave alone. Anything else that looks
# like an option is refused for the same reason.
$NoSync = $false
$badUsage = $false
$prArgs = @()
foreach ($arg in $args) {
    if ([string]$arg -ceq '--no-sync') { $NoSync = $true }
    elseif (([string]$arg).StartsWith('-')) { $badUsage = $true }
    else { $prArgs += [string]$arg }
}
if ($badUsage -or $prArgs.Count -lt 1) {
    Write-Stderr "usage: merge-pr.ps1 [--no-sync] <pr-number>"
    Write-Stderr "  e.g. merge-pr.ps1 2094"
    Write-Stderr "  run from inside the target repo, or set REPO=/path/to/repo"
    exit 1
}

$Pr = $prArgs[0]
# How to run this again, as every message below that asks for it spells it: a hint
# that dropped the flag would have the re-run move the checkout this one left alone.
$RunAgain = "merge-pr.ps1 $Pr"
if ($NoSync) { $RunAgain = "merge-pr.ps1 --no-sync $Pr" }

$Repo = $env:REPO
if (-not $Repo) { $Repo = (Get-Location).Path }

# Resolved to an EXECUTABLE here, before anything is touched, because step 3 starts
# the merge as a process by path rather than through PowerShell's own command
# lookup - a gh that is only a function, an alias or a script is not something it
# can start, and finding that out after the teardown and the ready flip would leave
# a PR marked ready and unmerged.
$GhCommand = Get-Command -Name 'gh' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $GhCommand) {
    Exit-WithError "gh (GitHub CLI) not found on PATH"
}

# Same logic as setup-worktree.ps1 / remove-worktree.ps1. It is duplicated in each
# helper rather than factored into a shared module on purpose: bin/ is held to the
# parity rule (every .sh has a .ps1 sibling and vice versa), so a bin/common.ps1
# with no bash counterpart would fail the gate, and bin/ is on a user's PATH, where
# a file that is a library rather than a command does not belong.
$Main = Get-RepoRoot -Path $Repo
if (-not $Main) {
    Exit-WithError "not inside a git repo: $Repo`n  run from inside the target repo, or set REPO=/path/to/repo"
}

function Get-IntegrationBranch {
    # Work ends on the INTEGRATION branch: it is what worktrees are cut from, what
    # slice PRs merge into, and what an epic branch collapses back onto. Which branch
    # that is, is the project's own fact and nothing here can derive it - a
    # repository's DEFAULT branch is a different fact that happens to coincide in some
    # projects and not in others, and reading one off the other is wrong in whichever
    # direction it is tried.
    #
    #   { "integrationBranch": "main" }
    #
    # A workspace declares it once for members that share one branch, and that answer
    # wins. ABSENT, nothing keyed on it fires and this helper behaves as it did.
    param(
        [Parameter(Mandatory = $true)] [AllowEmptyString()] [string] $WorkspaceManifest,
        [Parameter(Mandatory = $true)] [string] $ProjectConfig
    )
    $branch = ''
    if ($WorkspaceManifest -and (Test-Path -LiteralPath $WorkspaceManifest)) {
        $branch = Get-ConfigScalar -Path $WorkspaceManifest -Name 'integrationBranch'
    }
    if (-not $branch) {
        # The project config's gitignored sibling overlays it, as everywhere it is read.
        $overrides = Join-Path (Split-Path -Path $ProjectConfig -Parent) 'worktree.overrides.json'
        $branch = Get-ConfigScalar -Path $ProjectConfig -Name 'integrationBranch' -Overrides $overrides
    }
    # A declared branch this repository does not have is a typo or a stale config, and
    # reading it anyway makes the comparison a tautology that says yes to every head.
    # Unverifiable reads as undeclared, the direction this whole path errs in. Applied
    # to BOTH sources: an early return on the workspace value would skip it there, and
    # the bash sibling verifies whichever source answered.
    if ($branch -and -not (Test-GitSuccess @('-C', $Main, 'rev-parse', '--verify', '--quiet', $branch))) { return '' }
    return $branch
}

function Test-SquashBoundary {
    # Is this head a buffer the squash is allowed to collapse? One question, asked of
    # the branch's LEVEL: an epic branch sits ABOVE the integration branch, so the
    # head is never the integration branch itself. With none declared the older test
    # stands, which leaves an undeclared project behaving exactly as it did.
    #
    # `-cne`/`-ceq`, not the case-insensitive forms: git refs are case-SENSITIVE, so a
    # head literally named `Main` in a project whose integration branch is `main` is a
    # different branch, and the insensitive form would call them the same one.
    param(
        [AllowEmptyString()] [string] $IntegrationBranch,
        [AllowEmptyString()] [string] $Head,
        [AllowEmptyString()] [string] $Base,
        [AllowEmptyString()] [string] $DefaultBranch
    )
    if ($IntegrationBranch) { return ($Head -cne $IntegrationBranch) }
    return [bool]($DefaultBranch -and ($Base -cne $DefaultBranch))
}

function Get-CiVerdict {
    # One CI check's verdict: pass, fail or pending, from the bucket `gh pr checks`
    # sorts it into. gh has already folded a check run's status and conclusion and a
    # commit status's state into that bucket, so this only decides what each bucket
    # means for a merge: a skipped check is GitHub's own pass, which keeps path
    # filters and `if:` conditions working. Anything not named as passing or still
    # running is a failure, so a bucket gh adds later refuses the merge rather than
    # waving it through. The bash sibling's ci_verdict answers the same table,
    # scripts/port-cases/ci-verdict.tsv, and the case-SENSITIVE forms match its
    # `case`.
    param([AllowEmptyString()] [string] $Bucket)
    if (@('pass', 'skipping') -ccontains $Bucket) { return 'pass' }
    if ($Bucket -ceq 'pending') { return 'pending' }
    return 'fail'
}

function Test-ReadyTrigger {
    # Does this workflow file start a run when a draft PR is marked ready? It does
    # when `ready_for_review` is among the `types:` of its `pull_request` or
    # `pull_request_target` trigger, in block or flow style. A plain line read
    # rather than a YAML parser, since this repository has no dependencies to parse
    # with: a comment is dropped, a trigger key opens a block that ends at the next
    # line indented no deeper, and `types:` inside it opens a list that ends the
    # same way. The bash sibling's ready_trigger answers the same table,
    # scripts/port-cases/ready-trigger.tsv, and -cmatch is case-SENSITIVE as its
    # `=~` is.
    param([AllowEmptyString()] [string] $Text)
    $q = "[""']"
    $oneLine = "(^|[^A-Za-z0-9_])pull_request(_target)?${q}?[ \t]*:.*types.*ready_for_review"
    $prKey = "^${q}?pull_request(_target)?${q}?[ \t]*:"
    $typesKey = "^${q}?types${q}?[ \t]*:"
    $inPr = $false
    $prIndent = 0
    $inTypes = $false
    $typesIndent = 0
    foreach ($raw in ($Text -split "`n")) {
        $line = $raw -replace "`r$", ''
        $line = $line -replace '[ \t]#.*$', ''
        $content = $line.TrimStart(' ')
        $indent = $line.Length - $content.Length
        $content = $content.TrimEnd(' ', "`t")
        if ($content -eq '' -or $content.StartsWith('#')) { continue }
        if ($inPr -and $indent -le $prIndent) {
            $inPr = $false
            $inTypes = $false
        }
        if ($inTypes -and (($indent -lt $typesIndent) -or ($indent -eq $typesIndent -and -not $content.StartsWith('-')))) {
            $inTypes = $false
        }
        if ($content -cmatch $oneLine) { return $true }
        if ($content -cmatch $prKey) {
            $inPr = $true
            $prIndent = $indent
            $inTypes = $false
        } elseif ($inPr -and $content -cmatch $typesKey) {
            $inTypes = $true
            $typesIndent = $indent
        }
        if ($inTypes -and $content.Contains('ready_for_review')) { return $true }
    }
    return $false
}

function Get-WorkflowName {
    # The name a workflow's checks carry in `gh pr checks`: its top-level `name:`,
    # unquoted, or its path when it declares none, which is what GitHub falls back
    # to. The bash sibling's workflow_name answers the same table,
    # scripts/port-cases/workflow-name.tsv.
    param(
        [AllowEmptyString()] [string] $Path,
        [AllowEmptyString()] [string] $Text
    )
    $value = ''
    foreach ($raw in ($Text -split "`n")) {
        $line = $raw -replace "`r$", ''
        if (-not ($line -cmatch '^name[ \t]*:[ \t]*(.*)$')) { continue }
        $value = $Matches[1]
        if ($value.StartsWith('"')) {
            $value = $value.Substring(1)
            $end = $value.IndexOf('"')
            if ($end -ge 0) { $value = $value.Substring(0, $end) }
        } elseif ($value.StartsWith("'")) {
            $value = $value.Substring(1)
            $end = $value.IndexOf("'")
            if ($end -ge 0) { $value = $value.Substring(0, $end) }
        } elseif ($value.StartsWith('#')) {
            $value = ''
        } else {
            $value = ($value -replace '[ \t]#.*$', '').TrimEnd(' ', "`t")
        }
        break
    }
    if (-not $value) { $value = $Path }
    return $value
}

function Get-JsonValue {
    # Reads a property that may be absent from a ConvertFrom-Json object - a check
    # run has no `state` and a commit status no `status`. A plain $obj.missing is
    # $null by default but THROWS under Set-StrictMode 2.0, which a user's
    # PowerShell profile can switch on globally, so this script cannot assume it is
    # off. The same wrapper as setup-worktree.ps1's.
    param($Object, [Parameter(Mandatory = $true)] [string] $Name)
    if ($null -eq $Object) { return $null }
    $prop = $Object.PSObject.Properties[$Name]
    if ($null -eq $prop) { return $null }
    return $prop.Value
}

function Invoke-InMainCheckout {
    # gh resolves the repo from the current directory, so every gh call has to run
    # from the MAIN checkout - not from wherever the caller happened to stand, which
    # for a dispatcher is usually inside some other repo's worktree entirely, and
    # same-numbered PRs exist in every repo.
    # ArgumentList is how a caller hands a value INTO the block: a scriptblock
    # invoked from here resolves free variables through the scope chain, which
    # reaches script-level state like $Pr but makes a caller's own local an
    # invisible dependency. Passing it as a parameter states the binding instead.
    param(
        [Parameter(Mandatory = $true)] [scriptblock] $Body,
        [object[]] $ArgumentList = @()
    )
    Push-Location -LiteralPath $Main
    try { & $Body @ArgumentList } finally { Pop-Location }
}

function ConvertTo-NativeArgument {
    # One argument, quoted for a process command line under the rules the Windows
    # C runtime reads it back with - which is also how .NET splits
    # ProcessStartInfo.Arguments on Linux and macOS, so one quoting serves both.
    # Anything with whitespace or a quote in it, or nothing at all, is wrapped in
    # quotes; inside, each backslash run directly before a quote is doubled and the
    # quote escaped, and a run at the very end is doubled so it cannot escape the
    # closing quote. A bare replace would leave a title's own `\"` as an even run,
    # which that parser reads as a closing quote.
    param([AllowEmptyString()] [string] $Value)
    if ($Value -and $Value -notmatch '[\s"]') { return $Value }
    $escaped = $Value -replace '(\\*)"', '$1$1\"'
    $escaped = $escaped -replace '(\\+)$', '$1$1'
    return '"' + $escaped + '"'
}

function Get-GitRefOrEmpty {
    # The sha a ref resolves to, or an empty string when the ref does not exist -
    # where Get-GitOutput would exit. The sync loop reads refs that can legitimately
    # be absent for a round (the local base branch, before `branch -f` creates it),
    # and an absent ref there is a "not yet" to retry rather than a failure to die on.
    param([Parameter(Mandatory = $true)] [string] $Ref)
    $out = & git -C $Main rev-parse --verify --quiet $Ref 2>$null
    if ($LASTEXITCODE -ne 0) { return '' }
    return (($out | Out-String).Trim())
}

function Get-WorktreeHoldingBranch {
    # The path of the worktree that has $Branch checked out, or an empty string if
    # no worktree does. `git branch -f` refuses to move a branch that is checked out
    # ANYWHERE, so step 4 has to know before it tries: a base standing in a linked
    # worktree is advanced from inside that tree instead. Answering empty is not a
    # failure - an epic branch whose worktree has been torn down is exactly that
    # case, and the sync falls back to moving the ref.
    param([Parameter(Mandatory = $true)] [string] $Branch)
    $out = & git -C $Main worktree list --porcelain 2>$null
    if ($LASTEXITCODE -ne 0) { return '' }
    $candidate = ''
    foreach ($line in (($out | Out-String) -split "`r?`n")) {
        if ($line.StartsWith('worktree ')) { $candidate = $line.Substring(9).Trim() }
        elseif ($line.Trim() -eq "branch refs/heads/$Branch") { return (Get-NormalPath $candidate) }
    }
    return ''
}

function Get-PrField {
    # A single field, for the values that have to be read at a specific MOMENT
    # rather than with the batch below: `mergeable` because GitHub computes it
    # asynchronously and it is polled until it settles, `isDraft` because it must
    # describe the instant before this run flips it, and `state` because after a
    # merge call that did not return cleanly it is what decides whether step 3
    # succeeded, and `headRefOid` because it is read on both sides of the checks.
    param([Parameter(Mandatory = $true)] [string] $Name)
    return Invoke-InMainCheckout -ArgumentList @($Name) -Body {
        param([string] $Field)
        $value = (& gh pr view $Pr --json $Field -q ".$Field" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -ne 0) { return '' }
        return $value
    }
}

# One gh call for all the fields that can be read together rather than one call per
# field: each invocation is a process spawn plus an API round trip, and reading them
# separately also opens a window in which the PR could change between reads, leaving
# this run acting on a state that never existed all at once. ConvertFrom-Json is
# built in, so parsing the result costs nothing extra. `mergeable` rides along here
# so the mergeability check's FIRST answer is free; only an answer that has not settled yet
# costs a further call.
$prJson = Invoke-InMainCheckout {
    $raw = & gh pr view $Pr --json state,baseRefName,headRefName,headRefOid,mergeCommit,mergeable,title,body
    if ($LASTEXITCODE -ne 0) { return $null }
    return (($raw | Out-String).Trim())
}
if (-not $prJson) {
    Exit-WithError "could not read PR #$Pr (is the number right? is gh authed?)"
}
# $PrView, not $pr: PowerShell variable names are case-INSENSITIVE, so a $pr here
# would BE $Pr, the PR number read from the arguments - silently replacing it with
# this object, after which every later `gh pr ready` / `gh pr merge` / message
# receives the object's ToString() in place of the number.
try {
    $PrView = $prJson | ConvertFrom-Json
} catch {
    Exit-WithError "gh returned something that is not JSON for PR #${Pr}: $($_.Exception.Message)"
}

$State = [string]$PrView.state
$BaseBranch = [string]$PrView.baseRefName
$HeadBranch = [string]$PrView.headRefName
# Absent until the PR is actually merged; the sync loop below falls back to plain
# ref equality when it is empty.
$MergeOid = ''
if ($PrView.mergeCommit) { $MergeOid = [string]$PrView.mergeCommit.oid }
if (-not $BaseBranch) { Exit-WithError "PR #$Pr has no base branch" }

Write-Output "merge-pr: PR #$Pr  state=$State  base=$BaseBranch  head=$HeadBranch  main=$Main"

# A retired key is worse than an absent one: the project stated an intent and this
# version silently does not read it. Said HERE rather than left to a changelog,
# because the only reader who needs it is the one whose config has it, at the moment
# the merge is about to behave differently from what they declared.

# Where the main checkout stands BEFORE this run touches anything. Step 6 checks it
# is still here at the end: nothing in this helper switches the checkout, so any
# movement came from another session, and step 4's verification cannot see it -
# that check proves the BASE reached the merged tip and has no opinion about a
# DIFFERENT branch having moved instead, which is the half that corrupts.
# `--abbrev-ref HEAD` prints the literal "HEAD" on a detached checkout, which
# compares as its own value and needs no special case.
$StartBranch = Get-GitOutput @('-C', $Main, 'rev-parse', '--abbrev-ref', 'HEAD')
$StartHead = Get-GitOutput @('-C', $Main, 'rev-parse', 'HEAD')

function Assert-CheckoutUnmoved {
    # Stop the run if the main checkout is no longer on the branch it started on.
    # Called before every advance in step 4 as well as over the finished run in step
    # 6, because the on-base decision that picks step 4's path is made once and then
    # used across a retry loop - and on that path `merge --ff-only` names no branch,
    # so it moves WHATEVER is checked out at the moment it runs. A switch landing in
    # between would fast-forward another session's branch toward this PR's base,
    # which is the corruption this helper exists to prevent rather than to relocate.
    $now = Get-GitOutput @('-C', $Main, 'rev-parse', '--abbrev-ref', 'HEAD')
    if ($now -ne $StartBranch) {
        Exit-WithError "the main checkout $Main was on '$StartBranch' when this run started and is on '$now' now - this helper never switches it, so another process moved it mid-run. PR #$Pr IS merged, but the local sync of '$BaseBranch' may be incomplete: check where '$StartBranch' and '$now' point before cutting any worktree off either."
    }
}

# --- 0. Wrong-repo guard ---------------------------------------------------------
# The repo is resolved from cwd/REPO, so a shell sitting in a DIFFERENT repo's
# checkout makes every step below operate on that repo - same-numbered PRs exist
# everywhere, so the gh calls above still "succeed" and nothing else would catch
# it. Verify PR #$Pr actually belongs to this working set before touching anything.
$Leaf = $HeadBranch.Substring($HeadBranch.LastIndexOf('/') + 1)
$Project = Split-Path -Path $Main -Leaf
# A workspace member's worktree lives at $WORKTREE_HOME/<workspace>/<slug>/<project>,
# not the bare $WORKTREE_HOME/<project>/<slug> layout used outside a workspace - so
# the existence check below must accept either, or it misfires "wrong repo" for
# every workspace member even when its worktree is exactly where setup-worktree put it.
$WorkspaceRoot = Get-NormalPath (Split-Path -Path $Main -Parent)

$retiredIn = ''
if (Get-ConfigScalar -Path (Join-Path $WorkspaceRoot '.agents/workspace.json') -Name 'branchingModel') {
    $retiredIn = '.agents/workspace.json'
} elseif (Get-ConfigScalar -Path "$Main/$ConfigRel" -Name 'branchingModel' -Overrides "$Main/$OverridesRel") {
    $retiredIn = $ConfigRel
}
if ($retiredIn) {
    Write-Stderr "merge-pr: note: $retiredIn declares 'branchingModel', which this version no longer reads."
    Write-Stderr "  Declare 'integrationBranch' instead - the branch this project's work lands on."
}
# Each layout resolves its own home, as setup-worktree does: the workspace layout
# skips this repo's overrides file, so the two can be different drives.
function Get-HomeFor {
    param([Parameter(Mandatory = $true)] [string] $Layout)
    $line = Resolve-WorktreeHome $env:WORKTREE_HOME $Main $Layout $HOME (Get-WorktreeHomeDefault)
    $path = $line.Substring($line.IndexOf(' ') + 1)
    if ($line.Substring(0, $line.IndexOf(' ')) -ceq 'unreadable') {
        Exit-WithError "could not read $path, which may set worktreeHome - fix or remove it; no home is guessed past it, and nothing has been touched."
    }
    return (Get-NormalPath $path)
}
$BareHome = Get-HomeFor -Layout 'bare'
$WorkspaceWt = ''
if (Test-Path -LiteralPath (Join-Path $WorkspaceRoot '.agents/workspace.json')) {
    $WorkspaceWt = "$(Get-HomeFor -Layout 'workspace')/$(Split-Path -Path $WorkspaceRoot -Leaf)/$Leaf/$Project"
}
if ($State -eq 'MERGED') {
    # Idempotent-rerun case: finishing a half-done close-out implies SOME local
    # residue - a worktree in either layout, or the local head branch. Neither
    # existing means there is nothing to close out here: almost certainly the
    # wrong repo.
    $plainWt = "$BareHome/$Project/$Leaf"
    $hasPlain = Test-Path -LiteralPath $plainWt
    $hasWorkspace = $WorkspaceWt -and (Test-Path -LiteralPath $WorkspaceWt)
    $hasBranch = Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/heads/$HeadBranch")
    if (-not $hasPlain -and -not $hasWorkspace -and -not $hasBranch -and $env:MERGE_PR_FORCE -ne '1') {
        $where = $plainWt
        if ($WorkspaceWt) { $where = "$plainWt or $WorkspaceWt" }
        Exit-WithError "PR #$Pr is already MERGED and neither a worktree ($where) nor a local branch '$HeadBranch' exists in $Main - nothing to close out here. WRONG REPO? cd into the intended repo and re-run (or MERGE_PR_FORCE=1 to run teardown+sync here anyway)."
    }
} else {
    $known = Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/heads/$HeadBranch")
    if (-not $known) {
        $known = Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/remotes/origin/$HeadBranch")
    }
    if (-not $known) {
        if (Test-GitSuccess @('-C', $Main, 'fetch', '--prune', 'origin')) {
            $known = Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/remotes/origin/$HeadBranch")
        }
    }
    if (-not $known) {
        Exit-WithError "PR #$Pr's head branch '$HeadBranch' is unknown in $Main (not local, not on origin) - WRONG REPO? The repo is resolved from cwd/REPO; cd into the intended repo and re-run."
    }
}

# --- Self-teardown guard ---------------------------------------------------------
# Step 2 hands the head branch's worktree to remove-worktree.ps1, which kills every
# process rooted in that tree BEFORE removing it. This process is rooted there
# whenever merge-pr is running out of, or standing in, the very tree it is about to
# delete: by its script path, when the copy being executed is the one inside the
# worktree, and by its cwd, when the caller merely happens to be standing there.
# Both are fatal, in different ways per platform. Where the scan matches, the run is
# killed in the middle of the teardown and what it leaves is the worst shape a
# failure takes - the worktree gone, the PR NOT merged, and a transcript whose last
# lines are a teardown reporting success. Where it does not, Windows refuses to
# delete a directory a process is standing in or has a file open under, and the
# teardown fails on a locked file instead. The pair is ONE contract implemented
# twice, so the same command refuses in both shells rather than failing differently.
#
# Refusing rather than re-execing a copy from somewhere safe: WHICH copy that would
# be is a guess - the installed one may be a different version, or absent entirely
# on the machine of someone whose checkout IS this repo - and silently running code
# the caller did not name is a poor trade on the one helper whose whole job is to be
# the final step.
#
# Two forms of one answer, and they are not interchangeable. $HeadWt keeps the path
# exactly as git printed it, because that is what step 2 HANDS to
# remove-worktree.ps1 - git matches its registry against what it recorded, and a
# resolved spelling of the same directory is a different string. $DoomedWt is the
# resolved form, because the guards below decide whether two paths are the same tree
# by comparing them, and one directory has more than one spelling.
#
# Step 2 reuses this value rather than asking again, and that is a correctness
# requirement rather than thrift: the guards below refuse the run when THIS process
# is rooted in the tree about to be torn down, so a second Get-WorktreeHoldingBranch
# there could answer differently and the teardown would then be about a tree the
# guards never examined.
$HeadWt = Get-WorktreeHoldingBranch $HeadBranch
# A registration whose directory was deleted by hand still lists here. Handing that
# path over would send remove-worktree.ps1 down its absolute-path branch, where a
# missing directory it cannot resolve a repo from means it skips the prune that is
# the only thing left to do - so drop back to the branch name, which reaches it.
if ($HeadWt -and -not (Test-Path -LiteralPath $HeadWt)) { $HeadWt = '' }
$DoomedWt = ''
if ($HeadWt) { $DoomedWt = Get-RealPath $HeadWt }
# The MAIN checkout is never what step 2 removes - a head branch that happens to be
# checked out there is not a tree this run will delete, and refusing on it would
# block a close-out launched from the one directory that is always safe. Blanking
# $HeadWt with it is what keeps that true now that step 2 takes this path directly:
# the one path this run must never hand to a teardown is the main checkout's.
if ($DoomedWt -and $DoomedWt.Equals((Get-RealPath $Main), [StringComparison]::OrdinalIgnoreCase)) {
    $DoomedWt = ''
    $HeadWt = ''
}
if ($DoomedWt) {
    if (Test-PathInside -Candidate (Get-RealPath $Here) -Tree $DoomedWt) {
        Exit-WithError @"
this copy of merge-pr.ps1 lives at $Here/merge-pr.ps1, INSIDE the worktree this close-out has to tear down ($DoomedWt) - REFUSED, and nothing has been touched: the worktree is intact and PR #$Pr is untouched.
  The teardown kills every process rooted in that tree, and this one is rooted there: the run would die mid-teardown, leaving the tree removed and the PR unmerged while the teardown printed a clean finish.
  Run a copy that lives OUTSIDE that tree - bare off PATH is the installed one:
    cd $Main
    $RunAgain
"@
    }
    if (Test-PathInside -Candidate (Get-RealPath (Get-Location).Path) -Tree $DoomedWt) {
        Exit-WithError @"
this run's working directory ($((Get-Location).Path)) is INSIDE the worktree this close-out has to tear down ($DoomedWt) - REFUSED, and nothing has been touched: the worktree is intact and PR #$Pr is untouched.
  The teardown kills every process whose cwd is rooted in that tree, and this one's is: the run would die mid-teardown, leaving the tree removed and the PR unmerged while the teardown printed a clean finish.
  Re-run from outside that tree - the helper resolves the repo from cwd, so stand in the main checkout:
    cd $Main
    $RunAgain
"@
    }
}

# --- Merge mode ------------------------------------------------------------------
# Three questions, all answered before anything irreversible happens, and ALL have
# to say yes for the squash path to be reachable. The order is a short-circuit: the
# config is a local file read, so a project that has not opted in never spends a
# gh call at all and behaves exactly as it does today.
#
#   1. Did the PROJECT declare it? Only the exact string "squash" counts. Absent,
#      unreadable, misspelled, or any other value is "merge".
#   2. Is this a boundary the squash is allowed to reach? The standing constraint
#      is that the squashes are for an epic buffer collapsing into an
#      integration/release branch - never for a release branch merging back into
#      `main` or `dev`. The default branch is what tells those apart, so a base
#      that IS the default branch never squashes. That is deliberately wider than
#      the release-branch case it was added for: in a project whose integration
#      branch is itself the default branch, the genuine `epic -> main` boundary is
#      skipped too, and "squash" correctly does nothing. Such a project was already
#      told to leave the setting at its default; this makes that automatic. The
#      alternative - telling an integration branch from an epic branch when both
#      merge into `main` - has no answer but a branch-name prefix, and no prefix is
#      ever the key for anything in this flow.
#   3. Is this the epic boundary? An epic branch is the branch an epic's slices
#      PR'd into, so asking GitHub how many merged PRs targeted the HEAD branch IS
#      the definition rather than a proxy for it. A slice branch and a single-slice
#      branch both answer 0, which is what keeps those two merges real without
#      needing a rule of their own.
#
# Every way questions 2 and 3 can fail to produce a usable answer - gh missing,
# unauthenticated, offline, rate-limited, a default branch that came back empty or
# unresolvable, a branch nobody PR'd into, a reply that is not a number - lands on
# "merge". The asymmetry is the whole design: a missed squash leaves a readable
# history that merely has more commits in it, while a wrong squash flattens an
# arc's commits off the integration branch irreversibly.
#
# The epic tip is captured HERE, before the merge, because the squash close-out
# below needs the commit that was gated in order to check what actually landed -
# and after the squash the PR no longer points at a branch that exists. Failing to
# capture it therefore falls back to "merge" as well: without that commit the
# squash path has no substitute for the ancestry check it breaks, and a squash
# whose result cannot be verified is exactly the unrecoverable case above.
#
# The PR's title and body are captured with it, in the batch read above, and for
# the same reason: they ARE the squash commit's message, passed to `gh pr merge`
# explicitly. Left out, GitHub takes the message from the repository's squash
# settings, which this flow neither declares nor reads - and GitHub's default for
# the body concatenates every commit on the branch, trailers included, into the one
# commit that survives. A PR with no title falls back to "merge" like the tip: a
# squash whose message is whatever a remote setting says is the defect being
# removed.
$MergeMode = 'merge'
$EpicTip = ''
$SquashTitle = ''
$SquashBody = ''
# `-ceq`, not `-eq`: PowerShell's default string comparison ignores case, so `-eq`
# would accept "Squash" and "SQUASH" where the bash sibling's `=` accepts neither.
# Observed on this very pair before the fix - the .ps1 squashed a config the .sh
# merged, from the same file. Only the exact string counts, on both sides.
if ($HeadBranch -and (Get-ConfigScalar -Path "$Main/$ConfigRel" -Name 'epicMerge' -Overrides "$Main/$OverridesRel") -ceq 'squash') {
    $integrationBranch = Get-IntegrationBranch -WorkspaceManifest (Join-Path $WorkspaceRoot '.agents/workspace.json') -ProjectConfig "$Main/$ConfigRel"

    # The repository's DEFAULT branch is only consulted where no integration branch is
    # declared - it is the fallback's question, and asking it otherwise spends a gh
    # call on an answer nothing reads. gh (2.92) renders a null field as an empty line,
    # which is also what a failed call and a repository with no default branch produce,
    # while a raw `jq -r` prints the literal "null"; both are normalised to empty so a
    # single truthiness test covers them, and a branch genuinely named `null` is
    # normalised with them. On an answer that ambiguous, merge is the direction
    # everything on this path errs in.
    $defaultBranch = ''
    if (-not $integrationBranch) {
        $defaultBranch = Invoke-InMainCheckout -Body {
            $value = (& gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name' 2>$null | Out-String).Trim()
            if ($LASTEXITCODE -ne 0) { return '' }
            return $value
        }
        if ($defaultBranch -ceq 'null') { $defaultBranch = '' }
    }

    $boundaryOk = Test-SquashBoundary -IntegrationBranch $integrationBranch -Head $HeadBranch -Base $BaseBranch -DefaultBranch $defaultBranch
    if (-not $boundaryOk -and $integrationBranch) {
        Write-Output "merge-pr: '$HeadBranch' IS this project's integration branch - a branch work lands on never collapses into one commit. Merging with a real merge commit."
    }

    if ($boundaryOk) {
        $slicePrs = Invoke-InMainCheckout -ArgumentList @($HeadBranch) -Body {
            param([string] $Base)
            $value = (& gh pr list --base $Base --state merged --json number --jq 'length' 2>$null | Out-String).Trim()
            if ($LASTEXITCODE -ne 0) { return '' }
            return $value
        }
        if ($slicePrs -match '^[0-9]+$' -and [int] $slicePrs -gt 0) {
            # Read the same way as the mergeCommit field above: the batch requested
            # it, so the property exists on the object whether or not it carries a
            # value.
            $tip = ''
            if ($PrView.headRefOid) { $tip = [string]$PrView.headRefOid }
            $title = ''
            if ($PrView.title) { $title = [string]$PrView.title }
            if ($tip -and $title) {
                $MergeMode = 'squash'
                $EpicTip = $tip
                $SquashTitle = $title
                if ($PrView.body) { $SquashBody = [string]$PrView.body }
                Write-Output "merge-pr: '$HeadBranch' is an epic branch ($slicePrs merged slice PR(s) targeted it) and this project declares epicMerge=squash - it collapses into one commit on '$BaseBranch'."
            }
        }
    }
}

# Under --no-sync the main checkout must not move, and the merge call itself would move
# it in one case: `gh pr merge --delete-branch` run from a checkout standing on the
# head branch switches that checkout to the base and pulls before it deletes. The
# squash path passes no --delete-branch, so it cannot.
if ($NoSync -and $State -ne 'MERGED' -and $MergeMode -eq 'merge' -and $StartBranch -ceq $HeadBranch) {
    Exit-WithError "the main checkout $Main is standing on '$HeadBranch', the branch this merge deletes, so deleting it would switch that checkout to '$BaseBranch' and pull - which --no-sync promises not to do. Nothing has been touched: the PR is as it was. Have whoever owns that checkout move it off '$HeadBranch', then re-run: $RunAgain"
}

# --- 1. Mergeability check -------------------------------------------------------
# Everything past this point is irreversible, and the step that can actually fail -
# the merge - is the last one. A PR whose base moved under it fails there with
# "Pull Request has merge conflicts", by which point the worktree teardown has
# already removed the only tree the conflict could be resolved in and the review
# flag has already been flipped. So ask GitHub whether the merge is possible while
# nothing has been touched yet, and stop clean if it is not.
#
# `mergeable` is computed asynchronously: GitHub answers UNKNOWN while its test
# merge is still running, which is the ordinary answer for a PR pushed seconds ago.
# UNKNOWN means "not yet known" - neither CONFLICTING nor fine - so it is polled a
# few times and then FALLS THROUGH rather than blocking. Hard-failing on UNKNOWN
# would make this helper flaky on exactly the PRs that just arrived, and the merge
# in step 3 is a truthful authority for the case the poll could not resolve.
if ($State -ne 'MERGED') {
    # CONFLICTING is provisional in exactly the same window as UNKNOWN, so it gets
    # the same treatment: confirmed across two consecutive reads before it is acted
    # on. Trusting the first one sends the caller to resolve a conflict that does
    # not exist - which costs a merge commit nobody needed, and teaches them that
    # this message does not mean what it says, on the one message that is the only
    # warning when the conflict IS real. An unconfirmed CONFLICTING falls through
    # like an unresolved UNKNOWN: step 3's merge is the truthful authority for both.
    $Mergeable = [string]$PrView.mergeable
    $ConflictReads = 0
    foreach ($attempt in 1..4) {
        if ($Mergeable -eq 'MERGEABLE') { break }
        if ($Mergeable -eq 'CONFLICTING') {
            $ConflictReads++
            if ($ConflictReads -ge 2) { break }
            Write-Output "merge-pr: GitHub reports CONFLICTING (read 1 of 2) - confirming, since a PR pushed seconds ago can answer from a test merge that has not finished ..."
        } else {
            $ConflictReads = 0
            Write-Output "merge-pr: mergeability not computed yet (attempt $attempt/4) - waiting ..."
        }
        Start-Sleep -Seconds 2
        $Mergeable = Get-PrField 'mergeable'
    }
    if ($Mergeable -eq 'CONFLICTING' -and $ConflictReads -ge 2) {
        # Name the worktree the caller has to resolve it in - setup-worktree.ps1 puts
        # it at one of exactly two paths, decided by whether this repo sits in a
        # workspace.
        $ConflictWt = "$BareHome/$Project/$Leaf"
        if ($WorkspaceWt) { $ConflictWt = $WorkspaceWt }
        Exit-WithError @"
PR #$Pr conflicts with '$BaseBranch' - nothing has been touched: the worktree is intact and the PR is still a draft.
  Resolve it in the branch's own worktree, by merging the base IN (never rebase - these branches are never rewritten):
    cd $ConflictWt
    git fetch origin && git merge origin/$BaseBranch
    <resolve, commit, push>
  If that worktree is gone, re-attach one first: setup-worktree.ps1 --existing $HeadBranch
  Then re-gate the PR and re-run: $RunAgain
"@
    }
}

# --- 1b. CI check -----------------------------------------------------------------
# A red CI blocks the merge just as a red gate verdict does, so every check on the
# head is read here, while nothing has been touched: a failing one refuses, and so
# does a pending one, since its answer is not in yet. A pending check is NOT waited
# on here - the caller re-runs once it settles - because a timed wait would hold a
# close-out for as long as the slowest job runs; the one wait is on CI this run's
# own ready flip starts (step 1c). Every check counts, not only the
# required ones: a repository with no branch protection requires none, and that
# test would pass it red. A PR with no checks at all passes, which is what a
# project that runs no CI needs - and so does one read in the seconds after a push,
# before GitHub registers its check suites; the gate that runs between that push
# and this merge is what keeps the window shut.
#
# The head SHA is read on both sides of the checks, and the merge below passes it
# as --match-head-commit, so the commit whose checks were read is the commit that
# merges: a push landing in between makes GitHub refuse the merge rather than
# merge a head nobody read the checks of.
#
# The checks are read through `gh pr checks`, never the raw rollup: the rollup can
# list one check several times on one commit, once per run, so a failure followed
# by a passing re-run would still refuse, while gh keeps only the latest run of each
# check (by name, workflow and event) and sorts it into a bucket. gh answers a PR
# with no checks at all with an error rather than an empty list, and that one
# error is read as the empty list it means.
$script:CheckRows = @()
function Get-PrCheck {
    # Fills $script:CheckRows with the PR's checks; $false if gh could not answer.
    # Its stderr is captured beside stdout with errors as data, the same way the
    # sync's fast-forward reads git's, since whether a redirected native stderr is
    # data or a terminating error under 'Stop' has moved between versions.
    $script:CheckRows = @()
    $answer = Invoke-InMainCheckout {
        $ErrorActionPreference = 'Continue'
        $all = @(& gh pr checks $Pr --json 'name,bucket,link,workflow,event' 2>&1)
        $code = $LASTEXITCODE
        $out = ($all | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] } | Out-String).Trim()
        $err = ($all | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] } | Out-String)
        return @{ Code = $code; Out = $out; Err = $err }
    }
    if ($answer.Code -ne 0) { return ($answer.Err -match 'no checks reported') }
    try {
        $parsed = $answer.Out | ConvertFrom-Json
    } catch {
        return $false
    }
    if ($null -ne $parsed) { $script:CheckRows = @($parsed) }
    return $true
}

function Get-FieldOrDash {
    # One field of a check, or '-' where it has none, as the bash sibling prints it.
    param($Check, [Parameter(Mandatory = $true)] [string] $Name)
    $value = [string](Get-JsonValue $Check $Name)
    if (-not $value) { return '-' }
    return $value
}

$script:CiBad = ''
$script:CiPending = $false
function Get-CiNotGreen {
    # The checks in $script:CheckRows that are not green, as the "`n    <verdict>:
    # <check> ..." lines a refusal lists, in $script:CiBad; $script:CiPending says
    # whether any of them is pending.
    $script:CiBad = ''
    $script:CiPending = $false
    foreach ($check in $script:CheckRows) {
        $answer = Get-CiVerdict ([string](Get-JsonValue $check 'bucket'))
        if ($answer -eq 'pending') { $script:CiPending = $true }
        if ($answer -ne 'pass') {
            $script:CiBad += "`n    ${answer}: $(Get-FieldOrDash $check 'name') ($(Get-FieldOrDash $check 'workflow'), $(Get-FieldOrDash $check 'event')) - $(Get-FieldOrDash $check 'link')"
        }
    }
}

$HeadOid = ''
$PreFlipRows = @()
if ($State -ne 'MERGED') {
    $HeadOid = Get-PrField 'headRefOid'
    if (-not $HeadOid) {
        Exit-WithError "GitHub returned no head commit for PR #$Pr - nothing has been touched: the worktree is intact and the PR is still a draft."
    }
    if ($MergeMode -eq 'squash' -and $HeadOid -cne $EpicTip) {
        Exit-WithError "PR #$Pr's head moved from $EpicTip to $HeadOid during this run - nothing has been touched: the worktree is intact and the PR is still a draft. Re-gate the new head and re-run: $RunAgain"
    }
    if (-not (Get-PrCheck)) {
        Exit-WithError "could not read the CI checks on PR #$Pr - nothing has been touched: the worktree is intact and the PR is still a draft. Re-run $RunAgain once gh can reach GitHub."
    }
    # The head is read again AFTER its checks, since gh reads the checks of whatever
    # the head is at that moment: a push landing between the two reads would have
    # this run judge one commit's checks and pin the merge to another.
    $headNow = Get-PrField 'headRefOid'
    if ($headNow -cne $HeadOid) {
        if (-not $headNow) { $headNow = '<unreadable>' }
        Exit-WithError "PR #$Pr's head moved from $HeadOid to $headNow while its checks were read - nothing has been touched: the worktree is intact and the PR is still a draft. Re-gate the new head and re-run: $RunAgain"
    }
    Get-CiNotGreen
    if ($script:CiBad) {
        Exit-WithError "PR #$Pr has CI checks that are not green at $HeadOid - nothing has been touched: the worktree is intact and the PR is still a draft.$($script:CiBad)`n  A pending check: re-run $RunAgain once it settles. A failing one: fix it on the branch, push, re-gate, then re-run; one cancelled, timed out or stale with nothing in the code to fix needs a CI re-run, which is the user's call."
    }
    $PreFlipRows = $script:CheckRows
}

# --- 1c. CI the ready flip starts -------------------------------------------------
# A project can keep its CI off drafts - a job guarded by
# `if: github.event.pull_request.draft == false`, with `ready_for_review` among the
# PR trigger's types so it starts when the draft flag comes off. On a draft that job
# reports SKIPPED, which the read above passes, and the run that matters starts on
# the very flip step 3 makes a second before the merge, so it would finish after the
# merge had already landed. So where marking THIS draft ready starts CI, the flip
# moves here, ahead of the teardown, and the merge waits on what it started.
#
# The checks it waits for are the ones the draft already SKIPPED whose workflow, read
# from .github/workflows/ at the PR's head, names `ready_for_review` in its PR
# trigger's types - never guessed from a skipped check alone, and never a workflow
# alone either: one filtered by `paths:` that this change does not touch runs on
# neither the draft nor the flip, so it left no check to expect. A PR that is already
# ready flips nothing and starts nothing, so it is not asked. Where no such check
# exists, nothing below runs and the order is exactly what it was: a skipped check
# whose workflow does not name the trigger is GitHub's own pass.
#
# GitHub registers a run a few seconds after the event, and until a new run's checks
# appear `gh pr checks` still shows the draft's skipped ones under the same names,
# so a watch started straight after the flip would find nothing pending and return.
# The wait for them is BOUNDED, a fixed number of polls, since a frozen contract has
# no knob for it; the wait for them to FINISH is `gh pr checks --watch --fail-fast`,
# which waits on the checks rather than on a timer. Either way the verdict is the
# read that follows. A red, a cancelled or a still-pending check, a head that moved,
# or a bound that expired with none of them appeared puts the PR back to draft and
# refuses here, before the teardown, so the worktree is still there to fix it in.
#
# A check has re-run once its row - the same name, workflow and event - carries
# another link (one job's run) than the skipped one, or is no longer skipping.
$WasDraft = ''
$Flipped = $false
$script:DraftNote = ''
function Restore-DraftFlag {
    # Put the draft flag back on a PR this run marked ready, saying in
    # $script:DraftNote what became of it. Only a PR that arrived as a draft is
    # touched: one that arrived ready keeps the state it came with rather than being
    # pushed into a draft nobody asked for.
    $script:DraftNote = 'it was already non-draft before this run and is left that way'
    if ($WasDraft -ne 'true') { return }
    $script:RestoreFailed = $false
    Invoke-InMainCheckout {
        # Errors as data: gh writes its success line to stderr, and Windows
        # PowerShell 5.1 raises redirected native stderr as an error under 'Stop'.
        $ErrorActionPreference = 'Continue'
        & gh pr ready $Pr --undo *> $null
        if ($LASTEXITCODE -ne 0) { $script:RestoreFailed = $true }
    }
    if ($script:RestoreFailed) {
        $script:DraftNote = "its draft flag could NOT be restored - put it back by hand: gh pr ready $Pr --undo"
    } else {
        $script:DraftNote = 'it is back to a draft'
    }
}

function Get-AssistedByTrailer {
    # Every distinct Assisted-by trailer on the commits a squash collapses, or $null
    # where the commits cannot be read, a base that will not fetch included, since a
    # stale one would count the base's own commits as the epic's.
    param(
        [Parameter(Mandatory = $true)] [string] $Commit,
        [Parameter(Mandatory = $true)] [string] $Base
    )
    $ErrorActionPreference = 'Continue'
    if (-not (Test-GitSuccess @('-C', $Main, 'fetch', '--quiet', 'origin', $Base))) { return $null }
    $null = Test-GitSuccess @('-C', $Main, 'fetch', '--quiet', 'origin', "refs/pull/$Pr/head")
    $lines = & git -C $Main log --no-show-signature --reverse '--format=%(trailers:key=Assisted-by,unfold)' "refs/remotes/origin/$Base..$Commit" 2>$null
    if ($LASTEXITCODE -ne 0) { return $null }
    $seen = @()
    foreach ($line in @($lines)) {
        if ($line -and $line.Trim() -and $seen -cnotcontains $line) { $seen += $line }
    }
    return ($seen -join "`n")
}

function Join-Trailer {
    # The squash body with the trailers after it: in a paragraph of their own, or
    # joined to a body already ending in a `...-by:` trailer, since git reads only the
    # last paragraph.
    param(
        [Parameter(Mandatory = $true)] [AllowEmptyString()] [string] $Body,
        [Parameter(Mandatory = $true)] [string] $Trailers
    )
    $text = $Body.TrimEnd()
    $gap = "`n`n"
    if (($text -split "`n")[-1] -match '^[A-Za-z][A-Za-z-]*-by: ') { $gap = "`n" }
    foreach ($line in ($Trailers -split "`n")) {
        if (($text -split "`r?`n") -ccontains $line) { continue }
        if ($text) { $text += $gap }
        $text += $line
        $gap = "`n"
    }
    return $text
}

$script:ReadyWorkflows = @()
function Find-ReadyWorkflow {
    # Fills $script:ReadyWorkflows with the name of each workflow at <commit> whose
    # PR trigger names ready_for_review.
    param([Parameter(Mandatory = $true)] [string] $Commit)
    # Errors as data for this function's probes: a missing commit makes
    # `cat-file -e` write to stderr, which Windows PowerShell 5.1 raises under 'Stop'
    # before the fetch fallback is reached.
    $ErrorActionPreference = 'Continue'
    $script:ReadyWorkflows = @()
    if (-not (Test-GitSuccess @('-C', $Main, 'cat-file', '-e', "$Commit^{commit}"))) {
        if (-not (Test-GitSuccess @('-C', $Main, 'fetch', '--quiet', 'origin', "refs/pull/$Pr/head"))) {
            if (-not (Test-GitSuccess @('-C', $Main, 'fetch', '--quiet', 'origin', $HeadBranch))) {
                Exit-WithError "git fetch of PR #$Pr's head $Commit failed, so its workflows cannot be read - nothing has been touched: the worktree is intact and the PR is still a draft. Re-run $RunAgain once origin can be reached."
            }
        }
        if (-not (Test-GitSuccess @('-C', $Main, 'cat-file', '-e', "$Commit^{commit}"))) {
            Exit-WithError "PR #$Pr's head $Commit is not in $Main even after a fetch, so its workflows cannot be read - nothing has been touched: the worktree is intact and the PR is still a draft."
        }
    }
    $listing = Get-GitOutput @('-C', $Main, 'ls-tree', $Commit, '.github/workflows/')
    foreach ($entry in ($listing -split "`r?`n")) {
        if (-not $entry.Contains(' blob ')) { continue }
        $path = $entry.Substring($entry.IndexOf("`t") + 1)
        if (-not ($path.EndsWith('.yml') -or $path.EndsWith('.yaml'))) { continue }
        $text = Get-GitOutput @('-C', $Main, 'show', "${Commit}:$path")
        if (-not (Test-ReadyTrigger $text)) { continue }
        $script:ReadyWorkflows += (Get-WorkflowName $path $text)
    }
}

function Test-AwaitsFlip {
    # Is this check one the flip has to re-run? A check the draft skipped, in a
    # workflow that names ready_for_review: a skip in any other workflow is GitHub's
    # own pass, and a workflow with no check on the head left nothing to wait for.
    # The bash sibling's awaits_flip answers the same table,
    # scripts/port-cases/flip-await.tsv; the ready workflows arrive one a line.
    param(
        [AllowEmptyString()] [string] $Bucket,
        [AllowEmptyString()] [string] $Workflow,
        [AllowEmptyString()] [string] $ReadyWorkflows
    )
    if ($Bucket -cne 'skipping' -or -not $Workflow) { return $false }
    return [bool](@($ReadyWorkflows -split "`n") -ccontains $Workflow)
}

$script:Rerun = @()
$script:PendingList = ''
function Get-FlipRerunState {
    # Against $script:CheckRows: $script:Rerun lists the awaited checks that have
    # re-run since the flip, $script:PendingList the ones that have not, each as
    # '<name>' (<workflow>).
    $script:Rerun = @()
    $script:PendingList = ''
    foreach ($a in $Awaited) {
        $renewed = $false
        foreach ($check in $script:CheckRows) {
            if ((Get-FieldOrDash $check 'name') -cne $a.Name) { continue }
            if ((Get-FieldOrDash $check 'workflow') -cne $a.Workflow) { continue }
            if ((Get-FieldOrDash $check 'event') -cne $a.Event) { continue }
            if (-not ((Get-FieldOrDash $check 'link') -ceq $a.Link -and (Get-FieldOrDash $check 'bucket') -ceq 'skipping')) { $renewed = $true }
        }
        if ($renewed) {
            $script:Rerun += "'$($a.Name)' ($($a.Workflow))"
        } else {
            if ($script:PendingList) { $script:PendingList += ', ' }
            $script:PendingList += "'$($a.Name)' ($($a.Workflow))"
        }
    }
}

$Awaited = @()
if ($State -ne 'MERGED') {
    $WasDraft = Get-PrField 'isDraft'
    # Unread, it would decide silently that no flip is this run's to make, and so
    # that nothing waits.
    if (-not $WasDraft) {
        Exit-WithError "could not read whether PR #$Pr is a draft - nothing has been touched: the worktree is intact and the PR is as it was. Re-run $RunAgain once gh can reach GitHub."
    }
    # The workflow files are read only where the draft skipped something, since only
    # a skipped check can be one the flip re-runs.
    $draftSkipped = @($PreFlipRows | Where-Object { [string](Get-JsonValue $_ 'bucket') -ceq 'skipping' })
    if ($WasDraft -eq 'true' -and $draftSkipped.Count -gt 0) {
        Find-ReadyWorkflow -Commit $HeadOid
        $readyLines = $script:ReadyWorkflows -join "`n"
        foreach ($check in $PreFlipRows) {
            if (-not (Test-AwaitsFlip ([string](Get-JsonValue $check 'bucket')) ([string](Get-JsonValue $check 'workflow')) $readyLines)) { continue }
            $Awaited += [pscustomobject]@{
                Name = (Get-FieldOrDash $check 'name'); Workflow = (Get-FieldOrDash $check 'workflow')
                Event = (Get-FieldOrDash $check 'event'); Link = (Get-FieldOrDash $check 'link')
            }
        }
    }
}
if ($Awaited.Count -gt 0) {
    $awaitedList = ($Awaited | ForEach-Object { "'$($_.Name)' ($($_.Workflow))" }) -join ', '
    Write-Output "merge-pr: marking PR #$Pr ready (review approval) ahead of the teardown - the draft skipped $awaitedList, whose workflow starts on that flip, so the merge waits for it ..."
    # An interrupted wait must not leave a ready PR that is not being merged: a
    # Ctrl+C still runs the finally block, which puts the flag back unless the wait
    # reached a verdict first. The teardown below guards its own stretch the same way.
    $flipSettled = $false
    try {
        Invoke-InMainCheckout {
            & gh pr ready $Pr
            if ($LASTEXITCODE -ne 0) { $script:FlipFailed = $true } else { $script:FlipFailed = $false }
        }
        if ($script:FlipFailed) {
            $flipSettled = $true
            Restore-DraftFlag
            Exit-WithError "gh pr ready failed on PR #$Pr - nothing has been merged: the worktree is intact and $($script:DraftNote)."
        }
        $Flipped = $true
        $flipRefusal = ''
        $flipDetail = ''
        $flipHint = ''
        # 24 polls 5 seconds apart, about two minutes for a run to register and start.
        $readAny = $false
        foreach ($attempt in 1..24) {
            if (Get-PrCheck) {
                $readAny = $true
                Get-FlipRerunState
                if (-not $script:PendingList) { break }
            }
            if ($attempt -lt 24) { Start-Sleep -Seconds 5 }
        }
        if (-not $readAny) {
            $flipRefusal = "could not read PR #$Pr's CI checks after marking it ready, so nothing has been merged: the worktree is intact and"
            $flipHint = "Re-run $RunAgain once gh can reach GitHub."
        } elseif ($script:Rerun.Count -eq 0) {
            $flipRefusal = "PR #$Pr was marked ready to start its CI - the draft skipped $awaitedList, whose workflow names ready_for_review - but none of them re-ran within about two minutes, so nothing has been merged: the worktree is intact and"
            $flipHint = "Read gh pr checks $Pr, and re-run $RunAgain once that CI reports; starting it by hand is the user's call."
        } else {
            if ($script:PendingList) {
                Write-Output "merge-pr: $($script:PendingList) did not re-run within about two minutes - waiting on the checks that did ..."
            }
            Write-Output "merge-pr: waiting for PR #$Pr's checks to finish (gh pr checks --watch --fail-fast) ..."
            # The watch's own exit is not the verdict, the read after it is. An
            # awaited check that has still not re-run is NOT green, however its stale
            # skip reads - it is pending, so it gets another watch, three at most, and
            # is refused after that.
            foreach ($round in 1..3) {
                Invoke-InMainCheckout {
                    $ErrorActionPreference = 'Continue'
                    & gh pr checks $Pr --watch --fail-fast *> $null
                }
                if (-not (Get-PrCheck)) {
                    $flipRefusal = "could not read PR #$Pr's CI checks after marking it ready, so nothing has been merged: the worktree is intact and"
                    $flipHint = "Re-run $RunAgain once gh can reach GitHub."
                    break
                }
                Get-CiNotGreen
                Get-FlipRerunState
                if ($script:PendingList) {
                    $script:CiBad += "`n    pending: $($script:PendingList) - not re-run since the flip"
                    $script:CiPending = $true
                }
                if (-not $script:CiPending -or $round -ge 3) { break }
                # A check still to re-run gives gh nothing pending to watch, so the
                # next round would return at once: give GitHub a moment to register it.
                if ($script:PendingList) { Start-Sleep -Seconds 10 }
            }
            if (-not $flipRefusal -and $script:CiBad) {
                $flipRefusal = "PR #$Pr has CI checks that are not green at $HeadOid after it was marked ready, so nothing has been merged: the worktree is intact and"
                $flipDetail = $script:CiBad
                $flipHint = "A failing one: fix it on the branch, push, re-gate, then re-run $RunAgain; one cancelled, timed out or stale with nothing in the code to fix needs a CI re-run, which is the user's call."
            }
            if (-not $flipRefusal) {
                $headNow = Get-PrField 'headRefOid'
                if ($headNow -cne $HeadOid) {
                    if (-not $headNow) { $headNow = '<unreadable>' }
                    $flipRefusal = "PR #$Pr's head moved from $HeadOid to $headNow while its CI ran, so nothing has been merged: the worktree is intact and"
                    $flipHint = "Re-gate the new head and re-run $RunAgain."
                }
            }
        }
        $flipSettled = $true
        if ($flipRefusal) {
            Restore-DraftFlag
            Exit-WithError "$flipRefusal $($script:DraftNote).$flipDetail`n  $flipHint"
        }
    } finally {
        if (-not $flipSettled) { Restore-DraftFlag }
    }
    Write-Output "merge-pr: PR #$Pr's CI is green at $HeadOid after the flip."
}

# --- 2. Remove the head branch's worktree --------------------------------------
# Before the merge, so `--delete-branch` can remove the local branch - the ordering
# git forces, and the reason step 1 exists: it is only safe to tear the tree down
# once the merge is known to be possible. remove-worktree.ps1 is idempotent, no-oping
# if the worktree is already gone. REPO is handed over through the environment rather
# than a `$env:` assignment expression so the parity check's env-var scan sees only
# what this script CONSUMES, never what it produces.
#
# Hand over the PATH this run already resolved, not the branch name. $HeadWt is git's
# own answer to "which worktree has this branch checked out", so it is right under
# every layout at once - the bare <worktree home>/<project>/<leaf>, a workspace
# member's <worktree home>/<workspace>/<leaf>/<repo>, and anywhere WORKTREE_DEST put
# one. Passing the branch made the callee re-derive from scratch what the caller was
# already holding, and that is exactly how the two got out of step: this helper knew
# about the workspace layout and remove-worktree did not, so a workspace member's
# teardown resolved a path that never existed, reported "already removed", and exited
# 0 - which the $LASTEXITCODE check below duly passed, because the miss was not an
# error - and the --delete-branch below then ran against a branch still checked out
# in a live worktree, the precise failure the remove-then-merge ordering prevents.
#
# The branch name stays as the fallback for the case git has no answer to give: a
# worktree in detached HEAD, one whose branch was switched, or a tree already gone.
# There remove-worktree.ps1's own (now workspace-aware) resolution takes over, which
# is why both halves of this fix were needed and neither substitutes for the other.
if ($HeadBranch) {
    Write-Output "merge-pr: tearing down worktree for $HeadBranch ..."
    $teardownTarget = $HeadBranch
    if ($HeadWt) { $teardownTarget = $HeadWt }
    $priorRepo = [Environment]::GetEnvironmentVariable('REPO')
    [Environment]::SetEnvironmentVariable('REPO', $Main)
    # After step 1c's flip a failed or interrupted teardown puts the draft flag back
    # on its way out, since no merge follows it.
    $teardownOk = $false
    try {
        & (Join-Path $Here 'remove-worktree.ps1') $teardownTarget
        if ($LASTEXITCODE -ne 0) {
            $teardownStatus = $LASTEXITCODE
            if ($Flipped) {
                $teardownOk = $true
                Restore-DraftFlag
                Exit-WithError "remove-worktree.ps1 failed (exit $teardownStatus) after PR #$Pr was marked ready, so nothing has been merged; $($script:DraftNote). Fix what it reported and re-run $RunAgain."
            }
            Exit-WithError "remove-worktree.ps1 failed (exit $teardownStatus)"
        }
        $teardownOk = $true
    } finally {
        [Environment]::SetEnvironmentVariable('REPO', $priorRepo)
        if ($Flipped -and -not $teardownOk) { Restore-DraftFlag }
    }
}

# --- 3. Merge (unless already merged) ------------------------------------------
# Set when the merge call did not return cleanly but the PR is merged all the same;
# step 5 then finishes the branch deletion that call may never have reached.
$Recovered = $false
if ($State -eq 'MERGED') {
    if ($NoSync) {
        Write-Output "merge-pr: PR #$Pr already merged - skipping merge, finishing the close-out without the local sync (--no-sync)."
    } else {
        Write-Output "merge-pr: PR #$Pr already merged - skipping merge, finishing the local sync."
    }
} else {
    # draft -> ready is the dispatcher's review approval - the one thing in the
    # flow that says a human-in-the-loop read this diff, as opposed to a gate saying
    # the suite passed (the gate reports by PR comment and never touches this flag).
    # GitHub refuses to merge a draft, so the flip has to precede the merge; it sits
    # one line above it so `ready` can never be a stale badge, since the step-2
    # teardown kills processes rooted in the worktree and can take real time, and a
    # flip before that would leave a window where the PR reads as approved but is
    # not merged. The one exception is a flip that starts CI, which step 1c has
    # already made and waited on. `gh pr ready` on an already-ready PR is a no-op,
    # so the flip itself is unconditional and idempotent on re-run.
    #
    # isDraft was read in step 1c, before either flip, because it has one job: to
    # say whether THIS run is what set the flag. Only then may the failure path put
    # it back - Restore-DraftFlag leaves a PR that arrived already ready as it came.
    if (-not $Flipped) {
        Write-Output "merge-pr: marking PR #$Pr ready (review approval) ..."
        Invoke-InMainCheckout {
            & gh pr ready $Pr
            if ($LASTEXITCODE -ne 0) { Exit-WithError "gh pr ready failed (exit $LASTEXITCODE)" }
        }
    }
    # The squash path deliberately does NOT pass --delete-branch. The branch has to
    # outlive the merge long enough for the squash close-out below to compare what
    # landed against the commit that was gated, because that comparison is what
    # replaces the ancestry guarantee a squash destroys - and a branch already
    # deleted by the same call that squashed it could not be kept if the comparison
    # came back wrong.
    #
    # The squash's message goes in explicitly - the PR's title with its number, as
    # GitHub writes a squash subject, and the PR's body from a file - so the commit
    # says what the reviewed PR says rather than what the repository's squash
    # setting says. The body goes through a file written as UTF-8 without a BOM
    # rather than through a pipe, since Windows PowerShell 5.1 encodes what it pipes
    # to a native command as ASCII and would turn every non-ASCII character in it
    # into '?'. The subject is an argument, quoted by ConvertTo-NativeArgument below.
    #
    # The squashed commits' Assisted-by trailers follow the body, since the PR's own
    # text names no agent and the commits that did are what the squash discards.
    $bodyFile = ''
    if ($MergeMode -eq 'squash') {
        $assistedBy = Get-AssistedByTrailer -Commit $HeadOid -Base $BaseBranch
        if ($null -eq $assistedBy) {
            Write-Output "merge-pr: could not read the Assisted-by trailers on PR #$Pr's commits - the squash commit carries none."
        } elseif ($assistedBy) {
            $SquashBody = Join-Trailer -Body $SquashBody -Trailers $assistedBy
        }
        $bodyFile = [System.IO.Path]::GetTempFileName()
        [System.IO.File]::WriteAllText($bodyFile, $SquashBody, (New-Object System.Text.UTF8Encoding $false))
        $MergeArgs = @('--squash', '--match-head-commit', $HeadOid, '--subject', "$SquashTitle (#$Pr)", '--body-file', $bodyFile)
        Write-Output "merge-pr: merging PR #$Pr (squash - the epic buffer collapses to one commit; the branch is deleted once the tree check below passes) ..."
    } else {
        $MergeArgs = @('--merge', '--match-head-commit', $HeadOid, '--delete-branch')
        Write-Output "merge-pr: merging PR #$Pr (real merge commit, deleting branch) ..."
    }
    # The call is BOUNDED, and its exit code is not what decides whether the merge
    # happened. `gh pr merge` can sit forever after GitHub has already merged, and
    # it can fail after GitHub has already merged; left unbounded the first stops
    # the run before the sync with nothing printed, and trusting the exit code the
    # second un-readies a merged PR and reports it failed. So it runs as a process
    # this script holds a handle to, under a deadline, and whenever it does not
    # return 0 in time the PR's OWN state is read back and that answer decides.
    #
    # System.Diagnostics.Process rather than a job or Start-Process, because it is
    # the one mechanism that behaves the same on Windows PowerShell 5.1 and on pwsh:
    # WaitForExit(ms) is the bound, Kill() reaches exactly the process this run
    # started (a job would put gh in a child PowerShell out of reach), and the
    # handle keeps the exit code readable. Its command line is one string, built by
    # ConvertTo-NativeArgument under the rules both runtimes parse it back with, so
    # the subject arrives as one argument whatever quotes it carries. No stream is
    # redirected, so gh prints to this console exactly as it did when called inline.
    #
    # 120 seconds is hard-coded: a merge that has not returned by then is not
    # coming back, and a knob for it would be a new env var in a frozen contract.
    $MergeTimeoutSeconds = 120
    $mergeStatus = 0
    $mergeTimedOut = $false
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $GhCommand.Path
    $startInfo.Arguments = (@('pr', 'merge', $Pr) + $MergeArgs | ForEach-Object { ConvertTo-NativeArgument $_ }) -join ' '
    $startInfo.WorkingDirectory = $Main
    $startInfo.UseShellExecute = $false
    try {
        $mergeProcess = [System.Diagnostics.Process]::Start($startInfo)
    } catch {
        if ($bodyFile) { Remove-Item -LiteralPath $bodyFile -Force -ErrorAction SilentlyContinue }
        Exit-WithError "could not start gh pr merge: $($_.Exception.Message)"
    }
    if ($mergeProcess.WaitForExit($MergeTimeoutSeconds * 1000)) {
        # The parameterless wait after the timed one is what flushes the exit code:
        # .NET documents the timed overload as able to return before it is set.
        $mergeProcess.WaitForExit()
        $mergeStatus = $mergeProcess.ExitCode
    } else {
        $mergeTimedOut = $true
        Write-Output "merge-pr: gh pr merge has not returned after ${MergeTimeoutSeconds}s - stopping it (pid $($mergeProcess.Id)) and asking GitHub what state PR #$Pr is in ..."
        try { $mergeProcess.Kill() } catch { Write-Stderr "merge-pr: could not stop pid $($mergeProcess.Id): $($_.Exception.Message)" }
        $null = $mergeProcess.WaitForExit(10000)
    }
    $mergeProcess.Dispose()
    if ($bodyFile) { Remove-Item -LiteralPath $bodyFile -Force -ErrorAction SilentlyContinue }

    # The source of truth for "did step 3 succeed" is the PR, read back only when
    # the call did not answer cleanly - a 0 in time needs no second opinion. GitHub
    # serves a merge's state a moment after it applies it, so an OPEN read straight
    # after a call that failed at the last step can be stale: up to five reads three
    # seconds apart (about twelve seconds), the same order of patience step 4 gives
    # the remote to serve the merge commit. MERGED and CLOSED stop it early, since
    # neither is waiting to become anything else; what is left after the last read
    # is the answer, and an unreadable state is not MERGED.
    $mergeFailed = $false
    if ($mergeTimedOut -or $mergeStatus -ne 0) {
        if ($mergeTimedOut) {
            $mergeCall = "the gh pr merge call timed out after ${MergeTimeoutSeconds}s"
        } else {
            $mergeCall = "the gh pr merge call exited $mergeStatus"
        }
        $afterState = ''
        foreach ($attempt in 1..5) {
            $afterState = Get-PrField 'state'
            if ($afterState -ceq 'MERGED' -or $afterState -ceq 'CLOSED') { break }
            if ($attempt -lt 5) { Start-Sleep -Seconds 3 }
        }
        if ($afterState -ceq 'MERGED') {
            $Recovered = $true
            Write-Output "merge-pr: $mergeCall, but GitHub reports PR #$Pr as MERGED - the merge landed; carrying on with the close-out (the ready flag stays set)."
        } else {
            $mergeFailed = $true
        }
    }
    if ($mergeFailed) {
        # The flag must not SURVIVE a merge that failed. A non-draft PR that is not
        # being merged right this second reads, everywhere else in this flow, as a
        # diff a dispatcher approved - so leaving it set would have the PR wearing
        # a review it never received. This matters most when step 1 answered UNKNOWN
        # and fell through: the conflict it could not rule out surfaces exactly here.
        Restore-DraftFlag
        $DraftNote = $script:DraftNote
        $shownState = $afterState
        if (-not $shownState) { $shownState = '<state unreadable>' }
        Exit-WithError @"
merging PR #$Pr failed - $mergeCall and GitHub reports the PR as $shownState, not MERGED; $DraftNote, and its worktree has already been torn down (step 2).
  Re-attach a tree to the branch, fix it there, and re-run:
    setup-worktree.ps1 --existing $HeadBranch
    cd <the READY: path it prints> && git fetch origin && git merge origin/$BaseBranch
    <resolve, commit, push>   (merge the base IN - never rebase)
    $RunAgain
"@
    }
}

# --- 4. Sync the local base branch in the MAIN checkout --------------------------
# Anchored to MAIN so it works regardless of the caller's cwd, and only ever moving
# the branch forward: the main checkout never carries direct commits (all work lands
# via PR merge on the remote), so a non-ff means an anomaly that should stop loudly.
#
# Which of the THREE paths runs is decided by where the base branch actually is:
#
#   the main checkout is standing on it
#              -> `merge --ff-only` there; no switch is needed and the working tree
#                 follows the branch it is already on.
#   a LINKED worktree is standing on it
#              -> `merge --ff-only` inside THAT worktree. This is the ordinary path,
#                 not an edge: an epic branch gets a worktree of its own, and every
#                 slice of that epic PRs into it, so every one of those close-outs
#                 finds the base checked out somewhere.
#   nothing is standing on it
#              -> move the REF (`fetch` + `branch -f`), which needs no working tree.
#
# `branch -f` is what forces the split: git refuses to move a branch any worktree is
# standing on, so a checked-out base has to be advanced from inside its own tree.
# `--ff-only` is why doing so is safe - it can only move the branch forward, never
# discard a commit, which is the same guarantee the on-base path already relies on.
#
# What none of the three does is SWITCH the main checkout. Switching to the base
# opens a window in which another session's own switch lands, and everything after
# it then operates on whatever is checked out at that moment rather than on the base
# - observed: a slice PR based on an epic branch switched the checkout off the
# release branch, another session put it back mid-sync, and the local release branch
# was left pointing at the epic branch's merge commit, six commits of unrelated work,
# while origin/release had independently advanced. Not switching removes the window
# entirely, and leaves nothing to switch back afterwards.
$OnBase = ($StartBranch -eq $BaseBranch)
$BaseWt = ''

# `gh pr merge` returns before GitHub is guaranteed to serve the new tip, so a sync
# fired immediately can advance to nothing and silently leave the branch on the
# PRE-merge commit - while a `rev-parse` in the done message still prints a sha and
# reads as "synced." That is the "said synced, wasn't" bug. So: poll-fetch until the
# remote actually carries the merge commit, advance each round, and VERIFY the local
# branch truly reached the merged tip. The message is never proof; the ref-equality
# check below is - and on failure we die loudly, never lie.
# The merge just performed above is not reflected in the $MergeOid read before it,
# so re-read it here - and only from here on, where it is finally knowable.
#
# Under --no-sync none of the three paths runs. The same poll waits for the remote to
# carry the merge commit, and that is the whole of what is proven, so a merge commit
# GitHub has not reported yet is asked for again rather than read as nothing to prove.
function Get-MergeOid {
    return Invoke-InMainCheckout {
        $oid = (& gh pr view $Pr --json mergeCommit -q '.mergeCommit.oid' 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -ne 0) { return '' }
        return $oid
    }
}
if (-not $MergeOid) { $MergeOid = Get-MergeOid }

if ($NoSync) {
    Write-Output "merge-pr: checking that 'origin/$BaseBranch' carries the merge - --no-sync leaves local '$BaseBranch' where it is ..."
} else {
    Write-Output "merge-pr: syncing local '$BaseBranch' to the merged tip ..."
}
$synced = $false
$diverged = $false
$ffFailed = $false
$ffOut = ''
foreach ($attempt in 1..6) {
    Test-GitSuccess @('-C', $Main, 'fetch', '--prune', 'origin') | Out-Null
    if ($NoSync) {
        if (-not $MergeOid) { $MergeOid = Get-MergeOid }
        if ($MergeOid -and (Test-GitSuccess @('-C', $Main, 'merge-base', '--is-ancestor', $MergeOid, "refs/remotes/origin/$BaseBranch"))) {
            $synced = $true
            break
        }
        Write-Output "merge-pr: remote not serving the merge yet (attempt $attempt/6) - waiting ..."
        Start-Sleep -Seconds 2
        continue
    }
    Assert-CheckoutUnmoved
    if ($OnBase) {
        Test-GitSuccess @('-C', $Main, 'merge', '--ff-only', "origin/$BaseBranch") | Out-Null
    } else {
        $hasLocal = Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/heads/$BaseBranch")
        if ($hasLocal -and -not (Test-GitSuccess @('-C', $Main, 'merge-base', '--is-ancestor', $BaseBranch, "origin/$BaseBranch"))) {
            # Checked FIRST, so it covers both off-base paths rather than only the
            # ref one. It is the precise instrument for one of the two ways a sync
            # can be blocked - the local branch carrying commits the remote does not
            # - and answering it here, off the refs, is what lets the worktree path
            # below attribute its own failure to the OTHER cause instead of guessing
            # between them. `branch -f` is a force move and could DISCARD those
            # commits; `merge --ff-only` could not, but would fail with a message the
            # caller then has to interpret. Either way it is a stable condition - the
            # remote only ever advances - so stop on it rather than retrying.
            $diverged = $true
            break
        }
        # Re-resolved EVERY round rather than once before the loop, because `merge`
        # names no branch: it moves whatever the tree it runs in has checked out.
        # Asking which tree holds the base immediately before merging in it is what
        # keeps those two the same tree, and it is the same question either way, so a
        # stale answer buys nothing. It also makes both ways the answer can change
        # self-healing instead of fatal: a worktree removed mid-run, or switched to
        # another branch, simply stops holding the base, and the sync falls through to
        # moving the ref - which is what is now correct for that state.
        $BaseWt = Get-WorktreeHoldingBranch -Branch $BaseBranch
        if ($BaseWt) {
            # A linked worktree is standing on the base, so its ref cannot be moved
            # from outside; advance it from inside that tree instead. Divergence was
            # ruled out above, so a failure here is the tree's STATE, not the refs' -
            # keep git's own message, which names the files that block the
            # fast-forward and is the part a caller cannot re-derive from
            # "sync failed". The try/catch is for the redirection rather than for git:
            # `2>&1` on a native command turns its stderr into error records, and
            # whether that is data or a terminating error under
            # $ErrorActionPreference = 'Stop' has moved between PowerShell versions.
            # Either way the outcome a caller needs is the same one, so catching it
            # here keeps a host difference from turning a reportable sync failure into
            # an unhandled one.
            try {
                $ffOut = ((& git -C $BaseWt merge --ff-only "origin/$BaseBranch" 2>&1) | Out-String).Trim()
                $ffOk = ($LASTEXITCODE -eq 0)
            } catch {
                $ffOut = $_.Exception.Message
                $ffOk = $false
            }
            if (-not $ffOk) {
                $ffFailed = $true
                break
            }
        } else {
            # Creates the branch when the main checkout has no local copy of it, which
            # is the ordinary state for an epic branch whose own worktree has since
            # been torn down.
            Test-GitSuccess @('-C', $Main, 'branch', '-f', $BaseBranch, "origin/$BaseBranch") | Out-Null
        }
    }
    # The merge-commit ancestry test is only asked once the two refs already agree,
    # so the rounds spent waiting for the remote to serve the merge cost one git
    # spawn rather than two.
    $local = Get-GitRefOrEmpty "refs/heads/$BaseBranch"
    $remote = Get-GitRefOrEmpty "refs/remotes/origin/$BaseBranch"
    if ($local -and $local -eq $remote) {
        $carriesMerge = $true
        if ($MergeOid) {
            $carriesMerge = Test-GitSuccess @('-C', $Main, 'merge-base', '--is-ancestor', $MergeOid, $BaseBranch)
        }
        if ($carriesMerge) {
            $synced = $true
            break
        }
    }
    Write-Output "merge-pr: remote not serving the merge yet (attempt $attempt/6) - waiting ..."
    Start-Sleep -Seconds 2
}
if ($diverged) {
    Exit-WithError @"
local '$BaseBranch' carries commits 'origin/$BaseBranch' does not, so advancing it would discard them - REFUSED, and the local branch is untouched. PR #$Pr IS merged; only the local sync is outstanding.
  Inspect what is on it and reconcile it by hand:
    git -C $Main log --oneline origin/$BaseBranch..$BaseBranch
  Until then do NOT cut new worktrees off '$BaseBranch'.
"@
}
if ($ffFailed) {
    $ffDetail = $ffOut
    if (-not $ffDetail) { $ffDetail = '(no output)' }
    Exit-WithError @"
could not fast-forward '$BaseBranch' inside the worktree $BaseWt, so the local branch is still behind the merged tip. PR #$Pr IS merged; only the local sync is outstanding.
  '$BaseBranch' is NOT diverged - that was checked first - so what blocks it is the state of that working tree: uncommitted changes over a file the fast-forward touches, or a merge left unfinished in it. git said:
    $ffDetail
  Clear that tree and finish the sync from inside it:
    git -C $BaseWt status
    git -C $BaseWt merge --ff-only origin/$BaseBranch
  Until then do NOT cut new worktrees off '$BaseBranch' - the local ref is behind the merged tip.
"@
}
if (-not $synced) {
    $oid = $MergeOid
    if (-not $oid) { $oid = 'unknown' }
    if ($NoSync) {
        Exit-WithError "'origin/$BaseBranch' could NOT be shown to carry PR #$Pr's merge (merge commit $oid still absent after retries), so the close-out stops here. GitHub reports the PR as merged, and local '$BaseBranch' was not moved (--no-sync). Do NOT cut new worktrees off '$BaseBranch' until this is resolved."
    }
    Exit-WithError "local '$BaseBranch' did NOT reach the merged tip (merge commit $oid still absent after retries) - SYNC FAILED; do NOT cut new worktrees off '$BaseBranch' until this is resolved."
}

# What the messages below may claim about the local base: step 4 either proved it
# reached the merged tip or, under --no-sync, left it where it was. $MergedBase is the
# ref step 4 proved carries the merge, which is the one an ancestry question asks.
if ($NoSync) {
    $SyncNote = "local '$BaseBranch' was left unsynced (--no-sync)"
    $BaseNote = $SyncNote
    $MergedBase = "refs/remotes/origin/$BaseBranch"
    $MergedBaseName = "'origin/$BaseBranch'"
} else {
    $SyncNote = 'the local sync is done'
    $BaseNote = "local '$BaseBranch' is synced"
    $MergedBase = "refs/heads/$BaseBranch"
    $MergedBaseName = "local '$BaseBranch'"
}

# --- 5. Squash close-out: verify the tree, THEN delete the branch ----------------
# On the merge path `--delete-branch` has normally removed both copies of the
# branch, and the merge commit's second parent keeps the ancestry that
# `git branch -d` and the integration gate's `^2` check both read. The one merge-path
# case with work left here is a merge call that did not return cleanly after GitHub
# merged, which may never have reached its own delete: the block after this one.
#
# On the squash path neither of those is true, and the two failures are one fact:
# the squash commit has no second parent, so the epic branch is NOT an ancestor of
# the new integration tip. `git branch -d` therefore reports it as not fully
# merged on EVERY squashed close-out, and the flow's standing rule - stop on that
# warning, never force past it - would halt every one of them if followed
# literally here.
#
# So the warning is not waved through; it is ANSWERED BY A DIFFERENT INSTRUMENT.
# It is a statement about ancestry, and squash breaks ancestry by construction, so
# on this path it is expected and carries no information. What has to be true
# instead is that what landed IS what was gated, and that is a question about
# TREES, which a squash preserves exactly:
#
#   git diff --quiet <epic tip before the merge> <the squash commit>
#
# Empty means the integration branch now holds, byte for byte, the tree the
# close-out gate ran on. That is a stronger property than `^2` ever gave, because
# it compares the trees directly instead of inferring coverage from parentage -
# and it only comes back empty when the close-out cadence was actually run, since
# the final `merge origin/<integration>` into the epic before gating is what makes
# those two trees equal. A skipped cadence surfaces here as a failed comparison
# rather than as a non-empty diff nobody looked at.
#
# Deleting only ever happens after that comparison passes. If it fails the branch
# survives untouched, which is the entire safety story on this path.
#
# Placed after the sync rather than beside the merge so that a failure here leaves
# every other part of the close-out finished: the merge is done and the local base
# branch is at the merged tip, so the only thing outstanding is a branch that still
# exists. Re-running the helper resumes from exactly here.
if ($MergeMode -eq 'squash') {
    $hasRemote = Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/remotes/origin/$HeadBranch")
    $hasLocal = Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/heads/$HeadBranch")
    if (-not $hasRemote -and -not $hasLocal) {
        Write-Output "merge-pr: '$HeadBranch' is already gone locally and on origin - an earlier run finished the squash close-out."
    } else {
        $tipShort = $EpicTip
        if ($tipShort.Length -gt 12) { $tipShort = $tipShort.Substring(0, 12) }
        Write-Output "merge-pr: verifying the squashed tree against the epic tip that was gated ($tipShort) ..."
        # Both objects have to be READABLE before the comparison means anything: an
        # absent one makes `git diff` fail rather than answer, and a check that could
        # not run must never stand in for one that passed. The epic tip survives in
        # the local branch or in origin/<head> - neither is pruned yet, because this
        # path is exactly the one that did not delete the branch - and the squash
        # commit arrived with step 4's fetch, which already proved '$BaseBranch'
        # carries it.
        $verifyFailed = ''
        if (-not $MergeOid) {
            $verifyFailed = "GitHub has not reported the squash commit for PR #$Pr yet, so there is nothing to compare the epic tip against"
        } elseif (-not (Test-GitSuccess @('-C', $Main, 'cat-file', '-e', "$EpicTip^{commit}"))) {
            $verifyFailed = "the epic tip $EpicTip is not an object this repo holds, so the comparison could not be made"
        } elseif (-not (Test-GitSuccess @('-C', $Main, 'cat-file', '-e', "$MergeOid^{commit}"))) {
            $verifyFailed = "the squash commit $MergeOid is not an object this repo holds, so the comparison could not be made"
        } elseif (-not (Test-GitSuccess @('-C', $Main, 'diff', '--quiet', $EpicTip, $MergeOid))) {
            $verifyFailed = "the tree on '$BaseBranch' after the squash is NOT the tree that was gated"
        }
        if ($verifyFailed) {
            $rhs = $MergeOid
            if (-not $rhs) { $rhs = '<squash commit>' }
            Exit-WithError @"
PR #$Pr was squashed onto '$BaseBranch', but $verifyFailed - so '$HeadBranch' has NOT been deleted and is intact, locally and on origin.
  On this path that comparison REPLACES git's "not fully merged" warning: a squash breaks ancestry by construction, so the warning says nothing, and the tree check is the only thing standing between the delete and losing work. It did not pass, so nothing was deleted.
  See for yourself:
    git -C $Main diff $EpicTip $rhs
  The usual cause is the close-out cadence being skipped - '$BaseBranch' moved while the epic ran and was never merged back INTO '$HeadBranch', so what landed is not what the close-out gate ran on.
  Everything else is done: the merge is complete and $BaseNote. Re-running $RunAgain resumes from this check.
"@
        }
        # `-D`, not `-d`. This is the one place in this flow where git's "not fully
        # merged" refusal is overridden, and that refusal is precisely the one the
        # standing rule says never to force past - so the two conditions below are
        # what make it correct HERE, and neither is context that carries anywhere
        # else. (Step 4's `branch -f` forces a different refusal entirely, with its
        # own divergence check standing in for it; nothing about this line applies
        # to it, and nothing about it applies to this line.)
        #
        #   - ONLY on this path. `-d` asks the ancestry question, which a squash
        #     answers "no" for a reason that has nothing to do with whether the work
        #     landed. On the merge path that same refusal would be REAL, and nothing
        #     there needs a force anyway - `gh pr merge --delete-branch` does the
        #     deleting, and where that call did not return cleanly the block below
        #     asks `-d`'s own ancestry question against the merged base first.
        #   - ONLY after the tree comparison PASSED. The Exit-WithError immediately
        #     above is not a formality standing between the check and the delete; it
        #     IS the guard `-d` would otherwise have been. Reached with the
        #     comparison failed, skipped, or moved below this point, `-D` deletes a
        #     branch whose work is not on the integration branch, and nothing
        #     anywhere records that it existed.
        #
        # So do not lift this line out of the block, do not move it above that
        # Exit-WithError, and do not cite it as precedent for forcing past any other
        # guard. The tree comparison is what earns the force, and it earns it
        # exactly once, here.
        $deleteFailed = @()
        if ($hasRemote) {
            Write-Output "merge-pr: tree matches - deleting '$HeadBranch' on origin ..."
            if (-not (Test-GitSuccess @('-C', $Main, 'push', 'origin', '--delete', $HeadBranch))) {
                $deleteFailed += "git -C $Main push origin --delete $HeadBranch"
            }
        }
        if ($hasLocal) {
            Write-Output "merge-pr: tree matches - deleting local '$HeadBranch' ..."
            if (-not (Test-GitSuccess @('-C', $Main, 'branch', '-D', $HeadBranch))) {
                $deleteFailed += "git -C $Main branch -D $HeadBranch"
            }
        }
        if ($deleteFailed.Count -gt 0) {
            $commands = $deleteFailed -join "`n    "
            Exit-WithError @"
PR #$Pr is squashed onto '$BaseBranch' and the tree was VERIFIED against the gated epic tip, but deleting '$HeadBranch' failed.
  Nothing is at risk - the work is on '$BaseBranch' and $SyncNote; only the branch is left behind. Finish it by hand:
    $commands
"@
        }
    }
} elseif ($Recovered -and $HeadBranch) {
    # The merge path's deleting is done by `--delete-branch` INSIDE the merge call,
    # so a call that timed out or failed after GitHub merged may never have reached
    # it - either copy of the branch can survive. Whatever does is deleted here,
    # after the sync, and a copy already gone is left alone. This runs only on the
    # run that recovered: a re-run finds the PR already merged and takes the path
    # above, which deletes nothing on the merge path.
    #
    # The local copy goes only once it is PROVEN merged: this is a real merge
    # commit, so the ancestry question `git branch -d` asks is the right one and a
    # "no" would be real. It is asked here against the base ref step 4 has just
    # proved carries the merge, local or under --no-sync origin's, rather than left to `-d`, which asks it of the
    # branch's upstream or else of whatever HEAD the tree it runs in happens to
    # have - the main checkout is often on neither. The same question answered
    # "yes" is what makes the `-D` below a delete, not a force.
    $deleteFailed = @()
    if (Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/heads/$HeadBranch")) {
        Write-Output "merge-pr: the merge call did not return cleanly, so '$HeadBranch' survived it - deleting the local branch ..."
        if (Test-GitSuccess @('-C', $Main, 'merge-base', '--is-ancestor', "refs/heads/$HeadBranch", $MergedBase)) {
            if (-not (Test-GitSuccess @('-C', $Main, 'branch', '-D', $HeadBranch))) {
                $deleteFailed += "git -C $Main branch -d $HeadBranch"
            }
        } else {
            $deleteFailed += "git -C $Main branch -d $HeadBranch   (it is NOT an ancestor of $MergedBaseName)"
        }
    }
    if (Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/remotes/origin/$HeadBranch")) {
        Write-Output "merge-pr: the merge call did not return cleanly, so '$HeadBranch' survived it - deleting it on origin ..."
        if (-not (Test-GitSuccess @('-C', $Main, 'push', 'origin', '--delete', $HeadBranch))) {
            $deleteFailed += "git -C $Main push origin --delete $HeadBranch"
        }
    }
    if ($deleteFailed.Count -gt 0) {
        $commands = $deleteFailed -join "`n    "
        Exit-WithError @"
PR #$Pr IS merged into '$BaseBranch' and $SyncNote, but deleting the '$HeadBranch' the merge call left behind failed.
  Nothing is at risk - the work is on '$BaseBranch'; only the branch is left behind. Finish it by hand, and if git says the branch is not fully merged, find out why before forcing anything:
    $commands
"@
    }
}

# --- 6. Verify the main checkout did not move under us ---------------------------
# Step 4's verification proves the BASE reached the merged tip. It has no opinion
# about a branch that moved INSTEAD - which is the half that actually corrupts, and
# is silent: every other signal reads as a successful close-out. Nothing here
# switches the checkout, so a branch or HEAD that differs from where the run started
# was moved by another process, and saying so is the difference between an immediate
# stop and a poisoned base the next worktree forks from.
#
# Under --no-sync the same question is asked and a "yes, it moved" is not a failure:
# the checkout's moves belong to another session, which may make one at any moment,
# and this run advanced nothing that could have landed on the wrong branch. So it is
# reported, the base's distance from the merged tip is measured, and the run ends.
if ($NoSync) {
    $nowBranch = Get-GitOutput @('-C', $Main, 'rev-parse', '--abbrev-ref', 'HEAD')
    $nowHead = Get-GitOutput @('-C', $Main, 'rev-parse', 'HEAD')
    $checkoutNote = "main checkout untouched on '$StartBranch'"
    if ($nowBranch -cne $StartBranch -or $nowHead -ne $StartHead) {
        $checkoutNote = "main checkout moved by another process during this run, from '$StartBranch' at $StartHead to '$nowBranch' at $nowHead"
    }
    if (Test-GitSuccess @('-C', $Main, 'show-ref', '--verify', '--quiet', "refs/heads/$BaseBranch")) {
        $behind = [int](Get-GitOutput @('-C', $Main, 'rev-list', '--count', "refs/heads/$BaseBranch..refs/remotes/origin/$BaseBranch"))
        $ahead = [int](Get-GitOutput @('-C', $Main, 'rev-list', '--count', "refs/remotes/origin/$BaseBranch..refs/heads/$BaseBranch"))
        # Commits origin does not have are what the default sync refuses over, and a
        # caller told only "behind" would try a fast-forward that cannot work.
        if ($ahead -ne 0) {
            $leftNote = "local '$BaseBranch' was NOT synced (--no-sync), is $behind commit(s) behind 'origin/$BaseBranch' and carries $ahead commit(s) it does not - reconcile it by hand before the next worktree is cut from it"
        } elseif ($behind -ne 0) {
            $leftNote = "local '$BaseBranch' was NOT synced (--no-sync) and is $behind commit(s) behind 'origin/$BaseBranch' - sync it before the next worktree is cut from it"
        } else {
            $leftNote = "local '$BaseBranch' was NOT synced by this run (--no-sync), but another process has already brought it up to 'origin/$BaseBranch'"
        }
    } else {
        $leftNote = "no local '$BaseBranch' exists and none was created (--no-sync) - create it from 'origin/$BaseBranch' before the next worktree is cut from it"
    }
    Write-Output "merge-pr: done - PR #$Pr merged, worktree removed, $leftNote; $checkoutNote."
    exit 0
}
Assert-CheckoutUnmoved
# Only off the base: standing ON it, HEAD is the very ref step 4 verified against the
# merged tip, so comparing it to the start commit would assert nothing but that the
# sync happened. Off it, step 4 advanced a DIFFERENT branch - by ref, or inside its
# own linked worktree - and never touched the MAIN checkout's working tree at all,
# so any movement here is another process's.
if (-not $OnBase) {
    $NowHead = Get-GitOutput @('-C', $Main, 'rev-parse', 'HEAD')
    if ($NowHead -ne $StartHead) {
        Exit-WithError "the main checkout $Main is still on '$StartBranch' but its HEAD moved from $StartHead to $NowHead - this run only advanced '$BaseBranch', which is a different branch, so another process moved '$StartBranch' mid-run. Check where it points before cutting any worktree off it."
    }
}

$short = Get-GitOutput @('-C', $Main, 'rev-parse', '--short', $BaseBranch)
Write-Output "merge-pr: done - PR #$Pr merged, worktree removed, local '$BaseBranch' synced to $short, main checkout still on '$StartBranch'."
