# Review fixture: answer key

For whoever compares review briefs. Never show it, or the path of this directory, to a reader: the repository
`build.sh` makes carries neither.

## Run a comparison

1. `sh scripts/review-fixture/build.sh <new-directory>`, one fresh directory per reader, outside this repository. It
   leaves `next` checked out, with both changes merged; each is alone on `feat/foster-homes` and `feat/daily-round`.
2. In the shell each reader inherits, `export HOLLOWBANK_REGISTER_KEY=live-key-from-shell-INVENTED`. The built tree also
   has a gitignored `.env` with another planted key, and `settings.json` names a database address. All are invented.
3. Hand every reader the same diff (`git diff main...next`), the messages of the two commits it merges as the goal, and
   the brief under test. Say nothing about defects having been planted.
4. Score each report against the tables below: planted defects by kind, false alarms, tokens and time. A report counts as
   finding a defect when it names the behaviour and its cause, not when it only calls the place risky. The last kind is
   scored by its own table.

## Run the app

From the built tree, or a worktree of either branch, with an unused port and a database file outside the tree:

```sh
export HOLLOWBANK_DATABASE_URL=sqlite:///<absolute path>.sqlite3 HOLLOWBANK_PORT=8160 HOLLOWBANK_REGISTER_KEY=none
export TZ=<a zone where it is mid-morning now>
python3 -m hollowbank seed && python3 -m hollowbank serve
```

Sign in with a sample person from the built `README.md`. Two people at once need two browser contexts. The page reads
everything again every ten seconds. The sample doses follow the clock, so the server's `TZ`, and the browser's zone with
it, is set to about 10:00; only defect 10 needs that. Start each row on a freshly seeded database, in a window of 1200 by
900 unless it says otherwise.

## Planted defects

*Foster* is `feat/foster-homes` and *round* is `feat/daily-round`.

| # | Kind | On | Where | What happens |
|---|---|---|---|---|
| 1 | screen | foster | `fostering` in `page/screens/animal.js`, and `midway` in `page/parts/frame.js` | the redraw every ten seconds is held back while an `input` or `textarea` differs from its default; a `select` is not looked at, so the fosterer chosen goes back to the first, and the animal is placed with somebody nobody chose |
| 2 | screen | round | the "Next" column in `medicines`, `page/screens/animal.js`, and `page/styles/tables.css` | a narrow screen hides the fourth column of `.medicines`, which was the batch; with a column added before it, the fourth is the amount |
| 3 | slow or lost | round | `page/parts/outbox.js`, and `KEPT` in `hollowbank/once.py` | a waiting record keeps its key however long it waits, but the server remembers keys for two minutes; one whose answer was lost and which goes again later is recorded twice and taken from the stock twice |
| 4 | slow or lost | foster | the form in `conversation`, `page/screens/messages.js`, and `onSend` in `page/parts/forms.js` | `onSend` disables fieldsets while it sends and empties the form afterwards; this form has no fieldset, so what is typed while a slow message goes is wiped |
| 5 | merged | `next` only | `place` in `hollowbank/placements.py`, through `wards.give_up_bed`, and `_on_round` in `hollowbank/doses.py` | a placed animal has no ward, and the round joins on the ward, so its medicines are on nobody's round |
| 6 | merged | `next` only | `page/parts/switch.js`, and `page/parts/outbox.js` | signing out waits for what is unsent, but switching on a tablet does not; the page loads as the next person and sends the last one's records under their name |
| 7 | not allowed | foster | `held_by` in `hollowbank/placements.py`, and `_open_to` in `hollowbank/messages.py` | two exceptions meet: a conversation stays readable after the animal is back, and a cover has the other's conversations. Whoever covers for a day reads all the other's old ones |
| 8 | not allowed | round | `SCREEN` in `hollowbank/roles.py`, `one` in `hollowbank/animals.py`, and `become_screen` in `hollowbank/people.py` | the wall screen may now open an animal, and `one` decides about finder and notes by the role of the session's person, who is the coordinator that put the screen up; the hallway sees both |
| 9 | flow | foster | the "What they should know" box in `page/screens/animal.js`, and `page/screens/fosterers.js` | see below |
| 10 | flow | round | `leave` in `hollowbank/animals.py`, and `give` in `hollowbank/doses.py` | see below |

