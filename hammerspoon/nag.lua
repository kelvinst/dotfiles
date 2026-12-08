-- Beep for notifications (dot-zdq). As soon as any notification shows,
-- this plays SOUND on the Mac's speakers, loud; an app whose
-- notification style is "Persistent" leaves its alert on screen until it is
-- clicked or dismissed, and a single sound is easy to miss, so it beeps
-- again every EVERY seconds for as long as one stays up.
--
-- Notification Center shows notifications in its own windows, and has
-- none while nothing is on screen. A window still up after EVERY seconds
-- is a persistent alert: banners go away on their own well before that. The
-- Notification Center panel (the clock click) is a window too, so it beeps
-- if left open; closing it stops that.
local M = {}

M.POLL = 1
M.EVERY = 15
M.SOUND = "/System/Library/Sounds/Glass.aiff"
M.SLOW = 1
M.BACKOFF = 15

-- The pure timing, kept free of `hs` so make test can drive it.
-- `tick(visible, now, shown)` gets whether anything is on screen and the
-- notifications it shows (a list of keys, see notifications()), and
-- returns true when it is time to beep: as soon as something shows up,
-- whenever a notification shows that wasn't on screen since it was last
-- clear, and every EVERY seconds while anything stays up. Dismissing the
-- top of a stack uncovers one already seen, so that doesn't beep.
function M.machine(every)
  every = every or M.EVERY
  local m = { last = nil, seen = {} }

  function m.tick(visible, now, shown)
    if not visible then
      m.last, m.seen = nil, {}
      return false
    end
    local fresh = false
    for _, key in ipairs(shown or {}) do
      if not m.seen[key] then
        m.seen[key], fresh = true, true
      end
    end
    if fresh or not m.last or now - m.last >= every then
      m.last = now
      return true
    end
    return false
  end

  return m
end

-- The notifications on screen, one key each: the AXDescription of every
-- element whose subrole names a Notification Center notification ("<app>,
-- <title>, <body>", plus ", stacked" once a stack holds more than one).
-- Only the top of a stack is in the tree, so a new one shows up as a new
-- key there. The ", stacked" stays in the key: a second notification with
-- the same text as the first still beeps, as it turns the stack into a
-- stacked one. A third identical one in a row doesn't.
local function notifications(el, keys, depth)
  if depth > 12 then
    return keys
  end
  local sub = el:attributeValue("AXSubrole") or ""
  if sub:find("^AXNotificationCenter") then
    local desc = el:attributeValue("AXDescription") or sub
    keys[#keys + 1] = desc
  end
  for _, child in ipairs(el:attributeValue("AXChildren") or {}) do
    notifications(child, keys, depth + 1)
  end
  return keys
end

-- Notification Center's windows and what they show, read on each poll: it
-- restarts now and then, so a cached element would go stale.
local function onScreen()
  local app = hs.application.get("com.apple.notificationcenterui")
  if not app then
    return false, {}
  end
  local windows =
    hs.axuielement.applicationElement(app):attributeValue("AXWindows")
  if not windows or #windows == 0 then
    return false, {}
  end
  local keys = {}
  for _, w in ipairs(windows) do
    notifications(w, keys, 0)
  end
  return true, keys
end

-- The Mac's own speakers, whatever the default output is: a beep in the
-- AirPods is missed as soon as they come off.
local function speakers()
  for _, d in ipairs(hs.audiodevice.allOutputDevices()) do
    if d:transportType() == "Built-in" then
      return d
    end
  end
  return nil
end

-- The sound itself always plays at full strength. The speakers' own volume
-- goes to 100 only while other audio plays elsewhere (earphones are the
-- default output), so nothing but the beep gets loud; while the speakers
-- are the default output their volume is left alone. Raised, it goes back
-- once the sound is over. A beep during a pending restore keeps the
-- volume saved first and pushes the restore back, so the speakers can't
-- stay at 100.
--
-- A fresh sound each time: the shared getByName instance once refused to
-- play again. Sound and timer are held on the module so neither is
-- collected mid-play.
local function beep()
  M.sound = hs.sound.getByFile(M.SOUND)
  M.sound:volume(1)
  local out = speakers()
  if out then
    M.sound:device(out:uid())
    local default = hs.audiodevice.defaultOutputDevice()
    if not M.saved and default and default:uid() ~= out:uid() then
      M.saved = { volume = out:outputVolume(), muted = out:outputMuted() }
    end
    if M.saved then
      out:setOutputMuted(false)
      out:setOutputVolume(100)
      if M.restore then
        M.restore:stop()
      end
      M.restore = hs.timer.doAfter(M.sound:duration() + 0.5, function()
        out:setOutputVolume(M.saved.volume)
        out:setOutputMuted(M.saved.muted)
        M.saved, M.restore = nil, nil
      end)
    end
  end
  M.sound:play()
end

function M.start()
  M.state = M.machine()
  -- Held on the module table: a collected timer never fires.
  -- A call to a hung Notification Center blocks Hammerspoon's main thread
  -- up to the AX timeout (2s, init.lua); polled every second, that would
  -- stall every hotkey. So a slow call pauses polling for BACKOFF seconds.
  M.timer = hs.timer.doEvery(M.POLL, function()
    local now = hs.timer.secondsSinceEpoch()
    if M.pausedUntil and now < M.pausedUntil then
      return
    end
    local up, shown = onScreen()
    local after = hs.timer.secondsSinceEpoch()
    if after - now > M.SLOW then
      M.pausedUntil = after + M.BACKOFF
      return
    end
    if M.state.tick(up, after, shown) then
      beep()
    end
  end)
  return M
end

return M
