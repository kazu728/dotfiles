{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ghq
    tlaplus
  ];

  home.sessionVariables.NPM_CONFIG_MIN_RELEASE_AGE = "7";

  programs = {
    gh.extensions = [ (pkgs.callPackage ../packages/gh-actions-lock.nix { }) ];

    mise.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    zsh.initContent = builtins.readFile ../../config/zsh/dev.zsh;

    neovim = {
      plugins = with pkgs.vimPlugins; [
        nvim-lspconfig
        (nvim-treesitter.withPlugins (
          p: with p; [
            c
            elm
            elixir
            nix
            python
            rust
            typescript
          ]
        ))
      ];

      extraPackages = with pkgs; [
        clang-tools
        elmPackages.elm-language-server
        elixir-ls
        typescript-language-server
        nil
        ty
      ];

      initLua = builtins.readFile ../../config/neovim/lsp.lua;
    };
  };
}
