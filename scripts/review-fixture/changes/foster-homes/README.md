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

- An animal in care has a bed in a ward or is in a foster home. A ward admits no more animals than it has beds.
- Weights are in grams, everywhere.
- When an animal leaves, its bed is free and its medicines stop.
- Two people changing the same record do not overwrite each other: the second is told, and looks again.
- Everything on record carries the name of the person who did it.

### People

- Volunteers, nurses and coordinators are the staff, and see every animal.
- Nurses and coordinators admit animals, change their records, prescribe, and record that one has left.
- Who found an animal, and how to reach them, is for coordinators only.
- Coordinators look after the list of people and read the activity. Somebody switched off is signed out at once.
- A coordinator can turn a browser into a wall screen. It hangs in the hallway where visitors pass, so it shows how the
  centre stands and nothing about who found an animal or what the staff write to each other.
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

### Foster homes

- An animal that no longer needs the centre itself can stay with a fosterer. It is in care all the same: its record and
  its medicines go on, and only its bed is free for another.
- A coordinator places an animal with a fosterer who has room, until a day, and writes the fosterer a note on what it needs.
- An animal that comes back is weighed on the centre's own scales, however lately the fosterer weighed it, and goes to the
  ward it left, even where that has filled up meanwhile.
- The staff see who has an animal. A fosterer sees those they have now and no others: the record, the medicines and the
  weights, which they add to, and never what the staff write to each other.
- Each placement has a conversation between the fosterer and the staff. Once the animal is back nobody adds to it, and
  both sides can still read it.
- Fosterers cover for each other and arrange that themselves. For those days, the one who covers sees and weighs the
  animals the other has at home, and has their conversations. What was back before is not theirs to see.

### Tablets

- A coordinator can turn a browser into a centre tablet, which goes from hand to hand. Anybody on the staff with a PIN,
  coordinators too, goes on under their own name with it, and the one before is signed out by that.
- A tablet takes five wrong PINs in a quarter of an hour, whoever they were for, and then none until that has passed.
- On a tablet nobody looks after people, reads the activity or sets a PIN, whatever their role.

## Sample people

After `seed`, each signs in with their name and their password:

| Name | Password | |
|---|---|---|
| Nora | `nora-hollow` | coordinator |
| Idris | `idris-hollow` | nurse |
| Priya | `priya-hollow` | volunteer |
| Omar | `omar-hollow` | volunteer |
| Femi | `femi-hollow` | fosterer |
| Grete | `grete-hollow` | fosterer |
| Hugo | `hugo-hollow` | fosterer |

On a tablet, Nora's PIN is 4071, Priya's 2963 and Omar's 5380.
