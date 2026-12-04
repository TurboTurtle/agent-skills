# Language file: Python

## Identity

- **id:** `python`
- **File version:** 1.1 (2026-11-30)
- **Names:** Python, CPython (other implementations are noted where they differ).
- **Recognized by:**
  - files: `*.py`, `*.pyi`, `*.pyw`;
  - interpreter lines naming `python`, `python3` or `python3.X`, including
    files with no extension (commonly under `bin/` or `scripts/`);
  - build and environment files: `pyproject.toml`, `setup.py`, `setup.cfg`,
    `requirements*.txt`, `constraints*.txt`, `uv.lock`, `poetry.lock`,
    `pdm.lock`, `tox.ini`, `noxfile.py`, `Pipfile`, `MANIFEST.in`,
    `.python-version`.
- **Embedded languages to hand to their own files, if present:** regular
  expressions (`re` patterns), shell command lines (`subprocess`,
  `os.system`), SQL (`sqlite3` and database drivers).

## Versions

### Finding a project's supported range

Take it from the project, in this order, and report any disagreement
between the sources (minor):

1. an explicit statement in the contributor guide or agent instructions;
2. `requires-python` in `pyproject.toml`, or `python_requires` in
   `setup.py` / `setup.cfg`;
3. the CI matrix (workflow files, `tox.ini` `envlist`, `noxfile.py`);
4. `Programming Language :: Python :: 3.X` classifiers;
5. for software shipped by distributions: the default Python of the oldest
   distribution release the project targets, which is the effective minimum.

### What needs which version

| Version | Needs at least this version | Behavior changes, deprecations, removals |
|---|---|---|
| 3.6 | f-strings (PEP 498); variable annotations (PEP 526); `_` in numeric literals; async generators and comprehensions; `secrets`; `os.PathLike`, `os.fspath()` | dicts keep insertion order (CPython detail only) |
| 3.7 | `dataclasses`; `contextvars`; `breakpoint()`; `from __future__ import annotations` (PEP 563); `subprocess.run(capture_output=, text=)`; `time.time_ns()` | dict order guaranteed; `async`/`await` are reserved words; `StopIteration` inside a generator becomes `RuntimeError` (PEP 479); `random` reseeds in a forked child |
| 3.8 | `:=` (PEP 572); positional-only `/` (PEP 570); f-string `=`; `functools.cached_property`; `typing.Literal`, `Final`, `Protocol`, `TypedDict`; `importlib.metadata`; `shlex.join()`; `math.prod()`, `math.isqrt()`; `shutil.copytree(dirs_exist_ok=)` | default start method on macOS becomes `spawn`; `is` with a literal gives `SyntaxWarning` |
| 3.9 | dict `\|` and `\|=` (PEP 584); `str.removeprefix()`, `removesuffix()` (PEP 616); `list[int]` and other built-in generics at run time (PEP 585); any expression as a decorator (PEP 614); `zoneinfo`; `graphlib`; `functools.cache`; `math.lcm()`; `random.randbytes()`; `typing.Annotated`; `hashlib` `usedforsecurity=` | the `typing.List`-style aliases are deprecated (not removed) |
| 3.10 | `match` (PEP 634); `X \| Y` union types at run time (PEP 604; an annotation using it raises at definition time on 3.9 unless annotations are strings); parenthesized context managers; `zip(strict=True)` (PEP 618); `itertools.pairwise()`; `bisect` `key=`; `dataclass(slots=, kw_only=)`; `int.bit_count()`; `aiter()`, `anext()`; `EncodingWarning` and `encoding="locale"` (PEP 597); `typing.ParamSpec`, `TypeAlias`, `TypeGuard`; `sys.stdlib_module_names` | removed: the `collections.Mapping`-style ABC aliases (use `collections.abc`) |
| 3.11 | `except*` and `ExceptionGroup` (PEP 654); `tomllib` (PEP 680); `asyncio.TaskGroup`; `typing.Self`, `LiteralString`, `Never`, `assert_never()`, `reveal_type()`; `BaseException.add_note()`; `datetime.UTC`; `contextlib.chdir()`; `hashlib.file_digest()`; `enum.StrEnum`; atomic groups and possessive quantifiers in `re` | removed: `asyncio.coroutine`, `inspect.getargspec()`; `locale.getdefaultlocale()` deprecated |
| 3.12 | `type` statement and type-parameter syntax (PEP 695); f-strings may reuse their quotes and hold backslashes (PEP 701); `itertools.batched()`; `typing.override`; `pathlib.Path.walk()`; `sys.monitoring` (PEP 669); `tarfile` extraction filters (PEP 706, also backported to 3.8.17, 3.9.17, 3.10.12 and 3.11.4: test with `hasattr(tarfile, 'data_filter')`) | removed: `distutils`, `imp`, `asynchat`, `asyncore`, `smtpd`, `ssl.wrap_socket()`, `unittest`'s `assertEquals`-style aliases, `configparser.SafeConfigParser`; deprecated: `datetime.utcnow()`, `utcfromtimestamp()`; `os.fork()` in a process with threads warns; `extractall()` without a filter warns; `cached_property` no longer locks |
| 3.13 | `copy.replace()`; `warnings.deprecated` (PEP 702); defaults for type parameters (PEP 696); `typing.TypeIs`, `ReadOnly`; free-threaded build, experimental (PEP 703) | removed (PEP 594): `cgi`, `cgitb`, `crypt`, `telnetlib`, `nntplib`, `pipes`, `imghdr`, `sndhdr`, `audioop`, `chunk`, `mailcap`, `msilib`, `nis`, `ossaudiodev`, `spwd`, `sunau`, `uu`, `xdrlib`, and `lib2to3`; `locals()` semantics defined (PEP 667); `re.sub()`, `subn()`, `split()` warn on a positional `count`, `maxsplit` or `flags` |
| 3.14 | deferred evaluation of annotations and `annotationlib` (PEPs 649, 749); template strings (PEP 750); `except A, B:` without parentheses (PEP 758); `compression.zstd` (PEP 784); `concurrent.interpreters` (PEP 734); free-threaded build supported (PEP 779) | `tarfile` extraction defaults to the `data` filter; default start method on Linux and other POSIX systems but macOS becomes `forkserver`; `return`, `break` or `continue` in `finally` gives `SyntaxWarning` (PEP 765); `asyncio.get_event_loop()` raises `RuntimeError` when there is no current loop; removed: `ast.Num`, `ast.Str`, `ast.Bytes`, `ast.NameConstant`, `ast.Ellipsis` |

