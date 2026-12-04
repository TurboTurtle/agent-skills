# Language file: Kotlin

## Identity

- **id:** `kotlin`
- **File version:** 1.1 (2026-11-30)
- **Names:** Kotlin, on the JVM (including Android) by default. Kotlin/JS,
  Kotlin/Wasm, Kotlin/Native and Multiplatform are noted where they differ.
- **Recognized by:**
  - files: `*.kt`, `*.kts`, including Gradle build scripts
    (`build.gradle.kts`, `settings.gradle.kts`) and scripts (`*.main.kts`,
    often with a `#!/usr/bin/env kotlin` interpreter line);
  - build and environment files: `gradle/libs.versions.toml`,
    `gradle.properties` (`kotlin.*` keys), `gradle/wrapper/gradle-wrapper.properties`,
    `gradle.lockfile`, `gradle/verification-metadata.xml`, `pom.xml` with
    `kotlin-maven-plugin`, `.editorconfig` with `ktlint_` keys, `detekt.yml`.
- **Embedded languages to hand to their own files, if present:** SQL in
  strings and annotations (Room `@Query`, Exposed, JDBC), shell command lines
  (`ProcessBuilder`, `Runtime.exec`), regular expressions (`Regex`,
  `toRegex()`), and JavaScript in `js("...")` calls (Kotlin/JS).
- **Gradle Kotlin DSL** (`*.gradle.kts`) is Kotlin and is reviewed with this
  file; build-logic concerns (dependency declarations, plugins, repositories)
  are under **Packaging**.

## Versions

### Finding a project's supported range

A Kotlin project has two ranges: the **Kotlin version** it compiles with (and
its `languageVersion` and `apiVersion`), and the **runtime** it targets (JVM
version, Android API level, or JS, Wasm and Native targets). Take both from
the project, in this order, and report any disagreement between the sources
(minor):

1. an explicit statement in the contributor guide or agent instructions;
2. the build: the Kotlin plugin version (`plugins { kotlin("jvm") version ... }`
   or the version catalog), `compilerOptions { languageVersion, apiVersion,
   jvmTarget }`, `kotlin { jvmToolchain(N) }`, `-Xjdk-release`, and for
   Android `minSdk`, `compileSdk` and core library desugaring;
3. the CI matrix (JDK versions, Android API levels, emulator images);
4. for a library: the oldest Kotlin version and runtime its consumers may use,
   from its README or compatibility policy. `apiVersion` bounds the standard
   library calls the library may make.

### What needs which version

Language features need a language version at least as high as listed;
standard library functions need an `apiVersion` (and a runtime standard
library) at least as high.

| Version | Needs at least this version | Behavior changes, deprecations, removals |
|---|---|---|
| 1.3 | coroutines (stable); `when (val x = ...)`; `@JvmStatic` in interface companions | |
| 1.4 | `fun interface` (SAM conversion for Kotlin interfaces); trailing commas; explicit API mode (`-Xexplicit-api`) | |
| 1.5 | `@JvmInline value class`; sealed interfaces; unsigned types (stable); `@JvmRecord`; locale-independent `uppercase()`, `lowercase()`; `Char.code`; `floorDiv()`, `mod()` | `toUpperCase()`, `toLowerCase()` (default locale) deprecated |
| 1.6 | `readln()`; stable `buildList`, `buildMap`, `buildSet`; stable `Duration` API; `typeOf()` | non-exhaustive `when` statements on sealed, enum and `Boolean` subjects warn |
| 1.7 | definitely non-nullable types `T & Any`; stable opt-in (`@OptIn`) | non-exhaustive `when` statements on sealed, enum and `Boolean` subjects are errors; minimum `jvmTarget` 1.8 |
| 1.8 | `AutoCloseable.use()` (experimental in 1.8.20; stable in 2.0) | |
| 1.9 | `..<` (`rangeUntil`); `data object`; `enum.entries` (replaces `values()`) | |
| 2.0 | the K2 compiler (default); smarter smart casts; stable `AutoCloseable.use()` | some code that compiled with K1 doesn't, and some that didn't does; recheck warnings |
| 2.2 | guard conditions in `when` (`is T if cond ->`); `break` and `continue` inside inline lambdas; multi-dollar interpolation (`$$"..."`) | language versions 2.0 and 2.1 deprecated (as of the 2.4 compiler) |
| 2.4 | context parameters (`context(name: Type) fun ...`) | language version 1.9 and earlier no longer accepted (as of the 2.4 compiler) |

The language-version entries for 2.2 and 2.4 were checked against the 2.4.21
compiler. For releases after 2.4, read the release's "What's new" page and
update this table.

### Platform and implementation differences that matter

