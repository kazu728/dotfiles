gbs() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 1
  local branch
  branch=$(git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/heads |
    fzf --prompt='switch> ' --height 40% \
      --preview 'git log --oneline --decorate -n 20 --color=always {}')
  [[ -n "$branch" ]] && git switch "$branch"
}

gbd() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 1
  local current target bind action pos branch
  local -a branches positions fzf_opts
  local -A merged_set
  current=$(git branch --show-current)

  while IFS= read -r branch; do
    [[ -z "$branch" || "$branch" == "$current" ]] && continue
    branches+=("$branch")
  done < <(git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/heads)

  while IFS= read -r branch; do
    [[ -z "$branch" || "$branch" == "$current" ]] && continue
    merged_set[$branch]=1
  done < <(git for-each-ref --merged=HEAD --format='%(refname:short)' refs/heads)

  if (( ${#branches[@]} == 0 )); then
    return 0
  fi

  local i=1
  for branch in "${branches[@]}"; do
    [[ -n ${merged_set[$branch]} ]] && positions+=("$i")
    ((i++))
  done

  if (( ${#positions[@]} )); then
    for pos in "${positions[@]}"; do
      action+="pos(${pos})+select+"
    done
    bind="start:${action%+}+first"
  fi

  fzf_opts=(
    --multi
    --prompt='delete!> '
    --height 40%
    --sync
    --bind 'space:toggle,ctrl-space:toggle'
    --preview 'git log --color=always --date=short --pretty=format:"%C(auto)%ad %h %d %s" -n 10 {}'
  )
  if [[ -n "$bind" ]]; then
    fzf_opts+=(--bind "$bind")
  fi
  target=$(printf '%s\n' "${branches[@]}" | fzf "${fzf_opts[@]}")

  [[ -z "$target" ]] && return 0
  git branch -D -- "${(@f)target}"
}
