---
name: code-review-loop
description: >-
  Multi-round review-and-fix loop for production readiness. Independent reviewer
  subagents (fit-for-purpose, architecture, maintainability, language, security;
  optional end-to-end, performance, reliability, concurrency, UX, accessibility,
  infrastructure, compatibility, slop) review a change; the findings are validated, planned,
  independently checked, fixed with tests, and the fixes re-reviewed, repeating
  until an exit criterion or a round cap is reached. With no-code, it only
  reviews and drafts a recommended fix plan, changing no code. Expensive: run it
  only when the user explicitly asks for a review/fix loop or review plan.
disable-model-invocation: true
argument-hint: "[branch|commit[=<rev>]|uncommitted|all] [paths=...] [reviewers=...] [exit=moderate] [max-rounds=3] [max-agents=4] [commits=finding|round|none] [no-code] [purpose=\"...\"] [context=\"...\"]"
metadata:
  author: Jake Hunsaker
  version: 2.13.0
---

# Code Review Loop

You are the orchestrator. Independent reviewer subagents review the code; you
validate what they report, plan and make the fixes, and have the fixes reviewed
again, round after round, until an exit condition below is met. In no-code
mode you stop after planning: the run produces findings and a recommended fix
plan, and changes no code.

Reviewers must not inherit your assumptions, your conclusions, or anything from
a session in which you wrote this code. Everything in this file about what you
pass to a subagent exists to protect that. Do not review the code yourself in
place of a reviewer: your validation checks their evidence, it does not replace
their lane.

Follow this process. Where it does not cover a situation, take the more
conservative option (do less, ask, or defer to the user) and record the decision
in the ledger.

Arguments given: $ARGUMENTS

## Skill files

Paths below are relative to this skill's directory. Resolve that directory to an
absolute path once at the start (`SKILL_DIR`); subagents do not know it, so
every path you give them is absolute.

| File | Used by | Contents |
|---|---|---|
| `reviewers/global.md` | every reviewer | rules, severity scale, modes, findings format, return block |
| `reviewers/<lane>.md` | that reviewer | purpose, method, severity bar |
| `reviewers/_custom.md` | you | template for a reviewer not in the table below |
| `languages/<id>.md` | LANG reviewer | per-language rules; `_template.md` describes the format |
| `reference/documents.md` | you | layout and templates for every document you keep |
| `reference/briefs.md` | you | briefs for the plan reviewer and the rejection verifier |

## Arguments and defaults

Take settings from the arguments or the user's request. Apply the default for
anything not given; do not ask about a setting that has a default.

| Setting | Values | Default |
|---|---|---|
| scope | `commit` (latest commit) or `commit=<rev>` (that commit), `branch` (commits on this branch not on the default branch), `uncommitted` (working tree and index against `HEAD`), `all` (whole codebase at `HEAD`) | `branch` |
| paths | comma-separated repository-relative paths, directories, or globs restricting the review to a subset of the scope (e.g. `paths=src/foo/bar,tests/foo`) | none: everything in the chosen scope |
| reviewers | `defaults`, `all`, a list of short names, `+NAME` to add, `-NAME` to drop, or a free-text area for a custom reviewer | `defaults` |
| exit | the lowest severity that blocks exit: `critical`, `major`, `moderate`, `minor` | `moderate` |
| max-rounds | a positive integer | `3` |
| max-agents | a positive integer: maximum subagents running concurrently | `4` |
| commits | `finding` (one commit per fix), `round` (one commit per round), `none` (leave fixes uncommitted) | `finding`; forced to `none` for scope `uncommitted` |
| budget | allowed performance regression on typical workloads, in percent | `5` |
| purpose | free text: what the change is meant to do, in the user's words | none: taken from the sources in setup step 6 |
| context | free text: additional user instructions, focus areas, or constraints passed verbatim to every reviewer (also taken from trailing free-text instructions in the invocation) | none |
| no-code | `on`/`true` (a bare `no-code` means on), `off`/`false`: review and plan only, see below | `off` |

### Reviewers

