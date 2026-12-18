-- Close Claude's "finished working" kitty notification on any click or
-- keystroke in kitty while its window has focus (dot-ndu).
--
-- The kitty watcher (config/kitty/claude_attention.py) closes it when its
-- window gets focus, but a window that already had focus when Claude
-- finished never gets that event: clicking the notification, or typing in
-- the pane, changes nothing kitty reports. So Hammerspoon watches clicks
-- and keys while kitty is in front, and when a "finished" notification is
-- up, asks kitty which window has focus and closes that window's one.
--
-- claude/hooks/attention-bell.sh leaves /tmp/claude-attention/kitty-<id>
-- holding "<tty> <notification id> <kind>" while one is up.
local M = {}

M.KITTY = "net.kovidgoyal.kitty"
M.KITTEN = "/Applications/kitty.app/Contents/MacOS/kitten"
M.UP = "/tmp/claude-attention"
-- Let the click or key land (a tab switch, say) before asking kitty.
M.DELAY = 0.2

-- Window ids with a "finished working" notification up.
local function finished()
  local ids = {}
  local ok, iter, dir = pcall(hs.fs.dir, M.UP)
  if not ok or not iter then
    return ids
  end
  for name in iter, dir do
    local id = name:match("^kitty%-(%d+)$")
    if id then
      local f = io.open(M.UP .. "/" .. name)
      local line = f and f:read("l")
      if f then
        f:close()
      end
      local tty, note, kind = (line or ""):match("^(%S+) (%S+) (%S+)$")
      if kind == "stop" then
        ids[tonumber(id)] = { tty = tty, note = note, file = name }
      end
    end
  end
  return ids
end

local function close(up)
  os.remove(M.UP .. "/" .. up.file)
  local tty = io.open("/dev/" .. up.tty, "w")
  if tty then
    tty:write("\27]99;i=" .. up.note .. ":p=close;\27\\")
    tty:close()
  end
end

local function check()
  M.pending = nil
  local front = hs.application.frontmostApplication()
  if not front or front:bundleID() ~= M.KITTY then
    return
  end
  local ups = finished()
  if next(ups) == nil then
    return
  end
  local socket = "unix:/tmp/kitty-" .. front:pid()
  M.task = hs.task.new(M.KITTEN, function(_, out)
    local ok, list = pcall(hs.json.decode, out or "")
    if not ok or type(list) ~= "table" then
      return
    end
    for _, os_window in ipairs(list) do
      if os_window.is_focused then
        for _, tab in ipairs(os_window.tabs or {}) do
          for _, w in ipairs(tab.windows or {}) do
            if w.is_focused and tab.is_focused and ups[w.id] then
              close(ups[w.id])
            end
          end
        end
      end
    end
  end, { "@", "--to", socket, "ls" })
  M.task:start()
end

-- For a by-hand run: hs -c 'kittyattention.check()'
M.check = check

function M.start()
  local types = hs.eventtap.event.types
  -- Held on the module table: a collected eventtap stops silently.
  M.tap = hs.eventtap.new(
    { types.keyDown, types.leftMouseDown },
    function()
      -- Cheap here: only a pending timer per burst of input. Never blocks
      -- the event.
      if not M.pending then
        M.pending = hs.timer.doAfter(M.DELAY, check)
      end
      return false
    end
  )
  M.tap:start()
  return M
end

return M
