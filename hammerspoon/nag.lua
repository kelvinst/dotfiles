-- Beep for notifications (dot-zdq). As soon as any notification shows,
-- this plays SOUND on the Mac's speakers, loud; an app whose
-- notification style is "Persistent" leaves its alert on screen until it is
-- clicked or dismissed, and a single sound is easy to miss, so it beeps
-- again every EVERY seconds for as long as one stays up.
--
-- Notification Center shows notifications in its own windows, and has
-- none while nothing is on screen. Banners go away on their own after about
-- 5s, so one can get a second beep as it leaves; a persistent alert keeps
-- beeping until it is dismissed.
-- The Notification Center list (the clock click) is a window too; nothing
-- beeps while it is open.
local M = {}

M.POLL = 1
M.EVERY = 5
-- A system sound by name, per Mac: each sets its own once, so the two
-- Macs are easy to tell apart by ear (dot-ndu). Unset, it is Glass.
--   hs -c 'hs.settings.set("nag.sound", "Submarine")'
M.SOUND = "Glass"
M.SOUND_SETTING = "nag.sound"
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
--
-- The list (the clock click) shares the window and the subroles, plus a
-- heading and a Clear All button no pop-up has: an AXHeading marks it, in
-- `found.list`.
local function notifications(el, found, depth)
  if depth > 12 then
    return found
  end
  local role = el:attributeValue("AXRole") or ""
  local sub = el:attributeValue("AXSubrole") or ""
  if role == "AXHeading" then
    found.list = true
  elseif sub:find("^AXNotificationCenter") then
    found[#found + 1] = el:attributeValue("AXDescription") or sub
  end
  for _, child in ipairs(el:attributeValue("AXChildren") or {}) do
    notifications(child, found, depth + 1)
  end
  return found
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
  local found = {}
  for _, w in ipairs(windows) do
    notifications(w, found, 0)
  end
  return true, found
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
  local name = hs.settings.get(M.SOUND_SETTING) or M.SOUND
  M.sound = hs.sound.getByFile("/System/Library/Sounds/" .. name .. ".aiff")
    or hs.sound.getByFile("/System/Library/Sounds/" .. M.SOUND .. ".aiff")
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

-- A "Claude Code" notification for Claude's attention hook in the desktop
-- app (claude/hooks/attention-bell.sh, dot-ndu), which has no terminal to
-- post one through:
--
--   hs -c 'nag.claude("<what happened>", "local_<session id>")'
--
-- Persistent, like every Hammerspoon alert, so the beeps above keep going
-- until it is dismissed. Clicking it opens that session through the app's
-- own claude://code/continue?session=<id> link; with no session id, it
-- just brings the app forward.
--
-- A reload starts a fresh Lua state and drops a callback passed straight
-- to hs.notify.new, so an alert still up then would open nothing. The
-- click goes through a registered tag instead, which comes back with the
-- config, and the alert carries the session id in its subtitle for the
-- callback to read back.
M.CLAUDE = "com.anthropic.claudefordesktop"
M.CLAUDE_TAG = "nagClaudeOpen"

local function openClaude(note)
  local session = note:subTitle() or ""
  if session:match("^local_[%w-]+$") then
    hs.urlevent.openURL("claude://code/continue?session=" .. session)
  else
    hs.application.launchOrFocusByBundleID(M.CLAUDE)
  end
end

-- Once you deal with it (answer the question, approve the tool, or send
-- the session a message), the hook calls nag.claudeDone(session) and the
-- alert goes away (dot-ndu). A new alert replaces the session's old one,
-- so they never pile up.
function M.claudeDone(session)
  for _, note in ipairs(hs.notify.deliveredNotifications()) do
    if note:title() == "Claude Code" and note:subTitle() == (session or "") then
      note:withdraw()
    end
  end
end

function M.claude(body, session)
  M.claudeDone(session)
  hs.notify
    .new(M.CLAUDE_TAG, {
      title = "Claude Code",
      subTitle = session or "",
      informativeText = body,
      withdrawAfter = 0,
    })
    :send()
end

function M.start()
  hs.notify.register(M.CLAUDE_TAG, openClaude)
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
    -- While the list is open nothing beeps: you're reading it, and its
    -- history isn't new. The state is left alone, so closing it neither
    -- beeps for what you just scrolled past nor forgets an alert still up.
    if shown.list then
      return
    end
    if M.state.tick(up, after, shown) then
      beep()
    end
  end)
  return M
end

return M