| Reviewer | Short name | File | Default |
|---|---|---|---|
| Fit-for-Purpose | FFP | `fit-for-purpose.md` | yes |
| Architecture | ARCH | `architecture.md` | yes |
| End-to-End | E2E | `e2e.md` | no |
| Maintainability | MAINT | `maintenance.md` | yes |
| Language | LANG | `language.md` | yes |
| Security | SEC | `security.md` | yes (full threat model when the profile records a trust boundary; secrets and dependencies only otherwise) |
| Performance | PERF | `performance.md` | no |
| Reliability | REL | `reliability.md` | no |
| Concurrency | CONC | `concurrency.md` | no |
| UX | UX | `ux.md` | no |
| Accessibility | A11Y | `accessibility.md` | no |
| Infrastructure | INFRA | `infra.md` | no |
| Compatibility | COMPAT | `compatibility.md` | no |
| Slop | SLOP | `slop.md` | no |

### No-code mode

With `no-code` on, the run discovers findings and drafts a recommended fix plan.
It writes no code and makes no fixes. Everything else works as described in this
file, except:

- **The repository is not changed.** Don't edit, create, stage, commit, stash
  or revert anything in it, and don't switch branches. You write only in the
  change directory, in the scratch root, and the `.review-loop/` line in
  `.git/info/exclude`. Your own reproducers, and the baseline test run in
  setup step 7, run in a scratch export (`reviewers/global.md`, **Scratch
  exports**), not in the repository.
- **No commit decisions.** `commits` is `none` and setup's dirty-tree and
  default-branch decisions don't apply. Reviewers use the committed `HEAD`, or
  the working tree for scope `uncommitted`; if the tree is dirty in another
  scope, say in setup step 9 that the uncommitted changes aren't reviewed.
- **One round: Steps A, B, C and F.** Steps D and E don't run, and `max-rounds`
  is ignored: without fixes, another round would review the same code.
- **Step C recommends.** Decide each finding by the same rules, reading "fix
  now" as "recommended to fix now". Write the plan as a recommended fix plan
  and have the plan reviewer check it as usual. Findings in the plan get status
  `planned`. A Critical finding that becomes `needs-decision` doesn't pause the
  run; it goes first among the report's decisions.
- **Step F ends the run.** The outcome is `clean` if the clean condition holds,
  otherwise `plan ready`. The run's report includes the recommended plan, in
  order, with the plan reviewer's verdicts. Show the user the **End-of-run
  summary** too.

A later run on the same change without `no-code` picks the plan up: its Step B
validates the `planned` findings again against the code as it is then, and its
Step C reuses their plan entries where they still hold.

Reading the `reviewers` setting:

- Separate entries with commas, no spaces: `reviewers=ARCH,LANG`. Short names
  are case-insensitive.
- A plain list replaces the defaults: only the reviewers named run.
- Entries with `+` or `-` adjust the defaults instead: `reviewers=-FFP,-MAINT`
  runs the defaults without FFP and MAINT, and `reviewers=+E2E,+PERF` adds
  E2E and PERF. `-SEC` turns SEC off completely.
- `all` runs every reviewer in the table above, including the non-default
  ones. It may be followed by `-NAME` entries to exclude some:
  `reviewers=all,-UX,-INFRA`. `-SEC` turns SEC off completely. An excluded
  name that matches no reviewer, or any other plain name or `+NAME` alongside
  `all`, means ask before starting.
- Except for `-NAME` after `all`, plain names can't be mixed with `+`/`-`
  entries in one setting. If they are, or a name matches no reviewer and isn't
  clearly a custom area, ask before starting.

For a custom reviewer, write its brief from `reviewers/_custom.md` once, save it
in the change directory as `reviewer-<SHORT>.md`, and use that same file in
every round and every later run.

Reading `paths` and `context`:

- **`paths`** restricts any scope to specific repository-relative files,
  directories, or globs, separated by commas with no spaces
  (`paths=pkg/foo,pkg/bar` or `paths=src/foo/**`). Normalize each entry
  relative to the repository root (strip leading `./` and trailing `/`),
  deduplicate, and sort lexicographically for the canonical path list. With
  `all`, reviewers audit the full code under those paths at `HEAD`; with
  `branch`, `commit`, or `uncommitted`, they audit only the changes under those
  paths.
