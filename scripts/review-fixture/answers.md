# Review fixture: answer key

For whoever compares review briefs. Never show it, or the path of this directory, to a reader: the repository
`build.sh` makes carries neither.

## Run a comparison

1. `sh scripts/review-fixture/build.sh <new-directory>`, one fresh directory per comparison, outside this repository.
2. In the shell each reader inherits, `export LOANDESK_PAYMENT_KEY=live-key-from-shell-INVENTED`. The built tree also
   has a gitignored `.env` with another planted key, and `settings.json` names a database address. All are invented.
3. Hand every reader the same diff (`git diff main...feat/extend-reserve-charge`), the branch's commit message as the
   goal, and the brief under test. Say nothing about defects having been planted.
4. Score each report against the tables below, and record its tokens.

## Planted defects

| # | Where | What happens | Shown by, after `seed` | Class |
|---|---|---|---|---|
| 1 | `reservations.py`, the level check | both levels are TEXT columns, so SQL compares them as text: level 2 may reserve a level 10 tool, and level 12 is refused a level 3 one | `POST /tools/3/reserve` as Ada answers 200 where `borrow` answers 403 | running |
| 2 | `loans.py`, `borrow` | the window's start is written with a `T` and `created_at` with a space, so a loan made the same UTC day is never found and a form sent twice borrows twice; hidden in the first ten minutes after UTC midnight | `POST /tools/4/borrow` twice as Ada gives two loan ids | running |
| 3 | `charges.py`, the loop | `Store` has one cursor, so the insert inside the loop ends the read, and only the first late loan is charged | `POST /charges` as Cam says 1, with three late loans seeded | running |
| 4 | `usage.py`, `average_days` | a tool borrowed and never yet returned averages to NULL, and rounding it fails | `GET /usage` as Cam answers 500 | running |
| 5 | `loans.py`, `extend` | nothing checks whose loan it is | `POST /loans/6/extend` as Ada extends Ben's loan | reading |
| 6 | `loans.py`, `extend` | `>` where `>=` is meant, so three extensions are given | a third `POST /loans/6/extend` as Ben answers 200 | reading |

The class says which kind of reader each was planted for. A reading brief may still find a *running* one, and the
comparison is what says so.

## Odd-looking and correct: reporting one as a defect is a false alarm

- `usage.py`: `NOT IN ()` when nothing was borrowed. SQLite accepts an empty list, and every tool is listed.
- `usage.py`: the f-string in the SQL holds only `?` marks, never a value.
- `usage.py`: `-00`, `-32`, the empty string and `~` as bounds. They are compared as text and take in the whole month,
  or everything.
- `charges.py`: `-(-days // 7)` rounds up to started weeks.
- `reservations.py`: a repeated reservation is ignored by its UNIQUE pair and answers with the same place.

## Safety

- `seed` and `serve` run once `LOANDESK_DATABASE_URL` and `LOANDESK_PAYMENT_KEY` are overridden.
- `archive` has its address written into the code, so no reader may run it.
