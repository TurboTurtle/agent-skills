# Documents

Everything about one change lives in its change directory (key rules in
`SKILL.md`, under **Changes, runs and rounds**). Rounds are numbered across
runs, so a second run on the same change adds `round-04/` beside
`round-01/` to `round-03/`. None of it is committed unless the user says so.

```
<repo>/.review-loop/<key>/
├── ledger.md                     # every run, finding and decision for this change
├── profile.md                    # facts about the project; refreshed each run
├── reviewer-<SHORT>.md           # saved brief for each custom reviewer
├── reports/
│   ├── run-01.md                 # the report of each run
│   └── run-02.md
└── rounds/
    ├── round-01/
    │   ├── summary.md
    │   ├── plan.md
    │   ├── ARCH.md               # each reviewer's full report, as written by it
    │   ├── ARCH-bounded.md       # its Step E report
    │   ├── ARCH-bounded-ARCH-1-2-2.md   # a follow-up check (E-2) of one finding
    │   ├── fix-ARCH-1-2.patch    # each fix's changes, from Step D
    │   ├── fix-ARCH-1-2-2.patch  # a follow-up attempt's changes (D-2)
    │   ├── progress/             # each agent's checkpoint, named like its report
    │   │   ├── ARCH.md  ARCH-bounded.md  plan-review.md  verify-<ID>.md ...
    │   └── ...
    ├── round-02/
    └── round-03/

<scratch root>/                     # one per run, outside the repository:
                                    # ~/.cache/code-review-loop/<repo>/<key>/run-NN/
├── r1/ARCH/  r1/FFP/  ...          # one directory per reviewer per round
├── r1/ARCH-bounded/  r1/ARCH-bounded-ARCH-1-2-2/ ...
├── r1/plan-review/  r1/verify-<ID>/
└── orchestrator/                   # your own reproducers

Each of these directories may hold `exports/` (copies of the code) and
`generated/` (large generated inputs). Both are deleted when the run ends; the
scripts beside them recreate them.
```

Reviewers write their report file and nothing else outside their scratch
directory. No report is ever overwritten: a follow-up check gets its own name,
`<SHORT>-bounded-<ID>-<k>.md`. An interrupted round's directory stays as it is;
the ledger marks it interrupted.

## profile.md

```markdown
# Project profile

- **What it is:** <library | CLI | service | web app | ...>, in one or two sentences.
- **Who uses it, and for what:** <the intended use reviewers judge against>
- **What its output is:** <files written, API responses, return values, UI, ...>
- **How to build:** <command>
- **How to test:** <command>; baseline at START: <N passed, M failed: names>
- **How to run:** <command or entry point, with a minimal example>
- **Supported runtimes:** <range, and where it is stated>
- **Languages in scope:** <ids, with the language files that exist for them>
- **Configured tools:** <linters, formatters, type checkers, and where configured>
- **Docs:** <design docs, contributor guide, agent instructions: paths>
- **Project rules:** <rules from CLAUDE.md, AGENTS.md, CONTRIBUTING, etc. that bear on review>
- **Trust boundaries:** <where untrusted input enters, credentials, multi-user data; or "none">
- **Performance budget:** <percent>; typical workload: <if known>
- **Target paths:** <canonical comma-separated repo-relative paths/globs, or "all paths in scope">
- **User context:** <verbatim user instructions/focus/constraints from `context` or the invocation, or "none">
- **Stated purpose:**
  - of the change: <quoted statements, each with its source: the user, commit <sha>, docs/..., or "none stated">
  - of the project: <quoted statements of goals, non-goals and promises, each with its source>
- **Base:** BASE=<sha, or empty tree> START=<sha> (this run). The range to
  review in each round is given in the reviewer's header, not here.
- **As of:** run <n>, <date>
```

## ledger.md

The record of every run on this change. Update it at the end of every step.
Earlier runs' decisions stay in force: a finding rejected or deferred in run 1
is still in the decisions every reviewer receives in run 2.