### Platform and implementation differences that matter

- **Process start methods:** `fork` (Linux and other POSIX before 3.14),
  `forkserver` (their default from 3.14), `spawn` (macOS from 3.8, and
  Windows). Under `spawn` and `forkserver` a child re-imports the main module
  and sees none of the parent's run-time state; everything passed must
  pickle. See PY-H14.
- **Default text encoding:** `open()` and `subprocess` text mode use the
  locale's encoding unless told otherwise, so output differs between a
  UTF-8 and a `C`/POSIX locale. UTF-8 mode (`-X utf8`, `PYTHONUTF8=1`)
  changes this. See PY-H12.
- **FIPS-mode systems:** `hashlib.md5()` and other weak digests may raise
  unless called with `usedforsecurity=False` (3.9 and later).
- **Free-threaded builds:** code that relies on the GIL to make
  check-then-act sequences safe can fail. See PY-H15.
- **Other implementations (PyPy and others):** objects are not finalized as
  soon as the last reference goes, so files and sockets left to the garbage
  collector stay open longer. See PY-H11.
- **Filesystems:** case sensitivity, path separators, and newline handling
  in text mode differ by platform; `os.fork()`, signals and file
  permissions differ on Windows.

## Tools

Run each in check-only mode, at the project's configuration, and only if a project has configuration for the specific tool.
Never run a formatter in write mode, and never apply a formatter or linter the project does not configure as if it were the project's standard.

| Tool | Check-only command | Configuration found in |
|---|---|---|
| flake8 (pycodestyle and pyflakes) | `python3 -m flake8 FILES` | `.flake8`, `setup.cfg`, `tox.ini` |
| pylint | `python3 -m pylint --rcfile=RCFILE FILES` | `pylintrc`, `.pylintrc`, `pyproject.toml` `[tool.pylint]`, `setup.cfg` |
| ruff | `ruff check FILES`; `ruff format --check --diff FILES` | `ruff.toml`, `.ruff.toml`, `pyproject.toml` `[tool.ruff]` |
| black | `black --check --diff FILES` | `pyproject.toml` `[tool.black]` |
| isort | `isort --check-only --diff FILES` | `.isort.cfg`, `pyproject.toml` `[tool.isort]`, `setup.cfg` |
| mypy | `mypy FILES` | `mypy.ini`, `.mypy.ini`, `pyproject.toml` `[tool.mypy]`, `setup.cfg` |
| pyright | `pyright FILES` | `pyrightconfig.json`, `pyproject.toml` `[tool.pyright]` |
| bandit | `bandit -q FILES` | `.bandit`, `pyproject.toml` `[tool.bandit]` |

