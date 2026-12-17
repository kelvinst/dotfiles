#!/bin/bash
# Hook (Stop, PreToolUse on AskUserQuestion, Notification on permission
# prompts): whenever Claude stops and needs the user, post a "Claude Code"
# notification saying what happened. Also (UserPromptSubmit, PostToolUse,
# PostToolUseFailure, PermissionDenied): once the user deals with it —
# sends the session a message, answers the question, approves or denies
# the tool — take that notification away again (dot-ndu).
#
# In kitty it goes out as a kitty notification (OSC 99) on Claude's tty,
# with the terminal bell so kitty flashes and requests attention even when
# its window is focused. Claude's own kitty notifications are off
# (preferredNotifChannel in claude/settings.json): one this hook can't close
# would stay up after the permission it asked for is given. The bell would
# otherwise become a second, tab-titled notification through
# kitty-bell-notify, so the hook leaves a marker for that tty and
# kitty-bell-notify skips the bell it announces. A "finished working" one
# also goes away when its kitty window gets focus: the claude_attention
# watcher in config/kitty reads the marker this hook leaves for it.
#
# In the Claude desktop app there is no tty, and the app's own banners
# only show while it is in the background (by its own idea of it: a click
# on a Hammerspoon alert makes Hammerspoon the active app). So there the
# hook always posts through Hammerspoon (nag.claude in hammerspoon/nag.lua:
# persistent, and a click opens the session), and the app's own
# banners are off in its settings (dot-ndu).

# Headless runs (`claude -p`, the SDK) wait on nobody.
[[ ${CLAUDE_CODE_ENTRYPOINT:-} == sdk* ]] && exit 0

# Read the event from its own fields: a Stop's input carries Claude's last
# message, which can name AskUserQuestion or Notification itself.
event=$(jq -r '"\(.hook_event_name) \(.tool_name // "")"' 2>/dev/null)
case $event in
  UserPromptSubmit* | PostToolUse* | PermissionDenied*) action=clear ;;
  "PreToolUse AskUserQuestion") body="Claude is asking a question" kind=ask ;;
  Notification*) body="Claude needs your permission" kind=perm ;;
  *) body="Claude just finished working" kind=stop ;;
esac

# One marker per session (desktop) or kitty window while its notification
# is up: PostToolUse runs after every tool, and with no marker it stops
# here, before any hs or tty work.
up=${CLAUDE_ATTENTION_DIR:-/tmp/claude-attention}

# Debug log, only when the file exists: touch /tmp/claude-attention.log
log=${CLAUDE_ATTENTION_LOG:-/tmp/claude-attention.log}
note() {
  [[ -f $log ]] || return 0
  printf '%s %s pid=%s win=%s %s\n' "$(date +%T)" "$event" "$$" \
    "${KITTY_WINDOW_ID:-}" "$*" >>"$log"
}
note start

# Claude can fire the same event twice at once (two permission
# notifications for one prompt): runs for one marker take turns, and a
# post the same as the one just made skips.
lock() {
  mkdir -p "$up" 2>/dev/null
  local n=0
  held=$1.lock
  until mkdir "$held" 2>/dev/null; do
    ((n++ > 40)) && break
    sleep 0.05
  done
  trap 'rmdir "$held" 2>/dev/null' EXIT
}
# Posted the same kind for this marker in the last 3s?
again() {
  [[ -e $1 ]] || return 1
  local age=$(($(date +%s) - $(stat -f %m "$1" 2>/dev/null || echo 0)))
  ((age <= 3)) && [[ $(cat "$1" 2>/dev/null) == *" $2" || $(cat "$1" 2>/dev/null) == "$2" ]]
}

if [[ ${CLAUDE_CODE_ENTRYPOINT:-} == claude-desktop ]]; then
  # The session id makes a click open this session, not just the app.
  session=${CLAUDE_CODE_HOST_SESSION_ID:-}
  [[ $session =~ ^local_[A-Za-z0-9-]+$ ]] || session=
  marker=$up/${session:-desktop}
  if [[ ${action:-} == clear ]]; then
    [[ -e $marker ]] || exit 0
    rm -f "$marker"
    call="nag.claudeDone('$session')"
  else
    lock "$marker"
    again "$marker" "$kind" && exit 0
    printf '%s' "$kind" >"$marker"
    call="nag.claude('$body', '$session')"
  fi
  hs=$(command -v hs || echo "$HOME/.local/bin/hs")
  "$hs" -t 3 -c "$call" </dev/null >/dev/null 2>&1
  exit 0
fi

# Claude runs hooks without a controlling terminal, so /dev/tty fails:
# write to the tty of the nearest ancestor that has one (claude itself).
pid=$PPID
for _ in 1 2 3 4 5; do
  [[ -z $pid || $pid -le 1 ]] && break
  tty=$(ps -o tty= -p "$pid" 2>/dev/null | tr -d ' ')
  if [[ -n $tty && $tty != '??' ]]; then
    # The marker, one per kitty window (so the focus watcher finds it),
    # holds "<tty> <notification id> <kind>": the id lets a later escape
    # close it. Each notification gets a fresh id: kitty drops a new one
    # posted under an id it already closed.
    marker=$up/kitty-${KITTY_WINDOW_ID:-$tty}
    lock "$marker"
    [[ ${action:-} != clear ]] && again "$marker" "$kind" && exit 0
    read -r _ last _ <"$marker" 2>/dev/null
    note "tty=$tty marker=$(cat "$marker" 2>/dev/null)"
    if [[ ${action:-} == clear ]]; then
      [[ -e $marker ]] || exit 0
      rm -f "$marker"
      note "close $last"
      [[ -n ${last:-} ]] &&
        printf '\033]99;i=%s:p=close;\033\\' "$last" >"/dev/$tty" 2>/dev/null
      exit 0
    fi
    id="claude-$tty-$$"
    note "post $id"
    mkdir -p "$up" 2>/dev/null &&
      printf '%s %s %s\n' "$tty" "$id" "$kind" >"$marker"
    skip=${KITTY_BELL_SKIP_DIR:-/tmp/kitty-bell-skip}
    mkdir -p "$skip" 2>/dev/null && : >"$skip/$tty"
    # OSC 99 in two parts: the title (d=0: more to come), then the body.
    # Close the tty's previous one first, so they never pile up.
    {
      [[ -n ${last:-} ]] && printf '\033]99;i=%s:p=close;\033\\' "$last"
      printf '\033]99;i=%s:d=0;Claude Code\033\\' "$id"
      printf '\033]99;i=%s:p=body;%s\033\\' "$id" "$body"
      printf '\a'
    } >"/dev/$tty" 2>/dev/null
    break
  fi
  pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
done
exit 0
