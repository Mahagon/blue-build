complete -c helmfile-run -f
complete -c helmfile-run -n '__fish_is_nth_token 1' -a 'apply sync diff template destroy'
complete -c helmfile-run -n '__fish_is_nth_token 2' -a '(path filter -d infrastructure/k8s/* 2>/dev/null | path basename)'
complete -c helmfile-run -n '__fish_is_nth_token 3' -a '(__zvoove_environments)'
