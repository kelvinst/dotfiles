#!/bin/bash
# PreToolUse hook (AskUserQuestion): ring the terminal bell so kitty rings
# and requests attention even when its window is focused. Claude's own
# kitty notification (OSC 99) is skipped while the window has focus.

{ printf '\a' >/dev/tty; } 2>/dev/null
exit 0