- **The JDK compiled against decides which method a call binds to.** Since
  JDK 21, `java.util.List` has `removeFirst()`, `removeLast()`, `getFirst()`
  and `getLast()`. Kotlin code built with a JDK 21 or later binds
  `list.removeFirst()` to the JDK method, and fails with `NoSuchMethodError`
  on older JVMs and on Android below API 35. See KT-H18.
- **Default bytecode target** is Java 8 (class file version 52) unless
  `jvmTarget` or a toolchain says otherwise; calling a newer JDK API compiles
  if the compiling JDK has it, and fails at run time on an older one.
- **Android:** Java APIs are limited by `minSdk`; `java.time` and some
  `java.util` APIs need API 26 or core library desugaring. Android Lint's
  `NewApi` check catches most of these.
- **Default charset:** Kotlin's `readText()`, `writeText()`, `reader()` and
  `bufferedReader()` default to UTF-8. Java APIs without a charset
  (`InputStreamReader(stream)`, `FileReader`, `String(bytes)`) use the
  platform default, which is UTF-8 only from JDK 18 (JEP 400) and on Android.
- **Locale:** `String.format()` and `"...".format()` use the default locale
  (`1,50` instead of `1.50` under a German locale). See KT-H15.
- **Kotlin/JS and Wasm:** `Long` is emulated and slow on JS; `Char` and
  numeric behavior follow Kotlin semantics, but interop with `dynamic` types
  bypasses type checks.
- **Kotlin/Native:** limited reflection; the memory manager in use since
  1.7.20 allows sharing objects between threads, so older `freeze()`-based
  code is obsolete.
- **Multiplatform:** `commonMain` can't use `java.*`; platform code goes in
  `expect`/`actual` declarations or platform source sets.

## Tools

Run each in check-only mode, at the project's configuration, and only if the
project configures it. Never run a formatter in write mode, and never apply a
tool the project doesn't use as if it were the project's standard.

