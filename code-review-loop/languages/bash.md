# Language file: Bash

## Identity

- **id:** `bash`
- **File version:** 1.1 (2026-11-30)
- **Names:** Bash (GNU Bourne-Again Shell). Scripts for POSIX `sh` are also
  reviewed with this file, under **POSIX sh scripts** below.
- **Recognized by:**
  - files: `*.sh`, `*.bash`, and bash completion files (`*.bash-completion`,
    files under `completions/` or `bash_completion.d/`);
  - interpreter lines naming `bash` or `sh` (`#!/bin/bash`,
    `#!/usr/bin/env bash`, `#!/bin/sh`), including files with no extension
    (commonly under `bin/`, `scripts/`, `hack/`, `tools/`);
  - files that are sourced rather than run: `.bashrc`-style files, `*.env`
    files that hold shell assignments, `configure` fragments, RPM spec
    `%build`/`%install`/`%post` sections, `debian/rules` recipe lines and
    `debian/*.postinst`-style maintainer scripts;
  - shell embedded in other files: `run:` steps in CI workflows, `RUN` lines in
    Containerfiles and Dockerfiles, Makefile recipes, and `ExecStart=` lines
    that call `sh -c` or `bash -c`.
- **Which shell runs it:** the interpreter line decides. A file with no
  interpreter line that is sourced runs in its caller's shell; one that is run
  directly runs under `/bin/sh`. Embedded shell runs under whatever the host
  tool uses (often `sh -c`; GitHub Actions uses `bash -e {0}` by default on
  Linux, and Make uses `/bin/sh` unless `SHELL` is set).
- **Embedded languages to hand to their own files, if present:** `awk`,
  `sed` and `jq` programs, regular expressions (`grep -E`, `[[ =~ ]]`), SQL
  passed to database clients, and inline `python -c` or `perl -e` code.

## Versions

### Finding a project's supported range

Take it from the project, in this order, and report any disagreement between
the sources (minor):

1. an explicit statement in the contributor guide or agent instructions;
2. a version check in the scripts themselves (`BASH_VERSINFO`), or a
   documented requirement in the README;
3. the platforms the project supports: macOS without Homebrew means bash 3.2;
   a distribution means the bash of its oldest supported release; containers
   mean the bash in their base images (Alpine and BusyBox images have no bash
   unless it is installed);
4. the CI images and runners.

If the project supports macOS's own `/bin/bash`, the effective minimum is 3.2,
whatever the Linux targets ship.

### What needs which version

| Version | Needs at least this version | Behavior changes, deprecations, removals |
|---|---|---|
| 3.0 | `[[ string =~ regex ]]`, `BASH_REMATCH` | |
| 3.1 | `+=` on variables and arrays; `printf -v var` | |
| 3.2 | (macOS `/bin/bash`, the last GPLv2 release) | a quoted right-hand side of `=~` matches literally |
| 4.0 | associative arrays (`declare -A`); `mapfile`/`readarray`; `;&` and `;;&` in `case`; `globstar` (`**`); `&>>`; `\|&`; `coproc`; case modification `${v^^}`, `${v,,}`; `$BASHPID`; zero-padded ranges `{01..10}` | |
| 4.1 | named file descriptors `{fd}>file`; `BASH_XTRACEFD` | |
| 4.2 | `declare -g`; `printf '%(fmt)T'`; `test -v`; `shopt -s lastpipe`; `\u` and `\U` in `$'...'` and `printf`; negative subscripts when reading (`${a[-1]}`) | |
| 4.3 | namerefs (`declare -n`); `wait -n`; negative subscripts in assignment | |
| 4.4 | `${v@Q}`, `@E`, `@P`, `@A`, `@a` transformations; `shopt -s inherit_errexit`; `mapfile -d` | `"${a[@]}"` on an empty array no longer fails under `set -u` (it does on 4.3 and earlier) |
| 5.0 | `$EPOCHSECONDS`, `$EPOCHREALTIME`; `BASH_ARGV0`; `shopt -s assoc_expand_once` | |
| 5.1 | `$SRANDOM`; `wait -p`; `${v@U}`, `@u`, `@L`, `@K` | |
| 5.2 | `${v@k}` | `patsub_replacement` on by default: `&` in the replacement of `${v/pat/rep}` stands for the matched text (BASH-H22); `globskipdots` on by default |
| 5.3 | command substitution in the current shell `${ cmd; }` and `${\| cmd; }` (result in `REPLY`); `GLOBSORT` | |

