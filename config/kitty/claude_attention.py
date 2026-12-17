# kitty watcher: when a window gets focus, close the "Claude just finished
# working" notification Claude's attention hook posted for it
# (claude/hooks/attention-bell.sh, dot-ndu). Looking at the pane is
# dealing with it. Questions and permission requests stay up until
# answered: the hook closes those itself.
#
# The hook leaves /tmp/claude-attention/kitty-<window id> holding
# "<tty> <notification id> <kind>" while one is up.
import os
from typing import Any

from kitty.boss import Boss
from kitty.window import Window

UP = os.environ.get("CLAUDE_ATTENTION_DIR", "/tmp/claude-attention")


def on_focus_change(boss: Boss, window: Window, data: dict[str, Any]) -> None:
    if not data.get("focused"):
        return
    marker = os.path.join(UP, f"kitty-{window.id}")
    try:
        with open(marker) as f:
            tty, note, kind = f.read().split()
    except (OSError, ValueError):
        return
    if kind != "stop":
        return
    try:
        os.remove(marker)
        # The close goes in through the tty, the same way the hook posted it.
        fd = os.open(f"/dev/{tty}", os.O_WRONLY | os.O_NOCTTY | os.O_NONBLOCK)
        try:
            os.write(fd, f"\033]99;i={note}:p=close;\033\\".encode())
        finally:
            os.close(fd)
    except OSError:
        pass
