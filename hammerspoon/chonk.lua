-- Open a local git project for review in Chonk from a link:
--
--   hammerspoon://chonk-review?path=<absolute path, url-encoded>
--
-- Chonk's own chonk:// links only reach GitHub pull requests; a local
-- project opens through its CLI (`chonk review <path>`), which talks to the
-- app over a local socket. Wrapped by Katapult (`katapult <that uri>`), it
-- is a link the Claude app lets you click, so a review page can be a Chonk
-- link instead of a diff page.
local M = {}

M.CLI = "/Applications/Chonk.app/Contents/MacOS/chonk-cli"

function M.review(path)
  -- Only a git work tree: the link comes from outside Hammerspoon.
  if type(path) ~= "string" or not path:match("^/") then
    return
  end
  local git = hs.fs.attributes(path .. "/.git")
  if not git then
    hs.alert.show("Chonk: not a git work tree: " .. path)
    return
  end
  -- Held on the module table: a collected task is killed.
  M.task = hs.task.new(M.CLI, function(code, _, err)
    if code ~= 0 then
      hs.alert.show("Chonk: " .. (err or ("exit " .. code)))
    end
  end, { "review", path })
  M.task:start()
end

function M.start()
  hs.urlevent.bind("chonk-review", function(_, params)
    M.review(params.path)
  end)
  return M
end

return M