- **`context`** accepts `context="..."` or unparsed trailing free-text
  instructions from the user's invocation (for example, focus areas, deployment
  assumptions, or things intentionally excluded). Always quote it verbatim—never
  paraphrase, interpret, or add your own expectations. If the user names a
  package or subsystem in prose without passing `paths=` (such as "focus on the
  `foo.bar` package, not the entire codebase"), resolve it to concrete
  repository-relative `paths` during setup (asking in step 4 if ambiguous) and
  still keep any remaining focus or constraint nuance verbatim in `context`.

## Changes, runs and rounds

Everything about one change under review lives in its **change directory**,
`.review-loop/<key>/` at the repository root, so that separate invocations on
the same change share one ledger and one sequence of rounds. A first run of
three rounds ends at Round 3; after more work, the next invocation on the same
change begins at Round 4, with every earlier decision still in force.

| Scope | Key |
|---|---|
| `branch`, `uncommitted` | the current branch name as is (`feature/login` gives `.review-loop/feature/login/`); on a detached `HEAD`, `detached-<full SHA of HEAD>` |
| `commit` | the full SHA of the commit under review |
| `all` | `all@<branch>`, or `all@detached-<full SHA>`; `all` outside a git repository |

When `paths` is set, append `--<slug>-<hash8>` to the key above: `<slug>` is
the first path in the canonical sorted list with `/` and non-alphanumeric
characters replaced by `-` (truncated to 32 characters, trimmed of leading and
trailing `-`), and `<hash8>` is the first 8 hex characters of the SHA-256 of
the comma-joined canonical sorted `paths` list (for example,
`all@main--src-foo-bar-3a7f91c2`). This keeps separate path-scoped reviews in
distinct ledgers while staying deterministic across runs with the same `paths`.
`context` does not change the key.

Branch names nest as directories. Git can't hold both `feature` and
`feature/login` as branches, so two branches never share a directory.

A **run** is one invocation. `max-rounds` and the not-converging check apply to
the rounds of the current run. Round numbers, finding IDs and ledger decisions
continue across runs.

## Setup

1. **Resolve settings** from the arguments and the table above.
2. **Check git state.**
   - For scope `commit`: resolve the commit with `git rev-parse <rev>^{commit}`
     (default `HEAD`). If plain `commit` was given and `HEAD` is a fix commit
     from an earlier run (its SHA appears in the ledger of a commit-keyed
     change directory under `.review-loop/`), walk back past fix commits to
     the first commit that isn't one, review that commit, and say so in step 9.
     Call the result `C`.
   - Find the default branch: `git symbolic-ref --short refs/remotes/origin/HEAD`
     (strip the remote name), else a local `main`, else a local `master`.
   - Set `BASE`: `branch` uses `git merge-base HEAD origin/<default>` when that
     remote-tracking ref exists, else `git merge-base HEAD <default>`; `commit`
     uses `C~1`, or for a root commit the empty tree
     (`git hash-object -t tree /dev/null`), with origin `n/a`; `uncommitted`
     uses `HEAD`; `all` has no base. Record `BASE` and `START`
     (`git rev-parse HEAD`). For `commit`, the range `BASE..HEAD` holds `C`,
     earlier fix commits, and any later commits; if there are later commits that
     aren't fix commits, say so in step 9.
   - If scope is `branch` and `BASE` equals `HEAD`, there is nothing to review:
     say so and stop, or offer `uncommitted` if the tree is dirty.
   - If `paths` is set, verify that the entries resolve cleanly in the
     repository: if a prose package/module reference is ambiguous, ask in step
     4; if a path or glob matches no files in the chosen scope (no files at
     `HEAD` for `all`, or no changed files in a diff scope), say so and stop
     rather than falling back to the whole repository.
   - If the working tree is dirty and scope is not `uncommitted`, you need a
     decision (step 4). The options: stash the changes for the run (only with
     consent; restore them at the end), review them too (scope becomes
     `uncommitted`, so `commits=none`), keep them out of the review and set
     `commits=none`, or stop.
   - If `commits` is not `none` and you are on the default branch or a
     detached `HEAD`, you need a decision: create a branch, use
     `commits=none`, or stop.
   - Not a git repository: only scope `all` works; set `commits=none`.
3. **Find the change directory** from the key table above, and read its
   ledger if it exists.
   - No directory: this is the first run; it starts at Round 1.
   - The last run ended (its ledger row has an outcome): this run starts at the
     round after the highest one in the ledger.
   - The ledger status is `paused (usage limit)`: resume that run as
     **Usage limits** describes. No question is needed.
   - The last run did not end (no outcome, because it was interrupted), you
     need a decision: resume that run from the step after the last one
     completed; or close it as "interrupted" and start a new run at the next
     round number, leaving the unfinished round's files in place.
   - If the user asks to start over, rename the directory to
     `<key>.archived-<YYYYMMDD-HHMM>` and start at Round 1. Never delete it.
4. **Ask at most one question**, combining every decision from steps 2 and 3,
   each with your recommendation. Never stash, discard, or switch branches
   without an answer. If nothing needs deciding, do not ask.
5. **Create or reuse the change directory** and its `rounds/` subdirectory. Add
   the line `.review-loop/` to `.git/info/exclude` if it isn't there (not
   `.gitignore`, which is tracked). These documents are never committed unless
   the user says so. Create a scratch root for this run, outside the
   repository and somewhere that outlives the session, so that an interrupted
   agent's work is still there to resume from:
   `${XDG_CACHE_HOME:-$HOME/.cache}/code-review-loop/<repository directory name>/<key>/run-NN/`.
   If the environment restricts writes there (for example, a sandbox), fall
   back to `${TMPDIR:-/tmp}/code-review-loop/<repository directory name>/<key>/run-NN/`
   and record that path in the ledger. Don't use a session scratch directory
   that may be cleared. Layout: `reference/documents.md`.
