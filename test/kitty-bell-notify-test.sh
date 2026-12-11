#!/usr/bin/env bash
# Regression tests for bin/kitty-bell-notify (dot-n6p).
#
# Stubs kitten (its `ls` answer) and ps (pid -> tty), and points the
# script at a sandbox dir standing in for /dev, then checks which
# window's "tty" got the OSC 99 notification.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SANDBOX=$(mktemp -d)
trap 'rm -rf "$SANDBOX"' EXIT
mkdir -p "$SANDBOX/bin" "$SANDBOX/dev"
failures=0

cat >"$SANDBOX/bin/kitten" <<'STUB'
#!/usr/bin/env bash
cat "$KITTEN_LS"
STUB
cat >"$SANDBOX/bin/ps" <<'STUB'
#!/usr/bin/env bash
# ps -o tty= -p <pid>  ->  tty<pid>
echo "tty${@: -1}"
STUB
chmod +x "$SANDBOX/bin/"*

win() { # id pid focused tab cmdline-json
  printf '{"title":"%s","windows":[{"id":%s,"pid":%s,"is_focused":%s,"cmdline":%s}]}' \
    "$4" "$1" "$2" "$3" "$5"
}

case_() { # name tabs-json child-cmdline want-tty want-title
  local name=$1
  rm -f "$SANDBOX/dev/"*
  mkdir -p "$SANDBOX/skip"
  printf '[{"tabs":[%s]}]' "$2" >"$SANDBOX/ls.json"
  : >"$SANDBOX/sock"
  PATH="$SANDBOX/bin:$PATH" KITTEN_LS="$SANDBOX/ls.json" \
    KITTY_BELL_SOCKET="$SANDBOX/sock" KITTY_BELL_DEV="$SANDBOX/dev" \
    KITTY_BELL_SKIP_DIR="$SANDBOX/skip" \
    KITTY_CHILD_CMDLINE="$3" "$ROOT/bin/kitty-bell-notify"
  local got
  got=$(cd "$SANDBOX/dev" && for f in *; do [[ -e $f ]] &&
    printf '%s %s' "$f" "$(sed $'s/^\033]99;;//;s/\033\\\\$//' "$f")"; done)
  [[ -n $got ]] || got="(none)"
  if [[ $got == "$4 $5" || ($4 == "(none)" && $got == "(none)") ]]; then
    echo "ok   $name"
  else
    printf 'FAIL %s\n     want: %s\n     got:  %s\n' "$name" "$4 $5" "$got"
    failures=$((failures + 1))
  fi
}

ZSH='["/bin/zsh"]'
TAB='["/bin/zsh","-i","-c","kitten @ set-tab-title \"${PWD:t}\"; exec zsh"]'
TABCMD="/bin/zsh -i -c 'kitten @ set-tab-title \"\${PWD:t}\"; exec zsh'"

case_ "matches the window by its quoted cmdline" \
  "$(win 1 11 true one "$ZSH"),$(win 2 22 false two "$TAB")" \
  "$TABCMD" tty22 "🔔 two"
case_ "several matches: the focused one wins" \
  "$(win 1 11 false one "$TAB"),$(win 2 22 true two "$TAB")" \
  "$TABCMD" tty22 "🔔 two"
case_ "several matches, none focused: the first" \
  "$(win 1 11 false one "$TAB"),$(win 2 22 false two "$TAB")" \
  "$TABCMD" tty11 "🔔 one"
case_ "no match still notifies through the focused window" \
  "$(win 1 11 false one "$ZSH"),$(win 2 22 true two "$ZSH")" \
  "vim notes.md" tty22 "🔔 two"

: >"$SANDBOX/skip/tty22"
case_ "a bell the Claude hook announced posts nothing" \
  "$(win 1 11 false one "$ZSH"),$(win 2 22 true two "$ZSH")" \
  "zsh" "(none)" ""
[[ -e $SANDBOX/skip/tty22 ]] && { echo "FAIL marker not removed"; failures=$((failures + 1)); }
: >"$SANDBOX/skip/tty22"
touch -t 202001010000 "$SANDBOX/skip/tty22"
: >"$SANDBOX/skip/tty11"
case_ "a marker on another matching window still skips" \
  "$(win 1 11 false one "$ZSH"),$(win 2 22 true two "$ZSH")" \
  "/bin/zsh" "(none)" ""
case_ "a stale marker doesn't silence the next bell" \
  "$(win 1 11 false one "$ZSH"),$(win 2 22 true two "$ZSH")" \
  "zsh" tty22 "🔔 two"

exit $((failures > 0))
