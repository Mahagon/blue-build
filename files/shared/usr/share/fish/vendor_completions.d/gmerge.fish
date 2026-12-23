complete -c gmerge -f -n '__fish_is_nth_token 1' -a '(git branch --sort=-committerdate --format="%(refname:short)" 2>/dev/null)'