Also look in `.pre-commit-config.yaml` and the CI workflow files, which
often hold the exact commands and versions the project runs.

Interpreter checks that need no extra tool:

- **Syntax on each installed supported version:**
  `python3.X -m py_compile FILE` or `python3.X -m compileall -q DIR`.
- **Deprecations and resource warnings:** run the tests or an import with
  `python3 -X dev -W error::DeprecationWarning:<package>` (scoped to the
  project's own package so deprecations inside third-party dependencies don't
  cause false failures).
- **Implicit encodings (3.10 and later):** `python3 -X warn_default_encoding`.
- **Bytes compared with text:** `python3 -b` (or `-bb` to make it an error).
- **Import cost and import-time work:** `python3 -X importtime -c 'import MODULE'`.
- **Isolation for anything that reads untrusted files:** `python3 -I`, which
  keeps the current and script directories off `sys.path`.

## Style reference

- **Standard guides:** PEP 8 (code), PEP 257 (docstrings), and PEPs 484,
  526, 585 and 604 for annotations, limited to what the project's minimum
  version supports at run time.
- **Defaults where the project says nothing:**
  - PEP 8, with its 79-character lines;
  - four-space indents;
  - imports grouped standard library, third party, local, one per line, no
    wildcard imports;
  - names: `snake_case` for functions, methods, variables and modules,
    `CapWords` for classes, `UPPER_CASE` for constants, a leading `_` for
    internals;
  - docstrings in whatever format the project already uses (reST/Sphinx,
    Google or NumPy style); with no precedent, PEP 257 plain prose.
- Line length, formatter, and docstring format are the project's decisions.
  This file never overrides them.

## Hazards

Each probe prints the wrong result; save it with the probe template below
and run it with `python3 -I`. Severity hints are defaults; rate by what the
shipped code actually does.

### Probe template

```python
#!/usr/bin/env python3
"""PY-HNN: <what this shows>.

Run: python3 -I probe.py [EXPORT_DIR]
Real if: prints "HAZARD SHOWN" and exits 1.
"""
import sys


def main():
    if len(sys.argv) > 1:
        sys.path.insert(0, sys.argv[1])  # the export under review
    expected = ...
    actual = ...
    if actual != expected:
        print(f"HAZARD SHOWN: expected {expected!r}, got {actual!r}")
        return 1
    print("not shown")
    return 0


if __name__ == '__main__':
    sys.exit(main())
```

### PY-H01: lazy iterables are always true

- **What:** a generator, `map`, `filter`, `zip`, `itertools` object or other
  iterator is true even when it will yield nothing, so `if not items:`
  never fires and `len()` raises.
- **Look for:** a truth test on a value returned by a function containing
  `yield`, a generator expression, `map()`, `filter()`, `zip()`, `iter()`
  or `itertools.*`; a guard meant to skip work that a profile shows never
  skips.
- **Probe:** `print(bool(x for x in []), bool(map(str, [])))` gives
  `True True`.
- **Severity hint:** by harm. Often surfaces as a performance cost, since
  the skipped work is never skipped.

### PY-H02: iterators exhaust after one pass

- **What:** a second pass over an iterator sees nothing, silently.
- **Look for:** an iterator stored in a name and looped over twice, or
  tested with `in` and then looped over.
- **Probe:** `m = map(str, [1, 2]); print(list(m), list(m))` gives
  `['1', '2'] []`.
- **Severity hint:** by harm; usually lost data in the second consumer.

### PY-H03: mutable default arguments

- **What:** a default is built once, at definition time, and shared by
  every call.
- **Look for:** `=[]`, `={}`, `=set()` or any other mutable object as a
  parameter default.
- **Probe:** `def f(x=[]): x.append(1); return x`, then `f(); print(f())`
  gives `[1, 1]`.
- **Severity hint:** by harm; state leaking between calls or between runs
  in one process.

### PY-H04: mutable class attributes are shared

- **What:** a list or dict assigned in the class body is shared by every
  instance.
- **Look for:** mutable values assigned in a class body and mutated
  through `self`.