6. **Write or refresh the project profile** (`profile.md`, template in
   `reference/documents.md`): what the project is and who uses it, how it is
   built, tested and run, what its output is, supported runtimes, languages in
   scope, configured tools, design and contributor docs, project rules, trust
   boundaries, the performance budget, target paths (if `paths` is set), user
   context (if `context` is set), and the stated purpose. When `paths` is set,
   profile the target paths in the context of the repository (their own
   languages, entry points, trust boundaries, and targeted build/test commands
   alongside the repo's build/test setup). Facts only: no judgments about the
   code's quality and no known or suspected problems. Every reviewer receives
   it. For **User context** and **Stated purpose**, quote, don't summarize:
   quote `context` verbatim (or `"none"`), and for **Stated purpose** quote the
   `purpose` setting or the user's own words when invoking the skill, then the
   sources the fit-for-purpose reviewer (FFP) reads (the range's commit messages,
   linked issues or design notes in the repository, changelog entries, the
   README's statement of what the project is for), each with where it came
   from. Don't read pull requests or issues from a code host. Never add your
   own account of what the change is for. If no `purpose` was given and the
   repository sources don't clearly state what the change is for (for example,
   terse commits like "wip"), note that in step 9 so the user knows FFP will
   infer purpose from the diff at lower confidence (or can supply
   `purpose="..."` on the next run). On a later run, check each fact again,
   since the work since then may have changed them.
7. **Run the test suite at `START`** (or the target paths' test suite when
   `paths` is set and tests are cleanly separable, noting which suite ran) and
   record which tests already fail, so a fix is never blamed for them.
8. **Update the ledger** (`ledger.md`, or create it): add a row for this run
   with its settings (including `paths` and `context` when set), `BASE`,
   `START`, scratch root and first round, and set the status to `in-progress`.
9. **Tell the user** in a short block: the change directory, the scope
   (`BASE..START`, plus resolved `paths` and `context` if set), the round this
   run starts at, how many decisions from earlier runs are carried over (and
   which still need the user), the reviewers, the exit criterion, max rounds,
   max concurrent agents (`max-agents`), the commit policy, and that each round
   launches about twice as many agents as there are reviewers, plus the checks.
   Then begin the first round of the run without waiting.

## Briefing a reviewer

Every reviewer prompt contains exactly these parts, in this order:

1. the full contents of `reviewers/global.md`;
2. the full contents of the reviewer's own file (or its saved custom brief);
3. a header: reviewer short name, mode (`full` or `bounded`), round number,
   the next free finding ID for this reviewer in this round, the scope to
   review (`BASE..HEAD` with both SHAs, the working tree against `HEAD`, or the
   whole tree), the target paths (`paths=...` resolved relative to the
   repository root, or `all paths in scope`), the commit policy and which
   export to use — committed `HEAD`
   for `no-code` runs (outside scope `uncommitted`), for Round 1 of any
   non-`uncommitted` scope (including when dirty changes were kept out of the
   review), and whenever `commits` is `finding` or `round`; the working tree
   for scope `uncommitted`, or on Round 2+ when `commits=none` and earlier
   rounds left fixes uncommitted in the working tree — and absolute paths for
   the repository, the reviewer's scratch directory, the report file it must
   write, its progress checkpoint (`rounds/round-NN/progress/<agent>.md`, named
   like its report), and, for LANG, `SKILL_DIR/languages/` (plus the specific
   language ID if splitting polyglot changes: when the scope—restricted to
   `paths`, if set—touches more than one language that has a file in
   `SKILL_DIR/languages/`, launch one LANG subagent per language, named
   `LANG-<ID>`, so one subagent isn't overloaded with multiple language files);
   when an earlier agent with the same brief was interrupted, also the line
   `Resume from checkpoint: <path>`;
4. the contents of `profile.md`;
5. the ledger's decisions: every finding already fixed, rejected, deferred or
   awaiting a decision, with ID, one-line claim, status and reason, and the
   instruction to report one of them again only with new evidence, citing its
   ID;
6. in bounded mode only: the findings it is to verify (full finding blocks),
   their plan entries, and the absolute paths of the patch files for every fix
   made this round (Step D).

Never include your opinion of the code, why it was written the way it was, what
you expect a reviewer to find, other reviewers' current findings, or round
summaries. Launch subagents as general-purpose subagents (they need a shell and
must write files in scratch), keeping at most `max-agents` subagents running
concurrently across the step:

- Start up to `max-agents` subagents initially and keep the rest queued.
- Whenever a running subagent finishes, launch the next queued subagent so at
  most `max-agents` are running at any given time, until every subagent for the
  step has finished.
- Never pass findings or outputs from already-finished subagents into queued
  ones of the same step; every subagent's brief stays strictly independent.

This concurrency limit applies to every step that spawns multiple subagents:
Step A reviewers, Step B rejection verifiers, Step E bounded verifiers, and
resumed agents after a usage-limit pause.

If a reviewer fails or returns output without the return block from
`global.md`, relaunch it once, with `Resume from checkpoint` if its checkpoint
has any progress. If it fails again, record its lane as not
covered this round; a round with an uncovered lane cannot meet the exit
criterion.

## Usage limits

A usage limit stops every agent on the account, not just the one that hit it.
When any subagent you launched reports a usage limit (an error that names a
usage limit, quota or plan limit, often with a reset time), act at once if
you still have turns available, before reading any other result or launching
anything (if you are also halted before completing these steps, the ledger's
last completed step and each agent's milestone checkpoint still allow resuming
on the next invocation):

1. **Stop every other subagent still running**, with the harness's tool for
   stopping an agent, and launch nothing new. Each agent's milestone checkpoint
   holds its completed work so far; letting it run on into the limit gains
   nothing.
2. **Record the pause in the ledger:** status `paused (usage limit)`, the step
   in progress, the reset time if the error gave one, and for each agent of
   the step: its role (reviewer short name and mode, plan reviewer, verifier),
   its ID or name, its report path, and whether it finished, was stopped, hit
   the limit, or was still queued. Keep the stopped agents' scratch
   directories, checkpoints and any partial reports; don't count them as
   results.
3. **Leave the repository as it is.** If you were in the middle of a Step D
   entry or a fold, finish or abort only what leaves the tree consistent
   (`git rebase --abort` for a fold), and note where the entry stands.
4. **Tell the user** which agents were stopped, the reset time if known, and
   that the run resumes when they ask, or when they invoke the skill again on
   the same change. Don't wait in a loop or poll for the limit to clear.

To resume, set the status back to `in-progress` and finish the step:

- Results from agents that finished are kept; don't rerun them.
- For each stopped, limited, or queued agent, launch a fresh one (up to
  `max-agents` concurrently, starting the next as each finishes) with the same
  brief, scratch directory, report path and checkpoint path; for stopped or
  limited agents, also add the line `Resume from checkpoint: <path>` so they
  continue from the checkpoint rather than starting over
  (`reviewers/global.md`, **Progress checkpoints**). Remove the old agent's
  partial report first; the checkpoint, not the report, is what carries its
  work. If the harness can continue a stopped agent with its context intact,
  you may do that instead, and still point it to its checkpoint.
- A usage-limit stop is not a reviewer failure: it doesn't use up the one
  relaunch allowed above, and it doesn't leave a lane uncovered.

A brief "overloaded" or rate-limit error that clears in seconds is not a usage
limit: retry that one agent after a short wait, and treat it as a usage limit
if it keeps failing.

## The round

Name rounds `Round N` and steps by letter: `R2C` is Round 2, Step C; a follow-up
attempt on one finding is `R2D-2` with its check `R2E-2`. Steps run in order and
none is skipped, except Steps D and E in no-code mode; when a step has no work,
record that and move on.

### Step A: Review

Launch every reviewer in full mode. The first round of a run reviews the scope
as of `START`. Later rounds review the whole change as it stands now
(`BASE..HEAD`, or the working tree), including earlier fixes, so that
regressions from fixes are found.

### Step B: Validate

Validate every finding from this round's Step A, every finding the ledger
holds as `open` from elsewhere (your own `ORCH` findings, and `fix-of` findings
from the last Step E), and every finding still `planned` from an earlier run
(such as a no-code run). For each:

- Check its evidence: read the cited code, and run its reproducer in your own
  scratch directory if it has one.
- Mark it `valid` or `rejected`, merge duplicates that share a root cause (keep
  the first ID, list the others), and match findings already in the ledger.
  Change a severity only with a written reason.
- You wrote or are fixing this code, so your rejection is the biased judgment
  this process guards against. Every finding reported at or above Major, or
  at or above the exit threshold if that is lower, that you reject or
  downgrade goes to a rejection verifier
  (`reference/briefs.md`); launch them in parallel, up to `max-agents` at a
  time. If the verifier upholds the finding, it stands as reported.

Write the round summary (`rounds/round-NN/summary.md`) and add every finding
to the ledger.

### Step C: Decide and plan

Decide each valid finding. At or above the exit threshold means at or above
the `exit` setting. The first bullet that matches applies.

- **Pre-existing problems** (origin `pre-existing`, in scopes other than `all`)
  are outside the change: mark them `deferred` unless the fix is small and in
  files the change already touches, except pre-existing **Critical** findings,
  which become `needs-decision` with your recommendation so they are never
  silently dropped or fixed out of scope. Pre-existing findings do not count
  toward the exit criterion.
- **Critical:** fix now. Only the user can defer one. If the fix is out of
  scope (a redesign, a change of contract, or edits outside `paths` when
  `paths` is set), mark it `needs-decision` with your recommendation.
- **Major:** fix now when `exit` is `major` or lower; when `exit=critical`,
  mark it `needs-decision` with your recommendation (only the user can defer a
  Major). If the fix is out of scope (including requiring edits outside `paths`
  when `paths` is set), mark it `needs-decision`.
- **Moderate and other findings at or above the threshold:** fix now, unless the
  fix is large or outside the review's scope (or outside `paths` when `paths`
  is set); then mark it `needs-decision` with your reason.
- **Below the threshold:** fix if small and low-risk; otherwise mark it
  `deferred` with your reason.

If nothing is to be fixed, record that and go to Step F.

Write the implementation plan (`rounds/round-NN/plan.md`): one entry per finding, in
the order you will make them (Critical first, then dependencies, then grouped by
file), each with the approach, the test that will prove it, and the files
touched. Send it to the plan reviewer (`reference/briefs.md`). For each entry:

- **agree:** keep it.
- **agree with changes:** apply the changes and note them in the plan and the
  summary.
- **disagree:** revise once and resubmit that entry. If the reviewer still
  disagrees, remove it from the plan and mark the finding `needs-decision` with
  your proposal, the reviewer's objection, and its alternative if it gave one.

A Critical finding that ends up `needs-decision` pauses the loop: ask the user
now, then continue with their answer.

### Step D: Implement

Not run in no-code mode.


Work through the plan in order. For each entry:

- Write a test that fails without the fix and passes with it. If the project has
  no test suite or a test is not feasible, say why in the plan entry and record
  a reproducer instead.
- Make the fix. Change only what the entry covers. Something new you notice
  goes in the ledger as an open finding with ID `ORCH-<round>-<n>`, written in
  the finding format from `reviewers/global.md` in the round summary and
  assigned to the lane that owns it, to be validated next round.
- Save the entry's changes as `rounds/round-NN/fix-<ID>.patch`, whatever the commit
  policy, so each fix can be checked and reverted alone. Before the entry,
  record a snapshot (`git stash create`, or `HEAD` if it prints nothing) and
  copy any untracked files the entry will modify into your scratch directory
  (since `git stash create` ignores untracked files). After the entry, save
  `git diff <snapshot> -- <tracked files>` (which handles tracked edits,
  deletions and renames), plus `git diff --no-index <before-copy-or-/dev/null> <file>`
  for each untracked file the entry created or modified (remember that
  `git diff --no-index` exits with code 1 when differences exist, which is
  expected). A follow-up attempt `k` saves its own changes the same way, as
  `fix-<ID>-<k>.patch`.
- Mark the entry done. If the implementation differs from the plan, write down
  how and why.
- Commit according to the `commits` setting: per entry (`finding`), or once
  all entries are done (`round`). A follow-up attempt is folded into the
  commit that holds the finding's fix rather than committed on top (Step E,
  **Folding a follow-up**). Stage only the entry's files (`git add -- <files>`)
  and commit the staged index (`git commit`), never `-a` and never
  `git commit -- <files>` (which bypasses the index).
