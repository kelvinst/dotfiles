-- Re-beep while a notification alert waits unanswered (dot-zdq). An app
-- whose notification style is "Persistent" leaves its alert on screen until
-- it is clicked or dismissed; a single sound is easy to miss, so this plays
-- SOUND on the Mac's speakers, at full volume, every EVERY seconds for as
-- long as one stays up.
--
-- Notification Center shows alerts in its own windows, and has none while
-- nothing is on screen. A window still up after EVERY seconds is a
-- persistent alert: banners go away on their own well before that. The
-- Notification Center panel (the clock click) is a window too, so it beeps
-- if left open; closing it stops that.
local M = {}

M.POLL = 3
M.EVERY = 15
M.SOUND = "/System/Library/Sounds/Glass.aiff"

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

-- At full volume, then the speakers' own volume and mute put back once the
-- sound is over. A fresh sound each time: the shared getByName instance
-- once refused to play again. Both held on the module so neither is
-- collected mid-play.
local function beep()
  M.sound = hs.sound.getByFile(M.SOUND)
  local out = speakers()
  if out then
    local volume, muted = out:outputVolume(), out:outputMuted()
    out:setOutputMuted(false)
    out:setOutputVolume(100)
    M.sound:device(out:uid())
    M.restore = hs.timer.doAfter(M.sound:duration() + 0.5, function()
      out:setOutputVolume(volume)
      out:setOutputMuted(muted)
    end)
  end
  M.sound:play()
end

function M.start()
  M.state = M.machine()
  -- Held on the module table: a collected timer never fires.
  M.timer = hs.timer.doEvery(M.POLL, function()
    if M.state.tick(visible(), hs.timer.secondsSinceEpoch()) then
      beep()
    end
  end)
  return M
end

return M
