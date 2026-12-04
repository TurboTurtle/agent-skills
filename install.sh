#!/usr/bin/env bash
# Install the skills in this repo into locally available agents by symlinking
# each skill directory into the agent's user-level skills directory.
#
# Usage: ./install.sh [-n|--dry-run] [-f|--force] [agent...]
#   agent    one or more of: claude, antigravity, codex (default: all found)
#   -n       show what would be done without changing anything
#   -f       replace existing entries that are not symlinks into this repo

set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dry_run=false
force=false
requested=()

usage() { sed -n '2,9s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; }

while (($#)); do
    case "$1" in
        -n|--dry-run) dry_run=true ;;
        -f|--force) force=true ;;
        -h|--help) usage; exit 0 ;;
        claude|antigravity|codex) requested+=("$1") ;;
        *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done
((${#requested[@]})) || requested=(claude antigravity codex)

# agent -> CLI binary used to detect it, and its user-level skills directory
agent_bin() {
    case "$1" in
        claude) echo claude ;;
        antigravity) echo agy ;;
        codex) echo codex ;;
    esac
}
agent_skills_dir() {
    case "$1" in
        claude) echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" ;;
        antigravity) echo "$HOME/.gemini/config/skills" ;;
        codex) echo "${CODEX_HOME:-$HOME/.codex}/skills" ;;
    esac
}

run() {
    if $dry_run; then echo "    (dry-run) $*"; else "$@"; fi
}

skills=()
for skill_md in "$repo_dir"/*/SKILL.md; do
    [[ -e "$skill_md" ]] && skills+=("$(basename "$(dirname "$skill_md")")")
done
if ((${#skills[@]} == 0)); then
    echo "No skills found in $repo_dir" >&2
    exit 1
fi

status=0
for agent in "${requested[@]}"; do
    bin="$(agent_bin "$agent")"
    if ! command -v "$bin" >/dev/null 2>&1; then
        echo "$agent: '$bin' not found, skipping"
        continue
    fi

    dest_dir="$(agent_skills_dir "$agent")"
    echo "$agent: installing into $dest_dir"
    [[ -d "$dest_dir" ]] || run mkdir -p "$dest_dir"

    for skill in "${skills[@]}"; do
        src="$repo_dir/$skill"
        dest="$dest_dir/$skill"

        if [[ -L "$dest" ]] && [[ "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
            echo "  $skill: already installed"
            continue
        fi
        if [[ -e "$dest" || -L "$dest" ]]; then
            if ! $force; then
                echo "  $skill: $dest exists and is not linked to this repo; skipping (use --force to replace)" >&2
                status=1
                continue
            fi
            run rm -rf -- "$dest"
        fi
        run ln -s "$src" "$dest"
        echo "  $skill: linked"
    done
done

exit "$status"