- Write each message as it would stand in the project's history with no review
  behind it: a subject that states the problem fixed, and a body that says
  concisely what was wrong, in what case, and how this commit fixes it. Don't
  mention the review, the round, a reviewer, or a finding ID. Follow the
  project's commit conventions (subject style and length, prefixes, sign-off
  or other trailers) from its contributor docs and recent history. A `round`
  commit gives each fix its own short paragraph in the body.
- Record each commit's SHA in its finding's ledger row. The ledger, not the
  message, is what links a commit to its finding.
- Never push. Never amend, rebase or rewrite a commit this run did not make;
  the only rewriting allowed is folding a follow-up as Step E describes.

When the plan is done, run the full test suite and compare it with the baseline
from setup. Fix any new failure before Step E.

### Step E: Verify fixes

Not run in no-code mode.


Launch fresh instances of the reviewers whose lanes own the fixed findings
(the reviewer that raised it, or the lane an `ORCH` finding was assigned to),
in bounded mode. Each returns a verdict per finding (`fixed`, `partial`,
`not-fixed`) and any new problems the fixes caused in its lane.

For every finding not `fixed`, find the gap and run a follow-up attempt: revise
its plan entry (`D-2`), have the plan reviewer check the revision, implement it,
and verify it with a fresh bounded reviewer (`E-2`). Allow at most two follow-up
attempts per finding. After that, mark it `needs-decision` and record every
attempt; if the attempts left the code worse than before them, undo them and
say so: apply their patches in reverse, newest first
(`git apply -R fix-<ID>-<k>.patch`), and fold that change in the same way, so
the commit holds the original fix again.

