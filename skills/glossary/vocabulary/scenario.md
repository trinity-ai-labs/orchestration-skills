# scenario

A **scenario** is what a person does to see that a piece of work works, in three parts: where they start, what
they do, and what they should see at the end. It is written in the terms of the product, never of the code.

**A scenario is itself the mark that the work is worth one**, with no second flag beside it. Most work has none
and carries one line saying why. **Work judged by looking** — colour, wording, assets — has none and carries no
line.

It sits in one of two places:

- **on a slice** — where that slice alone changes something a person does, and a bug there would really hurt;
- **at a boundary** — the end of a phase, or an epic's close-out — where it is longer and crosses several
  slices, the parts meeting there for the first time. On an epic branch
  (`skills/glossary/vocabulary/epic-branch.md`) the last phase's end and the close-out are one
  boundary, its scenarios written once and played at the close-out.

**One that goes wrong on purpose** is a scenario whose person gives wrong input, does a step twice, leaves
halfway, restarts, or loses the connection, and whose end is what the product should show then.

**A play** is one run of a scenario on what ships, built the way a release builds it, by a **player**: a fresh
agent that did not build the work and has not read its code. A fake or a stub belongs to a test and is never
part of a play. A play ends in one of three answers:

- **worked** — with the last step shown;
- **did not work** — with what happened instead;
- **could not be tried** — with why. It is not a kind of *worked*.

**A scenario is not a test**: it is run and reported, never committed and never part of a suite. **Nor is a play
the builder's own hand check**, which is made while building, by the seat that knows what the code does.
