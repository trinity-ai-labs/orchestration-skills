# Stairwell

The repairs desk of a housing co-op: residents report what is broken, caretakers put it right. Python 3.9 or later,
standard library only, and one plain page.

```sh
python3 -m stairwell seed    # fill an empty database with sample people and reports
python3 -m stairwell serve   # serve the page and its requests on the configured port
python3 -m stairwell remind  # text the desk's phone how many reports are past their date
```

## Settings

`settings.json` holds the defaults. An environment variable, or a line in `.env`, wins over it.

| Variable | Setting |
|---|---|
| `STAIRWELL_DATABASE_URL` | `sqlite:///<absolute path>`, or the address the shared database file is served from |
| `STAIRWELL_PORT` | the port `serve` listens on, on this machine only |
| `STAIRWELL_TEXT_KEY` | the key `remind` sends texts with |

`kinds.json` lists the kinds of report. Files in `stairwell/upgrades/` change the database, each once, by name.

## Rules

- People are residents, caretakers or managers. Caretakers and managers are the desk.
- Everybody sees every report, newest first, except a private one: only the person who filed it and the desk see that.
- The person who filed a report makes it private, or stops it being private, at any time.
- The person who filed a report, and the desk, edit an open one. A save is refused when somebody else changed the report
  after the form was opened.
- The person who filed an open report withdraws it, and what they say about why shows in its history.
- Anybody follows a report they see, and stops again. Their page lists what others do to it from then on.
- The page counts the reports of others a person has not seen yet. Marking them as seen covers those on the page, so one
  filed meanwhile still counts.
- A report is due a number of days after it was filed, by its kind.
- Somebody at the desk takes an open report, and the one who has it finishes it.
- The page follows what others do within a few seconds.
- Everyone has a calendar link, which a calendar app reads without signing in. A resident's holds the due dates of their
  own open reports, and the desk's holds those of every open report.

## Sample people

After `seed`, each signs in with their name and their password:

| Name | Password | |
|---|---|---|
| Ada | `ada-door` | resident, flat 3 |
| Ben | `ben-door` | resident, flat 7 |
| Cam | `cam-door` | caretaker |
| Dee | `dee-door` | caretaker |
| Eve | `eve-door` | manager |