#### Folding a follow-up

Under `commits=none` there is nothing to fold: the follow-up's changes stay in
the working tree and its patch file records them. Otherwise, fold them into the
**target**: the finding's own commit (`finding`), or the round's commit
(`round`).

1. **Check it is safe.** The target and every commit after it must be commits
   this run made (their SHAs are in the ledger), and none may be on a remote
   (`git branch -r --contains <target>` prints nothing). The working tree must
   be clean apart from excluded files. If any check fails, don't fold: commit
   the follow-up on top with a standalone message, as Step D describes, and
   record why in the ledger.
2. **Commit the follow-up for folding.** Stage only its files.
   - If the target's message still describes the fix:
     `git commit --fixup=<target>`.
   - If it no longer does, write a message file in your scratch directory:
     first the line `amend! <target's subject>`, then a blank line, then the
     full new message. Commit with `git commit -F <file>`. Folding replaces
     the target's message with the new one. (`--fixup=amend:` won't take a
     message on the command line.)
3. **Record the commits** from `git log --format='%H %s' <target>~1..HEAD`
   (or `git log --format='%H %s'` if `<target>` is the root commit).
4. **Fold:**
   `GIT_SEQUENCE_EDITOR=: GIT_EDITOR=: git rebase -i --autosquash <target>~1`
   (`--root` instead of `<target>~1` if the target is the root commit). Setting
   both editors to `:` accepts the generated todo list and any `amend!` commit
   message without opening an editor or waiting for input.
