{ lib, ... }:

let
  taps = [
    "homebrew/services"
    "mac-cleanup/mac-cleanup-py"
    # sketchybar
    "felixkratz/formulae"
  ];

  brews = [
    "mac-cleanup/mac-cleanup-py/mac-cleanup-py"
    "monero"
    "felixkratz/formulae/sketchybar"
    "media-control"
    "asheshgoplani/tap/agent-deck"
    "linecast"
    "omlahore/tap/removemacai"
  ];

  casks = [
    "1password"
    "aldente"
    "android-commandlinetools"
    "bambu-studio"
    "beekeeper-studio"
    "bitwarden"
    "blender"
    "bruno"
    "discord"
    "figma"
    "firefox"
    "freecad"
    "gimp"
    "godot"
    "google-chrome"
    "halloy"
    "handbrake-app"
    "inkscape"
    "kicad"
    "kitty"
    "krita"
    "libreoffice"
    "licecap"
    "monero-wallet"
    "obsidian"
    "openscad"
    "orbstack"
    "orcaslicer"
    "parsec"
    "pdfsam-basic"
    "pika"
    "prismlauncher"
    "qbittorrent"
    "raycast"
    "signal"
    "steam"
    "stremio"
    "teamspeak-client"
    "teamspeak-client@beta"
    "utm"
    "vlc"
    "wireshark-app"
    "amp-app"
    "solidcraft"
    "spotify"
    "rawtherapee"
  ];
in
{
  home.sessionPath = [ "/opt/homebrew/bin" ];

  home.file.".Brewfile" = {
    text =
      (lib.concatMapStrings (
        tap:
        ''tap "''
        + tap
        + ''
          ", trusted: true
        ''
      ) taps)
      + (lib.concatMapStrings (
        brew:
        ''brew "''
        + brew
        + ''
          ", trusted: true
        ''
      ) brews)
      + (lib.concatMapStrings (
        cask:
        ''cask "''
        + cask
        + ''
          ", trusted: true
        ''
      ) casks);
  };
}
