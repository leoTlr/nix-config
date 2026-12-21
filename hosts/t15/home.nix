{ nixpkgs-unstable, ... }:

{

  profiles = {
    base = {
      enable = true;
      stateVersion = "26.05";
    };
    desktop = {
      enable = true;
      monitors = [
        {
          output = "eDP-1";
          mode = "2560x1600@240";
          position = "0x0";
        }
        {
          output = "DP-1";
          mode = "1920x1080@60";
          position = "2560x0";
        }
        {
          output = "DP-2";
          mode = "1920x1080@60";
          position = "4480x0";
        }
      ];
    };
    secrets = {
      enable = true;
      secrets = {
        "location/latitude" = {};
        "location/longitude" = {};
      };
    };
  };

  homelib = {
    hyprland.keyMap = {
      layout = "us";
      variant = "altgr-intl";
    };
    stylix.fontSize = 14;
    certtools.enable = true;
  };

  programs.atuin.package = nixpkgs-unstable.atuin;

}
