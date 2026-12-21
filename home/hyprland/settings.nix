{ config, lib, pkgs, ... }:
let
  cfg = config.homelib.hyprland;

  wallpaper = builtins.path {
    path = ./cody_foreman_the_rebuild_1920x1080.jpg;
    name = "wallpaper_fhd";
  };

  on = event: body: {
    _args = [
      event
      (lib.generators.mkLuaInline ''function(ctx) ${body} end'')
    ];
  };

  exec = cmd: extra:
    ''hl.exec_cmd(${builtins.toJSON cmd}${if extra == "" then "" else ", { ${extra} }"})'';

  mkMonitor = definition: {
    inherit (definition) output mode position scale;
    vrr = 1;
  };

  defaultMonitorConfig = {
    output = "";
    mode = "preferred";
    position = "auto";
    scale = 1;
  };
in
{
  on = [
    (
      on "hyprland.start" ''
        ${exec "${pkgs.swaybg}/bin/swaybg --image ${wallpaper}" ""}
        ${exec "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator" ""}
        ${exec "${lib.getExe pkgs.firefox}" ''workspace = "2 silent"''}
      ''
    )
    (
      # this whole thing was the simple on-created-empty workspace rule arg in hyprlang config :(
      on "workspace.created" ''

        local workspace_programs = {
          -- could also do '["1"] = { "some-program", {} }', doesnt have to be a special workspace
          ["special:scratchpad"] = { "${lib.getExe pkgs.kitty}", {} },
          ["special:top"] = { "${lib.getExe pkgs.kitty} -e ${lib.getExe pkgs.btop}", {} },
          ["special:bluetooth"] = { "${lib.getExe pkgs.kitty} -e ${lib.getExe pkgs.bluetui}", {} },
          ["special:sound"] = { "${lib.getExe pkgs.pavucontrol}", {} },
        }

        if not ctx.is_empty then return end

        local program = workspace_programs[ctx.addressable_name]
        if not program then return end

        local cmd, rules = table.unpack(program)

        local shallow_rules = {}
        for k, v in pairs(rules) do shallow_rules[k] = v end
        shallow_rules.workspace = ctx.addressable_name .. " silent"

        hl.exec_cmd(cmd, shallow_rules)
      ''
    )
  ];

  config = {

    animations.enabled = true;

    debug = {
      disable_logs = !cfg.debugMode;
      enable_stdout_logs = false;
    };

    input = {
      kb_layout = cfg.keyMap.layout;
      kb_variant = lib.mkIf (cfg.keyMap.variant != null) cfg.keyMap.variant;
      repeat_delay = 200;
      repeat_rate = 60;
      touchpad.scroll_factor = 2.0;
    };

    general = {
      border_size = 2;
      gaps_in = 3;
      gaps_out = 6;
    };

    decoration = {
      rounding = 0;
      dim_inactive = false;
      dim_strength = 0.1;
      shadow.enabled = true;
    };

    # workaround for https://github.com/hyprwm/Hyprland/discussions/12788
    # can also be set per monitor, see https://wiki.hypr.land/Configuring/Monitors/#extra-args
    render.cm_sdr_eotf = "2";

    misc.force_default_wallpaper = 0;

  };

  monitor =
    if cfg.monitors == []
    then defaultMonitorConfig
    else map mkMonitor cfg.monitors;

  workspace_rule = [
    {
      workspace = "special:scratchpad";
      gaps_out = 120;
      gaps_in = 5;
      no_border = true;
    }
    {
      workspace = "special:top";
      gaps_out = 80;
      gaps_in = 40;
      no_border = true;
    }
    {
      workspace = "special:bluetooth";
      gaps_out = 300;
      gaps_in = 150;
      no_border = true;
    }
    {
      workspace = "special:sound";
      gaps_out = 400;
      gaps_in = 200;
      no_border = true;
    }
    # smartgaps
    {
      workspace = "w[tv1]s[false]";
      gaps_out = 0;
      gaps_in = 0;
    }
    {
      workspace = "f[1]s[false]";
      gaps_out = 0;
      gaps_in = 0;
    }
    # /smartgaps
  ];

  window_rule = [
    # smartgaps
    {
      match = {
        float = 0;
        workspace = "w[tv1]s[false]";
      };
      border_size = 0;
      rounding = 0;
    }
    {
      match = {
        float = 0;
        workspace = "f[1]s[false]";
      };
      border_size = 0;
      rounding = 0;
    }
    # /smartgaps
    {
      match.class = "dev-layout-picker";
      float = true;
      center = true;
      size = "monitor_w*0.7 monitor_h*0.7";
    }
  ];

  # https://wiki.hypr.land/Configuring/Animations/
  animation = [{
    leaf = "specialWorkspace";
    enabled = true;
    speed = 3;
    bezier = "default";
    style = "slidefadevert top";
  }];

}
