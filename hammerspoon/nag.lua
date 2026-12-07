-- Re-beep while a notification alert waits unanswered (dot-zdq). An app
-- whose notification style is "Persistent" leaves its alert on screen until
-- it is clicked or dismissed; a single sound is easy to miss, so this plays
-- SOUND every EVERY seconds for as long as one stays up.
--
-- Notification Center shows alerts in its own windows, and has none while
-- nothing is on screen. A window still up after EVERY seconds is a
-- persistent alert: banners go away on their own well before that. The
-- Notification Center panel (the clock click) is a window too, so it beeps
-- if left open; closing it stops that.
local M = {}

M.POLL = 3
M.EVERY = 30
M.SOUND = "Glass"

-- The pure timing, kept free of `hs` so make test can drive it.
-- `tick(visible, now)` gets whether an alert is on screen and returns true
-- when it is time to beep: every EVERY seconds after it showed up (the
-- alert made its own sound at 0), until it is gone.
function M.machine(every)
  every = every or M.EVERY
  local m = { last = nil }

  function m.tick(visible, now)
    if not visible then
      m.last = nil
      return false
    end
    m.last = m.last or now
    if now - m.last >= every then
      m.last = now
      return true
    end
    return false
  end

  return m
end

-- Notification Center's windows, read on each poll: it restarts now and
-- then, so a cached element would go stale.
local function visible()
  local app = hs.application.get("com.apple.notificationcenterui")
  if not app then
    return false
  end
  local windows =
    hs.axuielement.applicationElement(app):attributeValue("AXWindows")
  return windows ~= nil and #windows > 0
end

function M.start()
  M.state = M.machine()
  M.sound = hs.sound.getByName(M.SOUND)
  -- Held on the module table: a collected timer never fires.
  M.timer = hs.timer.doEvery(M.POLL, function()
    if M.state.tick(visible(), hs.timer.secondsSinceEpoch()) then
      M.sound:stop()
      M.sound:play()
    end
  end)
  return M
end

return M