### Platform and implementation differences that matter

- **`/bin/sh` is not bash everywhere.** It is `dash` on Debian and Ubuntu,
  BusyBox `ash` on Alpine, and bash in POSIX mode on Fedora and RHEL. A
  `#!/bin/sh` script that uses bash features works on one and fails on the
  others. See **POSIX sh scripts**.
- **macOS:** `/bin/bash` is 3.2, and the default login shell is zsh.
  `#!/usr/bin/env bash` picks up a newer Homebrew bash only if it comes first
  in `PATH`.
- **GNU and BSD tools differ** in flags a script relies on: `sed -i` (BSD
  needs an argument: `sed -i ''`), `date -d` (GNU) against `date -j -f`
  (BSD), `stat -c` against `stat -f`, `readlink -f`, `grep -P` (absent on BSD
  and BusyBox), `xargs -r`, `base64 -d`, `mktemp` templates, `find -printf`,
  `sort -V`, `timeout` (absent on stock macOS). BusyBox implements a subset of
  each.
- **`echo`** interprets backslashes in `dash` and under bash's `xpg_echo`, and
  treats a leading `-n` or `-e` as an option in bash. See BASH-H10.
- **Locale** changes sort order, character ranges in globs and regular
  expressions (`[a-z]`), `tr` ranges, and case conversion. See BASH-H16.
- **Line endings:** a script saved with CRLF fails with `$'\r'` in error
  messages. See BASH-H20.
- **Environments that run scripts with an empty or minimal environment**
  (cron, systemd units, `sudo`, CI, containers) may have a different `PATH`,
  no `HOME`, no locale, and no terminal.

## Tools

Run each in check-only mode, at the project's configuration, and only if the
project configures or documents the tool. Never run a formatter in write
mode, and never apply a linter the project does not use as if it were the
project's standard.

