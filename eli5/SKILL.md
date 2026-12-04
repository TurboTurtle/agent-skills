---
name: eli5
description: >-
  Explain Like I'm 5 — breaks down a codebase, directory, document, URL, remote
  repository, or technical topic into a clear, approachable, and technically
  accurate Markdown explanation tailored to a target audience level (exec, pm,
  entry, mid-level, senior, principal). Use when the user invokes /eli5 or asks
  to explain a project, repo, file, URL, or technical concept clearly for
  onboarding or deep understanding.
argument-hint: "[target=<path|url|topic>] [level=exec|pm|entry|mid-level|senior|principal] [output=<path|console|terminal>] [verify=self|independent] [context=\"...\"] [additional guidance...]"
metadata:
  author: Jake Hunsaker
  version: 1.0.0
---

# Explain Like I'm 5 (`/eli5`)

Produce a clear, well-structured, **technically accurate** explanation of the
target, calibrated to the requested audience level.

"Explain Like I'm 5" here means *clarity without condescension*: demystify
jargon, build the right mental model before diving into mechanics, and respect
the reader's time. Never write as if the reader is literally a child, and never
sacrifice technical truth for a cute analogy. If a simplification leaves out
nuance, say so plainly.

Arguments given: $ARGUMENTS

## Skill files

Paths below are relative to this skill's directory. Resolve that directory to an
absolute path once at the start (`SKILL_DIR`) when needed (especially before
launching a verifier subagent, which does not know it).

| File | Used by | Contents |
|---|---|---|
| `reference/levels.md` | you | audience profiles, depth, tone, section guidance, and anti-patterns for each level |
| `reference/verifier.md` | verifier subagent (`verify=independent`) | independent fact-checking brief and return format |

## Arguments and defaults

Take settings from `$ARGUMENTS` and the user's message. Apply the default for
anything not given; do not ask about a setting that has a default.

| Setting | Values | Default |
|---|---|---|
| `target` | local directory or file, web URL, remote git repository URL, or conceptual topic (quote if it contains spaces) | current working directory |
| `level` | `exec`, `pm`, `entry`, `mid-level`, `senior`, `principal` (aliases below, case-insensitive) | `mid-level` |
| `output` | file path, directory path, `console`, or `terminal` | `ELI5-<level>.md` in the current working directory |
| `verify` | `self` (alias `light`: lightweight self-audit) or `independent` (alias `deep`: launch an independent verifier subagent to fact-check the draft), case-insensitive | `self` |
| `context` (alias `focus`) | free text describing what to emphasize, skip, compare, or answer | none (also collected from unkeyed text) |

### Parsing rules

1. **Extract explicit options first**: `target=...`, `level=...`, `output=...`,
   `verify=...`, and `context="..."` / `focus="..."`.
2. **Collect additional context**: Any unkeyed free text remaining in
   `$ARGUMENTS`, together with relevant framing from the user's message, is
   treated as additional `context` steering the explanation (what to focus on,
   skip, compare against, or questions to answer).
