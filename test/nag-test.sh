#!/usr/bin/env bash
# Regression tests for hammerspoon/nag.lua (dot-zdq).
#
# Drives the module's pure timing with plain Lua, no Hammerspoon: each step
# is whether an alert is on screen at a given second.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LUA=${LUA:-lua}

"$LUA" - "$ROOT/hammerspoon/nag.lua" <<'LUA'
local nag = dofile(arg[1])
local failures = 0

-- steps: { visible, t, shown }; want: the seconds at which tick returned
-- true.
local function case(name, steps, want)
  local m = nag.machine(15)
  local got = {}
  for _, s in ipairs(steps) do
    if m.tick(s[1], s[2], s[3]) then
      got[#got + 1] = tostring(s[2])
    end
  end
  got, want = table.concat(got, ","), table.concat(want, ",")
  if got == want then
    print("ok   " .. name)
  else
    print("FAIL " .. name .. "\n     want: " .. want .. "\n     got:  " .. got)
    failures = failures + 1
  end
end

local function poll(from, to, visible)
  local steps = {}
  for t = from, to, 3 do
    steps[#steps + 1] = { visible, t }
  end
  return steps
end

case("nothing on screen never beeps", poll(0, 120, false), {})
case("a banner beeps once, as it shows", {
  { true, 0 }, { true, 3 }, { true, 6 }, { false, 9 }, { false, 60 },
}, { 0 })
case("an alert left up beeps now, then every 15s", poll(0, 48, true),
  { 0, 15, 30, 45 })
case("dismissing stops the beeps", {
  { true, 0 }, { true, 15 }, { false, 18 }, { false, 30 }, { false, 45 },
}, { 0, 15 })
local again = poll(0, 18, true)
for _, s in ipairs(poll(21, 24, false)) do again[#again + 1] = s end
for _, s in ipairs(poll(27, 45, true)) do again[#again + 1] = s end
case("a new alert beeps and restarts the 15s", again, { 0, 15, 27, 42 })

case("a second notification beeps as it lands", {
  { true, 0, { "a" } }, { true, 3, { "a" } }, { true, 6, { "b" } },
  { true, 9, { "b" } }, { true, 21, { "b" } },
}, { 0, 6, 21 })
case("dismissing the top of a stack doesn't beep", {
  { true, 0, { "a" } }, { true, 3, { "b" } }, { true, 6, { "a" } },
  { true, 9, { "a" } },
}, { 0, 3 })
case("a notification seen before beeps again after the screen clears", {
  { true, 0, { "a" } }, { false, 3, {} }, { true, 6, { "a" } },
}, { 0, 6 })

os.exit(failures == 0 and 0 or 1)
LUA
