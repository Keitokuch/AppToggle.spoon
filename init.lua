AppToggle = {
  app_map = {},
}

-- Constructor
function AppToggle:new(o)
  o = o or {}
  self.__index = self
  setmetatable(o, self)
  o.name = "AppToggle"
  o.version = "1.1.1"
  o.author = "JC <keitokuch@gmail.com>"
  o.last_app = nil
  return o
end

function AppToggle:setMap(app_map)
  self.app_map = app_map
  for _, map in ipairs(app_map) do
    hs.hotkey.bind(map[1], map[2], function()
      self:toggle_app(map[3])
    end)
  end
end

-- Remember the frontmost app (by pid) unless it is the target app itself.
function AppToggle:remember_front(app)
  local front = hs.application.frontmostApplication()
  if front ~= nil and (app == nil or front:pid() ~= app:pid()) then
    self.last_app = front:pid()
  end
end

-- Command line of a process, cached per pid (used to tell app instances apart).
function AppToggle:cmdline(pid)
  self.cmdline_cache = self.cmdline_cache or {}
  if self.cmdline_cache[pid] == nil then
    self.cmdline_cache[pid] = hs.execute("/bin/ps -o args= -p " .. pid) or ""
  end
  return self.cmdline_cache[pid]
end

-- Find the running app for a target: a name or bundle ID string, or a table
-- { app = "<name or bundle ID>", cmdline = "<text its command line must contain>" }.
-- When several instances match, prefer the frontmost one, then one with windows.
function AppToggle:find_app(target)
  local app_name, want_cmd = target, nil
  if type(target) == "table" then
    app_name, want_cmd = target.app, target.cmdline
  end
  local best, best_score = nil, -1
  for _, a in ipairs(hs.application.runningApplications()) do
    if a:kind() >= 0 and (a:bundleID() == app_name or a:name() == app_name)
        and (want_cmd == nil or self:cmdline(a:pid()):find(want_cmd, 1, true)) then
      local score = 0
      if a:isFrontmost() then
        score = 2
      elseif #a:allWindows() > 0 then
        score = 1
      end
      if score > best_score then
        best, best_score = a, score
      end
    end
  end
  return best
end

function AppToggle:toggle_app(target)
  local app = self:find_app(target)
  if app == nil then
    if type(target) == "table" then
      -- A specific instance (e.g. a launchd-managed one); don't launch a different copy.
      hs.alert.show((target.label or target.app) .. " is not running")
      return
    end
    self:remember_front(nil)
    hs.application.open(target)
    return
  end

  if app:isFrontmost() then
    if not app:hide() then
      -- Hiding failed: fall back to the previously frontmost app, if it still runs.
      local switch_to = nil
      for _, running in ipairs(hs.application.runningApplications()) do
        if running:pid() == self.last_app then switch_to = running end
      end
      if switch_to ~= nil and switch_to:pid() ~= app:pid() then
        switch_to:activate()
      end
    end
  else
    self:remember_front(app)
    app:unhide()
    app:activate()
  end
end

return AppToggle:new()
