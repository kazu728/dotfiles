# nix-darwin's /etc/zshenv resets PATH to a fixed list, dropping the rex directory Rex prepends.
if [ -n "$REX_BIN_DIR" ]; then
  export PATH="$REX_BIN_DIR:$PATH"
fi

# Only the login shell of a pane restarts, because a nested shell such as nix develop holds an environment the restart would drop.
if [[ -o login && -n $REX_BLOCK ]]; then
  autoload -Uz add-zsh-hook

  _rex_startup_files() {
    reply=({/etc/z,$HOME/.z,$ZDOTDIR/.z}{shenv,profile,shrc,login}(N:A))
  }
  _rex_startup_files
  _rex_started_with=($reply)

  _rex_restart_shell() {
    # exec would orphan stopped and background jobs.
    (( ${#jobstates} )) && return
    # Anything exported that Rex does not give a new pane, such as DIRENV_DIFF, would outlive
    # the PATH that /etc/zshenv replaces and leave direnv believing it is loaded.
    unset ${${(k)parameters[(R)*export*]}:#(HOME|USER|LOGNAME|SHELL|PWD|LANG|TMPDIR|TERM|TERM_PROGRAM*|COLORTERM|SSH_AUTH_SOCK|REX_*|OSC7577_TOKEN|XPC_*|__CF_USER_TEXT_ENCODING|OSLogRateLimit)}
    exec -l "$SHELL"
  }

  _rex_prompt_idle() {
    [[ $CONTEXT == start && -z $BUFFER ]]
  }
  zle -N _rex_prompt_idle

  # scripts/rex-reload.sh sends URG rather than USR1 because a process without this trap ignores URG.
  TRAPURG() {
    # A restart drops the variables exported by hand, so it waits for a build that changes the shell.
    local -a reply
    _rex_startup_files
    [[ $reply == "$_rex_started_with" ]] && return
    add-zsh-hook precmd _rex_restart_shell
    # Interrupting an idle prompt runs precmd at once. A continuation line, vared, select, or a widget
    # such as fzf's would lose its input to the interrupt, so those restart at the next prompt.
    if (( ${#funcstack} == 1 )) && zle && zle _rex_prompt_idle; then
      return 1
    fi
  }
fi
