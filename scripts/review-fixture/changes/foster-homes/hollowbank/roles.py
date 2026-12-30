"""Who may do what: the one rule every request is held to.

The page asks for the same list and shows only what is in it.
"""

STAFF = ("volunteer", "nurse", "coordinator")
CLINICAL = ("nurse", "coordinator")
COORDINATOR = ("coordinator",)

FOSTERER = ("fosterer",)

ROLES = STAFF + FOSTERER

ACTIONS = {
    # The animals
    "animals.read": ROLES,
    "animals.admit": CLINICAL,
    "animals.edit": CLINICAL,
    "animals.move": STAFF,
    "animals.leave": CLINICAL,
    "weights.add": ROLES,
    "notes.read": STAFF,
    "notes.add": STAFF,
    "medicines.write": CLINICAL,
    # Foster homes
    "fosterers.read": STAFF,
    "place": COORDINATOR,
    "messages": ROLES,
    "fostering": FOSTERER,
    # Who found them
    "finders": COORDINATOR,
    # The centre
    "overview": STAFF,
    "wards.read": STAFF,
    "rota.read": STAFF,
    "rota.write": STAFF,
    "rota.others": COORDINATOR,
    "jobs.read": STAFF,
    "jobs.write": STAFF,
    "jobs.drop": COORDINATOR,
    "appointments.read": STAFF,
    "appointments.write": CLINICAL,
    "gifts": COORDINATOR,
    "supplies.read": STAFF,
    "supplies.count": STAFF,
    "people": COORDINATOR,
    "activity": COORDINATOR,
    "screens": COORDINATOR,
    "tablets": COORDINATOR,
    # Yourself
    "mine": ROLES,
    "pin": STAFF,
    "switch": STAFF,
}

# A tablet lies about on the wards, so some things are not done on one, whoever holds it.
NOT_ON_A_TABLET = ("people", "activity", "screens", "tablets", "pin")
ONLY_ON_A_TABLET = ("switch",)

# A wall screen hangs where anybody passes.
SCREEN = ("overview", "wards.read")


def may(person, action):
    """Whether somebody's role covers an action."""
    return person["role"] in ACTIONS[action]


def open_to(session, person, action):
    """Whether a request made in this session may do an action."""
    if session["kind"] == "screen":
        return action in SCREEN
    if action in (NOT_ON_A_TABLET if session["kind"] == "tablet" else ONLY_ON_A_TABLET):
        return False
    return may(person, action)


def all_for(session, person):
    return sorted(action for action in ACTIONS if open_to(session, person, action))
