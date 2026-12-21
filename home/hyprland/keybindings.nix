{ config, lib, pkgs, hyprlandScripts }:
let
  cfg = config.homelib.hyprland;

  vol = ammount: "${pkgs.swayosd}/bin/swayosd-client --output-volume ${ammount} --max-volume 100";
  vol_up = vol "+5";
  vol_down = vol "-5";
  vol_mute = vol "mute-toggle";

  brightness = ammount: "${pkgs.swayosd}/bin/swayosd-client --brightness ${ammount}";
  brightness_up = brightness "+3";
  brightness_down = brightness "-3";

  screenshot = "${hyprlandScripts}/bin/wl-screenshot";
  devLayout = "${hyprlandScripts}/bin/dev-layout";
in
''
local modkey = "${cfg.modkey}"

-- toggles
hl.bind(modkey .. " + return", hl.dsp.exec_cmd("${lib.getExe pkgs.kitty}"))
hl.bind(modkey .. " + Q", hl.dsp.window.close())
hl.bind(modkey .. " + SHIFT + M", hl.dsp.exit())
-- testing other with same combi hl.bind(modkey .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(modkey .. " + E", hl.dsp.group.toggle())
hl.bind(modkey .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(modkey .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(modkey .. " + S", hl.dsp.workspace.toggle_special("scratchpad"))
hl.bind(modkey .. " + T", hl.dsp.workspace.toggle_special("top"))
hl.bind(modkey .. " + B", hl.dsp.workspace.toggle_special("bluetooth"))
hl.bind(modkey .. " + V", hl.dsp.workspace.toggle_special("sound"))
hl.bind(modkey .. " + D", hl.dsp.exec_cmd("${lib.getExe pkgs.wofi} --show drun"))
hl.bind(modkey .. " + L", hl.dsp.exec_cmd("${lib.getExe pkgs.hyprlock}"))
hl.bind(modkey .. " + Print", hl.dsp.exec_cmd("${screenshot}"))

-- layout shortcuts
hl.bind(modkey .. " + SHIFT + D", hl.dsp.exec_cmd("${devLayout}"))
hl.bind(modkey .. " + SHIFT + N", hl.dsp.exec_cmd("${devLayout} /home/leo/nix-config"))

-- monitor focus
hl.bind(modkey .. " + tab", hl.dsp.focus({ monitor = "+1" }))
hl.bind(modkey .. " + SHIFT + tab", hl.dsp.focus({ monitor = -1 }))

-- window focus
hl.bind(modkey .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(modkey .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(modkey .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(modkey .. " + down", hl.dsp.focus({ direction = "down" }))

-- move single windows in a workspace or between workspaces
hl.bind(modkey .. " + SHIFT + left", hl.dsp.window.move({ into_or_create_group = "l" }))
hl.bind(modkey .. " + SHIFT + right", hl.dsp.window.move({ into_or_create_group = "r" }))
hl.bind(modkey .. " + SHIFT + up", hl.dsp.window.move({ into_or_create_group = "u" }))
hl.bind(modkey .. " + SHIFT + down", hl.dsp.window.move({ into_or_create_group = "d" }))

-- move a complete workspace with all its windows
hl.bind(modkey .. " + CTRL + left", function() local w = hl.get_active_workspace(); if not w then return end; hl.dispatch(hl.dsp.workspace.move({ workspace = w.id, monitor = "l" })) end)
hl.bind(modkey .. " + CTRL + right", function() local w = hl.get_active_workspace(); if not w then return end; hl.dispatch(hl.dsp.workspace.move({ workspace = w.id, monitor = "r" })) end)
hl.bind(modkey .. " + CTRL + up", function() local w = hl.get_active_workspace(); if not w then return end; hl.dispatch(hl.dsp.workspace.move({ workspace = w.id, monitor = "u" })) end)
hl.bind(modkey .. " + CTRL + down", function() local w = hl.get_active_workspace(); if not w then return end; hl.dispatch(hl.dsp.workspace.move({ workspace = w.id, monitor = "d" })) end)

-- switch to workspace using number row
hl.bind(modkey .. " + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind(modkey .. " + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind(modkey .. " + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind(modkey .. " + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind(modkey .. " + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind(modkey .. " + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind(modkey .. " + 7", hl.dsp.focus({ workspace = 7 }))
hl.bind(modkey .. " + 8", hl.dsp.focus({ workspace = 8 }))
hl.bind(modkey .. " + 9", hl.dsp.focus({ workspace = 9 }))
hl.bind(modkey .. " + 0", hl.dsp.focus({ workspace = 10 }))

-- cycle through workspaces with modkey + mousewheel
hl.bind(modkey .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(modkey .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- move window to workspace using number row
hl.bind(modkey .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(modkey .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind(modkey .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind(modkey .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind(modkey .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
hl.bind(modkey .. " + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
hl.bind(modkey .. " + SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
hl.bind(modkey .. " + SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
hl.bind(modkey .. " + SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
hl.bind(modkey .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

-- resize windows with arrow keys
hl.bind("CTRL + right", hl.dsp.window.resize({ x = 15, y = 0, relative = true }), { repeating = true })
hl.bind("CTRL + left", hl.dsp.window.resize({ x = -15, y = 0, relative = true }), { repeating = true })
hl.bind("CTRL + up", hl.dsp.window.resize({ x = 0, y = -15, relative = true }), { repeating = true })
hl.bind("CTRL + down", hl.dsp.window.resize({ x = 0, y = 15, relative = true }), { repeating = true })

-- special keys
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("${brightness_down}"), { repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("${brightness_up}"), { repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("${vol_up}"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("${vol_down}"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("${vol_mute}"), { locked = true })
''
