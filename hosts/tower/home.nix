{ pkgs, ... }:

{

  profiles = {
    base = {
      enable = true;
      stateVersion = "25.11";
    };
    desktop = {
      enable = true;
      monitors = [{
        output = "DP-1";
        mode = "3440x1440@164.9";
        position = "0x0";
      }];
    };
  };

  homelib = {

    git.commitInfo.signKey = null;

    gammastep.location = {
      latPath = "/run/secrets/location/latitude";
      lonPath = "/run/secrets/location/longitude";
    };

  };

  home.packages = [ pkgs.heroic ];

}
