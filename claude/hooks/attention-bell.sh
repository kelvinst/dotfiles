#!/bin/bash
# Hook (Stop, PreToolUse on AskUserQuestion, Notification on permission
# prompts): whenever Claude stops and needs the user, post a "Claude Code"
# notification saying what happened.
#
# In kitty it goes out as a kitty notification (OSC 99) on Claude's tty,
# with the terminal bell so kitty flashes and requests attention even when
# its window is focused; Claude's own kitty notification may be skipped
# while the window has focus. Not on permission prompts: Claude notifies
# for those itself (dot-ndu). The bell would otherwise become a second,
# tab-titled notification through kitty-bell-notify, so the hook leaves a
# marker for that tty and kitty-bell-notify skips the bell it announces.
#
# In the Claude desktop app there is no tty. The app posts its own banners,
# but only while it is in the background; with it in front and nobody
# looking, nothing showed. So there, and only while Claude is the frontmost
# app, the hook posts through Hammerspoon instead (dot-ndu).

# Headless runs (`claude -p`, the SDK) wait on nobody.
[[ ${CLAUDE_CODE_ENTRYPOINT:-} == sdk* ]] && exit 0

# Read the event from its own fields: a Stop's input carries Claude's last
# message, which can name AskUserQuestion or Notification itself.
event=$(jq -r '"\(.hook_event_name) \(.tool_name // "")"' 2>/dev/null)
case $event in
  "PreToolUse AskUserQuestion") body="Claude is asking a question" ;;
  Notification*) body="Claude needs your permission" ;;
  *) body="Claude just finished working" ;;
esac

if [[ ${CLAUDE_CODE_ENTRYPOINT:-} == claude-desktop ]]; then
  front=$(lsappinfo info -only bundleid "$(lsappinfo front)" 2>/dev/null)
  [[ $front == *com.anthropic.claudefordesktop* ]] || exit 0
  hs=$(command -v hs || echo "$HOME/.local/bin/hs")
  "$hs" -t 3 -c "hs.notify.new({title = 'Claude Code', informativeText = '$body', withdrawAfter = 0}):send()" \
    </dev/null >/dev/null 2>&1
  exit 0
fi

# Claude notifies for permission prompts itself in kitty.
[[ $event == Notification* ]] && exit 0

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
