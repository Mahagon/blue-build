complete -c tfaws-run -f
complete -c tfaws-run -n '__fish_is_nth_token 1' -a 'plan apply'
complete -c tfaws-run -n '__fish_is_nth_token 2' -a '(__zvoove_environments)'
complete -c tfaws-run -n '__fish_is_nth_token 3' -a '(__fish_complete_directories)'