| Tool | Check-only command | Configuration found in |
|---|---|---|
| ShellCheck | `shellcheck -x FILES` (add `-s bash` or `-s sh` for files with no interpreter line) | `.shellcheckrc`, `# shellcheck` directives in the files, CI and pre-commit settings |
| shfmt | `shfmt -d FILES` | `.editorconfig` (`[*.sh]` section), flags in CI or pre-commit settings |
| checkbashisms | `checkbashisms FILES` (for `#!/bin/sh` scripts) | none; run it only where the project targets POSIX `sh` |
| bats | `bats TESTS` (the project's tests, not a linter) | `test/` or `tests/` with `*.bats` files |

Also look in `.pre-commit-config.yaml`, the CI workflow files and the
Makefile, which often hold the exact commands and versions the project runs.

Interpreter checks that need no extra tool:

- **Syntax:** `bash -n FILE`; for `sh` scripts, also `dash -n FILE` where
  `dash` is installed.
- **Syntax on the oldest supported bash,** where it is installed or available
  in a container: `bash-3.2 -n FILE` or the equivalent.
- **Trace a run:** `bash -x FILE ARGS` in a scratch export; `PS4='+ ${BASH_SOURCE}:${LINENO}: '` gives locations.
- **Isolation:** run probes and scripts under review with
  `env -i PATH=/usr/bin:/bin HOME="$SCRATCH" bash --norc --noprofile`, from an
  empty scratch directory, so that the reviewer's own environment, startup
  files and current directory don't change the result. Where the target bash
  or required tools live outside `/usr/bin:/bin` (for example Homebrew on
  macOS or Nix), prepend only that directory to `PATH`.

## Style reference

- **Standard guides:** the Google Shell Style Guide is the most common
  published reference; ShellCheck's warnings serve as the de facto hazard
  list. The project's own conventions come first.
- **Defaults where the project says nothing:**
  - an interpreter line that matches the features used: `#!/usr/bin/env bash`
    or `#!/bin/bash` for bash, `#!/bin/sh` only for portable scripts;
  - quote every expansion unless splitting or globbing is intended and
    commented;
  - `$(...)` rather than backticks; `[[ ]]` rather than `[ ]` in bash;
    `(( ))` for arithmetic;
  - `lower_snake_case` for functions and local variables, `UPPER_CASE` for
    exported variables and constants, `local` for every function variable;
  - errors and diagnostics to standard error; a `main "$@"` entry point in
    longer scripts;
  - indentation as the project uses; with no precedent, two spaces.
- Indentation, `set -euo pipefail` and the choice of `[[ ]]` over `[ ]` are
  the project's decisions. This file never overrides them.

## Hazards

Each probe prints the wrong result. Save it with the probe template below and
run it isolated, from an empty scratch directory, as **Tools** describes.
Severity hints are defaults; rate by what the shipped code actually does.

### Probe template

```bash
#!/usr/bin/env bash
# BASH-HNN: <what this shows>.
#
# Run: env -i PATH=/usr/bin:/bin HOME="$PWD" bash --norc --noprofile probe.sh [EXPORT_DIR]
#      (prepend the tool directory to PATH if the target bash or tools live elsewhere)
# Real if: prints "HAZARD SHOWN" and exits 1.
# Run it from an empty scratch directory: it may create files there.

export_dir=${1:-}   # the export under review, for probes that source or run its scripts

expected='...'
actual=$( ... )

if [[ $actual != "$expected" ]]; then
    printf 'HAZARD SHOWN: expected %q, got %q\n' "$expected" "$actual"
    exit 1
fi
echo "not shown"
```

### BASH-H01: unquoted expansions split and glob

- **What:** an unquoted `$var`, `$(cmd)` or `${arr[@]}` is split on `IFS`
  and each word is expanded as a glob, so a value with spaces becomes several
  arguments and a value with `*` or `?` becomes file names.
- **Look for:** unquoted expansions in command arguments, `for` lists,
  `test` operands and redirection targets.
- **Probe:** `x='a b'; set -- $x; echo $#` gives `2`; in a directory holding
  `c.txt`, `p='*.txt'; echo $p` gives `c.txt`.
- **Severity hint:** by harm; file names with spaces are common, and a split
  or globbed path given to `rm`, `mv` or `cp` acts on the wrong files.

### BASH-H02: `set -e` doesn't stop where it seems to

- **What:** `set -e` is ignored in the condition of `if`, `while` and
  `until`, in every command of a `&&` or `||` list but the last, after `!`,
  and in everything a function runs when the function itself is called in one
  of those places. `local x=$(cmd)`, `export x=$(cmd)` and
  `declare x=$(cmd)` return the status of `local`, not of `cmd`. Command
  substitutions don't inherit `set -e` unless `inherit_errexit` (4.4) is set.
- **Look for:** scripts that rely on `set -e` for error handling and call
  functions inside `if`, `&&` or `||`; `local`/`export`/`declare` combined with
  a command substitution; error handling inside `$(...)`.
- **Probes:**
  - `set -e; f() { false; echo after; }; if f; then :; fi` prints `after`;
  - `f() { local x=$(false); echo "status=$?"; }; f` prints `status=0`;
  - `set -e; x=$(false; echo after); echo "[$x]"` prints `[after]`.
- **Severity hint:** by harm; at least moderate where a failed step lets the
  script go on and report success.

### BASH-H03: a pipeline's status is its last command's

- **What:** without `set -o pipefail`, a failure anywhere but the last
  command of a pipeline is lost.
- **Look for:** pipelines whose earlier stages can fail (`curl | tar`,
  `cmd | tee log`, `generate | sort`) in scripts that check status or use
  `set -e`.
- **Probe:** `false | true; echo $?` gives `0`.
- **Severity hint:** by harm; a failed download or build piped onward is
  reported as success.

### BASH-H04: looping over `$(ls)`, `$(find)` or `$(cat)`

- **What:** the output is split on whitespace and globbed (BASH-H01), so
  names with spaces, newlines or glob characters break. Parsing `ls` output is
  unreliable in general.
- **Look for:** `for f in $(ls ...)`, `for f in $(find ...)`,
  `for line in $(cat file)`; `find | xargs` without `-print0` and `-0`.
- **Probe:** in a directory holding `a b` and `c.txt`,
  `for f in $(ls); do printf '[%s]' "$f"; done` gives `[a][b][c.txt]`.
- **Severity hint:** by harm.

### BASH-H05: `read` without `-r` and `IFS=`, and the last line

- **What:** `read` without `-r` treats backslashes as escapes; without
  `IFS=` it strips leading and trailing whitespace; and
  `while read line` skips a final line that has no newline.
- **Look for:** `read` without `-r`; line loops without `IFS=`; loops over
  files that may lack a final newline without `|| [[ -n $line ]]`.
- **Probes:**
  - `printf 'a\\b\n' | { read x; echo "$x"; }` gives `ab`;
  - `printf '  x  \n' | { read -r x; echo "[$x]"; }` gives `[x]`;
  - `printf 'x' | while read -r l; do echo "got $l"; done` prints nothing.
- **Severity hint:** by harm; lost or altered data is at least moderate.

### BASH-H06: variables set in a pipeline are lost

- **What:** each part of a pipeline runs in a subshell (the last part too,
  unless `lastpipe` is set and job control is off), so assignments made there
  vanish when it ends.
- **Look for:** `cmd | while read ...; do var=...; done` with `var` used
  afterwards.
- **Probe:** `n=0; printf '1\n2\n' | while read -r l; do n=$((n+1)); done;
  echo $n` gives `0`.
- **Severity hint:** by harm; usually a count, flag or error status that is
  silently wrong.

### BASH-H07: empty variables in paths, and `cd` that fails

- **What:** an empty or unset variable turns `"$dir/"` into `/`, so
  `rm -rf "$dir/"*` removes the root's contents. A failed `cd` leaves the
  script in its old directory, where the following commands act on the wrong
  files.
- **Look for:** `rm`, `mv`, `chmod`, `chown` or `find -delete` on paths
  built from variables without `${var:?}`; `cd` without `|| exit` (or
  `|| return`) when `set -e` isn't in force or doesn't apply (BASH-H02).
- **Probe:** `d=; printf '%s\n' "$d/"` gives `/`. (Never probe with `rm`.)
- **Severity hint:** critical where an empty value can reach a recursive
  delete or ownership change; otherwise by harm.

### BASH-H08: `test` and `[[ ]]` comparison traps

- **What:**
  - `[ $x = y ]` with `x` empty is a syntax error (`unary operator expected`);
  - `>` and `<` inside `[ ]` are redirections, which create a file;
  - `<` and `>` in `[[ ]]` compare strings, not numbers;
  - an unquoted right-hand side of `==` or `!=` in `[[ ]]` matches as a glob
    pattern rather than a literal string (`[[ $a == $b ]]` matches `*` or `?`
    in `$b`);
  - `-a` and `-o` inside `[ ]` are ambiguous and obsolescent.
- **Look for:** unquoted operands in `[ ]`; `<`, `>` in `[ ]`; numeric
  comparisons written with `<`/`>` in `[[ ]]`; unquoted variables on the
  right-hand side of `==` or `!=` in `[[ ]]` when literal equality is meant.
- **Probes:** `[[ 10 < 9 ]] && echo lexical` prints `lexical`;
  `a=anything; b='*'; [[ $a == $b ]] && echo glob` prints `glob`;
  `[ 2 > 1 ]` creates a file named `1`.
- **Severity hint:** by harm.

### BASH-H09: arithmetic traps

- **What:**
  - `(( expr ))` and `let` return status 1 when the result is 0, so
    `((i++))` with `i=0` stops a script under `set -e`;
  - numbers with a leading zero are octal: `$((010))` is 8, and `08` or `09`
    are errors (common with dates and times);
  - arithmetic evaluates its operands as expressions, so a value from outside
    can run commands (BASH-H18).
- **Look for:** `((i++))`, `((count += x))` as statements under `set -e`;
  arithmetic on values from `date`, file names or input that may carry
  leading zeros (use `$((10#$v))`).
- **Probes:** `set -e; i=0; ((i++)); echo reached` prints nothing and exits
  1; `echo $((010))` gives `8`; `echo $((08))` fails with
  `value too great for base`.
- **Severity hint:** by harm.

### BASH-H10: `echo` with data

- **What:** bash's `echo` treats a leading `-n`, `-e` or `-E` in the data as
  an option, and other shells (and `xpg_echo`) interpret backslashes.
- **Look for:** `echo "$var"` where `var` comes from input, files or command
  output; `echo -e` in portable scripts.
- **Probe:** `v=-n; echo "$v"; echo end` prints only `end`.
- **Severity hint:** minor unless the output is data others parse or write
  back.

### BASH-H11: `printf` with data in the format

- **What:** the first argument of `printf` is a format, so `%` and
  backslashes in data are interpreted, and extra arguments repeat the format.
- **Look for:** `printf "$var"` or `printf "text $var\n"`; use
  `printf '%s\n' "$var"`.
- **Probe:** `msg='50%s done'; printf "$msg\n"` gives `50 done`.
- **Severity hint:** by harm.

### BASH-H12: temporary files and cleanup

- **What:** fixed or predictable temporary names (`/tmp/name`,
  `/tmp/name.$$`) can be created first by another user; files and
  directories left behind on failure fill disks and leak data; an `EXIT` trap
  set in a subshell or function doesn't protect the main script; a later
  `trap ... EXIT` replaces an earlier one.
- **Look for:** literal paths under `/tmp` or `/var/tmp`; `$$` or `$RANDOM`
  in temporary names; `mktemp` without a matching
  `trap 'rm -rf -- "$tmp"' EXIT`; more than one `trap ... EXIT`.
- **Probe:** `trap 'echo first' EXIT; trap 'echo second' EXIT` prints only
  `second` at exit.
- **Severity hint:** by harm; a predictable name in a shared directory that
  untrusted users can write is a security finding.

### BASH-H13: command substitution drops trailing newlines

- **What:** `$(cmd)` removes every trailing newline, so content read this way
  and written back is changed, and a file name ending in a newline is lost.
- **Look for:** file content round-tripped through `$(...)` or `$(< file)`.
- **Probe:** `x=$(printf 'a\n\n'); printf '%s|\n' "$x"` gives `a|`.
- **Severity hint:** minor unless exact content matters.

### BASH-H14: globs that match nothing

- **What:** without `nullglob`, a glob that matches nothing stays as the
  literal pattern, so a loop runs once with `*.txt` as its value; with
  `nullglob` set, a command given only that glob gets no arguments and may
  act on its default (often the current directory or standard input).
- **Look for:** `for f in dir/*.ext` without a `[[ -e $f ]] || continue`
  guard or `nullglob`; `nullglob` set script-wide with commands like `ls`,
  `grep` or `cat` given only a glob.
- **Probe:** in an empty directory, `for f in *.txt; do echo "iter: $f";
  done` prints `iter: *.txt`.
- **Severity hint:** by harm.

### BASH-H15: arrays and positional parameters

- **What:** `$arr` is only the first element; `"${arr[*]}"` joins with the
  first character of `IFS` while `"${arr[@]}"` keeps elements apart;
  unquoted `$@` and `$*` split and glob each argument; on 4.3 and earlier,
  `"${arr[@]}"` of an empty array fails under `set -u`.
- **Look for:** `$arr` used as if it were the whole array; `$@` or `$*`
  unquoted; `"$*"` used to forward arguments; empty arrays expanded under
  `set -u` where the supported range reaches 4.3.
- **Probes:** `a=(x y); echo "$a"` gives `x`;
  `f() { printf '[%s]' $@; echo; }; f 'a b'` gives `[a][b]`.
- **Severity hint:** by harm.

### BASH-H16: locale-dependent results

- **What:** sort order, `[a-z]` ranges in globs and regular expressions, `tr`
  ranges and case conversion follow the locale, so output differs between a
  developer's machine, CI and production.
- **Look for:** `sort`, `uniq`, `comm`, `join`, `[a-z]`, `tr a-z A-Z` on output
  that is compared, stored or used for decisions, without `LC_ALL=C` (or a
  stated locale).
- **Probe:** `printf 'b\nB\na\n' | LC_ALL=C sort` gives `B a b`;
  `printf 'b\nB\na\n' | LC_ALL=en_US.UTF-8 sort` gives `a b B` (where that
  locale is installed).
- **Severity hint:** by harm; `comm` and `join` on inputs sorted under
  different locales silently drop lines.

### BASH-H17: tracing and arguments expose secrets

- **What:** `set -x` prints every command with its expanded arguments,
  secrets included, to standard error and so into CI logs; secrets passed as
  command-line arguments are visible to other users through `ps` and
  `/proc`.
- **Look for:** `set -x` or `bash -x` in scripts that handle tokens,
  passwords or keys; secrets in arguments (`curl -u user:pass`,
  `mysql -pPASS`, `-H "Authorization: ..."`) rather than files, standard input
  or environment variables the tool reads.
- **Probe:** `tok=s3cret; set -x; x="Authorization: $tok"` prints
  `+ x='Authorization: s3cret'`.
- **Severity hint:** by harm; a secret written to shared logs is a security
  finding.

### BASH-H18: expressions and indirection that run code

- **What:** arithmetic contexts (`$(( ))`, `(( ))`, `let`, `declare -i`,
  `-eq`/`-lt` and the other numeric operators of `[[ ]]`, array subscripts)
  and indirect expansion (`${!name}`) evaluate array subscripts in their
  operands, and a subscript can contain `$(...)`. A value from input that
  reaches one of them can run commands.
- **Look for:** input, file contents, environment or arguments used in
  arithmetic, numeric `[[ ]]` tests, subscripts or `${!...}` without first
  validating them (`[[ $v =~ ^[0-9]+$ ]]`).
- **Probes:** each prints `PWNED`:
  - `x='a[$(echo PWNED >&2)]'; echo $(( x ))`;
  - `x='a[$(echo PWNED >&2)]'; [[ $x -eq 0 ]]`;
  - `name='a[$(echo PWNED >&2)]'; echo "${!name}"`.
- **Severity hint:** reachable from untrusted input, rate as a security
  finding (command execution).

### BASH-H19: `exit` inside a subshell doesn't exit the script

- **What:** `exit` in `$(...)`, `( ... )` or a pipeline ends only that
  subshell, so a `die` function called inside a command substitution lets the
  script continue.
- **Look for:** error-handling functions that call `exit`, used inside
  `$(...)` or pipelines; `( cd dir && cmd ) ; next` where the failure of the
  subshell isn't checked.
- **Probe:** `die() { echo fatal >&2; exit 1; }; x=$(die); echo continued`
  prints `continued`.
- **Severity hint:** by harm; at least moderate where the script goes on to
  report success.

### BASH-H20: CRLF line endings

- **What:** a script saved with Windows line endings has `\r` at the end of
  each line, which becomes part of commands, arguments and paths.
- **Look for:** files with CRLF endings (`file FILE`, `grep -c $'\r' FILE`);
  repositories without a `.gitattributes` rule (`*.sh text eol=lf`) where
  Windows contributors are likely.
- **Probe:** a file containing `cd /tmp` followed by CRLF fails with
  `cd: $'/tmp\r': No such file or directory`.
- **Severity hint:** major where the script ships or runs in CI; it fails
  outright.

### BASH-H21: function variables are global unless declared `local`

- **What:** a variable assigned in a function without `local` changes the
  caller's variable of that name, and `local` variables are visible to the
  functions it calls (dynamic scoping).
- **Look for:** assignments in functions without `local`, particularly to
  common names (`i`, `f`, `line`, `tmp`, `result`, `IFS`).
- **Probe:** `f() { x=inner; }; x=outer; f; echo $x` gives `inner`.
- **Severity hint:** by harm.

### BASH-H22: `&` in pattern replacement (5.2 and later)

- **What:** from 5.2, `patsub_replacement` is on by default, so an unquoted
  `&` in the replacement of `${var/pattern/replacement}` stands for the
  matched text. Code written for earlier versions, or replacements that come
  from data, change meaning.
- **Look for:** `&` in `${v/.../...}` replacements, and replacement strings
  held in variables, where the supported range spans 5.2.
- **Probe:** `v=ab; echo "${v/a/&x}"` gives `axb` on 5.2 and later and `&xb`
  before (and with `shopt -u patsub_replacement`).
- **Severity hint:** by harm.

### BASH-H23: quoting the regular expression in `[[ =~ ]]`

- **What:** a quoted right-hand side of `=~` is matched literally (from
  3.2), so `[[ $x =~ "^[0-9]+$" ]]` never matches a number. Store the
  expression in a variable and expand it unquoted.
- **Look for:** quoted patterns after `=~`.
- **Probe:** `[[ abc =~ "a.c" ]] && echo match || echo literal` gives
  `literal`.
- **Severity hint:** by harm; validation that never matches, or always
  passes, rates by what it guards.

### BASH-H24: unquoted heredoc delimiters expand

- **What:** in a heredoc whose delimiter is unquoted (`<<EOF`), `$`,
  backticks and backslashes are expanded, so generated scripts, configuration
  and templates lose their `$` text or run commands while being written.
- **Look for:** heredocs that write scripts, configuration or other text with
  literal `$`, with an unquoted delimiter; heredocs that include data from
  input.
- **Probe:** `cat <<EOF` with the line `price: $5 home: $HOME` prints
  `price:  home: /home/...`; with `<<'EOF'` it prints the line unchanged.
- **Severity hint:** by harm; data from input expanded in a heredoc can run
  commands.

### BASH-H25: `pipefail` and early-exiting readers

- **What:** under `set -o pipefail`, a writer killed by `SIGPIPE` when the
  reader exits early (`| head`, `| grep -q`) makes the pipeline fail with
  status 141, which `set -e` then treats as an error, depending on timing.
- **Look for:** `| head`, `| grep -q`, `| read` after large or unbounded
  output in scripts with `pipefail`.
- **Probe:** `set -o pipefail; yes | head -1 >/dev/null; echo $?` gives
  `141`.
- **Severity hint:** by harm; intermittent failures in CI are at least
  moderate.

## POSIX sh scripts

A script whose interpreter line is `#!/bin/sh`, or that is run with `sh`,
must use only POSIX shell features: `/bin/sh` is `dash` or BusyBox `ash` on
common systems. Review it against the hazards above that apply to POSIX `sh`
(BASH-H01 to H14, H16, H17, H19, H20, H21, H24 — noting that `local` is not
standard POSIX, so function variable collisions in H21 are even easier, and
that in `dash` an `EXIT` trap does not run on `SIGINT` or `SIGTERM` unless
those signals are also trapped), and treat each bash-only feature as a finding:

- arrays, `[[ ]]`, `(( ))`, `function name {`, `local` (supported by `dash`
  and `ash` but not POSIX), `source` (use `.`), `$'...'`, `<<<`, `&>`, `|&`,
  process substitution `<(...)`, `{a,b}` and `{1..3}` brace expansion,
  `${var:offset:length}`, `${var//pat/rep}`, `${var^^}`, `echo -e` and
  `echo -n`, `read -a`, `$RANDOM`, `$BASH_SOURCE`, `pipefail` (POSIX only
  from the 2024 edition; absent in older `dash`).

Check with `checkbashisms` where available, and with `dash -n FILE` and a run
under `dash` where `dash` is installed: `checkbashisms` misses some features,
such as array assignments (`a=(1 2)`), which `dash -n` rejects. Probes:
`dash -c 'a=(1 2)'` fails with `Syntax error: "(" unexpected`;
`dash -c '[[ 1 == 1 ]]'` fails with `[[: not found`.

Severity: major where the script ships or runs on a system whose `/bin/sh` is
not bash; minor where the project documents that it runs only where `/bin/sh`
is bash.

## Unsafe APIs

| API | Risk | Safe alternative |
|---|---|---|
| `eval` on anything built from input | runs arbitrary code | arrays for building commands (`cmd=(prog --flag "$v"); "${cmd[@]}"`); `printf %q` only where `eval` is unavoidable |
| `bash -c "...$var..."`, `sh -c`, `ssh host "...$var..."`, `su -c`, `sudo sh -c` | the value is parsed as shell code (on the remote host, for `ssh`) | pass values as arguments: `sh -c 'cmd "$1"' _ "$var"`; for `ssh` where the remote shell is bash, `ssh host cmd "$(printf '%q' "$var")"` (note `printf '%q'` can emit `$'...'` which POSIX `sh`/`dash` rejects; quote single-quoted strings or pass via stdin otherwise) |
| `find ... -exec sh -c '... {} ...' \;` | file names become code | `-exec sh -c '... "$1" ...' _ {} \;`, or `-exec cmd {} +` |
| `xargs` without `-0`, `xargs -I{} sh -c '... {} ...'` | splitting and quotes in names; names become code | `find -print0 \| xargs -0 cmd`; `xargs -0 -I{} cmd {}` without `sh -c` |
| arithmetic, numeric `[[ ]]` tests, subscripts and `${!name}` on input | runs commands (BASH-H18) | validate first (`[[ $v =~ ^[0-9]+$ ]]`), and use `10#$v` for decimal |
| `source` or `.` of a file others can write; `.env` files sourced | runs arbitrary code | parse `key=value` lines explicitly; check ownership and mode before sourcing |
| `curl ... \| bash`, `wget -O- \| sh` | runs whatever the server returns, including a truncated download | download to a file, verify a checksum or signature, then run |
| predictable temporary names (`/tmp/x`, `/tmp/x.$$`) | another user can create or link the file first | `mktemp` and `mktemp -d`, with a cleanup trap |
| `rm -rf "$var/..."`, `chown -R`, `chmod -R` on variable paths | acting on `/` or the wrong tree when a variable is empty (BASH-H07) | `${var:?}`; `--` before operands; check the path is inside the expected base |
| secrets in command arguments, `set -x` around secrets | visible in `ps`, `/proc` and logs (BASH-H17) | pass secrets through files with mode 0600, standard input, or variables the tool reads; `set +x` around them |
| `read -p` for passwords without `-s` | the password is echoed | `read -rs -p 'Password: ' pw` |
| files created with the default umask for sensitive data | readable by others | `umask 077` in a subshell, or `install -m 600` |
| `printf "$data"` | format string injection (BASH-H11) | `printf '%s' "$data"` |
| relying on the caller's `PATH` in scripts run with privilege (sudo, setuid wrappers, systemd units, cron) | the wrong binary runs | set `PATH` explicitly at the top, or call tools by absolute path |

## Idioms

Prefer these, and report their reimplementation where it adds code or risk:

- **Quoting and arguments:** `"$@"` to forward arguments; arrays to build
  commands; `--` before operands that may start with `-`.
- **Output:** `printf '%s\n' "$v"` rather than `echo "$v"` for data;
  diagnostics with `>&2`.
- **Reading:** `while IFS= read -r line || [[ -n $line ]]; do ...; done <
  file`; `mapfile -t lines < file` (4.0); `while IFS= read -r -d '' f; do ...;
  done < <(find ... -print0)` for file names.
- **Defaults and checks:** `${var:-default}`, `${var:?message}`,
  `[[ -v var ]]` (4.2); `command -v tool` rather than `which`.
- **Strings and paths:** parameter expansion (`${f%.*}`, `${f##*/}`,
  `${v//old/new}`) rather than `sed`, `basename` or `dirname` in loops.
- **Arithmetic and tests:** `(( ))` for numbers; `[[ ]]` for strings and
  files in bash.
- **Temporary files:** `tmp=$(mktemp -d) && trap 'rm -rf -- "$tmp"' EXIT`
  where `tmp` is a script-global variable (never `local` inside a function,
  since single quotes evaluate `$tmp` at script exit after `local` has gone
  out of scope; use a global cleanup array and handler if multiple functions
  create temp paths).
- **Directories:** `( cd dir && cmd )` or `cd dir || exit` rather than an
  unchecked `cd`; `pushd`/`popd` only interactively.
- **Options:** `getopts` for short options; a `while`/`case` loop over
  `"$@"` for long ones.
- **Errors:** an explicit error policy (`set -euo pipefail` with an
  understanding of BASH-H02, or explicit `|| die` checks), applied
  consistently across the project.

## Packaging

- **Where dependencies are declared:** shell scripts depend on external
  commands rather than packages. Look for them in the README or install docs,
  a `deps` or `requirements` list, container files, CI setup steps, and for
  distribution packages, RPM spec files (`Requires`) and `debian/control`
  (`Depends`).
- **Where the policy is usually stated:** the contributor guide, the README,
  agent instruction files, and the supported-platform list.
- **Checks:**
  - every external command a changed script calls is declared, or checked at
    start with `command -v` and a clear message;
  - flags used are available on every supported platform (GNU, BSD, BusyBox:
    see **Platform and implementation differences**);
  - scripts meant to be run directly have an interpreter line and the
    executable bit (`git ls-files -s` shows mode `100755`);
  - a script that needs bash 4 or later checks `BASH_VERSINFO` and fails
    clearly on older versions, where macOS is supported;
  - code copied from elsewhere carries its attribution and a compatible
    license.

## Known false positives

Do not report these as hazards:

- Unquoted variables on the left side of `[[ ]]`, in assignments (`x=$y`),
  in `case $x in`, and in arithmetic contexts with trusted values: no
  splitting or globbing happens there.
- Unquoted `$?`, `$#`, `$$`, `$!` and other values that can only be numbers.
- Splitting or globbing that is clearly intended and commented, or marked
  with a ShellCheck directive with a specific code and a reason.
- `eval` on constant strings, or on values quoted with `printf %q` or
  `${v@Q}` (4.4).
- `local x=$(cmd)` where the status of `cmd` is deliberately ignored, or
  checked another way.
- `set -e` absent in a project that handles errors explicitly and
  consistently.
- ShellCheck SC2034 (variable appears unused) for variables read by a sourcing
  script or by a tool, and SC1090/SC1091 (can't follow `source`) for files that
  exist at run time only.
- `echo` with constant strings that start with no `-` and hold no
  backslashes.
- `cd` without a check inside a subshell whose failure is checked, or under a
  `set -e` that applies there.
- Bash-only features in `#!/bin/bash` or `#!/usr/bin/env bash` scripts, or in
  files that only bash sources.
- `# shellcheck disable=` with a specific code and an evident reason. A
  blanket disable with no code, or a file-wide disable of a hazard listed
  here, is a minor finding.
