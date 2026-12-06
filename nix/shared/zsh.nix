{ config, ... }:

{
  programs.zsh = {
    enable = true;
    defaultKeymap = "emacs";
    dotDir = "${config.xdg.configHome}/zsh";
    history = {
      size = 100000;
      save = 100000;
      extended = true;
    };
    autosuggestion = {
      enable = true;
      strategy = [
        "history"
        "completion"
      ];
      highlight = "fg=#666666";
    };
    syntaxHighlighting.enable = true;
    setOptions = [ "INTERACTIVE_COMMENTS" ];

    shellAliases = {
      rm = "rm -i";
      grep = "grep --color";
      ga = "git add -A";
      gs = "git status";
      gb = "git branch";
      co = "git checkout";
      gl = "git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative";
      gsu = "git stash save -u";
      gco = "git commit";
      gca = "git commit --amend";
      doco = "docker compose";
    };

    initContent = ''
      '$'() {
        "$@"
      }
    '';
  };
}
