#!/usr/bin/env bash
# Short git aliases for bash. The logic lives in /usr/bin (gfixup, gmerge,
# ghmerge, grelease, git-*) so it works from any shell or script. fish gets
# the same names as abbreviations (vendor_conf.d/git-abbr.fish).

alias gc='git commit --signoff --message'
alias gca='git commit --signoff --amend'
alias gm='git ai-commit'
alias gu='git uncommit'
alias gr='git fetch-rebase'
alias gaa='git add .'
alias gau='git add -u'

if [[ -n "${BASH_VERSION:-}" ]]; then
  _git_branches() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local branches
    branches=$(git branch --sort=-committerdate --format='%(refname:short)' 2>/dev/null)
    mapfile -t COMPREPLY < <(compgen -W "$branches" -- "$cur")
  }
  complete -F _git_branches gmerge

  _grelease() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    case $COMP_CWORD in
      1)
        mapfile -t COMPREPLY < <(compgen -W "image chart" -- "$cur")
        ;;
      2)
        local base_dir="infrastructure/${COMP_WORDS[1]}s"
        if [[ ${COMP_WORDS[1]} =~ ^(image|chart)$ && -d $base_dir ]]; then
          local names
          names=$(find "$base_dir" -maxdepth 1 -mindepth 1 -type d -printf '%f\n' 2>/dev/null)
          mapfile -t COMPREPLY < <(compgen -W "$names" -- "$cur")
        fi
        ;;
    esac
  }
  complete -F _grelease grelease
fi
