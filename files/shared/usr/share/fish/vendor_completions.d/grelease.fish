complete -c grelease -f
complete -c grelease -n '__fish_is_nth_token 1' -a 'image chart'
complete -c grelease -n '__fish_is_nth_token 2' -a '(path filter -d infrastructure/(commandline -xpc)[2]s/* 2>/dev/null | path basename)'