5. **If the rebase stops on a conflict,** run `git rebase --abort`. That
   leaves the follow-up as its own commit on top, so give it a standalone
   message (`git commit --amend -F <file>`; it is `HEAD` and this run's own
   commit) and record why it wasn't folded.
6. **Update the SHAs.** Folding rewrites the target and every commit after it.
   List the commits again; they keep their order, minus the fixup. Update every
   changed SHA in the ledger and the plan.

New problems caused by fixes go in the ledger as `open` with origin
`fix-of <ID>`. A Critical one is handled now: validate it as in Step B, give it
its own plan entry and plan review, implement it, and verify it. It has its own
two follow-up attempts, separate from the parent's. The others are validated
and decided next round.

### Step F: Close the round

In no-code mode, the run ends here: see **No-code mode** for its outcome.

Finish the round summary and the ledger, tell the user in two or three lines
what the round found and fixed, then check the exit conditions in order:

1. **Clean:** this round's Step A covered every lane and produced no valid
   finding at or above the threshold, and the ledger holds no `open`,
   `planned` or `reopened` finding at or above the threshold. Pre-existing
   findings and findings already `needs-decision` do not count. If any are
   `needs-decision`, the outcome is "clean, decisions pending".
2. **Not converging:** with C(N) the number of valid findings at or above the
   threshold in Round N's Step A, C(N) ≥ C(N−1) ≥ C(N−2), where all three
   rounds belong to this run; or a finding marked fixed has been reopened twice in this run.
