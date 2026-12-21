{ config, lib, pkgs, userConfig, ... }:
let
  cfg = config.profiles.desktop;

  monitorType = with lib; types.submodule {
    options = {
      output = mkOption { type = types.str; };
      mode = mkOption { type = types.str; default = "1920x1080@60"; };
      position = mkOption { type = types.str; default = "0x0"; };
      scale = mkOption { type = types.float; default = 1.0; };
    };
  };
in
{
  options.profiles.desktop = with lib; {
    enable = mkEnableOption "Custom desktop environment based on Hyprland";
    monitors = mkOption {
      type = types.listOf monitorType;
      default = [];
    };
  };

  config = lib.mkIf cfg.enable {

    profiles.base.enable = true;

    homelib = {

      hyprland = {
        enable = true;
        debugMode = lib.mkDefault false;
        keyMap.layout = lib.mkDefault userConfig.localization.keymap;
        inherit (cfg) monitors;
      };

      kitty.enable = lib.mkDefault true;
      firefox.enable = lib.mkDefault true;
      helix.clipboardPkg = lib.mkDefault pkgs.wl-clipboard;
      satty.enable = true;

      dunst.enable = lib.mkDefault true;
      waybar = {
        enable = lib.mkDefault true;
        target = "hyprland-session.target";
      };

      gammastep = {
        enable = lib.mkDefault true;
        location = {
          latPath = lib.mkDefault config.sops.secrets."location/latitude".path;
          lonPath = lib.mkDefault config.sops.secrets."location/longitude".path;
        };
        systemdBindTarget = "hyprland-session.target";
      };

      bitwarden.enableGui = lib.mkDefault true;
    };

    home.packages = with pkgs; [
      signal-desktop
      lazygit
    ] ++ lib.optionals (trilium-desktop.version != "0.102.2") [
      trilium-desktop # nixpkgs issue 546491
    ];

    # there is also services.poweralertd which seems more maintained
    # but it requires upower which I'd need to include in nixosConfiguration
    services.batsignal = {
      enable = true;
      extraArgs = [
        "-w 20" # warn
        "-c 10" # critical
        "-d 5" # danger
        "-p" # show message when battery begins charging/discharging
        "-e" # cause notifications to expire
      ];
    };

    # volume/brightness notification
    # alternative: https://github.com/heyjuvi/avizo
    services.swayosd = {
      enable = true;
      topMargin = 0.9;
    };

  };

}
