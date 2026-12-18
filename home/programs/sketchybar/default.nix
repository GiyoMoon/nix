{
  config,
  inputs,
  pkgs,
  ...
}:

let
  paneruMaxDots = 10;
  sketchybar-paneru = pkgs.writeShellApplication {
    name = "sketchybar-paneru";
    runtimeInputs = [
      pkgs.jq
      config.services.paneru.finalPackage
    ];
    runtimeEnv = {
      JQ_PROGRAM = "${./paneru.jq}";
      MAX_DOTS = toString paneruMaxDots;
    };
    text = builtins.readFile ./paneru.sh;
  };
  sketchybar-display-watch = pkgs.writeShellApplication {
    name = "sketchybar-display-watch";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      current=$(/opt/homebrew/bin/sketchybar --query displays | jq -r 'map(.UUID) | sort | join(",")')
      [ "$current" = "$1" ] || /opt/homebrew/bin/sketchybar --reload
    '';
  };
  sketchybar-font = pkgs.stdenv.mkDerivation {
    name = "sketchybar-app-font";
    phases = [ "installPhase" ];
    src = inputs.sketchybar-font;
    installPhase = ''
      mkdir -p $out/share/fonts/truetype
      cp $src $out/share/fonts/truetype/sketchybar-app-font.ttf
    '';
  };
in
{
  home.packages = [ sketchybar-font ];
  xdg.configFile."sketchybar/icon_map.sh" = {
    source = inputs.sketchybar-icon-map;
    executable = true;
    onChange = ''
      /opt/homebrew/bin/sketchybar --reload
    '';
  };
  xdg.configFile."sketchybar/plugins" = {
    source = ./plugins;
    recursive = true;
    onChange = ''
      /opt/homebrew/bin/sketchybar --reload
    '';
  };
  xdg.configFile."sketchybar/sketchybarrc" = {
    executable = true;
    text =
      # sh
      ''
        PLUGIN_DIR="$CONFIG_DIR/plugins"

        sketchybar --bar position=top height=36 color=0x00000000

        default=(
          padding_left=6
          padding_right=0
          icon.font="Symbols Nerd Font Mono:Regular:15.0"
          label.font="Maple Mono NF:Bold:13.0"
          icon.color=0xfffe8019
          label.color=0xffebdbb2
          icon.padding_left=10
          icon.padding_right=6
          label.padding_left=0
          label.padding_right=10
          background.color=0xff282828
          background.corner_radius=99
          background.height=22
        )
        sketchybar --default "''${default[@]}"

        # paneru: per display one pill with the virtual workspace number (only
        # with >1 workspaces) and one dot per window, the focused one as a bar.
        # Kept up to date by sketchybar-paneru.
        dot=(
          drawing=off
          padding_left=2
          padding_right=2
          icon.drawing=off
          label=" "
          label.width=8
          label.padding_left=0
          label.padding_right=0
          background.drawing=on
          background.height=8
          background.corner_radius=4
        )
        spacer=(
          drawing=off
          padding_left=0
          padding_right=0
          icon.drawing=off
          label.drawing=off
          background.drawing=off
        )
        for aid in $(sketchybar --query displays | ${pkgs.jq}/bin/jq -r '.[]["arrangement-id"]'); do
          sketchybar --add item wm.gap.$aid left \
                     --set wm.gap.$aid display=$aid "''${spacer[@]}" width=6 \
                     --add item wm.ws.$aid left \
                     --set wm.ws.$aid display=$aid drawing=off icon=󰕰 label=1 \
                                      padding_left=0 padding_right=0 label.padding_right=4 \
                                      background.drawing=off \
                     --add item wm.lead.$aid left \
                     --set wm.lead.$aid display=$aid "''${spacer[@]}" width=8
          members="wm.ws.$aid wm.lead.$aid"
          for i in $(seq 0 ${toString (paneruMaxDots - 1)}); do
            sketchybar --add item wm.dot.$aid.$i left \
                       --set wm.dot.$aid.$i display=$aid "''${dot[@]}"
            members="$members wm.dot.$aid.$i"
          done
          sketchybar --add item wm.tail.$aid left \
                     --set wm.tail.$aid display=$aid "''${spacer[@]}" width=8 \
                     --add bracket wm.dots.$aid $members wm.tail.$aid \
                     --set wm.dots.$aid background.color=0xff282828 background.height=22 background.corner_radius=99
        done

        displays=$(sketchybar --query displays | ${pkgs.jq}/bin/jq -r 'map(.UUID) | sort | join(",")')
        sketchybar --add item wm_display_watch left \
                   --set wm_display_watch drawing=off script="${sketchybar-display-watch}/bin/sketchybar-display-watch $displays" \
                   --subscribe wm_display_watch display_change

        pkill -f bin/sketchybar-paneru
        ${sketchybar-paneru}/bin/sketchybar-paneru >/dev/null 2>&1 &

        sketchybar --add item clock right \
                   --set clock script="$PLUGIN_DIR/clock.sh" \
                   --add item volume right \
                   --set volume script="$PLUGIN_DIR/volume.sh" \
                   --subscribe volume volume_change \
                   --add item battery right \
                   --set battery script="$PLUGIN_DIR/battery.sh" \
                   --subscribe battery system_woke power_source_change \
                   --add item wireguard right \
                   --set wireguard script="$PLUGIN_DIR/wireguard.sh" \
                   --add item docker right \
                   --set docker script="$PLUGIN_DIR/docker.sh" \

        sketchybar --update
      '';
    onChange = ''
      /opt/homebrew/bin/sketchybar --reload
    '';
  };
}
