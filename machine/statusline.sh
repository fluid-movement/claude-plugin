#!/bin/bash
input=$(cat)

MODEL=$(echo "$input" | jq -r '.model.display_name')
DIR=$(echo "$input" | jq -r '.workspace.current_dir')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
FIVE_H=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
WEEK=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

GREEN='\033[32m'; YELLOW='\033[33m'; RED='\033[31m'; CYAN='\033[36m'; RESET='\033[0m'

if [ "$PCT" -ge 90 ]; then BAR_COLOR="$RED"
elif [ "$PCT" -ge 70 ]; then BAR_COLOR="$YELLOW"
else BAR_COLOR="$GREEN"; fi

BAR_WIDTH=10
FILLED=$((PCT * BAR_WIDTH / 100))
EMPTY=$((BAR_WIDTH - FILLED))
BAR=""
[ "$FILLED" -gt 0 ] && printf -v FILL "%${FILLED}s" && BAR="${FILL// /█}"
[ "$EMPTY" -gt 0 ] && printf -v EMPTY_PAD "%${EMPTY}s" && BAR="${BAR}${EMPTY_PAD// /░}"

BRANCH=""
if git -C "$DIR" rev-parse --git-dir > /dev/null 2>&1; then
    BRANCH=$(git -C "$DIR" branch --show-current 2>/dev/null)
fi

LIMITS=""
[ -n "$FIVE_H" ] && LIMITS="5h:$(printf '%.0f' "$FIVE_H")%"
[ -n "$WEEK" ] && LIMITS="${LIMITS:+$LIMITS }7d:$(printf '%.0f' "$WEEK")%"

# Left side: model, folder, git branch (plain copy kept for width math)
LEFT_PLAIN="[$MODEL] ${DIR##*/}"
LEFT="${CYAN}[$MODEL]${RESET} ${DIR##*/}"
if [ -n "$BRANCH" ]; then
    LEFT_PLAIN="$LEFT_PLAIN | $BRANCH"
    LEFT="$LEFT | $BRANCH"
fi

# Right side: context bar/pct and usage limits (plain copy kept for width math)
RIGHT_PLAIN="$BAR ${PCT}% ctx"
RIGHT="${BAR_COLOR}${BAR}${RESET} ${PCT}% ctx"
if [ -n "$LIMITS" ]; then
    RIGHT_PLAIN="$RIGHT_PLAIN | $LIMITS"
    RIGHT="$RIGHT | $LIMITS"
fi

# Claude Code's UI reserves a few columns beyond COLUMNS for its own
# spacing/notifications, so back off from the full width to avoid
# getting truncated with "..." at the right edge.
SAFETY_MARGIN=8
WIDTH=$(( ${COLUMNS:-80} - SAFETY_MARGIN ))
GAP=$((WIDTH - ${#LEFT_PLAIN} - ${#RIGHT_PLAIN}))
[ "$GAP" -lt 1 ] && GAP=1
printf -v SPACER "%${GAP}s" ""

echo -e "${LEFT}${SPACER}${RIGHT}"
