{ pkgs, pagecat, ... }:

{
  imports = [
    ./git-signing.nix
    ./ssh.nix
  ];

  home.packages = [ pagecat.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  home.sessionVariables.NPM_CONFIG_IGNORE_SCRIPTS = "true";

  xdg.configFile."ghostty/config".source = ../../config/ghostty/config;
  xdg.configFile."rex/init.lua".source = ../../config/rex/init.lua;

  programs = {
    yazi.keymap.mgr.prepend_keymap = [
      {
        on = "M";
        run = "shell --block -- pagecat %h";
      }
    ];

    zsh.initContent = builtins.readFile ../../config/zsh/rex.zsh;

    reauthfi.enable = true;
  };

  services.cmdtap.enable = true;
}
