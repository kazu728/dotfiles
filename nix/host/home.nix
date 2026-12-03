{ pkgs, pagecat, ... }:

{
  imports = [
    ./git-signing.nix
    ./ssh.nix
  ];

  home.packages = [ pagecat.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  xdg.configFile."ghostty/config".source = ../../config/ghostty/config;
  xdg.configFile."karabiner".source = ../../config/karabiner;

  programs.reauthfi.enable = true;
  services.cmdtap.enable = true;
}
