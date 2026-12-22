{ pkgs, lib, config, ... }:
let

  handleMonitorConnect = pkgs.writeShellApplication {
    name = "handle_monitor_connect";
    text = ''
      hyprland_socket="''${XDG_RUNTIME_DIR}/hypr/''${HYPRLAND_INSTANCE_SIGNATURE}/.socket2.sock"
      handle_message() {
        case $1 in monitoradded*)
          echo "handling: $1"
          hyprctl dispatch "hl.dsp.workspace.move({ workspace = '1', monitor = '0' })"
          hyprctl dispatch "hl.dsp.workspace.move({ workspace = '2', monitor = '1' })"
        esac
      }
      echo "listening to hyprland socket at $hyprland_socket ..."
      ${lib.getExe pkgs.socat} -u -d --statistics "UNIX-CONNECT:$hyprland_socket" - \
        | while read -r line; do handle_message "$line"; done
    '';
  };

  hyprLogs = pkgs.writeShellApplication {
    name = "hyprlogs";
    runtimeInputs = with pkgs; [ eza fzf less ];
    text = ''
      LOGDIR="$XDG_RUNTIME_DIR/hypr/"
      choice=$(eza -la --modified "$LOGDIR" | cut -d ' ' -f 4,5,6,7 | fzf --height="12%")
      file=$(echo "$choice" | cut -d ' ' -f 4)
      less "$LOGDIR/$file/hyprland.log"
    '';
  };

  screenshot = pkgs.writeShellApplication {
    name = "wl-screenshot";
    runtimeInputs = with pkgs; [ grim slurp satty ];
    text = ''
      grim -g "$(slurp -d)" -t ppm - \
        | satty --filename -
    '';
  };


  # Lets user pick a dir and spawns an editor and two terminal windows there
  devLayout = pkgs.writeShellApplication {
    name = "dev-layout";
    runtimeInputs = with pkgs; [
      hyprland kitty git jq yazi coreutils
    ];
    text = ''
      ws=$(hyprctl activeworkspace -j | jq -r '.id')
      case "$ws" in
        ""|*[!0-9]*|0)
          echo "dev-layout: could not determine current workspace (got '$ws')" >&2
          exit 1
          ;;
      esac

      ws_count() {
        hyprctl clients -j | jq --argjson ws "$ws" '[.[] | select(.workspace.id == $ws)] | length'
      }

      # refuse to touch a non-empty workspace
      if [ "$(ws_count)" -ne 0 ]; then
        hyprctl notify -1 3000 "rgb(${config.lib.stylix.colors.red})" "dev-layout: close all windows on workspace $ws first" >/dev/null
        exit 1
      fi

      if [ $# -eq 0 ]; then
        picker_tmp=$(mktemp)
        trap 'rm -f "$picker_tmp"' EXIT

        kitty --class dev-layout-picker --directory "$HOME" \
          -e yazi --cwd-file "$picker_tmp" >/dev/null 2>&1 || true

        dir=$(cat "$picker_tmp" 2>/dev/null) || exit 0
        [ -n "$dir" ] || exit 0
      else
        dir="$1"
      fi

      case "$dir" in
        /*) ;;
        *) dir="$HOME/$dir" ;;
      esac

      resolved=$(realpath -e -- "$dir" 2>/dev/null) || exit 1
      dir=$resolved

      # wait for the picker window to close
      for _ in $(seq 1 100); do
        if [ "$(ws_count)" -eq 0 ]; then break; fi
        sleep 0.05
      done

      # reset the workspace completely: move this empty workspace to a
      # temporary id, then switch back to the original id to create a fresh
      # workspace (fresh master algorithm, no stale orientation/nodes)
      tmp=$(hyprctl workspaces -j | jq '[.[].id | select(. > 0)] | max // 0')
      tmp=$((tmp + 1))
      hyprctl dispatch "hl.dsp.workspace.change_id({ workspace = '$ws', id = $tmp })" >/dev/null
      hyprctl dispatch "hl.dsp.focus({ workspace = $ws })" >/dev/null

      # 1) git se first -> becomes the master (right, large) window
      kitty --directory "$dir" -e git se >/dev/null 2>&1 &
      for _ in $(seq 1 100); do
        if [ "$(ws_count)" -ge 1 ]; then break; fi
        sleep 0.05
      done

      # 2) two shells in the same dir -> slaves, stacked on the left
      kitty --directory "$dir" >/dev/null 2>&1 &
      kitty --directory "$dir" >/dev/null 2>&1 &

      # focus the master once all three are mapped
      for _ in $(seq 1 100); do
        if [ "$(ws_count)" -ge 3 ]; then break; fi
        sleep 0.05
      done
      hyprctl dispatch 'hl.dsp.layout("focusmaster master")' >/dev/null || true
    '';
  };

in
pkgs.symlinkJoin {
  name = "hyprlandScripts";
  paths = [
    handleMonitorConnect
    hyprLogs
    screenshot
    devLayout
  ];
}