**Run Gradle and Maven only in a scratch export, never in the repository:**
builds write `build/` and `.gradle/` directories, and may download
dependencies. Use the project's wrapper (`./gradlew`, `./mvnw`) rather than a
system Gradle or Maven, always pass `--no-daemon` to `./gradlew` (so scratch
builds don't leave persistent Gradle daemon JVMs behind after cleanup), add
`--offline` when the dependency cache is already filled, and say in the report
if a build couldn't resolve dependencies.

| Tool | Check-only command | Configuration found in |
|---|---|---|
| Kotlin compiler warnings | `./gradlew --no-daemon compileKotlin` (or `compileDebugKotlin` on Android); compare warnings at the revision and the base | `compilerOptions` (`allWarningsAsErrors`, `freeCompilerArgs`) in the build scripts |
| ktlint | `ktlint 'src/**/*.kt' '*.kts'`, or `./gradlew --no-daemon ktlintCheck` (never `--format` or `ktlintFormat`) | `.editorconfig` (`ktlint_*` keys), the build scripts |
| detekt | `./gradlew --no-daemon detekt`, or `detekt --config detekt.yml --input FILES` | `detekt.yml`, `config/detekt/`, baselines (`detekt-baseline.xml`) |
| ktfmt | `ktfmt --dry-run --set-exit-if-changed FILES` | the build scripts, or flags in CI |
| Spotless | `./gradlew --no-daemon spotlessCheck` (never `spotlessApply`) | the build scripts |
| Android Lint | `./gradlew --no-daemon lint` (or `lintDebug`) | `lint.xml`, `android { lint { ... } }`, baselines |
| binary compatibility validator | `./gradlew --no-daemon apiCheck` (libraries) | `api/*.api` files, the build scripts |
| tests | `./gradlew --no-daemon test` (and `connectedCheck` only where an emulator is available) | the build scripts |

Also look in `.pre-commit-config.yaml`, the CI workflow files and
`gradle.properties`, which often hold the exact tasks, versions and flags the
project runs. Gradle tasks named `check` usually run several of these at
once.

Compiler checks that need no extra tool:

- **One file or a probe, without Gradle:** `kotlinc probe.kt -include-runtime
  -d probe.jar && java -jar probe.jar` for standalone probes, or
  `kotlinc -cp <EXPORT_CLASSPATH> probe.kt -d probe.jar && java -cp
  probe.jar:<EXPORT_CLASSPATH>:<KOTLIN_STDLIB_JAR> ProbeKt` when calling into
  the export's compiled classes. If `kotlinc` isn't installed, run probes as a
  temporary test inside the scratch export's Gradle/Maven build
  (`./gradlew --no-daemon test --tests <ProbeTest>`) rather than hunting
  compiler jars in the Gradle cache.
- **Language version of the supported range:** add `-language-version X
  -api-version X` to compile against the oldest supported version.
- **The JDK the runtime has:** `-Xjdk-release=N` compiles against that JDK's
  API (it needs a JDK with a `ct.sym` file; some distribution JDKs leave it
  out). `javap -c -cp out ClassKt` shows which method each call binds to.
- **Java assertions:** `java -ea` enables `assert()`; see KT-H17.

## Style reference

- **Standard guides:** the Kotlin coding conventions (kotlinlang.org), and the
  Android Kotlin style guide for Android projects. ktlint's `ktlint_official`,
  `intellij_idea` and `android_studio` code styles implement variants of them.
- **Defaults where the project says nothing:**
  - four-space indents; no wildcard imports, except where the project uses
    them;
  - `PascalCase` for classes and objects, `camelCase` for functions,
    properties and parameters, `SCREAMING_SNAKE_CASE` for `const val` and for
    top-level or `object` properties holding deeply immutable data;
    lowercase package names;
  - one public class per file, named after it; top-level functions in a file
    named for what they do;
  - `val` over `var`, read-only collection types in public APIs, expression
    bodies for one-expression functions;
  - KDoc on public API in libraries.
- Line length, the code style variant, the formatter and the rule set are the
  project's decisions. This file never overrides them.

## Hazards

Each probe prints the wrong result. Save it with the probe template below,
compile it alone (see **Tools**), and run it in a scratch directory. Severity
hints are defaults; rate by what the shipped code actually does.

### Probe template

```kotlin
// KT-HNN: <what this shows>.
//
// Standalone:
//   kotlinc probe.kt -include-runtime -d probe.jar
//   java -jar probe.jar
//
// Against export classes (note: `java -jar` ignores `-cp`, so use `-cp` + main class):
//   kotlinc -cp <EXPORT_CLASSPATH> probe.kt -d probe.jar
//   java -cp probe.jar:<EXPORT_CLASSPATH>:<KOTLIN_STDLIB_JAR> ProbeKt
//   (or run as a temporary test in the scratch export via `./gradlew --no-daemon test`)
//
// Real if: prints "HAZARD SHOWN" and exits 1.
import kotlin.system.exitProcess

fun main() {
    val expected: Any? = TODO("expected value")
    val actual: Any? = TODO("actual value")
    if (actual != expected) {
        println("HAZARD SHOWN: expected $expected, got $actual")
        exitProcess(1)
    }
    println("not shown")
}
```

### KT-H01: platform types from Java

- **What:** values from Java APIs without nullability annotations have
  platform types (`String!`): the compiler lets them be treated as non-null,
  and a `null` fails later, at the point of use, with a
  `NullPointerException` far from its cause.
- **Look for:** results of unannotated Java calls (`System.getenv()`,
  `Map.get()` on Java maps, `Properties.getProperty()`, JDBC, reflection, older
  libraries) assigned to non-null types or used without a null check; Kotlin
  APIs that pass platform types on to their own callers.
- **Probe:** `val v: String = System.getenv("UNSET_VAR")` throws
  `NullPointerException: getenv(...) must not be null`.
- **Severity hint:** by harm; at least moderate on a path with input or
  configuration that may be missing.

### KT-H02: `!!` and `lateinit`

- **What:** `!!` turns a `null` into a `NullPointerException`, and reading a
  `lateinit` property before it is set throws
  `UninitializedPropertyAccessException`. Both move a null-safety problem from
  compile time to run time.
- **Look for:** `!!` on values that can be null in realistic use (input,
  lookups, optional configuration); `lateinit` properties read on paths that
  can run before initialization (constructors, callbacks, error paths,
  concurrent access).
- **Probe:** `class Svc { lateinit var name: String }`, then
  `Svc().name` throws `UninitializedPropertyAccessException: lateinit property
  name has not been initialized`.
- **Severity hint:** by harm.

### KT-H03: equality on arrays, boxed numbers and identity

- **What:** `==` on arrays compares references, and so does a data class's
  generated `equals()` for array properties; `===` on boxed numbers depends on
  the JVM's small-value cache (-128 to 127).
- **Look for:** `==` between arrays; data classes with `Array`, `IntArray` or
  `ByteArray` properties used for equality, as map keys or in sets; `===` on
  numbers or strings.
- **Probe:** `arrayOf(1) == arrayOf(1)` is `false`;
  `data class Box(val xs: IntArray)`, then `Box(intArrayOf(1)) ==
  Box(intArrayOf(1))` is `false`; `val a: Int? = 1000; val b: Int? = 1000;
  a === b` is `false` while the same with `100` is `true` (the 2.x compiler
  warns about `===` here).
- **Severity hint:** by harm.

### KT-H04: data classes copy shallowly

- **What:** `copy()` copies references, so mutable properties (lists, maps,
  arrays, other mutable objects) are shared between the original and the copy.
  `equals()`, `hashCode()`, `toString()` and `copy()` cover only the primary
  constructor's properties.
- **Look for:** `copy()` on data classes with mutable properties, followed by
  mutation of the copy; properties declared in the class body that equality is
  expected to cover.
- **Probe:** `data class Order(val items: MutableList<String>)`, then
  `val b = a.copy(); b.items.add("y")` changes `a.items` to `[x, y]`.
- **Severity hint:** by harm.

### KT-H05: read-only is not immutable

- **What:** `List`, `Set` and `Map` are read-only views. The object behind
  them may be mutable and change under the holder, and a cast to
  `MutableList` succeeds.
- **Look for:** mutable collections exposed through read-only types
  (`val items: List<T> get() = _items`) and then iterated by others, or kept
  as a snapshot; casts to mutable types; read-only collections shared across
  threads while the owner mutates them.
- **Probe:** `val m = mutableListOf(1); val r: List<Int> = m; m.add(2)` makes
  `r.size` 2; `(r as MutableList<Int>).add(9)` succeeds.
- **Severity hint:** by harm; concurrent modification while another thread
  iterates is at least moderate.

### KT-H06: catching cancellation in coroutines

- **What:** cancellation is delivered as `CancellationException`.
  `runCatching`, `catch (e: Exception)` and `catch (e: Throwable)` inside a
  coroutine catch it, so the coroutine keeps running after it was cancelled,
  and `Result.failure` hides the cancellation.
- **Look for:** `runCatching { ... }` around suspending calls; broad `catch`
  blocks in suspending code that don't rethrow `CancellationException`;
  `catch` that logs cancellation as an error.
- **Probe:** a `launch` whose body is `runCatching { delay(1000) }` followed by
  a `println`, cancelled after 50 ms, still prints, with the caught exception
  `JobCancellationException`.
- **Severity hint:** by harm; work that continues after cancellation (writes,
  requests, retries) is at least moderate.

### KT-H07: blocking calls inside coroutines

- **What:** a blocking call (`Thread.sleep`, blocking I/O, JDBC, `lock()`,
  `Future.get()`, `runBlocking`) inside a coroutine holds its thread, so other
  coroutines on that dispatcher wait. On `Dispatchers.Main` it freezes the UI;
  on `Dispatchers.Default` it starves CPU work.
- **Look for:** blocking calls in `suspend` functions or coroutine builders
  without `withContext(Dispatchers.IO)`; `runBlocking` anywhere but `main`,
  tests and bridges from blocking code.
- **Probe:** inside `runBlocking`, four `launch { Thread.sleep(200) }` take
  about 800 ms, while four `launch { delay(200) }` take about 200 ms.
- **Severity hint:** by harm; blocking the main thread on Android is at least
  major.

### KT-H08: unobserved failures in `async` and detached scopes

- **What:** an `async` failure is kept in its `Deferred` until `await()`. In a
  `supervisorScope`, under a `SupervisorJob`, or in `GlobalScope` or another
  detached scope, nothing else reports it, so it disappears if nobody awaits.
  Coroutines launched in `GlobalScope` or a scope that is never cancelled
  outlive the work that started them.
- **Look for:** `async` results that are never awaited; `SupervisorJob()`
  passed to a builder; `GlobalScope`; scopes created ad hoc
  (`CoroutineScope(Dispatchers.IO).launch`) and never cancelled; missing
  `CoroutineExceptionHandler` at the top of a supervisor tree.
- **Probe:** `async(SupervisorJob()) { error("boom") }` inside `runBlocking`
  reports nothing, and the program continues normally.
- **Severity hint:** by harm; a lost failure that lets the program report
  success is at least moderate.

### KT-H09: integer overflow and conversions

- **What:** `Int` and `Long` arithmetic wraps silently; `toInt()` on a `Long`
  keeps the low bits; `toInt()` on a `Double` truncates toward zero and maps
  `NaN` to 0; `/` on integers truncates and `%` takes the sign of the
  dividend.
- **Look for:** sizes, offsets, counts, money and time computed in `Int`;
  `toInt()` on values that may exceed `Int` range (file sizes, timestamps in
  milliseconds); `%` used for bucketing values that may be negative (use
  `mod()`).
- **Probe:** `Int.MAX_VALUE + 1` is `-2147483648`; `3_000_000_000L.toInt()` is
  `-1294967296`; `(-7) % 2` is `-1`; `Double.NaN.toInt()` is `0`.
- **Severity hint:** by harm.

### KT-H10: secrets in data class `toString()`

- **What:** a data class's generated `toString()` prints every primary
  constructor property, so logging or interpolating the object writes
  passwords, tokens and keys to logs, crash reports and exception messages.
- **Look for:** data classes with properties named or typed like secrets
  (`password`, `token`, `secret`, `apiKey`, `credentials`, `privateKey`) that
  don't override `toString()`; such objects in log calls, string templates or
  exception messages.
- **Probe:** `data class Credentials(val user: String, val password: String)`,
  then `"login with ${Credentials("ann", "hunter2")}"` gives `login with
  Credentials(user=ann, password=hunter2)`.
- **Severity hint:** by harm; a secret reaching shared logs is a security
  finding.

### KT-H11: calling open members during construction

- **What:** a base class's initializer runs before the subclass's properties
  are set, so an open function or property called from a base `init` block or
  property initializer sees the subclass's non-null properties as `null`.
- **Look for:** `init` blocks and property initializers in `open` or
  `abstract` classes that call `open` or `abstract` members, or pass `this`
  to code that does.
- **Probe:** `open class Base { init { describe() }; open fun describe() = ""
  }` and `class Sub : Base() { val name: String = "sub"; override fun
  describe() = "" + name.length }`: `Sub()` throws `NullPointerException`.
- **Severity hint:** by harm; often a crash on a path only some subclasses
  reach.

### KT-H12: mutating keys of hashed collections

- **What:** a data class with `var` properties changes its `hashCode()` when
  a property changes, so a set or map holding it can no longer find it, while
  still holding it.
- **Look for:** data classes with `var` properties used as map keys or set
  elements; mutation of objects already inserted.
- **Probe:** `data class Key(var id: Int)`, then `val s = hashSetOf(k);
  k.id = 2; s.contains(k)` is `false` while `s.size` is 1.
- **Severity hint:** by harm.

### KT-H13: sequences re-run and single-use sequences

- **What:** a `Sequence` is lazy: each terminal operation runs the whole chain
  again, repeating side effects and work; a sequence from an iterator
  (`iterator.asSequence()`, `generateSequence` with state, `sequence {}` over a
  stream) can be consumed only once.
- **Look for:** a sequence stored in a variable and consumed more than once;
  side effects in `map`, `filter` or `onEach` of a sequence; sequences over
  I/O.
- **Probe:** a sequence of three elements with a counting `map`, consumed by
  `count()` twice, runs the `map` 6 times; `listOf(1,
  2).iterator().asSequence()` counted twice throws `IllegalStateException:
  This sequence can be consumed only once.`
- **Severity hint:** by harm.

### KT-H14: `null` turned into the text `"null"`

- **What:** string templates, `toString()` and `+` on a nullable value turn
  `null` into the four characters `null`, which then flow into paths, URLs,
  SQL, file contents and messages without any error.
- **Look for:** nullable values in string templates or concatenation that
  build paths, URLs, queries, keys or output; `toString()` on nullable values.
- **Probe:** `val dir: String? = null; "/srv/$dir/data"` gives
  `/srv/null/data`.
- **Severity hint:** by harm; a `null` that becomes part of a path or key
  rates by what that path or key controls.

### KT-H15: default locale in formatting and case conversion

- **What:** `String.format()` and `"...".format()` use the default locale, so
  numbers and dates change format by machine (`1,50` under a German locale).
  The deprecated `toUpperCase()` and `toLowerCase()`, and Java's
  `String.toUpperCase()`, also follow the locale (the Turkish dotted `İ`);
  Kotlin's `uppercase()` and `lowercase()` don't.
- **Look for:** `format()` on output that is parsed, compared, stored or sent
  (use `Locale.ROOT`); `toUpperCase()`/`toLowerCase()`, or Java string case
  methods, on identifiers, keys or protocol text.
- **Probe:** with `Locale.setDefault(Locale.GERMANY)`, `"%.2f".format(1.5)`
  gives `1,50`; with the Turkish locale, Java's `"title".toUpperCase()` gives
  `TİTLE` while `"title".uppercase()` gives `TITLE`.
- **Severity hint:** by harm.

### KT-H16: floating-point equality and boxing

- **What:** `0.1 + 0.2 == 0.3` is false; and `==` on `Double` differs between
  primitive and boxed values: `NaN == NaN` is false for primitives and true
  for boxed values (`Any`, `Double?`, collections, data class equality), and
  `-0.0 == 0.0` is true for primitives and false boxed.
- **Look for:** `==` on floating-point values; money in `Double`; doubles in
  data classes, map keys or sets where `NaN` or `-0.0` can occur.
- **Probe:** `val a = Double.NaN; val b: Any = Double.NaN` gives `a == a`
  false and `b == b` true; `(-0.0 as Any) == (0.0 as Any)` is false.
- **Severity hint:** by harm.

### KT-H17: `assert()` is off by default on the JVM

- **What:** `assert()` checks run only when the JVM is started with `-ea`, so
  validation done with `assert()` doesn't run in production. `require()`,
  `check()` and `error()` always run.
- **Look for:** `assert()` outside tests that validates input, state or
  permissions.
- **Probe:** `assert(false) { "validation" }; println("assert did not fire")`
  prints the message when run with plain `java`.
- **Severity hint:** by harm; checks that guard security rate by what they
  guard.

### KT-H18: building against a newer JDK than the runtime

- **What:** a call can bind to a method that exists only in the JDK used for
  compiling. Since JDK 21, `list.removeFirst()`, `removeLast()`, `getFirst()`
  and `getLast()` on `MutableList` bind to the new `java.util.List` methods,
  which throw `NoSuchMethodError` on older JVMs and on Android below API 35.
  Any other newer JDK API fails the same way.
- **Look for:** builds that compile with a newer JDK than the oldest supported
  runtime, without `-Xjdk-release`, a matching `jvmToolchain`, or Android
  Lint's `NewApi` check; `removeFirst()` and `removeLast()` on lists in
  Android code (use `removeAt(0)` and `removeAt(lastIndex)`).
- **Probe:** compile `mutableListOf(1, 2, 3).removeFirst()` with JDK 21 or
  later; `javap -c` shows `InterfaceMethod
  java/util/List.removeFirst:()Ljava/lang/Object;`.
- **Severity hint:** critical where the supported runtime commonly lacks the
  method (a crash on a common path); major otherwise.

### KT-H19: path joins and containment checks

- **What:** `Path.resolve()` and `Paths.get(base, part)` discard the base when
  the part is absolute, while `File(base, part)` keeps it; `..` escapes the
  base in both; a string prefix check treats `/srv/data2` as inside
  `/srv/data`. Zip and tar entries are names from input.
- **Look for:** paths built from input, archive entries or other files;
  containment checked with `startsWith` on strings; archive extraction without
  checking that each normalized target stays inside the destination.
- **Probe:** `Path.of("/srv/base").resolve("/etc/passwd")` gives
  `/etc/passwd`; `File("/srv/base", "../etc/passwd").canonicalPath` gives
  `/srv/etc/passwd`; `"/srv/data2/x".startsWith("/srv/data")` is `true`.
  Check containment with
  `target.toAbsolutePath().normalize().startsWith(base.toAbsolutePath().normalize())`
  on `Path` objects (which compares whole components safely even when `base`
  is relative), or `.toRealPath()` when symlinks matter.
- **Severity hint:** by harm; reachable from untrusted input, rate as a
  security finding.

### KT-H20: `StateFlow` and conflation of equal values

- **What:** `MutableStateFlow` emits only when the new value is not equal to
  the old one, so mutating the held object in place and assigning it back
  emits nothing, and collectors miss the change. `SharedFlow` and
  `StateFlow` collectors may also miss intermediate values by design.
- **Look for:** `StateFlow` holding mutable objects (mutable collections, data
  classes with `var` or mutable properties) that are changed in place;
  `value = value` or `update { it.apply { ... } }` to signal a change.
- **Probe:** a `MutableStateFlow(State(mutableListOf()))` whose list is
  changed in place and then reassigned delivers one emission (the initial
  value) to its collector.
- **Severity hint:** by harm; stale UI or state is usually moderate.

### KT-H21: Java callers and Kotlin's lack of checked exceptions

- **What:** Kotlin functions don't declare the exceptions they throw, so Java
  callers can't catch a checked exception (`IOException`) from them without
  `@Throws`; default arguments are invisible to Java without
  `@JvmOverloads`; members of companion objects need `@JvmStatic` and
  `@JvmField` to look static.
- **Look for:** public Kotlin APIs in libraries or modules that Java code
  uses, which throw checked exceptions without `@Throws`, use default
  arguments without `@JvmOverloads`, or expose companion members without the
  annotations.
- **Probe:** a Java class calling such a function inside
  `try { ... } catch (IOException e)` fails to compile with `exception
  IOException is never thrown in body of corresponding try statement`.
- **Severity hint:** by harm; usually minor, moderate for public library API.

### KT-H22: reflection-based serializers and Kotlin types

- **What:** reflection-based serializers that don't know Kotlin (Gson, and
  Jackson without the Kotlin module) create objects without calling their
  constructors when there's no no-argument constructor, so non-null
  properties can be `null`, default values are ignored, and `init` validation
  never runs.
