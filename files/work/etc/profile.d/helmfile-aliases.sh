#!/usr/bin/env bash
# Short names for helmfile-run in bash.

export HELM_DIFF_COLOR=true

alias ha='helmfile-run apply'
alias hs='helmfile-run sync'
alias hd='helmfile-run diff'
alias ht='helmfile-run template'
alias hdestroy='helmfile-run destroy'

if [[ -n "${BASH_VERSION:-}" ]]; then
  # Completes "<alias> <subfolder> [environment]" and the full
  # "helmfile-run <action> <subfolder> [environment]".
  _helmfile_complete() {
    local cur="${COMP_WORDS[COMP_CWORD]}" pos=$COMP_CWORD
    if [[ ${COMP_WORDS[0]} == helmfile-run ]]; then
      if ((pos == 1)); then
        mapfile -t COMPREPLY < <(compgen -W "apply sync diff template destroy" -- "$cur")
        return
      fi
      ((pos--))
    fi
    case $pos in
      1)
        local subfolders
        subfolders=$(find ./infrastructure/k8s -maxdepth 1 -mindepth 1 -type d -printf '%f\n' 2>/dev/null)
        mapfile -t COMPREPLY < <(compgen -W "$subfolders" -- "$cur")
        ;;
      2) _zvoove_environments ;;
    esac
  }
  complete -F _helmfile_complete helmfile-run ha hs hd ht hdestroy
fi
