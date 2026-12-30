"""Who may do what: the one rule every request is held to.

The page asks for the same list and shows only what is in it.
"""

STAFF = ("volunteer", "nurse", "coordinator")
CLINICAL = ("nurse", "coordinator")
COORDINATOR = ("coordinator",)

ROLES = STAFF

ACTIONS = {
    # The animals
    "animals.read": STAFF,
    "animals.admit": CLINICAL,
    "animals.edit": CLINICAL,
    "animals.move": STAFF,
    "animals.leave": CLINICAL,
    "weights.add": STAFF,
    "notes.read": STAFF,
    "notes.add": STAFF,
    "medicines.write": CLINICAL,
    # Who found them
    "finders": COORDINATOR,
    # The round
    "round.read": STAFF,
    "doses.give": STAFF,
    "feeds.read": STAFF,
    "feeds.add": STAFF,
    "history": STAFF,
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
    # Yourself
    "mine": ROLES,
}

# A wall screen hangs where anybody passes.
SCREEN = ("overview", "wards.read", "round.read", "animals.read")


def may(person, action):
    """Whether somebody's role covers an action."""
    return person["role"] in ACTIONS[action]


def open_to(session, person, action):
    """Whether a request made in this session may do an action."""
    if session["kind"] == "screen":
        return action in SCREEN
    return may(person, action)


def all_for(session, person):
    return sorted(action for action in ACTIONS if open_to(session, person, action))