- **Look for:** Gson, or Jackson without `jackson-module-kotlin`, deserializing
  into Kotlin classes with non-null properties, defaults or `init` checks;
  kotlinx.serialization classes with properties that should be validated but
  have no `init` check.
- **Probe:** with Gson on the classpath, `Gson().fromJson("{}",
  Data::class.java)` for `data class Data(val name: String, val count: Int =
  5)` gives `name=null count=0`: a non-null property is `null`, and the
  default is ignored. (When every parameter has a default, Kotlin generates a
  no-argument constructor and Gson uses it, so the hazard needs at least one
  parameter without a default.)
- **Severity hint:** by harm; a `null` in a non-null property fails later,
  far from its cause.

### KT-H23: `Closeable` and `AutoCloseable` resources not closed deterministically

- **What:** streams, readers, JDBC `Connection`/`Statement`/`ResultSet`
  objects, OkHttp `ResponseBody`, Android `Cursor`, and sockets opened without
  `.use { }` or a `finally` close leak file descriptors, DB connections, or
  buffers—especially when an exception is thrown mid-path.
- **Look for:** `InputStream`, `OutputStream`, `FileInputStream`,
  `BufferedReader`, `ZipFile`, JDBC objects, `ResponseBody`, or `Cursor`
  acquired outside `.use { }` or `try`/`finally` (or only closed on the happy
  path).
