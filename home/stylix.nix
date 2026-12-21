  { config, lib, pkgs, ... }:
let
  cfg = config.homelib.stylix;
in
{
  options.homelib.stylix = with lib; {
    enable = mkEnableOption "stylix";
    theme = mkOption { type = types.str; };
    polarity = mkOption { type = types.str; default = "dark"; };
    fontSize = mkOption { type = types.ints.positive; default = 10; description = "in pt"; };
  };

  config = lib.mkIf cfg.enable {

    stylix = {
      enable = true;

      # dont warn if home-manager stable but stylix unstable or the other way
      enableReleaseChecks = false;

      base16Scheme = "${pkgs.base16-schemes}/share/themes/${cfg.theme}.yaml";

      targets = {
        firefox.enable = false; # using a theme extension for now
        hyprlock.enable = false; # own styling
        waybar.enable = false; # have own css
        helix.enable = false; # built-in gruvbox variant looks much better
      };

      inherit (cfg) polarity;

      fonts = {

        serif = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetbrainsMono Nerd Font";
        };

        sansSerif = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetbrainsMono Nerd Font";
        };

        monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetbrainsMono Nerd Font";
        };

        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };

        sizes = rec {
          # same relation like stylix absolute defaults
          applications = builtins.ceil (desktop * 1.2);
          desktop = cfg.fontSize;
          popups = desktop;
          terminal = applications;
        };

      };

      cursor = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        package = pkgs.capitaine-cursors-themed;
        name = "Capitaine Cursors (Gruvbox)";
        size = 32;
      };

      icons = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;
        package = pkgs.gruvbox-plus-icons;
        light = "Gruvbox-Plus-Light";
        dark = "Gruvbox-Plus-Dark";
      };

    };

    # so other apps can access the fonts when stylix nixosModule is not used
    home.packages = config.stylix.fonts.packages;

    # default gruvbox color for this just doesnt work for me
    wayland.windowManager.hyprland.settings.config.general."col.active_border" =
      lib.mkIf (cfg.theme == "gruvbox-dark-medium")
      (lib.mkForce "rgb(${config.lib.stylix.colors.base04})");

  };
}
