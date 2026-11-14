{
  imports = [
    ./catppuccin.nix
    ./eldritch.nix
    # currently throwing an error
    # ./everforest.nix
    ./rose-pine.nix
    ./tokyonight.nix
  ];

  programs.nixvim.colorschemes.gruvbox.enable = true;
}