- **Probe:** wrap a fake `AutoCloseable` (tracking `closed = true`) around the
  code path and trigger an exception before return; `closed` remains `false`.
- **Severity hint:** by harm; leaked connections or file descriptors on
  request/loop paths are at least moderate.

### KT-H24: thread locks across `suspend` points and shared mutable state in coroutines

- **What:** a coroutine can resume on a different thread after any `suspend`
  call, so holding a JVM `ReentrantLock` across a suspension point deadlocks
  or throws `IllegalMonitorStateException` on `unlock()`. Mutating shared
  `var` properties or collections concurrently from multiple coroutines or
  threads without synchronization races and corrupts state.
- **Look for:** `ReentrantLock.lock()` / `withLock` spanning a `suspend` call
  (use `kotlinx.coroutines.sync.Mutex` instead); mutable collections, maps, or
  counters shared across `launch`/`async` blocks on multi-threaded dispatchers
  (`Dispatchers.Default`, `Dispatchers.IO`) without synchronization, atomic
  types, or actor/single-thread confinement.
- **Probe:** acquire a `ReentrantLock`, call `withContext(Dispatchers.Default) { delay(10) }`,
  then `unlock()`: throws `IllegalMonitorStateException` when resumed on a
  different worker thread; or increment a shared `var n = 0` from 100
  concurrent `Dispatchers.Default` coroutines and observe lost updates.
