#!/bin/bash
# Hook (Stop, Notification, PreToolUse on AskUserQuestion): ring the
# terminal bell whenever Claude stops and needs the user, so kitty rings
# and requests attention even when its window is focused. Claude's own
# kitty notification (OSC 99) may be skipped while the window has focus.

{ printf '\a' >/dev/tty; } 2>/dev/null
exit 0