- **Probe:** `class C: items = []`, then `a, b = C(), C();
  a.items.append(1); print(b.items)` gives `[1]`.
- **Severity hint:** by harm; one instance's data appearing in another's.

### PY-H05: late-binding closures

- **What:** a function defined in a loop sees the loop variable's last
  value, not its value when defined.
- **Look for:** `lambda` or nested `def` inside a loop that uses the loop
  variable, then called later (callbacks, deferred work).
- **Probe:** `fs = [lambda: i for i in range(3)];
  print([f() for f in fs])` gives `[2, 2, 2]`.
- **Severity hint:** by harm.

### PY-H06: shallow copies and repeated references

- **What:** `[x] * n`, `dict.copy()`, `list(...)` and `copy.copy()` copy one
  level only; nested objects stay shared.
- **Look for:** `[[...]] * n`, `[{}] * n`, a "copy" of nested data that is
  then mutated.
- **Probe:** `g = [[0] * 2] * 2; g[0][0] = 1; print(g)` gives
  `[[1, 0], [1, 0]]`.
- **Severity hint:** by harm.

### PY-H07: changing a collection while iterating it

- **What:** removing from a list skips items silently; changing a dict's
  or set's size raises `RuntimeError`.
- **Look for:** `remove`, `pop`, `del`, `append` or item assignment on the
  collection a loop is iterating.
- **Probe:** `l = [2, 2]`, then `for x in l: l.remove(x)`, then `print(l)`
  gives `[2]`.
- **Severity hint:** by harm; the silent list case is worse than the dict
  case, which fails loudly.

### PY-H08: over-broad exception handling

- **What:** `except Exception:` or a bare `except:` around a wide block
  turns bugs (a misspelled name, a wrong attribute) into the handled case,
  and a bare `except:` also catches `KeyboardInterrupt` and `SystemExit`.
- **Look for:** bare `except:`; `except Exception` or `BaseException` that
  passes, continues, returns a default or only logs; `try` bodies spanning
  many calls.
- **Probe:** `def f():` / `try: return int(vaule)` /
  `except Exception: return 0`, then `print(f())` gives `0`: the typo is
  never reported.
- **Severity hint:** by harm; at least moderate where a swallowed error
  lets the program report success.

### PY-H09: control flow in `finally`

- **What:** `return`, `break` or `continue` in `finally` discards the
  exception in flight (a `SyntaxWarning` from 3.14).
- **Look for:** those statements inside `finally`.
- **Probe:** `try: raise ValueError('lost')` / `finally: return 1` inside a
  function returns `1`.
- **Severity hint:** by harm.

### PY-H10: `assert` as a run-time check

- **What:** `python -O` removes every `assert`, so validation or control
  flow that depends on one vanishes.
- **Look for:** `assert` outside tests that validates input, checks
  permissions, or has side effects.
- **Probe:** `python3 -O -c "assert False, 'check'; print('ran')"` prints
  `ran`.
- **Severity hint:** by harm; security checks done with `assert` rate by
  what they guard.

### PY-H11: resources not closed deterministically

- **What:** files, sockets, pipes and temporary directories left to the
  garbage collector stay open until it runs, which on other
  implementations, in reference cycles, or at scale can mean running out
  of descriptors or losing buffered writes.
- **Look for:** `open()`, `socket`, `Popen`, `TemporaryDirectory()` outside
  a `with` block or an explicit close in `finally`.
- **Probe:** `python3 -X dev -c "open('/dev/null').read()"` prints
  `ResourceWarning: unclosed file`.
- **Severity hint:** minor unless the volume or a lost write makes it
  harmful.

### PY-H12: text, bytes and encodings

- **What:** text-mode I/O without `encoding=` uses the locale's encoding;
  `errors='replace'` or `'ignore'` destroys data silently; `bytes` and
  `str` compare unequal without error; UTF-16 and byte-order marks need
  explicit handling; non-UTF-8 file names need `surrogateescape` or
  `os.fsencode()`.
- **Look for:** `open()` in text mode or `subprocess` with `text=True`
  without `encoding=`; `.decode()` of external data; `errors='ignore'` or
  `'replace'` on data that is later written back; comparisons between
  values that may be bytes or text.
