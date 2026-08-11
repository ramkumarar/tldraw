local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- 1. Default shell profile (Portable Git Bash)
config.default_prog = { "C:\\dev\\apps\\PortableGit\\bin\\bash.exe", "--login", "-i" }

-- 2. Theme 
config.color_scheme = "Rosé Pine (official)"

-- 3. Absolute Bypass for Close Confirmations (FIXED)
config.window_close_confirmation = "NeverPrompt"

-- Windows systems track the absolute executable file extensions (.exe). 
-- This list catches every variant of your custom paths so it never triggers prompts.
config.skip_close_confirmation_for_processes_named = { 
  "bash", 
  "bash.exe", 
  "cmd", 
  "cmd.exe", 
  "conhost.exe" 
}

-- 4. Enable both Git Bash and Windows CMD in the Launcher Menu
config.launch_menu = {
  {
    label = "Portable Git Bash",
    args = { "C:\\dev\\apps\\PortableGit\\bin\\bash.exe", "--login", "-i" },
  },
  {
    label = "Windows Command Prompt (CMD)",
    args = { "cmd.exe" },
  },
}

-- 5. Keybindings for Multi-Shells & Forceful Closing (FIXED)
config.keys = {
   -- Paste
  { key = "v", mods = "CTRL|SHIFT", action = wezterm.action.PasteFrom("Clipboard") },
  -- Copy (only works on an active selection)
  { key = "c", mods = "CTRL|SHIFT", action = wezterm.action.CopyTo("Clipboard") },

  {
    key = "w",
    mods = "CTRL|SHIFT",
    action = wezterm.action.CloseCurrentTab { confirm = false },
  },
  {
    key = "x",
    mods = "CTRL|SHIFT",
    action = wezterm.action.CloseCurrentPane { confirm = false },
  },
  {
    key = "l",
    mods = "CTRL|SHIFT",
    action = wezterm.action.ShowLauncher,
  },
  -- Split panes
  { key = "d", mods = "CTRL|SHIFT", action = wezterm.action.SplitPane { direction = "Down" } },
  { key = "r", mods = "CTRL|SHIFT", action = wezterm.action.SplitPane { direction = "Right" } },
  { key = "z", mods = "CTRL|SHIFT", action = wezterm.action.TogglePaneZoomState },
  { key = "b", mods = "CTRL|SHIFT", action = wezterm.action.PaneSelect { mode = "SwapWithActiveKeepFocus" } },
  -- Navigate between panes
  { key = "LeftArrow",  mods = "CTRL|SHIFT", action = wezterm.action.ActivatePaneDirection "Left" },
  { key = "RightArrow", mods = "CTRL|SHIFT", action = wezterm.action.ActivatePaneDirection "Right" },
  { key = "UpArrow",    mods = "CTRL|SHIFT", action = wezterm.action.ActivatePaneDirection "Up" },
  { key = "DownArrow",  mods = "CTRL|SHIFT", action = wezterm.action.ActivatePaneDirection "Down" },
}

config.inactive_pane_hsb = {
  saturation = 0.6,
  brightness = 0.4,
}

config.colors = {
  split = "#c4a7e7",  -- iris
}
config.cursor_blink_rate = 500
config.default_cursor_style = "BlinkingBlock"

return config