- **Severity hint:** by harm; lock failure or corrupted shared state on a
  concurrent path is at least major.

## Unsafe APIs

| API | Risk | Safe alternative |
|---|---|---|
| `ObjectInputStream` on untrusted data (Java serialization) | runs code through gadget chains | a data-only format (kotlinx.serialization, JSON); an `ObjectInputFilter` allow-list if it must stay |
| Jackson polymorphic typing (`activateDefaultTyping`, `@JsonTypeInfo(use = Id.CLASS)`) on untrusted input | builds arbitrary classes | named subtypes (`Id.NAME`) with a registered list; kotlinx.serialization sealed hierarchies |
| `Runtime.exec(String)`, `ProcessBuilder("sh", "-c", "... $value")` | command injection | `ProcessBuilder(listOf("prog", arg))` with separate arguments; no shell |
| SQL built with string templates (`"... WHERE id = $id"`), including Exposed `exec()` and Room raw queries | injection | prepared statements and bound parameters; Room `@Query` parameters; Exposed's DSL |
| `DocumentBuilderFactory`, `SAXParserFactory`, `XMLInputFactory` with defaults on untrusted XML | external entities (XXE) | disable DTDs and external entities (`disallow-doctype-decl`), or a parser configured safely by default |
| `kotlin.random.Random`, `java.util.Random`, `Math.random()` for tokens, keys or passwords | predictable | `java.security.SecureRandom` |
| `MessageDigest.getInstance("MD5")`, `"SHA-1"` for security | broken digests | SHA-256 or stronger; a password hash (bcrypt, scrypt, Argon2, PBKDF2) for passwords |
| `X509TrustManager` that accepts all certificates; `HostnameVerifier { _, _ -> true }`; OkHttp with a trust-all `sslSocketFactory` | no server authentication | the platform defaults; certificate pinning or a custom trust store where needed |
| `File(base, name)`, `Path.resolve(name)` and archive entry names from input | path traversal (KT-H19) | normalize and check containment on `Path` objects; reject absolute names and `..` |
| `Class.forName()`, `KClass` lookups and reflection on names from input | loads and runs arbitrary classes | an explicit map from allowed names to types |
| `js("...")` with interpolated values (Kotlin/JS); `WebView.addJavascriptInterface` with `javaScriptEnabled` (Android) | script injection; JavaScript calling into the app | typed external declarations; no JavaScript interface for untrusted content |
| secrets in data classes, logs, `SharedPreferences`, or `BuildConfig` fields | exposure in logs, backups and decompiled apps (KT-H10) | override `toString()`; a secret store (Android Keystore); secrets supplied at run time, never in source |
| `String.format()` with a format from input | wrong output, `IllegalFormatException` | constant formats; templates with escaped values |

