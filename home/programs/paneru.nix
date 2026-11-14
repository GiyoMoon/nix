{ inputs, pkgs, ... }:
{
  imports = [
    inputs.paneru.homeModules.paneru
  ];

  services.paneru = {
    enable = true;
    # Local patch: adds `window displaymove west|east` and
    # `window displaysend west|east` to move windows between displays, and
    # `mouse display west|east` to move focus between displays.
    package = inputs.paneru.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./patches/paneru-directional-display-move.patch ];
    });
    settings = {
      options = {
        focus_follows_mouse = true;
        mouse_follows_focus = false;
        preset_column_widths = [
          0.5
          0.7
          1
        ];
        animation_speed = 30;
        horizontal_mouse_warp = -1;

        virtual_workspace_animations = false;
        reap_empty_workspaces = true;
      };
      swipe.gesture = {
        fingers_count = 3;
      };
      bindings = {
        window_focus_west = "cmd - h";
        window_focus_east = "cmd - l";
        window_resize = "alt - r";
        window_center = "alt - c";

        window_virtual_north = "cmd - k";
        window_virtual_south = "cmd - j";

        window_virtualmove_north = "cmd + shift - k";
        window_virtualmove_south = "cmd + shift - j";
        window_swap_west = "cmd + shift - h";
        window_swap_east = "cmd + shift - l";

        window_swap_north = "cmd + shift - u";
        window_swap_south = "cmd + shift - d";

        window_displaymove_west = "cmd + ctrl - h";
        window_displaymove_east = "cmd + ctrl - l";

        mouse_display_west = "ctrl + alt - h";
        mouse_display_east = "ctrl + alt - l";
      };
      padding = {
        top = 10;
        bottom = 10;
        left = 10;
        right = 10;
      };
      windows = {
        all = {
          title = ".*";
          horizontal_padding = 5;
        };
        ios_simulator = {
          bundle_id = "com.apple.iphonesimulator";
          title = ".*";
          floating = true;
          grid = "3:1:2:0:1:1"; # 3 cols, 1 row, col 2, row 0, width 1, height 1
        };
        ios_simulator_hub = {
          bundle_id = "com.apple.dt.Devices";
          title = ".*";
          floating = true;
          grid = "3:1:2:0:1:1"; # 3 cols, 1 row, col 2, row 0, width 1, height 1
        };
        android_simulator = {
          title = "^Android Emulator.*";
          floating = true;
          grid = "3:1:2:0:1:1"; # 3 cols, 1 row, col 2, row 0, width 1, height 1
        };
      };
      decorations = {
        workspace_menu_status = false;
        workspace_popup_status = false;
      };
    };
  };
}
