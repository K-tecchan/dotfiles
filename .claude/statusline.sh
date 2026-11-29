#!/bin/bash
#
# Claude Code status line.
#
# Line 1: [model] 📁 dir | 🌿 branch +staged ~modified
# Line 2: context usage bar | session cost | elapsed time

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------
readonly CYAN='\033[36m'
readonly GREEN='\033[32m'
readonly YELLOW='\033[33m'
readonly RED='\033[31m'
readonly RESET='\033[0m'

readonly BAR_WIDTH=10
readonly CACHE_MAX_AGE=10 # seconds

# ---------------------------------------------------------------------------
# Parse input (a single jq call instead of one per field)
# ---------------------------------------------------------------------------
IFS=$'\t' read -r MODEL DIR COST PCT DURATION_MS < <(
    jq -r '[
        .model.display_name // "?",
        .workspace.current_dir // ".",
        .cost.total_cost_usd // 0,
        (.context_window.used_percentage // 0 | floor),
        .cost.total_duration_ms // 0
    ] | @tsv'
)

# Clamp to 0..100 so the bar never overflows.
((PCT < 0)) && PCT=0
((PCT > 100)) && PCT=100

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

# Print the color for the context bar based on usage percentage.
bar_color() {
    if ((PCT >= 90)); then
        echo "$RED"
    elif ((PCT >= 70)); then
        echo "$YELLOW"
    else
        echo "$GREEN"
    fi
}

# Print a progress bar such as "███░░░░░░░".
progress_bar() {
    local filled=$((PCT * BAR_WIDTH / 100))
    local empty=$((BAR_WIDTH - filled))
    local fill pad
    printf -v fill "%${filled}s"
    printf -v pad "%${empty}s"
    echo "${fill// /█}${pad// /░}"
}

# Print the file's modification time as epoch seconds (macOS, then Linux).
mtime() {
    stat -f %m "$1" 2>/dev/null || stat -c %Y "$1" 2>/dev/null || echo 0
}

# Print "branch|staged|modified" for DIR, cached per directory
# because git commands can be slow in large repositories.
git_info() {
    local key cache
    key=$(printf '%s' "$DIR" | cksum | cut -d' ' -f1)
    cache="${TMPDIR:-/tmp}/statusline-git-${key}"

    if [[ ! -f $cache ]] || (($(date +%s) - $(mtime "$cache") > CACHE_MAX_AGE)); then
        if git -C "$DIR" rev-parse --git-dir >/dev/null 2>&1; then
            local branch staged modified
            branch=$(git -C "$DIR" branch --show-current 2>/dev/null)
            staged=$(git -C "$DIR" diff --cached --numstat 2>/dev/null | wc -l | tr -d ' ')
            modified=$(git -C "$DIR" diff --numstat 2>/dev/null | wc -l | tr -d ' ')
            echo "${branch}|${staged}|${modified}" >"$cache"
        else
            echo "||" >"$cache"
        fi
    fi

    cat "$cache"
}

# ---------------------------------------------------------------------------
# Build output
# ---------------------------------------------------------------------------
IFS='|' read -r BRANCH STAGED MODIFIED < <(git_info)

COST_FMT=$(printf '$%.2f' "$COST")
MINS=$((DURATION_MS / 60000))
SECS=$((DURATION_MS % 60000 / 1000))

line1="${CYAN}[${MODEL}]${RESET} 📁 ${DIR##*/}"
[[ -n $BRANCH ]] && line1+=" | 🌿 ${BRANCH} +${STAGED} ~${MODIFIED}"

line2="$(bar_color)$(progress_bar)${RESET} ${PCT}%"
line2+=" | ${YELLOW}${COST_FMT}${RESET}"
line2+=" | ⏱️ ${MINS}m ${SECS}s"

echo -e "$line1"
echo -e "$line2"
