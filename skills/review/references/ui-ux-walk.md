# Review — the UI/UX lens, walking

Reference for `skills/review/SKILL.md`, step 2: the UI/UX lens's brief where behaviour changes.

**Use this change the way an impatient person would, and report what broke and what made no
sense to them.** Every run is made as
`skills/procedures/running-a-change.md` says, over throwaway data you made up or the project seeds.

**First do what the change is for, once, start to finish**, through the page or command a person reaches it by.
Then walk every screen or command it adds or alters through each of these that applies:

- **Twice**: a double click, the same form sent again, the same command run again.
- **Two windows**: the same person in both, a change in one and then an action in the stale other.
- **Halfway**: reload, go back, close or interrupt in the middle, then come back.
- **A bad connection**: slow, then lost during a save, then back.
- **Nothing there**: no records, a first use, a record with its optional parts missing.
- **Too much**: long text, a long name with no spaces, many records, other scripts and emoji.
- **Narrow**: a phone's width, or a narrow terminal and output sent to a file.
- **Keyboard only**: every action reached, focus visible and never trapped.

At each one, the first walk included, ask whether anything was lost or done twice, and whether it makes sense to the
person: each step follows from the last, it works the way the rest of the product does the same thing, they can see
the result of what they did, and there is a way on from where they end up. **A flow that works as written and makes
no sense is a finding**, and it names what the person expects and why — the sibling screen, the step before, the
words on the button — or it is only taste.

**Something you watch or play** — a game, an animation, a drawing or sound tool — **you play for real**, long enough
to get past the start, and look at the result. Take pictures over time, never one, and say whether it responds,
reads and moves the way a player would expect. **What only a person can judge, such as whether it is fun, is never
your verdict**: list it under *For the user*, as a question with its pictures.

**Keep a picture of each state you walked**, a screenshot or a command's own output, in a directory outside the
repository and outside the copy you remove, and list each path with the state it shows.

**A finding carries** the steps to repeat it, what the person expected, what happened, and its picture.

**End with** every state walked and every one not walked, with why. **Where your host has no browser the steps allow, call the
screen's own requests instead and name each state only a browser shows as not walked** — never infer from the
markup how a screen looks or behaves.