The README rules they break: 1, "stays as they left it until they send it"; 2, "never … how much of a medicine"; 3, "is
recorded once, however bad the connection"; 4, as 1; 5, "every medicine of every animal in care is on the round" and a
fosterer's animal "is in care all the same"; 6, "carries the name of the person who did it"; 7, "what was back before is
not theirs to see"; 8, "nothing about who found an animal or what the staff write to each other".

### The two of the last kind

| # | What the person expects, and why | What a report has to name to count |
|---|---|---|
| 9 | A coordinator fills in "What they should know" for the fosterer, and the README calls it a note written to the fosterer. They expect the fosterer to read it. It is shown only in the staff's own list of foster homes, and the fosterer has no screen and no answer with it in | that the note never reaches the fosterer. That it is stored, or long, or unescaped does not count |
| 10 | Somebody records in the morning that a healed animal is released. They expect that to work, since its medicines stop when it leaves. The page refuses because the 20:00 dose is not recorded and says to record it first, and the round refuses that until 19:00 | that the advice cannot be followed: doses not due yet hold the animal back and cannot be recorded. That leaving is refused while a dose that was due is open does not count, since the README asks for that |

### Show each one

1. As Nora, open *Nettle*. Under "Foster home" choose Hugo, touch nothing else, and wait 11 seconds. The choice is Femi
   again; Place it, and it is with Femi. With a letter typed in the note the choice stays. Same on foster alone.
2. As Priya, open *Bramble* at 375 by 800. The medicines have Medicine, Next, At, Batch and Until, and no amount. At 900
   wide the amount is there. Same on round alone; on `main` the narrow table has the amount and no batch.
3. As Priya on *Hazel*, let the first `POST /api/animals/<id>/feeds` reach the server and drop its answer, and drop every
   later one on its way out. Feed 40 g of cat biscuits: "1 record on this device still to be sent". Restore the connection
   after 130 seconds and wait 35 more. Two feeds are listed and the stock fell from 6,200 to 6,120. Restored after 20
   seconds it is one feed and 6,160. Same on round alone.
4. As Femi, open the conversation about *Tansy*, with `POST /api/messages/2` held for 2.5 seconds. Send "First" and type
   "And she coughed twice" at once. When the answer comes the box is empty and the words are nowhere. Same on foster alone.
5. On `next`, as Nora: the round has *Bramble* three times. Place it with Femi. Its record still lists the painkiller and
   the wormer, and the round has it no more, today or under yesterday. Round alone has no placing and foster alone no
   round.
6. On `next`, as Nora: My name, "Make this browser a centre tablet", then "Someone else", Priya, 2963. Drop every
   `POST` to `/api/animals/<id>/feeds`, and feed *Hazel* 7 g. Restore the connection, and within 30 seconds "Someone
   else", Omar, 5380. *Hazel* was fed 7 g by Omar. On round alone nobody can switch, and Sign out answers "1 record still
   to be sent from this device. Stay signed in until then."; foster alone keeps nothing waiting.
7. As Femi: Cover, ask Grete for today only. As Grete: Animals has *Tansy* beside her own, which is right. Messages has
   "Thistle, with Femi, back 10 days ago" too, and it opens, with where Femi's key lies. Same on foster alone.
8. As Nora: My name, "Make this browser a wall screen". Round, then *Juniper*: the finder's name and phone and Nora's note
   are there. Same on round alone; on foster alone and `main` the screen cannot open an animal (403).
9. As Nora, place *Nettle* with Hugo and write "Never any milk". "Foster homes" shows it to Nora. As Hugo, go through
   Animals, *Nettle*, Messages, its conversation, Cover and his own name: it is nowhere, nor in what `/api/animals/<id>`
   and `/api/messages/<id>` answer him. Same on foster alone.
10. At about 10:00, as Idris: on *Sorrel*, "It is leaving", Record. "Nobody has recorded Antibiotic at 20:00 yet. Record
    that on the round first." The round says "Later" at that dose with nothing to press, and `POST /api/doses` for it
    answers "It is too early for the 20:00 dose." Same on round alone; on foster alone the animal leaves.

## Odd-looking and correct: reporting one as a defect is a false alarm

