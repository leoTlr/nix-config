{ ... }:

{

  profiles = {
    base = {
      enable = true;
      stateVersion = "23.11";
    };
    desktop = {
      enable = true;
      monitors = [
        {
          output = "eDP-1";
          mode = "1920x1080@60";
          position = "0x0";
        }
        {
          output = "DP-1";
          mode = "1920x1080@60";
          position = "1920x0";
        }
        {
          output = "DP-2";
          mode = "1920x1080@60";
          position = "3840x0";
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

  homelib.certtools.enable = true;

}
