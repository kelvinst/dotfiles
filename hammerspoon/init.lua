-- Loading `hs.ipc` is what makes the `hs` command-line tool able to talk to
-- the running Hammerspoon — without it `hs -c ...` just times out. The CLI
-- itself is a symlink into the app bundle; see README for how it is
-- installed.
require("hs.ipc")
-- Load up front what `hs -c` snippets use (bin/kvm, bin/orbit). Loaded
-- lazily inside a request, an extension prints "Loading extension" back to
-- the client, which re-enters hs.ipc until the Lua stack overflows.
for _, name in ipairs({
  "application",
  "audiodevice",
  "axuielement",
  "eventtap",
  "fs",
  "json",
  "mouse",
  "notify",
  "screen",
  "settings",
  "sound",
  "task",
  "timer",
  "window",
}) do
  require("hs." .. name)
end
-- Give up on an app that doesn't answer an accessibility call within 2s
-- (default 6s). Set on the system-wide element it covers every element; a
-- stuck call otherwise holds Hammerspoon and every hs -c queued behind it.
hs.axuielement.systemWideElement():setTimeout(2)

-- Globals on purpose. Both modules hold live objects — a screen watcher, a
-- pending timer, a running task — that Lua collects as soon as nothing
-- references them, and a collected watcher or timer stops firing silently.
-- A `local` here goes out of scope when this chunk returns; a global
-- outlives it.
-- Monitor switching is off for now: it isn't working well, and it'll be
-- revisited later (dot-nhy). Uncomment to turn it back on.
-- monitors = require("monitors")
-- Installed by kelvinst/katapult's `make install` into ~/.local/share/katapult,
-- not kept here: this repo's install moves ~/.hammerspoon away wholesale.
package.path = package.path .. ";" .. os.getenv("HOME") .. "/.local/share/katapult/?.lua"
katapult = require("katapult-spoon")
windowhints = require("windowhints")
-- Double-tap Control/Command/Option for Return/Space/Backspace; replaces
-- the old Karabiner rules (dot-p45).
doubletap = require("doubletap").start()
-- Beep when a notification shows, then every 5s while a persistent alert
-- waits (dot-zdq).
nag = require("nag").start()
-- Close Claude's "finished working" kitty notification on a click or key
-- in its focused window (dot-ndu).
kittyattention = require("kittyattention").start()
-- cmd-ctrl-g opens the first notification on screen, expanding a stack
-- first (dot-eid).
notifyclick = require("notifyclick").start()
