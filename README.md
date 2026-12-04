# agent-skills

A collection of locally developed agent skills that I have found useful.

| Skill | Description |
|-------|-------------|
| [code-review-loop](code-review-loop/SKILL.md) | Multi-round review-and-fix loop for production readiness. Independent reviewer subagents review a change, findings are validated and fixed with tests, and fixes are re-reviewed until an exit criterion or round cap is reached. Can also run review-only to draft a fix plan. |
| [eli5](eli5/SKILL.md) | "Explain Like I'm 5" — turns a codebase, directory, document, URL, repo, or technical topic into a clear, accurate Markdown explanation tailored to an audience level (exec through principal). |

## Installing

`install.sh` symlinks each skill into the user-level skills directory of every supported agent it finds on your `PATH`:

| Agent | Detected by | Skills directory |
|-------|-------------|------------------|
| Claude Code | `claude` | `~/.claude/skills` |
| Antigravity | `agy` | `~/.gemini/config/skills` |
| Codex | `codex` | `~/.codex/skills` |

```sh
./install.sh              # install into every agent found
./install.sh claude       # install into specific agents only
./install.sh --dry-run    # show what would change
./install.sh --force      # replace conflicting entries that aren't links to this repo
```

Because the skills are symlinked, pulling updates to this repo updates the installed skills.
