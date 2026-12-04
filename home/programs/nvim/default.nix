{ config, pkgs, ... }:
let
  ts = pkgs.vimPlugins.nvim-treesitter.withPlugins (p: with p; [
    nix lua bash python json toml markdown markdown_inline vim vimdoc
  ]);
  tsWithGrammars = pkgs.symlinkJoin {
    name = "nvim-treesitter-with-grammars";
    paths = [ ts ] ++ ts.dependencies;
  };
  src = "${config.home.homeDirectory}/nixos-config/home/programs/nvim/config";
in 
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    sideloadInitLua = true;
    extraPackages = with pkgs; [
      bash-language-server
      lua-language-server
      pyright
    ];
  };

  home.packages = with pkgs; [
    git
    wl-clipboard
    ripgrep
    fd
  ];

  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink src;
  xdg.dataFile."nvim/nix/nvim-treesitter".source = tsWithGrammars;
  xdg.dataFile."nvim/nix/telescope-fzf-native".source = pkgs.vimPlugins.telescope-fzf-native-nvim;
}