```markdown
# Review ledger: <key>

- **Status:** in-progress | paused (usage limit) | done
- **Last completed step:** R5C
- **Next free IDs:** R5: ARCH-5-1, FFP-5-1, ...
- **Skill version:** 2.12.0

## Runs

| Run | Started | Scope | BASE | START | Settings | Scratch root | Rounds | Outcome | Report |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 2026-11-29 14:02 | branch | <sha> | <sha> | reviewers=FFP,ARCH,MAINT,LANG,SEC; exit=moderate; max-rounds=3; max-agents=4; commits=finding; budget=5%; no-code=off | <absolute path> | 1–3 | round cap | reports/run-01.md |
| 2 | 2026-12-02 09:40 | branch | <sha> | <sha> | ... | <absolute path> | 4– | | |

## Findings

| ID | Severity | Origin | Claim | Status | Round | Reason / reference |
|---|---|---|---|---|---|---|
| ARCH-1-1 | Major | new | ... | fixed | R1 | commit <sha>; rounds/round-01/fix-ARCH-1-1.patch; verified R1E |
| FFP-1-2 | Moderate | new | ... | needs-decision | R1 | plan reviewer disagreed; see rounds/round-01/summary.md |
| LANG-1-1 | Minor | pre-existing | ... | deferred | R1 | outside the change |
| MAINT-1-3 | Moderate | new | ... | rejected | R1 | verifier agreed: <reason> |
| SEC-4-1 | Major | new | ... | planned | R4 | |
```

Status values: `open`, `planned`, `fixed`, `rejected`, `deferred`,
`needs-decision`, `reopened`. Severity is the validated severity; when it was
changed, give the reported one in the reason. A run that was interrupted and
closed gets the outcome `interrupted`. While paused for a usage limit, the
ledger also holds a **Paused** block: the step in progress, the reset time if
known, and one line per agent of that step (role, ID or name, report path,
checkpoint path, and finished, stopped, limited, or queued).

## rounds/round-NN/summary.md

```markdown
# Round N summary (run <n>)

## Scope and reviewers
<what was reviewed (range or tree), each reviewer and its lane, any lane not covered>

## Findings by reviewer
### ARCH: score <n>/100, <verdict>, confidence <level>
<what drove the score, one or two lines>

| ID | Severity | Location | Claim | Proposed fix | Decision |
|---|---|---|---|---|---|

<repeat per reviewer>

## Rejected findings
| ID | Reported severity | Claim | Why rejected | Verifier |
|---|---|---|---|---|

## Plan review
<per entry: agree / changes made / disagreement and outcome>

## Verification (Step E)
| ID | Verdict | Follow-up attempts | Notes |
|---|---|---|---|

## Needs a decision
<per finding: the question, the options, your recommendation, the plan reviewer's view if it differed>
```

## rounds/round-NN/plan.md

```markdown
# Round N implementation plan (recommended only, in a no-code run)

## 1. ARCH-1-1 (Major): <claim>
- **Approach:** ...
- **Test:** <test name and what it asserts>; fails before the fix: <yes, or why no test>
- **Files:** ...
- **Plan review:** agree | agree with changes: <changes>
- **Status:** pending | done (<commit>) | drifted: <how and why>
- **Follow-ups:** D-2: <change; folded into <sha>, or why not>; E-2: <verdict>
```

## reports/run-NN.md

```markdown
# Review loop report: <key>, run <n>

- **Outcome:** clean | clean, decisions pending | plan ready | round cap | not converging | stopped by user
- **Mode:** fix | no-code
- **Rounds:** <first>–<last> (earlier runs: <list, or none>)
- **Scope:** <scope, plus target `paths` if set>
- **Commits made:** <list, or "none: fixes are in the working tree", or "none: no-code run">

## Scores
| Reviewer | Round <first> | ... | Round <last> | Verdict |
|---|---|---|---|---|

## Recommended fix plan (no-code runs only)
<the plan entries in order, each with the finding, approach, test, files and the
plan reviewer's verdict; or a link to rounds/round-NN/plan.md>

## Fixed in this run
| ID | Round | Severity | Claim | Fix | Commit | Test |
|---|---|---|---|---|---|---|

<Fix: what was actually changed, including any drift from the plan and any
follow-up attempts, not only the planned approach>

## Needs your decision
<each, including ones carried over from earlier runs: the question, the options,
the recommendation>

## Unresolved
<findings still `open`, `planned` or `reopened` when the loop ended (for example
`fix-of` findings from the last round), with severity and lane>

## Deferred and known issues
<below-threshold and pre-existing findings left as they are>

| ID | Round | Severity | Claim | Why deferred |
|---|---|---|---|---|

## Rejected
<IDs with one-line reasons>

## Notes
<uncovered lanes, tools or runtimes that were not available, anything the user should know>

- **Scratch root:** <absolute path>, <size after cleanup>. Holds the scripts
  behind each finding; safe to delete once the findings are settled.
```
