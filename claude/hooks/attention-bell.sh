#!/bin/bash
# Hook (Stop, PreToolUse on AskUserQuestion): whenever Claude stops and
# needs the user, post a "Claude Code" kitty notification saying what
# happened, and ring the terminal bell so kitty flashes and requests
# attention even when its window is focused. Claude's own kitty
# notification (OSC 99) may be skipped while the window has focus.
#
# Not on permission prompts: Claude notifies for those itself (dot-ndu).
# The bell would otherwise become a second, tab-titled notification
# through kitty-bell-notify, so the hook leaves a marker for that tty and
# kitty-bell-notify skips the bell it announces.

# Headless runs (`claude -p`, the SDK) wait on nobody.
[[ ${CLAUDE_CODE_ENTRYPOINT:-} == sdk* ]] && exit 0

input=$(cat)
case $input in
  *'"AskUserQuestion"'*) body="Claude is asking a question" ;;
  *) body="Claude just finished working" ;;
esac

# Claude runs hooks without a controlling terminal, so /dev/tty fails:
# write to the tty of the nearest ancestor that has one (claude itself).
pid=$PPID
for _ in 1 2 3 4 5; do
  [[ -z $pid || $pid -le 1 ]] && break
  tty=$(ps -o tty= -p "$pid" 2>/dev/null | tr -d ' ')
  if [[ -n $tty && $tty != '??' ]]; then
    skip=${KITTY_BELL_SKIP_DIR:-/tmp/kitty-bell-skip}
    mkdir -p "$skip" 2>/dev/null && : >"$skip/$tty"
    # OSC 99 in two parts: the title (d=0: more to come), then the body.
    id="claude-$$"
    {
      printf '\033]99;i=%s:d=0;Claude Code\033\\' "$id"
      printf '\033]99;i=%s:p=body;%s\033\\' "$id" "$body"
      printf '\a'
    } >"/dev/$tty" 2>/dev/null
    break
  fi
  pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
done
exit 0
