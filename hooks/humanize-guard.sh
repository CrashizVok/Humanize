#!/bin/sh
# Reinjects ACTIVE.md on every turn while the mode is on.
#
# Wire it as a UserPromptSubmit hook in .claude/settings.json:
#   {"hooks": {"UserPromptSubmit": [{"hooks": [{"type": "command",
#     "command": "sh .claude/skills/humanize/hooks/humanize-guard.sh"}]}]}}
#
# The state file is .claude/.humanize-mode, written by scripts/mode.sh. A missing
# file means off, and so does a first line that does not start with "on".

set -u

root="${CLAUDE_PROJECT_DIR:-.}"
state="$root/.claude/.humanize-mode"
rules="$root/.claude/skills/humanize/ACTIVE.md"

[ -f "$state" ] || exit 0
head -n 1 "$state" 2>/dev/null | grep -qi '^on' || exit 0
[ -f "$rules" ] || exit 0
cat "$rules"
