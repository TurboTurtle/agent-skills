# Template: language file

Not a language file itself. Each language file is `languages/<id>.md`, read
by the language reviewer (LANG) for every language in a change. `python.md`
is the worked example; follow its sections, in this order, so the reviewer can
find the same things in every file.

A language file states the language's own facts and defaults. It never
decides a project's choices: the supported runtime range, line length,
formatter and docstring format always come from the project.

## Identity

- **id:** the file name without `.md`, lowercase.
- **File version:** `<major>.<minor> (<date>)`. Raise it whenever a hazard,
  table or rule changes; the reviewer records it.
- **Names:** the language, its main implementations, and which one is assumed.
- **Recognized by:** file patterns, interpreter lines, and build, environment
  and lock files.
- **Embedded languages to hand to their own files, if present:** languages
  that appear inside this one's strings (regular expressions, shell, SQL,
  templates).

## Versions

- **Finding a project's supported range:** the sources to check, in order.
- **What needs which version:** a table of version → features that need it →
  behavior changes, deprecations and removals.
- **Platform and implementation differences that matter.**

## Tools

A table of tool → check-only command → where its configuration lives. Then
any interpreter or compiler checks that need no extra tool. Tools run only
when the project configures them, and never in write mode.

## Style reference

The standard guides, and the defaults to apply when the project says nothing.

## Hazards

- A **probe template**: a minimal runnable script that prints `HAZARD SHOWN`
  and exits 1 when the hazard is real, with the command that runs it safely.
- One entry per hazard, with a stable ID (`<PREFIX>-H<NN>`, never renumbered;
  retire an ID rather than reuse it), each with:
  - **What:** the trap, in one or two sentences.
  - **Look for:** the code patterns that suggest it.
  - **Probe:** a one-liner or short script and the wrong output it gives.
  - **Severity hint:** a default, always overridden by what the shipped code
    actually does.

## Unsafe APIs

A table of API → risk → safe alternative.

## Idioms

What to prefer, so that reimplementations can be reported where they add code
or risk.

## Packaging

Where dependencies are declared, where policy is usually stated, and the
checks to run.

## Known false positives

Patterns that look like hazards but aren't, so the reviewer doesn't report
them.
