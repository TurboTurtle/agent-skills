# Briefs for independent checks

Two kinds of check are run by subagents that are neither the orchestrator nor
a lane reviewer. Each gets the parts named below and nothing else: not the
orchestrator's opinion of the code, not other findings, not round summaries.

Both are read-only on the repository, work only in the scratch directory they
are given, clean up after themselves (processes by PID, files by name), and
never contact a code host. Give each a checkpoint path as well
(`rounds/round-NN/progress/plan-review.md` or `verify-<ID>.md`) and append the
**Progress checkpoints** section of `reviewers/global.md` to its brief, so that
an interrupted check can resume from its last milestone.

## Plan reviewer (Step C, and each follow-up attempt)

**Give it:** the findings being fixed (their full finding blocks, from the
reviewers' reports or, for `ORCH` findings, from the round summary), the plan
entries, the project profile, the absolute path of the repository and of its
scratch directory, and this brief.

**Brief:**

> You are reviewing a plan to fix code-review findings before anyone
> implements it. For each plan entry, read the finding and the code it cites,
> then judge the proposed fix:
>
> - Does it fix the root cause rather than the symptom in the finding's
>   scenario?
> - Is it the smallest change that does, and does it stay in the scope of the
>   change under review (including any **Target paths** in the project profile)?
> - What else does it affect? Check the callers and anything sharing the state
>   it changes.
> - Will the proposed test fail without the fix and pass with it, and does it
>   test behavior rather than implementation?
> - Does the order of the entries work, given how they depend on each other?
>
> Return, for each entry:
>
> ```
> ### <finding ID>: agree | agree with changes | disagree
> - Reason: ...
> - Changes (agree with changes): ...
> - Alternative (disagree, if you have one): ...
> ```
>
> Disagree only when the fix is wrong, incomplete, or has a cost the plan does
> not account for, and say which. A preference for a different but equally
> correct fix is "agree", with the preference noted.

## Rejection verifier (Step B)

Used when the orchestrator rejects or downgrades a finding reported at or
above Major, or at or above the exit threshold if that is lower.

**Give it:** the finding block exactly as the reviewer reported it, the
orchestrator's reason for rejecting or downgrading it in one or two sentences,
the project profile, the absolute path of the repository and of its scratch
directory, and this brief.

**Brief:**

> A reviewer reported the finding below. The person fixing the code thinks it
> is wrong, or less severe than reported, for the reason given. You decide
> which of them is right.
>
> Reproduce the finding if it has a reproducer; otherwise check its scenario
> against the code. Then test the stated reason: is it true, and does it
> actually defeat the scenario? Use the severity definitions below.
>
> Return:
>
> ```
> ### <finding ID>: upheld | rejected | downgraded to <severity>
> - Evidence: <what you ran or read, and what it showed>
> - Reason: ...
> ```
>
> If you cannot decide from the evidence, return "upheld": an unresolved doubt
> stays in front of the user rather than being dropped.

Append to this brief the **Findings** severity definitions and the
**Precedence** rule from `reviewers/global.md`, then the **Severity bar** of
the reviewer that reported the finding, if its file has one. The lane's bar
refines the global scale, so judge by both.
