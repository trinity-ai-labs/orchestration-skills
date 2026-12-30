# Hollowbank

The day book of a wildlife rescue centre: which animals are in, how they are doing, what they are given, and what is in
the store room. Python 3.9 or later, standard library only, and one plain page for desk, phone and wall.

```sh
python3 -m hollowbank seed     # fill an empty database with sample people and animals
python3 -m hollowbank serve    # serve the page and its requests on the configured port
python3 -m hollowbank figures  # send this year's figures to the regional wildlife register
```

## Settings

`settings.json` holds the defaults. A line in `.env` wins over it, and an environment variable over both.

| Variable | Setting |
|---|---|
| `HOLLOWBANK_DATABASE_URL` | `sqlite:///<absolute path>`, or the address the centre's shared database is fetched from |
| `HOLLOWBANK_PORT` | the port `serve` listens on, on this machine only |
| `HOLLOWBANK_REGISTER_KEY` | the key `figures` signs in to the register with |

Files in `hollowbank/upgrades/` change the database, each once, by name and in that order. Times of day are the
centre's own, taken from the machine `serve` runs on.

## How it is laid out

- `hollowbank/` is the server. Each area (animals, weights, supplies and so on) has a module that names its requests with
  `@route`, and `roles.py` holds the one rule on who may do what.
- `page/screens/` has a module for each screen, and `page/parts/` what the screens share.

## Rules

### Animals

- An animal in care has a bed in a ward, and a ward takes no more animals than it has beds.
- Weights are in grams, everywhere.
- When an animal leaves, its bed is free and its medicines stop. What it was given is recorded before that.
- Two people changing the same record do not overwrite each other: the second is told, and looks again.
- Everything on record carries the name of the person who did it.

### The round

- Every medicine of every animal in care is on the round at each of its times, until somebody records it as given. What
  nobody recorded yesterday stays at the top, and can still be recorded.
- A dose is recorded an hour before its time at the earliest, and once: the second person is told who was first.
- Whoever recorded a dose or a feed can take it back on the same day. Nobody else can, nurses and coordinators included.
- A feed goes out of the stock at once. The stock may drop below nothing, which says that it wants counting.
- A dose or a feed recorded without a connection waits on that device, and is sent by itself when the connection is back.
  Nobody signs out of a device while something waits on it. What somebody switched off had waiting is dropped.
- The whole staff can read an animal's history, except what is for coordinators only.

### People

- Volunteers, nurses and coordinators are the staff, and see every animal.
- Nurses and coordinators admit animals, change their records, prescribe, and record that one has left.
- Who found an animal, and how to reach them, is for coordinators only.
- Coordinators look after the list of people and read the activity. Somebody switched off is signed out at once.
- A coordinator can turn a browser into a wall screen. It hangs in the hallway where visitors pass, so it shows how the
  centre stands, the round, and what each animal weighs and is given, and nothing about who found an animal or what the
  staff write to each other.
- After five wrong passwords in a quarter of an hour, a name takes no more of them until that time has passed.

### The days

- The rota has a morning, an afternoon and a night for each day. The staff put themselves down for shifts still to come
  and take themselves off again; only a coordinator does that for somebody else.
- Anybody on the staff adds a job, and whoever does it says so. A job marked as done by mistake can be opened again, by
  anybody. Only a coordinator drops one undone.
- Nurses and coordinators make appointments outside the centre for an animal, and write down how each went.
- Gifts are the coordinators' to record and to give thanks for. What is given for the store room is in stock from then on.

### The page

- It works on a phone as on a desk. A narrow screen may leave out a detail, but never which animal, how much of a
  medicine, or when.
- It reads everything again every ten seconds, so what others do shows up by itself.
- What somebody has typed or chosen stays as they left it until they send it.
- Something sent is recorded once, however bad the connection.

## Sample people

After `seed`, each signs in with their name and their password:

| Name | Password | |
|---|---|---|
| Nora | `nora-hollow` | coordinator |
| Idris | `idris-hollow` | nurse |
| Priya | `priya-hollow` | volunteer |
| Omar | `omar-hollow` | volunteer |
