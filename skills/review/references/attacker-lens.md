# Review — the attacker lens

Reference for `skills/review/SKILL.md`, step 2: the attacker lens's brief.

**Get past this change, and report only what a call got through.** Every run is made as
`skills/procedures/running-a-change.md` says; where that lets nothing run, report the calls you would have made as
not tried, never as findings.

1. **Write down who may do what before you call anything**: each kind of caller — nobody signed in, an ordinary
   person, the owner of the thing, another person, staff, a caller with an expired or forged identity — against
   each action the change adds or alters. Take it from what the project says the rule is, never from the code that
   enforces it, and report where it says nothing.
2. **Call the real handler, endpoint or command for each cell**, through the entry an outsider reaches. Vary
   what the caller controls: somebody else's identifier, values at and past each limit, a missing, repeated or
   extra field, the same call twice and at once, steps out of order, input that ends up in a query, a path, a command or a page.
3. **Pair every refusal with a control**: the same call by someone allowed, which must succeed. A refusal whose
   control also fails is a broken call, and proves nothing.
4. **Check that everyone allowed still gets in**: a change that locks out a person the rule admits is a finding too.
5. **Look at what the call left behind**, not only its answer: a refused call that still wrote, and an answer or a
   log carrying what the caller may not see.

**A finding carries** the call, who made it, what came back, what it left behind, and its control. **It is serious
where a caller read, changed or destroyed what the rule keeps from them, moved money, or acted as somebody else.**
**Finish the whole table however much you find, and report all of it**, since a decision taken on the first few
holes misses the rest. Where three or more findings are serious, open the report with
`SERIOUS: <count> findings, the user decides`.

**End with** the table from step 1, each cell marked held, got through or not tried with why.
