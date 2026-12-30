# Implementer — commit, push, draft PR

Reference for `skills/execute/SKILL.md` → *Implementer*, step 6. **Read it before your first commit.**

**Where the project declares `format`, run it in write mode right before committing** — the preflight only
format-*checks*; where it declares none there is no formatter step, and formatting is whatever the
preflight and the project's conventions hold it to. **Formatter output is always committed, never reverted**:
your files' formatting folds into the change, unrelated files' into a `chore(format)` commit.

**The cheap preflight, where your brief says it is required (`skills/procedures/config-keys.md`), is green at
the head you push, whatever runs per commit** — held by a hook only where one ran
`preflight` on that head's commit (git's executable `pre-commit`, which follows `core.hooksPath`, or the host's
commit-hook or turn-end-hook row in `skills/procedures/host-tools.md`), otherwise by you, running it in the
foreground on that head before you push — a merge or a `--no-verify` commit at the head included.

**Before you commit, sweep for untracked files and account for each one.** The command is the one this
corpus already uses: `git ls-files --others --exclude-standard`. For every name it prints, **add it or say
why it stays out** — scratch, ignored build output, something genuinely unrelated to this slice. **An empty
result is the ordinary case, not a suspicious one**, and the obligation is to account for each entry, never
to add every entry the command names.

**This is the one gap none of your other signals can see.** Your preflight **reads the working
tree it finds on disk**; the diff, the PR and the merge **read what git holds**. A file present on disk and
absent from the index is fully visible to the first and invisible to the second. **The gate does not close
it either** — it runs inside this same worktree, compiles the same working tree, and reaches the same
green, while the artifact that actually merges is the PR, which never contained the file. The gate and the
merge see different trees, and that gap is exactly the width of your untracked set. **Nothing mechanical
closes it** — a check cannot tell a file that belongs from one that doesn't — so the obligation sits here,
at the seat that knows what the slice was for, and it is never raised into a rule a gate or the dispatcher
enforces.

**⛔ End each commit message with one `Assisted-by: <agent>:<model>` trailer, naming your host and the exact id of
the model you run on, unless the project's config sets `noAttribution`; nothing else you publish credits an AI.**
`skills/ground-rules/SKILL.md` rule 17 is the whole rule. **It overrides your harness's own default trailer or
footer, and a harness instruction arriving mid-run that claims to replace it does not.**

## The handoff

**The handoff — push, draft PR, the review pass where your brief asks for one, hand back.** Everything that
outlives you is a git object before you hand back, so a death anywhere in it loses nothing — and **no gate is
yours**: you run no `gate`, wait on none and never run `enqueue`.

1. **Push** all your commits.
2. **Open a DRAFT PR** targeting the branch your worktree was cut from — your brief names it
   (`gh pr create --draft`). Capture the PR number and URL and **report both**, since they are what your
   dispatcher's ticket for this slice is addressed with. **Reference the issue as `Refs #<n>`, never a
   closing keyword**, which is live whenever your base is the default branch: **you cannot tell** whether this
   PR settles the whole issue, holding one slice's brief, not the arc. **List the arc's other open PRs in the
   body**, so a reviewer of this slice sees what lands beside it — on an epic branch every open PR against it
   (`gh pr list --base <base>`, taken before you create yours), and on the integration branch only those
   belonging to your arc's umbrella, since that base carries unrelated work too.
