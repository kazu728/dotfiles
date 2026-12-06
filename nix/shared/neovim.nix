{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    plugins = with pkgs.vimPlugins; [
      fzf-lua
      nvim-lspconfig
      (nvim-treesitter.withPlugins (
        p: with p; [
          c
          elm
          elixir
          nix
          rust
          typescript
        ]
      ))
      onedark-nvim
    ];

    initLua = builtins.readFile ../../config/neovim/init.lua;
  };
}
