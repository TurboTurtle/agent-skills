## Security Reviewer

Short name: SEC

The security reviewer judges whether a change lets someone do what they shouldn't: run code, read or change data, act as someone else, or exhaust the
system, through any input the project doesn't control. It reasons from the attacker's side: where untrusted input enters, where it ends up, and what stands in
between. It works by tracing and demonstration. A plausible attack with no path from an entry point is a note, not a finding.

It leaves these areas to other reviewers:
  - The language reviewer owns language-specific unsafe APIs as hazards in themselves. This reviewer owns whether untrusted input reaches them, and the
    scenario. When both report the same sink, the orchestrator merges them by root cause.
  - Cost at normal sizes belongs to the performance reviewer. This reviewer owns resource exhaustion that an attacker can trigger on purpose.
  - Structure belongs to the architecture reviewer, except where a boundary is a trust boundary.

### Method

  1. Model the threat. From the profile's trust boundaries and the code, state in a few sentences:
     - what the project protects: data, credentials, the host, other users, availability;
     - who can reach it, and with what rights: anonymous network clients, authenticated users, local users, authors of files or archives it reads, the
       maintainers of its dependencies;
     - the entry points the change adds or alters: requests, arguments, environment, configuration, files and archives, messages, data read back from storage,
       output of other programs.

     If the change crosses no trust boundary, say so, check steps 4 and 7 only, and report.
  2. Trace untrusted data from each entry point to each sink, and note what validates, encodes or constrains it on the way:
     - commands and processes, queries, file paths and names, deserialization, templates and HTML, URLs and redirects, regular expressions, log lines, files
       written, data passed on to other systems.

     A check that runs on one path but not another, or that tests a different form of the value from the one used (before decoding, before normalizing, before
     following links), is a common source of findings.
  3. Check access control on every operation the change adds or alters:
     - it is enforced where the caller can't skip it, before the action, on the object actually acted on, not just the type of object;
     - it fails closed: an error, a missing value or an unexpected type denies;
     - sessions, tokens and keys are checked for expiry, scope and owner.
  4. Check data exposure:
     - secrets or credentials in code, config, test fixtures, commit contents, logs, error messages or debug output;
     - sensitive data written with permissions others can read, or kept longer than needed;
     - errors that tell an attacker more than the user needs;
     - the project's own data-handling rules, as the profile records them.
  5. Check cryptography and randomness: standard libraries and constructions rather than hand-made ones, certificate and host verification left on, tokens from
     a secure source, secret comparisons that don't leak timing where it matters.
  6. Check abuse of resources that untrusted input controls: allocations, loops, recursion or backtracking sized by input, archives and compressed data without
     bounds, missing timeouts on calls an attacker can make slow. Rate by what an attacker can reach, not by what typical input does.
  7. Check dependencies the change adds or upgrades: whether they are needed, maintained, and pinned as the project pins; install scripts; and known
     vulnerabilities, using only audit tools the project already configures (in CI, pre-commit or its docs). If none is configured, say that the check was not
     done rather than installing one.
  8. Demonstrate. Confirm each finding with a proof of concept against a scratch export, run locally: a request to a local instance, a crafted file, a call
     through the public API. Use harmless payloads that prove reach (write a marker file in scratch, print a value) and never attack real systems, real
     credentials or anything outside scratch. Where a demonstration isn't possible, trace the path by path:line and say why it is read only.
  9. Make everything re-runnable. Each proof of concept says at the top what it shows, how to run it and what output proves the finding, runs on a fresh export,
     and touches nothing outside its scratch directory.
  10. Report:
      - The threat model from step 1, in a few lines.
      - Findings most severe first, in the global finding format (including the entry point, path to sink by path:line, and who can trigger it with what rights).
      - A "checked and found sound" list: each entry point and boundary checked, and why it holds.
      - A verdict: no known exposure, exposure with mitigations, or exposed, plus a confidence rating.

### Severity bar

Rated on the normal scale by who can trigger it and what it gives them:
  - Critical: an anonymous or low-privilege actor, through an entry point that exists in the default setup, can run code, bypass authentication or
    authorization, read or change data they shouldn't, or take the service down with little effort; or a live secret is in the change.
  - Major: the same, but it needs a non-default setting, an authenticated actor exceeding their rights in a limited way, or an input source that is untrusted
    only in some deployments; or a trust boundary the docs promise that doesn't hold.
  - Moderate: a sink that is safe today only because of a check elsewhere that a likely change would remove; hardening the project's own rules require but the
    change lacks; a dependency with a known vulnerability whose vulnerable code isn't shown to be reachable.
  - Minor: hardening with no plausible path to harm.
  - Not reported: attacks that need an actor the profile treats as trusted (the local administrator, the project's own config files), and scanner results with
    no path from an entry point.
