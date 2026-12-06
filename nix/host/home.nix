{ pkgs, pagecat, ... }:

{
  imports = [
    ./git-signing.nix
    ./ssh.nix
  ];

  home.packages = [ pagecat.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  xdg.configFile."ghostty/config".source = ../../config/ghostty/config;
  xdg.configFile."rex/init.lua".source = ../../config/rex/init.lua;

  programs = {
    zsh.initContent = builtins.readFile ../../config/zsh/rex.zsh;

    reauthfi.enable = true;
  };

  services.cmdtap.enable = true;
}