- **Probes:**
  - `python3 -X warn_default_encoding -c "open('/dev/null').close()"`
    prints `EncodingWarning`.
  - `python3 -b -c "print(b'a' == 'a')"` prints `BytesWarning` and `False`.
  - `b'caf\xe9'.decode('utf-8', 'replace')` gives `'caf�'`: the
    original byte is gone.
- **Severity hint:** by harm; data written back with replaced characters
  is corruption.

### PY-H13: subprocess results ignored, and pipe deadlocks

- **What:** `subprocess.run()` does not raise on a non-zero exit unless
  `check=True`; `Popen.wait()` with `stdout=PIPE` deadlocks once the pipe
  fills; no `timeout` means a hung child hangs the caller.
- **Look for:** `run()` without `check=` whose `returncode` is never
  read; `wait()` with pipes instead of `communicate()`; calls with no
  timeout on commands that can hang.
- **Probe:** `r = subprocess.run(['false']); print(r.returncode)` prints
  `1` and raises nothing.
- **Severity hint:** by harm; a failed command treated as a success can
  make the program report success.

### PY-H14: process start methods, and state across `fork`

- **What:**
  - Under `spawn` and `forkserver` a child sees none of the parent's
    run-time state, only what it re-imports and what it is passed, and
    everything passed must pickle (no lambdas, local functions, open
    files). The default changed on macOS in 3.8 and on Linux in 3.14.
  - Under `fork` the child inherits everything, including locks held by
    other threads (deadlocks), open connections, logging handlers, and
    active profilers or tracers. On 3.14, a child forked while the
    parent's `cProfile` is enabled cannot enable its own: `sys.monitoring`
    reports `tool 2 is already in use`.
- **Look for:** `multiprocessing` or `ProcessPoolExecutor` without an
  explicit context; module-level state assigned at run time and read in
  workers; `fork` after threads have started; a missing
  `if __name__ == '__main__':` guard.
- **Probe** (a file; `spawn` re-imports the main module):

  ```python
  import multiprocessing as mp
  STATE = None
  def child(q):
      q.put(STATE)
  if __name__ == '__main__':
      STATE = 'set in parent'
      for method in ('fork', 'spawn', 'forkserver'):
          ctx = mp.get_context(method)
          q = ctx.Queue()
          p = ctx.Process(target=child, args=(q,))
          p.start()
          print(method, repr(q.get()))
          p.join()
  ```

  prints `fork 'set in parent'`, `spawn None`, `forkserver None`. Run the
  code under review's worker entry point under each method it may meet.
- **Severity hint:** by harm; code that works only under `fork` fails
  outright on platforms or versions with another default.

### PY-H15: threads without locks

- **What:** `+=`, check-then-act on a shared dict, and lazy initialization
  are not atomic across threads; free-threaded builds remove the incidental
  protection the GIL gave. (For `asyncio` concurrency across `await` points,
  see PY-H24.)
- **Look for:** mutable state shared between threads and changed without a
  lock; `cached_property` relied on for once-only work across threads (no
  lock since 3.12).
- **Probe:** a stress loop with many threads can show it; its passing is
  not proof of safety, so say so in the evidence.
- **Severity hint:** by harm; rate from reading when no probe reproduces
  it, at reduced confidence.

### PY-H16: numbers

- **What:** float equality fails on ordinary values; `round()` rounds half
  to even; `//` floors toward negative infinity while `int()` truncates
  toward zero; `bool` is an `int`, so `isinstance(True, int)` is true.
- **Look for:** `==` on floats, money or counts kept in floats, `//` or
  `%` on values that can be negative, type checks that should exclude
  `bool`.
- **Probe:** `print(round(2.5), 0.1 + 0.2 == 0.3, -7 // 2, int(-2.7))`
  gives `2 False -4 -2`.
- **Severity hint:** by harm.

### PY-H17: identity instead of equality

- **What:** `is` tests identity; it holds for small cached integers and
  some strings by accident, and fails for equal values built at run time.
- **Look for:** `is` or `is not` with anything but `None`, `True`, `False`,
  `Ellipsis`, `NotImplemented`, sentinels or enum members.
- **Probe:** `a = int('1000'); print(a is 1000)` gives a `SyntaxWarning`
  and `False`.
- **Severity hint:** by harm.

### PY-H18: naive and aware datetimes

- **What:** `datetime.now()` and the deprecated `utcnow()` return naive
  values; comparing naive with aware raises; naive local times are
  ambiguous across daylight-saving changes; `utcnow().timestamp()` is
  wrong unless local time is UTC.