## Idioms

Prefer these, and report their reimplementation where it adds code or risk:

- **Null safety:** `?.`, `?:`, `let`, `requireNotNull()`, `checkNotNull()`,
  smart casts after checks, rather than `!!` or `if (x != null) x!!`.
- **Preconditions:** `require()` for arguments, `check()` for state,
  `error()` for unreachable states; not `assert()` (KT-H17).
- **Resources:** `use { }` for anything `Closeable` or `AutoCloseable`;
  `useLines { }` for reading lines lazily.
- **Collections:** `buildList`, `buildMap`, `associateBy`, `groupBy`,
  `partition`, `chunked`, `windowed`, `zip`, `firstOrNull`, `sumOf`; read-only
  types in public APIs; `asSequence()` for long chains over large
  collections, consumed once.
- **Types:** `sealed` classes and interfaces with exhaustive `when` (no
  `else`, so a new case is a compile error); `data class` for values;
  `@JvmInline value class` for typed identifiers; `enum.entries` (1.9) rather
  than `values()`.
- **Strings:** templates rather than concatenation; `buildString`;
  `trimIndent()` for multi-line literals; `uppercase()`/`lowercase()`;
  `Regex` with raw strings (`"""\d+"""`).
- **Coroutines:** structured concurrency (`coroutineScope`,
  `supervisorScope`, lifecycle scopes on Android); `withContext(Dispatchers.IO)`
  around blocking calls; `ensureActive()` in long loops; rethrow
  `CancellationException`; `Flow` for streams.
