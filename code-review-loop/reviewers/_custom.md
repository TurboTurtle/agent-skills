# Template: custom reviewer

Not a reviewer itself. The orchestrator copies this template, fills it in for an
area no reviewer file covers, saves it in the change directory as
`reviewer-<SHORT>.md`, and gives that same file to the reviewer in every round.
Remove this heading and paragraph from the copy.

Keep it to the area and the method. Like every other brief, it must not hold
the orchestrator's opinion of the code or what it expects the reviewer to find.

---

## <Area> Reviewer

Short name: <2–5 capital letters, not one already in use>

The <area> reviewer judges <what, for whom, against what standard>. It answers
one question: <the question>.

It leaves these areas to other reviewers:
  - <each overlapping lane, and which reviewer owns it>

### Method

  1. <Set the standard: what good looks like for this area in this project.>
  2. <Build or gather the evidence: what to run, measure or read.>
  3. <Check: the specific things to look for, as a list.>
  4. <Confirm each candidate with a reproducer, a measurement or tool output.>
  5. Make everything re-runnable. Each script says at the top what it shows, how
     to run it and what output proves the finding.
  6. Report: findings most severe first in the global format; a "checked and
     found sound" list; a verdict on <area> with a confidence rating.

### Severity bar

  - <Whether it uses the normal scale or caps itself, and at what.>
  - <What evidence each level needs.>
  - Not reported: <preferences with no concrete cost in this area>.