- **Look for:** `utcnow()`, `utcfromtimestamp()`, naive `now()` stored,
  compared or serialized.
- **Probe:** `datetime.now() < datetime.now(timezone.utc)` raises
  `TypeError: can't compare offset-naive and offset-aware datetimes`.
- **Severity hint:** by harm.

### PY-H19: regular expression traps

- **What:**
  - flags passed positionally to `re.sub()`, `subn()` or `split()` are
    taken as the count or `maxsplit`;
  - `re.match()` anchors only at the start; `$` also matches before a
    final newline (use `\Z` or `fullmatch()`);
  - in `str` patterns `\d`, `\w` and `\s` match all of Unicode, not ASCII,
    unless `re.ASCII` is given;
  - nested quantifiers can backtrack catastrophically on crafted input.
- **Look for:** `re.sub(p, r, s, re.X)`-style calls; `match()` used as a
  full validation; `$` in validation; `\d` where only ASCII digits are
  meant; patterns like `(a+)+` applied to untrusted input.
- **Probe:** `print(re.sub('a', 'b', 'AAA', re.I),
  bool(re.match(r'^\d+$', '12\n')), bool(re.match(r'\d', '٣')))`
  gives `AAA True True` (and a `DeprecationWarning` on 3.13 and later).
- **Severity hint:** by harm; validation that passes bad input rates by
  what it guards.

### PY-H20: path joins and prefix checks

- **What:** `os.path.join(base, part)` and `Path(base) / part` discard
  `base` when `part` is absolute; `..` escapes a base; a string prefix
  test treats `/srv/data2` as inside `/srv/data`; checking a path and then
  using it races with changes in between, and symbolic links are followed
  by default.
- **Look for:** joins with names from input, archives or other files;
  containment checks done with `startswith`; `exists()` checks followed by
  `open()`.
- **Probe:** `print(os.path.join('/srv/base', '/etc/passwd'),
  '/srv/data2/x'.startswith('/srv/data'))` gives `/etc/passwd True`. Check
  containment with `os.path.commonpath()` on resolved paths, or
  `Path.is_relative_to()` (3.9 and later).
- **Severity hint:** by harm; reachable from untrusted input, rate as a
  security finding.

### PY-H21: hash and set order across processes

- **What:** `str` and `bytes` hashes are randomized per process, so set
  iteration order and `hash()` values differ between runs and between
  worker processes.
- **Look for:** output, file contents, generated names or assigned values
  that depend on iterating a set of strings; `hash()` used for persisted
  keys or for dividing work between processes.
- **Probe:** run `python3 -c "print(list({'alpha', 'beta', 'gamma',
  'delta'}))"` several times; the order changes from run to run.
- **Severity hint:** by harm; non-reproducible output is at least minor,
  and inconsistent results between workers rate by their consequence.

### PY-H22: caches that hold instances, grow unbounded, or return mutable objects

- **What:** `functools.lru_cache` or `cache` on a method keeps every `self`
  it has seen alive; an unbounded cache grows with input; cached functions
  that return mutable objects hand the same object to every caller.
- **Look for:** `lru_cache` or `cache` on methods, `maxsize=None` on
  input-dependent keys, callers that mutate a cached result.
- **Probe:** decorate a method with `lru_cache(maxsize=None)`, call it once,
  take a `weakref` to the instance, delete the instance and run
  `gc.collect()`: the weak reference is still alive.
- **Severity hint:** minor unless memory growth or shared mutation is
  shown at realistic scale.

### PY-H23: import resolution and import-time work

- **What:** a module named like a standard-library one (`json.py`,
  `types.py`) in the script's directory or the current directory is
  imported instead of it; circular imports can work or fail depending on
  which module is imported first; work at module level (I/O, subprocesses,
  heavy computation, network) runs on every import, including in each
  `spawn` child.
- **Look for:** new modules whose names match `sys.stdlib_module_names`;
  imports inside functions added to dodge a cycle; module-level calls
  beyond definitions and constants.
- **Probe:** import each changed module first, alone, in a fresh
  interpreter (`python3 -c 'import PKG.MOD'`, one process per module) to
  expose order-dependent cycles; use `-X importtime` for import cost.
- **Severity hint:** by harm; an import that fails depending on order is
  at least moderate.

### PY-H24: blocking calls and check-await-act races in `asyncio`

