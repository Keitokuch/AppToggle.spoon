# AppToggle.spoon
A Spoon to toggle switching and hiding of Apps on MacOS.

## Usage
Example shortcut mappping in ~/.hammerspoon/init.lua
``` lua
local app_mod = {"alt"}
local apps = {
  { app_mod, "c", "Google Chrome" },
  { app_mod, "b", "Finder" },
  { app_mod, "d", "Dash" },
  { app_mod, "space", "com.googlecode.iterm2" },
  { { "alt", "shift" }, "c", "Calendar" }
}

hs.loadSpoon("AppToggle")
spoon.AppToggle:setMap(apps)
```
Reload config in Hammerspoon.

Example mapping uses `Option + b` to toggle Finder window and `Option + Space` switches to iTerm2 window, etc.

## Targets
A target is an app name or bundle ID. When several running copies match (for example two Chrome processes with different profiles), the frontmost one is used, then one that has windows.

To bind one specific copy, use a table whose `cmdline` is text its process command line must contain:
``` lua
{ { "alt" }, "g", { app = "com.google.Chrome", cmdline = "--user-data-dir=/path/to/profile", label = "Work Chrome" } }
```
A table target is never launched; if no matching copy runs, an alert names its `label`.

Pressing a hotkey for the frontmost app hides it; if hiding fails, the app that was frontmost before is activated, if it still runs.