- **Time:** `kotlin.time.Duration` and `java.time` rather than `Long`
  milliseconds and `java.util.Date`.
- **Interop:** `@Throws`, `@JvmOverloads`, `@JvmStatic` and `@JvmField` on
  API that Java code calls; JSpecify or JetBrains nullability annotations on
  Java code that Kotlin calls.
- **Errors:** catch the narrowest exception at the narrowest point; keep the
  cause (`throw IllegalStateException("...", e)`); reserve broad handlers for
  top-level boundaries that report and exit.

## Packaging

- **Where dependencies are declared:** Gradle build scripts
  (`build.gradle.kts`, convention plugins in `buildSrc/` or `build-logic/`),
  the version catalog `gradle/libs.versions.toml`, `pom.xml` for Maven, and
  for distribution packages, RPM spec files and `debian/control`.
- **Where the policy is usually stated:** the contributor guide, the README,
  agent instruction files, the version catalog's layout, dependency
  verification (`gradle/verification-metadata.xml`) and lock files
  (`gradle.lockfile`).
- **Checks:**
  - every new dependency is declared where the project declares them (the
    catalog, if it has one), at a version consistent with the rest;
  - `api` against `implementation`: `api` exposes a dependency to every
    consumer, and is a library's public contract;
  - kotlinx libraries (coroutines, serialization) at versions compatible with
    the Kotlin version in use, and the Kotlin plugin and standard library
    aligned;
  - no new repositories (`mavenLocal()`, `jitpack`, unknown URLs) without a
    reason; dependency verification metadata and lock files updated together
    with dependencies;
  - the Gradle wrapper's `distributionUrl` from `services.gradle.org`, with
    `distributionSha256Sum` where the project uses it;
  - for libraries: a binary compatibility check (`apiCheck`) passes, or the
    `.api` file changes are intended;
  - code copied from elsewhere carries its attribution and a compatible
    license.

## Known false positives

Do not report these as hazards:

- `!!` in tests, and `!!` right after a check the compiler can't follow,
  with a comment saying why.
- `lateinit` for properties set by dependency injection, test setup
  (`@BeforeEach`), or Android lifecycle methods (`onCreate`), and read only
  after them.
- `runBlocking` in `main()`, in tests, and in bridges from blocking APIs that
  must return a value.
- `GlobalScope` with `@OptIn(DelicateCoroutinesApi::class)` for work that is
  meant to live as long as the application, with a comment saying so.
- `catch (e: Exception)` at a top-level boundary that logs and exits or
  reports failure, and in coroutines where it rethrows
  `CancellationException` first.
- Platform types from Java APIs annotated with JSpecify, JetBrains, Android
  or JSR-305 nullability annotations: the compiler enforces those.
- `===` on objects, enum entries, and sentinel values.
- Data classes whose `toString()` contains no sensitive values.
- Mutable collections that never leave the function or class that owns them.
- `@Suppress("...")` with a specific inspection or rule name and an evident
  reason. A blanket suppression, or a file-level suppression of a hazard
  listed here, is a minor finding.
- detekt or ktlint rules the project doesn't enable.
