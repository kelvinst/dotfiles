-- cmd-ctrl-a opens the first notification on screen (dot-eid): the top
-- banner or alert, or the top of the Notification Center list while it is
-- open. A stack expands first, then its first notification opens.
--
-- Notification Center draws them in its own windows, in tree order from
-- the top. A single one has the AXNotificationCenterAlert subrole and a
-- stack AXNotificationCenterAlertStack; AXPress on an alert is the click
-- that opens it, on a stack the one that expands it. The expanded
-- notifications only show up in the tree once the stack has animated
-- open, so the second press polls for them.
local M = {}

M.HOTKEY_KEY = "a"
M.HOTKEY_MODS = { cmd = true, ctrl = true }
M.NC = "com.apple.notificationcenterui"
M.ALERT = "AXNotificationCenterAlert"
M.STACK = "AXNotificationCenterAlertStack"
-- How often, and how many times, to look for a stack's first notification
-- after expanding it.
M.STEP = 0.1
M.TRIES = 15

-- The first notification or stack in tree order, or nil. With `only`, the
-- first one with that subrole.
local function first(el, only, depth)
  if depth > 12 then
    return nil
  end
  local sub = el:attributeValue("AXSubrole") or ""
  if sub == M.ALERT or sub == M.STACK then
    if not only or sub == only then
      return el, sub
    end
  end
  for _, child in ipairs(el:attributeValue("AXChildren") or {}) do
    local found, kind = first(child, only, depth + 1)
    if found then
      return found, kind
    end
  end
  return nil
end

local function find(only)
  local app = hs.application.get(M.NC)
  if not app then
    return nil
  end
  local windows =
    hs.axuielement.applicationElement(app):attributeValue("AXWindows") or {}
  for _, w in ipairs(windows) do
    local found, kind = first(w, only, 0)
    if found then
      return found, kind
    end
  end
  return nil
end

function M.open()
  local el, kind = find()
  if not el then
    return
  end
  el:performAction("AXPress")
  if kind ~= M.STACK then
    return
  end
  local tries = 0
  -- Held on the module table: a collected timer never fires.
  if M.poll then
    M.poll:stop()
  end
  M.poll = hs.timer.doEvery(M.STEP, function()
    tries = tries + 1
    local alert = find(M.ALERT)
    if alert or tries >= M.TRIES then
      M.poll:stop()
      M.poll = nil
      if alert then
        alert:performAction("AXPress")
      end
    end
  end)
end

-- An event tap rather than hs.hotkey, like windowhints.lua: hs.hotkey
-- refuses a chord anything else already holds. The work runs on the next
-- turn of the run loop, out of the tap's callback: an accessibility call
-- to a slow Notification Center would otherwise hold the key up.
local function onKey(event)
  if hs.keycodes.map[event:getKeyCode()] ~= M.HOTKEY_KEY then
    return false
  end
  local flags = event:getFlags()
  for _, mod in ipairs({ "cmd", "alt", "shift", "ctrl" }) do
    if (flags[mod] or false) ~= (M.HOTKEY_MODS[mod] or false) then
      return false
    end
  end
  -- Held on the module table, so it isn't collected before it fires.
  M.pending = hs.timer.doAfter(0, M.open)
  return true
end

function M.start()
  M.tap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, onKey)
  M.tap:start()
  return M
end

return M
