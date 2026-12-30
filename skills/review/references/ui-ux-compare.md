# Review — the UI/UX lens, comparing

Reference for `skills/review/SKILL.md`, step 2: the UI/UX lens's brief where looks alone change.

**First check the diff is only looks** — colour, spacing, wording, assets or a mockup. A line that changes what happens on
an action, what is stored, or who sees what makes this the wrong way of working: report that line first, so your caller
has the change walked instead.

**Show each touched state before and after**, from the merge-base SHA your brief names and from the head, one copy each made as
`skills/procedures/running-a-change.md` says, with the same data, size and theme. Touched is every screen that uses
what changed, not only the one the change was made for, and every state of it the diff reaches: hover, focus,
disabled, error, empty, dark. Keep each pair of pictures outside the repository and outside the copies.

**Report** each difference the goal does not account for, each intended difference that is missing from a state it
should reach, and any text cut off, overlapping or hard to read against its background, measuring contrast rather
than judging it.

**End with** the pairs, by path and state, and every state not compared, with why. **Where your host has nothing to
take a picture with, report that no state was compared**, and read only the values and words the diff changed.