- **What:** synchronous I/O, `time.sleep()`, `subprocess.run()`, or heavy CPU
  work inside `async def` blocks the entire event loop, stalling every other
  task. State checked before an `await` can also change while suspended before
  the code acts on it.
- **Look for:** blocking calls (`open()` on slow/network filesystems,
  `requests.*`, `urllib`, `time.sleep()`, synchronous DB drivers,
  `subprocess.run()`) inside `async def` without `asyncio.to_thread()` or an
  executor; shared mutable state checked, then `await`ed, then updated without
  an `asyncio.Lock`.
- **Probe:** inside `asyncio.gather()`, two coroutines calling
  `time.sleep(0.2)` take ~0.4 s instead of ~0.2 s (blocking each other), while
  `asyncio.sleep(0.2)` takes ~0.2 s.
- **Severity hint:** by harm; blocking the event loop on a request or worker
  path is at least major.

### PY-H25: unreferenced `asyncio.create_task()` and swallowed `CancelledError`

- **What:** the event loop keeps only a weak reference to tasks created with
  `asyncio.create_task()`, so an unreferenced background task can be
  garbage-collected mid-execution and disappear silently. Catching
  `BaseException` or using a bare `except:` inside a coroutine swallows
  `asyncio.CancelledError`, breaking cancellation.
- **Look for:** `asyncio.create_task(...)` whose return value is ignored (not
  awaited or stored in a strong collection such as a set with a
  `done_callback` that discards it); bare `except:` or `except BaseException:`
  in `async def` that doesn't re-raise `CancelledError`.
- **Probe:** create a task without keeping a reference, trigger `gc.collect()`
  while it is awaiting, and check whether its completion flag is ever set.
- **Severity hint:** by harm; dropped background work or stuck cancellation is
  at least moderate.

## Unsafe APIs

| API | Risk | Safe alternative |
|---|---|---|
| `pickle`, `marshal`, `shelve` on untrusted data | runs arbitrary code | `json` or another data-only format; authenticate the data (HMAC) if it must be pickled |
| PyYAML `yaml.load()` without a safe loader, `unsafe_load()`, `full_load()` | builds arbitrary objects | `yaml.safe_load()` |
| `eval()`, `exec()`, `compile()` on input | runs arbitrary code | `ast.literal_eval()` for literals; an explicit parser otherwise |
| `subprocess` with `shell=True` and interpolated values; `os.system()`, `os.popen()` | command injection | an argument list with `shell=False`; `shlex.quote()` only when a shell is unavoidable; `shlex.join()` for logging |
| `tarfile` `extractall()` or `extract()` on untrusted archives without a filter; `shutil.unpack_archive()` without `filter=` | paths outside the target, links, device files, unsafe permissions | `filter='data'` where available (3.12, the backports listed above, and the default from 3.14), with explicit member validation as the fallback on older runtimes; bound total size and member count |
| `zipfile` on untrusted archives | decompression bombs; path traversal if code reads `info.filename` and joins paths manually (only `extract()`/`extractall()` sanitize member paths, and neither checks symlinks created manually) | bound total uncompressed size and member count; validate resolved target paths whenever extracting via `infolist()`/`open()` |
| `tempfile.mktemp()`; fixed or predictable names in shared temporary directories | another user can create the file first | `mkstemp()`, `mkdtemp()`, `NamedTemporaryFile()`, `TemporaryDirectory()` |
| files for sensitive data created with the default umask | readable by other users | `os.open(path, flags, 0o600)` then `os.fdopen()`; check the mode after creation |
| `random` for tokens, passwords or keys | predictable | `secrets` |
| `hashlib.md5()`, `sha1()` for security | broken digests; may raise on FIPS systems | SHA-256 or stronger; `usedforsecurity=False` (3.9 and later) when the use is not security |
| `xml.etree`, `xml.dom.minidom`, `xml.sax` on untrusted XML | entity expansion, depending on the expat version | check the expat version the runtime links; `defusedxml` where the dependency policy allows |
| `ssl` with `CERT_NONE`, `check_hostname=False`, `_create_unverified_context()` | no server authentication | `ssl.create_default_context()` |
| `str.format()` or `format_map()` with a format string from input | reads attributes of the arguments (`{0.__class__}`) | fixed format strings; `string.Template` for user templates |
| `re` patterns built from input | injection and catastrophic backtracking | `re.escape()`; bound input length; see PY-H19 |
| SQL built by string formatting | injection | the driver's parameter substitution |

## Idioms

