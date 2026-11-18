{ pkgs, ... }:

{
  fonts.fontconfig.enable = true;

  programs.bat.enable = true;
  programs.eza = {
    enable = true;
    icons = "auto";
    git = true;
    extraOptions = [ "--group-directories-first" ];
  };

  home.packages =
    with pkgs;
    let
      php = pkgs.php85.buildEnv {
        extensions =
          { enabled, all }:
          enabled
          ++ [
            all.imagick
            all.redis
          ];
        extraConfig = ''
          memory_limit = 8G
          opcache.enable_cli = 1
          opcache.memory_consumption = 256
          opcache.max_accelerated_files = 50000
        '';
      };
    in
    [
      pinentry_mac
      gnupg

      # cli
      cloudflared
      fd
      gnused
      (writeShellScriptBin "gsed" "exec ${gnused}/bin/sed \"$@\"")
      hadolint
      hyperfine
      ripgrep
      wget
      yt-dlp
      ollama
      jq
      lima
      xz
      fastlane
      coreutils
      kubectl
      rcon
      mgitstatus
      dust
      gh
      rainfrog
      restic
      rclone
      tor
      xmrig
      btop
      deploy-rs

      wasm-pack

      nerd-fonts.fira-code
      nerd-fonts.agave
      nerd-fonts.monaspace
      nerd-fonts.caskaydia-cove
      nerd-fonts.geist-mono
      nerd-fonts.symbols-only
      maple-mono.NF

      # javascript
      nodejs_24
      pnpm
      yarn
      bun

      rustup
      sqlx-cli
      espup
      esp-generate
      espflash

      jujutsu
      gleam
      beam.packages.erlang_28.erlang

      claude-code

      mumble

      # mobile development
      cocoapods
      temurin-bin-17

      # formatters
      stylua
      nixfmt
      prettierd

      typst

      # php stuff :(
      php
      php.packages.composer

      wireguard-tools

      amp-cli

      mysql84
    ];
}