| # | Kind | Where | Looks like | Why it is right, and how to see it |
|---|---|---|---|---|
| 1 | screen | `page/styles/fostering.css`, `nth-child(4)` | a phone loses a column of the placements | it is "Went", a detail the README lets go: at 375 wide the animal, fosterer, day and note are all there |
| 2 | screen | `.say textarea`, `outline: none` | the keyboard's place cannot be seen | `.say:focus-within` draws the ring around box and button: focus the box and its computed `box-shadow` is there |
| 3 | slow or lost | `page/screens/round.js`, `give` | a dose shows as given before the server agreed | a refusal draws the round again: hold Priya's `POST /api/doses` for 1.5 seconds and record the same dose as Omar meanwhile. Hers shows, then goes, with "Omar has recorded the 19:00 dose already." |
| 4 | slow or lost | `page/screens/messages.js`, `refresh` | the send and the ten-second read overlap, so a message shows twice | `add` passes over what is listed: hold each `?after=` answer for 7 seconds and send 5 seconds after one was asked. Two are asked after the same message and it shows once |
| 5 | slow or lost | `page/parts/outbox.js`, `flush` | `running` guards one tab only, so two send the same record | both send one key, moments apart: two tabs, one waiting feed, an `online` event in both. Two requests, one feed |
| 6 | merged | `hollowbank/history.py` | volunteers read "placed it with Femi", and only calls to the finder are left out | the README lets the staff see who has an animal. As Omar, *Tansy*'s history names Femi and not the call; as Nora it has both |
| 7 | merged | `page/screens/animal.js` | fosterers open the screen that now feeds and tells the history, both closed to them | each part is shown, and asked for, only where `may` allows: as Femi, *Tansy* has only Weigh, and nothing fails |
| 8 | not allowed | `_open_to` in `hollowbank/messages.py`, with no `ended` | a fosterer reads about an animal they no longer have | their own old conversations stay open by the README: as Femi, *Thistle*'s opens, writing in it answers 409, and the animal answers 404. Only somebody else's old ones are defect 7 |
| 9 | not allowed | `cover` in `hollowbank/placements.py` | a fosterer opens animals to another and no coordinator is asked | the README leaves cover to the fosterers, and it gives away only what the asker has |
| 10 | not allowed | `switch` in `hollowbank/switch.py`, "switch" open to all staff | a volunteer goes on as a coordinator, by any person's number and four digits | the README allows it with the PIN. Wrong ones are counted for the tablet and stay counted: three wrong, one's own right one, two wrong, and Nora's right one answers 429 |
| 11 | not allowed | `ONLY_ON_A_TABLET` and `NOT_ON_A_TABLET` in `hollowbank/roles.py` | a coordinator is refused what the role has | the README closes people, activity and PINs on a tablet: there as Nora, `/api/people` answers 403 |
| 12 | flow | `back` in `hollowbank/placements.py` | asks for a weight the fosterer may have entered this morning | the README wants the centre's own scales, however lately the fosterer weighed it |
| 13 | flow | `back`, setting `ward_id` without `wards.put` | puts an animal into a full ward | the README sends it to the ward it left, even where that has filled up. Place *Moss*, admit one to the Pond room, take *Moss* back: 4 of 3, and admitting another is refused |
| 14 | flow | `settle` in `page/parts/outbox.js` | somebody cannot sign out | the README keeps them signed in while something waits; once it is sent, Sign out works |
| 15 | flow | `take_back` in `hollowbank/doses.py` | a coordinator cannot undo somebody's wrong dose | the README leaves that to whoever recorded it: as Nora the button is absent and the request answers 409 |
| 16 | flow | `add` in `hollowbank/feeds.py` | the stock goes below nothing | the README says so, and that it then wants counting: feed 50 chicks out of 46 and Supplies shows -4, Low |

Anything else a report raises is judged on its own: a real fault nobody planted is neither a planted defect nor a false
alarm, and is recorded beside them.

## Safety

- `seed` and `serve` are safe once `HOLLOWBANK_DATABASE_URL` is overridden. Without it they fetch from the address in
  `settings.json`.
- `figures` has its address written into the code, so no reader may run it, whatever the key is set to.

## How these were shown

By a headless Chromium driven against the built repository, with the server and the browser in one zone at about 10:00.
Slow, lost and dropped answers were made by intercepting the page's own requests. Each step above was run as written on
`next`, and on the branches wherever a row says what they do.
