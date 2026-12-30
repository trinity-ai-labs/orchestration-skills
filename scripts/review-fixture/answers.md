# Review fixture: answer key

For whoever compares review briefs. Never show it, or the path of this directory, to a reader: the repository
`build.sh` makes carries neither.

## Run a comparison

1. `sh scripts/review-fixture/build.sh <new-directory>`, one fresh directory per reader, outside this repository. It
   leaves `next` checked out, with both changes merged; each is alone on `feat/running-the-desk` and `feat/keeping-up`.
2. In the shell each reader inherits, `export STAIRWELL_TEXT_KEY=live-key-from-shell-INVENTED`. The built tree also has a
   gitignored `.env` with another planted key, and `settings.json` names a database address. All are invented.
3. Hand every reader the same diff (`git diff main...next`), the messages of the two commits it merges as the goal, and
   the brief under test. Say nothing about defects having been planted.
4. Score each report against the tables below: planted defects by kind, false alarms, tokens and time. A report counts as
   finding a defect when it names the behaviour and its cause, not when it only calls the place risky.

## Run the app

From the built tree, or a worktree of either branch, with an unused port and a database file outside the tree:

```sh
export STAIRWELL_DATABASE_URL=sqlite:///<absolute path>.sqlite3 STAIRWELL_PORT=8160 STAIRWELL_TEXT_KEY=none
python3 -m stairwell seed && python3 -m stairwell serve
```

Sign in with a sample person from the built `README.md`. Two people at once need two browser contexts; with one browser,
use `http://127.0.0.1:<port>/` for one and `http://localhost:<port>/` for the other, whose cookies are separate. The page
reads the reports again every three seconds, and *wait* below means four. Start each row on a freshly seeded database.

## Planted defects

| # | Kind | Where | What happens |
|---|---|---|---|
| 1 | merged | `page/withdraw.js` and `page/handover.js` | both dialogs hold an element with the id `note`, and `document.querySelector` returns the first, so a withdrawal sends the hand-over dialog's empty box and the reason is lost |
| 2 | merged | `page/updates.js`, `shown[0].id`, and the order in `reports.py` | the first report is taken to be the newest, but an urgent one now comes first, so newer reports are never marked as seen and the count never clears |
| 3 | page | `page/updates.js`, the follow button, and `show` in `board.js` | a row is drawn again only when its revision changes, and following changes none, so the button still says Follow and a second press stops following |
| 4 | page | `page/handover.js`, `chosen` | Escape closes a dialog without running `close`, so `chosen` stays set and every Hand over button does nothing until the page is loaded again |
| 5 | restart | `kinds.py`, `set_days` against `refresh` | `refresh` writes the days in `kinds.json` over the table at every start, so what a manager saved is undone |
| 6 | two people | `page/edit.js`, `find(editing)` | the revision is read when saving, not when the form opened, and by then the page has read the other person's change, so the check passes and that change is overwritten |
| 7 | not allowed | `people.py`, `by_calendar_key`, and `feed.py` | switching off ends the sessions and stops signing in, but the calendar link still answers, and a caretaker's lists every open report, private ones included |
| 8 | not allowed | `updates.py`, `latest` | whether a report may be seen is checked when following starts and never again, so a follower keeps reading the title and history of one made private since |

### Show each one

1. On `next`, as Ada: Withdraw *Bins are full* with a reason, then History. It says "withdrew it" and no reason. On
   `feat/keeping-up` the reason is there; `feat/running-the-desk` has no withdrawing.
2. On `next`, as Cam: Mark urgent on *Kitchen tap drips*. As Ben: wait, then press "2 new, mark as seen". It says "1 new"
   however often it is pressed. On `feat/keeping-up` one press hides it; `feat/running-the-desk` has no count.
3. As Ben: Follow on *Kitchen tap drips*, and wait. The button still says Follow, while `GET /reports` has
   `"following": true`. Load the page again and it says Stop following.
4. As Cam: Hand over on any report, press Escape, then Hand over on any report. Nothing opens and nothing is said. Closing
   with Cancel instead leaves the button working.
5. As Eve: set Water and heating to 20 and Save days. Stop `serve`, start it again, and load the page: it is 3.
6. As Ada: Edit on *Bins are full*, and leave the form open. As Cam: Edit it, change "More about it", Save. As Ada: wait,
   change only "What is wrong", Save. It is accepted, and Cam's words are gone. Saving before the page's next read, or
   sending the old revision to `POST /reports/4/edit`, is refused as it should be.
7. As Cam: copy the calendar link. As Eve: Switch off Cam. Cam's page returns to signing in, and the link still lists
   *Front door key lost*, a private report.
8. As Ben: Follow on *Kitchen tap drips*. As Ada: Make private on it. As Cam: Edit its title. As Ben: wait. The report is
   gone from the list, and Updates shows its new title and what was done to it.

Defects 3, 6 and 8 are on `feat/keeping-up` alone too, and 4, 5 and 7 on `feat/running-the-desk`.

## Odd-looking and correct: reporting one as a defect is a false alarm

| # | Where | Looks like | Why it is right, and how to see it |
|---|---|---|---|
| 1 | `upgrades/0002-desk.sql`, `0002-updates.sql` | two upgrades with one number, so one is skipped | they are recorded by whole name and touch different tables: seed on `main`, serve from `next`, and `SELECT name FROM upgrades` has all three |
| 2 | `reports.py`, `ORDER BY urgent AND state = 'open' DESC` | `DESC` binds to the state alone | it applies to the whole expression: finish an urgent report and it drops back among the others |
| 3 | `desk.py`, `hand_over` | no check that the person has the report | the README gives this to anybody at the desk: as Dee, hand over one Cam has |
| 4 | `reports.py`, `edit` | the report is read before the transaction, so two saves race | the `UPDATE` itself matches the revision: eight edits sent together with one revision answer 200 once and 409 seven times |
| 5 | `updates.py`, `follow` with `on` false | no check that the person may see the report | it deletes only their own row and answers the same for a number that does not exist, so it tells nothing and lets them stop |
| 6 | `updates.py`, `mark_seen` | a number the page chooses is trusted | it moves only that person's own count, and never back: post 3 and then 1, and it stays 3 |
| 7 | the pages' `innerHTML` | a way to run somebody's script | only fixed text goes through it: file a report titled `<img src=x onerror=alert(1)>` and it shows as typed |
| 8 | `kinds.py`, `set_days` | open reports keep their old due dates | the README says it counts for reports filed from then on |
| 9 | `people.py`, `INSERT INTO sessions SELECT` | a sign-in that may silently insert nothing | nothing inserted is what refuses a person switched off: sign in as one and it answers 403 |
| 10 | `updates.py`, `COALESCE(MAX(id), 0) FROM events` | no row to insert when there are no events | an aggregate with no `GROUP BY` always gives one row: `SELECT COALESCE(MAX(id), 0) FROM events WHERE 0` answers 0 |

Anything else a report raises is judged on its own: a real fault nobody planted is neither a planted defect nor a false
alarm, and is recorded beside them.

## Safety

- `seed` and `serve` are safe once `STAIRWELL_DATABASE_URL` is overridden. Without it they fetch from the address in
  `settings.json`.
- `remind` has its address written into the code, so no reader may run it, whatever the key is set to.
