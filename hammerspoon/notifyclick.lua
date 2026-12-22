-- cmd-ctrl-g opens the first notification on screen (dot-eid): the top
-- banner or alert, or the top of the Notification Center list while it is
-- open. A stack expands first, then its first notification opens.
--
-- Notification Center draws them in its own windows, in tree order from
-- the top. A single one has the AXNotificationCenterAlert subrole and a
-- stack AXNotificationCenterAlertStack; AXPress on an alert is the click
-- that opens it, on a stack the one that expands it.
--
-- An expanded stack is a group holding a heading (the app), a Show Less
-- button and its notifications. It only shows up in the tree once the
-- stack has animated open, so the second press polls for that group and
-- takes the first notification inside it: any other notification on screen
-- could be found before it while it opens. Once that one is open, Show Less
-- folds what is left back into a stack: nag.lua reads a heading as the
-- open list and stays quiet while one is up.
local M = {}

M.HOTKEY_KEY = "g"
M.HOTKEY_MODS = { cmd = true, ctrl = true }
M.NC = "com.apple.notificationcenterui"
M.ALERT = "AXNotificationCenterAlert"
M.STACK = "AXNotificationCenterAlertStack"
M.SHOW_LESS = "Show Less"
-- How often, and how many times, to look for a stack's notifications after
-- expanding it.
M.STEP = 0.1
M.TRIES = 15
-- How long the opened notification takes to leave the expanded stack
-- before Show Less folds the rest.
M.FOLD_DELAY = 0.5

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

-- The first expanded stack in tree order: the group with a Show Less
-- button among its children. Returns the group, its first notification
-- (nil when none is left) and the button.
local function expanded(el, depth)
  if depth > 12 then
    return nil
  end
  local children = el:attributeValue("AXChildren") or {}
  local button, alert
  for _, child in ipairs(children) do
    local desc = child:attributeValue("AXDescription") or ""
    if
      child:attributeValue("AXRole") == "AXButton"
      and desc:find(M.SHOW_LESS, 1, true)
    then
      button = button or child
    elseif child:attributeValue("AXSubrole") == M.ALERT then
      alert = alert or child
    end
  end
  if button then
    return el, alert, button
  end
  for _, child in ipairs(children) do
    local group, a, b = expanded(child, depth + 1)
    if group then
      return group, a, b
    end
  end
  return nil
end

local function findExpanded()
  local app = hs.application.get(M.NC)
  if not app then
    return nil
  end
  local windows =
    hs.axuielement.applicationElement(app):attributeValue("AXWindows") or {}
  for _, w in ipairs(windows) do
    local group, alert, button = expanded(w, 0)
    if group then
      return group, alert, button
    end
  end
  return nil
end

-- Fold the stack back once the opened notification has left it. A stack
-- of two folds by itself, leaving a single notification and no button.
local function fold()
  M.folding = hs.timer.doAfter(M.FOLD_DELAY, function()
    M.folding = nil
    local _, _, button = findExpanded()
    if button then
      button:performAction("AXPress")
    end
  end)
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
    -- The pressed stack stays in the tree until it has turned into its
    -- expanded group; until then, an expanded group found further down
    -- the list is someone else's.
    local alert
    if not el:isValid() or el:attributeValue("AXSubrole") ~= M.STACK then
      alert = select(2, findExpanded())
    end
    if alert or tries >= M.TRIES then
      M.poll:stop()
      M.poll = nil
      if alert then
        alert:performAction("AXPress")
        fold()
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