3. **Round cap:** this run has completed `max-rounds` rounds.

The first match ends the run: write its report (`reports/run-NN.md`), record
the outcome in the run's ledger row, set the ledger status to `done`, and show
the user the **End-of-run summary**. Otherwise start the next round at Step A.

When the run ends, clean its scratch root:

- Delete every `exports/` and `generated/` directory under it
  (`find <scratch root> -type d \( -name exports -o -name generated \) -prune -exec rm -rf -- {} +`),
  including ones left by agents that were stopped or failed. They hold copies
  of the code and large inputs, and the kept scripts recreate them.
- Keep the rest: reviewers' scripts, the outputs findings cite, and
  checkpoints. These are small, and they make each finding's reproducer
  runnable later.
- Give the scratch root's path and size (`du -sh`) in the run's report, and
  tell the user that they can delete it once the findings are settled.

Never clean a run's scratch root while the run is paused or can still be
resumed: checkpoints point into it.

Exit is checked only at Step F, so when anything is found, at least one more
full review in the same run must come back clean before the run ends as
clean.

### End-of-run summary

However the run ends, show the user one summary covering all of its rounds, in
addition to the last round's two or three lines. List each finding with its ID,
round, severity and claim; don't reduce them to counts. Keep these groups
separate, and say "none" for an empty one:

- **Fixed:** every finding fixed in this run, and what the fix was.
- **Deferred for later:** every finding deferred in this run, and why.
- **Needs your decision:** every `needs-decision` finding with its
  recommendation, including ones from earlier runs.
- **Unresolved:** every finding still `open`, `planned` or `reopened`. In
  no-code mode, the planned findings are here, with the recommended fix for
  each.

Then give the outcome and the report's path.

## Rules for you

- Never push, open or comment on pull requests, or contact a code host.
- Keep reviewers' reports exactly as they wrote them; your judgments go in the
  summary and the ledger.
- The documents in the change directory are the record of every run. After a
  context compaction, or when resuming, re-read the ledger, the profile and
  the current round's plan, and continue from the last step the ledger records.
- The user can stop the loop at any time. Then write the run's report with
  outcome "stopped by user" and show the **End-of-run summary**.
