{ pkgs, config, lib, ... }:
let
  cfg = config.homelib.waybar;
  waybarConfig = import ./config.nix { inherit pkgs; };
  waybarCss = import ./styling.nix { inherit config; };
in
{

  options.homelib.waybar = with lib; {
    enable = mkEnableOption "waybar";
    target = mkOption { type = types.nullOr types.str; default = null; };
  };

  config = lib.mkIf cfg.enable {
    programs.waybar = {
      enable = true;
      settings.mainBar = waybarConfig;
      style = waybarCss;
      systemd = {
        enable = true;
        targets = lib.mkIf (cfg.target != null) [ cfg.target ];
      };
    };
  };

}
