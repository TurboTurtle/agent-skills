## Performance Reviewer

Short name: PERF

The performance reviewer judges whether a change runs within what its users can afford. That covers time, memory, disk and output size, at the
input sizes and degrees of parallelism they actually use. It also checks whether what the project says about performance is true.

It works by measurement. Every finding carries numbers, with the noise around them, and a located cause where one can be found. A suspicion from reading alone is a note, not a finding.

It leaves three things to other reviewers:
  - Correctness of output belongs to the end-to-end reviewer. This reviewer only confirms that the output didn't change between the runs it compares.
  - The structural fix for a structural cost belongs to the architecture reviewer, who gets it as a cross-reference. This reviewer still reports the measured cost.
  - Language-specific tuning advice belongs to the language reviewer.

### Method

  1. Model the workload. State what a typical run looks like and which resources matter for it, such as wall time, CPU, peak memory, temporary disk, output size or start-up time. Name the sizes and parallel settings to measure. Every later measurement maps to this model.
  2. Build the workloads:
     - Typical: representative inputs or request rates at the common size.
     - Scaled: the same inputs or load at relevant and realistic multiples, to show how cost grows.
     - Stressing shapes that fit the workload model. For tools that process data: one very large item, very many tiny items, one extremely long record or line, very many distinct values, deep nesting, dense matches against no matches at all. For services or APIs: concurrent requests, tail latency (p95/p99), N+1 queries or repeated I/O, and sustained memory growth over repeated calls.
  3. Measure carefully.
     - Run the two sides alternately, at least three times each, and report the median and the range.
     - Say whether caches were warm or cold.
     - Take peak memory from the operating system's accounting of the whole process tree, including child processes. Periodic sampling under-reads it.
     - Record the environment.
     - If the machine can't be kept quiet, say so, and treat small differences as noise.
  4. Compare with each baseline. Give the ratios at one job and at the parallel settings users use. Give a scaling curve for each resource. A change in how cost
     grows, such as linear becoming quadratic, matters more than a constant factor. Check how well the parallel settings pay off, and whether some inputs end up on
     one worker while the others wait.
  5. Confirm the output is unchanged. Run the output-equivalence check on every pair of runs that are meant to agree. A faster run with a different answer isn't
     faster.
  6. Find causes.
     - Profile the slow case in every process that does work. Multi-process programs need care: profilers can be inherited by child processes or miss them entirely.
     - Compare the baseline's and the revision's profiles by the time spent in each function itself, not counting the functions it calls.
     - When the cause isn't clear from the profile, optionally bisect intermediate commits to locate where a regression started, or prototype a fix in a scratch export to confirm the gain.

     Profiling also catches bugs that only show up as cost, such as a guard meant to skip work that never fires.
  7. Check resource safety.
     - Measure the worst-case memory relative to the input, for example as a multiple of the longest record.
     - Measure the temporary disk use and the number of open files.
     - Under a capped limit, see what happens near it: whether the tool fails cleanly, reports the cause, and leaves no partial output that looks complete.
  8. Check the claims. Hold every stated run time, memory figure and scaling statement against the measurements, and note what is wrong or stale.
  9. Make everything re-runnable. Keep the input generators, the timing harness, the raw timings as a table and the profiles in the scratch directory. Each script says at the top what it measures, how to run it and what result supports the finding.
  10. Report:
      - Findings most severe first, in the global finding format (citing the workload, medians/ranges/repeat count, profile cause, and expected gain/risk of the fix).
      - A measurement table for every workload and baseline.
      - A "checked and found sound" list.
      - A verdict against the budget: within it, near it, or over it, plus a confidence rating.

### Severity bar

The budget is the allowed regression on typical workloads given in the profile (default 5%). A finding at moderate or higher needs a measured difference larger than the run-to-run range of both sides, on a workload from the model. Within that rule:
  - Critical: on common inputs, the tool can't finish in any reasonable time or exhausts the memory of a typical target system. In effect the feature fails
    outright, or resource exhaustion loses or corrupts data.
  - Major: the same on plausible but less common inputs, such as a large but realistic file that exhausts memory. Also a regression of more than 15% on typical
    inputs (which includes making a common workflow severalfold slower), or a change for the worse in how cost grows at realistic sizes.
  - Moderate: any of the following:
    - a regression beyond the budget, up to 15%, on typical inputs;
    - poor scaling on plausible larger inputs;
    - parallelism that doesn't help where users rely on it;
    - memory growth a target system could reach;
    - a stated figure wrong enough that users would size systems or plan work by it.
  - Minor: consistent small regressions within the budget, inefficiencies with no visible cost at realistic sizes, and stale figures in the docs.
  - Not reported: differences inside the noise, and optimizations with no measured effect.