3. **Resolve `target` when `target=` is omitted**:
   - If the first unkeyed token is an existing local path or clearly a path/URL
     (starts with `./`, `../`, `/`, `~/`, `http://`, `https://`, `git@`,
     `ssh://`), treat it as `target` and the rest as `context`.
   - When auto-invoked from natural language (e.g., *"explain Raft like I'm 5"*
     or *"ELI5 this repo for a new engineer"*), infer `target`, `level`, and
     `context` from the request.
   - When explicitly invoked with `/eli5` and unkeyed text: if the text reads as
     a lens or question about the current directory (e.g., *"focus on the
     authentication flow"*), keep `target` as the current working directory; if
     it clearly names an external topic (e.g., *"how Linux epoll works"*), use
     that as `target`. If genuinely ambiguous, ask one brief question.
4. **Normalize `level`** (case-insensitive) to its canonical name:

| Canonical level | Accepted aliases |
|---|---|
| `exec` | `executive`, `leadership`, `vp`, `cto`, `c-suite` |
| `pm` | `product`, `product-manager`, `non-technical`, `stakeholder` |
| `entry` | `junior`, `jr`, `new-grad`, `intern`, `beginner`, `l3`, `ic1` |
| `mid-level` | `mid`, `intermediate`, `swe`, `engineer`, `l4`, `ic2` |
| `senior` | `sr`, `l5`, `ic3` |
| `principal` | `staff`, `distinguished`, `architect`, `l6`, `l7`, `ic4` |

If an unrecognized `level` is given, ask once whether to map it to the closest
canonical level or tailor to it as a custom audience.

5. **Resolve `output` and diagram style**:
   - `output=console` or `output=terminal` (case-insensitive): emit the full
     document directly in chat, write no output file, and use **ASCII**
     diagrams.
   - Otherwise, write a Markdown file and prefer **Mermaid** diagrams:
     - Default filename: `ELI5-<canonical-level>.md` in the current working
       directory (e.g., `level=junior` writes `ELI5-entry.md`; default writes
       `ELI5-mid-level.md`).
     - If `output` points to an existing directory, write
       `<output>/ELI5-<canonical-level>.md`.
     - If `output` points to a file path, write there (creating parent
       directories if needed).
     - If the default output file already exists and `output` was not explicitly
       set, check its header: if it covers the same target, refresh it and note
       that you updated it; if it covers a different target, ask before
       overwriting or offer a distinct filename.

## Workflow

### Step 1: Classify and acquire the target

Identify what `target` is and inspect it directly before writing anything. Never
guess behavior from filenames, titles, or memory when primary sources are
reachable.

- **Local directory or repository:**
  Survey the layout, build/package manifests, entry points, docs (`README`,
  design docs, architecture notes), core implementation files, configuration,
  and tests. Read the actual code on the critical paths—do not rely solely on a
  `README` that may be stale. For very large repositories or monorepos, inspect
  broadly enough to map the whole system, then read deeply in the areas most
  relevant to `level` and `context`; state plainly in the document which areas
  were inspected in depth vs. surveyed at a high level.
- **Local file or document:**
  Read the entire target file, plus directly referenced files, schemas, or
  callers needed to explain its role accurately.
- **Remote git repository** (e.g., GitHub/GitLab/Bitbucket repo URL or `.git`
  URL):
  Shallow-clone it into a temporary scratch directory outside the workspace
  (e.g., `${TMPDIR:-/tmp}/eli5-<slug>-<random>`):
  ```bash
  git clone --depth 1 <url> <scratch-dir>
  ```
  (If the URL points to a specific branch, tag, or subdirectory, check out that
  ref or narrow inspection to that subdirectory.) Record the remote URL, branch
  or tag, and exact inspected commit SHA (`git -C <scratch-dir> rev-parse HEAD`).
  Inspect it as a local repository, and **delete the temporary clone** in Step 5
  (after verification completes, if `verify=independent`). Never clone into the
  user's working directory. If cloning fails due to permissions, authentication,
  or network restrictions, report the failure clearly instead of guessing the
  repo's contents.
- **Web URL** (documentation page, RFC, spec, API doc, article):
  Fetch and read the target URL directly, plus key linked primary sections if
  needed. Record the exact URL and date accessed. If the URL is unreachable or
  gated (e.g., auth wall or CAPTCHA), report the block rather than fabricating
  its contents.
- **Conceptual or abstract topic** (no local artifact or URL):
  Search for and read **authoritative primary sources** first—official
  documentation, RFCs, standards, language/protocol specifications, upstream
  maintainer docs, or seminal papers. Keep exact citations (title, publisher or
  spec ID, and URL) for every source used. Rely on model knowledge **only** if
  authoritative sources cannot be found or accessed, and explicitly disclose in
  the document which parts rely on general knowledge rather than cited sources.

### Step 2: Calibrate to `level` and `context`

Read `reference/levels.md` and follow the profile for the resolved canonical
level.

- **Match assumed knowledge:** Do not waste a `senior` or `principal` reader's
  time explaining textbook primitives, and do not drop unexplained domain
  acronyms on an `entry`, `pm`, or `exec` reader.
- **Adapt structure to the target:** Use the level's guidance to pick the right
  sections—do not force code-repo sections (like "How to run locally") onto a
  conceptual protocol explanation, or leave empty placeholder sections.
- **Honor `context`:** Let the user's additional context shape emphasis,
  examples, and section ordering. If the user asked specific questions, answer
  them directly (either woven cleanly into the relevant sections or in a
  dedicated section called out near the top).

### Step 3: Draft the document

Write the explanation with high clarity and strict technical grounding.

#### Metadata header

Begin the document with a compact header block so any reader knows the exact
scope and freshness of the document:

```markdown
# <Target Name> — Explain Like I'm 5 (<Level>)

- **Target:** <path, URL, repo@sha, or topic>
- **Audience level:** `<canonical-level>` (<short audience description>)
- **Focus / Context:** <user's context, omit line if none given>
- **As of:** <YYYY-MM-DD> (commit `<short-sha>` if git repo)
- **Verification:** Self-audited | Independently verified
```

#### Writing principles

1. **Mental model first, mechanics second.** Start with a crisp summary of what
   this is, what problem it solves, and how the pieces fit together at a high
   level before walking through details.
2. **Every claim earns its evidence.**
   - For code/file targets: anchor explanations to concrete paths, symbols,
     config keys, endpoints, or commands (e.g., `src/auth/tokens.ts` /
     `refreshSession()`). Verify every path and name exists.
   - For web/conceptual targets: cite authoritative sources inline or by
     reference number and include a **Sources & References** section with exact
     URLs/identifiers.
   - Never guess undocumented behavior, hidden defaults, or performance numbers.
     If something could not be verified directly, state it explicitly.
3. **Honest simplifications.** Analogies and simplified models are welcome when
   they make a mechanism click, but immediately tie them back to the real
   technical concept—and flag where the analogy breaks down.
4. **Right-sized detail.** For `mid-level` (the default), aim for a document a
   new engineer on the team can read end-to-end during onboarding without getting
   buried in every helper file or edge case. Scale depth down for `exec`/`pm`/
   `entry` and up for `senior`/`principal` per `reference/levels.md`.
5. **Diagrams that clarify.** Include diagrams (architecture, request/data flow,
   state machine, component boundaries) where visual structure beats prose; skip
   them if they add no clarity.
   - **File output:** Use **Mermaid** (`flowchart TD/LR`, `sequenceDiagram`,
     `stateDiagram-v2`, `erDiagram`, `classDiagram`). Quote node labels that
     contain special characters such as parentheses, brackets, or colons (e.g.,
     `api["API Gateway (HTTP)"]`).
   - **`console` / `terminal` output:** Use clean **ASCII** diagrams (keep line
     width ≤ 80–90 characters so they render cleanly without wrapping).
6. **Never leak secrets.** If inspecting local configuration or `.env` files,
   describe the variable names and purpose—never copy real secrets, tokens,
   keys, or credentials into the output.

### Step 4: Verify accuracy

#### Self-audit (`verify=self` / `verify=light`, default)

Before finalizing, run a disciplined self-audit against the actual target:

1. **References check:** Re-verify every cited file path, symbol name, CLI
   command, config key, and URL against what you actually read.
2. **Behavioral check:** Re-check any described control flow, default value,
   invariant, or failure mode against the source—fix anything stated from memory
   that disagrees with the actual code or spec.
3. **Diagram check:** Confirm every component, arrow direction, and step in
   every diagram matches both the prose and the target.
4. **Honesty check:** Ensure every unverified assumption or model-knowledge
   fallback is explicitly labeled, and no simplification is factually false.
5. **Calibration check:** Confirm the depth, vocabulary, and length match
   `reference/levels.md` and directly address any user `context`.

#### Independent verification (`verify=independent` / `verify=deep`)

After completing the draft (and before deleting any temporary shallow clone):

1. Write the draft to a temporary scratch path (e.g.,
   `${TMPDIR:-/tmp}/eli5-draft-<random>.md`) so the verifier can read it cleanly
   without touching the final destination yet. For web or conceptual targets,
   also save the fetched source excerpts/URLs you relied on into a scratch file
   so the verifier can cross-check them even if it has no network access.
2. Launch a single read-only verifier subagent using the full contents of
   `SKILL_DIR/reference/verifier.md`, plus a header containing:
   - the resolved `target` type and absolute path (for local targets or the
     temporary shallow clone) and/or the list of fetched URLs and path to saved
     source excerpts;
   - the resolved canonical `level` and user `context` (if any);
   - the absolute path to the draft file.
   Do **not** include your own reasoning, assumptions, or scratch notes—keep the
   verifier independent.
3. Review every finding the verifier returns:
   - Fix confirmed inaccuracies, broken paths/symbols, diagram mismatches,
     overstatements, and missing citations.
   - If you disagree with a verifier finding, re-read the exact primary source
     to settle it with evidence; if ambiguity remains, qualify the statement
     honestly in the document rather than asserting it as fact.
4. Set the header's **Verification** line to `Independently verified` (noting
   any scope the verifier could not directly check, such as an unreachable URL).

### Step 5: Emit output and clean up

1. **Write or print the document:**
   - **File output (default):** Write the final Markdown to the resolved output
     path. Then reply in chat with a concise summary: the file path written,
     target (and commit SHA or source count), audience level, verification mode
     (plus a 1-line note of what `verify=independent` caught, if run), and any notable gaps
     or unverified areas.
   - **`console` / `terminal` output:** Print the full Markdown document
     directly in your response with ASCII diagrams and write no output file.
2. **Clean up scratch files:** Delete any temporary shallow clone, temporary
   draft files, and saved source-excerpt scratch files created during the run.

## Rules

- **Read-only on the target:** Never edit, stage, commit, checkout, or run
  mutating commands inside a target repository. The only file written in the
  workspace is the resolved output document (when not in `console`/`terminal`
  mode).
- **No fabricated grounding:** Never invent file paths, line numbers, symbols,
  config flags, RFC numbers, or URLs.
- **No condescension:** Explain clearly and directly—never talk down to the
  reader, even at `entry`, `pm`, or `exec` levels.
- **Respect context limits:** Keep the document well-organized and scannable;
  use links/references to source files so readers can drill deeper without
  turning the explanation into a line-by-line transcription.
