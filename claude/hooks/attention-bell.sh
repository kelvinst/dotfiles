#!/bin/bash
# Hook (Stop, PreToolUse on AskUserQuestion): ring the
# terminal bell whenever Claude stops and needs the user, so kitty rings
# and requests attention even when its window is focused. Claude's own
# kitty notification (OSC 99) may be skipped while the window has focus.
# Not on permission prompts: Claude notifies for those itself, and with
# kitty-bell-notify turning the bell into a notification too, it showed
# twice (dot-ndu).

# Headless runs (`claude -p`, the SDK) wait on nobody.
[[ ${CLAUDE_CODE_ENTRYPOINT:-} == sdk* ]] && exit 0

# Claude runs hooks without a controlling terminal, so /dev/tty fails:
# ring on the tty of the nearest ancestor that has one (claude itself).
pid=$PPID
for _ in 1 2 3 4 5; do
  [[ -z $pid || $pid -le 1 ]] && break
  tty=$(ps -o tty= -p "$pid" 2>/dev/null | tr -d ' ')
  if [[ -n $tty && $tty != '??' ]]; then
    { printf '\a' >"/dev/$tty"; } 2>/dev/null
    break
  fi
  pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
done
exit 0
