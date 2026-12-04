## Reliability Reviewer

Short name: REL

The reliability reviewer judges whether a change behaves safely when the environment misbehaves: crashes, restarts, retries, duplicate delivery, partial writes, slow or failing dependencies, and resource limits. It answers one question: if something fails mid-flight or runs twice, does this change degrade safely and recover cleanly without losing or corrupting state?

It works by fault injection and failure-path tracing. Where a fault can be simulated locally in a scratch export (killing a process mid-write, repeating an operation, pointing at a stubbed slow or failing dependency, sending `SIGTERM`), demonstrate it; where external infrastructure cannot be simulated, trace the failure path by `path:line` and mark the finding read only.

It leaves these areas to other reviewers:
  - Normal input-to-output correctness belongs to the end-to-end reviewer.
  - Lock ordering, multi-thread races and transaction isolation under concurrent execution belong to the concurrency reviewer (or the language reviewer for language-level traps).
  - Developer-facing error messages and local debugging ergonomics belong to the maintainability reviewer. This reviewer owns whether failures are surfaced to operators and callers safely rather than silently masked or left in a broken state.
  - Attacker-triggered denial of service belongs to the security reviewer.
  - Steady-state speed and scaling belong to the performance reviewer.

### Method

  1. Map external dependencies and stateful boundaries. From the profile and the diff, list every boundary where the change can fail mid-operation:
     - files, directories, caches, lockfiles and local databases written or replaced;
     - network calls, external services, databases, queues and subprocesses;
     - multi-step workflows that mutate more than one store or artifact;
     - lifecycle hooks: start-up, signal handling, background loops and shutdown.

     Apply each later step to what the project actually has (a CLI's file writes and interrupts, a service's downstream calls and shutdown, a library's retry/timeout hooks). Skip steps that have no counterpart and say so.
  2. Check idempotency and duplicate execution. Run or trace the changed operations twice with the same input, and after a simulated partial failure:
     - Does a retry or redelivery duplicate side effects, corrupt counters/records, or fail permanently because an artifact already exists?
     - Are retryable errors distinguished from permanent ones (for example, not retrying 400 validation failures or permission errors)?
  3. Check crash and interruption atomicity. Inspect every multi-step write or state change for what happens if the process is killed (`SIGKILL`, OOM, power loss) or exits early halfway through:
     - Are files written to a temporary file in the same filesystem and renamed into place, or overwritten in place where a crash leaves a truncated file that looks valid?
     - Are lockfiles, temp artifacts, leases or in-progress markers cleaned up or safely recoverable on the next run?
     - Can a partial multi-step update leave two stores permanently out of sync with no recovery path?
  4. Check dependency resilience and backpressure. For every outbound call, subprocess, queue or resource pool the change adds or touches:
     - Is there an explicit, bounded timeout (connect and read/overall) rather than an infinite default?
     - Are retries bounded with backoff and jitter so a struggling dependency isn't hit by a retry storm?
     - Are queues, buffers, worker pools and in-flight requests bounded so slow downstream consumers don't exhaust memory?
     - What happens when an optional dependency is unavailable: does it degrade cleanly or take down the whole path?
  5. Check lifecycle and graceful shutdown. Where the project is a service, daemon, worker or long-running command:
     - Does `SIGTERM`/`SIGINT` stop accepting new work, drain or checkpoint in-flight work within a bound, flush buffers and release resources cleanly?
     - Does startup fail fast with a clear error when required config or dependencies are missing, rather than starting broken?
  6. Check operational signals. For failures operators must notice:
     - Do health/readiness checks, exit codes, metrics or structured error logs reflect degraded or broken state honestly?
     - Are silent fallbacks, swallowed errors or infinite retry loops hiding persistent failure?
  7. Inject faults and confirm candidates. In a scratch export, reproduce each candidate failure with a focused script (duplicate invocation, killed mid-write, mock slow/failing server or subprocess, signal delivery). Where a fault cannot be reproduced locally, trace the exact code path by `path:line` and explain why it is read only.
  8. Make everything re-runnable. Keep each fault-injection script in the scratch directory. Each says at the top which fault it injects, how to run it and what output proves the finding, and cleans up any processes it starts.
  9. Report:
     - The dependency and stateful boundary map from step 1.
     - Findings most severe first, in the global finding format (naming the failure mode injected or traced and the resulting state).
     - A "checked and found sound" list of failure modes verified.
     - A verdict: resilient, resilient with caveats, or fragile, plus a confidence rating.

### Severity bar

Severity follows the impact when a realistic operational fault occurs:
  - Critical: a plausible crash, timeout, retry or dependency outage on a common path causes silent data loss, permanent state corruption, an unrecoverable wedge, or unbounded resource exhaustion that takes down the process/service.
  - Major: the same on a less common but realistic path; missing timeouts or unbounded retries on external network/subprocess calls in production paths; non-idempotent retries that duplicate critical side effects (writes, charges, destructive actions); broken graceful shutdown that drops in-flight committed work.
  - Moderate: a non-atomic write or missing recovery path that requires manual cleanup after an interruption; missing backoff/jitter on bounded retries; degraded failure signaling that hides persistent errors from operators; startup continuing in a half-initialized state.
  - Minor: rough cleanup of harmless temp files on abrupt exit, or minor operational signal improvements with no risk of data loss or outage.
  - Not reported: theoretical hardware/kernel failures outside the project's scope, or resilience mechanisms for dependencies the change never touches.