Prefer these, and report their reimplementation where it adds code or
risk:

- **Resources:** `with` for files, locks, sockets, temporary files and
  directories; `contextlib.ExitStack` for a variable number of them;
  `contextlib.suppress()` for an intentionally ignored exception.
- **Iteration:** `enumerate()` rather than `range(len(...))`; `zip()`, with
  `strict=True` where available and lengths must match; `any()` and `all()`
  with generators; `itertools` (`chain`, `islice`, `groupby` on sorted
  input, `pairwise`, `batched`); `heapq.merge()` for sorted streams;
  iterating a file by lines rather than reading it whole when a line at a
  time will do.
- **Collections:** `dict.get()`, `setdefault()`, `collections.defaultdict`,
  `Counter`, `deque`, `namedtuple` or `dataclasses`; `bisect` on sorted
  lists.
- **Text:** `str.join()` rather than `+=` in a loop; `startswith()` and
  `endswith()` with a tuple; `removeprefix()` and `removesuffix()` where
  available; `str` methods rather than a regular expression for fixed
  text.
- **Comparisons and types:** `is None`; `isinstance()` rather than
  `type(x) == ...`; truth tests on containers rather than `len(x) == 0`.
- **Standard library over hand-written code:** `argparse` for options,
  `shlex` for shell quoting, `shutil` (`copy2()`, `copytree()`, `rmtree()`,
  `which()`), `tempfile`, `os.path` or `pathlib` (one of them,
  consistently with the project), `json`, `csv`, `configparser`,
  `functools` (`partial`, `lru_cache`, `cached_property`, `wraps`),
  `concurrent.futures` rather than managing threads or processes by hand.
- **Logging:** pass arguments rather than pre-formatting
  (`log.debug('read %s', path)`), so disabled levels cost nothing and
  messages are never interpreted as format strings.
- **Errors:** catch the narrowest exception at the narrowest point; chain
  with `raise ... from err` when translating; reserve broad handlers for
  top-level boundaries that report and exit.

## Packaging

- **Where dependencies are declared:** `pyproject.toml` (`[project]`
  `dependencies` and `optional-dependencies`, PEP 621), `setup.py` or
  `setup.cfg` (`install_requires`, `extras_require`), `requirements*.txt`,
  `Pipfile`, lockfiles (`uv.lock`, `poetry.lock`, `pdm.lock`), and
  tool-specific sections such as Poetry's. Projects shipped by distributions
  also declare them in RPM spec files (`Requires`, `Recommends`) and
  `debian/control` (`Depends`, `Recommends`, `Suggests`), which separate hard
  from optional dependencies.
- **Where the policy is usually stated:** the contributor guide, the
  README, agent instruction files, and the packaging files themselves.
- **Checks:**
  - every new import outside the standard library is declared
    (`sys.stdlib_module_names`, 3.10 and later, tells them apart);
  - the import name may differ from the distribution name (`yaml` and
    PyYAML, `magic` and python-magic, `dateutil` and python-dateutil);
  - optional dependencies are imported inside `try` / `except ImportError`
    with a working fallback or a clear message, and declared as optional;
  - code copied from elsewhere carries its attribution and a compatible
    license.

## Known false positives

Do not report these as hazards:

- A broad `except Exception:` that logs and re-raises, or that sits at a
  top-level boundary (a worker's loop, a command's entry point) and turns
  the error into a reported failure and a non-zero exit.
- A bare `except:` that cleans up and re-raises at once.
- `is` and `is not` with `None`, `True`, `False`, `Ellipsis`,
  `NotImplemented`, a module-level sentinel, or enum members.
- Truth tests on lists, tuples, dicts, sets, strings, `range` and dict
  views: they have a length. Only iterators are PY-H01.
- `assert` in tests, and in code where it documents an invariant and
  nothing depends on it running.
- `pickle` between a program's own processes (as `multiprocessing` does by
  design), or on files the program wrote inside its own trust boundary.
- `open()` in binary mode without `encoding=`.
- `os.path.join()` where every part after the first is a constant or
  already validated.
- `lru_cache` on module-level functions with bounded, immutable inputs.
- A mutable default that is documented as a deliberate per-process cache.
- `# noqa`, `# pylint: disable=` and `# type: ignore` with a specific code
  and an evident reason. A blanket disable with no code is a minor finding.
- Unused-import warnings for re-exports in a package's `__init__.py` that
  `__all__` or the project's established pattern accounts for.
