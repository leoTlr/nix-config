{ lib, config, pkgs, ... }:
let
  cfg = config.homelib.hyprland;

  hyprlandSettings = import ./settings.nix {
    inherit config lib pkgs;
  };

  mkColor = base: "rgb(${config.lib.stylix.colors."base0${toString base}"})";

  monitorType = with lib; types.submodule {
    options = {
      output = mkOption { type = types.str; };
      mode = mkOption { type = types.str; default = "1920x1080@60"; };
      position = mkOption { type = types.str; default = "0x0"; };
      scale = mkOption { type = types.float; default = 1.0; };
    };
  };

  hyprlandScripts = import ./scripts.nix { inherit pkgs lib config; };
in
{

  options.homelib.hyprland = with lib; {

    enable = mkEnableOption "custom hyprland desktop environment";

    modkey = mkOption {
      type = types.str;
      default = "SUPER";
      example = "ALT";
    };

    keyMap = {
      layout = mkOption {
        type = types.str;
        description = "input.kb_layout";
        example = "de";
      };
      variant = mkOption {
        type = types.nullOr types.str;
        description = "input.kb_variant";
        example = "nodeadkeys";
      };
    };

    monitors = mkOption {
      type = types.listOf monitorType;
      default = [];
    };

    debugMode = mkEnableOption "hyprland debug mode";

  };

  config = lib.mkIf cfg.enable {

    assertions = [
      {
        assertion = lib.versionAtLeast pkgs.hyprland.version "0.55.0";
        message = "Hyprland 0.55.0 or newer is required bc only lua config is supported by the module";
      }
    ];

    home.packages = [ hyprlandScripts ];

    systemd.user.services.hyprWorkspacePinner = {
      Unit = {
        Description = "pinning hyprland workspaces to monitors";
        ConditionEnvironment = [ "XDG_RUNTIME_DIR" "HYPRLAND_INSTANCE_SIGNATURE" ];
      };
      Service.ExecStart = "${hyprlandScripts}/bin/handle_monitor_connect";
      Install.WantedBy = [ "hyprland-session.target" ];
    };

    wayland.windowManager.hyprland = {
      enable = true;
      package = pkgs.hyprland;
      xwayland.enable = true;
      systemd.enable = true; # hyprland-session.target

      configType = "lua";
      settings = hyprlandSettings;
      extraLuaFiles."keybindings.lua" = {
        content = import ./keybindings.nix { inherit config lib pkgs hyprlandScripts; };
        autoLoad = true;
      };

    };

    services.hypridle = {
      enable = true;

      settings = {

        listener  =
        let
          timeouts = rec {
            dim = 180; # sec
            lock = dim + 60;
            displayOff = lock + 180;
            suspend = displayOff + 360*2;
          };
        in
        [
          { # dim screen before lock
            timeout    = timeouts.dim;
            on-timeout = "${lib.getExe pkgs.brightnessctl} set 30-";
            on-resume  = "${lib.getExe pkgs.brightnessctl} set 30+";
          }
          { # lock screen
            timeout = timeouts.lock;
            on-timeout = "${lib.getExe pkgs.hyprlock} --grace 2";
          }
          { # turn screen off
            timeout = timeouts.displayOff;
            on-timeout = "${pkgs.hyprland}/bin/hyprctl dispatch dpms off";
            on-resume = "${pkgs.hyprland}/bin/hyprctl dispatch dpms on";
          }
          { # suspend
            timeout = timeouts.suspend;
            on-timeout = "systemctl suspend-then-hibernate";
          }
        ];

      };
    };

    programs.hyprlock = {
      enable = true;

      settings = {

        background = [{
          path = "screenshot";
          blur_passes = 3;
          blur_size = 8;
        }];

        label = [
          { # date
            monitor = "";
            text = ''cmd[update:1000] echo -e "$(date +"%A %d. %b")"'';
            color = mkColor 6;
            font_size = 48;
            font_family = "JetBrains Mono Nerd Font Mono ExtraBold";
            position = "0, 0";
            halign = "center";
            valign = "center";
          }
          { # time
            monitor = "";
            text = ''cmd[update:1000] echo -e "$(date +"%X")"'';
            color = mkColor 6;
            font_size = 32;
            font_family = "JetBrains Mono Nerd Font Mono ExtraBold";
            position = "0, -70";
            halign = "center";
            valign = "center";
          }
        ];

        input-field = [{
          size = "200, 50";
          position = "0, -460";
          monitor = "";
          dots_center = true;
          fade_on_empty = false;
          font_color = mkColor 6;
          inner_color = mkColor 2;
          outer_color = mkColor 0;
          outline_thickness = 2;
          #placeholder_text = '\'<span foreground="##cad3f5">Password...</span>'\';
          shadow_passes = 2;
        }];

      };

    };
  };
}
