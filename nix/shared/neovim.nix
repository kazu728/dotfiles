{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    plugins = with pkgs.vimPlugins; [
      fzf-lua
      onedark-nvim
    ];

    initLua = builtins.readFile ../../config/neovim/init.lua;
  };
}
